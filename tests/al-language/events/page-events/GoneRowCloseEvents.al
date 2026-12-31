// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 53001 "SH Trace", codeunit 60019 ALTFixtureCleanup, table 94229 "LT Y80 Row"
// local object: the pages under test (page type, own triggers and SourceTableView are what the cells measure) and the subscribers to their events.
// Probe (al-runner 6924): OnQueryClosePageEvent and OnClosePageEvent of a page that BC closes by itself because an action deleted its row, as the
//   Sales Invoice card does after Post. Y89GoneSingleMove.al, Y80GoneRows.al and TestPageUpdateGoneRow.al measure the triggers of that close, without a
//   subscriber; ModalCloseEvents*.al and TestPageTriggerEvents.al measure the events of a close that the user or the code asks for. This file joins the two:
//   <page>_<open>_<row>_<action>: three pages, four ways to open them, the only / first / last row, and the action, with a normal close as control.
//   *_Veto: the subscriber to OnQueryClosePageEvent answers AllowClose := false.
//   Each trigger and event logs Rec.Id, whether the row can still be read, the filters of filter group 2 (from SourceTableView) and Count.
// Result: not measured yet; each test reports what BC does (Observer.Finish) and fails on purpose.
// BC versions: 27-29

codeunit 92238 "EVT GoneClose Reader"
{
    procedure State(var Row: Record "LT Y80 Row") Result: Text
    var
        Stored: Record "LT Y80 Row";
        Group: Integer;
    begin
        Group := Row.FilterGroup();
        Row.FilterGroup(2);
        Result := StrSubstNo('id=%1 stored=%2 view=%3 count=%4', Row.Id, Stored.Get(Row.Id), Row.GetFilters(), Row.Count());
        Row.FilterGroup(Group);
    end;
}

