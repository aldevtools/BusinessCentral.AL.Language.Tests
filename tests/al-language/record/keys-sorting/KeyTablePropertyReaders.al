// Pins what each reader of the "Key" virtual table shows for Clustered, Enabled and SQLIndex: a record, a page control,
// an XMLport field element, a report column, a lookup and an exist CalcFormula; and that a query over "Key" cannot be opened
// (AL Runner issues 11181 and 8583). The tables declare their own keys, because the keys are what is under test.
// The report, lookup and exist readers read keys 1 to 3 only; the record, page and XMLport readers read every key.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-table-keys
// local object: the test enumerates the table's keys.

table 83317 "LT KeyRead Pk"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(K2; A, B) { SQLIndex = B, A; }
        key(K3; B) { Enabled = false; }
    }
}

table 83318 "LT KeyRead Other"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = false; }
        key(K2; A) { Clustered = true; }
        key(K3; B) { Enabled = false; }
    }
}

table 83319 "LT KeyRead Quoted"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Code[10]) { }
        field(3; "Amount, LCY"; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(K2; "Amount, LCY", Name) { SQLIndex = Name, "Amount, LCY"; }
        key(K3; Name) { Enabled = false; }
    }
}

table 83320 "LT KeyRead Flow"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; TableNo; Integer) { }
        field(2; KeyNo; Integer) { }
        field(3; LClustered; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Key".Clustered where(TableNo = field(TableNo), "No." = field(KeyNo)));
        }
        field(4; LEnabled; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Key".Enabled where(TableNo = field(TableNo), "No." = field(KeyNo)));
        }
        field(5; LSqlIndex; Text[250])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Key".SQLIndex where(TableNo = field(TableNo), "No." = field(KeyNo)));
        }
        field(6; ClusteredYes; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("Key" where(TableNo = field(TableNo), "No." = field(KeyNo), Clustered = const(true)));
        }
        field(7; ClusteredNo; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("Key" where(TableNo = field(TableNo), "No." = field(KeyNo), Clustered = const(false)));
        }
        field(8; EnabledYes; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("Key" where(TableNo = field(TableNo), "No." = field(KeyNo), Enabled = const(true)));
        }
        field(9; EnabledNo; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("Key" where(TableNo = field(TableNo), "No." = field(KeyNo), Enabled = const(false)));
        }
    }

    keys
    {
        key(PK; TableNo, KeyNo) { }
    }
}

table 83321 "LT KeyRead Blob"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

page 83344 "LT KeyRead Keys"
{
    PageType = List;
    SourceTable = "Key";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(IsClustered; Rec.Clustered) { ApplicationArea = All; }
                field(IsEnabled; Rec.Enabled) { ApplicationArea = All; }
                field(SqlIdx; Rec.SQLIndex) { ApplicationArea = All; }
            }
        }
    }
}

query 83300 "LT KeyRead Keys"
{
    QueryType = Normal;

    elements
    {
        dataitem(KeyRow; "Key")
        {
            column(TableNo; TableNo) { }
            column(No; "No.") { }
            column(IsClustered; Clustered) { }
            column(IsEnabled; Enabled) { }
            column(SqlIdx; SQLIndex) { }
        }
    }
}

xmlport 83300 "LT KeyRead Keys"
{
    Direction = Export;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(KeyRow; "Key")
            {
                fieldelement(No; KeyRow."No.") { }
                fieldelement(C; KeyRow.Clustered) { }
                fieldelement(E; KeyRow.Enabled) { }
                fieldelement(S; KeyRow.SQLIndex) { }
            }
        }
    }
}

report 83300 "LT KeyRead Keys"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(KeyRow; "Key")
        {
            column(No; "No.") { }
            column(IsClustered; Clustered) { }
            column(IsEnabled; Enabled) { }
            column(SqlIdx; SQLIndex) { }
        }
    }
}

