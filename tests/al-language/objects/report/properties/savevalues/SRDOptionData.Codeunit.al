// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: self-contained table 64310, enum 64310, reports 64500..64505, report extensions 64310 and 64311; the platform
//                table "Object Options" (rows of these reports only; every test deletes them first and commits)
// local object: the reports and extensions are under test (the text their request page saves), the table is their data item,
//               the tests commit, so no shared fixture fits
// Probe: every expected value below is what real BC produced in a standalone app (BC on Linux, the CI setup). Asked by
//        al-runner issue 8815.
// Facts ("Option Data" of the row a request page with SaveValues writes):
//   - one XML line, UTF-8, no byte order mark, no trailing line feed, equal to the text RunRequestPage returns
//   - Options lists the request page controls by source expression, hidden ones included; extension controls stand where the
//     extension adds them; no Options element without controls, no DataItems element without data items
//   - every data item is listed with its sorting, and with its filters when it has any
//   - a value AL writes into the row is what the next run shows

table 64310 "SRD Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Amount; Decimal) { }
        field(3; Note; Text[50]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(ByAmount; Amount) { }
    }
}

enum 64310 "SRD Choice"
{
    Extensible = true;

    value(0; Zero) { Caption = 'Zero Cap'; }
    value(5; "Five Five") { Caption = 'Five Cap'; }
}

report 64500 "SRD Types"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(RowA; "SRD Row")
        {
            RequestFilterFields = Code;

            dataitem(RowChild; "SRD Row")
            {
                DataItemLink = Code = field(Code);
            }
        }
        dataitem(IntB; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(CtlText; TextV) { ApplicationArea = All; }
                    field(CtlCode; CodeV) { ApplicationArea = All; }
                    field(CtlInt; IntV) { ApplicationArea = All; }
                    field(CtlDec; DecV) { ApplicationArea = All; }
                    field(CtlDate; DateV) { ApplicationArea = All; }
                    field(CtlTime; TimeV) { ApplicationArea = All; }
                    field(CtlDt; DtV) { ApplicationArea = All; }
                    field(CtlBool; BoolV) { ApplicationArea = All; }
                    field(CtlOpt; OptV) { ApplicationArea = All; OptionCaption = 'Aa,Bb Cap,Cc'; }
                    field(CtlEnum; EnumV) { ApplicationArea = All; }
                }
                field(CtlGuid; GuidV) { ApplicationArea = All; }
                field(CtlBig; BigV) { ApplicationArea = All; }
                field(CtlDur; DurV) { ApplicationArea = All; }
                field(CtlDf; DfV) { ApplicationArea = All; }
                field(CtlChar; CharV) { ApplicationArea = All; }
                field(CtlByte; ByteV) { ApplicationArea = All; }
                field(CtlHidden; HiddenV) { ApplicationArea = All; Visible = false; }
            }
        }
    }

    var
        TextV: Text;
        CodeV: Code[20];
        IntV: Integer;
        DecV: Decimal;
        DateV: Date;
        TimeV: Time;
        DtV: DateTime;
        BoolV: Boolean;
        OptV: Option A,"B b",C;
        EnumV: Enum "SRD Choice";
        GuidV: Guid;
        BigV: BigInteger;
        DurV: Duration;
        DfV: DateFormula;
        CharV: Char;
        ByteV: Byte;
        HiddenV: Text;
}

reportextension 64310 "SRD Types Ext" extends "SRD Types"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CtlExtText; ExtText) { ApplicationArea = All; }
                field(CtlExtInt; ExtInt) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtText: Text;
        ExtInt: Integer;
}

report 64501 "SRD Items Only"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(RowA; "SRD Row")
        {
            RequestFilterFields = Code;
        }
        dataitem(RowPlain; "SRD Row")
        {
        }
    }

    requestpage
    {
        SaveValues = true;
    }
}

report 64502 "SRD Fields Only"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(CtlText; TextV) { ApplicationArea = All; }
            }
        }
    }

    var
        TextV: Text;
}

report 64503 "SRD Dataset"
{
    DefaultLayout = RDLC;
    RDLCLayout = './objects/report/properties/savevalues/SRRLayout.rdlc';
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRD Row")
        {
            RequestFilterFields = Code;

            column(Code; Code) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(CtlText; TextV) { ApplicationArea = All; }
            }
        }
    }

    var
        TextV: Text;
}