codeunit 92239 "EVT GoneClose Subs"
{
    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "EVT GoneClose Reader";

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneClose Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryCard(var Rec: Record "LT Y80 Row"; var AllowClose: Boolean)
    begin
        Trace.Add('event query allow=' + Format(AllowClose) + ' ' + Reader.State(Rec));
        if not Trace.Answer('allow') then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneClose Card", 'OnClosePageEvent', '', false, false)]
    local procedure CloseCard(var Rec: Record "LT Y80 Row")
    begin
        Trace.Add('event close ' + Reader.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneClose CardBare", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryCardBare(var Rec: Record "LT Y80 Row"; var AllowClose: Boolean)
    begin
        Trace.Add('event query allow=' + Format(AllowClose) + ' ' + Reader.State(Rec));
        if not Trace.Answer('allow') then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneClose CardBare", 'OnClosePageEvent', '', false, false)]
    local procedure CloseCardBare(var Rec: Record "LT Y80 Row")
    begin
        Trace.Add('event close ' + Reader.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneClose Doc", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryDoc(var Rec: Record "LT Y80 Row"; var AllowClose: Boolean)
    begin
        Trace.Add('event query allow=' + Format(AllowClose) + ' ' + Reader.State(Rec));
        if not Trace.Answer('allow') then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneClose Doc", 'OnClosePageEvent', '', false, false)]
    local procedure CloseDoc(var Rec: Record "LT Y80 Row")
    begin
        Trace.Add('event close ' + Reader.State(Rec));
    end;
}

page 92238 "EVT GoneClose Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT Y80 Row";
    SourceTableView = where(Num = const(1));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
            action(DeleteUpdate)
            {
                trigger OnAction()
                begin
                    Rec.Delete(true);
                    CurrPage.Update(false);
                end;
            }
            action(CloseAct)
            {
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Trace.Add('trigger query ' + Format(CloseAction) + ' ' + Reader.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Trace.Add('trigger close ' + Reader.State(Rec));
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Format(Rec.Id));
    end;

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "EVT GoneClose Reader";
}

page 92239 "EVT GoneClose CardBare"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT Y80 Row";
    SourceTableView = where(Num = const(1));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
            action(DeleteUpdate)
            {
                trigger OnAction()
                begin
                    Rec.Delete(true);
                    CurrPage.Update(false);
                end;
            }
            action(CloseAct)
            {
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }
}

page 92240 "EVT GoneClose Doc"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT Y80 Row";
    SourceTableView = where(Num = const(1));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
            action(DeleteUpdate)
            {
                trigger OnAction()
                begin
                    Rec.Delete(true);
                    CurrPage.Update(false);
                end;
            }
            action(CloseAct)
            {
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Trace.Add('trigger query ' + Format(CloseAction) + ' ' + Reader.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Trace.Add('trigger close ' + Reader.State(Rec));
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Format(Rec.Id));
    end;

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "EVT GoneClose Reader";
}

codeunit 92240 "EVT GoneClose Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Trace: Codeunit "SH Trace";
        ModalStep: Text;
        ModalAnswer: Text;

    // Rows 10 and 20 match the SourceTableView, row 30 does not. Row is the row the page opens on.
    local procedure Initialize(var Row: Record "LT Y80 Row"; Rows: Integer; Start: Integer; Allow: Boolean)
    begin
        FixtureCleanup.Initialize();
        Row.DeleteAll();
        Add(10, 1);
        if Rows = 2 then
            Add(20, 1);
        Add(30, 2);
        Row.Get(Start);
        Trace.Reset();
        Trace.SetAnswer('allow', Allow);
        ModalAnswer := '';
        ClearLastError();
    end;

    local procedure Add(Id: Integer; Num: Integer)
    var
        Row: Record "LT Y80 Row";
    begin
        Row.Id := Id;
        Row.Num := Num;
        Row.Insert();
    end;

    local procedure Answer(Returned: Boolean) Result: Text
    begin
        Result := 'returned';
        if not Returned then
            Result := 'raised ' + GetLastErrorCode() + '|' + GetLastErrorText();
        ClearLastError();
    end;

    local procedure Stored(): Text
    var
        Row: Record "LT Y80 Row";
    begin
        exit(Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryCard(var Target: TestPage "EVT GoneClose Card"; Step: Text)
    begin
        case Step of
            'Delete':
                Target.Delete.Invoke();
            'DeleteUpdate':
                Target.DeleteUpdate.Invoke();
            'CloseAct':
                Target.CloseAct.Invoke();
            'Close':
                Target.Close();
            'OK':
                Target.OK().Invoke();
            'Read':
                Trace.Add('shown ' + Target.IdCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCard(var Target: TestPage "EVT GoneClose Card")
    begin
        Trace.Take();
        ModalAnswer := Answer(TryCard(Target, ModalStep));
        Trace.Add('handler acted');
        ModalAnswer += ', read ' + Answer(TryCard(Target, 'Read'));
    end;

    [TryFunction]
    local procedure TryCardBare(var Target: TestPage "EVT GoneClose CardBare"; Step: Text)
    begin
        case Step of
            'Delete':
                Target.Delete.Invoke();
            'DeleteUpdate':
                Target.DeleteUpdate.Invoke();
            'CloseAct':
                Target.CloseAct.Invoke();
            'Close':
                Target.Close();
            'OK':
                Target.OK().Invoke();
            'Read':
                Trace.Add('shown ' + Target.IdCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCardBare(var Target: TestPage "EVT GoneClose CardBare")
    begin
        Trace.Take();
        ModalAnswer := Answer(TryCardBare(Target, ModalStep));
        Trace.Add('handler acted');
        ModalAnswer += ', read ' + Answer(TryCardBare(Target, 'Read'));
    end;

    [TryFunction]
    local procedure TryDoc(var Target: TestPage "EVT GoneClose Doc"; Step: Text)
    begin
        case Step of
            'Delete':
                Target.Delete.Invoke();
            'DeleteUpdate':
                Target.DeleteUpdate.Invoke();
            'CloseAct':
                Target.CloseAct.Invoke();
            'Close':
                Target.Close();
            'OK':
                Target.OK().Invoke();
            'Read':
                Trace.Add('shown ' + Target.IdCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure ModalDoc(var Target: TestPage "EVT GoneClose Doc")
    begin
        Trace.Take();
        ModalAnswer := Answer(TryDoc(Target, ModalStep));
        Trace.Add('handler acted');
        ModalAnswer += ', read ' + Answer(TryDoc(Target, 'Read'));
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 20, true);
        Target.OpenEdit();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 20, true);
        Target.OpenView();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 20, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 2, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 1, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 20, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'CloseAct';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   with its own close triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card with its own close triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card with its own close triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, false);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 20, true);
        Target.OpenEdit();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 20, true);
        Target.OpenView();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 20, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 2, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 1, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Card without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Card without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Card without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 20, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Card without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'CloseAct';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Card
    //   without triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Card without triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Card without triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, false);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Document with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Document with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Document with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 20, true);
        Target.OpenEdit();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Document with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with OpenEdit.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with OpenEdit, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Document with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Document with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Document with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 20, true);
        Target.OpenView();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Document with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with OpenView.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with OpenView, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Document with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Document with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Document with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 20, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Document with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with a trapped Page.Run.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with a trapped Page.Run, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 2, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with a trapped Page.Run, when the subscriber answers AllowClose :=
    //   false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 1, 10, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row and calls
    //   CurrPage.Update(false), on a Document with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_First_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_First_DeleteUpdate()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows and
    //   calls CurrPage.Update(false), on a Document with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Last_Delete()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the last of two rows, on a
    //   Document with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 20, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_CloseAct()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that calls CurrPage.Close() on its only
    //   row (control), on a Document with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'CloseAct';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Close()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with Page.RunModal.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, true);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes its only row, on a Document
    //   with its own close triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_First_Delete_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for an action that deletes the first of two rows, on a
    //   Document with its own close triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 2, 10, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Close_Veto()
    // CLAIM: which close triggers and events run, in what order and with what Rec, for Close (OK on a modal page) on its only row
    //   (control), on a Document with its own close triggers opened with Page.RunModal, when the subscriber answers AllowClose := false.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 1, 10, false);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Finish();
    end;
}
