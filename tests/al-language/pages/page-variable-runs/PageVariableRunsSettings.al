// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Probe: written against BC 27.5, 28.5 and 29.0; values measured on 28.5. A generated matrix: one test per cell,
// each asserting the whole event log of the cell.
// Topic: what a Page variable holds after a run, a refused close, or TestPage.Close() in a handler. Settings changed between two runs.
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets all fields of the log before it uses it.

codeunit 97929 "PVT Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Refuser: Text;

    procedure Reset(NewRefuser: Text)
    begin
        Trace := '';
        Refuser := NewRefuser;
    end;

    procedure Add(EventText: Text)
    begin
        if Trace <> '' then
            Trace += ' ';
        Trace += EventText;
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;

    // True when this participant refuses the close.
    procedure Refuses(Who: Text): Boolean
    begin
        exit(Refuser = Who);
    end;

    // The result of a call: its error when it raised, else ok.
    procedure Result(Name: Text; Succeeded: Boolean)
    begin
        if Succeeded then
            Add(Name + '=ok')
        else
            Add(Name + '!' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;
}

codeunit 97930 "PVT Held"
{
    var
        Kept: Integer;

    procedure Put(NewKept: Integer)
    begin
        Kept := NewKept;
    end;

    procedure Get(): Integer
    begin
        exit(Kept);
    end;
}

table 77023 "PVT Row"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Note; Text[30]) { }
    }
    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

page 77024 "PVT D"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97902 "PVT C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97903 "PVT L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97904 "PVT F"
{
    PageType = ConfirmationDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97905 "PVT DI"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
        CurrPage.Caption := 'byinit';
        CurrPage.Editable := false;
        CurrPage.LookupMode := true;
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97908 "PVT CI"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
        CurrPage.Caption := 'byinit';
        CurrPage.Editable := false;
        CurrPage.LookupMode := true;
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97909 "PVT DR"
{
    PageType = StandardDialog;
    SourceTable = "PVT Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(RowNo; Rec.No)
            {
                ApplicationArea = All;
            }
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97910 "PVT CR"
{
    PageType = Card;
    SourceTable = "PVT Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(RowNo; Rec.No)
            {
                ApplicationArea = All;
            }
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

page 97911 "PVT LR"
{
    PageType = List;
    SourceTable = "PVT Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(RowNo; Rec.No)
            {
                ApplicationArea = All;
            }
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVT Log";
        Details: Text;
        Counter: Integer;
}

codeunit 97941 "PVT T D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVT Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [HandlerFunctions('ModalCloseThenModalShow')]
    procedure R3_set_D_vm_close_a_then_setlookup_getprop_vm()
    var
        P: Page "PVT D";
    begin
        RunCount := 0;
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('s<');
        Log.Result('s', TrySetlookup(P));
        Log.Add('>s');
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|lk=' + Format(P.LookupMode()));
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h|PVT D|Yes qc:Cancel close close=ok hle= hend run1!TestCodeUnit:The RunModal procedure could not close the page 77024 as it has al' +
            'ready been closed. ans=LookupOK le=TestCodeUnit s< init s=ok >s cap=PVT D|ed=Yes|lk=Yes [|0] state=ok open[|0] h|PVT D|Yes hend qc:LookupCancel close ' +
            'run2=ok ans=LookupCancel le=TestCodeUnit [|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVT D")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVT D")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNoneThenRunShow(var P: TestPage "PVT D")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunNone(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVT D")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVT D")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunShow(var P: TestPage "PVT D")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunClose(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVT D")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalShow(var P: TestPage "PVT D")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalClose(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVT D")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVT D")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVT D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TrySetcap(var P: Page "PVT D")
    begin
        P.Caption := 'capset';
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVT D")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVT D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TrySeted(var P: Page "PVT D")
    begin
        P.Editable(false);
    end;

    [TryFunction]
    local procedure TrySetlookup(var P: Page "PVT D")
    begin
        P.LookupMode(true);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVT D")
    begin
        P.Close();
    end;
}

codeunit 97942 "PVT T C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVT Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [HandlerFunctions('ModalNoneThenModalShow')]
    procedure R3_set_C_vm_none_a_then_seted_getprop_vm()
    var
        P: Page "PVT C";
    begin
        RunCount := 0;
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('s<');
        Log.Result('s', TrySeted(P));
        Log.Add('>s');
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|lk=' + Format(P.LookupMode()));
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h|PVT C|Yes hend qc:OK close run1=ok ans=OK le= s< s=ok >s cap=PVT C|ed=No|lk=No [hello|0] state=ok open[hello|0] h|PVT C|No hend q' +
            'c:OK close run2=ok ans=OK le= [hello|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVT C")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVT C")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNoneThenRunShow(var P: TestPage "PVT C")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunNone(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVT C")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVT C")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunShow(var P: TestPage "PVT C")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunClose(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVT C")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalShow(var P: TestPage "PVT C")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalClose(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVT C")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVT C")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVT C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TrySetcap(var P: Page "PVT C")
    begin
        P.Caption := 'capset';
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVT C")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVT C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TrySeted(var P: Page "PVT C")
    begin
        P.Editable(false);
    end;

    [TryFunction]
    local procedure TrySetlookup(var P: Page "PVT C")
    begin
        P.LookupMode(true);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVT C")
    begin
        P.Close();
    end;
}

codeunit 97946 "PVT T L"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVT Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [HandlerFunctions('ModalNone,RunShow')]
    procedure R3_set_L_vm_none_r_then_setcap_getprop_vr()
    var
        P: Page "PVT L";
        Fresh: Page "PVT L";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('s<');
        Log.Result('s', TrySetcap(P));
        Log.Add('>s');
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|lk=' + Format(P.LookupMode()));
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        // run2 stops before BC calls the page handler, and BC fails a test whose listed handler does not run: a second page variable opens the page.
        Fresh.Run();
        Observer.Expect('log',
            'init open[hello|0] h|PVT L|Yes hend qc:OK run1=ok ans=None le=FormCloseNotAllowed s< s=ok >s cap=capset|ed=Yes|lk=No [hello|1] state=ok run2!InvalidFo' +
            'rmHandle:A page with the identical handle has previously been registered. le=InvalidFormHandle init [|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVT L")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVT L")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNoneThenRunShow(var P: TestPage "PVT L")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunNone(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVT L")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVT L")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunShow(var P: TestPage "PVT L")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunClose(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVT L")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalShow(var P: TestPage "PVT L")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalClose(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVT L")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVT L")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVT L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TrySetcap(var P: Page "PVT L")
    begin
        P.Caption := 'capset';
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVT L")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVT L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TrySeted(var P: Page "PVT L")
    begin
        P.Editable(false);
    end;

    [TryFunction]
    local procedure TrySetlookup(var P: Page "PVT L")
    begin
        P.LookupMode(true);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVT L")
    begin
        P.Close();
    end;
}

codeunit 97947 "PVT T CI"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVT Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [HandlerFunctions('RunCloseThenRunShow')]
    procedure R3_set_CI_vr_close_a_then_setcap_getprop_vr()
    var
        P: Page "PVT CI";
    begin
        RunCount := 0;
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Add('s<');
        Log.Result('s', TrySetcap(P));
        Log.Add('>s');
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|lk=' + Format(P.LookupMode()));
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h|Select - byinit|Yes qc:LookupCancel close close=ok hle= hend run1=ok le= s< init s=ok >s cap=capset|ed=No|lk=Yes [|0] state=ok op' +
            'en[|0] h|Select - capset|Yes hend qc:LookupCancel close run2=ok le= init [|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVT CI")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVT CI")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNoneThenRunShow(var P: TestPage "PVT CI")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunNone(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVT CI")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVT CI")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunShow(var P: TestPage "PVT CI")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunClose(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVT CI")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalShow(var P: TestPage "PVT CI")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalClose(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVT CI")
    begin
        Log.Add('h|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVT CI")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVT CI")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TrySetcap(var P: Page "PVT CI")
    begin
        P.Caption := 'capset';
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVT CI")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVT CI")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TrySeted(var P: Page "PVT CI")
    begin
        P.Editable(false);
    end;

    [TryFunction]
    local procedure TrySetlookup(var P: Page "PVT CI")
    begin
        P.LookupMode(true);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVT CI")
    begin
        P.Close();
    end;
}

