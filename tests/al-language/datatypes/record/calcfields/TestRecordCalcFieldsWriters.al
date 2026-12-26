// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Blob, Probe Observer
// BC versions: 27.5+
//
// Area: CalcFields of a Blob field whose value is not saved, by what wrote the value and by where the record came from (al-runner issue
//   11730). Facts: 14 ways to fill the Blob (streams, BigText, XML, JSON, gzip, zip, Base64, Report.SaveAs, XmlPort, Query) give one
//   result: no row under the key empties the Blob, a row with an empty Blob leaves the value, a row with content is read. A record from
//   Page.GetRecord follows the same rule, whether the page ran or not, and its unsaved write is not stored. A temporary record whose
//   Blob got a value by assignment keeps that value in its row when record and row part (another key and back, a failed Insert, Rename
//   or Codeunit.Run, a RecordRef round trip): a stream write after that reaches the record only, and CalcFields reads the assigned value.
//   A stream opened before they part stays with the row, one opened after belongs to the record. CalcFields parts them too.
//   Another holder of a value (a RecordRef, another record) keeps it when CalcFields of a record without a row empties the record's.
//   A stream opened on an empty Blob before CalcFields belongs to the field afterwards, except for a stored record without a row and
//   for a temporary record that inserted the empty Blob itself.
// Skipped: Report.SaveAs in other formats (they need a layout), File streams and .NET (not in Cloud), pages on a new line.
// local object: Codeunit.Run needs a codeunit with TableNo that fails.
codeunit 96314 "REC CalcFields Failing Run"
{
    TableNo = "ALT Blob";

    trigger OnRun()
    begin
        Error('fails');
    end;
}

// local object: the page's own steps on its Rec, before GetRecord, are under test.
page 96315 "REC CalcFields Writer Page"
{
    PageType = Card;
    SourceTable = "ALT Blob";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(CodeField; Rec."Code") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        if StepsInTrigger <> '' then
            DoSteps(StepsInTrigger);
        StepsInTrigger := '';
    end;

    var
        StepsInTrigger: Text;

    procedure SetStepsInTrigger(Steps: Text)
    begin
        StepsInTrigger := Steps;
    end;

    // 'read' gets the row again, 'load' runs CalcFields, 'write' writes 'new' without saving it.
    procedure DoSteps(Steps: Text)
    var
        OS: OutStream;
        Step: Text;
    begin
        foreach Step in Steps.Split(' ') do
            case Step of
                'read':
                    Rec.Get(Rec."Code");
                'load':
                    Rec.CalcFields(Data);
                'write':
                    begin
                        Rec.Data.CreateOutStream(OS);
                        OS.WriteText('new');
                    end;
            end;
    end;
}

// local object: a page over a temporary source table.
page 96316 "REC CalcFields Temporary Page"
{
    PageType = Card;
    SourceTable = "ALT Blob";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(CodeField; Rec."Code") { ApplicationArea = All; }
        }
    }

    procedure Fill(Steps: Text)
    var
        OS: OutStream;
    begin
        Rec."Code" := 'A';
        Rec.Data.CreateOutStream(OS);
        OS.WriteText('new');
        Rec.Insert();
        if Steps = 'load' then begin
            Rec.Get('A');
            Rec.CalcFields(Data);
        end;
    end;
}

// local object: Report.SaveAs needs a report with a dataset.
report 96317 "REC CalcFields Writer Report"
{
    ApplicationArea = All;
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(Line; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(LineNumber; Number) { }
        }
    }
}

// local object: XmlPort.Export needs an XmlPort.
xmlport 96318 "REC CalcFields Writer XmlPort"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            textelement(Value)
            {
                trigger OnBeforePassVariable()
                begin
                    Value := 'new';
                end;
            }
        }
    }
}

// local object: Query.SaveAsXml needs a query.
query 96319 "REC CalcFields Writer Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "ALT Blob")
        {
            column(RowCode; "Code") { }
        }
    }
}

