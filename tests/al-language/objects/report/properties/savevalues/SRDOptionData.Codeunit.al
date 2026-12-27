// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained table 64310, enum 64310, reports 64310..64315, report extensions
//                64310 and 64311; the platform table "Object Options" (rows of these reports only; every test deletes them first and
//                commits)
// local object: the reports and extensions are under test (the text their request page saves), the table is their data item,
//               the tests commit, so no shared fixture fits
// Probe: a standalone app on local BC (BC on Linux, the CI setup); every literal below is what it produced there. Other builds are
//        checked by the corpus CI matrix. Asked by al-runner issue 8815.
// Facts (request page with SaveValues, the text of "Object Options"."Option Data" after a confirmed save):
//  - It is one line of XML, UTF-8 without a byte order mark, equal to the text RunRequestPage returns for the same values:
//    ReportParameters (name, id), Options (one Field per request page control, named by its source expression), DataItems (every
//    data item with its view). A report without fields has no Options element, one without data items no DataItems element.
//  - Run, RunModal, static RunModal and every SaveAs action of the handler write the same text. A second save keeps the values
//    the handler did not change.
//  - Writing other values into the text from AL changes what the next run shows.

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

report 64310 "SRD Types"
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

report 64311 "SRD Items Only"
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

report 64312 "SRD Fields Only"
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

report 64313 "SRD Dataset"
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

report 64314 "SRD Ext Base"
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