report 64504 "SRD Ext Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(RowA; "SRD Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(CtlText; TextV) { ApplicationArea = All; }
            }
        }
    }

    var
        TextV: Text;
}

reportextension 64311 "SRD Ext Base Ext" extends "SRD Ext Base"
{
    dataset
    {
        addlast(RowA)
        {
            dataitem(RowAdded; "SRD Row")
            {
                RequestFilterFields = Amount;
                DataItemLink = Code = field(Code);
            }
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                field(CtlExtFirst; ExtFirst) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtFirst: Text;
}

report 64505 "SRD Sources"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(CtlArr; ArrV[2]) { ApplicationArea = All; }
                field(CtlRecNote; RowV.Note) { ApplicationArea = All; }
                field(CtlRecAmount; RowV.Amount) { ApplicationArea = All; }
                field(CtlExpr; StrLen(ArrV[2])) { ApplicationArea = All; }
                field(CtlShort; ShortV) { ApplicationArea = All; }
            }
        }
    }

    var
        ArrV: array[3] of Text[30];
        RowV: Record "SRD Row";
        ShortV: Text[5];
}

codeunit 64310 "SRD Option Data Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        // 0 untouched, 1 filled, 2 characters XML has to escape, 3 negative and extreme, 4 blanked, 5 read what is shown,
        // 6 a Byte filled.
        Mode: Integer;
        Shown: Text;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Blank_OptionDataText()
    begin
        SaveTypesAndVerify(0, 877,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV" /><Field name="CodeV" /><Field name="IntV">0</Field><Field name="DecV">0</Field>' +
            '<Field name="DateV" /><Field name="TimeV" /><Field name="DtV" /><Field name="BoolV">false</Field>' +
            '<Field name="OptV">0</Field><Field name="EnumV">0</Field>' +
            '<Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field>' +
            '<Field name="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field>' +
            '<Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText" /><Field name="ExtInt">0</Field>' +
            '</Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Filled_OptionDataText()
    begin
        SaveTypesAndVerify(1, 1066,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV">hello</Field><Field name="CodeV">ABC</Field><Field name="IntV">1234567</Field>' +
            '<Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field>' +
            '<Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field>' +
            '<Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field>' +
            '<Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field>' +
            '<Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_ByteFilled_OptionDataText()
    begin
        SaveTypesAndVerify(6, 873,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV" /><Field name="CodeV" /><Field name="IntV">0</Field><Field name="DecV">0</Field>' +
            '<Field name="DateV" /><Field name="TimeV" /><Field name="DtV" /><Field name="BoolV">false</Field>' +
            '<Field name="OptV">0</Field><Field name="EnumV">0</Field>' +
            '<Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field>' +
            '<Field name="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field>' +
            '<Field name="ByteV">A</Field><Field name="HiddenV" /><Field name="ExtText" /><Field name="ExtInt">0</Field>' +
            '</Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Escaped_OptionDataText()
    begin
        SaveTypesAndVerify(2, 987,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV">  a&lt;b&gt;&amp;"c''d]]&gt; é€ 中  </Field><Field name="CodeV">A&amp;&lt;B&gt;</Field>' +
            '<Field name="IntV">0</Field><Field name="DecV">0</Field><Field name="DateV" /><Field name="TimeV" />' +
            '<Field name="DtV" /><Field name="BoolV">false</Field><Field name="OptV">0</Field><Field name="EnumV">0</Field>' +
            '<Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field>' +
            '<Field name="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field>' +
            '<Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText"> </Field>' +
            '<Field name="ExtInt">0</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(''A&amp;B''|&lt;&gt;"))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Extremes_OptionDataText()
    begin
        SaveTypesAndVerify(3, 945,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV" /><Field name="CodeV" /><Field name="IntV">-42</Field><Field name="DecV">0</Field>' +
            '<Field name="DateV">2026-12-31</Field><Field name="TimeV">00:00:01</Field>' +
            '<Field name="DtV">1999-12-31T23:59:00Z</Field><Field name="BoolV">false</Field><Field name="OptV">2</Field>' +
            '<Field name="EnumV">0</Field><Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field>' +
            '<Field name="BigV">-9000000000</Field><Field name="DurV">P0DT0H0M1.5S</Field><Field name="DfV" />' +
            '<Field name="CharV">&#x0;</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText" /><Field name="ExtInt">0</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_SecondSaveBlanks_OptionDataText()
    var
        Rep: Report "SRD Types";
        Rep2: Report "SRD Types";
        Rep3: Report "SRD Types";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Types");
        Mode := 1;
        Rep.RunModal();
        Mode := 4;
        Parameters := Rep2.RunRequestPage();
        Rep3.RunModal();
        VerifySaved(Report::"SRD Types", Parameters, 967,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV" /><Field name="CodeV" /><Field name="IntV">1</Field><Field name="DecV">1234567.25</Field>' +
            '<Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field>' +
            '<Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">false</Field><Field name="OptV">1</Field>' +
            '<Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field>' +
            '<Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field>' +
            '<Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_SetTableView_OptionDataText()
    var
        Row: Record "SRD Row";
        Rep: Report "SRD Types";
        Rep2: Report "SRD Types";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Types");
        Mode := 0;
        Row.SetCurrentKey(Amount);
        Row.Ascending(false);
        Row.SetRange(Code, 'X1', 'X9');
        Row.SetFilter(Amount, '>%1', 1.5);
        Rep.SetTableView(Row);
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Types");
        Rep2.SetTableView(Row);
        Rep2.RunModal();
        VerifySaved(Report::"SRD Types", Parameters, 928,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV" /><Field name="CodeV" /><Field name="IntV">0</Field><Field name="DecV">0</Field>' +
            '<Field name="DateV" /><Field name="TimeV" /><Field name="DtV" /><Field name="BoolV">false</Field>' +
            '<Field name="OptV">0</Field><Field name="EnumV">0</Field>' +
            '<Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field>' +
            '<Field name="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field>' +
            '<Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText" /><Field name="ExtInt">0</Field>' +
            '</Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(X1..X9),Field2=1(&gt;1.5))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_StaticRunModal_OptionDataText()
    var
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Types");
        Mode := 1;
        Parameters := Report.RunRequestPage(Report::"SRD Types");
        ClearRows(Report::"SRD Types");
        Report.RunModal(Report::"SRD Types");
        VerifySaved(Report::"SRD Types", Parameters, 1066,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV">hello</Field><Field name="CodeV">ABC</Field><Field name="IntV">1234567</Field>' +
            '<Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field>' +
            '<Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field>' +
            '<Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field>' +
            '<Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field>' +
            '<Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_VarRun_OptionDataText()
    var
        Rep: Report "SRD Types";
        Rep2: Report "SRD Types";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Types");
        Mode := 1;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Types");
        Rep2.UseRequestPage(true);
        Rep2.Run();
        VerifySaved(Report::"SRD Types", Parameters, 1066,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV">hello</Field><Field name="CodeV">ABC</Field><Field name="IntV">1234567</Field>' +
            '<Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field>' +
            '<Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field>' +
            '<Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field>' +
            '<Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field>' +
            '<Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('ItemsHandler')]
    procedure ItemsOnly_WithFilter_OptionDataText()
    var
        Rep: Report "SRD Items Only";
        Rep2: Report "SRD Items Only";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Items Only");
        Mode := 1;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Items Only");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Items Only", Parameters, 296,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Items Only" id="64501"><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*))</DataItem>' +
            '<DataItem name="RowPlain">VERSION(1) SORTING(Field1) WHERE(Field2=1(1..5))</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('ItemsHandler')]
    procedure ItemsOnly_NoFilter_OptionDataText()
    var
        Rep: Report "SRD Items Only";
        Rep2: Report "SRD Items Only";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Items Only");
        Mode := 0;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Items Only");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Items Only", Parameters, 253,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Items Only" id="64501"><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem>' +
            '<DataItem name="RowPlain">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('FieldsHandler')]
    procedure FieldsOnly_Filled_OptionDataText()
    var
        Rep: Report "SRD Fields Only";
        Rep2: Report "SRD Fields Only";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Fields Only");
        Mode := 1;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Fields Only");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Fields Only", Parameters, 160,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Fields Only" id="64502"><Options>' +
            '<Field name="TextV">only</Field></Options></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('FieldsHandler')]
    procedure FieldsOnly_Blank_OptionDataText()
    var
        Rep: Report "SRD Fields Only";
        Rep2: Report "SRD Fields Only";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Fields Only");
        Mode := 0;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Fields Only");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Fields Only", Parameters, 150,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Fields Only" id="64502"><Options>' +
            '<Field name="TextV" /></Options></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsXml_OptionDataText()
    begin
        SaveDatasetAndVerify(1, 239,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64503"><Options>' +
            '<Field name="TextV">saveas</Field></Options><DataItems>' +
            '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsPdf_OptionDataText()
    begin
        SaveDatasetAndVerify(2, 239,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64503"><Options>' +
            '<Field name="TextV">saveas</Field></Options><DataItems>' +
            '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsExcel_OptionDataText()
    begin
        SaveDatasetAndVerify(3, 239,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64503"><Options>' +
            '<Field name="TextV">saveas</Field></Options><DataItems>' +
            '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsWord_OptionDataText()
    begin
        SaveDatasetAndVerify(4, 239,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64503"><Options>' +
            '<Field name="TextV">saveas</Field></Options><DataItems>' +
            '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('ExtBaseHandler')]
    procedure ExtensionFieldAndItem_OptionDataText()
    var
        Rep: Report "SRD Ext Base";
        Rep2: Report "SRD Ext Base";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Ext Base");
        Mode := 1;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Ext Base");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Ext Base", Parameters, 359,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Ext Base" id="64504"><Options>' +
            '<Field name="TextV">base</Field><Field name="ExtFirst">first</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*))</DataItem>' +
            '<DataItem name="RowAdded">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('SourcesHandler')]
    procedure ArrayAndRecordSources_OptionDataText()
    var
        Rep: Report "SRD Sources";
        Rep2: Report "SRD Sources";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Sources");
        Mode := 1;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Sources");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Sources", Parameters, 268,
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Sources" id="64505"><Options>' +
            '<Field name="ArrV[2]">second</Field><Field name="RowV.Note">note</Field>' +
            '<Field name="RowV.Amount">12.5</Field><Field name="ShortV">abcde</Field></Options></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure EditedText_NextRunShowsIt()
    begin
        SaveFilled();
        EditRow(Report::"SRD Types", '>hello<', '>edited by AL<');
        VerifyNextRun(
            'CtlText=edited by AL;CtlInt=1234567;CtlBool=Yes;Code filter=AB*',
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV">edited by AL</Field><Field name="CodeV">ABC</Field><Field name="IntV">1234567</Field>' +
            '<Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field>' +
            '<Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field>' +
            '<Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field>' +
            '<Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field>' +
            '<Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure EditedNumberBooleanFilter_NextRunShowsThem()
    begin
        SaveFilled();
        EditRow(Report::"SRD Types", '>1234567<', '>77<');
        EditRow(Report::"SRD Types", 'AB*', 'CD*');
        EditRow(Report::"SRD Types", '"BoolV">true<', '"BoolV">false<');
        VerifyNextRun(
            'CtlText=hello;CtlInt=77;CtlBool=No;Code filter=CD*',
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64500"><Options>' +
            '<Field name="TextV">hello</Field><Field name="CodeV">ABC</Field><Field name="IntV">77</Field>' +
            '<Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field>' +
            '<Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">false</Field><Field name="OptV">1</Field>' +
            '<Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field>' +
            '<Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field>' +
            '<Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" />' +
            '<Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataItems>' +
            '<DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(CD*),Field2=1(&gt;100))</DataItem>' +
            '<DataItem name="RowChild">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem>' +
            '<DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure EditedIntegerNotANumber_NextRun()
    var
        Rep: Report "SRD Types";
    begin
        SaveFilled();
        EditRow(Report::"SRD Types", '>1234567<', '>abc<');
        Mode := 5;
        Shown := '';
        asserterror
        begin
            Rep.RunModal();
            Error('ran, the page shows %1', Shown);
        end;
        Assert.AreEqual('NavType', GetLastErrorText(), 'error text of the run');
        Assert.AreEqual('Argument', GetLastErrorCode(), 'error code of the run');
    end;

    local procedure ClearRows(ReportId: Integer)
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure FindRow(ReportId: Integer; var ObjectOptions: Record "Object Options"): Boolean
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        exit(ObjectOptions.FindFirst());
    end;

    local procedure RowText(ReportId: Integer): Text
    var
        ObjectOptions: Record "Object Options";
        InStr: InStream;
        Result: Text;
    begin
        if not FindRow(ReportId, ObjectOptions) then
            exit('no row');
        ObjectOptions.CalcFields("Option Data");
        if not ObjectOptions."Option Data".HasValue() then
            exit('no value');
        ObjectOptions."Option Data".CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Result);
        exit(Result);
    end;

    // The row as bytes: one row, its length, and a first byte that is the "<" of the XML declaration (no byte order mark).
    local procedure VerifyBytes(ReportId: Integer; ExpectedBytes: Integer)
    var
        ObjectOptions: Record "Object Options";
        InStr: InStream;
        B: Byte;
        First: Integer;
        Total: Integer;
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        Assert.AreEqual(1, ObjectOptions.Count(), 'Object Options rows of the report');
        Assert.IsTrue(ObjectOptions.FindFirst(), 'the row is found');
        ObjectOptions.CalcFields("Option Data");
        Assert.IsTrue(ObjectOptions."Option Data".HasValue(), 'Option Data has a value');
        ObjectOptions."Option Data".CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.Read(B);
            Total += 1;
            if Total = 1 then
                First := B;
        end;
        Assert.AreEqual(ExpectedBytes, Total, 'length of Option Data in bytes');
        Assert.AreEqual(60, First, 'first byte of Option Data');
    end;

    local procedure VerifySaved(ReportId: Integer; Parameters: Text; ExpectedBytes: Integer; ExpectedText: Text)
    var
        Data: Text;
    begin
        Data := RowText(ReportId);
        Assert.AreEqual(ExpectedText, Data, 'Option Data');
        Assert.AreEqual(Data, Parameters, 'RunRequestPage returns the text of Option Data');
        VerifyBytes(ReportId, ExpectedBytes);
    end;

    // Writes NewPart over OldPart in the saved text, as AL.
    local procedure EditRow(ReportId: Integer; OldPart: Text; NewPart: Text)
    var
        ObjectOptions: Record "Object Options";
        OutStr: OutStream;
        Data: Text;
    begin
        Data := RowText(ReportId);
        Assert.IsTrue(Data.Contains(OldPart), 'the saved text has the part to edit: ' + OldPart);
        Assert.IsTrue(FindRow(ReportId, ObjectOptions), 'the row is found');
        Clear(ObjectOptions."Option Data");
        ObjectOptions."Option Data".CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(Data.Replace(OldPart, NewPart));
        ObjectOptions.Modify();
        Commit();
    end;

    local procedure SaveTypesAndVerify(HandlerMode: Integer; ExpectedBytes: Integer; ExpectedText: Text)
    var
        Rep: Report "SRD Types";
        Rep2: Report "SRD Types";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Types");
        Mode := HandlerMode;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Types");
        Rep2.RunModal();
        VerifySaved(Report::"SRD Types", Parameters, ExpectedBytes, ExpectedText);
    end;

    local procedure SaveDatasetAndVerify(PageAction: Integer; ExpectedBytes: Integer; ExpectedText: Text)
    var
        Rep: Report "SRD Dataset";
        Rep2: Report "SRD Dataset";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Dataset");
        Mode := 0;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Dataset");
        Mode := PageAction;
        Rep2.RunModal();
        VerifySaved(Report::"SRD Dataset", Parameters, ExpectedBytes, ExpectedText);
    end;

    local procedure VerifyNextRun(ExpectedShown: Text; ExpectedText: Text)
    var
        Rep: Report "SRD Types";
    begin
        Mode := 5;
        Shown := '';
        Rep.RunModal();
        Assert.AreEqual(ExpectedShown, Shown, 'values the request page shows');
        Assert.AreEqual(ExpectedText, RowText(Report::"SRD Types"), 'Option Data saved again');
    end;

    local procedure SaveFilled()
    var
        Rep: Report "SRD Types";
    begin
        ClearRows(Report::"SRD Types");
        Mode := 1;
        Rep.RunModal();
    end;

    [RequestPageHandler]
    procedure TypesHandler(var RequestPage: TestRequestPage "SRD Types")
    begin
        case Mode of
            1:
                begin
                    RequestPage.CtlText.SetValue('hello');
                    RequestPage.CtlCode.SetValue('abc');
                    RequestPage.CtlInt.SetValue(1234567);
                    RequestPage.CtlDec.SetValue(1234567.25);
                    RequestPage.CtlDate.SetValue(DMY2Date(5, 3, 2026));
                    RequestPage.CtlTime.SetValue(134507T);
                    RequestPage.CtlDt.SetValue(CreateDateTime(DMY2Date(5, 3, 2026), 134507T));
                    RequestPage.CtlBool.SetValue(true);
                    RequestPage.CtlOpt.SetValue(1);
                    RequestPage.CtlEnum.SetValue("SRD Choice"::"Five Five");
                    RequestPage.CtlGuid.SetValue('{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}');
                    RequestPage.CtlBig.SetValue(9000000000L);
                    RequestPage.CtlDur.SetValue(90061000);
                    RequestPage.CtlDf.SetValue('<1M+2D>');
                    RequestPage.CtlChar.SetValue('x');
                    RequestPage.CtlExtText.SetValue('ext');
                    RequestPage.CtlExtInt.SetValue(7);
                    RequestPage.RowA.SetFilter(Code, 'AB*');
                    RequestPage.RowA.SetFilter(Amount, '>100');
                    RequestPage.RowChild.SetFilter(Note, '''n&<m>''');
                end;
            2:
                begin
                    RequestPage.CtlText.SetValue('  a<b>&"c''d]]> é€ 中  ');
                    RequestPage.CtlCode.SetValue('a&<b>');
                    RequestPage.CtlExtText.SetValue(' ');
                    RequestPage.RowA.SetFilter(Code, '''a&b''|<>''"''');
                end;
            3:
                begin
                    RequestPage.CtlInt.SetValue(-42);
                    RequestPage.CtlDec.SetValue(-0.000125);
                    RequestPage.CtlTime.SetValue(000001.5T);
                    RequestPage.CtlDt.SetValue(CreateDateTime(DMY2Date(31, 12, 1999), 235959.999T));
                    RequestPage.CtlDate.SetValue(ClosingDate(DMY2Date(31, 12, 2026)));
                    RequestPage.CtlBig.SetValue(-9000000000L);
                    RequestPage.CtlDur.SetValue(1500);
                    RequestPage.CtlOpt.SetValue(2);
                end;
            4:
                begin
                    RequestPage.CtlText.SetValue('');
                    RequestPage.CtlCode.SetValue('');
                    RequestPage.CtlInt.SetValue(1);
                    RequestPage.CtlBool.SetValue(false);
                    RequestPage.RowA.SetFilter(Code, '');
                    RequestPage.RowA.SetFilter(Amount, '');
                    RequestPage.RowChild.SetFilter(Note, '');
                end;
            5:
                Shown := 'CtlText=' + RequestPage.CtlText.Value() + ';CtlInt=' + RequestPage.CtlInt.Value() +
                    ';CtlBool=' + RequestPage.CtlBool.Value() + ';Code filter=' + RequestPage.RowA.GetFilter(Code);
            6:
                RequestPage.CtlByte.SetValue('A');
        end;
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure ItemsHandler(var RequestPage: TestRequestPage "SRD Items Only")
    begin
        if Mode = 1 then begin
            RequestPage.RowA.SetFilter(Code, 'AB*');
            RequestPage.RowPlain.SetFilter(Amount, '1..5');
        end;
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure FieldsHandler(var RequestPage: TestRequestPage "SRD Fields Only")
    begin
        if Mode = 1 then
            RequestPage.CtlText.SetValue('only');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetHandler(var RequestPage: TestRequestPage "SRD Dataset")
    begin
        RequestPage.CtlText.SetValue('saveas');
        case Mode of
            1:
                RequestPage.SaveAsXml('p.xml', 'd.xml');
            2:
                RequestPage.SaveAsPdf('d.pdf');
            3:
                RequestPage.SaveAsExcel('d.xlsx');
            4:
                RequestPage.SaveAsWord('d.docx');
            else
                RequestPage.OK().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure ExtBaseHandler(var RequestPage: TestRequestPage "SRD Ext Base")
    begin
        RequestPage.CtlText.SetValue('base');
        RequestPage.CtlExtFirst.SetValue('first');
        RequestPage.RowA.SetFilter(Code, 'AB*');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure SourcesHandler(var RequestPage: TestRequestPage "SRD Sources")
    begin
        RequestPage.CtlArr.SetValue('second');
        RequestPage.CtlRecNote.SetValue('note');
        RequestPage.CtlRecAmount.SetValue(12.5);
        RequestPage.CtlShort.SetValue('abcde');
        RequestPage.OK().Invoke();
    end;
}
