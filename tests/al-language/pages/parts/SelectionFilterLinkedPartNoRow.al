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
//   Cells SSG_<group>_..., 16 in all: (A) guard set in OnOpenPage (invoice part); (B) guard set from the menu field OnValidate
//   (shipment part, no CurrPage.Update), with filters on the own or the other part, before or after, and back; (C) no guard at all.
//   Steps: V0/V1 = menu SetValue, FS/FI = TestPart Filter.SetFilter(Key2) on part S/I, CAP = host action that logs the current part's
//   selection before the close. Trace (SH Trace): <part>F<Which> <found> <key> (OnFindRecord, 'off' = guard false), <part>N<steps>=<moved>,
//   <part>R (OnAfterGetRecord), <part>C (OnAfterGetCurrRecord), <part>Init, HOpen, HValidate, HCapture. Every TestPage step, the RunModal
//   and the page variable reads run in try functions, so a refused step is observed with its error.
//   Result: still measuring (Observer.Finish); each cell lists its observations.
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

    local procedure SsgStart(OpenGuard: Boolean; Steps: Text)
    var
        Row: Record "ALT Universal";
        Line: Record "ALT Composite";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Log.Reset();
        Log.SetAnswer('ssg.openguard', OpenGuard);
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

    // SSG_A_Open_None: guard in OnOpenPage yes; handler steps: none, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_None()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, '');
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
        Observer.Finish();
    end;

    // SSG_A_Open_FilterOwn: guard in OnOpenPage yes; handler steps: FI, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_FilterOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'FI');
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
        Observer.Finish();
    end;

    // SSG_A_Open_FilterOther: guard in OnOpenPage yes; handler steps: FS, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_FilterOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'FS');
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
        Observer.Finish();
    end;

    // SSG_A_Open_None_Capture: guard in OnOpenPage yes; handler steps: CAP, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_None_Capture()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'CAP');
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
        Observer.Finish();
    end;

    // SSG_A_Open_FilterOwn_Capture: guard in OnOpenPage yes; handler steps: FI, CAP, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_A_Open_FilterOwn_Capture()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'FI,CAP');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_None: guard in OnOpenPage yes; handler steps: V0, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_None()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'V0');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_None_Capture: guard in OnOpenPage yes; handler steps: V0, CAP, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_None_Capture()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'V0,CAP');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_FilterOther: guard in OnOpenPage yes; handler steps: V0, FI, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_FilterOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'V0,FI');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_FilterOther_Capture: guard in OnOpenPage yes; handler steps: V0, FI, CAP, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_FilterOther_Capture()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'V0,FI,CAP');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_FilterOwn: guard in OnOpenPage yes; handler steps: V0, FS, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_FilterOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'V0,FS');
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
        Observer.Finish();
    end;

    // SSG_B_FilterOwn_Validate: guard in OnOpenPage yes; handler steps: FS, V0, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_FilterOwn_Validate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'FS,V0');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_Back: guard in OnOpenPage yes; handler steps: V0, V1, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_Back()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(true, 'V0,V1');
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
        Observer.Finish();
    end;

    // SSG_B_Validate_NoOpenGuard: guard in OnOpenPage no; handler steps: V0, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_B_Validate_NoOpenGuard()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, 'V0');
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
        Observer.Finish();
    end;

    // SSG_C_NoGuard_None: guard in OnOpenPage no; handler steps: none, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_C_NoGuard_None()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, '');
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
        Observer.Finish();
    end;

    // SSG_C_NoGuard_FilterOwn: guard in OnOpenPage no; handler steps: FS, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_C_NoGuard_FilterOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, 'FS');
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
        Observer.Finish();
    end;

    // SSG_C_NoGuard_FilterOther: guard in OnOpenPage no; handler steps: FI, then OK.
    [Test]
    [HandlerFunctions('SsgHostHandler')]
    procedure SSG_C_NoGuard_FilterOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: Page "PG SSG Host";
        Result: Action;
        SelText: Text;
        Menu: Integer;
        i: Integer;
    begin
        SsgStart(false, 'FI');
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
        Observer.Finish();
    end;
}
