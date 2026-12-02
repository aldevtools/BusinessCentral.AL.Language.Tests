// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); shared table 50001 "ALT Shape 01", pages 91252 / 91254, log codeunit 91253 and test codeunit 91255
// Probe: written against BC 29 and checked on the corpus CI matrix (27, 28, 29); every literal asserted below is what BC produced.
// Facts: CurrPage.Update(false) and CurrPage.Update(true) called by an action on a list page whose current record is not a stored row: a list opened with
//   OpenView while its table has rows, the draft row after New(), and a list whose view shows no row at all (the page filters every row out in OnOpenPage)
//   while the table has rows. The log records every OnAfterGetCurrRecord (key of Rec and the row count seen), the key of Rec before and after Update,
//   and whether the call raised an error.
// BC versions: 27, 28, 29
codeunit 91253 "LT SC Upd Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Clear2()
    begin
        Clear(Lines);
    end;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Joined(): Text
    var
        Line: Text;
        Result: Text;
    begin
        foreach Line in Lines do begin
            if Result <> '' then
                Result += ' ; ';
            Result += Line;
        end;
        exit(Result);
    end;
}

page 91252 "LT SC Upd List"
{
    PageType = List;
    SourceTable = "ALT Shape 01";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LT SC Upd Log";
                begin
                    Log.Add('before id=' + Format(Rec.Id));
                    CurrPage.Update(false);
                    Log.Add('after id=' + Format(Rec.Id));
                end;
            }
            action(UpdateTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LT SC Upd Log";
                begin
                    Log.Add('before id=' + Format(Rec.Id));
                    CurrPage.Update(true);
                    Log.Add('after id=' + Format(Rec.Id));
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SC Upd Log";
    begin
        Log.Add('agcr id=' + Format(Rec.Id) + ' count=' + Format(Rec.Count()));
    end;
}

page 91254 "LT SC Upd Empty View List"
{
    PageType = List;
    SourceTable = "ALT Shape 01";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LT SC Upd Log";
                begin
                    Log.Add('before id=' + Format(Rec.Id));
                    CurrPage.Update(false);
                    Log.Add('after id=' + Format(Rec.Id));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Id, -5);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SC Upd Log";
    begin
        Log.Add('agcr id=' + Format(Rec.Id) + ' count=' + Format(Rec.Count()));
    end;
}

