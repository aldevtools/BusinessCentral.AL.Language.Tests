// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 50001 "ALT Shape 01"; ports and cell table of XPVTWTests.Codeunit.al
//   (xmlport 75136 "XP VTW Columns", xmlport 75137 "XP VTW Fields", table 75135 "XP VTW Cell")
// Probe (values pinned): al-runner issue 11925. An empty line in a Format = VariableText import that is not the first line, or not only
// the first: between two records, at the end after the last record's line end, and alone. The first-line case with a required second
// field is pinned in Y83XpMiscTests.al (VariableText_ImportValueCount_1).
// BC versions: 27-29

// local object: a field port with an optional second column (MinOccurs = Zero) is under test; those of XPVTWTests require every one.
xmlport 68810 "XPEL Optional Field"
{
    Format = VariableText;
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                UseTemporary = true;

                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { MinOccurs = Zero; }
            }
        }
    }

    procedure Rows(var Result: Record "ALT Shape 01" temporary)
    begin
        Result.Copy(Row, true);
    end;
}

codeunit 68811 "XPEL Empty Line Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Crlf() Result: Text
    var
        Cr: Char;
        Lf: Char;
    begin
        Cr := 13;
        Lf := 10;
        Result := Format(Cr) + Format(Lf);
    end;

    local procedure Source(var Blob: Record "ALT Blob" temporary; Doc: Text; var InStr: InStream)
    var
        OutStr: OutStream;
    begin
        Blob.DeleteAll();
        Blob.Init();
        Blob.Code := 'SRC';
        Blob.Data.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(Doc);
        Blob.Insert();
        Blob.Data.CreateInStream(InStr, TextEncoding::UTF8);
    end;

    // line/column=[value] for every value the column port assigned
    local procedure Columns(Doc: Text) Result: Text
    var
        Blob: Record "ALT Blob" temporary;
        Cell: Record "XP VTW Cell" temporary;
        Port: XmlPort "XP VTW Columns";
        InStr: InStream;
    begin
        Source(Blob, Doc, InStr);
        Port.SetSource(InStr);
        Port.Import();
        Port.Cells(Cell);
        if Cell.FindSet() then
            repeat
                Result += Format(Cell.LineNo) + '/' + Format(Cell.ColNo) + '=[' + Cell.Value + '];';
            until Cell.Next() = 0;
    end;

    local procedure RequiredImport(Doc: Text)
    var
        Blob: Record "ALT Blob" temporary;
        Port: XmlPort "XP VTW Fields";
        InStr: InStream;
    begin
        Source(Blob, Doc, InStr);
        Port.SetSource(InStr);
        Port.Import();
    end;

    local procedure OptionalImport(Doc: Text) Result: Text
    var
        Blob: Record "ALT Blob" temporary;
        Row: Record "ALT Shape 01" temporary;
        Port: XmlPort "XPEL Optional Field";
        InStr: InStream;
    begin
        Source(Blob, Doc, InStr);
        Port.SetSource(InStr);
        Port.Import();
        Port.Rows(Row);
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + '=[' + Row.Name + '];';
            until Row.Next() = 0;
    end;

    [Test]
    procedure VarText_ColumnPort_EmptyLineBetween_IsARecordWithOneEmptyColumn()
    // CLAIM: an empty line between two records is a record whose first column is assigned an empty value; the later record is the third.
    begin
        Initialize();
        Observer.Observe('cells', Columns('a,b' + Crlf() + Crlf() + 'c,d' + Crlf()));
        Observer.Expect('cells', '1/1=[a];1/2=[b];2/1=[];3/1=[c];3/2=[d];');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_ColumnPort_SecondLineEndAtTheEnd_AddsARecord()
    // CLAIM: one line end after the last record adds no record; a second one adds a record with an empty first column.
    begin
        Initialize();
        Observer.Observe('one line end', Columns('a,b' + Crlf()));
        Observer.Observe('two line ends', Columns('a,b' + Crlf() + Crlf()));
        Observer.Expect('one line end', '1/1=[a];1/2=[b];');
        Observer.Expect('two line ends', '1/1=[a];1/2=[b];2/1=[];');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_ColumnPort_OnlyALineEnd_IsOneRecord()
    // CLAIM: a document that is one CR/LF imports one record with an empty first column.
    begin
        Initialize();
        Observer.Observe('cells', Columns(Crlf()));
        Observer.Expect('cells', '1/1=[];');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_ColumnPort_LineOfSpaces_IsLikeAnEmptyLine()
    // CLAIM: a line of three spaces between two records assigns the first column an empty value.
    begin
        Initialize();
        Observer.Observe('cells', Columns('a,b' + Crlf() + '   ' + Crlf() + 'c,d' + Crlf()));
        Observer.Expect('cells', '1/1=[a];1/2=[b];2/1=[];3/1=[c];3/2=[d];');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_RequiredSecondField_EmptyLineBetween_Fails()
    // CLAIM: with a second field element that must occur, an empty line between two records fails as a missing element.
    begin
        Initialize();
        asserterror RequiredImport('1,one' + Crlf() + Crlf() + '2,two' + Crlf());
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Element <Name> is expected by Min Occurs value: Once. Element received: <Row>.');
        Observer.Expect('error|code', 'XmlPortMetadata');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_RequiredSecondField_SecondLineEndAtTheEnd_Fails()
    // CLAIM: with a second field element that must occur, two line ends after the last record fail as a missing element.
    begin
        Initialize();
        asserterror RequiredImport('1,one' + Crlf() + Crlf());
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The Element <Name> is expected by Min Occurs value: Once. Element received: <Row>.');
        Observer.Expect('error|code', 'XmlPortMetadata');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_OptionalSecondField_EmptyLineBetween_ImportsADefaultRow()
    // CLAIM: with an optional second field, an empty line between two records imports a row with Integer 0 and an empty Name.
    begin
        Initialize();
        Observer.Observe('rows', OptionalImport('1,one' + Crlf() + Crlf() + '2,two' + Crlf()));
        Observer.Expect('rows', '0=[];1=[one];2=[two];');
        Observer.Verify();
    end;

    [Test]
    procedure VarText_OptionalSecondField_TwoEmptyLines_HitTheSameKey()
    // CLAIM: with an optional second field, two empty lines in a row insert the default key twice and the import fails.
    begin
        Initialize();
        asserterror OptionalImport('1,one' + Crlf() + Crlf() + Crlf() + '2,two' + Crlf());
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The record in table ALT Shape 01 already exists. Identification fields and values: Id=''0''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    // removes only the rows this codeunit creates (definition code XPEL)
    local procedure Initialize()
    begin
        CleanDataExch();
    end;

    local procedure CleanDataExch()
    var
        DataExch: Record "Data Exch.";
        DataExchDef: Record "Data Exch. Def";
        DataExchField: Record "Data Exch. Field";
        DataExchLineDef: Record "Data Exch. Line Def";
    begin
        DataExchField.SetRange("Data Exch. Line Def Code", 'XPEL');
        DataExchField.DeleteAll();
        DataExch.SetRange("Data Exch. Def Code", 'XPEL');
        DataExch.DeleteAll();
        DataExchLineDef.SetRange("Data Exch. Def Code", 'XPEL');
        DataExchLineDef.DeleteAll();
        DataExchDef.SetRange(Code, 'XPEL');
        DataExchDef.DeleteAll();
    end;

    [Test]
    procedure VarText_DataExchImport_EmptyLine_TakesALineNumberAndStoresNoFields()
    // CLAIM: Data Exch.ImportToDataExch through Data Exch. Import - CSV stores no field for an empty line but counts it: the record
    // after it has Line No. 3.
    var
        DataExch: Record "Data Exch.";
        DataExchDef: Record "Data Exch. Def";
        DataExchField: Record "Data Exch. Field";
        DataExchLineDef: Record "Data Exch. Line Def";
        OutStr: OutStream;
        Result: Text;
    begin
        Initialize();
        CleanDataExch();
        DataExchDef.Init();
        DataExchDef.Code := 'XPEL';
        DataExchDef."File Type" := DataExchDef."File Type"::"Variable Text";
        DataExchDef."Column Separator" := DataExchDef."Column Separator"::Semicolon;
        DataExchDef."File Encoding" := DataExchDef."File Encoding"::"UTF-8";
        DataExchDef."Reading/Writing XMLport" := Xmlport::"Data Exch. Import - CSV";
        DataExchDef.Insert();
        DataExchLineDef.Init();
        DataExchLineDef."Data Exch. Def Code" := DataExchDef.Code;
        DataExchLineDef.Code := 'XPEL';
        DataExchLineDef."Column Count" := 2;
        DataExchLineDef.Insert();
        DataExch.Init();
        DataExch."Data Exch. Def Code" := DataExchDef.Code;
        DataExch."Data Exch. Line Def Code" := 'XPEL';
        DataExch."File Content".CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText('a;b' + Crlf() + Crlf() + 'c;d' + Crlf());
        DataExch.Insert(true);

        DataExch.ImportToDataExch(DataExchDef);

        DataExchField.SetRange("Data Exch. No.", DataExch."Entry No.");
        if DataExchField.FindSet() then
            repeat
                Result += Format(DataExchField."Line No.") + '/' + Format(DataExchField."Column No.") + '=[' + DataExchField.Value + '];';
            until DataExchField.Next() = 0;
        Observer.Observe('fields', Result);
        CleanDataExch();
        Observer.Expect('fields', '1/1=[a];1/2=[b];3/1=[c];3/2=[d];');
        Observer.Verify();
    end;
}
