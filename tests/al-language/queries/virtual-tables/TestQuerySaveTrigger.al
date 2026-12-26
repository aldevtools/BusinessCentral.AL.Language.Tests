// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-saveascsv-method
// Scope: in-scope
// Facts: a save of a query (SaveAsXml, SaveAsCsv, SaveAsJson, on a variable and static) runs OnBeforeOpen. Its filters
//        apply to the file, its error ends the save. Over a virtual table the save writes the file of a query without rows
//        and then answers No, or raises when the result is not used.
// Probe: every literal below was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

table 61950 "VTQ Save Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 61892 "VTQ Save Trigger Count"
{
    SingleInstance = true;

    var
        Runs: Integer;

    procedure Mark()
    begin
        Runs += 1;
    end;

    procedure Clear()
    begin
        Runs := 0;
    end;

    procedure Count(): Integer
    begin
        exit(Runs);
    end;
}

query 61960 "VTQ Save Virtual"
{
    elements
    {
        dataitem(Numbers; Integer)
        {
            column(No; Number) { }
            column(Twice; Number) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        TriggerCount.Mark();
    end;

    var
        TriggerCount: Codeunit "VTQ Save Trigger Count";
}

query 61961 "VTQ Save Filtering"
{
    elements
    {
        dataitem(Rows; "VTQ Save Row")
        {
            column(Id; Id) { }
            column(Name; Name) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        TriggerCount.Mark();
        CurrQuery.SetRange(Id, 2);
    end;

    var
        TriggerCount: Codeunit "VTQ Save Trigger Count";
}

query 61962 "VTQ Save Failing"
{
    elements
    {
        dataitem(Rows; "VTQ Save Row")
        {
            column(Id; Id) { }
            column(Name; Name) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        TriggerCount.Mark();
        Error('boom');
    end;

    var
        TriggerCount: Codeunit "VTQ Save Trigger Count";
}

query 61963 "VTQ Field Before Open"
{
    elements
    {
        dataitem(Fields; Field)
        {
            column(No; "No.") { }
        }
    }

    trigger OnBeforeOpen()
    begin
    end;
}

query 61964 "VTQ Field Joined"
{
    elements
    {
        dataitem(Rows; "VTQ Save Row")
        {
            column(Id; Id) { }
            dataitem(Fields; Field)
            {
                SqlJoinType = CrossJoin;
                column(No; "No.") { }
            }
        }
    }
}

codeunit 61891 "Query Save Trigger"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TriggerCount: Codeunit "VTQ Save Trigger Count";

    local procedure Start()
    var
        Row: Record "VTQ Save Row";
    begin
        TriggerCount.Clear();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'ONE';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'TWO';
        Row.Insert();
        Commit();
        ClearLastError();
    end;

    local procedure FileText(var TempBlob: Codeunit "Temp Blob") Text: Text
    var
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Text);
    end;

    local procedure CheckFile(var TempBlob: Codeunit "Temp Blob"; Length: Integer; Part: Text)
    begin
        Assert.AreEqual(Length, TempBlob.Length(), 'length of the file');
        Assert.IsTrue(FileText(TempBlob).Contains(Part), 'the file holds ' + Part);
    end;

    local procedure CheckRefusedSave(Saved: Boolean; var TempBlob: Codeunit "Temp Blob"; Length: Integer; Part: Text)
    begin
        Assert.IsFalse(Saved, 'the save answers No');
        Assert.AreEqual(1, TriggerCount.Count(), 'runs of OnBeforeOpen');
        Assert.AreEqual(VirtualRefusal(), GetLastErrorText(), 'the error');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the error');
        CheckFile(TempBlob, Length, Part);
    end;

    local procedure CheckRaisedSave(var TempBlob: Codeunit "Temp Blob"; Error: Text; Length: Integer; Part: Text)
    begin
        Assert.AreEqual(1, TriggerCount.Count(), 'runs of OnBeforeOpen');
        Assert.AreEqual(Error, GetLastErrorText(), 'the error');
        CheckFile(TempBlob, Length, Part);
    end;

    local procedure CheckFailedSave(Saved: Boolean; var TempBlob: Codeunit "Temp Blob"; Length: Integer; Part: Text)
    begin
        Assert.IsFalse(Saved, 'the save answers No');
        CheckRaisedSave(TempBlob, 'boom', Length, Part);
    end;

    local procedure CheckFilteredSave(Saved: Boolean; var TempBlob: Codeunit "Temp Blob"; Part: Text)
    begin
        Assert.IsTrue(Saved, 'the save answers Yes');
        Assert.AreEqual(1, TriggerCount.Count(), 'runs of OnBeforeOpen');
        Assert.IsTrue(FileText(TempBlob).Contains(Part), 'the file holds ' + Part);
        Assert.IsFalse(FileText(TempBlob).Contains('ONE'), 'the row the trigger filtered out');
    end;

    local procedure VirtualRefusal(): Text
    begin
        exit('A query cannot be based on a virtual table. Please contact your system administrator.');
    end;

    [Test]
    procedure VirtualTable_Xml_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckRefusedSave(Q.SaveAsXml(Out), TempBlob, 813, '</xs:schema>');
    end;

    [Test]
    procedure VirtualTable_Xml_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsXml(Out);
        CheckRaisedSave(TempBlob, VirtualRefusal(), 813, '</xs:schema>');
    end;

    [Test]
    procedure TriggerFilter_Xml_AppliesToTheFile()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Q.SaveAsXml(Out), TempBlob, '<Id>2</Id>');
    end;

    [Test]
    procedure TriggerError_Xml_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Failing";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFailedSave(Q.SaveAsXml(Out), TempBlob, 815, '</xs:schema>');
    end;

    [Test]
    procedure TriggerError_Xml_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Failing";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsXml(Out);
        CheckRaisedSave(TempBlob, 'boom', 815, '</xs:schema>');
    end;

    [Test]
    procedure VirtualTable_Csv_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckRefusedSave(Q.SaveAsCsv(Out), TempBlob, 10, 'No,Twice');
    end;

    [Test]
    procedure VirtualTable_Csv_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsCsv(Out);
        CheckRaisedSave(TempBlob, VirtualRefusal(), 10, 'No,Twice');
    end;

    [Test]
    procedure TriggerFilter_Csv_AppliesToTheFile()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Q.SaveAsCsv(Out), TempBlob, '2,TWO');
    end;

    [Test]
    procedure TriggerError_Csv_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Failing";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFailedSave(Q.SaveAsCsv(Out), TempBlob, 9, 'Id,Name');
    end;

    [Test]
    procedure VirtualTable_CsvSemicolon_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckRefusedSave(Q.SaveAsCsv(Out, 1, ';'), TempBlob, 10, 'No;Twice');
    end;

    [Test]
    procedure VirtualTable_CsvSemicolon_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsCsv(Out, 1, ';');
        CheckRaisedSave(TempBlob, VirtualRefusal(), 10, 'No;Twice');
    end;

    [Test]
    procedure TriggerFilter_CsvSemicolon_AppliesToTheFile()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Q.SaveAsCsv(Out, 1, ';'), TempBlob, '2;TWO');
    end;

    [Test]
    procedure VirtualTable_Json_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckRefusedSave(Q.SaveAsJson(Out), TempBlob, 1, '[');
    end;

    [Test]
    procedure VirtualTable_Json_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsJson(Out);
        CheckRaisedSave(TempBlob, VirtualRefusal(), 1, '[');
    end;

    [Test]
    procedure TriggerFilter_Json_AppliesToTheFile()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Q.SaveAsJson(Out), TempBlob, '[{"Id":2,"Name":"TWO"}]');
    end;

    [Test]
    procedure TriggerError_Json_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Failing";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFailedSave(Q.SaveAsJson(Out), TempBlob, 1, '[');
    end;

    [Test]
    procedure TriggerError_Json_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Failing";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsJson(Out);
        CheckRaisedSave(TempBlob, 'boom', 1, '[');
    end;

    [Test]
    procedure VirtualTable_StaticXml_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckRefusedSave(Query.SaveAsXml(Query::"VTQ Save Virtual", Out), TempBlob, 813, '</xs:schema>');
    end;

    [Test]
    procedure VirtualTable_StaticXml_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Query.SaveAsXml(Query::"VTQ Save Virtual", Out);
        CheckRaisedSave(TempBlob, VirtualRefusal(), 813, '</xs:schema>');
    end;

    [Test]
    procedure TriggerFilter_StaticXml_AppliesToTheFile()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Query.SaveAsXml(Query::"VTQ Save Filtering", Out), TempBlob, '<Id>2</Id>');
    end;

    [Test]
    procedure TriggerError_StaticXml_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFailedSave(Query.SaveAsXml(Query::"VTQ Save Failing", Out), TempBlob, 815, '</xs:schema>');
    end;

    [Test]
    procedure VirtualTable_StaticCsv_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckRefusedSave(Query.SaveAsCsv(Query::"VTQ Save Virtual", Out), TempBlob, 10, 'No,Twice');
    end;

    [Test]
    procedure VirtualTable_StaticCsv_ResultDropped_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Query.SaveAsCsv(Query::"VTQ Save Virtual", Out);
        CheckRaisedSave(TempBlob, VirtualRefusal(), 10, 'No,Twice');
    end;

    [Test]
    procedure TriggerFilter_StaticCsv_AppliesToTheFile()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Query.SaveAsCsv(Query::"VTQ Save Filtering", Out), TempBlob, '2,TWO');
    end;

    [Test]
    procedure TriggerError_StaticCsv_ResultUsed_AnswersNo()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFailedSave(Query.SaveAsCsv(Query::"VTQ Save Failing", Out), TempBlob, 9, 'Id,Name');
    end;

    [Test]
    procedure VirtualTable_CsvFormatZero_DoesNotRunTheTrigger()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Assert.IsFalse(Q.SaveAsCsv(Out, 0, ''), 'the save answers No');
        Assert.AreEqual(0, TriggerCount.Count(), 'runs of OnBeforeOpen');
        Assert.AreEqual(0, TempBlob.Length(), 'length of the file');
    end;

    [Test]
    procedure VirtualTable_SetRangeBeforeSave_FilterStays()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Virtual";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(No, 1);
        CheckRefusedSave(Q.SaveAsCsv(Out), TempBlob, 10, 'No,Twice');
        Assert.AreEqual('1', Q.GetFilter(No), 'the filter after the save');
    end;

    [Test]
    procedure TriggerFilter_StaysOnTheVariable()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        CheckFilteredSave(Q.SaveAsCsv(Out), TempBlob, '2,TWO');
        Assert.AreEqual('2', Q.GetFilter(Id), 'the filter after the save');
    end;

    [Test]
    procedure TriggerFilter_ReplacesTheCallersFilter()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(Id, 1);
        CheckFilteredSave(Q.SaveAsCsv(Out), TempBlob, '2,TWO');
        Assert.AreEqual('2', Q.GetFilter(Id), 'the filter after the save');
    end;

    [Test]
    procedure TriggerRuns_OncePerSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Assert.IsTrue(Q.SaveAsCsv(Out), 'first save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'second save');
        Assert.AreEqual(2, TriggerCount.Count(), 'runs of OnBeforeOpen');
    end;

    [Test]
    procedure SaveThenOpen_RunsTheTriggerAgain()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Save Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Assert.IsTrue(Q.Open(), 'open');
        Assert.IsTrue(Q.Read(), 'read');
        Assert.AreEqual(2, Q.Id, 'the row the trigger left');
        Assert.AreEqual(2, TriggerCount.Count(), 'runs of OnBeforeOpen');
    end;

    [Test]
    procedure FieldTable_EmptyTrigger_OpenRefused()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Field Before Open";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.Open();
        Assert.AreEqual(VirtualRefusal(), GetLastErrorText(), 'the refusal of Open');
    end;

    [Test]
    procedure FieldTable_JoinedBelowATable_OpenRefused()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Field Joined";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        asserterror Q.Open();
        Assert.AreEqual(VirtualRefusal(), GetLastErrorText(), 'the refusal of Open');
    end;
}
