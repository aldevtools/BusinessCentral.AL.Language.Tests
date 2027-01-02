// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000); pages 62450..62467, 62471, 62472, 62474..62481 and 62483..62487,
//   page extensions 62473 and 62482, and codeunits 62468, 62469 (NoSrcPartOwnUpdatePages.al); writer NST: pages
//   62488, 62490, 62492..62494, page extension 62491 and codeunit 62489 (same file); issue 10372: pages 62497..62499,
//   62502, 62503, 62505, 62506 and codeunit 62504
// al-runner issue 10372, cells Sib_*: pages and page extensions 69190..69200 and 69202..69205 (NoSrcPartOwnUpdateSiblingsPages.al)
// Probe: the Expect lines hold the values BC produced: cells 1-27 observed on a BC 29.0 tier, cells 24b, 28-31 and 33 on a BC
//   28.5 tier, cell 32 on a BC 27.5 tier; every cell green on 27, 28 and 29 by CI.
// Abbreviations: AGCR is OnAfterGetCurrRecord, AGR is OnAfterGetRecord; NSU in object names is No-Source part Update.
//
// A FactBox part WITHOUT a SourceTable has a procedure that sets a page global and calls its OWN CurrPage.Update; the host calls
// it through CurrPage.<part>.Page.<procedure> (from an al-runner issue, #10340). TestPageNoSrcPart_Tests.al (codeunit 60803, an
// Assert codeunit in the area folder) pins the host calling Update; this probe codeunit, with its own Observer readings and local
// pages, measures the part calling Update on itself, and its neighbors:
//   cells 1-3   Update(false), Update(true), Update() from a host action on a List host opened with OpenView
//   cell 4      the same procedure without Update (control)
//   cell 5      OpenEdit
//   cell 6      a host control over a page variable whose OnValidate calls the part
//   cell 7      repeated calls: R1, Next, R2; twice on one row
//   cell 8      host row made dirty, then the part's Update(true) (and Update(false)): is the host row stored by the part's Update
//   cell 9      an error after the part's Update in the same action
//   cell 10     Card host with a SourceTable and no trigger
//   cell 11     Card host with logged OnAfterGetCurrRecord / OnAfterGetRecord and a SubPageLink part with logged OnAfterGetRecord
//   cell 12     the part in the Content area of a List host
//   cell 13     the part control Visible = false
//   cell 14     a sourceless ListPart (field outside any repeater)
//   cell 15     part triggers: OnAfterGetCurrRecord, OnAfterGetRecord, a subscriber to OnAfterGetCurrRecordEvent, trigger plus subscriber
//   cell 16     a Card host without a SourceTable
//   cell 17     the host action calls the part and then the host's own CurrPage.Update(false)
//   cell 18     UpdatePropagation = Both on the part control
//   cell 19     the host's OnAfterGetCurrRecord declared by a page extension (logged)
//   cell 20     a part without Editable = false
//   cells 21-23 a Document, a ListPlus and a Worksheet host with a SourceTable
//   cell 24     the base host run by Page.Run and trapped, without a record (24) and with one (24b)
//   cell 25     a subscriber to the host's OnAfterGetCurrRecordEvent (logged)
//   cell 26     a List host without a SourceTable
//   cell 27     the part's OnAfterGetCurrRecord declared by a page extension (logged)
//   cells 28-29 a host without a PageType property, with a SourceTable (28) and without one (29)
//   cell 30     OpenNew
//   cell 31     the base host run modally, the action invoked in a ModalPageHandler
//   cell 32     a part with PageType = Card
//   cell 33     the base host run through a Page variable's Run and trapped
//   cells NST_*  writer NST (al-runner issue 6924, a partner suite): the part's own CurrPage.Update asked from a HOST ROW TRIGGER,
//               not from an action: the partner shape is a Document host whose page extension adds the sourceless part (Visible
//               bound to an extension global) and declares OnAfterGetCurrRecord, which sets the global and hands Rec to a part
//               procedure that calls CurrPage.Update(false); the test opens with OpenEdit, GoToRecord and invokes a host action.
//               Cells NST_<host>_<trigger>_<call>_<route>[_Hidden], 19 in all: hosts ExtDoc (page 62490 + page extension 62491,
//               the partner shape), Doc, List, Card (pages 62492..62494, the trigger in the host itself); triggers AGCR, AGR,
//               OnOpenPage (Open); calls Update(false) (UpdFalse), Update(true) (UpdTrue), no Update (Quiet, control), a
//               Variant record procedure with Update(false) (Variant); routes OpenEdit + GoToRecord + action (GoTo), OpenView +
//               Next (View), Trap + Page.Run with a record (Trap), OpenNew (New); _Hidden = the extension global left false.
//               Part 62488 logs PartSet/PartUpdated around its Update; the hosts log HostOpen/HostAGR/HostAGCR/ExtAGCR and
//               Action/ActionEnd; codeunit 62489 holds the cell's choice. Every TestPage step after the open (row read,
//               GoToRecord, Next, the action, Close, the Trap cells' Page.Run) runs in a try function, so a refused step is
//               observed with its error and the later observations are still reported.
//   Result: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard. Every step of every
//               cell succeeds: no host trigger's Update of the sourceless part raises an error, also with the part hidden.
//               The name ends in the outcome: PartFollowsRow = the part shows the host's current row after the open and
//               after every move (OnAfterGetCurrRecord with Update(false), Update(true) or the Variant procedure, hidden or
//               not; Trap + Page.Run); PartLagsRow = after a GoToRecord or Next the part keeps the previous row's text until
//               the host action (OnAfterGetRecord, and the Quiet control); PartEmpty = the part shows no text (OnOpenPage
//               runs before the host has a row; OpenNew). The log Expect lines give the trigger order of each step.
// Cells for al-runner issue 10372, measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard.
//               In the Find, Navigate, Dialog and Body cells each observation is one step: its value or error, then the trigger
//               log of that step in brackets; step "action" invokes ShowMsg (Update(false)), "saved" ShowMsgSaved
//               (Update(true)).
//               FindHost(AGCR): a List host with OnFindRecord/OnNextRecord. Both actions succeed, the part shows the text, and
//               the host's find triggers run again after the action; with the part also called from OnAfterGetCurrRecord,
//               Next runs that call and the part shows the next row.
//               NavigateHost(AGCR): a NavigatePage host. Both actions succeed and the part shows the text; Next keeps the text
//               without the OnAfterGetCurrRecord call and shows the next row with it.
//               DialogHost: a TestPage finds neither action on a StandardDialog host (TestActionNotFound).
//               BodyHost: a part procedure calls a codeunit and Update(false), and the part's OnAfterGetCurrRecord appends to
//               the shown global; that trigger runs at the open and after the action, not on Next.
//               Card and Document routes: OpenEdit, a trapped Page.Run, a trapped Page variable Run and RunModal all show the
//               text on the host's row. Card also: on OpenNew, after a text is typed in the
//               host's field, the action shows it in the part; lookup mode shows the text; a second
//               RunModal of the same Page variable opens with the part still showing the first run's text.
// Not measured by these: a part holding a nested part (a CardPart or ListPart cannot hold one, AL0215); a
//               call from a RoleCenter (it cannot have triggers, AL0378); a part of PageType = Card beyond cell 32; whether
//               the host's find triggers run again after an action that calls no part Update; the other routes on hosts other
//               than Card and Document, and OpenNew, lookup mode and a second modal run on the Document; Update(true) on the
//               route cells and the codeunit-calling part.
// Facts: in cells 1-4 the part shows the global its procedure set, after Update(false), Update(true), Update() and without
//   Update alike (cells 1-4); the part's own Update runs no trigger of the part or the host (no log entry between PartSet and
//   PartUpdated). After the action the part's OnAfterGetCurrRecord and its event run once (cells 15a, 15c, 15d); its
//   OnAfterGetRecord never runs (15b). The invoke of an action stores the host row a SetValue made dirty, whatever the part's
//   Update says (cell 8). After an error in the action the part keeps the text (cell 9). A hidden
//   part's action call runs, but reading its control fails with TestPartNotFound (cell 13). A Card host with triggers runs
//   OnAfterGetRecord before the action and OnAfterGetRecord twice, OnAfterGetCurrRecord and the linked part's OnAfterGetRecord
//   after it (cell 11); a host move does not reset the sourceless part's text (cells 7a, 11). The part shows the text, and the
//   Update logs nothing, on a Document, a ListPlus and a Worksheet host (cells 21-23), on a host Page.Run ran and the test
//   trapped, without a record and with one (cells 24, 24b; the part shows the record's row), on a List host without a SourceTable
//   (cell 26), and on a host without a PageType property, with a SourceTable and without one (cells 28, 29). The same holds
//   after OpenNew (the part shows the new row's blank text, cell 30), in a modal run's ModalPageHandler (cell 31) and on a host
//   a Page variable's Run ran and the test trapped (cell 33). A TestPage does not find the field of a part with PageType = Card, before or after the action
//   (TestFieldNotFound); the action runs and logs nothing (cell 32). A subscriber to
//   the host's OnAfterGetCurrRecordEvent runs once at the open and once after the action (cell 25); a part
//   OnAfterGetCurrRecord from a page extension runs as the part's own does (cell 27).
// Not measured: the host row (RowNo) after the rolled-back error of cell 9. It was read in the first two BC 29.0 runs and was
//   blank in one and 1 in the other, so it is not read; a runner has no BC value for it.
// BC versions: 27, 28, 29 by CI (every cell green on each); observed on 29.0 (cells 1-27), 28.5 (24b, 28-31, 33) and 27.5
//   (cell 32)
//   cells Sib_<host>_<site>_<call>_<route>_<result> (al-runner issue 10372, pages in NoSrcPartOwnUpdateSiblingsPages.al): the part
//               asks Update(false) through a procedure, on hosts with row triggers of their own, other parts with row triggers,
//               or both, the sourceless part added by a page extension. Hosts (Document unless named): HostAGR = logged
//               OnOpenPage and OnAfterGetRecord; Sub = a linked subform with a logged OnAfterGetRecord; Box = a linked list
//               factbox with a logged OnAfterGetCurrRecord; All = all three; Card = all three on a Card; P130 = All in the shape
//               of Posted Sales Shipment: InsertAllowed = false, a subform with several rows (linked on "Boolean Field", AutoSplitKey,
//               Editable = false), a factbox with no row (field() and const(true), UpdatePropagation = Both, DelayedInsert,
//               DeleteAllowed) and a Notes system part. Sites: AGCR = the
//               extension's OnAfterGetCurrRecord calls the part; Action = the extension's action calls it. Calls: UpdFalse,
//               UpdTrue, Variant (record in a Variant, Update(false)), Quiet (no Update: the control). Routes: GoTo =
//               OpenEdit, GoToRecord(row 2), action; View = OpenView, Next, action; Trap = Trap + Page.Run with row 1,
//               GoToRecord(row 2), action; ViewGoTo = OpenView, then as P130's steps. A P130 cell runs: open, action,
//               GoToRecord(row 2), action, the host's own action (empty), GoToRecord(row 1). Each cell logs the triggers of every step and reads the part, the other parts and
//               the host row. TP NSU Sib Agr Doc and TP NSU Sib Sub Doc have a second sourceless part (BasePart), which
//               the Box, All, Card and P130 hosts do not.
//   The name's result: PartFollowsRow = the part shows the host's current row after the open and every move; PartLagsRow =
//               it keeps an earlier row's text after a move; PartFollowsAction = it is empty until an action and then shows the
//               row of the last extension action that ran.
//   Result of the Sib_* cells except Sib_P130_*: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard.
//               The part's Update adds no trigger log entry: each UpdFalse cell logs what its Quiet control logs, plus the
//               part's own PartUpdated. With the call from OnAfterGetCurrRecord the part shows the host's current row after
//               the open and the move with Update(false) (Update(true) and the Variant procedure too, on All), and keeps the
//               first row's text after the move without Update, until the action. With the call from the action the part is
//               empty until the action and then shows the current row, with or without Update. The linked parts (Lines, Box)
//               show the current row after every step.
//   Result of the Sib_P130_* cells (same three versions, same values): each UpdFalse cell logs what its Quiet control logs,
//               plus PartUpdated. With the call from OnAfterGetCurrRecord and Update(false) the part shows the host's current
//               row after the open and both moves; without Update it keeps the previous row's text after a move until the
//               next action. With the call from the action the part is empty until the first action and keeps that row's
//               text after a move until the next action, with or without Update. That action is the extension's (the host's own action was run only while the part
//               already showed the current row). The factbox with no row stays empty, and the subform shows its first row
//               (Hello from R1) at every step, also with the host on row 2. Both
//               rows match the P130 subform's link and none the factbox's, so the part reads of those two cannot show
//               whether they were refreshed.
//   Not measured by the Sib_* cells: other parts with no row or several rows outside P130, or without SubPageLink; Update(); Update(true)
//               and the Variant procedure outside All, AGCR, GoTo; View and Trap on hosts other than All; the call from the action via Trap; OpenNew; RunModal;
//               a sourceless part or a row trigger of the host declared by another app.
//   cells Hidden_<host>_<from>_<call>_<route>_<result> and ShownLater_* (al-runner issue 10372): the part is hidden, because the global its
//               Visible reads stays false, on hosts with row triggers, other parts, or both (the Sib pages), where the Sib_* cells show it.
//               Hosts: RowTriggerHost, SubformHost, ListFactboxHost, AllPartsHost, CardHost and PostedDocHost are the Sib pages HostAGR, Sub,
//               Box, All, Card and P130; PostedListHost is a List that is not editable over a sorted view, with a hidden list part that asks for
//               its own Update too (HiddenNoSrcPartUpdatePages.al); TwoAppsHost is a page of XApp A (HspXaDoc.al): an extension of that app and
//               one of this app each add a hidden part and hand the row to it from OnAfterGetCurrRecord.
//               From: RowTrigger = the extension's OnAfterGetCurrRecord calls the part (its action then does not); Action = its action does.
//               Calls: UpdateFalse, UpdateTrue, UpdateFalseVariant (the record in a Variant; on TwoAppsHost the text), NoUpdate (the control).
//               Routes: OpenEdit, OpenView, Trapped (Page.Run with row 1). Steps: open, a move, the action, a move back, the action, the text
//               of the hidden part, close; each gives the triggers it ran. ShownLater_*: the global becomes true before the second move.
//               On TwoAppsHost a step gives the log of this app, then that of XApp A after 'xa:'.
//   Result of the Hidden_* and ShownLater_* cells (measured on 27.5, 28.5 and 29.0, the same on all three): CurrPage.Update of the hidden part
//               does nothing that a test can see. On every host, from the row trigger and from the action, with false and with true, each step
//               succeeds and runs exactly the triggers of its NoUpdate control (_SameAsNoUpdate). The hidden part still takes the text: reading
//               the control gives the text it was handed last, also when the part is shown later (_PartGivesLastText names the controls).
//               Not measured by the Hidden_* cells: a host Update or SaveRecord beside the ask, a part first shown inside the asking action,
//               RunModal, OpenNew.
//   cells Cnt_<count>_<site>_<call>_<result> (pages 69220, 69221 and page extensions 69222..69226 in
//               NoSrcPartOwnUpdateCountsPages.al): the Sib_All_* Document with two and with three of each thing beside the
//               sourceless part: linked subforms, linked list factboxes, sourceless factboxes, field() entries in each
//               SubPageLink, parts hidden at the open (the others never show) and page extensions with OnAfterGetCurrRecord.
//               Sites AGCR and Action, calls UpdFalse and Quiet, route GoTo. Each cell reads the sourceless part, the first
//               linked subform, the first linked factbox and the host row.
//   Result of the Cnt_* cells: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard.
//               Extension, subform and factbox triggers run as many times per load as there are instances (the subform and
//               factbox log entries do not name the instance); the sourceless part behaves as in the Sib_All_* cells.
//               Open and the action run in the Sib_All order. After GoToRecord, with two the linked subforms and factboxes
//               run once, after the second host load; with three they run after each of the two host loads (the third field()
//               entry of that page causes this: see Cnt_3L2_* and Cnt_2L3_* below).
//   Not measured by the Cnt_* cells: other counts, unequal counts, Update(true), other routes and hosts.
//   cells Cnt_3L2_Action_Quiet_* and Cnt_2L3_Action_Quiet_* (pages 69227, 69228 and page extensions 69229..69233): three
//               of each with two field() entries per SubPageLink, and two of each with three, to tell those two apart.
//   Result: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three. After GoToRecord the linked parts run
//               once, after the second host load, with two entries (three of each), and after each host load with three
//               entries (two of each): the entries decide it, not the count of parts or extensions. The third entry is the
//               one on "Boolean Field", so the cells do not tell its field type from the number of entries.
//   cells Lnk_<link>_Action_Quiet (table 69231, pages from 69231 and page extensions from 69234 in
//               NoSrcPartOwnUpdateLinkPages.al): one linked subform and
//               one linked list factbox with one row each, to tell the SubPageLink's field types and unchanged values from the
//               number of its entries. D = the value differs between the two host rows, S = it is the same.
//   Result: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three. At open and after the action each linked
//               part runs once. After GoToRecord, one Code, Text or Option entry runs it once when the value differs, and one
//               Integer, Code, Text or Option entry not at all when it is the same; an Integer and a Text entry of which one
//               differs run it once; one Boolean entry (differing, or false on both rows) and differing Integer, Text and
//               Boolean entries run it after each of the two host loads.
//   Seven more cells on the move itself. A Code part field over a Text host field, or a Text part field over a Code host
//               field, with 'A' on both rows: no part trigger on GoToRecord. A Code part field over a Text host field holding
//               'a' and 'A': the parts run once. One Code entry with the same value: nothing on GoToRecord back to row 1,
//               onto the row already shown, or after the test wrote a host field outside the link. SetValue on the host's
//               link field runs the parts, and GoToRecord to a row holding that new value then runs none.
//   Twenty more cells on the walk, one Code entry with 'A' on every host row: no part trigger on GoToRecord at the found row
//               or a row it passes (2, 3 or 10 host rows, forward and back), with 2 or 10 part rows, with a part standing on
//               its second row (it stays there), after Next, GoToKey or a filter, in a plain group and with a Caption. The same
//               for one Integer or Option entry holding 0, and one Enum, Guid, Decimal or BigInteger entry with the same value.
//               One Date entry with the same value runs the parts after each of the two host loads. With host rows 'A', 'B',
//               'A' and GoToRecord to row 3 the parts run after the 'B' load and after the last one.
//   Three more cells on the part rows, more than the first load of a part: with 21 or 50 rows no part trigger on GoToRecord,
//               also after the test changed row 1 and added a row (the part still shows the old text of row 1). With 21 rows
//               Last on both parts then reads the last row.
//   Four more cells: 21 or 50 part rows with both parts standing on row 2, 20 or 25 (25 is past the first load): no part
//               trigger on GoToRecord, and the parts stay on their rows.
//   Three more cells: 21 or 50 part rows after Last on both parts, and 50 after GoToKey to row 45: no part trigger on
//               GoToRecord, and the parts stay on their rows.
//   Twelve more cells on other moves of the host, one Code entry with 'A' on every host row: Next, GoToKey(2) or a test
//               filter that leaves row 1 out, with 2, 21 or 50 part rows, or 50 with both parts standing on row 25: no part
//               trigger, and the parts stay on their rows.
//   Not measured by the Lnk_* cells: const() and filter() entries, a Boolean entry that is true on both rows, two entries
//               that both differ or are both the same, three entries without a Boolean one or of which some are the same,
//               a single Integer entry that differs, other field types, an Enum, Date, Guid,
//               Decimal or BigInteger entry that differs, and a part with no row.
//   cells Hop_* and Lay_* (al-runner issue 12885; pages 94000..94018 and their page extensions in
//               NoSrcPartOwnUpdateLayoutPages.al): the unchanged link with GoToKey and a key filter that land 1, 2 or 23 rows
//               further than the next one, and Next, GoToKey(2) and a filter to row 2 on hosts with other sets and places of
//               linked parts. The log names the host row (H<n>, X<n>) and each part's trigger with its part row.
//   Result: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard.
//               At the open a subform linked Code over Code runs OnAfterGetRecord for part rows 1, 2, 1, the subform of
//               KeySub (one row) once, and each factbox runs OnAfterGetCurrRecord once. GoToKey(3), (4) and (25) from row 1 run the host triggers for every
//               host row from 1 to the target and no part trigger. A filter that leaves row 3, 4 or 25 first runs them for
//               that row only, and no part trigger.
//               With link values 'A', 'B', 'A', GoToKey(3) also runs the parts for the 'B' row after host row 2 and again
//               for 'A' after host row 3, and the parts then show part row 2; the filter to row 3 runs no part trigger.
//               Next, GoToKey(2) and the filter run no trigger of a part whose link value stays, on all seven layouts of
//               such parts. A part linked on the host's "Entry No." (KeyBox: a factbox, KeySub: the subform; its value
//               differs on every host row) runs once after the host triggers, alone, and shows the row of the new host row.
//   Not measured by the Hop_* and Lay_* cells: backward moves, First and Last, OpenView, hops on other layouts than the
//               subform and factbox, part rows other than the first load of two, a part standing on a later row, the other
//               triggers of the parts (a subform's OnAfterGetCurrRecord, a factbox's OnAfterGetRecord, OnFindRecord,
//               OnNextRecord), a changed link value with no part row.