codeunit 96313 "REC CalcFields Writer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CleanUp: Codeunit ALTFixtureCleanup;

    [Test]
    procedure CalcFields_WrittenBy_WriteText()
    // Content written by OutStream.WriteText.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'writetext');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_WriteText_Temporary()
    // Content written by OutStream.WriteText.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'writetext');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_Write()
    // Content written by OutStream.Write(Text).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'write');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_Write_Temporary()
    // Content written by OutStream.Write(Text).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'write');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_BigTextWrite()
    // Content written by BigText.Write.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'bigtext');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_BigTextWrite_Temporary()
    // Content written by BigText.Write.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'bigtext');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_CopyStream()
    // Content written by CopyStream.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'copystream');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_CopyStream_Temporary()
    // Content written by CopyStream.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'copystream');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlAttributeWriteTo()
    // Content written by XmlAttribute.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'xmlattribute');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlAttributeWriteTo_Temporary()
    // Content written by XmlAttribute.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'xmlattribute');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlElementWriteTo()
    // Content written by XmlElement.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'xmlelement');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlElementWriteTo_Temporary()
    // Content written by XmlElement.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'xmlelement');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlDocumentWriteTo()
    // Content written by XmlDocument.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'xmldocument');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlDocumentWriteTo_Temporary()
    // Content written by XmlDocument.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'xmldocument');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_JsonObjectWriteTo()
    // Content written by JsonObject.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'json');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_JsonObjectWriteTo_Temporary()
    // Content written by JsonObject.WriteTo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'json');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_GZip()
    // Content written by the gzip stream of codeunit "Data Compression".
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'gzip');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_GZip_Temporary()
    // Content written by the gzip stream of codeunit "Data Compression".
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'gzip');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_ZipArchive()
    // Content written by a zip archive of codeunit "Data Compression".
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'zip');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_ZipArchive_Temporary()
    // Content written by a zip archive of codeunit "Data Compression".
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'zip');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_Base64()
    // Content written by codeunit "Base64 Convert", which writes to an OutStream.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'base64');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_Base64_Temporary()
    // Content written by codeunit "Base64 Convert", which writes to an OutStream.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'base64');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_ReportSaveAsXml()
    // Content written by Report.SaveAs as XML.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'report');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_ReportSaveAsXml_Temporary()
    // Content written by Report.SaveAs as XML.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'report');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlPortExport()
    // Content written by XmlPort.Export.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'xmlport');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_XmlPortExport_Temporary()
    // Content written by XmlPort.Export.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'xmlport');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_QuerySaveAsXml()
    // Content written by Query.SaveAsXml.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StoredWriterCells(Observer, 'query');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('get', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WrittenBy_QuerySaveAsXml_Temporary()
    // Content written by Query.SaveAsXml.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryWriterCells(Observer, 'query');
        Observer.Expect('none', '-');
        Observer.Expect('inserted', 'written');
        Observer.Expect('filled', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_NoStep_Temporary()
    // Between the assignment and the write: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, '');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'late');
        Observer.Expect('1 writes, CalcFields again', 'late');
        Observer.Expect('1 writes, Get', 'late');
        Observer.Expect('2 writes', 'later');
        Observer.Expect('2 writes, CalcFields again', 'later');
        Observer.Expect('2 writes, Get', 'later');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_KeyChanged_Temporary()
    // Between the assignment and the write: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'key');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_KeyValidated_Temporary()
    // Between the assignment and the write: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'validate');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_KeyEvaluated_Temporary()
    // Between the assignment and the write: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'evaluate');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_PositionSet_Temporary()
    // Between the assignment and the write: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'position');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_FailedInsert_Temporary()
    // Between the assignment and the write: a second Insert that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'failed insert');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_FailedRun_Temporary()
    // Between the assignment and the write: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'failed run');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_FailedRename_Temporary()
    // Between the assignment and the write: a Rename to a taken key that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'failed rename');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_RecordRefRoundTrip_Temporary()
    // Between the assignment and the write: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'recordref');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_WriteAfterSplit_OtherKeyValidatedByFieldRef_Temporary()
    // Between the assignment and the write: another key value by a FieldRef and back, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SplitCells(Observer, 'fieldref');
        Observer.Expect('0 writes', 'new');
        Observer.Expect('0 writes, CalcFields again', 'new');
        Observer.Expect('0 writes, Get', 'new');
        Observer.Expect('1 writes', 'new');
        Observer.Expect('1 writes, CalcFields again', 'new');
        Observer.Expect('1 writes, Get', 'new');
        Observer.Expect('2 writes', 'new');
        Observer.Expect('2 writes, CalcFields again', 'new');
        Observer.Expect('2 writes, Get', 'new');
        Observer.Expect('1 writes, Modify', 'late');
        Observer.Expect('Get without CalcFields before', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_NoStep_Temporary()
    // Streams opened before and after the step: nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, '');
        Observer.Expect('OutStream opened before, value', 'late');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'late');
        Observer.Expect('OutStream opened after, write after CalcFields', 'late');
        Observer.Expect('OutStream opened after, CalcFields again', 'lateZZ');
        Observer.Expect('InStream opened after', 'late');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_KeyChanged_Temporary()
    // Streams opened before and after the step: another key value by := and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'key');
        Observer.Expect('OutStream opened before, value', '');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_KeyValidated_Temporary()
    // Streams opened before and after the step: another key value by Validate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'validate');
        Observer.Expect('OutStream opened before, value', '');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_KeyEvaluated_Temporary()
    // Streams opened before and after the step: another key value by Evaluate and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'evaluate');
        Observer.Expect('OutStream opened before, value', '');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_PositionSet_Temporary()
    // Streams opened before and after the step: SetPosition to another key and back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'position');
        Observer.Expect('OutStream opened before, value', '');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_FailedInsert_Temporary()
    // Streams opened before and after the step: a second Insert that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'failed insert');
        Observer.Expect('OutStream opened before, value', '');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_FailedRun_Temporary()
    // Streams opened before and after the step: a Codeunit.Run with the record that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'failed run');
        Observer.Expect('OutStream opened before, value', 'new');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_FailedRename_Temporary()
    // Streams opened before and after the step: a Rename to a taken key that fails.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'failed rename');
        Observer.Expect('OutStream opened before, value', 'new');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_RecordRefRoundTrip_Temporary()
    // Streams opened before and after the step: RecordRef.GetTable and SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'recordref');
        Observer.Expect('OutStream opened before, value', 'new');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_StreamAcrossSplit_OtherKeyValidatedByFieldRef_Temporary()
    // Streams opened before and after the step: another key value by a FieldRef and back, then SetTable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StreamSplitCells(Observer, 'fieldref');
        Observer.Expect('OutStream opened before, value', 'new');
        Observer.Expect('OutStream opened before, CalcFields', 'late');
        Observer.Expect('OutStream opened before, write after CalcFields', 'late');
        Observer.Expect('OutStream opened before, Get', 'lateZZ');
        Observer.Expect('InStream opened before', 'new');
        Observer.Expect('OutStream opened after, write after CalcFields', 'neweZZ');
        Observer.Expect('OutStream opened after, CalcFields again', 'new');
        Observer.Expect('InStream opened after', 'new');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRow_ValueAlsoIn_RecordRef()
    // Another holder of the unsaved value: RecordRef.GetTable of the record. CalcFields of one, then both.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        OtherHolderCells(Observer, 'recordref');
        Observer.Expect('CalcFields of the first, first', '-');
        Observer.Expect('CalcFields of the first, second', 'new');
        Observer.Expect('CalcFields of the second, first', 'new');
        Observer.Expect('CalcFields of the second, second', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRow_ValueAlsoIn_Assigned()
    // Another holder of the unsaved value: another record by :=. CalcFields of one, then both.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        OtherHolderCells(Observer, 'assign');
        Observer.Expect('CalcFields of the first, first', '-');
        Observer.Expect('CalcFields of the first, second', 'new');
        Observer.Expect('CalcFields of the second, first', 'new');
        Observer.Expect('CalcFields of the second, second', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRow_ValueAlsoIn_Copied()
    // Another holder of the unsaved value: another record by Copy. CalcFields of one, then both.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        OtherHolderCells(Observer, 'copy');
        Observer.Expect('CalcFields of the first, first', '-');
        Observer.Expect('CalcFields of the first, second', 'new');
        Observer.Expect('CalcFields of the second, first', 'new');
        Observer.Expect('CalcFields of the second, second', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_NoRow_ValueAlsoIn_Variant()
    // Another holder of the unsaved value: a record by way of a Variant. CalcFields of one, then both.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        OtherHolderCells(Observer, 'variant');
        Observer.Expect('CalcFields of the first, first', '-');
        Observer.Expect('CalcFields of the first, second', 'new');
        Observer.Expect('CalcFields of the second, first', 'new');
        Observer.Expect('CalcFields of the second, second', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_EmptyBlob_StreamOpenedBefore()
    // A stream opened on an empty Blob before CalcFields.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EmptyStreamCells(Observer, false);
        Observer.Expect('none OutStream', '-');
        Observer.Expect('none InStream', '');
        Observer.Expect('inserted OutStream', 'ZZ');
        Observer.Expect('inserted InStream', 'ZZ');
        Observer.Expect('get OutStream', 'ZZ');
        Observer.Expect('get InStream', 'ZZ');
        Observer.Expect('filled OutStream', 'ZZd');
        Observer.Expect('filled InStream', 'ZZd');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_EmptyBlob_StreamOpenedBefore_Temporary()
    // A stream opened on an empty Blob before CalcFields.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EmptyStreamCells(Observer, true);
        Observer.Expect('none OutStream', 'ZZ');
        Observer.Expect('none InStream', 'ZZ');
        Observer.Expect('inserted OutStream', '-');
        Observer.Expect('inserted InStream', '');
        Observer.Expect('get OutStream', 'ZZ');
        Observer.Expect('get InStream', 'ZZ');
        Observer.Expect('filled OutStream', 'ZZd');
        Observer.Expect('filled InStream', 'ZZd');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_PageGetRecord_EmptyRow_Direct()
    // The record itself, for comparison.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, '', 'direct');
        Observer.Expect('none, HasValue', 'false');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', '-');
        Observer.Expect('none, stored', '-');
        Observer.Expect('read, HasValue', 'false');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', '-');
        Observer.Expect('read, stored', '-');
        Observer.Expect('load, HasValue', 'false');
        Observer.Expect('load, content', '');
        Observer.Expect('load, CalcFields', '-');
        Observer.Expect('load, stored', '-');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'new');
        Observer.Expect('write, stored', '-');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'new');
        Observer.Expect('load write, stored', '-');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'new');
        Observer.Expect('read load write, stored', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_PageGetRecord_EmptyRow_NeverRun()
    // The page got the record by SetRecord and never ran.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, '', 'never run');
        Observer.Expect('none, HasValue', 'false');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', '-');
        Observer.Expect('none, stored', '-');
        Observer.Expect('read, HasValue', 'false');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', '-');
        Observer.Expect('read, stored', '-');
        Observer.Expect('load, HasValue', 'false');
        Observer.Expect('load, content', '');
        Observer.Expect('load, CalcFields', '-');
        Observer.Expect('load, stored', '-');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'new');
        Observer.Expect('write, stored', '-');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'new');
        Observer.Expect('load write, stored', '-');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'new');
        Observer.Expect('read load write, stored', '-');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure CalcFields_PageGetRecord_EmptyRow_AfterRun()
    // The page did the steps after RunModal ended.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, '', 'after run');
        Observer.Expect('none, HasValue', 'false');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', '-');
        Observer.Expect('none, stored', '-');
        Observer.Expect('read, HasValue', 'false');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', '-');
        Observer.Expect('read, stored', '-');
        Observer.Expect('load, HasValue', 'false');
        Observer.Expect('load, content', '');
        Observer.Expect('load, CalcFields', '-');
        Observer.Expect('load, stored', '-');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'new');
        Observer.Expect('write, stored', '-');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'new');
        Observer.Expect('load write, stored', '-');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'new');
        Observer.Expect('read load write, stored', '-');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure CalcFields_PageGetRecord_EmptyRow_InTrigger()
    // The page did the steps in OnAfterGetCurrRecord.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, '', 'trigger');
        Observer.Expect('none, HasValue', 'false');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', '-');
        Observer.Expect('none, stored', '-');
        Observer.Expect('read, HasValue', 'false');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', '-');
        Observer.Expect('read, stored', '-');
        Observer.Expect('load, HasValue', 'false');
        Observer.Expect('load, content', '');
        Observer.Expect('load, CalcFields', '-');
        Observer.Expect('load, stored', '-');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'new');
        Observer.Expect('write, stored', '-');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'new');
        Observer.Expect('load write, stored', '-');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'new');
        Observer.Expect('read load write, stored', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_PageGetRecord_FilledRow_Direct()
    // The record itself, for comparison.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, 'old', 'direct');
        Observer.Expect('none, HasValue', 'true');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', 'old');
        Observer.Expect('none, stored', 'old');
        Observer.Expect('read, HasValue', 'true');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', 'old');
        Observer.Expect('read, stored', 'old');
        Observer.Expect('load, HasValue', 'true');
        Observer.Expect('load, content', 'old');
        Observer.Expect('load, CalcFields', 'old');
        Observer.Expect('load, stored', 'old');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'old');
        Observer.Expect('write, stored', 'old');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'old');
        Observer.Expect('load write, stored', 'old');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'old');
        Observer.Expect('read load write, stored', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_PageGetRecord_FilledRow_NeverRun()
    // The page got the record by SetRecord and never ran.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, 'old', 'never run');
        Observer.Expect('none, HasValue', 'true');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', 'old');
        Observer.Expect('none, stored', 'old');
        Observer.Expect('read, HasValue', 'true');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', 'old');
        Observer.Expect('read, stored', 'old');
        Observer.Expect('load, HasValue', 'true');
        Observer.Expect('load, content', 'old');
        Observer.Expect('load, CalcFields', 'old');
        Observer.Expect('load, stored', 'old');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'old');
        Observer.Expect('write, stored', 'old');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'old');
        Observer.Expect('load write, stored', 'old');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'old');
        Observer.Expect('read load write, stored', 'old');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure CalcFields_PageGetRecord_FilledRow_AfterRun()
    // The page did the steps after RunModal ended.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, 'old', 'after run');
        Observer.Expect('none, HasValue', 'true');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', 'old');
        Observer.Expect('none, stored', 'old');
        Observer.Expect('read, HasValue', 'true');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', 'old');
        Observer.Expect('read, stored', 'old');
        Observer.Expect('load, HasValue', 'true');
        Observer.Expect('load, content', 'old');
        Observer.Expect('load, CalcFields', 'old');
        Observer.Expect('load, stored', 'old');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'old');
        Observer.Expect('write, stored', 'old');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'old');
        Observer.Expect('load write, stored', 'old');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'old');
        Observer.Expect('read load write, stored', 'old');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure CalcFields_PageGetRecord_FilledRow_InTrigger()
    // The page did the steps in OnAfterGetCurrRecord.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PageCells(Observer, 'old', 'trigger');
        Observer.Expect('none, HasValue', 'true');
        Observer.Expect('none, content', '');
        Observer.Expect('none, CalcFields', 'old');
        Observer.Expect('none, stored', 'old');
        Observer.Expect('read, HasValue', 'true');
        Observer.Expect('read, content', '');
        Observer.Expect('read, CalcFields', 'old');
        Observer.Expect('read, stored', 'old');
        Observer.Expect('load, HasValue', 'true');
        Observer.Expect('load, content', 'old');
        Observer.Expect('load, CalcFields', 'old');
        Observer.Expect('load, stored', 'old');
        Observer.Expect('write, HasValue', 'true');
        Observer.Expect('write, content', 'new');
        Observer.Expect('write, CalcFields', 'old');
        Observer.Expect('write, stored', 'old');
        Observer.Expect('load write, HasValue', 'true');
        Observer.Expect('load write, content', 'new');
        Observer.Expect('load write, CalcFields', 'old');
        Observer.Expect('load write, stored', 'old');
        Observer.Expect('read load write, HasValue', 'true');
        Observer.Expect('read load write, content', 'new');
        Observer.Expect('read load write, CalcFields', 'old');
        Observer.Expect('read load write, stored', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_PageGetRecord_TemporaryPage()
    // The page has a temporary source table with one row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TemporaryPageCells(Observer);
        Observer.Expect('insert, row none', '-');
        Observer.Expect('insert, row get', 'new');
        Observer.Expect('insert, row filled', 'old');
        Observer.Expect('load, row none', '-');
        Observer.Expect('load, row get', 'new');
        Observer.Expect('load, row filled', 'old');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "ALT Blob";
    begin
        CleanUp.Initialize();
        Row.DeleteAll();
    end;

    [ModalPageHandler]
    procedure OkHandler(var Page: TestPage "REC CalcFields Writer Page")
    begin
        Page.OK().Invoke();
    end;

    // none: never inserted; inserted: by the record itself, with an empty Blob; get: stored with an empty Blob, read with Get;
    // filled: stored with 'old', read with Get.
    local procedure StoredWriterCells(var Observer: Codeunit "Probe Observer"; Writer: Text)
    var
        Row: Record "ALT Blob";
        Target: Text;
    begin
        foreach Target in 'none,inserted,get,filled'.Split(',') do
            WriterCell(Observer, Row, Target, Writer);
    end;

    local procedure TemporaryWriterCells(var Observer: Codeunit "Probe Observer"; Writer: Text)
    var
        Row: Record "ALT Blob" temporary;
        Target: Text;
    begin
        foreach Target in 'none,inserted,filled'.Split(',') do
            WriterCell(Observer, Row, Target, Writer);
    end;

    // The Blob after CalcFields: '-' has no value, 'old' is the row's content, 'written' is what the writer wrote.
    local procedure WriterCell(var Observer: Codeunit "Probe Observer"; var Row: Record "ALT Blob"; Target: Text; Writer: Text)
    var
        OS: OutStream;
        Written: Text;
    begin
        Prepare(Row, Target);
        Clear(Row.Data);
        Row.Data.CreateOutStream(OS);
        WriteWith(Writer, OS);
        Written := ContentOf(Row);
        if (Written = '') or (Written = 'old') then
            Error('the writer wrote nothing');
        Row.CalcFields(Data);
        Observer.Observe(Target, StateOf(Row, Written));
    end;

    local procedure StateOf(var Row: Record "ALT Blob"; Written: Text): Text
    begin
        if not Row.Data.HasValue() then
            exit('-');
        if ContentOf(Row) = Written then
            exit('written');
        exit(ContentOf(Row));
    end;

    local procedure ValueOf(var Row: Record "ALT Blob"): Text
    begin
        if not Row.Data.HasValue() then
            exit('-');
        exit(ContentOf(Row));
    end;

    local procedure ContentOf(var Row: Record "ALT Blob") Content: Text
    var
        IS: InStream;
        Part: Text;
    begin
        Row.Data.CreateInStream(IS);
        while not IS.EOS() do begin
            IS.ReadText(Part);
            Content += Part;
        end;
    end;

    local procedure Prepare(var Row: Record "ALT Blob"; Target: Text)
    begin
        Row.Reset();
        Row.DeleteAll();
        Clear(Row);
        Row."Code" := 'A';
        if Target = 'none' then
            exit;
        if Target = 'filled' then
            WriteInto(Row, 'old');
        Row.Insert();
        if Target = 'inserted' then
            exit;
        Clear(Row);
        Row.Get('A');
    end;

    local procedure WriteInto(var Row: Record "ALT Blob"; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Data.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure WriteWith(Writer: Text; var OS: OutStream)
    var
        Source: Record "ALT Blob" temporary;
        DataCompression: Codeunit "Data Compression";
        Base64Convert: Codeunit "Base64 Convert";
        Big: BigText;
        IS: InStream;
        Attribute: XmlAttribute;
        Element: XmlElement;
        Document: XmlDocument;
        Json: JsonObject;
        Output: XmlPort "REC CalcFields Writer XmlPort";
    begin
        WriteInto(Source, 'new');
        Source.Data.CreateInStream(IS);
        case Writer of
            'writetext':
                OS.WriteText('new');
            'write':
                OS.Write('new');
            'bigtext':
                begin
                    Big.AddText('new');
                    Big.Write(OS);
                end;
            'copystream':
                CopyStream(OS, IS);
            'xmlattribute':
                begin
                    Attribute := XmlAttribute.Create('a', 'new');
                    Attribute.WriteTo(OS);
                end;
            'xmlelement':
                begin
                    Element := XmlElement.Create('a', '', 'new');
                    Element.WriteTo(OS);
                end;
            'xmldocument':
                begin
                    Document := XmlDocument.Create();
                    Document.Add(XmlElement.Create('a', '', 'new'));
                    Document.WriteTo(OS);
                end;
            'json':
                begin
                    Json.Add('a', 'new');
                    Json.WriteTo(OS);
                end;
            'gzip':
                DataCompression.GZipCompress(IS, OS);
            'zip':
                begin
                    DataCompression.CreateZipArchive();
                    DataCompression.AddEntry(IS, 'new.txt');
                    DataCompression.SaveZipArchive(OS);
                end;
            'base64':
                Base64Convert.FromBase64('bmV3', OS);
            'report':
                Report.SaveAs(Report::"REC CalcFields Writer Report", '', ReportFormat::Xml, OS);
            'xmlport':
                begin
                    Output.SetDestination(OS);
                    Output.Export();
                end;
            'query':
                Query.SaveAsXml(Query::"REC CalcFields Writer Query", OS);
        end;
    end;

    // A temporary record inserted with an empty Blob gets 'new' by assignment, then the step, then maybe a stream write of 'late'.
    local procedure SplitCells(var Observer: Codeunit "Probe Observer"; Step: Text)
    var
        Row: Record "ALT Blob" temporary;
        Writes: Integer;
    begin
        for Writes := 0 to 2 do begin
            Prepare(Row, 'none');
            Row.Insert();
            AssignNew(Row);
            SplitStep(Row, Step);
            if Writes > 0 then
                WriteInto(Row, 'late');
            if Writes > 1 then
                WriteInto(Row, 'later');
            Row.CalcFields(Data);
            Observer.Observe(StrSubstNo('%1 writes', Writes), ValueOf(Row));
            Row.CalcFields(Data);
            Observer.Observe(StrSubstNo('%1 writes, CalcFields again', Writes), ValueOf(Row));
            Row.Get('A');
            Row.CalcFields(Data);
            Observer.Observe(StrSubstNo('%1 writes, Get', Writes), ValueOf(Row));
        end;
        Prepare(Row, 'none');
        Row.Insert();
        AssignNew(Row);
        SplitStep(Row, Step);
        WriteInto(Row, 'late');
        Row.Modify();
        Row.Get('A');
        Row.CalcFields(Data);
        Observer.Observe('1 writes, Modify', ValueOf(Row));
        Prepare(Row, 'none');
        Row.Insert();
        AssignNew(Row);
        SplitStep(Row, Step);
        Row.Get('A');
        Row.CalcFields(Data);
        Observer.Observe('Get without CalcFields before', ValueOf(Row));
    end;

    // The same with streams that are opened before the step, or that stay open across CalcFields.
    local procedure StreamSplitCells(var Observer: Codeunit "Probe Observer"; Step: Text)
    var
        Row: Record "ALT Blob" temporary;
        OS: OutStream;
        IS: InStream;
        Part: Text;
    begin
        AssignedRow(Row);
        Row.Data.CreateOutStream(OS);
        SplitStep(Row, Step);
        OS.WriteText('late');
        Observer.Observe('OutStream opened before, value', ValueOf(Row));
        Row.CalcFields(Data);
        Observer.Observe('OutStream opened before, CalcFields', ValueOf(Row));
        OS.WriteText('ZZ');
        Observer.Observe('OutStream opened before, write after CalcFields', ValueOf(Row));
        Row.Get('A');
        Row.CalcFields(Data);
        Observer.Observe('OutStream opened before, Get', ValueOf(Row));

        AssignedRow(Row);
        Row.Data.CreateInStream(IS);
        SplitStep(Row, Step);
        WriteInto(Row, 'late');
        Row.CalcFields(Data);
        IS.ReadText(Part);
        Observer.Observe('InStream opened before', Part);

        AssignedRow(Row);
        SplitStep(Row, Step);
        Row.Data.CreateOutStream(OS);
        OS.WriteText('late');
        Row.CalcFields(Data);
        OS.WriteText('ZZ');
        Observer.Observe('OutStream opened after, write after CalcFields', ValueOf(Row));
        Row.CalcFields(Data);
        Observer.Observe('OutStream opened after, CalcFields again', ValueOf(Row));

        AssignedRow(Row);
        SplitStep(Row, Step);
        WriteInto(Row, 'late');
        Row.Data.CreateInStream(IS);
        Row.CalcFields(Data);
        Clear(Part);
        IS.ReadText(Part);
        Observer.Observe('InStream opened after', Part);
    end;

    local procedure AssignedRow(var Row: Record "ALT Blob" temporary)
    begin
        Prepare(Row, 'none');
        Row.Insert();
        AssignNew(Row);
    end;

    // A record that is not stored and another holder of its unsaved value: CalcFields of the one, then the value of both.
    local procedure OtherHolderCells(var Observer: Codeunit "Probe Observer"; Way: Text)
    var
        Row: Record "ALT Blob";
        Other: Record "ALT Blob";
        Ref: RecordRef;
        Holder: Variant;
        Called: Text;
    begin
        foreach Called in 'first,second'.Split(',') do begin
            Prepare(Row, 'none');
            Clear(Other);
            Clear(Ref);
            WriteInto(Row, 'new');
            case Way of
                'recordref':
                    Ref.GetTable(Row);
                'assign':
                    Other := Row;
                'copy':
                    Other.Copy(Row);
                'variant':
                    begin
                        Holder := Row;
                        Other := Holder;
                    end;
            end;
            if Called = 'first' then
                Row.CalcFields(Data)
            else
                if Way = 'recordref' then
                    Ref.Field(3).CalcField()
                else
                    Other.CalcFields(Data);
            if Way = 'recordref' then
                Ref.SetTable(Other);
            Observer.Observe('CalcFields of the ' + Called + ', first', ValueOf(Row));
            Observer.Observe('CalcFields of the ' + Called + ', second', ValueOf(Other));
        end;
    end;

    local procedure AssignNew(var Row: Record "ALT Blob" temporary)
    var
        Source: Record "ALT Blob" temporary;
    begin
        WriteInto(Source, 'new');
        Row.Data := Source.Data;
    end;

    local procedure SplitStep(var Row: Record "ALT Blob" temporary; Step: Text)
    var
        Other: Record "ALT Blob" temporary;
        Ref: RecordRef;
        Field: FieldRef;
        Position: Text;
    begin
        case Step of
            'key':
                begin
                    Row."Code" := 'B';
                    Row."Code" := 'A';
                end;
            'validate':
                begin
                    Row.Validate("Code", 'B');
                    Row.Validate("Code", 'A');
                end;
            'evaluate':
                begin
                    Evaluate(Row."Code", 'B');
                    Evaluate(Row."Code", 'A');
                end;
            'position':
                begin
                    Position := Row.GetPosition(false);
                    Other."Code" := 'B';
                    Row.SetPosition(Other.GetPosition(false));
                    Row.SetPosition(Position);
                end;
            'failed insert':
                if Row.Insert() then;
            'failed run':
                begin
                    Commit();
                    if Codeunit.Run(Codeunit::"REC CalcFields Failing Run", Row) then;
                end;
            'failed rename':
                begin
                    Other.Copy(Row, true);
                    Other."Code" := 'B';
                    Other.Insert();
                    Commit();
                    asserterror Row.Rename('B');
                end;
            'recordref':
                begin
                    Ref.GetTable(Row);
                    Ref.SetTable(Row);
                end;
            'fieldref':
                begin
                    Ref.GetTable(Row);
                    Field := Ref.Field(1);
                    Field.Validate('B');
                    Field.Validate('A');
                    Ref.SetTable(Row);
                end;
        end;
    end;

    // An InStream or an OutStream opened on the empty Blob before CalcFields: what is written after it, read after it.
    local procedure EmptyStreamCells(var Observer: Codeunit "Probe Observer"; IsTemporary: Boolean)
    var
        Stored: Record "ALT Blob";
        Temp: Record "ALT Blob" temporary;
        Target: Text;
    begin
        foreach Target in 'none,inserted,get,filled'.Split(',') do
            if IsTemporary then
                EmptyStreamCell(Observer, Temp, Target)
            else
                EmptyStreamCell(Observer, Stored, Target);
    end;

    local procedure EmptyStreamCell(var Observer: Codeunit "Probe Observer"; var Row: Record "ALT Blob"; Target: Text)
    var
        OS: OutStream;
        IS: InStream;
        Part: Text;
    begin
        Prepare(Row, Target);
        Clear(Row.Data);
        Row.Data.CreateOutStream(OS);
        Row.CalcFields(Data);
        OS.WriteText('ZZ');
        Observer.Observe(Target + ' OutStream', ValueOf(Row));
        Prepare(Row, Target);
        Clear(Row.Data);
        Row.Data.CreateInStream(IS);
        Row.CalcFields(Data);
        WriteInto(Row, 'ZZ');
        IS.ReadText(Part);
        Observer.Observe(Target + ' InStream', Part);
    end;

    // The record GetRecord gave, before and after CalcFields. The page did the steps on its Rec and saved nothing.
    local procedure PageCells(var Observer: Codeunit "Probe Observer"; Stored: Text; How: Text)
    var
        Row: Record "ALT Blob";
        Given: Record "ALT Blob";
        Steps: Text;
    begin
        foreach Steps in 'none,read,load,write,load write,read load write'.Split(',') do begin
            if Stored = '' then
                Prepare(Row, 'get')
            else
                Prepare(Row, 'filled');
            Commit();
            Clear(Given);
            GetFromPage(Row, Given, Steps, How);
            Observer.Observe(Steps + ', HasValue', Format(Given.Data.HasValue(), 0, 9));
            Observer.Observe(Steps + ', content', ContentOf(Given));
            Given.CalcFields(Data);
            Observer.Observe(Steps + ', CalcFields', ValueOf(Given));
            Given.Get('A');
            Given.CalcFields(Data);
            Observer.Observe(Steps + ', stored', ValueOf(Given));
        end;
    end;

    local procedure GetFromPage(var Row: Record "ALT Blob"; var Given: Record "ALT Blob"; Steps: Text; How: Text)
    var
        WriterPage: Page "REC CalcFields Writer Page";
    begin
        if How = 'direct' then begin
            Given.Get('A');
            if Steps in ['load', 'load write', 'read load write'] then
                Given.CalcFields(Data);
            if Steps.Contains('write') then
                WriteInto(Given, 'new');
            exit;
        end;
        WriterPage.SetRecord(Row);
        case How of
            'never run':
                WriterPage.DoSteps(Steps);
            'after run':
                begin
                    WriterPage.RunModal();
                    WriterPage.DoSteps(Steps);
                end;
            'trigger':
                begin
                    WriterPage.SetStepsInTrigger(Steps);
                    WriterPage.RunModal();
                end;
        end;
        WriterPage.GetRecord(Given);
    end;

    // The page's temporary row holds 'new'; the row under the key in the database is missing, empty or holds 'old'.
    local procedure TemporaryPageCells(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "ALT Blob";
        Given: Record "ALT Blob";
        TemporaryPage: Page "REC CalcFields Temporary Page";
        Steps: Text;
        Target: Text;
    begin
        foreach Steps in 'insert,load'.Split(',') do
            foreach Target in 'none,get,filled'.Split(',') do begin
                Prepare(Row, Target);
                Clear(TemporaryPage);
                TemporaryPage.Fill(Steps);
                Clear(Given);
                TemporaryPage.GetRecord(Given);
                Given.CalcFields(Data);
                Observer.Observe(Steps + ', row ' + Target, ValueOf(Given));
            end;
    end;
}