codeunit 97948 "PVT T CR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVT Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('RunNoneThenRunShow')]
    procedure R3_set_CR_vr_none_a_then_view2_vr()
    var
        P: Page "PVT CR";
        Row: Record "PVT Row";
    begin
        RunCount := 0;
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Add('s<');
        Log.Result('s', TryView2(P, Row));
        Log.Add('>s');
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{} h1|PVT CR - 1|Yes hend qc:OK close run1=ok le= s< init s=ok >s [|0] state=ok open[|0]r0{No: 2..5} h2|PVT CR - 2|Yes hend qc:OK ' +
            'close run2=ok le= init [|0] state=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVT CR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVT CR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNoneThenRunShow(var P: TestPage "PVT CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunNone(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVT CR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVT CR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunShow(var P: TestPage "PVT CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunClose(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVT CR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalShow(var P: TestPage "PVT CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalClose(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVT CR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVT CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVT Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 5 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVT CR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryView2(var P: Page "PVT CR"; var Row: Record "PVT Row")
    begin
        Row.SetRange(No, 2, 5);
        P.SetTableView(Row);
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVT CR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVT Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVT CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRec4(var P: Page "PVT CR"; var Row: Record "PVT Row")
    begin
        Row.Get(4);
        P.SetRecord(Row);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVT CR")
    begin
        P.Close();
    end;
}

codeunit 97949 "PVT T LR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVT Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNone,RunShow')]
    procedure R3_set_LR_vm_none_r_then_rec4_vr()
    var
        P: Page "PVT LR";
        Fresh: Page "PVT LR";
        Row: Record "PVT Row";
    begin
        Log.Reset('page');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('s<');
        Log.Result('s', TryRec4(P, Row));
        Log.Add('>s');
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        // run2 stops before BC calls the page handler, and BC fails a test whose listed handler does not run: a second page variable opens the page.
        Fresh.Run();
        Observer.Expect('log',
            'init open[hello|0]r0{} h1|PVT LR|Yes hend qc:OK run1=ok ans=None le=FormCloseNotAllowed s< s=ok >s [hello|1] state=ok run2!InvalidFormHandle:A page wi' +
            'th the identical handle has previously been registered. le=InvalidFormHandle init [|0] state=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVT LR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVT LR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNoneThenRunShow(var P: TestPage "PVT LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunNone(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVT LR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVT LR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunShow(var P: TestPage "PVT LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            RunClose(P)
        else
            RunShow(P);
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVT LR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalShow(var P: TestPage "PVT LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalClose(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVT LR")
    begin
        Log.Add('h' + P.RowNo.Value() + '|' + P.Caption() + '|' + Format(P.Editable()));
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVT LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVT Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 5 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVT LR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryView2(var P: Page "PVT LR"; var Row: Record "PVT Row")
    begin
        Row.SetRange(No, 2, 5);
        P.SetTableView(Row);
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVT LR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVT Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVT LR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRec4(var P: Page "PVT LR"; var Row: Record "PVT Row")
    begin
        Row.Get(4);
        P.SetRecord(Row);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVT LR")
    begin
        P.Close();
    end;
}