codeunit 62470 "TP NSU Own Update Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP NSU Log";
        XaLog: Codeunit "XA HSP Log";
        ModalPartText: Text;
        ModalHostRow: Text;
        ModalLog: Text;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        Log.Reset();
        ModalPartText := '';
        ModalHostRow := '';
        ModalLog := '';
    end;

    local procedure SeedRows()
    var
        Row: Record "ALT Universal";
    begin
        Row.Init();
        Row."Entry No." := 1;
        Row."Text Field" := 'Hello from R1';
        Row.Insert();
        Row.Init();
        Row."Entry No." := 2;
        Row."Text Field" := 'Hello from R2';
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryInvokeHidden(var Host: TestPage "TP NSU Hidden List")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadHidden(var Host: TestPage "TP NSU Hidden List"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    // Cell 1: the reporter's shape.
    [Test]
    procedure ListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 2.
    [Test]
    procedure ListHost_ActionPartUpdateTrue_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsgSaved.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 3.
    [Test]
    procedure ListHost_ActionPartUpdateNoArg_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsgBare.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 4: control, the procedure sets the global and does not call Update.
    [Test]
    procedure ListHost_ActionPartNoUpdate_PartShowsTextAnyway()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsgQuiet.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 5.
    [Test]
    procedure ListHostOpenEdit_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenEdit();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 6: a host control over a page variable; its OnValidate calls the part.
    [Test]
    procedure ListHost_FieldValidatePartUpdateFalse_PartShowsTypedNote()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenEdit();
        Host.First();
        Host.Note.SetValue('Typed note');
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('note', Host.Note.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Typed note');
        Observer.Expect('note', 'Typed note');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 7a: R1, Next, R2.
    [Test]
    procedure ListHost_ActionPartUpdateFalse_NextKeepsTextUntilNextAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part on R1', Host.MessagePart.MsgText.Value());
        Observer.Observe('next', Format(Host.Next()));
        Observer.Observe('host row after next', Host.RowNo.Value());
        Observer.Observe('part after next', Host.MessagePart.MsgText.Value());
        Host.ShowMsg.Invoke();
        Observer.Observe('part on R2', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part on R1', 'Hello from R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('host row after next', '2');
        Observer.Expect('part after next', 'Hello from R1');
        Observer.Expect('part on R2', 'Hello from R2');
        Observer.Expect('host row', '2');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 7b: twice on the same row.
    [Test]
    procedure ListHost_ActionPartUpdateFalseTwice_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part first', Host.MessagePart.MsgText.Value());
        Host.ShowMsg.Invoke();
        Observer.Observe('part second', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part first', 'Hello from R1');
        Observer.Expect('part second', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 8: host row dirty, then the part's Update(true): is the host's row stored right after the invoke?
    [Test]
    procedure ListHostDirtyRow_ActionPartUpdateTrue_InvokeStoresHostRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenEdit();
        Host.First();
        Host.HostMessage.SetValue('Edited R1');
        Row.Get(1);
        Observer.Observe('stored before invoke', Row."Text Field");
        Host.ShowMsgSaved.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Row.Get(1);
        Observer.Observe('stored after invoke', Row."Text Field");
        Observer.Observe('host field', Host.HostMessage.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Row.Get(1);
        Observer.Observe('stored after close', Row."Text Field");
        Observer.Expect('stored before invoke', 'Hello from R1');
        Observer.Expect('part', 'Edited R1');
        Observer.Expect('stored after invoke', 'Edited R1');
        Observer.Expect('host field', 'Edited R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Expect('stored after close', 'Edited R1');
        Observer.Verify();
    end;

    // Cell 8, the Update(false) twin of the same dirty-row sequence.
    [Test]
    procedure ListHostDirtyRow_ActionPartUpdateFalse_InvokeStoresHostRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenEdit();
        Host.First();
        Host.HostMessage.SetValue('Edited R1');
        Row.Get(1);
        Observer.Observe('stored before invoke', Row."Text Field");
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Row.Get(1);
        Observer.Observe('stored after invoke', Row."Text Field");
        Observer.Observe('host field', Host.HostMessage.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Row.Get(1);
        Observer.Observe('stored after close', Row."Text Field");
        Observer.Expect('stored before invoke', 'Hello from R1');
        Observer.Expect('part', 'Edited R1');
        Observer.Expect('stored after invoke', 'Edited R1');
        Observer.Expect('host field', 'Edited R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Expect('stored after close', 'Edited R1');
        Observer.Verify();
    end;

    // Cell 9: the action errors after the part's Update; the page is not closed explicitly (it closes at the end of the test).
    // The host row after the rolled-back error is not read (see Not measured in the header).
    [Test]
    procedure ListHost_ActionPartUpdateThenError_PartKeepsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        asserterror Host.ShowMsgThenError.Invoke();
        Observer.ObserveError('invoke');
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log', Log.Take());
        Observer.Expect('invoke|text', 'NSU stopped after the part update');
        Observer.Expect('invoke|code', 'TestWrapped:Dialog');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 10.
    [Test]
    procedure CardHostNoTrigger_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Plain Card";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 11: which host and linked-part triggers run around the part's own Update, then a host move.
    [Test]
    procedure CardHostLogged_ActionPartUpdateFalse_HostRowTriggersOnlyAroundAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Logged Card";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.First();
        Observer.Observe('log first', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('linked row', Host.Linked.LinkedNo.Value());
        Observer.Observe('log reads', Log.Take());
        Observer.Observe('next', Format(Host.Next()));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('host row after next', Host.RowNo.Value());
        Observer.Observe('part after next', Host.MessagePart.MsgText.Value());
        Observer.Observe('linked row after next', Host.Linked.LinkedNo.Value());
        Observer.Observe('log reads after next', Log.Take());
        Host.Close();
        Observer.Observe('log close', Log.Take());
        Observer.Expect('log open', 'HostAGR;HostAGCR;LinkedAGR;');
        Observer.Expect('log first', 'HostAGR;HostAGCR;');
        Observer.Expect('log invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('linked row', '1');
        Observer.Expect('log reads', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log next', 'HostAGR;HostAGCR;LinkedAGR;');
        Observer.Expect('host row after next', '2');
        Observer.Expect('part after next', 'Hello from R1');
        Observer.Expect('linked row after next', '2');
        Observer.Expect('log reads after next', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // Cell 12.
    [Test]
    procedure ListHostContentPart_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Content List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 13: the invoke and the read are observed through try functions (neither writes), so either outcome is recorded.
    [Test]
    procedure ListHostHiddenPart_ActionPartUpdateFalse_InvokeRunsReadNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Hidden List";
        PartText: Text;
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Observer.Observe('invoke ok', Format(TryInvokeHidden(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('read ok', Format(TryReadHidden(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('read ok', 'No');
        Observer.Expect('read|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('read|code', 'TestPartNotFound');
        Observer.Expect('part', '');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 14.
    [Test]
    procedure ListHostSourcelessListPart_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU ListPart Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 15a: the part declares OnAfterGetCurrRecord.
    [Test]
    procedure PartWithAGCR_ActionPartUpdateFalse_AGCROnceAfterAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU AGCR Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.First();
        Observer.Observe('log first', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', 'PartAGCR;');
        Observer.Expect('log first', '');
        Observer.Expect('log invoke', 'Action;PartSet;PartUpdated;ActionEnd;PartAGCR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 15b: the part declares OnAfterGetRecord.
    [Test]
    procedure PartWithAGR_ActionPartUpdateFalse_AGRNeverRuns()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU AGR Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.First();
        Observer.Observe('log first', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', '');
        Observer.Expect('log first', '');
        Observer.Expect('log invoke', 'Action;PartSet;PartUpdated;ActionEnd;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 15c: no part trigger, a subscriber to the part page's OnAfterGetCurrRecordEvent.
    [Test]
    procedure PartWithAGCRSubscriber_ActionPartUpdateFalse_EventOnceAfterAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Sub Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.First();
        Observer.Observe('log first', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', 'SubAGCR;');
        Observer.Expect('log first', '');
        Observer.Expect('log invoke', 'Action;PartSet;PartUpdated;ActionEnd;SubAGCR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 15d: the part trigger and the subscriber.
    [Test]
    procedure PartWithAGCRAndSubscriber_ActionPartUpdateFalse_BothOnceAfterAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Both Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.First();
        Observer.Observe('log first', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', 'PartAGCR;SubAGCR;');
        Observer.Expect('log first', '');
        Observer.Expect('log invoke', 'Action;PartSet;PartUpdated;ActionEnd;PartAGCR;SubAGCR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 16: a host without a SourceTable.
    [Test]
    procedure NoSrcCardHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU NoSrc Card";
    begin
        Initialize();
        Host.OpenView();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from the host');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 17: the part's Update(false) followed by the host's own CurrPage.Update(false) in the same action.
    [Test]
    procedure ListHost_ActionPartThenHostUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsgHostUpdate.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 18: the base shape with UpdatePropagation = Both on the part control.
    [Test]
    procedure PropagateBothListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Propagate List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 19: the base shape whose host gets OnAfterGetCurrRecord from a page extension.
    [Test]
    procedure ExtAGCRListHost_ActionPartUpdateFalse_ExtAGCROnceAfterAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Ext Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.First();
        Observer.Observe('log first', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', 'ExtAGCR;');
        Observer.Expect('log first', '');
        Observer.Expect('log invoke', 'Action;ActionEnd;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 20: the base shape with a part that is not Editable = false.
    [Test]
    procedure EditablePartListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Editable Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 21: a Document host with a SourceTable.
    [Test]
    procedure DocHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Doc Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 22: a ListPlus host with a SourceTable.
    [Test]
    procedure ListPlusHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU ListPlus Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 23: a Worksheet host with a SourceTable.
    [Test]
    procedure WorksheetHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Worksheet Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 24: the base host run by Page.Run and trapped, not opened by the test page itself.
    [Test]
    procedure TrappedListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.Trap();
        Page.Run(Page::"TP NSU Row List");
        Observer.Observe('log open', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('log open', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 24b: the base host run by Page.Run with a record (the second row) and trapped.
    [Test]
    procedure TrappedRecordListHost_ActionPartUpdateFalse_PartShowsRecordText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Row.Get(2);
        Host.Trap();
        Page.Run(Page::"TP NSU Row List", Row);
        Observer.Observe('log open', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('log open', '');
        Observer.Expect('part', 'Hello from R2');
        Observer.Expect('host row', '2');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 25: a List host whose OnAfterGetCurrRecordEvent has a subscriber (logged).
    [Test]
    procedure HostSubscriberListHost_ActionPartUpdateFalse_HostEventOnceAfterAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Host Sub List";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', 'HostSubAGCR;');
        Observer.Expect('log invoke', 'Action;ActionEnd;HostSubAGCR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 26: a List host without a SourceTable.
    [Test]
    procedure NoSrcListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU NoSrc List";
    begin
        Initialize();
        Host.OpenView();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from the host');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 27: a part whose OnAfterGetCurrRecord comes from a page extension (logged).
    [Test]
    procedure ExtAGCRPart_ActionPartUpdateFalse_ExtPartAGCROnceAfterAction()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Ext Part Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Observer.Observe('log open', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log read', Log.Take());
        Host.Close();
        Observer.Expect('log open', 'ExtPartAGCR;');
        Observer.Expect('log invoke', 'Action;PartSet;PartUpdated;ActionEnd;ExtPartAGCR;');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log read', '');
        Observer.Verify();
    end;

    // Cell 28: a host with a SourceTable and no PageType property.
    [Test]
    procedure NoPageTypeHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Blank Host";
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 29: a host without a SourceTable and without a PageType property.
    [Test]
    procedure NoSrcNoPageTypeHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU NoSrc Blank Host";
    begin
        Initialize();
        Host.OpenView();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', 'Hello from the host');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 30: the base host opened with OpenNew; the action passes the new row's blank text.
    [Test]
    procedure ListHostOpenNew_ActionPartUpdateFalse_PartShowsBlankText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.OpenNew();
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('part', '');
        Observer.Expect('host row', '0');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // Cell 31: the base host run modally; a ModalPageHandler invokes the action and reads the part.
    [Test]
    [HandlerFunctions('RowListModalHandler')]
    procedure ModalListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows();
        Page.RunModal(Page::"TP NSU Row List");
        Observer.Observe('part', ModalPartText);
        Observer.Observe('host row', ModalHostRow);
        Observer.Observe('log', ModalLog);
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure RowListModalHandler(var Host: TestPage "TP NSU Row List")
    begin
        Host.First();
        Host.ShowMsg.Invoke();
        ModalPartText := Host.MessagePart.MsgText.Value();
        ModalHostRow := Host.RowNo.Value();
        ModalLog := Log.Take();
    end;

    // Cell 32: the sourceless part has PageType = Card instead of CardPart. Its field is read before and after the action through a
    // try function (it writes nothing), so either outcome is recorded; the host row and the log are read before the second read.
    [Test]
    procedure CardTypePart_ActionPartUpdateFalse_PartFieldNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Card Part Host";
        PartText: Text;
    begin
        Initialize();
        SeedRows();
        Host.OpenView();
        Host.First();
        Observer.Observe('read before ok', Format(TryReadCardPart(Host, PartText)));
        Observer.ObserveError('read before');
        Observer.Observe('part before', PartText);
        Host.ShowMsg.Invoke();
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        PartText := '';
        Observer.Observe('read after ok', Format(TryReadCardPart(Host, PartText)));
        Observer.ObserveError('read after');
        Observer.Observe('part after', PartText);
        Host.Close();
        Observer.Expect('read before ok', 'No');
        Observer.Expect('read before|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('read before|code', 'TestFieldNotFound');
        Observer.Expect('part before', '');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Expect('read after ok', 'No');
        Observer.Expect('read after|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('read after|code', 'TestFieldNotFound');
        Observer.Expect('part after', '');
        Observer.Verify();
    end;

    // Cell 33: the base host run through a Page variable's Run and trapped.
    [Test]
    procedure TrappedPageVarListHost_ActionPartUpdateFalse_PartShowsText()
    var
        Observer: Codeunit "Probe Observer";
        HostPage: Page "TP NSU Row List";
        Host: TestPage "TP NSU Row List";
    begin
        Initialize();
        SeedRows();
        Host.Trap();
        HostPage.Run();
        Observer.Observe('log open', Log.Take());
        Host.ShowMsg.Invoke();
        Observer.Observe('part', Host.MessagePart.MsgText.Value());
        Observer.Observe('host row', Host.RowNo.Value());
        Observer.Observe('log', Log.Take());
        Host.Close();
        Observer.Expect('log open', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('host row', '1');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCardPart(var Host: TestPage "TP NSU Card Part Host"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    // ---- Writer NST (al-runner issue 6924): the part's own Update asked from a host row trigger. See the header.

    [TryFunction]
    local procedure TryOpenEditNstExtDoc(var Host: TestPage "TP NSU Trig Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewNstExtDoc(var Host: TestPage "TP NSU Trig Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryOpenNewNstExtDoc(var Host: TestPage "TP NSU Trig Doc")
    begin
        Host.OpenNew();
    end;

    [TryFunction]
    local procedure TryRowNstExtDoc(var Host: TestPage "TP NSU Trig Doc"; var RowText: Text)
    begin
        RowText := '';
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseNstExtDoc(var Host: TestPage "TP NSU Trig Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryGoToNstExtDoc(var Host: TestPage "TP NSU Trig Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeNstExtDoc(var Host: TestPage "TP NSU Trig Doc")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryNextNstExtDoc(var Host: TestPage "TP NSU Trig Doc"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryRunNstExtDoc(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Trig Doc", Row);
    end;

    [TryFunction]
    local procedure TryReadNstExtDoc(var Host: TestPage "TP NSU Trig Doc"; var PartText: Text)
    begin
        PartText := '';
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryOpenEditNstDoc(var Host: TestPage "TP NSU Trig Doc Base")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRowNstDoc(var Host: TestPage "TP NSU Trig Doc Base"; var RowText: Text)
    begin
        RowText := '';
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseNstDoc(var Host: TestPage "TP NSU Trig Doc Base")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryGoToNstDoc(var Host: TestPage "TP NSU Trig Doc Base"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeNstDoc(var Host: TestPage "TP NSU Trig Doc Base")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadNstDoc(var Host: TestPage "TP NSU Trig Doc Base"; var PartText: Text)
    begin
        PartText := '';
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryOpenViewNstList(var Host: TestPage "TP NSU Trig List")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryRowNstList(var Host: TestPage "TP NSU Trig List"; var RowText: Text)
    begin
        RowText := '';
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseNstList(var Host: TestPage "TP NSU Trig List")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNextNstList(var Host: TestPage "TP NSU Trig List"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryRunNstList(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Trig List", Row);
    end;

    [TryFunction]
    local procedure TryReadNstList(var Host: TestPage "TP NSU Trig List"; var PartText: Text)
    begin
        PartText := '';
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryOpenEditNstCard(var Host: TestPage "TP NSU Trig Card")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewNstCard(var Host: TestPage "TP NSU Trig Card")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryRowNstCard(var Host: TestPage "TP NSU Trig Card"; var RowText: Text)
    begin
        RowText := '';
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseNstCard(var Host: TestPage "TP NSU Trig Card")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryGoToNstCard(var Host: TestPage "TP NSU Trig Card"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeNstCard(var Host: TestPage "TP NSU Trig Card")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryNextNstCard(var Host: TestPage "TP NSU Trig Card"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryReadNstCard(var Host: TestPage "TP NSU Trig Card"; var PartText: Text)
    begin
        PartText := '';
        PartText := Host.MessagePart.MsgText.Value();
    end;

    // NST_ExtDoc_AGCR_UpdFalse_GoTo_PartFollowsRow: host TP NSU Trig Doc, AGCR asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstExtDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstExtDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R2');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_UpdFalse_View_PartFollowsRow: host TP NSU Trig Doc, AGCR asks UpdFalse, route OpenView, Next.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_UpdFalse_View_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('next ok', Format(TryNextNstExtDoc(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('next', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('read next ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part next', PartText);
        Observer.Observe('row next ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.Observe('host row next', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next|text', '');
        Observer.Expect('next|code', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log next', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read next ok', 'Yes');
        Observer.Expect('part next', 'Hello from R2');
        Observer.Expect('row next ok', 'Yes');
        Observer.Expect('host row next', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_UpdFalse_Trap_PartFollowsRow: host TP NSU Trig Doc, AGCR asks UpdFalse, route Trap and Page.Run with row 2.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_UpdFalse_Trap_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Row.Get(2);
        Host.Trap();
        Observer.Observe('run ok', Format(TryRunNstExtDoc(Row)));
        Observer.ObserveError('run');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R2');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_UpdFalse_New_PartEmpty: host TP NSU Trig Doc, AGCR asks UpdFalse, route OpenNew.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows no text; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_UpdFalse_New_PartEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenNewNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', '');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '0');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_Variant_GoTo_PartFollowsRow: host TP NSU Trig Doc, AGCR asks Variant, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with a Variant record procedure with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_Variant_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 4, true);
        Observer.Observe('open ok', Format(TryOpenEditNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstExtDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstExtDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R2');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_UpdTrue_GoTo_PartFollowsRow: host TP NSU Trig Doc, AGCR asks UpdTrue, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(true); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_UpdTrue_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 2, true);
        Observer.Observe('open ok', Format(TryOpenEditNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstExtDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstExtDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R2');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_Quiet_GoTo_PartLagsRow: host TP NSU Trig Doc, AGCR asks Quiet, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with no Update; after a move the part keeps the text of the previous row (in the GoTo cells the host action then brings it to the current row); the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstExtDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstExtDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'ExtAGCR;PartSet;ExtAGCR;PartSet;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R1');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'Action;ActionEnd;ExtAGCR;PartSet;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_ExtDoc_AGCR_UpdFalse_GoTo_Hidden_PartFollowsRow: host TP NSU Trig Doc, AGCR asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action, part hidden.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false) and the part is hidden; the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_ExtDoc_AGCR_UpdFalse_GoTo_Hidden_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, false);
        Observer.Observe('open ok', Format(TryOpenEditNstExtDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstExtDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstExtDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstExtDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstExtDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstExtDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R2');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Doc_AGCR_UpdFalse_GoTo_PartFollowsRow: host TP NSU Trig Doc Base, AGCR asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Doc_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc Base";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'HostAGR;HostAGCR;PartSet;PartUpdated;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R2');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Doc_AGR_UpdFalse_GoTo_PartLagsRow: host TP NSU Trig Doc Base, AGR asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetRecord hands the record to the part with CurrPage.Update(false); after a move the part keeps the text of the previous row (in the GoTo cells the host action then brings it to the current row); the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Doc_AGR_UpdFalse_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc Base";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(2, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'HostAGR;PartSet;PartUpdated;HostAGCR;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R1');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'HostAGR;PartSet;PartUpdated;Action;ActionEnd;HostAGR;PartSet;PartUpdated;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Doc_Open_UpdFalse_GoTo_PartEmpty: host TP NSU Trig Doc Base, Open asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnOpenPage hands the record to the part with CurrPage.Update(false); the part shows no text; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Doc_Open_UpdFalse_GoTo_PartEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Doc Base";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(1, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstDoc(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstDoc(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstDoc(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstDoc(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstDoc(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstDoc(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstDoc(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;PartSet;PartUpdated;HostAGR;HostAGCR;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', '');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'HostAGR;HostAGCR;HostAGR;HostAGCR;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', '');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGCR;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', '');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_List_AGCR_UpdFalse_View_PartFollowsRow: host TP NSU Trig List, AGCR asks UpdFalse, route OpenView, Next.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_List_AGCR_UpdFalse_View_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Host: TestPage "TP NSU Trig List";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewNstList(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstList(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstList(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('next ok', Format(TryNextNstList(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('next', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('read next ok', Format(TryReadNstList(Host, PartText)));
        Observer.Observe('part next', PartText);
        Observer.Observe('row next ok', Format(TryRowNstList(Host, RowText)));
        Observer.Observe('host row next', RowText);
        Observer.Observe('close ok', Format(TryCloseNstList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;HostAGR;HostAGR;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next|text', '');
        Observer.Expect('next|code', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log next', 'HostAGR;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read next ok', 'Yes');
        Observer.Expect('part next', 'Hello from R2');
        Observer.Expect('row next ok', 'Yes');
        Observer.Expect('host row next', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_List_AGR_UpdFalse_View_PartLagsRow: host TP NSU Trig List, AGR asks UpdFalse, route OpenView, Next.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetRecord hands the record to the part with CurrPage.Update(false); after a move the part keeps the text of the previous row (in the GoTo cells the host action then brings it to the current row); the trigger order is in the log Expect lines.
    [Test]
    procedure NST_List_AGR_UpdFalse_View_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Host: TestPage "TP NSU Trig List";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(2, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewNstList(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstList(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstList(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('next ok', Format(TryNextNstList(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('next', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('read next ok', Format(TryReadNstList(Host, PartText)));
        Observer.Observe('part next', PartText);
        Observer.Observe('row next ok', Format(TryRowNstList(Host, RowText)));
        Observer.Observe('host row next', RowText);
        Observer.Observe('close ok', Format(TryCloseNstList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;PartSet;PartUpdated;HostAGR;PartSet;PartUpdated;HostAGR;PartSet;PartUpdated;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next|text', '');
        Observer.Expect('next|code', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log next', 'HostAGR;PartSet;PartUpdated;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read next ok', 'Yes');
        Observer.Expect('part next', 'Hello from R1');
        Observer.Expect('row next ok', 'Yes');
        Observer.Expect('host row next', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_List_Open_UpdFalse_View_PartEmpty: host TP NSU Trig List, Open asks UpdFalse, route OpenView, Next.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnOpenPage hands the record to the part with CurrPage.Update(false); the part shows no text; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_List_Open_UpdFalse_View_PartEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Host: TestPage "TP NSU Trig List";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(1, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewNstList(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstList(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstList(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('next ok', Format(TryNextNstList(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('next', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('read next ok', Format(TryReadNstList(Host, PartText)));
        Observer.Observe('part next', PartText);
        Observer.Observe('row next ok', Format(TryRowNstList(Host, RowText)));
        Observer.Observe('host row next', RowText);
        Observer.Observe('close ok', Format(TryCloseNstList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;PartSet;PartUpdated;HostAGR;HostAGR;HostAGR;HostAGR;HostAGCR;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', '');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next|text', '');
        Observer.Expect('next|code', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log next', 'HostAGR;HostAGR;HostAGCR;');
        Observer.Expect('read next ok', 'Yes');
        Observer.Expect('part next', '');
        Observer.Expect('row next ok', 'Yes');
        Observer.Expect('host row next', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_List_AGCR_UpdFalse_Trap_PartFollowsRow: host TP NSU Trig List, AGCR asks UpdFalse, route Trap and Page.Run with row 2.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_List_AGCR_UpdFalse_Trap_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig List";
        PartText: Text;
        RowText: Text;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Row.Get(2);
        Host.Trap();
        Observer.Observe('run ok', Format(TryRunNstList(Row)));
        Observer.ObserveError('run');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstList(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstList(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('close ok', Format(TryCloseNstList(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;HostAGR;HostAGR;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R2');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Card_AGCR_UpdFalse_GoTo_PartFollowsRow: host TP NSU Trig Card, AGCR asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Card_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Card";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstCard(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstCard(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstCard(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstCard(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'HostAGR;HostAGCR;PartSet;PartUpdated;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R2');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Card_AGR_UpdFalse_GoTo_PartLagsRow: host TP NSU Trig Card, AGR asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetRecord hands the record to the part with CurrPage.Update(false); after a move the part keeps the text of the previous row (in the GoTo cells the host action then brings it to the current row); the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Card_AGR_UpdFalse_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Card";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(2, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstCard(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstCard(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstCard(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstCard(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'HostAGR;PartSet;PartUpdated;HostAGCR;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', 'Hello from R1');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'HostAGR;PartSet;PartUpdated;Action;ActionEnd;HostAGR;PartSet;PartUpdated;HostAGR;PartSet;PartUpdated;HostAGCR;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', 'Hello from R2');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Card_Open_UpdFalse_GoTo_PartEmpty: host TP NSU Trig Card, Open asks UpdFalse, route OpenEdit, GoToRecord(row 2), the host action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnOpenPage hands the record to the part with CurrPage.Update(false); the part shows no text; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Card_Open_UpdFalse_GoTo_PartEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Trig Card";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(1, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditNstCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstCard(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstCard(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Row.Get(2);
        Observer.Observe('goto ok', Format(TryGoToNstCard(Host, Row, Found)));
        Observer.ObserveError('goto');
        Observer.Observe('goto', Format(Found));
        Observer.Observe('log goto', Log.Take());
        Observer.Observe('read goto ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part goto', PartText);
        Observer.Observe('invoke ok', Format(TryInvokeNstCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('read invoke ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part invoke', PartText);
        Observer.Observe('row invoke ok', Format(TryRowNstCard(Host, RowText)));
        Observer.Observe('host row invoke', RowText);
        Observer.Observe('close ok', Format(TryCloseNstCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;PartSet;PartUpdated;HostAGR;HostAGCR;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', '');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('goto ok', 'Yes');
        Observer.Expect('goto|text', '');
        Observer.Expect('goto|code', '');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('log goto', 'HostAGR;HostAGCR;HostAGR;HostAGCR;');
        Observer.Expect('read goto ok', 'Yes');
        Observer.Expect('part goto', '');
        Observer.Expect('invoke ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', '');
        Observer.Expect('log invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGCR;');
        Observer.Expect('read invoke ok', 'Yes');
        Observer.Expect('part invoke', '');
        Observer.Expect('row invoke ok', 'Yes');
        Observer.Expect('host row invoke', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // NST_Card_AGCR_UpdFalse_View_PartFollowsRow: host TP NSU Trig Card, AGCR asks UpdFalse, route OpenView, Next.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds (no error) when OnAfterGetCurrRecord hands the record to the part with CurrPage.Update(false); the part shows the host's current row after the open and after every move; the trigger order is in the log Expect lines.
    [Test]
    procedure NST_Card_AGCR_UpdFalse_View_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Host: TestPage "TP NSU Trig Card";
        PartText: Text;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewNstCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('read ok', Format(TryReadNstCard(Host, PartText)));
        Observer.ObserveError('read');
        Observer.Observe('part', PartText);
        Observer.Observe('row ok', Format(TryRowNstCard(Host, RowText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', RowText);
        Observer.Observe('next ok', Format(TryNextNstCard(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('next', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('read next ok', Format(TryReadNstCard(Host, PartText)));
        Observer.Observe('part next', PartText);
        Observer.Observe('row next ok', Format(TryRowNstCard(Host, RowText)));
        Observer.Observe('host row next', RowText);
        Observer.Observe('close ok', Format(TryCloseNstCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Expect('open ok', 'Yes');
        Observer.Expect('open|text', '');
        Observer.Expect('open|code', '');
        Observer.Expect('log open', 'HostOpen;HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', '');
        Observer.Expect('part', 'Hello from R1');
        Observer.Expect('row ok', 'Yes');
        Observer.Expect('row|text', '');
        Observer.Expect('row|code', '');
        Observer.Expect('host row', '1');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next|text', '');
        Observer.Expect('next|code', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log next', 'HostAGR;HostAGCR;PartSet;PartUpdated;');
        Observer.Expect('read next ok', 'Yes');
        Observer.Expect('part next', 'Hello from R2');
        Observer.Expect('row next ok', 'Yes');
        Observer.Expect('host row next', '2');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    // A List host with OnFindRecord and OnNextRecord.
    [Test]
    procedure FindHost_ActionPartUpdate_PartShowsTextHostFindsAgain()
    // CLAIM: after each action the part shows the text and the host runs OnFindRecord and OnNextRecord again; Next keeps the text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Find List";
        PartText: Text;
        Ok: Boolean;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenViewNsuFind(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFind(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuFind(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFind(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgSavedNsuFind(Host);
        Note10372(Observer, 'saved', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFind(Host, PartText);
        Note10372(Observer, 'read2', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuFind(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Found := false;
        ClearLastError();
        Ok := TryNextNsuFind(Host, Found);
        Note10372(Observer, 'next', Ok, Format(Found));
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFind(Host, PartText);
        Note10372(Observer, 'read3', Ok, PartText);
        ClearLastError();
        Ok := TryCloseNsuFind(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' [HostFind;HostNext;HostNext;HostNext;]');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' [Action;PartSet;PartUpdated;ActionEnd;HostFind;HostNext;HostNext;HostNext;]');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('saved', ' [Action;PartSet;PartUpdated;ActionEnd;HostFind;HostNext;HostNext;HostNext;]');
        Observer.Expect('read2', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes []');
        Observer.Expect('read3', 'Hello from R1 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // The same with the part called from OnAfterGetCurrRecord too.
    [Test]
    procedure FindHostAGCR_ActionPartUpdate_NextShowsNextRow()
    // CLAIM: after each action the part shows the text; Next runs the host call from OnAfterGetCurrRecord and the part shows the next row.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Find AGCR List";
        PartText: Text;
        Ok: Boolean;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenViewNsuFindAg(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFindAg(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuFindAg(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFindAg(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgSavedNsuFindAg(Host);
        Note10372(Observer, 'saved', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFindAg(Host, PartText);
        Note10372(Observer, 'read2', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuFindAg(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Found := false;
        ClearLastError();
        Ok := TryNextNsuFindAg(Host, Found);
        Note10372(Observer, 'next', Ok, Format(Found));
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuFindAg(Host, PartText);
        Note10372(Observer, 'read3', Ok, PartText);
        ClearLastError();
        Ok := TryCloseNsuFindAg(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' [HostFind;HostNext;HostNext;HostNext;HostFind;HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read0', 'Hello from R1 []');
        Observer.Expect('action', ' [Action;PartSet;PartUpdated;ActionEnd;HostFind;HostNext;HostNext;HostNext;HostFind;HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('saved', ' [Action;PartSet;PartUpdated;ActionEnd;HostFind;HostNext;HostNext;HostNext;HostFind;HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read2', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostFind;HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read3', 'Hello from R2 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // A NavigatePage host.
    [Test]
    procedure NavigateHost_ActionPartUpdate_NextKeepsText()
    // CLAIM: on a NavigatePage host both actions succeed, the part shows the text and Next keeps it.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Navigate Host";
        PartText: Text;
        Ok: Boolean;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenViewNsuNav(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNav(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuNav(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNav(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgSavedNsuNav(Host);
        Note10372(Observer, 'saved', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNav(Host, PartText);
        Note10372(Observer, 'read2', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuNav(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Found := false;
        ClearLastError();
        Ok := TryNextNsuNav(Host, Found);
        Note10372(Observer, 'next', Ok, Format(Found));
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNav(Host, PartText);
        Note10372(Observer, 'read3', Ok, PartText);
        ClearLastError();
        Ok := TryCloseNsuNav(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' [Action;PartSet;PartUpdated;ActionEnd;]');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('saved', ' [Action;PartSet;PartUpdated;ActionEnd;]');
        Observer.Expect('read2', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes []');
        Observer.Expect('read3', 'Hello from R1 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // A NavigatePage host whose OnAfterGetCurrRecord calls the part.
    [Test]
    procedure NavigateHostAGCR_ActionPartUpdate_NextShowsNextRow()
    // CLAIM: on a NavigatePage host with the call from OnAfterGetCurrRecord, Next shows the next row in the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Navigate AGCR Host";
        PartText: Text;
        Ok: Boolean;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenViewNsuNavAg(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNavAg(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuNavAg(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNavAg(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgSavedNsuNavAg(Host);
        Note10372(Observer, 'saved', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNavAg(Host, PartText);
        Note10372(Observer, 'read2', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuNavAg(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Found := false;
        ClearLastError();
        Ok := TryNextNsuNavAg(Host, Found);
        Note10372(Observer, 'next', Ok, Format(Found));
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuNavAg(Host, PartText);
        Note10372(Observer, 'read3', Ok, PartText);
        ClearLastError();
        Ok := TryCloseNsuNavAg(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' [HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read0', 'Hello from R1 []');
        Observer.Expect('action', ' [Action;PartSet;PartUpdated;ActionEnd;HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('saved', ' [Action;PartSet;PartUpdated;ActionEnd;HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read2', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGCR;PartSet;PartUpdated;]');
        Observer.Expect('read3', 'Hello from R2 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // A StandardDialog host.
    [Test]
    procedure DialogHost_ActionPartUpdate_ActionsNotFound()
    // CLAIM: a TestPage finds neither action on a StandardDialog host.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Dialog Host";
        PartText: Text;
        Ok: Boolean;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenViewNsuDlg(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuDlg(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuDlg(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuDlg(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgSavedNsuDlg(Host);
        Note10372(Observer, 'saved', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuDlg(Host, PartText);
        Note10372(Observer, 'read2', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuDlg(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Found := false;
        ClearLastError();
        Ok := TryNextNsuDlg(Host, Found);
        Note10372(Observer, 'next', Ok, Format(Found));
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuDlg(Host, PartText);
        Note10372(Observer, 'read3', Ok, PartText);
        ClearLastError();
        Ok := TryCloseNsuDlg(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', 'ERR TestActionNotFound The action with ID = n is not found on the page. []');
        Observer.Expect('read1', ' []');
        Observer.Expect('saved', 'ERR TestActionNotFound The action with ID = n is not found on the page. []');
        Observer.Expect('read2', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes []');
        Observer.Expect('read3', ' []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // A part procedure that calls a codeunit, and a part OnAfterGetCurrRecord that changes the shown global.
    [Test]
    procedure BodyHost_ActionPartUpdate_PartTriggerNotRunOnNext()
    // CLAIM: the part's OnAfterGetCurrRecord runs at the open and after the action, not on Next.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Body Host";
        PartText: Text;
        Ok: Boolean;
        RowText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenViewNsuBody(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuBody(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuBody(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuBody(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuBody(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Found := false;
        ClearLastError();
        Ok := TryNextNsuBody(Host, Found);
        Note10372(Observer, 'next', Ok, Format(Found));
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuBody(Host, PartText);
        Note10372(Observer, 'read3', Ok, PartText);
        ClearLastError();
        Ok := TryCloseNsuBody(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' [PartAGCR;]');
        Observer.Expect('read0', '! []');
        Observer.Expect('action', ' [Action;Helper;PartSet;PartUpdated;ActionEnd;PartAGCR;]');
        Observer.Expect('read1', '<Hello from R1>! []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes []');
        Observer.Expect('read3', '<Hello from R1>! []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route OpenEdit on TP NSU Plain Card.
    [Test]
    procedure Card_OpenEdit_ActionPartUpdate_PartShowsText()
    // CLAIM: on a Card opened with OpenEdit the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Plain Card";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenEditNsuRc(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuRc(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRc(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        ClearLastError();
        Ok := TryCloseNsuRc(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route OpenNew on TP NSU Plain Card.
    [Test]
    procedure Card_OpenNew_ActionPartUpdate_PartShowsTypedText()
    // CLAIM: on a Card opened with OpenNew the action shows the host's typed text in the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Plain Card";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenNewNsuRc(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        Host.HostMessage.SetValue('Typed');
        Host.ShowMsg.Invoke();
        Note10372(Observer, 'action', true, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRc(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        Host.Close();
        Note10372(Observer, 'close', true, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Typed []');
        Observer.Expect('row', '0 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route PageRunTrap on TP NSU Plain Card.
    [Test]
    procedure Card_PageRunTrap_ActionPartUpdate_PartShowsRecordText()
    // CLAIM: on a trapped Page.Run of a Card the part shows the record's text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Plain Card";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
        Row: Record "ALT Universal";
    begin
        Initialize();
        SeedRows();
        Row.Get(2);
        Host.Trap();
        ClearLastError();
        Ok := TryRunNsuRc(Row);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuRc(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRc(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        ClearLastError();
        Ok := TryCloseNsuRc(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route RunVarTrap on TP NSU Plain Card.
    [Test]
    procedure Card_RunVarTrap_ActionPartUpdate_PartShowsText()
    // CLAIM: on a trapped Page variable Run of a Card the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Plain Card";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Host.Trap();
        ClearLastError();
        Ok := TryRunVarNsuRc();
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuRc(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRc(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRc(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        ClearLastError();
        Ok := TryCloseNsuRc(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route OpenEdit on TP NSU Doc Host.
    [Test]
    procedure Doc_OpenEdit_ActionPartUpdate_PartShowsText()
    // CLAIM: on a Document opened with OpenEdit the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Doc Host";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        ClearLastError();
        Ok := TryOpenEditNsuRd(Host);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRd(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuRd(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRd(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRd(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        ClearLastError();
        Ok := TryCloseNsuRd(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route PageRunTrap on TP NSU Doc Host.
    [Test]
    procedure Doc_PageRunTrap_ActionPartUpdate_PartShowsRecordText()
    // CLAIM: on a trapped Page.Run of a Document the part shows the record's text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Doc Host";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
        Row: Record "ALT Universal";
    begin
        Initialize();
        SeedRows();
        Row.Get(2);
        Host.Trap();
        ClearLastError();
        Ok := TryRunNsuRd(Row);
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRd(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuRd(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRd(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRd(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        ClearLastError();
        Ok := TryCloseNsuRd(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route RunVarTrap on TP NSU Doc Host.
    [Test]
    procedure Doc_RunVarTrap_ActionPartUpdate_PartShowsText()
    // CLAIM: on a trapped Page variable Run of a Document the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP NSU Doc Host";
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Host.Trap();
        ClearLastError();
        Ok := TryRunVarNsuRd();
        Note10372(Observer, 'open', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRd(Host, PartText);
        Note10372(Observer, 'read0', Ok, PartText);
        ClearLastError();
        Ok := TryShowMsgNsuRd(Host);
        Note10372(Observer, 'action', Ok, '');
        PartText := '';
        ClearLastError();
        Ok := TryReadNsuRd(Host, PartText);
        Note10372(Observer, 'read1', Ok, PartText);
        RowText := '';
        ClearLastError();
        Ok := TryRowNsuRd(Host, RowText);
        Note10372(Observer, 'row', Ok, RowText);
        ClearLastError();
        Ok := TryCloseNsuRd(Host);
        Note10372(Observer, 'close', Ok, '');
        Observer.Expect('open', ' []');
        Observer.Expect('read0', ' []');
        Observer.Expect('action', ' []');
        Observer.Expect('read1', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', ' []');
        Observer.Verify();
    end;

    // Route RunModal on the Card.
    [Test]
    [HandlerFunctions('NsuCardModalHandler')]
    procedure Card_RunModal_ActionPartUpdate_PartShowsText()
    // CLAIM: on a Card run with RunModal the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows();
        Observer.Observe('run0 ok', Format(TryRun0NsuCardModalHandler()));
        Observer.ObserveError('run0');
        Observer.Observe('modal', ModalLog);
        Observer.Expect('run0 ok', 'Yes');
        Observer.Expect('run0|text', '');
        Observer.Expect('run0|code', '');
        Observer.Expect('modal', 'open=Yes:::;action=Yes:::;read=Yes:Hello from R1::;row=Yes:1::;');
        Observer.Verify();
    end;

    // Route RunModal on the Document.
    [Test]
    [HandlerFunctions('NsuDocModalHandler')]
    procedure Doc_RunModal_ActionPartUpdate_PartShowsText()
    // CLAIM: on a Document run with RunModal the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows();
        Observer.Observe('run0 ok', Format(TryRun0NsuDocModalHandler()));
        Observer.ObserveError('run0');
        Observer.Observe('modal', ModalLog);
        Observer.Expect('run0 ok', 'Yes');
        Observer.Expect('run0|text', '');
        Observer.Expect('run0|code', '');
        Observer.Expect('modal', 'open=Yes:::;action=Yes:::;read=Yes:Hello from R1::;row=Yes:1::;');
        Observer.Verify();
    end;

    // A Card run modally in lookup mode.
    [Test]
    [HandlerFunctions('NsuCardLookupHandler')]
    procedure Card_LookupMode_ActionPartUpdate_PartShowsText()
    // CLAIM: on a Card run modally in lookup mode the part shows the text.
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "TP NSU Plain Card";
    begin
        Initialize();
        SeedRows();
        PageVar.LookupMode(true);
        Observer.Observe('run1 ok', Format(TryRun1NsuCardLookupHandler(PageVar)));
        Observer.ObserveError('run1');
        Observer.Observe('modal', ModalLog);
        Observer.Expect('run1 ok', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('modal', 'open=Yes:::;action=Yes:::;read=Yes:Hello from R1::;row=Yes:1::;');
        Observer.Verify();
    end;

    // A modal host run, closed and run again from the same variable.
    [Test]
    [HandlerFunctions('NsuCardReopenHandler')]
    procedure Card_ModalReopen_ActionPartUpdate_PartKeepsText()
    // CLAIM: a second RunModal of the same Page variable opens with the part still showing the first run's text.
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "TP NSU Plain Card";
    begin
        Initialize();
        SeedRows();
        Observer.Observe('run0 ok', Format(TryRun0NsuCardReopenHandler(PageVar)));
        Observer.ObserveError('run0');
        Observer.Observe('run1 ok', Format(TryRun1NsuCardReopenHandler(PageVar)));
        Observer.ObserveError('run1');
        Observer.Observe('modal', ModalLog);
        Observer.Expect('run0 ok', 'Yes');
        Observer.Expect('run0|text', '');
        Observer.Expect('run0|code', '');
        Observer.Expect('run1 ok', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('modal', 'open=Yes:::;action=Yes:::;read=Yes:Hello from R1::;row=Yes:1::;open=Yes:Hello from R1::;action=Yes:::;read=Yes:Hello from R1::;row=Yes:1::;');
        Observer.Verify();
    end;

    // One observation per step: the value, or the error, then the trigger log of the step.
    local procedure Note10372(var Observer: Codeunit "Probe Observer"; Tag: Text; Ok: Boolean; Value: Text)
    begin
        if not Ok then
            Value := 'ERR ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        Observer.Observe(Tag, Value + ' [' + Log.Take() + ']');
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryOpenViewNsuFind(var Host: TestPage "TP NSU Find List")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadNsuFind(var Host: TestPage "TP NSU Find List"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuFind(var Host: TestPage "TP NSU Find List")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryShowMsgSavedNsuFind(var Host: TestPage "TP NSU Find List")
    begin
        Host.ShowMsgSaved.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuFind(var Host: TestPage "TP NSU Find List"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryNextNsuFind(var Host: TestPage "TP NSU Find List"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryCloseNsuFind(var Host: TestPage "TP NSU Find List")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenViewNsuFindAg(var Host: TestPage "TP NSU Find AGCR List")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadNsuFindAg(var Host: TestPage "TP NSU Find AGCR List"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuFindAg(var Host: TestPage "TP NSU Find AGCR List")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryShowMsgSavedNsuFindAg(var Host: TestPage "TP NSU Find AGCR List")
    begin
        Host.ShowMsgSaved.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuFindAg(var Host: TestPage "TP NSU Find AGCR List"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryNextNsuFindAg(var Host: TestPage "TP NSU Find AGCR List"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryCloseNsuFindAg(var Host: TestPage "TP NSU Find AGCR List")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenViewNsuNav(var Host: TestPage "TP NSU Navigate Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadNsuNav(var Host: TestPage "TP NSU Navigate Host"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuNav(var Host: TestPage "TP NSU Navigate Host")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryShowMsgSavedNsuNav(var Host: TestPage "TP NSU Navigate Host")
    begin
        Host.ShowMsgSaved.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuNav(var Host: TestPage "TP NSU Navigate Host"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryNextNsuNav(var Host: TestPage "TP NSU Navigate Host"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryCloseNsuNav(var Host: TestPage "TP NSU Navigate Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenViewNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryShowMsgSavedNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host")
    begin
        Host.ShowMsgSaved.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryNextNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryCloseNsuNavAg(var Host: TestPage "TP NSU Navigate AGCR Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenViewNsuDlg(var Host: TestPage "TP NSU Dialog Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadNsuDlg(var Host: TestPage "TP NSU Dialog Host"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuDlg(var Host: TestPage "TP NSU Dialog Host")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryShowMsgSavedNsuDlg(var Host: TestPage "TP NSU Dialog Host")
    begin
        Host.ShowMsgSaved.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuDlg(var Host: TestPage "TP NSU Dialog Host"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryNextNsuDlg(var Host: TestPage "TP NSU Dialog Host"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryCloseNsuDlg(var Host: TestPage "TP NSU Dialog Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenViewNsuBody(var Host: TestPage "TP NSU Body Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadNsuBody(var Host: TestPage "TP NSU Body Host"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuBody(var Host: TestPage "TP NSU Body Host")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuBody(var Host: TestPage "TP NSU Body Host"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryNextNsuBody(var Host: TestPage "TP NSU Body Host"; var Found: Boolean)
    begin
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryCloseNsuBody(var Host: TestPage "TP NSU Body Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryReadNsuRc(var Host: TestPage "TP NSU Plain Card"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuRc(var Host: TestPage "TP NSU Plain Card")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuRc(var Host: TestPage "TP NSU Plain Card"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseNsuRc(var Host: TestPage "TP NSU Plain Card")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditNsuRc(var Host: TestPage "TP NSU Plain Card")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenNewNsuRc(var Host: TestPage "TP NSU Plain Card")
    begin
        Host.OpenNew();
    end;

    [TryFunction]
    local procedure TryRunNsuRc(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Plain Card", Row);
    end;

    [TryFunction]
    local procedure TryRunVarNsuRc()
    var
        PageVar: Page "TP NSU Plain Card";
    begin
        PageVar.Run();
    end;

    [TryFunction]
    local procedure TryReadNsuRd(var Host: TestPage "TP NSU Doc Host"; var PartText: Text)
    begin
        PartText := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryShowMsgNsuRd(var Host: TestPage "TP NSU Doc Host")
    begin
        Host.ShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryRowNsuRd(var Host: TestPage "TP NSU Doc Host"; var RowText: Text)
    begin
        RowText := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseNsuRd(var Host: TestPage "TP NSU Doc Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditNsuRd(var Host: TestPage "TP NSU Doc Host")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRunNsuRd(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Doc Host", Row);
    end;

    [TryFunction]
    local procedure TryRunVarNsuRd()
    var
        PageVar: Page "TP NSU Doc Host";
    begin
        PageVar.Run();
    end;

    [ModalPageHandler]
    procedure NsuCardModalHandler(var Host: TestPage "TP NSU Plain Card")
    var
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRc(Host, PartText);
        ModalLog += 'open=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        Ok := TryShowMsgNsuRc(Host);
        ModalLog += 'action=' + Format(Ok) + ':' + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRc(Host, PartText);
        ModalLog += 'read=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        RowText := '';
        Ok := TryRowNsuRc(Host, RowText);
        ModalLog += 'row=' + Format(Ok) + ':' + RowText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
    end;

    [TryFunction]
    local procedure TryRun0NsuCardModalHandler()
    begin
        Page.RunModal(Page::"TP NSU Plain Card");
    end;

    [ModalPageHandler]
    procedure NsuDocModalHandler(var Host: TestPage "TP NSU Doc Host")
    var
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRd(Host, PartText);
        ModalLog += 'open=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        Ok := TryShowMsgNsuRd(Host);
        ModalLog += 'action=' + Format(Ok) + ':' + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRd(Host, PartText);
        ModalLog += 'read=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        RowText := '';
        Ok := TryRowNsuRd(Host, RowText);
        ModalLog += 'row=' + Format(Ok) + ':' + RowText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
    end;

    [TryFunction]
    local procedure TryRun0NsuDocModalHandler()
    begin
        Page.RunModal(Page::"TP NSU Doc Host");
    end;

    [ModalPageHandler]
    procedure NsuCardLookupHandler(var Host: TestPage "TP NSU Plain Card")
    var
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRc(Host, PartText);
        ModalLog += 'open=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        Ok := TryShowMsgNsuRc(Host);
        ModalLog += 'action=' + Format(Ok) + ':' + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRc(Host, PartText);
        ModalLog += 'read=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        RowText := '';
        Ok := TryRowNsuRc(Host, RowText);
        ModalLog += 'row=' + Format(Ok) + ':' + RowText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
    end;

    [TryFunction]
    local procedure TryRun1NsuCardLookupHandler(var PageVar: Page "TP NSU Plain Card")
    begin
        PageVar.RunModal();
    end;

    [ModalPageHandler]
    procedure NsuCardReopenHandler(var Host: TestPage "TP NSU Plain Card")
    var
        PartText: Text;
        RowText: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRc(Host, PartText);
        ModalLog += 'open=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        Ok := TryShowMsgNsuRc(Host);
        ModalLog += 'action=' + Format(Ok) + ':' + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        PartText := '';
        Ok := TryReadNsuRc(Host, PartText);
        ModalLog += 'read=' + Format(Ok) + ':' + PartText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
        ClearLastError();
        RowText := '';
        Ok := TryRowNsuRc(Host, RowText);
        ModalLog += 'row=' + Format(Ok) + ':' + RowText + ':' + GetLastErrorCode() + ':' + GetLastErrorText() + ';';
    end;

    [TryFunction]
    local procedure TryRun0NsuCardReopenHandler(var PageVar: Page "TP NSU Plain Card")
    begin
        PageVar.RunModal();
    end;

    [TryFunction]
    local procedure TryRun1NsuCardReopenHandler(var PageVar: Page "TP NSU Plain Card")
    begin
        PageVar.RunModal();
    end;

    // ---- al-runner issue 10372: cells Sib_*, see the header.

    local procedure SibSee(var Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean; Value: Text)
    begin
        if not Ok then
            Value := GetLastErrorCode() + ': ' + GetLastErrorText() + ' ' + Value;
        ClearLastError();
        Observer.Observe(Name, Value);
    end;

    [TryFunction]
    local procedure TryOpenEditSibHostAGR(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToSibHostAGR(var Host: TestPage "TP NSU Sib Agr Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSibHostAGR(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSibHostAGR(var Host: TestPage "TP NSU Sib Agr Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryRowSibHostAGR(var Host: TestPage "TP NSU Sib Agr Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSibHostAGR(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditSibSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToSibSub(var Host: TestPage "TP NSU Sib Sub Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSibSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSibSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesSibSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowSibSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSibSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditSibBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToSibBox(var Host: TestPage "TP NSU Sib Box Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSibBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSibBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxSibBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowSibBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSibBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditSibAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewSibAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryNextSibAll(var Host: TestPage "TP NSU Sib All Doc"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryRunSibAll(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib All Doc", Row);
    end;

    [TryFunction]
    local procedure TryGoToSibAll(var Host: TestPage "TP NSU Sib All Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSibAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSibAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesSibAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxSibAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowSibAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSibAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditSibCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToSibCard(var Host: TestPage "TP NSU Sib All Card"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSibCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSibCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesSibCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxSibCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowSibCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSibCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditSibP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewSibP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryGoToSibP130(var Host: TestPage "TP NSU Sib P130 Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSibP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryBaseSibP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.Base.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSibP130(var Host: TestPage "TP NSU Sib P130 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesSibP130(var Host: TestPage "TP NSU Sib P130 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxSibP130(var Host: TestPage "TP NSU Sib P130 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowSibP130(var Host: TestPage "TP NSU Sib P130 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSibP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.Close();
    end;

    // Sib_HostAGR_AGCR_UpdFalse_GoTo_PartFollowsRow: a Document with logged OnOpenPage and OnAfterGetRecord; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_HostAGR_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenEditSibHostAGR(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibHostAGR(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibHostAGR(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibHostAGR(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibHostAGR(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_HostAGR_AGCR_Quiet_GoTo_PartLagsRow: a Document with logged OnOpenPage and OnAfterGetRecord; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_HostAGR_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenEditSibHostAGR(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibHostAGR(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibHostAGR(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibHostAGR(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibHostAGR(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Sub_AGCR_UpdFalse_GoTo_PartFollowsRow: a Document with a linked subform; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Sub_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenEditSibSub(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibSub(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibSub(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibSub(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibSub(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Sub_AGCR_Quiet_GoTo_PartLagsRow: a Document with a linked subform; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Sub_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenEditSibSub(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibSub(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibSub(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibSub(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibSub(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Box_AGCR_UpdFalse_GoTo_PartFollowsRow: a Document with a linked list factbox; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Box_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenEditSibBox(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibBox(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibBox(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibBox(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibBox(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Box_AGCR_Quiet_GoTo_PartLagsRow: a Document with a linked list factbox; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Box_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenEditSibBox(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibBox(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibBox(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibBox(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibBox(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_UpdFalse_GoTo_PartFollowsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenEditSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_Quiet_GoTo_PartLagsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenEditSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Card_AGCR_UpdFalse_GoTo_PartFollowsRow: a Card with all three; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Card_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenEditSibCard(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibCard(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibCard(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibCard(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibCard(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Card_AGCR_Quiet_GoTo_PartLagsRow: a Card with all three; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Card_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenEditSibCard(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibCard(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibCard(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibCard(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibCard(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Sub_Action_UpdFalse_GoTo_PartFollowsAction: a Document with a linked subform; the extension's action calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Sub_Action_UpdFalse_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenEditSibSub(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibSub(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibSub(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibSub(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibSub(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Sub_Action_Quiet_GoTo_PartFollowsAction: a Document with a linked subform; the extension's action calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Sub_Action_Quiet_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenEditSibSub(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibSub(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibSub(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibSub(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibSub(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibSub(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibSub(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Box_Action_UpdFalse_GoTo_PartFollowsAction: a Document with a linked list factbox; the extension's action calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Box_Action_UpdFalse_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenEditSibBox(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibBox(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibBox(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibBox(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibBox(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Box_Action_Quiet_GoTo_PartFollowsAction: a Document with a linked list factbox; the extension's action calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Box_Action_Quiet_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenEditSibBox(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibBox(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibBox(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibBox(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibBox(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibBox(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibBox(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_Variant_GoTo_PartFollowsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part with a record in a Variant and CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_Variant_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 4, true);
        Ok := TryOpenEditSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_UpdTrue_GoTo_PartFollowsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(true); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_UpdTrue_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 2, true);
        Ok := TryOpenEditSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_HostAGR_Action_UpdFalse_GoTo_PartFollowsAction: a Document with logged OnOpenPage and OnAfterGetRecord; the extension's action calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_HostAGR_Action_UpdFalse_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenEditSibHostAGR(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibHostAGR(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibHostAGR(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibHostAGR(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibHostAGR(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_HostAGR_Action_Quiet_GoTo_PartFollowsAction: a Document with logged OnOpenPage and OnAfterGetRecord; the extension's action calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_HostAGR_Action_Quiet_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenEditSibHostAGR(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibHostAGR(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibHostAGR(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibHostAGR(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibHostAGR(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibHostAGR(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_Action_UpdFalse_GoTo_PartFollowsAction: a Document with all three; the extension's action calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_Action_UpdFalse_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenEditSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_Action_Quiet_GoTo_PartFollowsAction: a Document with all three; the extension's action calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_Action_Quiet_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenEditSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Card_Action_UpdFalse_GoTo_PartFollowsAction: a Card with all three; the extension's action calls the part with CurrPage.Update(false); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Card_Action_UpdFalse_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenEditSibCard(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibCard(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibCard(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibCard(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibCard(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_Card_Action_Quiet_GoTo_PartFollowsAction: a Card with all three; the extension's action calls the part without CurrPage.Update (control); OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_Card_Action_Quiet_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenEditSibCard(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibCard(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibCard(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibCard(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibCard(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibCard(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibCard(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibCard(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_UpdFalse_View_PartFollowsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenView, Next, the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_UpdFalse_View_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenViewSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextSibAll(Host, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_Quiet_View_PartLagsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenView, Next, the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_Quiet_View_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenViewSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextSibAll(Host, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_UpdFalse_Trap_PartFollowsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); Trap + Page.Run, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_UpdFalse_Trap_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunSibAll(Row);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_AGCR_Quiet_Trap_PartLagsRow: a Document with all three; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); Trap + Page.Run, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the first row's text after the move until the action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_AGCR_Quiet_Trap_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunSibAll(Row);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibAll(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_Action_UpdFalse_View_PartFollowsAction: a Document with all three; the extension's action calls the part with CurrPage.Update(false); OpenView, Next, the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_Action_UpdFalse_View_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenViewSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextSibAll(Host, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_All_Action_Quiet_View_PartFollowsAction: a Document with all three; the extension's action calls the part without CurrPage.Update (control); OpenView, Next, the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the action and then shows the current row; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_All_Action_Quiet_View_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenViewSibAll(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextSibAll(Host, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibAll(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartSibAll(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibAll(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibAll(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibAll(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibAll(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_AGCR_UpdFalse_GoTo_PartFollowsRow: a Document in the shape of Posted Sales Shipment; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenEdit, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_AGCR_UpdFalse_GoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenEditSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R2 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R1 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_AGCR_UpdFalse_ViewGoTo_PartFollowsRow: a Document in the shape of Posted Sales Shipment; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false); OpenView, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part shows the current row after the open and after every move; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_AGCR_UpdFalse_ViewGoTo_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenViewSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R2 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R1 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_AGCR_Quiet_GoTo_PartLagsRow: a Document in the shape of Posted Sales Shipment; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenEdit, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the previous row's text after each move; the action after the first move replaces it; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_AGCR_Quiet_GoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenEditSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R1 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R2 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_AGCR_Quiet_ViewGoTo_PartLagsRow: a Document in the shape of Posted Sales Shipment; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control); OpenView, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part keeps the previous row's text after each move; the action after the first move replaces it; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_AGCR_Quiet_ViewGoTo_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenViewSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R1 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R2 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_Action_UpdFalse_GoTo_PartFollowsAction: a Document in the shape of Posted Sales Shipment; the extension's action calls the part with CurrPage.Update(false); OpenEdit, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the first action, then shows the row of the last action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_Action_UpdFalse_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenEditSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R1 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R2 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_Action_UpdFalse_ViewGoTo_PartFollowsAction: a Document in the shape of Posted Sales Shipment; the extension's action calls the part with CurrPage.Update(false); OpenView, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the first action, then shows the row of the last action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_Action_UpdFalse_ViewGoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenViewSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R1 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R2 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_Action_Quiet_GoTo_PartFollowsAction: a Document in the shape of Posted Sales Shipment; the extension's action calls the part without CurrPage.Update (control); OpenEdit, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the first action, then shows the row of the last action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_Action_Quiet_GoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenEditSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R1 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R2 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Sib_P130_Action_Quiet_ViewGoTo_PartFollowsAction: a Document in the shape of Posted Sales Shipment; the extension's action calls the part without CurrPage.Update (control); OpenView, the action, GoToRecord(row 2), the action, the host's own action, GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 every step succeeds; the part is empty until the first action, then shows the row of the last action; the trigger order is in the Expect lines.
    [Test]
    procedure Sib_P130_Action_Quiet_ViewGoTo_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenViewSibP130(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'first action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines first action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box first action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeSibP130(Host);
        SibSee(Observer, 'second action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box second action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryBaseSibP130(Host);
        SibSee(Observer, 'base action', Ok, Log.Take());
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines base action', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box base action', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToSibP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartSibP130(Host, PartText);
        SibSee(Observer, 'part to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesSibP130(Host, PartText);
        SibSee(Observer, 'lines to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxSibP130(Host, PartText);
        SibSee(Observer, 'box to 1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryRowSibP130(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseSibP130(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', ' []');
        Observer.Expect('first action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part first action', 'Hello from R1 []');
        Observer.Expect('lines first action', 'Hello from R1 []');
        Observer.Expect('box first action', ' []');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 2', 'Hello from R1 []');
        Observer.Expect('lines to 2', 'Hello from R1 []');
        Observer.Expect('box to 2', ' []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part second action', 'Hello from R2 []');
        Observer.Expect('lines second action', 'Hello from R1 []');
        Observer.Expect('box second action', ' []');
        Observer.Expect('base action', 'HostAGR;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part base action', 'Hello from R2 []');
        Observer.Expect('lines base action', 'Hello from R1 []');
        Observer.Expect('box base action', ' []');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part to 1', 'Hello from R2 []');
        Observer.Expect('lines to 1', 'Hello from R1 []');
        Observer.Expect('box to 1', ' []');
        Observer.Expect('row', '1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- al-runner issue 10372: cells Hidden_* and ShownLater_*, see the header.

    local procedure HspMode(Site: Integer; Call: Integer; Show: Boolean)
    var
        Mode: Codeunit "TP NSU Trig Mode";
    begin
        Mode.Set(Site, Call, Show);
        XaLog.Set(Call, Show);
    end;

    local procedure HspSeed()
    var
        XaRow: Record "XA HSP Row";
        Id: Integer;
    begin
        SeedRows();
        XaRow.DeleteAll();
        for Id := 1 to 2 do begin
            XaRow.Init();
            XaRow.Id := Id;
            XaRow.Message := 'Hello from R' + Format(Id);
            XaRow.Insert();
        end;
        HspLog();
    end;

    local procedure HspLog() Result: Text
    var
        Other: Text;
    begin
        Result := Log.Take();
        Other := XaLog.Take();
        if Other <> '' then
            Result += ' xa:' + Other;
    end;

    [TryFunction]
    local procedure TryHspOpenEditHostAgr(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewHostAgr(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunHostAgr(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib Agr Doc", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToHostAgr(var Host: TestPage "TP NSU Sib Agr Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionHostAgr(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartHostAgr(var Host: TestPage "TP NSU Sib Agr Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseHostAgr(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunSub(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib Sub Doc", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToSub(var Host: TestPage "TP NSU Sib Sub Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunBox(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib Box Doc", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToBox(var Host: TestPage "TP NSU Sib Box Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunAll(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib All Doc", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToAll(var Host: TestPage "TP NSU Sib All Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunCard(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib All Card", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToCard(var Host: TestPage "TP NSU Sib All Card"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunP130(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib P130 Doc", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToP130(var Host: TestPage "TP NSU Sib P130 Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartP130(var Host: TestPage "TP NSU Sib P130 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseP130(var Host: TestPage "TP NSU Sib P130 Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditList(var Host: TestPage "HSP List Host")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewList(var Host: TestPage "HSP List Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunList(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"HSP List Host", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToList(var Host: TestPage "HSP List Host"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionList(var Host: TestPage "HSP List Host")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartList(var Host: TestPage "HSP List Host"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseList(var Host: TestPage "HSP List Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryHspOpenEditTwo(var Host: TestPage "XA HSP Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryHspOpenViewTwo(var Host: TestPage "XA HSP Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryHspRunTwo(Row: Record "XA HSP Row")
    begin
        Page.Run(Page::"XA HSP Doc", Row);
    end;

    [TryFunction]
    local procedure TryHspGoToTwo(var Host: TestPage "XA HSP Doc"; Row: Record "XA HSP Row"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryHspActionTwo(var Host: TestPage "XA HSP Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryHspReadPartTwo(var Host: TestPage "XA HSP Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryHspCloseTwo(var Host: TestPage "XA HSP Doc")
    begin
        Host.Close();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_RowTriggerHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_RowTriggerHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_RowTriggerHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_RowTriggerHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_RowTriggerHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditHostAgr(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToHostAgr(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionHostAgr(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartHostAgr(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseHostAgr(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_SubformHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;LinkedAGR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_SubformHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;LinkedAGR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_SubformHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_SubformHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_SubformHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditSub(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToSub(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionSub(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartSub(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseSub(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;LinkedAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;LinkedAGR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;LinkedAGR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;LinkedAGR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ListFactboxHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ListFactboxHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_ListFactboxHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ListFactboxHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ListFactboxHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditBox(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToBox(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionBox(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartBox(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseBox(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR;BoxAGCR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_AllPartsHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_AllPartsHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_AllPartsHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_AllPartsHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditAll(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryHspRunAll(Row);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_AllPartsHost_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryHspRunAll(Row);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToAll(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionAll(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartAll(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseAll(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_CardHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_CardHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_CardHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_CardHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_CardHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditCard(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToCard(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionCard(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartCard(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseCard(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedDocHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedDocHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedDocHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedDocHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditP130(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryHspRunP130(Row);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;PartUpdated;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedDocHost_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib P130 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryHspRunP130(Row);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToP130(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionP130(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartP130(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseP130(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 2', 'Yes [HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('to 1', 'Yes [HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('second action', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR;PartSet;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedListHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;QueueAGR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedListHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;QueueAGR;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedListHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;QueueAGR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_PostedListHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditList(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;QueueAGR;QueueAGR;QueueAGR;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;QueueAGR;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;QueueAGR;QueueAGR;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR;QueueSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryHspRunList(Row);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;PartUpdated;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_PostedListHost_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HSP List Host";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryHspRunList(Row);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToList(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionList(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartList(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseList(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;QueueSet;PartSet;QueueAGR;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;QueueSet;PartSet;QueueAGR;');
        Observer.Expect('part', 'Hello from R2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 2, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 4, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_TwoAppsHost_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 1, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 1, true);
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;PartUpdated;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet;PartUpdated; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet;PartUpdated; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_TwoAppsHost_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(3, 3, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(3, 3, true);
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;PartSet;ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;ActionEnd;ExtAGCR;PartSet; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR;PartSet; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('part shown', 'Hello from R1 []');
        Observer.Expect('second action', 'Action;ActionEnd;ExtAGCR;PartSet; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 2, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table is hidden and never shown; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure Hidden_TwoAppsHost_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 4, false);
        Ok := TryHspOpenViewTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; its CurrPage.Update runs no trigger more than the control without an Update, and the part gives the last text it was handed
    [Test]
    procedure ShownLater_TwoAppsHost_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 1, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 1, true);
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;PartSet;PartUpdated;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the part without a source table opens hidden and is shown from the second move on; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_TwoAppsHost_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA HSP Row";
        Host: TestPage "XA HSP Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        HspSeed();
        HspMode(6, 3, false);
        Ok := TryHspOpenEditTwo(Host);
        SibSee(Observer, 'open', Ok, HspLog());
        Row.Get(2);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 2', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'action', Ok, HspLog());
        HspMode(6, 3, true);
        Row.Get(1);
        Ok := TryHspGoToTwo(Host, Row, Found);
        SibSee(Observer, 'to 1', Ok, Format(Found) + ' [' + HspLog() + ']');
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part shown', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspActionTwo(Host);
        SibSee(Observer, 'second action', Ok, HspLog());
        Ok := TryHspReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + HspLog() + ']');
        Ok := TryHspCloseTwo(Host);
        SibSee(Observer, 'close', Ok, HspLog());
        Observer.Expect('open', 'ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 2', 'Yes [ExtAGCR;ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('action', 'Action;PartSet;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('to 1', 'Yes [ExtAGCR; xa:HostAGR;XaAGCR;XaSet;XaDone;]');
        Observer.Expect('part shown', 'Hello from R2 []');
        Observer.Expect('second action', 'Action;PartSet;ActionEnd;ExtAGCR; xa:HostAGR;HostAGR;HostAGR;XaAGCR;XaSet;XaDone;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenTwo(var Host: TestPage "TP NSU Cnt Two Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToTwo(var Host: TestPage "TP NSU Cnt Two Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeTwo(var Host: TestPage "TP NSU Cnt Two Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines1.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box1.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadRowTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseTwo(var Host: TestPage "TP NSU Cnt Two Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenThree(var Host: TestPage "TP NSU Cnt Three Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToThree(var Host: TestPage "TP NSU Cnt Three Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeThree(var Host: TestPage "TP NSU Cnt Three Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines1.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box1.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadRowThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseThree(var Host: TestPage "TP NSU Cnt Three Doc")
    begin
        Host.Close();
    end;

    // Cnt_Two_AGCR_UpdFalse_PartFollowsRow: two of each; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Two_AGCR_UpdFalse_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenTwo(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Two_AGCR_Quiet_PartLagsRow: two of each; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Two_AGCR_Quiet_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenTwo(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;PartSet;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;PartSet;ExtAGCR2;HostAGR;ExtAGCR1;PartSet;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR1;PartSet;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Two_Action_UpdFalse_PartFollowsAction: two of each; the extension's action calls the part with CurrPage.Update(false).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Two_Action_UpdFalse_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenTwo(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;ExtAGCR2;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Two_Action_Quiet_PartFollowsAction: two of each; the extension's action calls the part without CurrPage.Update (control).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Two_Action_Quiet_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenTwo(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;ExtAGCR2;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Three_AGCR_UpdFalse_PartFollowsRow: three of each; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Three_AGCR_UpdFalse_PartFollowsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenThree(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R2 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR1;PartSet;PartUpdated;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Three_AGCR_Quiet_PartLagsRow: three of each; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Three_AGCR_Quiet_PartLagsRow()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenThree(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;PartSet;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', 'Hello from R1 []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;PartSet;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;HostAGR;ExtAGCR1;PartSet;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', 'Hello from R1 []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;ActionEnd;HostAGR;HostAGR;ExtAGCR1;PartSet;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Three_Action_UpdFalse_PartFollowsAction: three of each; the extension's action calls the part with CurrPage.Update(false).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Three_Action_UpdFalse_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenThree(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;PartUpdated;ActionEnd;HostAGR;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_Three_Action_Quiet_PartFollowsAction: three of each; the extension's action calls the part without CurrPage.Update (control).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_Three_Action_Quiet_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenThree(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoTo3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvoke3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPart3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLines3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines1.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBox3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box1.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadRow3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryClose3L2(var Host: TestPage "TP NSU Cnt 3L2 Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpen2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoTo2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvoke2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPart2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLines2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines1.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBox2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box1.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadRow2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryClose2L3(var Host: TestPage "TP NSU Cnt 2L3 Doc")
    begin
        Host.Close();
    end;

    // Cnt_3L2_Action_Quiet_PartFollowsAction: three of each, two field() entries; the extension's action calls the part without CurrPage.Update (control).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_3L2_Action_Quiet_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt 3L2 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpen3L2(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPart3L2(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLines3L2(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBox3L2(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRow3L2(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoTo3L2(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPart3L2(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLines3L2(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBox3L2(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRow3L2(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvoke3L2(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPart3L2(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLines3L2(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBox3L2(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRow3L2(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryClose3L2(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR1;ExtAGCR2;ExtAGCR3;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cnt_2L3_Action_Quiet_PartFollowsAction: two of each, three field() entries; the extension's action calls the part without CurrPage.Update (control).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the part and the trigger order are as in the Expect lines.
    [Test]
    procedure Cnt_2L3_Action_Quiet_PartFollowsAction()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt 2L3 Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpen2L3(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadPart2L3(Host, PartText);
        SibSee(Observer, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLines2L3(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBox2L3(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRow2L3(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoTo2L3(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPart2L3(Host, PartText);
        SibSee(Observer, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLines2L3(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBox2L3(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRow2L3(Host, PartText);
        SibSee(Observer, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvoke2L3(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadPart2L3(Host, PartText);
        SibSee(Observer, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLines2L3(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBox2L3(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRow2L3(Host, PartText);
        SibSee(Observer, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryClose2L3(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part', ' []');
        Observer.Expect('lines', 'Hello from R1 []');
        Observer.Expect('box', 'Hello from R1 []');
        Observer.Expect('row', '1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;]');
        Observer.Expect('part next', ' []');
        Observer.Expect('lines next', 'Hello from R2 []');
        Observer.Expect('box next', 'Hello from R2 []');
        Observer.Expect('row next', '2 []');
        Observer.Expect('invoke', 'HostAGR;Action;PartSet;ActionEnd;HostAGR;HostAGR;ExtAGCR1;ExtAGCR2;LinkedAGR;LinkedAGR;BoxAGCR;BoxAGCR;');
        Observer.Expect('part invoke', 'Hello from R2 []');
        Observer.Expect('lines invoke', 'Hello from R2 []');
        Observer.Expect('box invoke', 'Hello from R2 []');
        Observer.Expect('row invoke', '2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenBoolD(var Host: TestPage "TP NSU Lnk BoolD")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToBoolD(var Host: TestPage "TP NSU Lnk BoolD"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeBoolD(var Host: TestPage "TP NSU Lnk BoolD")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesBoolD(var Host: TestPage "TP NSU Lnk BoolD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxBoolD(var Host: TestPage "TP NSU Lnk BoolD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseBoolD(var Host: TestPage "TP NSU Lnk BoolD")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenIntS(var Host: TestPage "TP NSU Lnk IntS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToIntS(var Host: TestPage "TP NSU Lnk IntS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeIntS(var Host: TestPage "TP NSU Lnk IntS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesIntS(var Host: TestPage "TP NSU Lnk IntS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxIntS(var Host: TestPage "TP NSU Lnk IntS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseIntS(var Host: TestPage "TP NSU Lnk IntS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToCodeS(var Host: TestPage "TP NSU Lnk CodeS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesCodeS(var Host: TestPage "TP NSU Lnk CodeS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxCodeS(var Host: TestPage "TP NSU Lnk CodeS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenCodeName(var Host: TestPage "TP NSU Lnk CodeName")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToCodeName(var Host: TestPage "TP NSU Lnk CodeName"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeCodeName(var Host: TestPage "TP NSU Lnk CodeName")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesCodeName(var Host: TestPage "TP NSU Lnk CodeName"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxCodeName(var Host: TestPage "TP NSU Lnk CodeName"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseCodeName(var Host: TestPage "TP NSU Lnk CodeName")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenNameCode(var Host: TestPage "TP NSU Lnk NameCode")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToNameCode(var Host: TestPage "TP NSU Lnk NameCode"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeNameCode(var Host: TestPage "TP NSU Lnk NameCode")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesNameCode(var Host: TestPage "TP NSU Lnk NameCode"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxNameCode(var Host: TestPage "TP NSU Lnk NameCode"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseNameCode(var Host: TestPage "TP NSU Lnk NameCode")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenCodeW(var Host: TestPage "TP NSU Lnk CodeW")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToCodeW(var Host: TestPage "TP NSU Lnk CodeW"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeCodeW(var Host: TestPage "TP NSU Lnk CodeW")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesCodeW(var Host: TestPage "TP NSU Lnk CodeW"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxCodeW(var Host: TestPage "TP NSU Lnk CodeW"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseCodeW(var Host: TestPage "TP NSU Lnk CodeW")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryWriteNameCodeW(var Host: TestPage "TP NSU Lnk CodeW")
    begin
        Host.HostName.SetValue('new');
    end;

    [TryFunction]
    local procedure TryWriteCodeCodeW(var Host: TestPage "TP NSU Lnk CodeW")
    begin
        Host.HostCode.SetValue('B');
    end;

    [TryFunction]
    local procedure TryOpenEnumS(var Host: TestPage "TP NSU Lnk EnumS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToEnumS(var Host: TestPage "TP NSU Lnk EnumS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeEnumS(var Host: TestPage "TP NSU Lnk EnumS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesEnumS(var Host: TestPage "TP NSU Lnk EnumS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxEnumS(var Host: TestPage "TP NSU Lnk EnumS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseEnumS(var Host: TestPage "TP NSU Lnk EnumS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenDateS(var Host: TestPage "TP NSU Lnk DateS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToDateS(var Host: TestPage "TP NSU Lnk DateS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeDateS(var Host: TestPage "TP NSU Lnk DateS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesDateS(var Host: TestPage "TP NSU Lnk DateS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxDateS(var Host: TestPage "TP NSU Lnk DateS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseDateS(var Host: TestPage "TP NSU Lnk DateS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenGuidS(var Host: TestPage "TP NSU Lnk GuidS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToGuidS(var Host: TestPage "TP NSU Lnk GuidS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeGuidS(var Host: TestPage "TP NSU Lnk GuidS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesGuidS(var Host: TestPage "TP NSU Lnk GuidS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxGuidS(var Host: TestPage "TP NSU Lnk GuidS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseGuidS(var Host: TestPage "TP NSU Lnk GuidS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenDecS(var Host: TestPage "TP NSU Lnk DecS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToDecS(var Host: TestPage "TP NSU Lnk DecS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeDecS(var Host: TestPage "TP NSU Lnk DecS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesDecS(var Host: TestPage "TP NSU Lnk DecS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxDecS(var Host: TestPage "TP NSU Lnk DecS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseDecS(var Host: TestPage "TP NSU Lnk DecS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenBigS(var Host: TestPage "TP NSU Lnk BigS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToBigS(var Host: TestPage "TP NSU Lnk BigS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeBigS(var Host: TestPage "TP NSU Lnk BigS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesBigS(var Host: TestPage "TP NSU Lnk BigS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxBigS(var Host: TestPage "TP NSU Lnk BigS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseBigS(var Host: TestPage "TP NSU Lnk BigS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenGroup(var Host: TestPage "TP NSU Lnk Group")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToGroup(var Host: TestPage "TP NSU Lnk Group"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeGroup(var Host: TestPage "TP NSU Lnk Group")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesGroup(var Host: TestPage "TP NSU Lnk Group"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxGroup(var Host: TestPage "TP NSU Lnk Group"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseGroup(var Host: TestPage "TP NSU Lnk Group")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenCapt(var Host: TestPage "TP NSU Lnk Capt")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToCapt(var Host: TestPage "TP NSU Lnk Capt"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeCapt(var Host: TestPage "TP NSU Lnk Capt")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesCapt(var Host: TestPage "TP NSU Lnk Capt"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxCapt(var Host: TestPage "TP NSU Lnk Capt"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseCapt(var Host: TestPage "TP NSU Lnk Capt")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNextRowCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.Next();
    end;

    [TryFunction]
    local procedure TryGoToKeyCodeS(var Host: TestPage "TP NSU Lnk CodeS"; EntryNo: Integer)
    begin
        Host.GoToKey(EntryNo);
    end;

    [TryFunction]
    local procedure TryFilterCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.Filter.SetFilter("Entry No.", '1..2');
    end;

    [TryFunction]
    local procedure TryFilterFromCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.Filter.SetFilter("Entry No.", '2..3');
    end;

    [TryFunction]
    local procedure TryReadRowNoCodeS(var Host: TestPage "TP NSU Lnk CodeS"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryMoveLineCodeS(var Host: TestPage "TP NSU Lnk CodeS"; Steps: Integer)
    var
        i: Integer;
    begin
        for i := 1 to Steps do begin
            Host.Lines.Next();
            Host.Box.Next();
        end;
    end;

    [TryFunction]
    local procedure TryKeyLineCodeS(var Host: TestPage "TP NSU Lnk CodeS"; LineNo: Integer)
    begin
        Host.Lines.GoToKey(LineNo);
        Host.Box.GoToKey(LineNo);
    end;

    [TryFunction]
    local procedure TryLastLineCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.Lines.Last();
        Host.Box.Last();
    end;

    [TryFunction]
    local procedure TryNextLineCodeS(var Host: TestPage "TP NSU Lnk CodeS")
    begin
        Host.Lines.Next();
        Host.Box.Next();
    end;

    local procedure SeedHostRows(HostRows: Integer)
    var
        Row: Record "ALT Universal";
        i: Integer;
    begin
        for i := 3 to HostRows do begin
            Row.Init();
            Row."Entry No." := i;
            Row.Insert();
        end;
    end;

    local procedure AddLinkRow(LineNo: Integer; var Link: Record "TP NSU Link Row")
    begin
        Link."Line No." := LineNo;
        Link.Message := 'Child ' + Format(LineNo);
        Link.Insert();
    end;

    [TryFunction]
    local procedure TryOpenTextS(var Host: TestPage "TP NSU Lnk TextS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToTextS(var Host: TestPage "TP NSU Lnk TextS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeTextS(var Host: TestPage "TP NSU Lnk TextS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesTextS(var Host: TestPage "TP NSU Lnk TextS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxTextS(var Host: TestPage "TP NSU Lnk TextS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseTextS(var Host: TestPage "TP NSU Lnk TextS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenOptS(var Host: TestPage "TP NSU Lnk OptS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToOptS(var Host: TestPage "TP NSU Lnk OptS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeOptS(var Host: TestPage "TP NSU Lnk OptS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesOptS(var Host: TestPage "TP NSU Lnk OptS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxOptS(var Host: TestPage "TP NSU Lnk OptS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseOptS(var Host: TestPage "TP NSU Lnk OptS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenCodeD(var Host: TestPage "TP NSU Lnk CodeD")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToCodeD(var Host: TestPage "TP NSU Lnk CodeD"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeCodeD(var Host: TestPage "TP NSU Lnk CodeD")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesCodeD(var Host: TestPage "TP NSU Lnk CodeD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxCodeD(var Host: TestPage "TP NSU Lnk CodeD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseCodeD(var Host: TestPage "TP NSU Lnk CodeD")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenTextD(var Host: TestPage "TP NSU Lnk TextD")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToTextD(var Host: TestPage "TP NSU Lnk TextD"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeTextD(var Host: TestPage "TP NSU Lnk TextD")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesTextD(var Host: TestPage "TP NSU Lnk TextD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxTextD(var Host: TestPage "TP NSU Lnk TextD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseTextD(var Host: TestPage "TP NSU Lnk TextD")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenOptD(var Host: TestPage "TP NSU Lnk OptD")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToOptD(var Host: TestPage "TP NSU Lnk OptD"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeOptD(var Host: TestPage "TP NSU Lnk OptD")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesOptD(var Host: TestPage "TP NSU Lnk OptD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxOptD(var Host: TestPage "TP NSU Lnk OptD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseOptD(var Host: TestPage "TP NSU Lnk OptD")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenIntSTextD(var Host: TestPage "TP NSU Lnk IntSTextD")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToIntSTextD(var Host: TestPage "TP NSU Lnk IntSTextD"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeIntSTextD(var Host: TestPage "TP NSU Lnk IntSTextD")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesIntSTextD(var Host: TestPage "TP NSU Lnk IntSTextD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxIntSTextD(var Host: TestPage "TP NSU Lnk IntSTextD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseIntSTextD(var Host: TestPage "TP NSU Lnk IntSTextD")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenIntDTextS(var Host: TestPage "TP NSU Lnk IntDTextS")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToIntDTextS(var Host: TestPage "TP NSU Lnk IntDTextS"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeIntDTextS(var Host: TestPage "TP NSU Lnk IntDTextS")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesIntDTextS(var Host: TestPage "TP NSU Lnk IntDTextS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxIntDTextS(var Host: TestPage "TP NSU Lnk IntDTextS"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseIntDTextS(var Host: TestPage "TP NSU Lnk IntDTextS")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenThreeD(var Host: TestPage "TP NSU Lnk ThreeD")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToThreeD(var Host: TestPage "TP NSU Lnk ThreeD"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeThreeD(var Host: TestPage "TP NSU Lnk ThreeD")
    begin
        Host.LnkAction.Invoke();
    end;

    [TryFunction]
    local procedure TryReadLinesThreeD(var Host: TestPage "TP NSU Lnk ThreeD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxThreeD(var Host: TestPage "TP NSU Lnk ThreeD"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.LinkMessage.Value();
    end;

    [TryFunction]
    local procedure TryCloseThreeD(var Host: TestPage "TP NSU Lnk ThreeD")
    begin
        Host.Close();
    end;

    // Lnk_BoolD_Action_Quiet: one Boolean entry whose value differs. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_BoolD_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk BoolD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Boolean Field" := false;
        Row.Modify();
        Row.Get(2);
        Row."Boolean Field" := true;
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Boolean Field" := false;
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Boolean Field" := true;
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenBoolD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesBoolD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBoolD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToBoolD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesBoolD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBoolD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeBoolD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesBoolD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBoolD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseBoolD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_BoolS_Action_Quiet: one Boolean entry with the same value. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_BoolS_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk BoolD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Boolean Field" := false;
        Row.Modify();
        Row.Get(2);
        Row."Boolean Field" := false;
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Boolean Field" := false;
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenBoolD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesBoolD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBoolD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToBoolD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesBoolD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBoolD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeBoolD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesBoolD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBoolD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseBoolD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_IntS_Action_Quiet: one Integer entry with the same value. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_IntS_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk IntS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Integer Field" := 7;
        Row.Modify();
        Row.Get(2);
        Row."Integer Field" := 7;
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Integer Field" := 7;
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenIntS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesIntS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToIntS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesIntS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeIntS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesIntS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseIntS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeS_Action_Quiet: one Code entry with the same value. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeS_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_TextS_Action_Quiet: one Text entry with the same value. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_TextS_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk TextS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Name Field" := 'N';
        Row.Modify();
        Row.Get(2);
        Row."Name Field" := 'N';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Name Field" := 'N';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenTextS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesTextS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTextS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTextS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTextS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTextS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTextS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesTextS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTextS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTextS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_OptS_Action_Quiet: one Option entry with the same value. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_OptS_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk OptS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Option Field" := 1;
        Row.Modify();
        Row.Get(2);
        Row."Option Field" := 1;
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Option Field" := 1;
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenOptS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesOptS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToOptS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesOptS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeOptS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesOptS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseOptS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeD_Action_Quiet: one Code entry whose value differs. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeD_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'B';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Code Field" := 'B';
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenCodeD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_TextD_Action_Quiet: one Text entry whose value differs. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_TextD_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk TextD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Name Field" := 'N';
        Row.Modify();
        Row.Get(2);
        Row."Name Field" := 'M';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Name Field" := 'N';
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Name Field" := 'M';
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenTextD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesTextD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTextD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTextD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTextD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTextD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTextD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesTextD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTextD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTextD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_OptD_Action_Quiet: one Option entry whose value differs. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_OptD_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk OptD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Option Field" := 1;
        Row.Modify();
        Row.Get(2);
        Row."Option Field" := 2;
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Option Field" := 1;
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Option Field" := 2;
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenOptD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesOptD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToOptD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesOptD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeOptD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesOptD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseOptD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_IntSTextD_Action_Quiet: an Integer entry with the same value and a Text entry that differs. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_IntSTextD_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk IntSTextD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Integer Field" := 7;
        Row."Name Field" := 'N';
        Row.Modify();
        Row.Get(2);
        Row."Integer Field" := 7;
        Row."Name Field" := 'M';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Integer Field" := 7;
        Link."Name Field" := 'N';
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Integer Field" := 7;
        Link."Name Field" := 'M';
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenIntSTextD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesIntSTextD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntSTextD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToIntSTextD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesIntSTextD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntSTextD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeIntSTextD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesIntSTextD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntSTextD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseIntSTextD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_IntDTextS_Action_Quiet: an Integer entry that differs and a Text entry with the same value. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_IntDTextS_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk IntDTextS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Integer Field" := 7;
        Row."Name Field" := 'N';
        Row.Modify();
        Row.Get(2);
        Row."Integer Field" := 8;
        Row."Name Field" := 'N';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Integer Field" := 7;
        Link."Name Field" := 'N';
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Integer Field" := 8;
        Link."Name Field" := 'N';
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenIntDTextS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesIntDTextS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntDTextS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToIntDTextS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesIntDTextS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntDTextS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeIntDTextS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesIntDTextS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntDTextS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseIntDTextS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_ThreeD_Action_Quiet: Integer, Text and Boolean entries that all differ. OpenEdit, GoToRecord(row 2), the action.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_ThreeD_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk ThreeD";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Integer Field" := 7;
        Row."Name Field" := 'N';
        Row."Boolean Field" := false;
        Row.Modify();
        Row.Get(2);
        Row."Integer Field" := 8;
        Row."Name Field" := 'M';
        Row."Boolean Field" := true;
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Integer Field" := 7;
        Link."Name Field" := 'N';
        Link."Boolean Field" := false;
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Integer Field" := 8;
        Link."Name Field" := 'M';
        Link."Boolean Field" := true;
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenThreeD(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesThreeD(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThreeD(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThreeD(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThreeD(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThreeD(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThreeD(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesThreeD(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThreeD(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThreeD(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeName_Action_Quiet: a Code part field linked to a Text host field, the same value on both rows.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeName_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeName";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Name Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Name Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenCodeName(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeName(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeName(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeName(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeName(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeName(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeName(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeName(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeName(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeName(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeNameCase_Action_Quiet: a Code part field linked to a Text host field, the host values differ in case only.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeNameCase_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeName";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Name Field" := 'a';
        Row.Modify();
        Row.Get(2);
        Row."Name Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenCodeName(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeName(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeName(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeName(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeName(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeName(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeName(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeName(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeName(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeName(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_NameCode_Action_Quiet: a Text part field linked to a Code host field, the same value on both rows.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_NameCode_Action_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk NameCode";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Name Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenNameCode(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesNameCode(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxNameCode(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToNameCode(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesNameCode(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxNameCode(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeNameCode(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesNameCode(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxNameCode(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseNameCode(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeS_Back_Quiet: one Code entry with the same value; GoToRecord(row 2), then GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeS_Back_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines between', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'back', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('lines between', 'Child 1 []');
        Observer.Expect('back', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeS_SameRow_Quiet: one Code entry with the same value; GoToRecord onto the row already shown.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeS_SameRow_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeS(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeS(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeS_WroteOther_Quiet: one Code entry with the same value; SetValue on a host field outside the link, then GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeS_WroteOther_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeW";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Ok := TryOpenCodeW(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeW(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeW(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryWriteNameCodeW(Host);
        SibSee(Observer, 'write', Ok, Log.Take());
        Row.Get(2);
        Ok := TryGoToCodeW(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeW(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeW(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeW(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeW(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeW(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeW(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('write', '');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 1 []');
        Observer.Expect('box invoke', 'Child 1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_CodeS_WroteLink_Quiet: the host rows hold 'A' and 'B'; SetValue('B') on the link field of row 1, then GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_CodeS_WroteLink_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeW";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'B';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Line No." := 1;
        Link."Code Field" := 'A';
        Link.Message := 'Child 1';
        Link.Insert();
        Link.Init();
        Link."Line No." := 2;
        Link."Code Field" := 'B';
        Link.Message := 'Child 2';
        Link.Insert();
        Ok := TryOpenCodeW(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeW(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeW(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryWriteCodeCodeW(Host);
        SibSee(Observer, 'write', Ok, Log.Take());
        Row.Get(2);
        Ok := TryGoToCodeW(Host, Row, Found);
        SibSee(Observer, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeW(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeW(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeCodeW(Host);
        SibSee(Observer, 'invoke', Ok, Log.Take());
        Ok := TryReadLinesCodeW(Host, PartText);
        SibSee(Observer, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeW(Host, PartText);
        SibSee(Observer, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseCodeW(Host);
        SibSee(Observer, 'close', Ok, Log.Take());
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('write', 'LinkedAGR;BoxAGCR;');
        Observer.Expect('next', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines next', 'Child 2 []');
        Observer.Expect('box next', 'Child 2 []');
        Observer.Expect('invoke', 'HostAGR;Action;HostAGR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines invoke', 'Child 2 []');
        Observer.Expect('box invoke', 'Child 2 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lnk_Walk1To3_Quiet: three host rows with the same Code value; GoToRecord(row 3).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Walk1To3_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(3);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Walk2To3_Quiet: three such rows; GoToRecord(row 2), then row 3.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Walk2To3_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(3);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box2', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Expect('goto2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines2', 'Child 1 []');
        Observer.Expect('box2', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Walk3To2_Quiet: three such rows; GoToRecord(row 3), then row 2.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Walk3To2_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(3);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto2', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines2', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box2', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Expect('goto2', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines2', 'Child 1 []');
        Observer.Expect('box2', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Walk1To10_Quiet: ten host rows with the same Code value; GoToRecord(row 10).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Walk1To10_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(10);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(10);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_WalkOtherBetween_Quiet: host rows 'A', 'B', 'A'; GoToRecord(row 3).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_WalkOtherBetween_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.Get(1);
        Row."Code Field" := 'A';
        Row.Modify();
        Row.Get(2);
        Row."Code Field" := 'B';
        Row.Modify();
        Row.Get(3);
        Row."Code Field" := 'A';
        Row.Modify();
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Link.Init();
        Link."Code Field" := 'B';
        AddLinkRow(2, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(3);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_TwoLines_Quiet: each linked part has two rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_TwoLines_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(2, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_TenLines_Quiet: each linked part has ten rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_TenLines_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(2, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(3, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(4, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(5, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(6, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(7, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(8, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(9, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(10, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Lines21_Quiet: each linked part has 21 rows; GoToRecord(row 2), then Last on both parts.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines21_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryLastLineCodeS(Host);
        SibSee(Observer, 'last', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines last', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box last', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Expect('last', 'LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines last', 'Child 21 []');
        Observer.Expect('box last', 'Child 21 []');
        Observer.Verify();
    end;

    // Lnk_Lines50_Quiet: each linked part has 50 rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines50_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Lines50Wrote_Quiet: 50 rows each; after the reads the test changes row 1 and adds row 51, then GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines50Wrote_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Link.Get(1);
        Link.Message := 'Changed';
        Link.Modify();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(51, Link);
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Lines21At2_Quiet: each linked part has 21 rows and stands on row 2; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines21At2_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryMoveLineCodeS(Host, 1);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 2');
        Observer.Expect('box', 'Child 2');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 2 []');
        Observer.Expect('box1', 'Child 2 []');
        Observer.Verify();
    end;

    // Lnk_Lines21At20_Quiet: each linked part has 21 rows and stands on row 20; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines21At20_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryMoveLineCodeS(Host, 19);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 20');
        Observer.Expect('box', 'Child 20');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 20 []');
        Observer.Expect('box1', 'Child 20 []');
        Observer.Verify();
    end;

    // Lnk_Lines50At2_Quiet: each linked part has 50 rows and stands on row 2; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines50At2_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryMoveLineCodeS(Host, 1);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 2');
        Observer.Expect('box', 'Child 2');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 2 []');
        Observer.Expect('box1', 'Child 2 []');
        Observer.Verify();
    end;

    // Lnk_Lines50At25_Quiet: each linked part has 50 rows and stands on row 25; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines50At25_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryMoveLineCodeS(Host, 24);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 25');
        Observer.Expect('box', 'Child 25');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 25 []');
        Observer.Expect('box1', 'Child 25 []');
        Observer.Verify();
    end;

    // Lnk_Lines21Last_Quiet: each linked part has 21 rows and did Last; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines21Last_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryLastLineCodeS(Host);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 21');
        Observer.Expect('box', 'Child 21');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 21 []');
        Observer.Expect('box1', 'Child 21 []');
        Observer.Verify();
    end;

    // Lnk_Lines50Last_Quiet: each linked part has 50 rows and did Last; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines50Last_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryLastLineCodeS(Host);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 50');
        Observer.Expect('box', 'Child 50');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 50 []');
        Observer.Expect('box1', 'Child 50 []');
        Observer.Verify();
    end;

    // Lnk_Lines50Key45_Quiet: each linked part has 50 rows and did GoToKey(45); GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Lines50Key45_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        Ok := TryKeyLineCodeS(Host, 45);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText);
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText);
        Log.Take();
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('lines', 'Child 45');
        Observer.Expect('box', 'Child 45');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 45 []');
        Observer.Expect('box1', 'Child 45 []');
        Observer.Verify();
    end;

    // Lnk_SecondLine_Quiet: two part rows, both parts moved to their second row; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_SecondLine_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(2, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextLineCodeS(Host);
        SibSee(Observer, 'part next', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box part next', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('part next', 'BoxAGCR;');
        Observer.Expect('lines part next', 'Child 2 []');
        Observer.Expect('box part next', 'Child 2 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 2 []');
        Observer.Expect('box1', 'Child 2 []');
        Observer.Verify();
    end;

    // Lnk_NextThenGoTo_Quiet: three host rows; Next, then GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_NextThenGoTo_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextRowCodeS(Host);
        SibSee(Observer, 'next', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('next', 'HostAGR;ExtAGCR;');
        Observer.Expect('lines next', 'Child 1 []');
        Observer.Expect('box next', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_GoToKeyThenGoTo_Quiet: three host rows; GoToKey(2), then GoToRecord(row 1).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_GoToKeyThenGoTo_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryGoToKeyCodeS(Host, 2);
        SibSee(Observer, 'gotokey', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines gotokey', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box gotokey', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(1);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('gotokey', 'HostAGR;ExtAGCR;HostAGR;ExtAGCR;');
        Observer.Expect('lines gotokey', 'Child 1 []');
        Observer.Expect('box gotokey', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Filtered_Quiet: three host rows, the test filters the host to rows 1 and 2; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Filtered_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryFilterCodeS(Host);
        SibSee(Observer, 'filter', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines filter', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box filter', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCodeS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('filter', 'HostAGR;ExtAGCR;');
        Observer.Expect('lines filter', 'Child 1 []');
        Observer.Expect('box filter', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Next2_Quiet: three host rows, 2 part rows, both parts on row 1; Next on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Next2_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextRowCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Next21_Quiet: three host rows, 21 part rows, both parts on row 1; Next on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Next21_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextRowCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Next50_Quiet: three host rows, 50 part rows, both parts on row 1; Next on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Next50_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextRowCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Next50At25_Quiet: three host rows, 50 part rows, both parts on row 25; Next on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Next50At25_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryMoveLineCodeS(Host, 24);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryNextRowCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 25 []');
        Observer.Expect('box', 'Child 25 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 25 []');
        Observer.Expect('box move', 'Child 25 []');
        Observer.Verify();
    end;

    // Lnk_Key2_Quiet: three host rows, 2 part rows, both parts on row 1; GoToKey(2) on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Key2_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryGoToKeyCodeS(Host, 2);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Key21_Quiet: three host rows, 21 part rows, both parts on row 1; GoToKey(2) on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Key21_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryGoToKeyCodeS(Host, 2);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Key50_Quiet: three host rows, 50 part rows, both parts on row 1; GoToKey(2) on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Key50_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryGoToKeyCodeS(Host, 2);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Key50At25_Quiet: three host rows, 50 part rows, both parts on row 25; GoToKey(2) on the host.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Key50At25_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryMoveLineCodeS(Host, 24);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryGoToKeyCodeS(Host, 2);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 25 []');
        Observer.Expect('box', 'Child 25 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 25 []');
        Observer.Expect('box move', 'Child 25 []');
        Observer.Verify();
    end;

    // Lnk_Filter2_Quiet: three host rows, 2 part rows, both parts on row 1; the test filters the host to rows 2 and 3.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Filter2_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryFilterFromCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Filter21_Quiet: three host rows, 21 part rows, both parts on row 1; the test filters the host to rows 2 and 3.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Filter21_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 21 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryFilterFromCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Filter50_Quiet: three host rows, 50 part rows, both parts on row 1; the test filters the host to rows 2 and 3.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Filter50_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryFilterFromCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 1 []');
        Observer.Expect('box move', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Filter50At25_Quiet: three host rows, 50 part rows, both parts on row 25; the test filters the host to rows 2 and 3.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Filter50At25_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk CodeS";
        PartText: Text;
        Ok: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 50 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Ok := TryOpenCodeS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryMoveLineCodeS(Host, 24);
        Log.Take();
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryFilterFromCodeS(Host);
        SibSee(Observer, 'move', Ok, Log.Take());
        Ok := TryReadRowNoCodeS(Host, PartText);
        SibSee(Observer, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCodeS(Host, PartText);
        SibSee(Observer, 'lines move', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCodeS(Host, PartText);
        SibSee(Observer, 'box move', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 25 []');
        Observer.Expect('box', 'Child 25 []');
        Observer.Expect('move', 'HostAGR;ExtAGCR;');
        Observer.Expect('row', '2 []');
        Observer.Expect('lines move', 'Child 25 []');
        Observer.Expect('box move', 'Child 25 []');
        Observer.Verify();
    end;

    // Lnk_IntZero_Quiet: one entry holding the Integer value 0 on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_IntZero_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk IntS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Integer Field" := 0;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Integer Field" := 0;
        AddLinkRow(1, Link);
        Ok := TryOpenIntS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesIntS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToIntS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesIntS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxIntS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_OptZero_Quiet: one entry holding the Option ordinal 0 on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_OptZero_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk OptS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Option Field" := 0;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Option Field" := 0;
        AddLinkRow(1, Link);
        Ok := TryOpenOptS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesOptS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToOptS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesOptS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxOptS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_EnumS_Quiet: one entry holding an Enum value on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_EnumS_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk EnumS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Status Field" := Enum::"ALT Status"::Active;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Status Field" := Enum::"ALT Status"::Active;
        AddLinkRow(1, Link);
        Ok := TryOpenEnumS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesEnumS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxEnumS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToEnumS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesEnumS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxEnumS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_DateS_Quiet: one entry holding a Date on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_DateS_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk DateS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Date Field" := DMY2Date(1, 2, 2026);
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Date Field" := DMY2Date(1, 2, 2026);
        AddLinkRow(1, Link);
        Ok := TryOpenDateS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesDateS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxDateS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToDateS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesDateS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxDateS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_GuidS_Quiet: one entry holding a Guid on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_GuidS_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk GuidS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Guid Field" := '{11111111-2222-3333-4444-555555555555}';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Guid Field" := '{11111111-2222-3333-4444-555555555555}';
        AddLinkRow(1, Link);
        Ok := TryOpenGuidS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesGuidS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxGuidS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToGuidS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesGuidS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxGuidS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_DecS_Quiet: one entry holding a Decimal on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_DecS_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk DecS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Decimal Field" := 1.5;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Decimal Field" := 1.5;
        AddLinkRow(1, Link);
        Ok := TryOpenDecS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesDecS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxDecS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToDecS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesDecS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxDecS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_BigS_Quiet: one entry holding a BigInteger on both rows; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_BigS_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk BigS";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."BigInteger Field" := 7;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."BigInteger Field" := 7;
        AddLinkRow(1, Link);
        Ok := TryOpenBigS(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesBigS(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBigS(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToBigS(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesBigS(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxBigS(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Group_Quiet: the subform stands in a group; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Group_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk Group";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenGroup(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesGroup(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxGroup(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToGroup(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesGroup(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxGroup(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // Lnk_Capt_Quiet: the subform control has a Caption; GoToRecord(row 2).
    // CLAIM: on BC 27.5, 28.5 and 29.0 the parts and the trigger order are as in the Expect lines.
    [Test]
    procedure Lnk_Capt_Quiet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Host: TestPage "TP NSU Lnk Capt";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize();
        SeedRows();
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        Link.Init();
        Link."Code Field" := 'A';
        AddLinkRow(1, Link);
        Ok := TryOpenCapt(Host);
        SibSee(Observer, 'open', Ok, Log.Take());
        Ok := TryReadLinesCapt(Host, PartText);
        SibSee(Observer, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCapt(Host, PartText);
        SibSee(Observer, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToCapt(Host, Row, Found);
        SibSee(Observer, 'goto1', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadLinesCapt(Host, PartText);
        SibSee(Observer, 'lines1', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxCapt(Host, PartText);
        SibSee(Observer, 'box1', Ok, PartText + ' [' + Log.Take() + ']');
        Observer.Expect('open', 'HostOpen;HostAGR;ExtAGCR;LinkedAGR;BoxAGCR;');
        Observer.Expect('lines', 'Child 1 []');
        Observer.Expect('box', 'Child 1 []');
        Observer.Expect('goto1', 'Yes [HostAGR;ExtAGCR;HostAGR;ExtAGCR;]');
        Observer.Expect('lines1', 'Child 1 []');
        Observer.Expect('box1', 'Child 1 []');
        Observer.Verify();
    end;

    // ---- al-runner issue 12885: cells Hop_* and Lay_*, see the header.

    // Hop_Key3_Quiet: 3 host rows with one link value; GoToKey(3) from row 1, one row passed.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2, 3 and no linked part trigger.
    [Test]
    procedure Hop_Key3_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(3);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;H3;X3;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('3 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Key4_Quiet: 4 host rows with one link value; GoToKey(4), two rows passed.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2, 3, 4 and no linked part trigger.
    [Test]
    procedure Hop_Key4_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(4);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(4);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;H3;X3;H4;X4;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('4 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Key25_Quiet: 30 host rows with one link value; GoToKey(25), 23 rows passed.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for every host row from 1 to 25 and no linked part trigger.
    [Test]
    procedure Hop_Key25_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(30);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(25);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;H3;X3;H4;X4;H5;X5;H6;X6;H7;X7;H8;X8;H9;X9;H10;X10;H11;X11;H12;X12;H13;X13;H14;X14;H15;X15;H16;X16;H17;X17;H18;X18;H19;X19;H20;X20;H21;X21;H22;X22;H23;X23;H24;X24;H25;X25;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('25 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Filter3_Quiet: 3 host rows with one link value; the test filters the key to '3..'.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 3 and no linked part trigger.
    [Test]
    procedure Hop_Filter3_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '3..');
        Assert.AreEqual('H3;X3;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('3 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Filter4_Quiet: 4 host rows with one link value; the test filters the key to '4..'.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 4 and no linked part trigger.
    [Test]
    procedure Hop_Filter4_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(4);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '4..');
        Assert.AreEqual('H4;X4;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('4 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Filter25_Quiet: 30 host rows with one link value; the test filters the key to '25..'.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 25 and no linked part trigger.
    [Test]
    procedure Hop_Filter25_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(30);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '25..');
        Assert.AreEqual('H25;X25;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('25 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Key3Other_Quiet: three host rows, the link value 'A', 'B', 'A'; GoToKey(3) passes the 'B' row.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2, 3 and the part triggers SubAGR3, BoxAGCR3, SubAGR2, SubAGR1, BoxAGCR2.
    [Test]
    procedure Hop_Key3Other_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            if Row."Entry No." = 2 then
                Row."Code Field" := 'B'
            else
                Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 3 do begin
            Link.Init();
            if LineNo = 3 then
                Link."Code Field" := 'B'
            else
                Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(3);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;SubAGR3;BoxAGCR3;H3;X3;SubAGR2;SubAGR1;BoxAGCR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('3 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Hop_Filter3Other_Quiet: three host rows, the link value 'A', 'B', 'A'; the test filters the key to '3..'.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 3 and no linked part trigger.
    [Test]
    procedure Hop_Filter3Other_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            if Row."Entry No." = 2 then
                Row."Code Field" := 'B'
            else
                Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 3 do begin
            Link.Init();
            if LineNo = 3 then
                Link."Code Field" := 'B'
            else
                Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '3..');
        Assert.AreEqual('H3;X3;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('3 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Both_Next_Quiet: a subform and a FactBox, both Code over Code; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Both_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Both_Key2_Quiet: a subform and a FactBox, both Code over Code; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_Both_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Both_Filter2_Quiet: a subform and a FactBox, both Code over Code; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Both_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Both Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_SubOnly_Next_Quiet: the subform only; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_SubOnly_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay SubOnly Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
    end;

    // Lay_SubOnly_Key2_Quiet: the subform only; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_SubOnly_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay SubOnly Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
    end;

    // Lay_SubOnly_Filter2_Quiet: the subform only; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_SubOnly_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay SubOnly Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
    end;

    // Lay_BoxOnly_Next_Quiet: the FactBox only; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_BoxOnly_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay BoxOnly Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_BoxOnly_Key2_Quiet: the FactBox only; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_BoxOnly_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay BoxOnly Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_BoxOnly_Filter2_Quiet: the FactBox only; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_BoxOnly_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay BoxOnly Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Three_Next_Quiet: a subform and two FactBoxes; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Three_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Three Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;Box2AGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.Box2.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box2');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.Box2.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box2 after');
    end;

    // Lay_Three_Key2_Quiet: a subform and two FactBoxes; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_Three_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Three Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;Box2AGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.Box2.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box2');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.Box2.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box2 after');
    end;

    // Lay_Three_Filter2_Quiet: a subform and two FactBoxes; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Three_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Three Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;Box2AGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.Box2.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box2');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.Box2.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box2 after');
    end;

    // Lay_Capt_Next_Quiet: a subform with a Caption and a FactBox; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Capt_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Capt Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Capt_Key2_Quiet: a subform with a Caption and a FactBox; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_Capt_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Capt Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Capt_Filter2_Quiet: a subform with a Caption and a FactBox; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Capt_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Capt Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Group_Next_Quiet: a subform in a plain group and a FactBox; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Group_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Group Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Group_Key2_Quiet: a subform in a plain group and a FactBox; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_Group_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Group Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_Group_Filter2_Quiet: a subform in a plain group and a FactBox; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_Group_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay Group Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_IntSib_Next_Quiet: a subform, a FactBox and a second FactBox linked Integer over Integer, the value the same on every host row; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_IntSib_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay IntSib Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row."Integer Field" := 7;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := 7;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;IntAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.IntBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'IntBox');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.IntBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'IntBox after');
    end;

    // Lay_IntSib_Key2_Quiet: a subform, a FactBox and a second FactBox linked Integer over Integer, the value the same on every host row; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and no linked part trigger.
    [Test]
    procedure Lay_IntSib_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay IntSib Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row."Integer Field" := 7;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := 7;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;IntAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.IntBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'IntBox');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.IntBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'IntBox after');
    end;

    // Lay_IntSib_Filter2_Quiet: a subform, a FactBox and a second FactBox linked Integer over Integer, the value the same on every host row; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and no linked part trigger.
    [Test]
    procedure Lay_IntSib_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay IntSib Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row."Integer Field" := 7;
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := 7;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;IntAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.IntBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'IntBox');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.IntBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'IntBox after');
    end;

    // Lay_KeyBox_Next_Quiet: a subform, a FactBox and a second FactBox linked on the host primary key; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and the part triggers PkAGCR2.
    [Test]
    procedure Lay_KeyBox_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay KeyBox Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := LineNo;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;PkAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.PkBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'PkBox');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;PkAGCR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.PkBox.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'PkBox after');
    end;

    // Lay_KeyBox_Key2_Quiet: a subform, a FactBox and a second FactBox linked on the host primary key; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and the part triggers PkAGCR2.
    [Test]
    procedure Lay_KeyBox_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay KeyBox Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := LineNo;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;PkAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.PkBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'PkBox');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;PkAGCR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.PkBox.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'PkBox after');
    end;

    // Lay_KeyBox_Filter2_Quiet: a subform, a FactBox and a second FactBox linked on the host primary key; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and the part triggers PkAGCR2.
    [Test]
    procedure Lay_KeyBox_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay KeyBox Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := LineNo;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;SubAGR1;SubAGR2;SubAGR1;BoxAGCR1;PkAGCR1;', Log.Take(), 'open');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Value := Host.PkBox.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'PkBox');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;PkAGCR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.Lines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Lines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
        Value := Host.PkBox.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'PkBox after');
    end;

    // Lay_KeySub_Next_Quiet: a subform linked on the host primary key and a FactBox linked Code over Code; Next from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and the part triggers PkSubAGR2.
    [Test]
    procedure Lay_KeySub_Next_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay KeySub Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := LineNo;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;PkSubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.PkLines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'PkLines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.Next();
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H2;X2;PkSubAGR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.PkLines.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'PkLines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_KeySub_Key2_Quiet: a subform linked on the host primary key and a FactBox linked Code over Code; GoToKey(2) from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host rows 1, 2 and the part triggers PkSubAGR2.
    [Test]
    procedure Lay_KeySub_Key2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay KeySub Doc";
        Value: Text;
        Found: Boolean;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := LineNo;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;PkSubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.PkLines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'PkLines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Found := Host.GoToKey(2);
        Assert.IsTrue(Found, 'move');
        Assert.AreEqual('H1;X1;H2;X2;PkSubAGR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.PkLines.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'PkLines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;

    // Lay_KeySub_Filter2_Quiet: a subform linked on the host primary key and a FactBox linked Code over Code; the test filters the key to '2..' from row 1.
    // CLAIM: on BC 27.5, 28.5 and 29.0 the move runs the host triggers for host row 2 and the part triggers PkSubAGR2.
    [Test]
    procedure Lay_KeySub_Filter2_Quiet()
    var
        Row: Record "ALT Universal";
        Link: Record "TP NSU Link Row";
        Assert: Codeunit Assert;
        Host: TestPage "TP NSU Lay KeySub Doc";
        Value: Text;
        LineNo: Integer;
    begin
        Initialize();
        SeedRows();
        SeedHostRows(3);
        Row.FindSet();
        repeat
            Row."Code Field" := 'A';
            Row.Modify();
        until Row.Next() = 0;
        Link.DeleteAll();
        for LineNo := 1 to 2 do begin
            Link.Init();
            Link."Code Field" := 'A';
            Link."Integer Field" := LineNo;
            AddLinkRow(LineNo, Link);
        end;
        Host.OpenEdit();
        Assert.AreEqual('HostOpen;H1;X1;PkSubAGR1;BoxAGCR1;', Log.Take(), 'open');
        Value := Host.PkLines.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'PkLines');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box');
        Host.Filter.SetFilter("Entry No.", '2..');
        Assert.AreEqual('H2;X2;PkSubAGR2;', Log.Take(), 'move');
        Value := Host.RowNo.Value();
        Assert.AreEqual('2 []', Value + ' [' + Log.Take() + ']', 'row');
        Value := Host.PkLines.LinkMessage.Value();
        Assert.AreEqual('Child 2 []', Value + ' [' + Log.Take() + ']', 'PkLines after');
        Value := Host.Box.LinkMessage.Value();
        Assert.AreEqual('Child 1 []', Value + ' [' + Log.Take() + ']', 'Box after');
    end;
}