codeunit 91255 "LT SC Update Empty Row"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "ALT Shape 01";
        Log: Codeunit "LT SC Upd Log";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Log.Clear2();
    end;

    [TryFunction]
    local procedure TryInvokeOpenView(UpdateSave: Boolean)
    var
        TP: TestPage "LT SC Upd List";
    begin
        TP.OpenView();
        if UpdateSave then
            TP.UpdateTrue.Invoke()
        else
            TP.UpdateFalse.Invoke();
        TP.Close();
    end;

    [Test]
    procedure OpenView_RowsExist_ActionUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SC Upd Log";
    begin
        Seed();
        Observer.Observe('update false completed', Format(TryInvokeOpenView(false)));
        Observer.Observe('update false log', Log.Joined());
        Seed();
        Observer.Observe('update true completed', Format(TryInvokeOpenView(true)));
        Observer.Observe('update true log', Log.Joined());
        Observer.Expect('update false completed', 'Yes');
        Observer.Expect('update false log', 'agcr id=1 count=2 ; before id=1 ; after id=1 ; agcr id=1 count=2');
        Observer.Expect('update true completed', 'Yes');
        Observer.Expect('update true log', 'agcr id=1 count=2 ; before id=1 ; after id=1 ; agcr id=1 count=2');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNewThenInvoke()
    var
        TP: TestPage "LT SC Upd List";
    begin
        TP.OpenView();
        TP.New();
        TP.UpdateFalse.Invoke();
        TP.Close();
    end;

    [Test]
    procedure OpenView_NewDraftRow_ActionUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SC Upd Log";
        Row: Record "ALT Shape 01";
    begin
        Seed();
        Observer.Observe('completed', Format(TryNewThenInvoke()));
        Observer.Observe('log', Log.Joined());
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('completed', 'Yes');
        Observer.Expect('log', 'agcr id=1 count=2 ; agcr id=0 count=2 ; before id=0 ; after id=0 ; agcr id=1 count=2');
        Observer.Expect('rows after', '2');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEmptyViewInvoke()
    var
        TP: TestPage "LT SC Upd Empty View List";
    begin
        TP.OpenView();
        TP.UpdateFalse.Invoke();
        TP.Close();
    end;

    [Test]
    procedure OpenView_ViewShowsNoRowWhileTableHasRows_ActionUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SC Upd Log";
        Row: Record "ALT Shape 01";
    begin
        Seed();
        Observer.Observe('completed', Format(TryEmptyViewInvoke()));
        Observer.Observe('log', Log.Joined());
        Observer.Observe('rows after', Format(Row.Count()));
        Observer.Expect('completed', 'Yes');
        Observer.Expect('log', 'before id=0 ; after id=0');
        Observer.Expect('rows after', '2');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "PG6 XT Row";
    begin
        Observer.Discard();
        Row.DeleteAll();
        AddRow('A', 'alpha');
        AddRow('B', 'bravo');
        AddRow('C', 'charlie');
        AddRow('D', 'delta');
        Log.Reset();
    end;

    local procedure AddRow(RowCode: Code[10]; RowName: Text[30])
    var
        Row: Record "PG6 XT Row";
    begin
        Row.Init();
        Row."Code" := RowCode;
        Row.Name := RowName;
        Row.Insert();
    end;

    local procedure Say(Name: Text)
    begin
        Observer.Observe(Name, Log.Take());
    end;

    [Test]
    procedure List_ExtensionOnly_OpenView_LastPreviousGoToKey()
    var
        P: TestPage "PG6 XT List";
    begin
        Initialize();
        P.OpenView();
        Say('open');
        P.Last();
        Say('last');
        P.Previous();
        Say('previous');
        P.GoToKey('B');
        Say('gotokey-b');
        P.Close();
        Say('closed');
        Observer.Expect('open', '[x-agr(A) x-agr(B) x-agr(C) x-agr(D) x-agr(A) x-agr(A) x-agcr(A)]');
        Observer.Expect('last', '[x-agr(D) x-agr(D) x-agcr(D)]');
        Observer.Expect('previous', '[x-agr(C) x-agr(C) x-agcr(C)]');
        Observer.Expect('gotokey-b', '[x-agr(A) x-agr(A) x-agcr(A) x-agr(B) x-agr(B) x-agcr(B)]');
        Observer.Expect('closed', '[]');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG6 XT Log";

    [TryFunction]
    local procedure TryOpenRoleCenter(var Rc: TestPage "LT CA Role Center")
    begin
        Rc.OpenView();
    end;

    [TryFunction]
    local procedure TryRcCaption(var Rc: TestPage "LT CA Role Center"; var C: Text)
    begin
        C := Rc.Caption();
    end;

    [TryFunction]
    local procedure TryInvokeRcAction(var Rc: TestPage "LT CA Role Center")
    var
        L: TestPage "LT CA List";
    begin
        L.Trap();
        Rc.RcAction.Invoke();
        L.Close();
    end;

    [Test]
    procedure Ca03_RoleCenter_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Rc: TestPage "LT CA Role Center";
        C: Text;
    begin
        if TryOpenRoleCenter(Rc) then
            Observer.Observe('openview', 'ok')
        else
            Observer.ObserveError('openview');
        if TryRcCaption(Rc, C) then
            Observer.Observe('caption', C)
        else
            Observer.ObserveError('caption');
        if TryInvokeRcAction(Rc) then
            Observer.Observe('invoke', 'ok')
        else
            Observer.ObserveError('invoke');
        Observer.Expect('openview', 'ok');
        Observer.Expect('caption', 'LT CA Role Center Caption');
        Observer.Expect('invoke', 'ok');
        Observer.Verify();
    end;
}
