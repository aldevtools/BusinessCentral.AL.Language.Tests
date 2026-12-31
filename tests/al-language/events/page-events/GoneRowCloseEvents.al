// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 53001 "SH Trace", codeunit 60019 ALTFixtureCleanup, table 94229 "LT Y80 Row"
// local object: the pages under test (page type, own triggers and SourceTableView are what the cells measure) and the subscribers to their events.
// Probe (al-runner 6924): OnQueryClosePageEvent and OnClosePageEvent of a page that BC closes by itself because an action deleted its row, as the
//   Sales Invoice card does after Post. Y89GoneSingleMove.al, Y80GoneRows.al and TestPageUpdateGoneRow.al measure the triggers of that close, without a
//   subscriber; ModalCloseEvents*.al and TestPageTriggerEvents.al measure the events of a close that the user or the code asks for. This file joins the two:
//   <page>_<open>_<row>_<action>: three pages, four ways to open them, the only / first / last row, and the action, with a normal close as control.
//   *_Veto: the subscriber to OnQueryClosePageEvent answers AllowClose := false.
//   Ending: RaisesBothEvents = OnQueryClosePageEvent and OnClosePageEvent; NoClosePageEvent = the veto, OnClosePageEvent is not raised.
//   Each trigger and event logs Rec.Id, whether the row can still be read, the filters of filter group 2 (from SourceTableView) and Count.
// Result (120 tests, the same on 27.5, 28.5 and 29.0): a page that BC closes because an action deleted its row raises both events, in the order
//   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent. The events get the Rec of the triggers: blank with Count 0 when no row
//   is left, else the row that is left. After a delete, AllowClose := false keeps the page open: OnClosePage and OnClosePageEvent do not
//   run, the page reads the row that is left again, and the next close asks again; the modal page also stays open after a vetoed OK. A vetoed Close()
//   of OpenEdit, OpenView or a trapped Page.Run also stops both, but the TestPage is then not open for the test: a read and a second Close raise
//   TestPageNotOpened, and no event runs. Otherwise the four ways to open answer alike; only the CloseAction differs (OK on a non-modal page,
//   LookupCancel or LookupOK on the modal page).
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

    // Rows Base + 1 and Base + 2 match the SourceTableView, row Base + 3 does not. Row is the row the page opens on.
    // Every test has its own Base, so a log line names the test it belongs to.
    local procedure Initialize(var Row: Record "LT Y80 Row"; Base: Integer; Rows: Integer; Start: Integer; Allow: Boolean)
    begin
        FixtureCleanup.Initialize();
        Row.DeleteAll();
        Add(Base + 1, 1);
        if Rows = 2 then
            Add(Base + 2, 1);
        Add(Base + 3, 2);
        Row.Get(Base + Start);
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

    // BC keeps a page open after a veto, also when the TestPage of the test is gone. Such a page moves to the rows of a later test, closes when that
    // test deletes a row, and writes in its log. With the veto off, a delete on another page of the table closes them; some of them only close when that
    // page was opened with Page.Run, not with OpenEdit. So both delete a row, and then both do it again and return the log: only the lines of their own
    // page, when nothing is left open.
    local procedure CloseLeftOpen(): Text
    begin
        Trace.SetAnswer('allow', true);
        DeleteOnCard(false);
        DeleteOnCard(true);
        exit(DeleteOnCard(false) + DeleteOnCard(true));
    end;

    local procedure DeleteOnCard(WithRun: Boolean): Text
    var
        Row: Record "LT Y80 Row";
        Target: TestPage "EVT GoneClose Card";
    begin
        Row.DeleteAll();
        Add(901, 1);
        if WithRun then begin
            Target.Trap();
            Page.Run(Page::"EVT GoneClose Card");
        end else
            Target.OpenEdit();
        Trace.Take();
        Target.Delete.Invoke();
        exit(Trace.Take());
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
    procedure GoneRowCloseEvents_Card_Edit_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with OpenEdit, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 5, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 6;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card with its own close triggers opened
    //   with OpenEdit, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and
    //   Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 10, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 11;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with OpenEdit, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 17 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 15, 2, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 16;agr 17;trigger query OK id=17 stored=Yes view=Num: 1 count=1;event query allow=Yes id=17 stored=Yes view=Num: 1 count=1;trigger close id=17 stored=Yes view=Num: 1 count=1;event close id=17 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card with its own close triggers
    //   opened with OpenEdit, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on
    //   row 22 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 20, 2, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 21;agr 22;trigger query OK id=22 stored=Yes view=Num: 1 count=1;event query allow=Yes id=22 stored=Yes view=Num: 1 count=1;trigger close id=22 stored=Yes view=Num: 1 count=1;event close id=22 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card with its own close triggers opened with OpenEdit, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 26 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 25, 2, 2, true);
        Target.OpenEdit();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 27;agr 26;trigger query OK id=26 stored=Yes view=Num: 1 count=1;event query allow=Yes id=26 stored=Yes view=Num: 1 count=1;trigger close id=26 stored=Yes view=Num: 1 count=1;event close id=26 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card with its own close triggers opened with
    //   OpenEdit, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 31 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 30, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 31;trigger query OK id=31 stored=Yes view=Num: 1 count=1;event query allow=Yes id=31 stored=Yes view=Num: 1 count=1;trigger close id=31 stored=Yes view=Num: 1 count=1;event close id=31 stored=Yes view=Num: 1 count=1;agr 31;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with OpenEdit, BC
    //   runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 36 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 35, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=36 stored=Yes view=Num: 1 count=1;event query allow=Yes id=36 stored=Yes view=Num: 1 count=1;trigger close id=36 stored=Yes view=Num: 1 count=1;event close id=36 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with OpenEdit, when the subscriber
    //   answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count 0, and
    //   neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 40, 1, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 41;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with OpenEdit, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 47 and
    //   Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 45, 2, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 46;agr 47;trigger query OK id=47 stored=Yes view=Num: 1 count=1;event query allow=Yes id=47 stored=Yes view=Num: 1 count=1;agr 47;agcr 47;');
        Observer.Expect('read', 'returned shown 47;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=47 stored=Yes view=Num: 1 count=1;event query allow=Yes id=47 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Edit_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with OpenEdit, when
    //   the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 51 and
    //   Count 1, and neither OnClosePage nor OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 50, 1, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=51 stored=Yes view=Num: 1 count=1;event query allow=Yes id=51 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with OpenView, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 55, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 56;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card with its own close triggers opened
    //   with OpenView, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and
    //   Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 60, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 61;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with OpenView, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 67 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 65, 2, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 66;agr 67;trigger query OK id=67 stored=Yes view=Num: 1 count=1;event query allow=Yes id=67 stored=Yes view=Num: 1 count=1;trigger close id=67 stored=Yes view=Num: 1 count=1;event close id=67 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card with its own close triggers
    //   opened with OpenView, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on
    //   row 72 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 70, 2, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 71;agr 72;trigger query OK id=72 stored=Yes view=Num: 1 count=1;event query allow=Yes id=72 stored=Yes view=Num: 1 count=1;trigger close id=72 stored=Yes view=Num: 1 count=1;event close id=72 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card with its own close triggers opened with OpenView, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 76 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 75, 2, 2, true);
        Target.OpenView();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 77;agr 76;trigger query OK id=76 stored=Yes view=Num: 1 count=1;event query allow=Yes id=76 stored=Yes view=Num: 1 count=1;trigger close id=76 stored=Yes view=Num: 1 count=1;event close id=76 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card with its own close triggers opened with
    //   OpenView, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 81 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 80, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 81;trigger query OK id=81 stored=Yes view=Num: 1 count=1;event query allow=Yes id=81 stored=Yes view=Num: 1 count=1;trigger close id=81 stored=Yes view=Num: 1 count=1;event close id=81 stored=Yes view=Num: 1 count=1;agr 81;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with OpenView, BC
    //   runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 86 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 85, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=86 stored=Yes view=Num: 1 count=1;event query allow=Yes id=86 stored=Yes view=Num: 1 count=1;trigger close id=86 stored=Yes view=Num: 1 count=1;event close id=86 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with OpenView, when the subscriber
    //   answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count 0, and
    //   neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 90, 1, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 91;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with OpenView, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 97 and
    //   Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 95, 2, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 96;agr 97;trigger query OK id=97 stored=Yes view=Num: 1 count=1;event query allow=Yes id=97 stored=Yes view=Num: 1 count=1;agr 97;agcr 97;');
        Observer.Expect('read', 'returned shown 97;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=97 stored=Yes view=Num: 1 count=1;event query allow=Yes id=97 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_View_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with OpenView, when
    //   the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 101
    //   and Count 1, and neither OnClosePage nor OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 100, 1, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=101 stored=Yes view=Num: 1 count=1;event query allow=Yes id=101 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with a trapped Page.Run, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 105, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 106;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card with its own close triggers opened
    //   with a trapped Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a
    //   blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 110, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 111;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with a trapped Page.Run, BC
    //   runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 117 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 115, 2, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 116;agr 117;trigger query OK id=117 stored=Yes view=Num: 1 count=1;event query allow=Yes id=117 stored=Yes view=Num: 1 count=1;trigger close id=117 stored=Yes view=Num: 1 count=1;event close id=117 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card with its own close triggers
    //   opened with a trapped Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order,
    //   with Rec on row 122 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 120, 2, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 121;agr 122;trigger query OK id=122 stored=Yes view=Num: 1 count=1;event query allow=Yes id=122 stored=Yes view=Num: 1 count=1;trigger close id=122 stored=Yes view=Num: 1 count=1;event close id=122 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card with its own close triggers opened with a trapped Page.Run, BC
    //   runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 126 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 125, 2, 2, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 127;agr 126;trigger query OK id=126 stored=Yes view=Num: 1 count=1;event query allow=Yes id=126 stored=Yes view=Num: 1 count=1;trigger close id=126 stored=Yes view=Num: 1 count=1;event close id=126 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card with its own close triggers opened with a
    //   trapped Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row
    //   131 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 130, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 131;trigger query OK id=131 stored=Yes view=Num: 1 count=1;event query allow=Yes id=131 stored=Yes view=Num: 1 count=1;trigger close id=131 stored=Yes view=Num: 1 count=1;event close id=131 stored=Yes view=Num: 1 count=1;agr 131;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with a trapped
    //   Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 136 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 135, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=136 stored=Yes view=Num: 1 count=1;event query allow=Yes id=136 stored=Yes view=Num: 1 count=1;trigger close id=136 stored=Yes view=Num: 1 count=1;event close id=136 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with a trapped Page.Run, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count
    //   0, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 140, 1, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 141;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with a trapped Page.Run,
    //   when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row
    //   147 and Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 145, 2, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 146;agr 147;trigger query OK id=147 stored=Yes view=Num: 1 count=1;event query allow=Yes id=147 stored=Yes view=Num: 1 count=1;agr 147;agcr 147;');
        Observer.Expect('read', 'returned shown 147;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=147 stored=Yes view=Num: 1 count=1;event query allow=Yes id=147 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Card_Run_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with a trapped
    //   Page.Run, when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with
    //   Rec on row 151 and Count 1, and neither OnClosePage nor OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Card";
    begin
        Initialize(Row, 150, 1, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Card", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCard(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCard(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCard(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=151 stored=Yes view=Num: 1 count=1;event query allow=Yes id=151 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 155, 1, 1, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 156;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;handler acted;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card with its own close triggers opened
    //   with Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank
    //   Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 160, 1, 1, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 161;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;handler acted;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 167 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 165, 2, 1, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 166;agr 167;trigger query LookupCancel id=167 stored=Yes view=Num: 1 count=1;event query allow=Yes id=167 stored=Yes view=Num: 1 count=1;trigger close id=167 stored=Yes view=Num: 1 count=1;event close id=167 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card with its own close triggers
    //   opened with Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec
    //   on row 172 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 170, 2, 1, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 171;agr 172;trigger query LookupCancel id=172 stored=Yes view=Num: 1 count=1;event query allow=Yes id=172 stored=Yes view=Num: 1 count=1;trigger close id=172 stored=Yes view=Num: 1 count=1;event close id=172 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card with its own close triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 176 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 175, 2, 2, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 177;agr 176;trigger query LookupCancel id=176 stored=Yes view=Num: 1 count=1;event query allow=Yes id=176 stored=Yes view=Num: 1 count=1;trigger close id=176 stored=Yes view=Num: 1 count=1;event close id=176 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card with its own close triggers opened with
    //   Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 181
    //   and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 180, 1, 1, true);
        ModalStep := 'CloseAct';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 181;trigger query LookupCancel id=181 stored=Yes view=Num: 1 count=1;event query allow=Yes id=181 stored=Yes view=Num: 1 count=1;trigger close id=181 stored=Yes view=Num: 1 count=1;event close id=181 stored=Yes view=Num: 1 count=1;agr 181;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with Page.RunModal,
    //   BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 186 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 185, 1, 1, true);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'trigger query LookupOK id=186 stored=Yes view=Num: 1 count=1;event query allow=Yes id=186 stored=Yes view=Num: 1 count=1;trigger close id=186 stored=Yes view=Num: 1 count=1;event close id=186 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card with its own close triggers opened with Page.RunModal, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count
    //   0, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 190, 1, 1, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'agr 191;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;handler acted;shown ;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card with its own close triggers opened with Page.RunModal, when
    //   the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 197
    //   and Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 195, 2, 1, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'agr 196;agr 197;trigger query LookupCancel id=197 stored=Yes view=Num: 1 count=1;event query allow=Yes id=197 stored=Yes view=Num: 1 count=1;agr 197;agcr 197;handler acted;shown 197;trigger query LookupCancel id=197 stored=Yes view=Num: 1 count=1;event query allow=Yes id=197 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure GoneRowCloseEvents_Card_Modal_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card with its own close triggers opened with Page.RunModal,
    //   when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row
    //   201 and Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 200, 1, 1, false);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Card", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'trigger query LookupOK id=201 stored=Yes view=Num: 1 count=1;event query allow=Yes id=201 stored=Yes view=Num: 1 count=1;handler acted;shown 201;trigger query LookupCancel id=201 stored=Yes view=Num: 1 count=1;event query allow=Yes id=201 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with OpenEdit, BC runs OnQueryClosePageEvent,
    //   OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 205, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card without triggers opened with OpenEdit,
    //   BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 210, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with OpenEdit, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 217 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 215, 2, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=217 stored=Yes view=Num: 1 count=1;event close id=217 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card without triggers opened with
    //   OpenEdit, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 222 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 220, 2, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=222 stored=Yes view=Num: 1 count=1;event close id=222 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card without triggers opened with OpenEdit, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 226 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 225, 2, 2, true);
        Target.OpenEdit();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=226 stored=Yes view=Num: 1 count=1;event close id=226 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card without triggers opened with OpenEdit, BC
    //   runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 231 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 230, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=231 stored=Yes view=Num: 1 count=1;event close id=231 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with OpenEdit, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 236 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 235, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=236 stored=Yes view=Num: 1 count=1;event close id=236 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with OpenEdit, when the subscriber answers
    //   AllowClose := false, BC runs OnQueryClosePageEvent in this order, with a blank Rec and Count 0, and no OnClosePageEvent; the page
    //   stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 240, 1, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with OpenEdit, when the subscriber
    //   answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 247 and Count 1, and no
    //   OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 245, 2, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=247 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'returned shown 247;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'event query allow=Yes id=247 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Edit_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with OpenEdit, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 251 and Count 1, and no
    //   OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 250, 1, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=251 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with OpenView, BC runs OnQueryClosePageEvent,
    //   OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 255, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card without triggers opened with OpenView,
    //   BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 260, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with OpenView, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 267 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 265, 2, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=267 stored=Yes view=Num: 1 count=1;event close id=267 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card without triggers opened with
    //   OpenView, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 272 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 270, 2, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=272 stored=Yes view=Num: 1 count=1;event close id=272 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card without triggers opened with OpenView, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 276 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 275, 2, 2, true);
        Target.OpenView();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=276 stored=Yes view=Num: 1 count=1;event close id=276 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card without triggers opened with OpenView, BC
    //   runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 281 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 280, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=281 stored=Yes view=Num: 1 count=1;event close id=281 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with OpenView, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 286 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 285, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=286 stored=Yes view=Num: 1 count=1;event close id=286 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with OpenView, when the subscriber answers
    //   AllowClose := false, BC runs OnQueryClosePageEvent in this order, with a blank Rec and Count 0, and no OnClosePageEvent; the page
    //   stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 290, 1, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with OpenView, when the subscriber
    //   answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 297 and Count 1, and no
    //   OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 295, 2, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=297 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'returned shown 297;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'event query allow=Yes id=297 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_View_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with OpenView, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 301 and Count 1, and no
    //   OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 300, 1, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=301 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with a trapped Page.Run, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 305, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card without triggers opened with a trapped
    //   Page.Run, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 310, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with a trapped Page.Run, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 317 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 315, 2, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=317 stored=Yes view=Num: 1 count=1;event close id=317 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card without triggers opened with
    //   a trapped Page.Run, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 322 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 320, 2, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=322 stored=Yes view=Num: 1 count=1;event close id=322 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card without triggers opened with a trapped Page.Run, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 326 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 325, 2, 2, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=326 stored=Yes view=Num: 1 count=1;event close id=326 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card without triggers opened with a trapped
    //   Page.Run, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 331 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 330, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=331 stored=Yes view=Num: 1 count=1;event close id=331 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with a trapped Page.Run, BC
    //   runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 336 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 335, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=336 stored=Yes view=Num: 1 count=1;event close id=336 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with a trapped Page.Run, when the subscriber
    //   answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with a blank Rec and Count 0, and no OnClosePageEvent;
    //   the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 340, 1, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with a trapped Page.Run, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 347 and Count 1, and no
    //   OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 345, 2, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=347 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'returned shown 347;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'event query allow=Yes id=347 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_CardBare_Run_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with a trapped Page.Run, when
    //   the subscriber answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 351 and Count 1, and no
    //   OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose CardBare";
    begin
        Initialize(Row, 350, 1, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose CardBare", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryCardBare(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryCardBare(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'event query allow=Yes id=351 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 355, 1, 1, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;handler acted;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Card without triggers opened with
    //   Page.RunModal, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 360, 1, 1, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;handler acted;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 367 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 365, 2, 1, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=367 stored=Yes view=Num: 1 count=1;event close id=367 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Card without triggers opened with
    //   Page.RunModal, BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 372 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 370, 2, 1, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=372 stored=Yes view=Num: 1 count=1;event close id=372 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Card without triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 376 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 375, 2, 2, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=376 stored=Yes view=Num: 1 count=1;event close id=376 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Card without triggers opened with Page.RunModal,
    //   BC runs OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 381 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 380, 1, 1, true);
        ModalStep := 'CloseAct';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=381 stored=Yes view=Num: 1 count=1;event close id=381 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePageEvent, OnClosePageEvent in this order, with Rec on row 386 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 385, 1, 1, true);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'event query allow=Yes id=386 stored=Yes view=Num: 1 count=1;event close id=386 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Card without triggers opened with Page.RunModal, when the subscriber answers
    //   AllowClose := false, BC runs OnQueryClosePageEvent in this order, with a blank Rec and Count 0, and no OnClosePageEvent; the page
    //   stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 390, 1, 1, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'event query allow=Yes id=0 stored=No view=Num: 1 count=0;handler acted;shown ;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Card without triggers opened with Page.RunModal, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 397 and Count 1, and no
    //   OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 395, 2, 1, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'event query allow=Yes id=397 stored=Yes view=Num: 1 count=1;handler acted;shown 397;event query allow=Yes id=397 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardBare')]
    procedure GoneRowCloseEvents_CardBare_Modal_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Card without triggers opened with Page.RunModal, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePageEvent in this order, with Rec on row 401 and Count 1, and no
    //   OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 400, 1, 1, false);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose CardBare", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'event query allow=Yes id=401 stored=Yes view=Num: 1 count=1;handler acted;shown 401;event query allow=Yes id=401 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with OpenEdit, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 405, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 406;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Document with its own close triggers opened
    //   with OpenEdit, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and
    //   Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 410, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 411;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with OpenEdit, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 417 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 415, 2, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 416;agr 417;trigger query OK id=417 stored=Yes view=Num: 1 count=1;event query allow=Yes id=417 stored=Yes view=Num: 1 count=1;trigger close id=417 stored=Yes view=Num: 1 count=1;event close id=417 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Document with its own close
    //   triggers opened with OpenEdit, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with
    //   Rec on row 422 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 420, 2, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 421;agr 422;trigger query OK id=422 stored=Yes view=Num: 1 count=1;event query allow=Yes id=422 stored=Yes view=Num: 1 count=1;trigger close id=422 stored=Yes view=Num: 1 count=1;event close id=422 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Document with its own close triggers opened with OpenEdit, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 426 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 425, 2, 2, true);
        Target.OpenEdit();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 427;agr 426;trigger query OK id=426 stored=Yes view=Num: 1 count=1;event query allow=Yes id=426 stored=Yes view=Num: 1 count=1;trigger close id=426 stored=Yes view=Num: 1 count=1;event close id=426 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Document with its own close triggers opened with
    //   OpenEdit, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 431 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 430, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 431;trigger query OK id=431 stored=Yes view=Num: 1 count=1;event query allow=Yes id=431 stored=Yes view=Num: 1 count=1;trigger close id=431 stored=Yes view=Num: 1 count=1;event close id=431 stored=Yes view=Num: 1 count=1;agr 431;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with OpenEdit,
    //   BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 436 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 435, 1, 1, true);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=436 stored=Yes view=Num: 1 count=1;event query allow=Yes id=436 stored=Yes view=Num: 1 count=1;trigger close id=436 stored=Yes view=Num: 1 count=1;event close id=436 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with OpenEdit, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count
    //   0, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 440, 1, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 441;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with OpenEdit, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 447 and
    //   Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 445, 2, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 446;agr 447;trigger query OK id=447 stored=Yes view=Num: 1 count=1;event query allow=Yes id=447 stored=Yes view=Num: 1 count=1;agr 447;agcr 447;');
        Observer.Expect('read', 'returned shown 447;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=447 stored=Yes view=Num: 1 count=1;event query allow=Yes id=447 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Edit_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with OpenEdit,
    //   when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row
    //   451 and Count 1, and neither OnClosePage nor OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 450, 1, 1, false);
        Target.OpenEdit();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=451 stored=Yes view=Num: 1 count=1;event query allow=Yes id=451 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with OpenView, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 455, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 456;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Document with its own close triggers opened
    //   with OpenView, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and
    //   Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 460, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 461;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with OpenView, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 467 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 465, 2, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 466;agr 467;trigger query OK id=467 stored=Yes view=Num: 1 count=1;event query allow=Yes id=467 stored=Yes view=Num: 1 count=1;trigger close id=467 stored=Yes view=Num: 1 count=1;event close id=467 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Document with its own close
    //   triggers opened with OpenView, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with
    //   Rec on row 472 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 470, 2, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 471;agr 472;trigger query OK id=472 stored=Yes view=Num: 1 count=1;event query allow=Yes id=472 stored=Yes view=Num: 1 count=1;trigger close id=472 stored=Yes view=Num: 1 count=1;event close id=472 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Document with its own close triggers opened with OpenView, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 476 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 475, 2, 2, true);
        Target.OpenView();
        Target.GoToRecord(Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 477;agr 476;trigger query OK id=476 stored=Yes view=Num: 1 count=1;event query allow=Yes id=476 stored=Yes view=Num: 1 count=1;trigger close id=476 stored=Yes view=Num: 1 count=1;event close id=476 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Document with its own close triggers opened with
    //   OpenView, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 481 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 480, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 481;trigger query OK id=481 stored=Yes view=Num: 1 count=1;event query allow=Yes id=481 stored=Yes view=Num: 1 count=1;trigger close id=481 stored=Yes view=Num: 1 count=1;event close id=481 stored=Yes view=Num: 1 count=1;agr 481;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with OpenView,
    //   BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 486 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 485, 1, 1, true);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=486 stored=Yes view=Num: 1 count=1;event query allow=Yes id=486 stored=Yes view=Num: 1 count=1;trigger close id=486 stored=Yes view=Num: 1 count=1;event close id=486 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with OpenView, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count
    //   0, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 490, 1, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 491;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with OpenView, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row 497 and
    //   Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 495, 2, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 496;agr 497;trigger query OK id=497 stored=Yes view=Num: 1 count=1;event query allow=Yes id=497 stored=Yes view=Num: 1 count=1;agr 497;agcr 497;');
        Observer.Expect('read', 'returned shown 497;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=497 stored=Yes view=Num: 1 count=1;event query allow=Yes id=497 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_View_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with OpenView,
    //   when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row
    //   501 and Count 1, and neither OnClosePage nor OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 500, 1, 1, false);
        Target.OpenView();
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=501 stored=Yes view=Num: 1 count=1;event query allow=Yes id=501 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with a trapped Page.Run, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 505, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 506;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Document with its own close triggers opened
    //   with a trapped Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a
    //   blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 510, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 511;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with a trapped
    //   Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 517 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 515, 2, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 516;agr 517;trigger query OK id=517 stored=Yes view=Num: 1 count=1;event query allow=Yes id=517 stored=Yes view=Num: 1 count=1;trigger close id=517 stored=Yes view=Num: 1 count=1;event close id=517 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Document with its own close
    //   triggers opened with a trapped Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this
    //   order, with Rec on row 522 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 520, 2, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'DeleteUpdate')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 521;agr 522;trigger query OK id=522 stored=Yes view=Num: 1 count=1;event query allow=Yes id=522 stored=Yes view=Num: 1 count=1;trigger close id=522 stored=Yes view=Num: 1 count=1;event close id=522 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Document with its own close triggers opened with a trapped Page.Run,
    //   BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 526 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 525, 2, 2, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 527;agr 526;trigger query OK id=526 stored=Yes view=Num: 1 count=1;event query allow=Yes id=526 stored=Yes view=Num: 1 count=1;trigger close id=526 stored=Yes view=Num: 1 count=1;event close id=526 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Document with its own close triggers opened with
    //   a trapped Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row
    //   531 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 530, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'CloseAct')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 531;trigger query OK id=531 stored=Yes view=Num: 1 count=1;event query allow=Yes id=531 stored=Yes view=Num: 1 count=1;trigger close id=531 stored=Yes view=Num: 1 count=1;event close id=531 stored=Yes view=Num: 1 count=1;agr 531;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with a trapped
    //   Page.Run, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 536 and
    //   Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 535, 1, 1, true);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=536 stored=Yes view=Num: 1 count=1;event query allow=Yes id=536 stored=Yes view=Num: 1 count=1;trigger close id=536 stored=Yes view=Num: 1 count=1;event close id=536 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with a trapped Page.Run, when
    //   the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and
    //   Count 0, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 540, 1, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 541;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('read', 'returned shown ;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with a trapped
    //   Page.Run, when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with
    //   Rec on row 547 and Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 545, 2, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Delete')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'agr 546;agr 547;trigger query OK id=547 stored=Yes view=Num: 1 count=1;event query allow=Yes id=547 stored=Yes view=Num: 1 count=1;agr 547;agcr 547;');
        Observer.Expect('read', 'returned shown 547;');
        Observer.Expect('close', 'returned');
        Observer.Expect('close events', 'trigger query OK id=547 stored=Yes view=Num: 1 count=1;event query allow=Yes id=547 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    procedure GoneRowCloseEvents_Doc_Run_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with a trapped
    //   Page.Run, when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with
    //   Rec on row 551 and Count 1, and neither OnClosePage nor OnClosePageEvent; the TestPage is then not open for the test.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
        Target: TestPage "EVT GoneClose Doc";
    begin
        Initialize(Row, 550, 1, 1, false);
        Target.Trap();
        Page.Run(Page::"EVT GoneClose Doc", Row);
        Trace.Take();
        Observer.Observe('action', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('events', Trace.Take());
        Observer.Observe('read', Answer(TryDoc(Target, 'Read')) + ' ' + Trace.Take());
        Observer.Observe('close', Answer(TryDoc(Target, 'Close')));
        Observer.Observe('close events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('action', 'returned');
        Observer.Expect('events', 'trigger query OK id=551 stored=Yes view=Num: 1 count=1;event query allow=Yes id=551 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('read', 'raised TestPageNotOpened|The TestPage is not open. ');
        Observer.Expect('close', 'raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('close events', '');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with Page.RunModal, BC runs
    //   OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 555, 1, 1, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 556;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;handler acted;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes its only row and calls CurrPage.Update(false), on a Document with its own close triggers opened
    //   with Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with a blank
    //   Rec and Count 0.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 560, 1, 1, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 561;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;handler acted;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_First_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with Page.RunModal, BC
    //   runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 567 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 565, 2, 1, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 566;agr 567;trigger query LookupCancel id=567 stored=Yes view=Num: 1 count=1;event query allow=Yes id=567 stored=Yes view=Num: 1 count=1;trigger close id=567 stored=Yes view=Num: 1 count=1;event close id=567 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_First_DeleteUpdate_RaisesBothEvents()
    // CLAIM: after an action that deletes the first of two rows and calls CurrPage.Update(false), on a Document with its own close
    //   triggers opened with Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order,
    //   with Rec on row 572 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 570, 2, 1, true);
        ModalStep := 'DeleteUpdate';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 571;agr 572;trigger query LookupCancel id=572 stored=Yes view=Num: 1 count=1;event query allow=Yes id=572 stored=Yes view=Num: 1 count=1;trigger close id=572 stored=Yes view=Num: 1 count=1;event close id=572 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Last_Delete_RaisesBothEvents()
    // CLAIM: after an action that deletes the last of two rows, on a Document with its own close triggers opened with Page.RunModal, BC
    //   runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 576 and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 575, 2, 2, true);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 577;agr 576;trigger query LookupCancel id=576 stored=Yes view=Num: 1 count=1;event query allow=Yes id=576 stored=Yes view=Num: 1 count=1;trigger close id=576 stored=Yes view=Num: 1 count=1;event close id=576 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_CloseAct_RaisesBothEvents()
    // CLAIM: after an action that calls CurrPage.Close() on its only row (control), on a Document with its own close triggers opened with
    //   Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 581
    //   and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 580, 1, 1, true);
        ModalStep := 'CloseAct';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'agr 581;trigger query LookupCancel id=581 stored=Yes view=Num: 1 count=1;event query allow=Yes id=581 stored=Yes view=Num: 1 count=1;trigger close id=581 stored=Yes view=Num: 1 count=1;event close id=581 stored=Yes view=Num: 1 count=1;agr 581;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Close_RaisesBothEvents()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with
    //   Page.RunModal, BC runs OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent in this order, with Rec on row 586
    //   and Count 1.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 585, 1, 1, true);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('action', 'returned, read raised TestPageNotOpened|The TestPage is not open.');
        Observer.Expect('events', 'trigger query LookupOK id=586 stored=Yes view=Num: 1 count=1;event query allow=Yes id=586 stored=Yes view=Num: 1 count=1;trigger close id=586 stored=Yes view=Num: 1 count=1;event close id=586 stored=Yes view=Num: 1 count=1;handler acted;');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes its only row, on a Document with its own close triggers opened with Page.RunModal, when the
    //   subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with a blank Rec and Count
    //   0, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 590, 1, 1, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'agr 591;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;handler acted;shown ;trigger query LookupCancel id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;');
        Observer.Expect('rows', '1');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_First_Delete_Veto_NoClosePageEvent()
    // CLAIM: after an action that deletes the first of two rows, on a Document with its own close triggers opened with Page.RunModal,
    //   when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order, with Rec on row
    //   597 and Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 595, 2, 1, false);
        ModalStep := 'Delete';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'agr 596;agr 597;trigger query LookupCancel id=597 stored=Yes view=Num: 1 count=1;event query allow=Yes id=597 stored=Yes view=Num: 1 count=1;agr 597;agcr 597;handler acted;shown 597;trigger query LookupCancel id=597 stored=Yes view=Num: 1 count=1;event query allow=Yes id=597 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDoc')]
    procedure GoneRowCloseEvents_Doc_Modal_Only_Close_Veto_NoClosePageEvent()
    // CLAIM: after Close (OK on a modal page) on its only row (control), on a Document with its own close triggers opened with
    //   Page.RunModal, when the subscriber answers AllowClose := false, BC runs OnQueryClosePage, OnQueryClosePageEvent in this order,
    //   with Rec on row 601 and Count 1, and neither OnClosePage nor OnClosePageEvent; the page stays open and the next close asks again.
    var
        Row: Record "LT Y80 Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row, 600, 1, 1, false);
        ModalStep := 'OK';
        Observer.Observe('result', Format(Page.RunModal(Page::"EVT GoneClose Doc", Row)));
        Observer.Observe('action', ModalAnswer);
        Observer.Observe('events', Trace.Take());
        Observer.Observe('rows', Stored());
        Observer.Observe('left open', CloseLeftOpen());
        Observer.Expect('result', 'None');
        Observer.Expect('action', 'returned, read returned');
        Observer.Expect('events', 'trigger query LookupOK id=601 stored=Yes view=Num: 1 count=1;event query allow=Yes id=601 stored=Yes view=Num: 1 count=1;handler acted;shown 601;trigger query LookupCancel id=601 stored=Yes view=Num: 1 count=1;event query allow=Yes id=601 stored=Yes view=Num: 1 count=1;');
        Observer.Expect('rows', '2');
        Observer.Expect('left open', 'agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;agr 901;trigger query OK id=0 stored=No view=Num: 1 count=0;event query allow=Yes id=0 stored=No view=Num: 1 count=0;trigger close id=0 stored=No view=Num: 1 count=0;event close id=0 stored=No view=Num: 1 count=0;');
        Observer.Verify();
    end;
}
