// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 95656-95657, pages 95658-95659, SingleInstance log 95660 (used only by test codeunit 95661); SH Trace (codeunit 53001); writer SSG: ALT Universal (60000), ALT Composite (60001), pages 95676-95678
//   (SelectionFilterGuardedPartPages.al)
// Probe (al-runner issue 6964): CurrPage.SetSelectionFilter called from OnAfterGetCurrRecord of a ListPart whose SubPageLink
//   (`"Table ID" = const(..), "No." = field("No.")`) selects no row of a table that has rows for other documents (the shape of Base
//   Application's "Doc. Attachment List Factbox"). Logged per call: the count and filters of a separate record that receives the selection,
//   and the key of the part's Rec. For comparison: the same part when the document has one row, and when the table is empty.
// local object: the part's SubPageLink and trigger are under test; the log must be owned by one test codeunit
// Seen on BC 29 (Linux CI): on no row the part's Rec holds the linked fields (`95656/A/0`) and the selection is that record: count 0,
//   filters `Table ID: 95656, No.: A, Line No.: 0`, whether the table has rows of other documents or none. On a row: that row, count 1.
// Writer SSG (al-runner issue 6924, a partner suite): Page.SetSelectionFilter of a linked ListPart whose OnFindRecord answers
//   false until a page global is set by the part procedure Initialize, called by the host (the shape of Base Application page 5850
//   "Posted Sales Document Lines", parts 5851/5852, reached from Sales Header GetPstdDocLinesToReverse). Host page 95676 (ListPlus over
//   ALT Universal, row 1 of 2) with parts 95677 (S, Value1 = 'S') and 95678 (I, Value1 = 'I') over ALT Composite, SubPageLink
//   Key1 = field("Entry No."), Visible bound to host globals; ChangeSubMenu(n) shows part n and calls its Initialize(true). The test runs
//   the host with SetRecord, LookupMode(true), RunModal; a ModalPageHandler does the cell's steps, then OK. After the close the page
//   variable reads SelText of the current menu's part and of the other part (GetSelected: Sel.Copy(Rec); CurrPage.SetSelectionFilter(Sel);
//   'count|filters|first row').
//   Cells SSG_<group>_..., 19 in all: (A) guard set in OnOpenPage (invoice part); (B) guard set from the menu field OnValidate
//   (shipment part, no CurrPage.Update), with filters on the own or the other part, before or after, and back; (C) no guard at all,
//   and so both parts stay hidden too (ShptVisible and InvVisible false); (D) the guard control: both parts made visible in
//   OnOpenPage (answer 'ssg.showparts') without Initialize, so the guard stays off on a visible part. A measured cell's name ends in
//   Sel<part of the current menu>_Other<other part>: Row = one row, NoRow = no row.
//   Steps: V0/V1 = menu SetValue, FS/FI = TestPart Filter.SetFilter(Key2) on part S/I, CAP = host action that logs the current part's
//   selection before the close. Trace (SH Trace): <part>F<Which> <found> <key> (OnFindRecord, 'off' = guard false), <part>N<steps>=<moved>,
//   <part>R (OnAfterGetRecord), <part>C (OnAfterGetCurrRecord), <part>Init, HOpen, HShow, HValidate, HCapture. Every TestPage step, the RunModal
//   and the page variable reads run in try functions, so a refused step is observed with its error.
//   Result: all 19 cells measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard; every step
//               succeeds. After OK, SetSelectionFilter on a part whose guard Initialize set gives that part's current row (the
//               first row of its link, or of the TestPart filter on that part), also when the other part is the current menu.
//               A hidden part whose guard was never set has no current row (groups A to C): the selection filters a blank key
//               (Key1 = the link value 1, Key2 blank or the value of a TestPart filter on that part, Key3 = 0) and gives no row,
//               no error. A visible part whose guard was never set gives the same (group D): no current row, the blank key with
//               the own TestPart filter value, no row, no error; so the guard decides, not the visibility. A filter on the other
//               part changes nothing in this one.
// BC versions: 27-29

