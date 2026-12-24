// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Probe: written against BC 27.5, 28.5 and 29.0; values measured on 28.5. A generated matrix: one test per cell,
// each asserting the whole event log of the cell.
// Topic: what a Page variable holds after a run, a refused close, or TestPage.Close() in a handler. The row a second run stands on.
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets all fields of the log before it uses it.

codeunit 76916 "PVS Log"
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

codeunit 76917 "PVS Held"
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

table 76918 "PVS Row"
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

page 76919 "PVS DR"
{
    PageType = StandardDialog;
    SourceTable = "PVS Row";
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
        Log: Codeunit "PVS Log";
        Details: Text;
        Counter: Integer;
}

page 77014 "PVS CR"
{
    PageType = Card;
    SourceTable = "PVS Row";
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
        Log: Codeunit "PVS Log";
        Details: Text;
        Counter: Integer;
}

page 77016 "PVS LR"
{
    PageType = List;
    SourceTable = "PVS Row";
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
        Log: Codeunit "PVS Log";
        Details: Text;
        Counter: Integer;
}

codeunit 77017 "PVS T DR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVS Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNoneThenModalShow')]
    procedure R3_stand_DR_vm_none_a_vm()
    var
        P: Page "PVS DR";
        Row: Record "PVS Row";
    begin
        RunCount := 0;
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{} h1 hend qc:Cancel close run1=ok ans=Cancel le= [hello|0] state=ok open[hello|0]r1{} h1 hend qc:Cancel close run2=ok ans=Cancel ' +
            'le= [hello|0] state=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVS DR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVS DR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVS DR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNext(var P: TestPage "PVS DR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('next', TryNext(P));
        Log.Add('at' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNextThenModalShow(var P: TestPage "PVS DR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNext(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PVS DR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalOkThenModalShow(var P: TestPage "PVS DR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalOk(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNextok(var P: TestPage "PVS DR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('next', TryNext(P));
        Log.Add('at' + P.RowNo.Value());
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNextokThenModalShow(var P: TestPage "PVS DR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNextok(P)
        else
            ModalShow(P);
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVS DR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVS Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 5 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVS DR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVS DR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVS Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "PVS DR")
    begin
        if not P.Next() then Error('end');
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVS DR")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVS DR")
    begin
        P.Run();
    end;
}

codeunit 77018 "PVS T CR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVS Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNoneThenModalShow')]
    procedure R3_stand_CR_vm_none_a_vm()
    var
        P: Page "PVS CR";
        Row: Record "PVS Row";
    begin
        RunCount := 0;
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{} h1 hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0]r1{} h1 hend qc:OK close run2=ok ans=OK le= [hello|0] st' +
            'ate=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNoneThenModalShow')]
    procedure R3_between_CR_vm_none_a_then_view2_vm()
    var
        P: Page "PVS CR";
        Row: Record "PVS Row";
    begin
        RunCount := 0;
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Clear(Row);
        Row.SetRange(No, 2, 5);
        P.SetTableView(Row);
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{} h1 hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0]r1{No: 2..5} h2 hend qc:OK close run2=ok ans=OK le= [hel' +
            'lo|0] state=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVS CR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVS CR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVS CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNext(var P: TestPage "PVS CR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('next', TryNext(P));
        Log.Add('at' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNextThenModalShow(var P: TestPage "PVS CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNext(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PVS CR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalOkThenModalShow(var P: TestPage "PVS CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalOk(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNextok(var P: TestPage "PVS CR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('next', TryNext(P));
        Log.Add('at' + P.RowNo.Value());
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNextokThenModalShow(var P: TestPage "PVS CR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNextok(P)
        else
            ModalShow(P);
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVS CR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVS Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 5 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVS CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVS CR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVS Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "PVS CR")
    begin
        if not P.Next() then Error('end');
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVS CR")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVS CR")
    begin
        P.Run();
    end;
}

codeunit 77019 "PVS T LR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVS Log";
        Answer: Action;
        RunCount: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNoneThenModalShow')]
    procedure R3_stand_LR_vm_none_a_vm()
    var
        P: Page "PVS LR";
        Row: Record "PVS Row";
    begin
        RunCount := 0;
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{} h1 hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0]r1{} h1 hend qc:OK close run2=ok ans=OK le= [hello|0] st' +
            'ate=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNoneThenModalShow')]
    procedure R3_between_LR_vm_none_a_then_view2_vm()
    var
        P: Page "PVS LR";
        Row: Record "PVS Row";
    begin
        RunCount := 0;
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Clear(Row);
        Row.SetRange(No, 2, 5);
        P.SetTableView(Row);
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{} h1 hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0]r1{No: 2..5} h2 hend qc:OK close run2=ok ans=OK le= [hel' +
            'lo|0] state=ok row1= row2= row3= row4= row5=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVS LR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalShow(var P: TestPage "PVS LR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNoneThenModalShow(var P: TestPage "PVS LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNone(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNext(var P: TestPage "PVS LR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('next', TryNext(P));
        Log.Add('at' + P.RowNo.Value());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNextThenModalShow(var P: TestPage "PVS LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNext(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PVS LR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalOkThenModalShow(var P: TestPage "PVS LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalOk(P)
        else
            ModalShow(P);
    end;

    [ModalPageHandler]
    procedure ModalNextok(var P: TestPage "PVS LR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Result('next', TryNext(P));
        Log.Add('at' + P.RowNo.Value());
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNextokThenModalShow(var P: TestPage "PVS LR")
    begin
        RunCount += 1;
        if RunCount = 1 then
            ModalNextok(P)
        else
            ModalShow(P);
    end;

    [PageHandler]
    procedure RunShow(var P: TestPage "PVS LR")
    begin
        Log.Add('h' + P.RowNo.Value());
        Log.Add('hend');
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVS Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 5 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVS LR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVS LR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVS Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "PVS LR")
    begin
        if not P.Next() then Error('end');
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVS LR")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVS LR")
    begin
        P.Run();
    end;
}