report 64315 "SRD Sources"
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
        Observer: Codeunit "Probe Observer";
        // 0 untouched, 1 filled, 2 characters XML has to escape, 3 negative and extreme, 4 blanked, 5 read what is shown.
        Mode: Integer;
        Shown: Text;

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

    // The row as bytes: how many, and the first one (a byte order mark would be the first).
    local procedure ObserveBytes(ReportId: Integer)
    var
        ObjectOptions: Record "Object Options";
        InStr: InStream;
        B: Byte;
        First: Integer;
        Total: Integer;
    begin
        Observer.Observe('rows', Format(RowCount(ReportId), 0, 9));
        if not FindRow(ReportId, ObjectOptions) then
            exit;
        ObjectOptions.CalcFields("Option Data");
        if not ObjectOptions."Option Data".HasValue() then
            exit;
        ObjectOptions."Option Data".CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.Read(B);
            Total += 1;
            if Total = 1 then
                First := B;
        end;
        Observer.Observe('bytes', Format(Total, 0, 9));
        Observer.Observe('first byte', Format(First, 0, 9));
    end;

    local procedure RowCount(ReportId: Integer): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        exit(ObjectOptions.Count());
    end;

    // The whole text, one observation per line (split at line feed) and per 150 characters of a line.
    local procedure ObserveText(Prefix: Text; Value: Text)
    var
        Lines: List of [Text];
        Line: Text;
        Lf: Text[1];
        LineNo: Integer;
        Part: Integer;
    begin
        Lf[1] := 10;
        Lines := Value.Split(Lf);
        Observer.Observe(Prefix + ' lines', Format(Lines.Count(), 0, 9));
        foreach Line in Lines do begin
            LineNo += 1;
            Part := 0;
            repeat
                Part += 1;
                Observer.Observe(Prefix + ' ' + Format(LineNo, 0, 9) + '.' + Format(Part, 0, 9), CopyStr(Line, 1, 150));
                Line := CopyStr(Line, 151);
            until Line = '';
        end;
    end;

    local procedure ObserveSaved(ReportId: Integer; Parameters: Text)
    var
        Data: Text;
    begin
        Data := RowText(ReportId);
        ObserveBytes(ReportId);
        Observer.Observe('equals RunRequestPage', Format(Data = Parameters, 0, 9));
        ObserveText('text', Data);
        if Data <> Parameters then
            ObserveText('RunRequestPage', Parameters);
    end;

    // Writes NewPart over OldPart in the saved text, as AL.
    local procedure EditRow(ReportId: Integer; OldPart: Text; NewPart: Text)
    var
        ObjectOptions: Record "Object Options";
        OutStr: OutStream;
        Data: Text;
    begin
        Data := RowText(ReportId);
        Observer.Observe('edit finds ' + OldPart, Format(Data.Contains(OldPart), 0, 9));
        if not FindRow(ReportId, ObjectOptions) then
            exit;
        Clear(ObjectOptions."Option Data");
        ObjectOptions."Option Data".CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(Data.Replace(OldPart, NewPart));
        ObjectOptions.Modify();
        Commit();
    end;

    local procedure SaveTypes(HandlerMode: Integer)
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
        ObserveSaved(Report::"SRD Types", Parameters);
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Blank_OptionDataText()
    begin
        SaveTypes(0);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '877');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV" /><Field name="CodeV" /><Field name="');
        Observer.Expect('text 1.2', 'IntV">0</Field><Field name="DecV">0</Field><Field name="DateV" /><Field name="TimeV" /><Field name="DtV" /><Field name="BoolV">false</Field><Field nam');
        Observer.Expect('text 1.3', 'e="OptV">0</Field><Field name="EnumV">0</Field><Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field><Field na');
        Observer.Expect('text 1.4', 'me="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field nam');
        Observer.Expect('text 1.5', 'e="ExtText" /><Field name="ExtInt">0</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="RowChild">');
        Observer.Expect('text 1.6', 'VERSION(1) SORTING(Field1)</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Filled_OptionDataText()
    begin
        SaveTypes(1);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '1066');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV">hello</Field><Field name="CodeV">ABC<');
        Observer.Expect('text 1.2', '/Field><Field name="IntV">1234567</Field><Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Fiel');
        Observer.Expect('text 1.3', 'd><Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field><Field name="EnumV">5</Field><Field name="');
        Observer.Expect('text 1.4', 'GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field><Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+');
        Observer.Expect('text 1.5', '2D</Field><Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText">ext</Field><Field name="ExtInt">');
        Observer.Expect('text 1.6', '7</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem><DataItem name="RowChi');
        Observer.Expect('text 1.7', 'ld">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></R');
        Observer.Expect('text 1.8', 'eportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_ByteFilled_OptionDataText()
    begin
        SaveTypes(6);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '873');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV" /><Field name="CodeV" /><Field name="');
        Observer.Expect('text 1.2', 'IntV">0</Field><Field name="DecV">0</Field><Field name="DateV" /><Field name="TimeV" /><Field name="DtV" /><Field name="BoolV">false</Field><Field nam');
        Observer.Expect('text 1.3', 'e="OptV">0</Field><Field name="EnumV">0</Field><Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field><Field na');
        Observer.Expect('text 1.4', 'me="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field><Field name="ByteV">A</Field><Field name="HiddenV" /><Field name="E');
        Observer.Expect('text 1.5', 'xtText" /><Field name="ExtInt">0</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="RowChild">VERS');
        Observer.Expect('text 1.6', 'ION(1) SORTING(Field1)</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Escaped_OptionDataText()
    begin
        SaveTypes(2);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '987');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV">  a&lt;b&gt;&amp;"c''d]]&gt; é€ 中  </F');
        Observer.Expect('text 1.2', 'ield><Field name="CodeV">A&amp;&lt;B&gt;</Field><Field name="IntV">0</Field><Field name="DecV">0</Field><Field name="DateV" /><Field name="TimeV" /><F');
        Observer.Expect('text 1.3', 'ield name="DtV" /><Field name="BoolV">false</Field><Field name="OptV">0</Field><Field name="EnumV">0</Field><Field name="GuidV">{00000000-0000-0000-00');
        Observer.Expect('text 1.4', '00-000000000000}</Field><Field name="BigV">0</Field><Field name="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field><Field');
        Observer.Expect('text 1.5', ' name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText"> </Field><Field name="ExtInt">0</Field></Options><DataItems><DataItem name="R');
        Observer.Expect('text 1.6', 'owA">VERSION(1) SORTING(Field1) WHERE(Field1=1(''A&amp;B''|&lt;&gt;"))</DataItem><DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem><DataIte');
        Observer.Expect('text 1.7', 'm name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Extremes_OptionDataText()
    begin
        SaveTypes(3);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '945');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV" /><Field name="CodeV" /><Field name="');
        Observer.Expect('text 1.2', 'IntV">-42</Field><Field name="DecV">0</Field><Field name="DateV">2026-12-31</Field><Field name="TimeV">00:00:01</Field><Field name="DtV">1999-12-31T23');
        Observer.Expect('text 1.3', ':59:00Z</Field><Field name="BoolV">false</Field><Field name="OptV">2</Field><Field name="EnumV">0</Field><Field name="GuidV">{00000000-0000-0000-0000-');
        Observer.Expect('text 1.4', '000000000000}</Field><Field name="BigV">-9000000000</Field><Field name="DurV">P0DT0H0M1.5S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field');
        Observer.Expect('text 1.5', '><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText" /><Field name="ExtInt">0</Field></Options><DataItems><DataItem name="R');
        Observer.Expect('text 1.6', 'owA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem><DataItem name="IntB">VERSION(1) SORTING(Fiel');
        Observer.Expect('text 1.7', 'd1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Types", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '967');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV" /><Field name="CodeV" /><Field name="');
        Observer.Expect('text 1.2', 'IntV">1</Field><Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field><Field name="DtV">2026-0');
        Observer.Expect('text 1.3', '3-05T13:45:00Z</Field><Field name="BoolV">false</Field><Field name="OptV">1</Field><Field name="EnumV">5</Field><Field name="GuidV">{0A1B2C3D-4E5F-607');
        Observer.Expect('text 1.4', '1-8293-A4B5C6D7E8F9}</Field><Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</Field><Field name="Ch');
        Observer.Expect('text 1.5', 'arV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText">ext</Field><Field name="ExtInt">7</Field></Options><DataI');
        Observer.Expect('text 1.6', 'tems><DataItem name="RowA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem><DataItem name="IntB">V');
        Observer.Expect('text 1.7', 'ERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Types", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '928');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV" /><Field name="CodeV" /><Field name="');
        Observer.Expect('text 1.2', 'IntV">0</Field><Field name="DecV">0</Field><Field name="DateV" /><Field name="TimeV" /><Field name="DtV" /><Field name="BoolV">false</Field><Field nam');
        Observer.Expect('text 1.3', 'e="OptV">0</Field><Field name="EnumV">0</Field><Field name="GuidV">{00000000-0000-0000-0000-000000000000}</Field><Field name="BigV">0</Field><Field na');
        Observer.Expect('text 1.4', 'me="DurV">P0DT0H0M0.0S</Field><Field name="DfV" /><Field name="CharV">&#x0;</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field nam');
        Observer.Expect('text 1.5', 'e="ExtText" /><Field name="ExtInt">0</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(X1..X9),Fiel');
        Observer.Expect('text 1.6', 'd2=1(&gt;1.5))</DataItem><DataItem name="RowChild">VERSION(1) SORTING(Field1)</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></D');
        Observer.Expect('text 1.7', 'ataItems></ReportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Types", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '1066');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV">hello</Field><Field name="CodeV">ABC<');
        Observer.Expect('text 1.2', '/Field><Field name="IntV">1234567</Field><Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Fiel');
        Observer.Expect('text 1.3', 'd><Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field><Field name="EnumV">5</Field><Field name="');
        Observer.Expect('text 1.4', 'GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field><Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+');
        Observer.Expect('text 1.5', '2D</Field><Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText">ext</Field><Field name="ExtInt">');
        Observer.Expect('text 1.6', '7</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem><DataItem name="RowChi');
        Observer.Expect('text 1.7', 'ld">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></R');
        Observer.Expect('text 1.8', 'eportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Types", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '1066');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV">hello</Field><Field name="CodeV">ABC<');
        Observer.Expect('text 1.2', '/Field><Field name="IntV">1234567</Field><Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Fiel');
        Observer.Expect('text 1.3', 'd><Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field><Field name="EnumV">5</Field><Field name="');
        Observer.Expect('text 1.4', 'GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field><Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+');
        Observer.Expect('text 1.5', '2D</Field><Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText">ext</Field><Field name="ExtInt">');
        Observer.Expect('text 1.6', '7</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem><DataItem name="RowChi');
        Observer.Expect('text 1.7', 'ld">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></R');
        Observer.Expect('text 1.8', 'eportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Items Only", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '296');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Items Only" id="64311"><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) W');
        Observer.Expect('text 1.2', 'HERE(Field1=1(AB*))</DataItem><DataItem name="RowPlain">VERSION(1) SORTING(Field1) WHERE(Field2=1(1..5))</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Items Only", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '253');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Items Only" id="64311"><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1)</');
        Observer.Expect('text 1.2', 'DataItem><DataItem name="RowPlain">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Fields Only", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '160');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Fields Only" id="64312"><Options><Field name="TextV">only</Field></Options></ReportP');
        Observer.Expect('text 1.2', 'arameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Fields Only", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '150');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Fields Only" id="64312"><Options><Field name="TextV" /></Options></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsXml_OptionDataText()
    begin
        SaveDataset(1);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '239');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64313"><Options><Field name="TextV">saveas</Field></Options><DataItems>');
        Observer.Expect('text 1.2', '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsPdf_OptionDataText()
    begin
        SaveDataset(2);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '239');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64313"><Options><Field name="TextV">saveas</Field></Options><DataItems>');
        Observer.Expect('text 1.2', '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsExcel_OptionDataText()
    begin
        SaveDataset(3);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '239');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64313"><Options><Field name="TextV">saveas</Field></Options><DataItems>');
        Observer.Expect('text 1.2', '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure Dataset_SaveAsWord_OptionDataText()
    begin
        SaveDataset(4);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '239');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Dataset" id="64313"><Options><Field name="TextV">saveas</Field></Options><DataItems>');
        Observer.Expect('text 1.2', '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    local procedure SaveDataset(Action: Integer)
    var
        Rep: Report "SRD Dataset";
        Rep2: Report "SRD Dataset";
        Parameters: Text;
    begin
        ClearRows(Report::"SRD Dataset");
        Mode := 0;
        Parameters := Rep.RunRequestPage();
        ClearRows(Report::"SRD Dataset");
        Mode := Action;
        Rep2.RunModal();
        ObserveSaved(Report::"SRD Dataset", Parameters);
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
        ObserveSaved(Report::"SRD Ext Base", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '359');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Ext Base" id="64314"><Options><Field name="TextV">base</Field><Field name="ExtFirst"');
        Observer.Expect('text 1.2', '>first</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*))</DataItem><DataItem name="RowAdded">VERSION(1');
        Observer.Expect('text 1.3', ') SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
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
        ObserveSaved(Report::"SRD Sources", Parameters);
        Observer.Expect('rows', '1');
        Observer.Expect('bytes', '268');
        Observer.Expect('first byte', '60');
        Observer.Expect('equals RunRequestPage', 'true');
        Observer.Expect('text lines', '1');
        Observer.Expect('text 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Sources" id="64315"><Options><Field name="ArrV[2]">second</Field><Field name="RowV.N');
        Observer.Expect('text 1.2', 'ote">note</Field><Field name="RowV.Amount">12.5</Field><Field name="ShortV">abcde</Field></Options></ReportParameters>');
        Observer.Verify();
    end;

    local procedure ReadEdited()
    var
        Rep: Report "SRD Types";
    begin
        Mode := 5;
        Shown := '';
        Rep.RunModal();
        Observer.Observe('shows', Shown);
        ObserveText('saved again', RowText(Report::"SRD Types"));
    end;

    local procedure SaveFilled()
    var
        Rep: Report "SRD Types";
    begin
        ClearRows(Report::"SRD Types");
        Mode := 1;
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure EditedText_NextRunShowsIt()
    begin
        SaveFilled();
        EditRow(Report::"SRD Types", '>hello<', '>edited by AL<');
        ReadEdited();
        Observer.Expect('edit finds >hello<', 'true');
        Observer.Expect('shows', 'CtlText=edited by AL;CtlInt=1234567;CtlBool=Yes;Code filter=AB*');
        Observer.Expect('saved again lines', '1');
        Observer.Expect('saved again 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV">edited by AL</Field><Field name="Code');
        Observer.Expect('saved again 1.2', 'V">ABC</Field><Field name="IntV">1234567</Field><Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:0');
        Observer.Expect('saved again 1.3', '7</Field><Field name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">true</Field><Field name="OptV">1</Field><Field name="EnumV">5</Field><Field');
        Observer.Expect('saved again 1.4', ' name="GuidV">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field><Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="D');
        Observer.Expect('saved again 1.5', 'fV">1M+2D</Field><Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText">ext</Field><Field name="E');
        Observer.Expect('saved again 1.6', 'xtInt">7</Field></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(AB*),Field2=1(&gt;100))</DataItem><DataItem name=');
        Observer.Expect('saved again 1.7', '"RowChild">VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataIt');
        Observer.Expect('saved again 1.8', 'ems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure EditedNumberBooleanFilter_NextRunShowsThem()
    begin
        SaveFilled();
        EditRow(Report::"SRD Types", '>1234567<', '>77<');
        EditRow(Report::"SRD Types", 'AB*', 'CD*');
        EditRow(Report::"SRD Types", '"BoolV">true<', '"BoolV">false<');
        ReadEdited();
        Observer.Expect('edit finds >1234567<', 'true');
        Observer.Expect('edit finds AB*', 'true');
        Observer.Expect('edit finds "BoolV">true<', 'true');
        Observer.Expect('shows', 'CtlText=hello;CtlInt=77;CtlBool=No;Code filter=CD*');
        Observer.Expect('saved again lines', '1');
        Observer.Expect('saved again 1.1', '<?xml version="1.0" standalone="yes"?><ReportParameters name="SRD Types" id="64310"><Options><Field name="TextV">hello</Field><Field name="CodeV">ABC<');
        Observer.Expect('saved again 1.2', '/Field><Field name="IntV">77</Field><Field name="DecV">1234567.25</Field><Field name="DateV">2026-03-05</Field><Field name="TimeV">13:45:07</Field><Fi');
        Observer.Expect('saved again 1.3', 'eld name="DtV">2026-03-05T13:45:00Z</Field><Field name="BoolV">false</Field><Field name="OptV">1</Field><Field name="EnumV">5</Field><Field name="Guid');
        Observer.Expect('saved again 1.4', 'V">{0A1B2C3D-4E5F-6071-8293-A4B5C6D7E8F9}</Field><Field name="BigV">9000000000</Field><Field name="DurV">P1DT1H1M1.0S</Field><Field name="DfV">1M+2D</');
        Observer.Expect('saved again 1.5', 'Field><Field name="CharV">x</Field><Field name="ByteV">&#x0;</Field><Field name="HiddenV" /><Field name="ExtText">ext</Field><Field name="ExtInt">7</F');
        Observer.Expect('saved again 1.6', 'ield></Options><DataItems><DataItem name="RowA">VERSION(1) SORTING(Field1) WHERE(Field1=1(CD*),Field2=1(&gt;100))</DataItem><DataItem name="RowChild">');
        Observer.Expect('saved again 1.7', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(''n&amp;&lt;m&gt;''))</DataItem><DataItem name="IntB">VERSION(1) SORTING(Field1)</DataItem></DataItems></Repor');
        Observer.Expect('saved again 1.8', 'tParameters>');
        Observer.Verify();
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
        Observer.ObserveError('run');
        Observer.Expect('edit finds >1234567<', 'true');
        Observer.Expect('run|text', 'NavType');
        Observer.Expect('run|code', 'Argument');
        Observer.Verify();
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