table 95656 "LT SFL Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95657 "LT SFL Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Table ID"; Integer) { DataClassification = SystemMetadata; }
        field(2; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Table ID", "No.", "Line No.") { Clustered = true; }
    }
}

page 95658 "LT SFL Factbox"
{
    PageType = ListPart;
    SourceTable = "LT SFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Selected: Record "LT SFL Line";
        Log: Codeunit "SH Trace";
    begin
        CurrPage.SetSelectionFilter(Selected);
        Log.Add('rec=' + Format(Rec."Table ID") + '/' + Rec."No." + '/' + Format(Rec."Line No.") +
            ' count=' + Format(Selected.Count()) + ' filters=' + Selected.GetFilters());
    end;
}

page 95659 "LT SFL Card"
{
    PageType = Card;
    SourceTable = "LT SFL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Attachments; "LT SFL Factbox")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(95656), "No." = field("No.");
            }
        }
    }
}

codeunit 95661 "LT SFL Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        SsgSteps: Text;
        SsgNames: List of [Text];
        SsgValues: List of [Text];

    local procedure Start()
    var
        Head: Record "LT SFL Head";
        Line: Record "LT SFL Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'A';
        Head.Insert();
        Log.Reset();
        Log.SetSeparator(' | ', true);
    end;

    local procedure AddLine(No: Code[20]; LineNo: Integer)
    var
        Line: Record "LT SFL Line";
    begin
        Line."Table ID" := 95656;
        Line."No." := No;
        Line."Line No." := LineNo;
        Line.Insert();
    end;

    [Test]
    procedure SetSelectionFilter_LinkedPartOnNoRow_TableHasOtherRows()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT SFL Card";
    begin
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Start();
        AddLine('B', 1);
        AddLine('B', 2);
        Card.OpenView();
        Observer.Observe('log', Log.Dump());
        Observer.Observe('part line', Card.Attachments.LineNoCtl.Value());
        Card.Close();
        Observer.Expect('log', 'rec=95656/A/0 count=0 filters=Table ID: 95656, No.: A, Line No.: 0');
        Observer.Expect('part line', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_LinkedPartOnNoRow_TableEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT SFL Card";
    begin
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Start();
        Card.OpenView();
        Observer.Observe('log', Log.Dump());
        Card.Close();
        Observer.Expect('log', 'rec=95656/A/0 count=0 filters=Table ID: 95656, No.: A, Line No.: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetSelectionFilter_LinkedPartOnOwnRow_TableHasOtherRows()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT SFL Card";
    begin
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Start();
        AddLine('A', 7);
        AddLine('B', 1);
        Card.OpenView();
        Observer.Observe('log', Log.Dump());
        Observer.Observe('part line', Card.Attachments.LineNoCtl.Value());
        Card.Close();
        Observer.Expect('log', 'rec=95656/A/7 count=1 filters=Table ID: 95656, No.: A, Line No.: 7');
        Observer.Expect('part line', '7');
        Observer.Verify();
    end;

    // ---- Writer SSG (al-runner issue 6924): selection of a linked part with a guarded OnFindRecord. See the header.

    local procedure SsgStart(OpenGuard: Boolean; ShowParts: Boolean; Steps: Text)
    var
        Row: Record "ALT Universal";
        Line: Record "ALT Composite";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Log.Reset();
        Log.SetAnswer('ssg.openguard', OpenGuard);
        Log.SetAnswer('ssg.showparts', ShowParts);
        SsgSteps := Steps;
        Clear(SsgNames);
        Clear(SsgValues);
        Row.Init();
        Row."Entry No." := 1;
        Row.Insert();
        Row.Init();
        Row."Entry No." := 2;
        Row.Insert();
        SsgLine(1, 'S1', 1, 'S');
        SsgLine(1, 'S1', 2, 'S');
        SsgLine(1, 'S2', 1, 'S');
        SsgLine(2, 'S9', 1, 'S');
        SsgLine(1, 'I1', 1, 'I');
        SsgLine(1, 'I2', 1, 'I');
        SsgLine(1, 'I2', 2, 'I');
        SsgLine(2, 'I9', 1, 'I');
        Log.Take();
    end;

    local procedure SsgLine(Cust: Integer; DocNo: Code[20]; LineNo: Integer; Kind: Text[100])
    var
        Line: Record "ALT Composite";
    begin
        Line.Init();
        Line.Key1 := Cust;
        Line.Key2 := DocNo;
        Line.Key3 := LineNo;
        Line.Value1 := Kind;
        Line.Insert();
    end;

    local procedure SsgNote(Name: Text; Value: Text)
    begin
        SsgNames.Add(Name);
        SsgValues.Add(Value);
    end;

    [ModalPageHandler]
    procedure SsgHostHandler(var Host: TestPage "PG SSG Host")
    var
        Step: Text;
        Ok: Boolean;
    begin
        SsgNote('log open', Log.Take());
        foreach Step in SsgSteps.Split(',') do
            if Step <> '' then begin
                Ok := SsgTryStep(Host, Step);
                SsgNote(Step + ' ok', Format(Ok));
                if not Ok then
                    SsgNote(Step + ' error', GetLastErrorText());
                ClearLastError();
                SsgNote('log ' + Step, Log.Take());
            end;
        Ok := SsgTryOK(Host);
        SsgNote('ok ok', Format(Ok));
        if not Ok then
            SsgNote('ok error', GetLastErrorText());
        ClearLastError();
        SsgNote('log ok', Log.Take());
    end;

    [TryFunction]
    local procedure SsgTryStep(var Host: TestPage "PG SSG Host"; Step: Text)
    begin
        case Step of
            'V0':
                Host.MenuCtl.SetValue('Posted Shipments');
            'V1':
                Host.MenuCtl.SetValue('Posted Invoices');
            'FS':
                Host.ShptPart.Filter.SetFilter(Key2, 'S2');
            'FI':
                Host.InvPart.Filter.SetFilter(Key2, 'I2');
            'CAP':
                Host.Capture.Invoke();
        end;
    end;

    [TryFunction]
    local procedure SsgTryOK(var Host: TestPage "PG SSG Host")
    begin
        Host.OK().Invoke();
    end;

    [TryFunction]
    local procedure SsgTryRun(var Host: Page "PG SSG Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure SsgTrySel(var Host: Page "PG SSG Host"; PartNo: Integer; var SelText: Text)
    begin
        SelText := '';
        SelText := Host.SelText(PartNo);
    end;

    // SSG_A_Open_None_SelRow_OtherNoRow: guard in OnOpenPage yes; handler steps: none, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the invoice part (the current menu) gives 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1, on the shipment part 0 rows with the filters Key1: 1, Key2: '', Key3: 0.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_None_SelRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, '');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '1');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_A_Open_FilterOwn_SelRow_OtherNoRow: guard in OnOpenPage yes; handler steps: FI, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the invoice part (the current menu) gives 1 row (1/I2/1) with the filters Key1: 1, Key2: I2, Key3: 1, on the shipment part 0 rows with the filters Key1: 1, Key2: '', Key3: 0.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_FilterOwn_SelRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'FI');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('FI ok', 'Yes');
        Observer.Expect('log FI', 'IF- Yes 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I2/1;IF= Yes 1/I2/1;IR 1/I2/1;IC 1/I2/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '1');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: I2, Key3: 1|1/I2/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_A_Open_FilterOther_SelRow_OtherNoRow: guard in OnOpenPage yes; handler steps: FS, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the invoice part (the current menu) gives 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1, on the shipment part 0 rows with the filters Key1: 1, Key2: S2, Key3: 0.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_FilterOther_SelRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'FS');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('FS ok', 'Yes');
        Observer.Expect('log FS', 'SF- off;SC 1/S2/0;SC 1/S2/0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '1');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: S2, Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_A_Open_None_Capture_SelRow_OtherNoRow: guard in OnOpenPage yes; handler steps: CAP, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the invoice part (the current menu) gives 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1, on the shipment part 0 rows with the filters Key1: 1, Key2: '', Key3: 0.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_None_Capture_SelRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'CAP');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('CAP ok', 'Yes');
        Observer.Expect('log CAP', 'HCapture 1|Key1: 1, Key2: I1, Key3: 1|1/I1/1;SF=>< off;SC 1//0;SC 1//0;IF=> Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '1');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_A_Open_FilterOwn_Capture_SelRow_OtherNoRow: guard in OnOpenPage yes; handler steps: FI, CAP, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the invoice part (the current menu) gives 1 row (1/I2/1) with the filters Key1: 1, Key2: I2, Key3: 1, on the shipment part 0 rows with the filters Key1: 1, Key2: '', Key3: 0.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_FilterOwn_Capture_SelRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'FI,CAP');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('FI ok', 'Yes');
        Observer.Expect('log FI', 'IF- Yes 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I2/1;IF= Yes 1/I2/1;IR 1/I2/1;IC 1/I2/1;');
        Observer.Expect('CAP ok', 'Yes');
        Observer.Expect('log CAP', 'HCapture 1|Key1: 1, Key2: I2, Key3: 1|1/I2/1;SF=>< off;SC 1//0;SC 1//0;IF=> Yes 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I2/1;IN-1=0 1/I2/1;IF= Yes 1/I2/1;IR 1/I2/1;IC 1/I2/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '1');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: I2, Key3: 1|1/I2/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_None_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: V0, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S1/1) with the filters Key1: 1, Key2: S1, Key3: 1, on the invoice part 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_None_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'V0');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S1, Key3: 1|1/S1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_None_Capture_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: V0, CAP, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S1/1) with the filters Key1: 1, Key2: S1, Key3: 1, on the invoice part 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_None_Capture_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'V0,CAP');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('CAP ok', 'Yes');
        Observer.Expect('log CAP', 'HCapture 1|Key1: 1, Key2: S1, Key3: 1|1/S1/1;SF=> Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;IF=> Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S1, Key3: 1|1/S1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_FilterOther_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: V0, FI, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S1/1) with the filters Key1: 1, Key2: S1, Key3: 1, on the invoice part 1 row (1/I2/1) with the filters Key1: 1, Key2: I2, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_FilterOther_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'V0,FI');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('FI ok', 'Yes');
        Observer.Expect('log FI', 'IF- Yes 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I2/1;IF= Yes 1/I2/1;IR 1/I2/1;IC 1/I2/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S1, Key3: 1|1/S1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: I2, Key3: 1|1/I2/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_FilterOther_Capture_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: V0, FI, CAP, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S1/1) with the filters Key1: 1, Key2: S1, Key3: 1, on the invoice part 1 row (1/I2/1) with the filters Key1: 1, Key2: I2, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_FilterOther_Capture_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'V0,FI,CAP');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('FI ok', 'Yes');
        Observer.Expect('log FI', 'IF- Yes 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I2/1;IF= Yes 1/I2/1;IR 1/I2/1;IC 1/I2/1;');
        Observer.Expect('CAP ok', 'Yes');
        Observer.Expect('log CAP', 'HCapture 1|Key1: 1, Key2: S1, Key3: 1|1/S1/1;SF=> Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;IF=> Yes 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I2/1;IN-1=0 1/I2/1;IF= Yes 1/I2/1;IR 1/I2/1;IC 1/I2/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S1, Key3: 1|1/S1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: I2, Key3: 1|1/I2/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_FilterOwn_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: V0, FS, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S2/1) with the filters Key1: 1, Key2: S2, Key3: 1, on the invoice part 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_FilterOwn_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'V0,FS');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('FS ok', 'Yes');
        Observer.Expect('log FS', 'SF- Yes 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SF= Yes 1/S2/1;SR 1/S2/1;SC 1/S2/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S2, Key3: 1|1/S2/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_FilterOwn_Validate_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: FS, V0, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S2/1) with the filters Key1: 1, Key2: S2, Key3: 1, on the invoice part 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_FilterOwn_Validate_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'FS,V0');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('FS ok', 'Yes');
        Observer.Expect('log FS', 'SF- off;SC 1/S2/0;SC 1/S2/0;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SN-1=0 1/S2/1;SF= Yes 1/S2/1;SR 1/S2/1;SC 1/S2/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S2, Key3: 1|1/S2/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_Back_SelRow_OtherRow: guard in OnOpenPage yes; handler steps: V0, V1, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the invoice part (the current menu) gives 1 row (1/I1/1) with the filters Key1: 1, Key2: I1, Key3: 1, on the shipment part 1 row (1/S1/1) with the filters Key1: 1, Key2: S1, Key3: 1.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_Back_SelRow_OtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, false, 'V0,V1');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;IInit Yes;SF=>< off;SC 1//0;SC 1//0;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('V1 ok', 'Yes');
        Observer.Expect('log V1', 'HValidate 1;IInit Yes;IF=>< Yes 1/I1/1;IR 1/I1/1;IN1=1 1/I2/1;IR 1/I2/1;IN1=1 1/I2/2;IR 1/I2/2;IN1=0 1/I2/2;IR 1/I1/1;IN-1=0 1/I1/1;IF= Yes 1/I1/1;IR 1/I1/1;IC 1/I1/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '1');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: I1, Key3: 1|1/I1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '1|Key1: 1, Key2: S1, Key3: 1|1/S1/1');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_B_Validate_NoOpenGuard_SelRow_OtherNoRow: guard in OnOpenPage no; handler steps: V0, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 1 row (1/S1/1) with the filters Key1: 1, Key2: S1, Key3: 1, on the invoice part 0 rows with the filters Key1: 1, Key2: '', Key3: 0.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_NoOpenGuard_SelRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, false, 'V0');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('V0 ok', 'Yes');
        Observer.Expect('log V0', 'HValidate 0;SInit Yes;SF=>< Yes 1/S1/1;SR 1/S1/1;SN1=1 1/S1/2;SR 1/S1/2;SN1=1 1/S2/1;SR 1/S2/1;SN1=0 1/S2/1;SR 1/S1/1;SN-1=0 1/S1/1;SF= Yes 1/S1/1;SR 1/S1/1;SC 1/S1/1;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '1|Key1: 1, Key2: S1, Key3: 1|1/S1/1');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_C_NoGuard_None_SelNoRow_OtherNoRow: guard in OnOpenPage no; handler steps: none, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 0 rows with the filters Key1: 1, Key2: '', Key3: 0, on the invoice part 0 rows with the filters Key1: 1, Key2: '', Key3: 0. Both parts are hidden and neither guard is set (OnFindRecord logs off).
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_C_NoGuard_None_SelNoRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, false, '');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_C_NoGuard_FilterOwn_SelNoRow_OtherNoRow: guard in OnOpenPage no; handler steps: FS, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 0 rows with the filters Key1: 1, Key2: S2, Key3: 0, on the invoice part 0 rows with the filters Key1: 1, Key2: '', Key3: 0. Both parts are hidden and neither guard is set (OnFindRecord logs off).
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_C_NoGuard_FilterOwn_SelNoRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, false, 'FS');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('FS ok', 'Yes');
        Observer.Expect('log FS', 'SF- off;SC 1/S2/0;SC 1/S2/0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '0|Key1: 1, Key2: S2, Key3: 0');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_C_NoGuard_FilterOther_SelNoRow_OtherNoRow: guard in OnOpenPage no; handler steps: FI, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 0 rows with the filters Key1: 1, Key2: '', Key3: 0, on the invoice part 0 rows with the filters Key1: 1, Key2: I2, Key3: 0. Both parts are hidden and neither guard is set (OnFindRecord logs off).
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_C_NoGuard_FilterOther_SelNoRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, false, 'FI');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('FI ok', 'Yes');
        Observer.Expect('log FI', 'IF- off;IC 1/I2/0;IC 1/I2/0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: I2, Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_D_NoGuardVisible_None_SelNoRow_OtherNoRow: guard in OnOpenPage no; both parts made visible in OnOpenPage without Initialize; handler steps: none, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 0 rows with the filters Key1: 1, Key2: '', Key3: 0, on the invoice part 0 rows with the filters Key1: 1, Key2: '', Key3: 0. Both parts are visible and neither guard is set (OnFindRecord logs off): the guard, not the visibility, leaves the part without a current row.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_D_NoGuardVisible_None_SelNoRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, true, '');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;HShow;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_D_NoGuardVisible_FilterOwn_SelNoRow_OtherNoRow: guard in OnOpenPage no; both parts made visible in OnOpenPage without Initialize; handler steps: FS, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 0 rows with the filters Key1: 1, Key2: S2, Key3: 0, on the invoice part 0 rows with the filters Key1: 1, Key2: '', Key3: 0. Both parts are visible and neither guard is set (OnFindRecord logs off): the guard, not the visibility, leaves the part without a current row.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_D_NoGuardVisible_FilterOwn_SelNoRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, true, 'FS');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;HShow;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('FS ok', 'Yes');
        Observer.Expect('log FS', 'SF- off;SC 1/S2/0;SC 1/S2/0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '0|Key1: 1, Key2: S2, Key3: 0');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;

    // SSG_D_NoGuardVisible_FilterOther_SelNoRow_OtherNoRow: guard in OnOpenPage no; both parts made visible in OnOpenPage without Initialize; handler steps: FI, then OK.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; after OK, SetSelectionFilter on the shipment part (the current menu) gives 0 rows with the filters Key1: 1, Key2: '', Key3: 0, on the invoice part 0 rows with the filters Key1: 1, Key2: I2, Key3: 0. Both parts are visible and neither guard is set (OnFindRecord logs off): the guard, not the visibility, leaves the part without a current row.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_D_NoGuardVisible_FilterOther_SelNoRow_OtherNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, true, 'FI');
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Observer.Observe('run ok', Format(SsgTryRun(Host, Result)));
        Observer.ObserveError('run');
        Observer.Observe('result', Format(Result));
        for i := 1 to SsgNames.Count() do
            Observer.Observe(SsgNames.Get(i), SsgValues.Get(i));
        Observer.Observe('log closed', Log.Take());
        Menu := Host.CurrentMenu();
        Observer.Observe('menu', Format(Menu));
        Observer.Observe('sel ok', Format(SsgTrySel(Host, Menu, SelText)));
        Observer.ObserveError('sel');
        Observer.Observe('sel', SelText);
        Observer.Observe('log sel', Log.Take());
        Observer.Observe('sel other ok', Format(SsgTrySel(Host, 1 - Menu, SelText)));
        Observer.ObserveError('sel other');
        Observer.Observe('sel other', SelText);
        Observer.Observe('log sel other', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen;HShow;SF=>< off;SC 1//0;SC 1//0;IF=>< off;IC 1//0;IC 1//0;');
        Observer.Expect('FI ok', 'Yes');
        Observer.Expect('log FI', 'IF- off;IC 1/I2/0;IC 1/I2/0;');
        Observer.Expect('ok ok', 'Yes');
        Observer.Expect('log ok', '');
        Observer.Expect('log closed', '');
        Observer.Expect('menu', '0');
        Observer.Expect('sel ok', 'Yes');
        Observer.Expect('sel|text', '');
        Observer.Expect('sel|code', '');
        Observer.Expect('sel', '0|Key1: 1, Key2: '''', Key3: 0');
        Observer.Expect('log sel', '');
        Observer.Expect('sel other ok', 'Yes');
        Observer.Expect('sel other|text', '');
        Observer.Expect('sel other|code', '');
        Observer.Expect('sel other', '0|Key1: 1, Key2: I2, Key3: 0');
        Observer.Expect('log sel other', '');
        Observer.Verify();
    end;
}