codeunit 83301 "LT KeyRead Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Record_PrimaryClustered()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|B,A][3|No|No|][4|No|Yes|$systemId]', RecordRows(Database::"LT KeyRead Pk"), 'Record');
    end;

    [Test]
    procedure Page_PrimaryClustered()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|B,A][3|No|No|][4|No|Yes|$systemId]', PageRows(Database::"LT KeyRead Pk"), 'Page');
    end;

    [Test]
    procedure XmlPort_PrimaryClustered()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|B,A][3|No|No|][4|No|Yes|$systemId]', XmlPortRows(Database::"LT KeyRead Pk"), 'XmlPort');
    end;

    [Test]
    procedure Report_PrimaryClustered()
    begin
        Assert.AreEqual('[1|True|True|][2|False|True|B,A][3|False|False|]', ReportRows(Database::"LT KeyRead Pk"), 'Report');
    end;

    [Test]
    procedure Lookup_PrimaryClustered()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|B,A][3|No|No|]', LookupRows(Database::"LT KeyRead Pk"), 'Lookup');
    end;

    [Test]
    procedure Exist_PrimaryClustered()
    begin
        Assert.AreEqual('[1|Yes|No|Yes|No][2|No|Yes|Yes|No][3|No|Yes|No|Yes]', ExistRows(Database::"LT KeyRead Pk"), 'Exist');
    end;

    [Test]
    procedure Query_PrimaryClustered()
    var
        Keys: Query "LT KeyRead Keys";
    begin
        Keys.SetRange(TableNo, Database::"LT KeyRead Pk");
        asserterror Keys.Open();
        Assert.AreEqual('A query cannot be based on a virtual table. Please contact your system administrator.', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure Record_AnotherKeyClustered()
    begin
        Assert.AreEqual('[1|No|Yes|][2|Yes|Yes|][3|No|No|][4|No|Yes|$systemId]', RecordRows(Database::"LT KeyRead Other"), 'Record');
    end;

    [Test]
    procedure Page_AnotherKeyClustered()
    begin
        Assert.AreEqual('[1|No|Yes|][2|Yes|Yes|][3|No|No|][4|No|Yes|$systemId]', PageRows(Database::"LT KeyRead Other"), 'Page');
    end;

    [Test]
    procedure XmlPort_AnotherKeyClustered()
    begin
        Assert.AreEqual('[1|No|Yes|][2|Yes|Yes|][3|No|No|][4|No|Yes|$systemId]', XmlPortRows(Database::"LT KeyRead Other"), 'XmlPort');
    end;

    [Test]
    procedure Report_AnotherKeyClustered()
    begin
        Assert.AreEqual('[1|False|True|][2|True|True|][3|False|False|]', ReportRows(Database::"LT KeyRead Other"), 'Report');
    end;

    [Test]
    procedure Lookup_AnotherKeyClustered()
    begin
        Assert.AreEqual('[1|No|Yes|][2|Yes|Yes|][3|No|No|]', LookupRows(Database::"LT KeyRead Other"), 'Lookup');
    end;

    [Test]
    procedure Exist_AnotherKeyClustered()
    begin
        Assert.AreEqual('[1|No|Yes|Yes|No][2|Yes|No|Yes|No][3|No|Yes|No|Yes]', ExistRows(Database::"LT KeyRead Other"), 'Exist');
    end;

    [Test]
    procedure Query_AnotherKeyClustered()
    var
        Keys: Query "LT KeyRead Keys";
    begin
        Keys.SetRange(TableNo, Database::"LT KeyRead Other");
        asserterror Keys.Open();
        Assert.AreEqual('A query cannot be based on a virtual table. Please contact your system administrator.', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure Record_QuotedName()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|Name,"Amount, LCY"][3|No|No|][4|No|Yes|$systemId]', RecordRows(Database::"LT KeyRead Quoted"), 'Record');
    end;

    [Test]
    procedure Page_QuotedName()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|Name,"Amount, LCY"][3|No|No|][4|No|Yes|$systemId]', PageRows(Database::"LT KeyRead Quoted"), 'Page');
    end;

    [Test]
    procedure XmlPort_QuotedName()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|Name,"Amount, LCY"][3|No|No|][4|No|Yes|$systemId]', XmlPortRows(Database::"LT KeyRead Quoted"), 'XmlPort');
    end;

    [Test]
    procedure Report_QuotedName()
    begin
        Assert.AreEqual('[1|True|True|][2|False|True|Name,"Amount, LCY"][3|False|False|]', ReportRows(Database::"LT KeyRead Quoted"), 'Report');
    end;

    [Test]
    procedure Lookup_QuotedName()
    begin
        Assert.AreEqual('[1|Yes|Yes|][2|No|Yes|Name,"Amount, LCY"][3|No|No|]', LookupRows(Database::"LT KeyRead Quoted"), 'Lookup');
    end;

    [Test]
    procedure Exist_QuotedName()
    begin
        Assert.AreEqual('[1|Yes|No|Yes|No][2|No|Yes|Yes|No][3|No|Yes|No|Yes]', ExistRows(Database::"LT KeyRead Quoted"), 'Exist');
    end;

    [Test]
    procedure Query_QuotedName()
    var
        Keys: Query "LT KeyRead Keys";
    begin
        Keys.SetRange(TableNo, Database::"LT KeyRead Quoted");
        asserterror Keys.Open();
        Assert.AreEqual('A query cannot be based on a virtual table. Please contact your system administrator.', GetLastErrorText(), 'text');
    end;

    // [No.|Clustered|Enabled|SQLIndex] for each row
    local procedure RecordRows(No: Integer) Result: Text
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, No);
        if KeyRow.FindSet() then
            repeat
                Result += StrSubstNo('[%1|%2|%3|%4]', KeyRow."No.", KeyRow.Clustered, KeyRow.Enabled, KeyRow.SQLIndex);
            until KeyRow.Next() = 0;
    end;

    local procedure PageRows(No: Integer) Result: Text
    var
        Keys: TestPage "LT KeyRead Keys";
    begin
        Keys.OpenView();
        Keys.Filter.SetFilter(TableNo, Format(No));
        if Keys.First() then
            repeat
                Result += StrSubstNo('[%1|%2|%3|%4]', Keys."No.".Value(), Keys.IsClustered.Value(), Keys.IsEnabled.Value(), Keys.SqlIdx.Value());
            until not Keys.Next();
        Keys.Close();
    end;

    local procedure XmlPortRows(No: Integer) Result: Text
    var
        KeyRow: Record "Key";
        Buffer: Record "LT KeyRead Blob" temporary;
        Document: XmlDocument;
        Rows: XmlNodeList;
        Row: XmlNode;
        Out: OutStream;
        InS: InStream;
    begin
        KeyRow.SetRange(TableNo, No);
        Buffer.Data.CreateOutStream(Out);
        Xmlport.Export(Xmlport::"LT KeyRead Keys", Out, KeyRow);
        Buffer.Data.CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Document);
        Document.SelectNodes('//KeyRow', Rows);
        foreach Row in Rows do
            Result += StrSubstNo('[%1|%2|%3|%4]', ElementText(Row, 'No'), ElementText(Row, 'C'), ElementText(Row, 'E'), ElementText(Row, 'S'));
    end;

    local procedure ElementText(Row: XmlNode; Name: Text): Text
    var
        Child: XmlNode;
    begin
        Row.SelectSingleNode(Name, Child);
        exit(Child.AsXmlElement().InnerText());
    end;

    // Keys 1 to 3: the dataset columns are No, IsClustered, IsEnabled, SqlIdx.
    local procedure ReportRows(No: Integer) Result: Text
    var
        KeyRow: Record "Key";
        Buffer: Record "LT KeyRead Blob" temporary;
        Ref: RecordRef;
        Document: XmlDocument;
        Columns: XmlNodeList;
        Column: XmlNode;
        Out: OutStream;
        InS: InStream;
        Index: Integer;
    begin
        KeyRow.SetRange(TableNo, No);
        KeyRow.SetRange("No.", 1, 3);
        Ref.GetTable(KeyRow);
        Buffer.Data.CreateOutStream(Out);
        Report.SaveAs(Report::"LT KeyRead Keys", '', ReportFormat::Xml, Out, Ref);
        Buffer.Data.CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Document);
        Document.SelectNodes('//Column', Columns);
        foreach Column in Columns do begin
            if Index mod 4 = 0 then
                Result += '['
            else
                Result += '|';
            Result += Column.AsXmlElement().InnerText();
            Index += 1;
            if Index mod 4 = 0 then
                Result += ']';
        end;
    end;

    // Keys 1 to 3: [key|Clustered|Enabled|SQLIndex]
    local procedure LookupRows(No: Integer) Result: Text
    var
        Flow: Record "LT KeyRead Flow";
        KeyNo: Integer;
    begin
        for KeyNo := 1 to 3 do begin
            Flow.TableNo := No;
            Flow.KeyNo := KeyNo;
            Flow.CalcFields(LClustered, LEnabled, LSqlIndex);
            Result += StrSubstNo('[%1|%2|%3|%4]', KeyNo, Flow.LClustered, Flow.LEnabled, Flow.LSqlIndex);
        end;
    end;

    // Keys 1 to 3: [key|exist Clustered=true|exist Clustered=false|exist Enabled=true|exist Enabled=false]
    local procedure ExistRows(No: Integer) Result: Text
    var
        Flow: Record "LT KeyRead Flow";
        KeyNo: Integer;
    begin
        for KeyNo := 1 to 3 do begin
            Flow.TableNo := No;
            Flow.KeyNo := KeyNo;
            Flow.CalcFields(ClusteredYes, ClusteredNo, EnabledYes, EnabledNo);
            Result += StrSubstNo('[%1|%2|%3|%4|%5]', KeyNo, Flow.ClusteredYes, Flow.ClusteredNo, Flow.EnabledYes, Flow.EnabledNo);
        end;
    end;
}
