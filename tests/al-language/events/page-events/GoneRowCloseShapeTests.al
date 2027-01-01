// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowCloseShapesFixtures.al (table 90570, log 90570, subscribers 90571, pages 90580-90584)
// Probe: every expected line was recorded on a BC 28.5 service tier with a standalone app (al-runner issue 12725).
// local object: the test codeunit and the fixtures in GoneRowCloseShapesFixtures.al.
// Facts: a card or document page closes because an action on it deleted the page's row.
//   A subscriber of OnQueryClosePageEvent or OnClosePageEvent raises an error. Five ways to raise it: Get of the deleted
//   row, Modify after setting the deleted row's number, FieldError, a division by zero, Error(ErrorInfo).
//   - OnClosePageEvent: "One or more errors occurred while closing the page." (TestWrapped) with the error text on the next
//     line, with or without a MessageHandler.
//   - OnQueryClosePageEvent, no MessageHandler: the text is shown as a Message, so the call fails with MissingUIHandler
//     (TestWrapped:MissingUIHandler when no row is left) and the page closes.
//   - OnQueryClosePageEvent, with a MessageHandler: the page stays open, and the next Close() raises the error with its own
//     error code. After the failed Modify with no row left, that second close shows the deleted row's number.
//   A subscriber shows UI (Message, StrMenu, Confirm, Page.RunModal, Page.Run).
//   - No handler: "Unhandled UI: ..." (TestWrapped), after the close wrapper text in OnClosePageEvent.
//   - With its handler: the subscriber goes on and the page closes.
//   - A MessageHandler that raises: its error, TestWrapped:Dialog from OnQueryClosePageEvent.
//   A second action on the page after the close did not finish (a veto, or a raise in a place that keeps it open).
//   - A vetoed or a handled failed close keeps the page open: the action runs, the next Close() closes or fails again.
//   - An unhandled raise in OnQueryClosePage, or a raise in OnClosePage, closes the page: the action finds no open page.
// Each cell runs one page from a fresh set of rows and compares one line of everything that ran: 'T.' = page trigger,
//   'E.' = event subscriber; 'ok'/'raised' and 'err=' follow each TestPage step or RunModal. Cell names: E = OpenEdit,
//   M = RunModal, DocE/DocM = a Document page; 2/1 = rows before the delete; q/c = OnQueryClosePageEvent /
//   OnClosePageEvent; tq/tc = the page's own OnQueryClosePage / OnClosePage; _h, tqh, tch = with a MessageHandler.
// Manually bound subscribers (cells Bnd*): a bound instance receives the close events; a subscriber unbound before the
//   delete or by the deleting action receives none. A binding held by a global of the test codeunit lives across tests.
// Not measured: BC 27.5 and 29.0; the page's own triggers raising the five kinds or showing UI; a page with a part.
// BC versions: 27 to 29 (CI matrix)

codeunit 90573 "LT GRE Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT GRE Log";
        Manual: Codeunit "LT GRE Manual";
        SecondStep: Integer;

    // ----- OnClosePageEvent raises -----

    [Test]
    procedure CloseEventErrorOpenEdit()
    begin
        Closed('E2c_get', 'E', 103, 2, 'get');
        Closed('E1c_get', 'E', 104, 1, 'get');
        Closed('E2c_mod', 'E', 119, 2, 'mod');
        Closed('E1c_mod', 'E', 120, 1, 'mod');
        Closed('E2c_fe', 'E', 135, 2, 'fe');
        Closed('E1c_fe', 'E', 136, 1, 'fe');
        Closed('E2c_div', 'E', 151, 2, 'div');
        Closed('E1c_div', 'E', 152, 1, 'div');
        Closed('E2c_info', 'E', 167, 2, 'info');
        Closed('E1c_info', 'E', 168, 1, 'info');
        Closed('DocE2c_div', 'D', 184, 2, 'div');
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure CloseEventErrorOpenEditWithMessageHandler()
    begin
        UseMessageHandler();
        Closed('E2c_get_h', 'E', 111, 2, 'get');
        Closed('E1c_get_h', 'E', 112, 1, 'get');
        Closed('E2c_mod_h', 'E', 127, 2, 'mod');
        Closed('E1c_mod_h', 'E', 128, 1, 'mod');
        Closed('E2c_fe_h', 'E', 143, 2, 'fe');
        Closed('E1c_fe_h', 'E', 144, 1, 'fe');
        Closed('E2c_div_h', 'E', 159, 2, 'div');
        Closed('E1c_div_h', 'E', 160, 1, 'div');
        Closed('E2c_info_h', 'E', 175, 2, 'info');
        Closed('E1c_info_h', 'E', 176, 1, 'info');
        Closed('DocE2c_get_h', 'D', 182, 2, 'get');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure CloseEventErrorRunModal()
    begin
        Closed('M2c_get', 'M', 107, 2, 'get');
        Closed('M1c_get', 'M', 108, 1, 'get');
        Closed('M2c_mod', 'M', 123, 2, 'mod');
        Closed('M1c_mod', 'M', 124, 1, 'mod');
        Closed('M2c_fe', 'M', 139, 2, 'fe');
        Closed('M1c_fe', 'M', 140, 1, 'fe');
        Closed('M2c_div', 'M', 155, 2, 'div');
        Closed('M1c_div', 'M', 156, 1, 'div');
        Closed('M2c_info', 'M', 171, 2, 'info');
        Closed('M1c_info', 'M', 172, 1, 'info');
    end;

    [Test]
    [HandlerFunctions('HC,Msg')]
    procedure CloseEventErrorRunModalWithMessageHandler()
    begin
        UseMessageHandler();
        Closed('M2c_get_h', 'M', 115, 2, 'get');
        Closed('M1c_get_h', 'M', 116, 1, 'get');
        Closed('M2c_mod_h', 'M', 131, 2, 'mod');
        Closed('M1c_mod_h', 'M', 132, 1, 'mod');
        Closed('M2c_fe_h', 'M', 147, 2, 'fe');
        Closed('M1c_fe_h', 'M', 148, 1, 'fe');
        Closed('M2c_div_h', 'M', 163, 2, 'div');
        Closed('M1c_div_h', 'M', 164, 1, 'div');
        Closed('M2c_info_h', 'M', 179, 2, 'info');
        Closed('M1c_info_h', 'M', 180, 1, 'info');
    end;

    // ----- OnQueryClosePageEvent raises, no MessageHandler -----

    [Test]
    procedure QueryEventErrorOpenEdit()
    begin
        Query('E2q_get', 'E', 101, 2, 'get');
        Query('E1q_get', 'E', 102, 1, 'get');
        Query('E2q_mod', 'E', 117, 2, 'mod');
        Query('E1q_mod', 'E', 118, 1, 'mod');
        Query('E2q_fe', 'E', 133, 2, 'fe');
        Query('E1q_fe', 'E', 134, 1, 'fe');
        Query('E2q_div', 'E', 149, 2, 'div');
        Query('E1q_div', 'E', 150, 1, 'div');
        Query('E2q_info', 'E', 165, 2, 'info');
        Query('E1q_info', 'E', 166, 1, 'info');
        Query('DocE2q_div', 'D', 183, 2, 'div');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure QueryEventErrorRunModal()
    begin
        Query('M2q_get', 'M', 105, 2, 'get');
        Query('M1q_get', 'M', 106, 1, 'get');
        Query('M2q_mod', 'M', 121, 2, 'mod');
        Query('M1q_mod', 'M', 122, 1, 'mod');
        Query('M2q_fe', 'M', 137, 2, 'fe');
        Query('M1q_fe', 'M', 138, 1, 'fe');
        Query('M2q_div', 'M', 153, 2, 'div');
        Query('M1q_div', 'M', 154, 1, 'div');
        Query('M2q_info', 'M', 169, 2, 'info');
        Query('M1q_info', 'M', 170, 1, 'info');
    end;

    // ----- OnQueryClosePageEvent raises, with a MessageHandler -----

    [Test]
    [HandlerFunctions('Msg')]
    procedure QueryEventErrorShownAsMessageOpenEdit()
    begin
        QueryHandled('E2q_get_h', 'E', 109, 2, 'get');
        QueryHandled('E1q_get_h', 'E', 110, 1, 'get');
        QueryHandled('E2q_mod_h', 'E', 125, 2, 'mod');
        QueryHandled('E1q_mod_h', 'E', 126, 1, 'mod');
        QueryHandled('E2q_fe_h', 'E', 141, 2, 'fe');
        QueryHandled('E1q_fe_h', 'E', 142, 1, 'fe');
        QueryHandled('E2q_div_h', 'E', 157, 2, 'div');
        QueryHandled('E1q_div_h', 'E', 158, 1, 'div');
        QueryHandled('E2q_info_h', 'E', 173, 2, 'info');
        QueryHandled('E1q_info_h', 'E', 174, 1, 'info');
        QueryHandled('DocE2q_get_h', 'D', 181, 2, 'get');
    end;

    [Test]
    [HandlerFunctions('HC,Msg')]
    procedure QueryEventErrorShownAsMessageRunModal()
    begin
        QueryHandled('M2q_get_h', 'M', 113, 2, 'get');
        QueryHandled('M1q_get_h', 'M', 114, 1, 'get');
        QueryHandled('M2q_mod_h', 'M', 129, 2, 'mod');
        QueryHandled('M1q_mod_h', 'M', 130, 1, 'mod');
        QueryHandled('M2q_fe_h', 'M', 145, 2, 'fe');
        QueryHandled('M1q_fe_h', 'M', 146, 1, 'fe');
        QueryHandled('M2q_div_h', 'M', 161, 2, 'div');
        QueryHandled('M1q_div_h', 'M', 162, 1, 'div');
        QueryHandled('M2q_info_h', 'M', 177, 2, 'info');
        QueryHandled('M1q_info_h', 'M', 178, 1, 'info');
    end;

    // ----- UI in a subscriber, no handler for it -----

    [Test]
    procedure UnhandledUIOpenEdit()
    begin
        Unhandled('E2q_msg', 'E', 1, 2, 'q', 'msg');
        Unhandled('E1q_msg', 'E', 2, 1, 'q', 'msg');
        Unhandled('E2c_msg', 'E', 3, 2, 'c', 'msg');
        Unhandled('E1c_msg', 'E', 4, 1, 'c', 'msg');
        Unhandled('E2q_menu', 'E', 17, 2, 'q', 'menu');
        Unhandled('E1q_menu', 'E', 18, 1, 'q', 'menu');
        Unhandled('E2c_menu', 'E', 19, 2, 'c', 'menu');
        Unhandled('E1c_menu', 'E', 20, 1, 'c', 'menu');
        Unhandled('E2q_rm', 'E', 33, 2, 'q', 'rm');
        Unhandled('E1q_rm', 'E', 34, 1, 'q', 'rm');
        Unhandled('E2c_rm', 'E', 35, 2, 'c', 'rm');
        Unhandled('E1c_rm', 'E', 36, 1, 'c', 'rm');
        Unhandled('E2q_run', 'E', 49, 2, 'q', 'run');
        Unhandled('E2c_run', 'E', 50, 2, 'c', 'run');
        Unhandled('E1q_cf', 'E', 53, 1, 'q', 'cf');
        Unhandled('E1c_cf', 'E', 54, 1, 'c', 'cf');
        Unhandled('DocE2q_msg', 'D', 71, 2, 'q', 'msg');
        Unhandled('DocE2c_msg', 'D', 72, 2, 'c', 'msg');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure UnhandledUIRunModal()
    begin
        Unhandled('M2q_msg', 'M', 5, 2, 'q', 'msg');
        Unhandled('M1q_msg', 'M', 6, 1, 'q', 'msg');
        Unhandled('M2c_msg', 'M', 7, 2, 'c', 'msg');
        Unhandled('M1c_msg', 'M', 8, 1, 'c', 'msg');
        Unhandled('M2q_menu', 'M', 21, 2, 'q', 'menu');
        Unhandled('M1q_menu', 'M', 22, 1, 'q', 'menu');
        Unhandled('M2c_menu', 'M', 23, 2, 'c', 'menu');
        Unhandled('M1c_menu', 'M', 24, 1, 'c', 'menu');
        Unhandled('M2q_rm', 'M', 37, 2, 'q', 'rm');
        Unhandled('M1q_rm', 'M', 38, 1, 'q', 'rm');
        Unhandled('M2c_rm', 'M', 39, 2, 'c', 'rm');
        Unhandled('M1c_rm', 'M', 40, 1, 'c', 'rm');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure UnhandledUIRunModalDocument()
    begin
        Unhandled('DocM2q_rm', 'N', 75, 2, 'q', 'rm');
        Unhandled('DocM2c_rm', 'N', 76, 2, 'c', 'rm');
    end;

    // ----- UI in a subscriber, with its handler -----

    [Test]
    [HandlerFunctions('Msg')]
    procedure HandledMessageOpenEdit()
    begin
        Handled('E2q_msg_h', 'E', 9, 2, 'q', 'msg');
        Handled('E1q_msg_h', 'E', 10, 1, 'q', 'msg');
        Handled('E2c_msg_h', 'E', 11, 2, 'c', 'msg');
        Handled('E1c_msg_h', 'E', 12, 1, 'c', 'msg');
    end;

    [Test]
    [HandlerFunctions('HC,Msg')]
    procedure HandledMessageRunModal()
    begin
        Handled('M2q_msg_h', 'M', 13, 2, 'q', 'msg');
        Handled('M1q_msg_h', 'M', 14, 1, 'q', 'msg');
        Handled('M2c_msg_h', 'M', 15, 2, 'c', 'msg');
        Handled('M1c_msg_h', 'M', 16, 1, 'c', 'msg');
    end;

    [Test]
    [HandlerFunctions('Menu')]
    procedure HandledStrMenuOpenEdit()
    begin
        Handled('E2q_menu_h', 'E', 25, 2, 'q', 'menu');
        Handled('E1q_menu_h', 'E', 26, 1, 'q', 'menu');
        Handled('E2c_menu_h', 'E', 27, 2, 'c', 'menu');
        Handled('E1c_menu_h', 'E', 28, 1, 'c', 'menu');
        Handled('DocE2q_menu_h', 'D', 73, 2, 'q', 'menu');
        Handled('DocE2c_menu_h', 'D', 74, 2, 'c', 'menu');
    end;

    [Test]
    [HandlerFunctions('HC,Menu')]
    procedure HandledStrMenuRunModal()
    begin
        Handled('M2q_menu_h', 'M', 29, 2, 'q', 'menu');
        Handled('M1q_menu_h', 'M', 30, 1, 'q', 'menu');
        Handled('M2c_menu_h', 'M', 31, 2, 'c', 'menu');
        Handled('M1c_menu_h', 'M', 32, 1, 'c', 'menu');
    end;

    [Test]
    [HandlerFunctions('HO')]
    procedure HandledRunModalOpenEdit()
    begin
        Handled('E2q_rm_h', 'E', 41, 2, 'q', 'rm');
        Handled('E1q_rm_h', 'E', 42, 1, 'q', 'rm');
        Handled('E2c_rm_h', 'E', 43, 2, 'c', 'rm');
        Handled('E1c_rm_h', 'E', 44, 1, 'c', 'rm');
    end;

    [Test]
    [HandlerFunctions('HC,HO')]
    procedure HandledRunModalRunModal()
    begin
        Handled('M2q_rm_h', 'M', 45, 2, 'q', 'rm');
        Handled('M1q_rm_h', 'M', 46, 1, 'q', 'rm');
        Handled('M2c_rm_h', 'M', 47, 2, 'c', 'rm');
        Handled('M1c_rm_h', 'M', 48, 1, 'c', 'rm');
    end;

    [Test]
    [HandlerFunctions('PO')]
    procedure HandledPageRunOpenEdit()
    begin
        Handled('E2q_run_h', 'E', 51, 2, 'q', 'run');
        Handled('E2c_run_h', 'E', 52, 2, 'c', 'run');
    end;

    [Test]
    [HandlerFunctions('Cf')]
    procedure HandledConfirmOpenEdit()
    begin
        Handled('E2q_cf_h', 'E', 55, 2, 'q', 'cf');
        Handled('E1q_cf_h', 'E', 56, 1, 'q', 'cf');
        Handled('E2c_cf_h', 'E', 57, 2, 'c', 'cf');
        Handled('E1c_cf_h', 'E', 58, 1, 'c', 'cf');
    end;

    [Test]
    [HandlerFunctions('HC,Cf')]
    procedure HandledConfirmRunModal()
    begin
        Handled('M2q_cf_h', 'M', 59, 2, 'q', 'cf');
        Handled('M2c_cf_h', 'M', 60, 2, 'c', 'cf');
    end;

    [Test]
    [HandlerFunctions('Bad')]
    procedure FailingMessageHandlerOpenEdit()
    begin
        Fails('E2q_bad', 'E', 61, 2, 'q', 'msg');
        Fails('E1q_bad', 'E', 62, 1, 'q', 'msg');
        Fails('E2c_bad', 'E', 63, 2, 'c', 'msg');
        Fails('E1c_bad', 'E', 64, 1, 'c', 'msg');
        Fails('E1q_errbad', 'E', 69, 1, 'q', 'err');
    end;

    [Test]
    [HandlerFunctions('HC,Bad')]
    procedure FailingMessageHandlerRunModal()
    begin
        Fails('M2q_bad', 'M', 65, 2, 'q', 'msg');
        Fails('M1q_bad', 'M', 66, 1, 'q', 'msg');
        Fails('M2c_bad', 'M', 67, 2, 'c', 'msg');
        Fails('M1c_bad', 'M', 68, 1, 'c', 'msg');
        Fails('M1q_errbad', 'M', 70, 1, 'q', 'err');
    end;

    // ----- a second action after the failed close -----

    [Test]
    procedure SecondActionOpenEdit()
    begin
        SecondAction('E2veto_again', 'E', 301, 2, 'veto', 4);
        SecondAction('E1veto_again', 'E', 302, 1, 'veto', 4);
        SecondAction('E2tq_again', 'E', 317, 2, 'tq', 4);
        SecondAction('E1tq_again', 'E', 318, 1, 'tq', 4);
        SecondAction('E2tc_again', 'E', 329, 2, 'tc', 4);
        SecondAction('E1tc_again', 'E', 330, 1, 'tc', 4);
        SecondAction('DocE2veto_again', 'D', 337, 2, 'veto', 4);
    end;

    [Test]
    [HandlerFunctions('PO')]
    procedure SecondRunObjectOpenEdit()
    begin
        SecondAction('E2veto_run', 'E', 303, 2, 'veto', 5);
        SecondAction('E1veto_run', 'E', 304, 1, 'veto', 5);
        SecondAction('E2tq_run', 'E', 319, 2, 'tq', 5);
        SecondAction('E1tq_run', 'E', 320, 1, 'tq', 5);
        SecondAction('E2tc_run', 'E', 331, 2, 'tc', 5);
        SecondAction('E1tc_run', 'E', 332, 1, 'tc', 5);
        SecondAction('DocE2veto_run', 'D', 338, 2, 'veto', 5);
        SecondAction('DocE2tc_run', 'D', 339, 2, 'tc', 5);
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure SecondActionRunModal()
    begin
        SecondAction('M2veto_again', 'M', 305, 2, 'veto', 4);
        SecondAction('M1veto_again', 'M', 306, 1, 'veto', 4);
        SecondAction('M2tq_again', 'M', 321, 2, 'tq', 4);
        SecondAction('M2tc_again', 'M', 333, 2, 'tc', 4);
    end;

    [Test]
    [HandlerFunctions('HC,PO')]
    procedure SecondRunObjectRunModal()
    begin
        SecondAction('M2veto_run', 'M', 307, 2, 'veto', 5);
        SecondAction('M1veto_run', 'M', 308, 1, 'veto', 5);
        SecondAction('M2tq_run', 'M', 322, 2, 'tq', 5);
        SecondAction('M2tc_run', 'M', 334, 2, 'tc', 5);
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure SecondActionWithMessageHandlerOpenEdit()
    begin
        SecondAction('E2q_again', 'E', 309, 2, 'q', 4);
        SecondAction('E1q_again', 'E', 310, 1, 'q', 4);
        SecondAction('E2tqh_again', 'E', 323, 2, 'tqh', 4);
        SecondAction('E1tqh_again', 'E', 324, 1, 'tqh', 4);
        SecondAction('E2tch_again', 'E', 335, 2, 'tc', 4);
    end;

    [Test]
    [HandlerFunctions('PO,Msg')]
    procedure SecondRunObjectWithMessageHandlerOpenEdit()
    begin
        SecondAction('E2q_run', 'E', 311, 2, 'q', 5);
        SecondAction('E1q_run', 'E', 312, 1, 'q', 5);
        SecondAction('E2tqh_run', 'E', 325, 2, 'tqh', 5);
        SecondAction('E1tqh_run', 'E', 326, 1, 'tqh', 5);
        SecondAction('E2tch_run', 'E', 336, 2, 'tc', 5);
    end;

    [Test]
    [HandlerFunctions('HC,Msg')]
    procedure SecondActionWithMessageHandlerRunModal()
    begin
        SecondAction('M2q_again', 'M', 313, 2, 'q', 4);
        SecondAction('M1q_again', 'M', 314, 1, 'q', 4);
        SecondAction('M2tqh_again', 'M', 327, 2, 'tqh', 4);
    end;

    [Test]
    [HandlerFunctions('HC,PO,Msg')]
    procedure SecondRunObjectWithMessageHandlerRunModal()
    begin
        SecondAction('M2q_run', 'M', 315, 2, 'q', 5);
        SecondAction('M1q_run', 'M', 316, 1, 'q', 5);
        SecondAction('M2tqh_run', 'M', 328, 2, 'tqh', 5);
    end;

    // ----- the expected lines -----
    // {a} close action, {r} the row the close events see, {r2} the same at the second close, {v} the field after the failed
    // close, {w} wrapper of the missing handler, {e} error text, {c} error code of the second close, {t} what follows the
    // first step after the close, {g} a step on the closed page, {d} the deleted row, {s} the remaining row, {i} the number
    // the subscriber got.

    local procedure Closed(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Kind: Text)
    begin
        Check(Cell, Host, Base, Rows, Kind, 'c',
            'T.query {a} {r};E.query {r};T.close {r};E.close {r};raised;err=TestWrapped|One or more errors occurred while closing the page.\\{e};{g}{t}');
    end;

    local procedure Query(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Kind: Text)
    begin
        Check(Cell, Host, Base, Rows, Kind, 'q',
            'T.query {a} {r};E.query {r};raised;err={w}MissingUIHandler|Unhandled UI: Message {e};{g}{t}');
    end;

    local procedure QueryHandled(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Kind: Text)
    var
        Template: Text;
    begin
        if Host = 'M' then
            Template := 'T.query {a} {r};E.query {r};message {e};ok;err=PageCloseRequest|;shown {v};ok;err=|;T.query {a} {r2};E.query {r2};message {e};result None;ok;err={c}|{e};'
        else
            Template := 'T.query {a} {r};E.query {r};message {e};ok;err=PageCloseRequest|;shown {v};ok;err=|;T.query {a} {r2};E.query {r2};message {e};ok;err={c}|{e};';
        Check(Cell, Host, Base, Rows, Kind, 'q', Template);
    end;

    local procedure Check(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Kind: Text; Place: Text; Template: Text)
    var
        ErrorText: Text;
        Code: Text;
        Row: Text;
        SecondRow: Text;
        Shown: Text;
        Wrapper: Text;
        Action: Text;
        After: Text;
        Number: Text;
        Expected: Text;
        Actual: Text;
    begin
        case Kind of
            'get', 'mod':
                begin
                    ErrorText := 'The LT GRE Head does not exist. Identification fields and values: Id=''{d}''';
                    Code := 'DB:RecordNotFound';
                end;
            'fe':
                begin
                    ErrorText := 'Id must not be {i} in LT GRE Head Id=''{i}''.';
                    Code := 'NCLCSRTS:TableErrorStr';
                end;
            'div':
                begin
                    ErrorText := 'Attempted to divide by zero.';
                    Code := 'AL:DivideByZero';
                end;
            'info':
                begin
                    ErrorText := 'info raised';
                    Code := 'Dialog';
                end;
        end;

        if Rows = 2 then begin
            Row := '{s} true';
            Shown := '{s}';
            Number := '{s}';
            Wrapper := '';
        end else begin
            Row := '0 false';
            Shown := '';
            Number := '0';
            Wrapper := 'TestWrapped:';
        end;
        SecondRow := Row;
        if (Kind = 'mod') and (Rows = 1) then
            SecondRow := '{d} false';
        if Host = 'M' then begin
            Action := 'LookupCancel';
            After := 'result LookupCancel;ok;err=|;';
        end else begin
            Action := 'OK';
            After := '{g}';
        end;

        Expected := Template.Replace('{a}', Action).Replace('{t}', After);
        Expected := Expected.Replace('{g}', 'raised;err=TestPageNotOpened|The TestPage is not open.;');
        Expected := Expected.Replace('{r2}', SecondRow).Replace('{r}', Row).Replace('{v}', Shown).Replace('{w}', Wrapper);
        Expected := Expected.Replace('{e}', ErrorText).Replace('{c}', Code).Replace('{i}', Number);
        Expected := Expected.Replace('{d}', Format(Base * 100 + 10, 0, 9)).Replace('{s}', Format(Base * 100 + 20, 0, 9));

        case Host of
            'E':
                Actual := CardLine(Base, Rows, Place, Kind);
            'D':
                Actual := DocLine(Base, Rows, Place, Kind);
            'M':
                Actual := ModalLine(Base, Rows, Place, Kind);
        end;
        Assert.AreEqual('rows=' + Format(Rows - 1) + ' ' + Expected, Actual, 'Cell ' + Cell);
    end;

    // ----- drivers: open, position on the first row, delete it, read the field, close -----

    local procedure CardLine(Base: Integer; Rows: Integer; Place: Text; Kind: Text) Result: Text
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Card";
        Step: Integer;
    begin
        Log.Init(Row, Base, Rows, Place, Kind);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for Step := 1 to 3 do
            Log.Done(StepCard(P, Step));
        Result := Log.Finish();
        // A page a cell left open is closed here, after the line was taken.
        if StepCard(P, 3) then;
        Log.Take();
    end;

    local procedure DocLine(Base: Integer; Rows: Integer; Place: Text; Kind: Text) Result: Text
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Doc";
        Step: Integer;
    begin
        Log.Init(Row, Base, Rows, Place, Kind);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for Step := 1 to 3 do
            Log.Done(StepDoc(P, Step));
        Result := Log.Finish();
        if StepDoc(P, 3) then;
        Log.Take();
    end;

    local procedure ModalLine(Base: Integer; Rows: Integer; Place: Text; Kind: Text): Text
    var
        Row: Record "LT GRE Head";
    begin
        Log.Init(Row, Base, Rows, Place, Kind);
        Log.Done(ModalTry(Row));
        exit(Log.Finish());
    end;

    [TryFunction]
    local procedure StepCard(var P: TestPage "LT GRE Card"; Step: Integer)
    begin
        case Step of
            1:
                P.Delete.Invoke();
            2:
                Log.Add('shown ' + P.IdCtl.Value());
            3:
                P.Close();
            4:
                P.Again.Invoke();
            5:
                P.RunObj.Invoke();
        end;
    end;

    [TryFunction]
    local procedure StepDoc(var P: TestPage "LT GRE Doc"; Step: Integer)
    begin
        case Step of
            1:
                P.Delete.Invoke();
            2:
                Log.Add('shown ' + P.IdCtl.Value());
            3:
                P.Close();
            4:
                P.Again.Invoke();
            5:
                P.RunObj.Invoke();
        end;
    end;

    [TryFunction]
    local procedure ModalTry(var Row: Record "LT GRE Head")
    begin
        Log.Add('result ' + Format(Page.RunModal(Page::"LT GRE Card", Row)));
    end;

    local procedure DocModalLine(Base: Integer; Rows: Integer; Place: Text; Kind: Text): Text
    var
        Row: Record "LT GRE Head";
    begin
        Log.Init(Row, Base, Rows, Place, Kind);
        Log.Done(DocModalTry(Row));
        exit(Log.Finish());
    end;

    [TryFunction]
    local procedure DocModalTry(var Row: Record "LT GRE Head")
    begin
        Log.Add('result ' + Format(Page.RunModal(Page::"LT GRE Doc", Row)));
    end;

    // ----- the cells of UI in a subscriber -----
    // {u} what the unhandled UI call names, or what the handler logged. 90584 is the id of "LT GRE Other".

    local procedure Unhandled(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Place: Text; Kind: Text)
    var
        UI: Text;
        Template: Text;
    begin
        case Kind of
            'msg':
                UI := 'Message said in ' + Place;
            'menu':
                UI := 'StrMenu a,b';
            'cf':
                UI := 'Confirm sure';
            'rm':
                UI := 'ModalPage 90584';
            'run':
                UI := 'Page 90584';
        end;
        if Place = 'q' then
            Template := 'T.query {a} {r};E.query {r};raised;err=TestWrapped|Unhandled UI: {u};{g}{t}'
        else
            Template := 'T.query {a} {r};E.query {r};T.close {r};E.close {r};raised;err=TestWrapped|One or more errors occurred while closing the page.\\Unhandled UI: {u};{g}{t}';
        Shape(Cell, Host, Base, Rows, Place, Kind, Template.Replace('{u}', UI));
    end;

    local procedure Handled(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Place: Text; Kind: Text)
    var
        UI: Text;
        Template: Text;
    begin
        case Kind of
            'msg':
                UI := 'message said in ' + Place + ';';
            'menu':
                UI := 'strmenu a,b;menu=2;';
            'cf':
                UI := 'asked sure;confirm=true;';
            'rm':
                UI := 'handlerOther;modal=LookupCancel;';
            'run':
                UI := 'handlerOther;';
        end;
        if Place = 'q' then
            Template := 'T.query {a} {r};E.query {r};{u}after q;T.close {r};E.close {r};ok;err=PageCloseRequest|;{g}{t}'
        else
            Template := 'T.query {a} {r};E.query {r};T.close {r};E.close {r};{u}after c;ok;err=PageCloseRequest|;{g}{t}';
        Shape(Cell, Host, Base, Rows, Place, Kind, Template.Replace('{u}', UI));
    end;

    // The MessageHandler itself raises.
    local procedure Fails(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Place: Text; Kind: Text)
    var
        Shown: Text;
        Template: Text;
    begin
        if Kind = 'err' then
            Shown := 'raised in ' + Place
        else
            Shown := 'said in ' + Place;
        if Place = 'q' then
            Template := 'T.query {a} {r};E.query {r};message {u};raised;err=TestWrapped:Dialog|raised in handler;{g}{t}'
        else
            Template := 'T.query {a} {r};E.query {r};T.close {r};E.close {r};message {u};raised;err=TestWrapped|One or more errors occurred while closing the page.\\raised in handler;{g}{t}';
        Shape(Cell, Host, Base, Rows, Place, Kind, Template.Replace('{u}', Shown));
    end;

    local procedure Shape(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Place: Text; Kind: Text; Template: Text)
    var
        Actual: Text;
    begin
        case Host of
            'E':
                Actual := CardLine(Base, Rows, Place, Kind);
            'D':
                Actual := DocLine(Base, Rows, Place, Kind);
            'M':
                Actual := ModalLine(Base, Rows, Place, Kind);
            'N':
                Actual := DocModalLine(Base, Rows, Place, Kind);
        end;
        Assert.AreEqual('rows=' + Format(Rows - 1) + ' ' + Fill(Template, Host, Base, Rows), Actual, 'Cell ' + Cell);
    end;

    local procedure Fill(Template: Text; Host: Text; Base: Integer; Rows: Integer): Text
    var
        Expected: Text;
        Row: Text;
        Shown: Text;
        Number: Text;
        Wrapper: Text;
        Action: Text;
        After: Text;
    begin
        if Rows = 2 then begin
            Row := '{s} true';
            Shown := '{s}';
            Number := '{s}';
            Wrapper := '';
        end else begin
            Row := '0 false';
            Shown := '';
            Number := '0';
            Wrapper := 'TestWrapped:';
        end;
        if (Host = 'M') or (Host = 'N') then begin
            Action := 'LookupCancel';
            After := 'result LookupCancel;ok;err=|;';
        end else begin
            Action := 'OK';
            After := '{g}';
        end;
        Expected := Template.Replace('{a}', Action).Replace('{t}', After);
        Expected := Expected.Replace('{g}', 'raised;err=TestPageNotOpened|The TestPage is not open.;');
        Expected := Expected.Replace('{r}', Row).Replace('{v}', Shown).Replace('{i}', Number).Replace('{w}', Wrapper);
        exit(Expected.Replace('{s}', Format(Base * 100 + 20, 0, 9)));
    end;

    // ----- the cells of a second action after the failed close -----
    // Scene: 'veto' = the OnQueryClosePageEvent subscriber sets AllowClose to false; 'q', 'tq', 'tc' = the place that
    // raises, 'tqh' = 'tq' with a MessageHandler. Step 4 = an action with a trigger, 5 = an action with RunObject.
    // {x} what the second action logged, {n} the RunModal result before the second close.

    local procedure SecondAction(Cell: Text; Host: Text; Base: Integer; Rows: Integer; Scene: Text; Step: Integer)
    var
        Template: Text;
        Ran: Text;
        Result: Text;
        Actual: Text;
    begin
        case Scene of
            'veto':
                Template := 'T.query {a} {r};E.query {r};ok;err=PageCloseRequest|;{x}ok;err=|;shown {v};ok;err=|;T.query {a} {r};E.query {r};{n}ok;err=FormCloseNotAllowed|The page cannot be closed at this time.;';
            'q':
                Template := 'T.query {a} {r};E.query {r};message raised in q;ok;err=PageCloseRequest|;{x}ok;err=|;shown {v};ok;err=|;T.query {a} {r};E.query {r};message raised in q;{n}ok;err=Dialog|raised in q;';
            'tqh':
                Template := 'T.query {a} {r};message raised in tq;ok;err=PageCloseRequest|;{x}ok;err=|;shown {v};ok;err=|;T.query {a} {r};message raised in tq;{n}ok;err=Dialog|raised in tq;';
            'tq':
                Template := 'T.query {a} {r};raised;err={w}MissingUIHandler|Unhandled UI: Message raised in tq;{g}{g}{t}';
            'tc':
                Template := 'T.query {a} {r};E.query {r};T.close {r};raised;err=TestWrapped|One or more errors occurred while closing the page.\\raised in tc;{g}{g}{t}';
        end;
        if Step = 4 then
            Ran := 'again {i};'
        else
            Ran := 'handlerOther;';
        if Host = 'M' then
            Result := 'result None;';
        Template := Template.Replace('{x}', Ran).Replace('{n}', Result);

        case Host of
            'E':
                Actual := CardSecondLine(Base, Rows, Scene, Step);
            'D':
                Actual := DocSecondLine(Base, Rows, Scene, Step);
            'M':
                Actual := ModalSecondLine(Base, Rows, Scene, Step);
        end;
        Assert.AreEqual('rows=' + Format(Rows - 1) + ' ' + Fill(Template, Host, Base, Rows), Actual, 'Cell ' + Cell);
    end;

    local procedure Setup(var Row: Record "LT GRE Head"; Base: Integer; Rows: Integer; Scene: Text)
    begin
        case Scene of
            'veto':
                begin
                    Log.Init(Row, Base, Rows, '', '');
                    Log.SetVeto();
                end;
            'tqh':
                Log.Init(Row, Base, Rows, 'tq', 'err');
            else
                Log.Init(Row, Base, Rows, Scene, 'err');
        end;
    end;

    local procedure CardSecondLine(Base: Integer; Rows: Integer; Scene: Text; Step: Integer) Result: Text
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Card";
    begin
        Setup(Row, Base, Rows, Scene);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        Log.Done(StepCard(P, 1));
        Log.Done(StepCard(P, Step));
        Log.Done(StepCard(P, 2));
        Log.Done(StepCard(P, 3));
        Result := Log.Finish();
        if StepCard(P, 3) then;
        Log.Take();
    end;

    local procedure DocSecondLine(Base: Integer; Rows: Integer; Scene: Text; Step: Integer) Result: Text
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Doc";
    begin
        Setup(Row, Base, Rows, Scene);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        Log.Done(StepDoc(P, 1));
        Log.Done(StepDoc(P, Step));
        Log.Done(StepDoc(P, 2));
        Log.Done(StepDoc(P, 3));
        Result := Log.Finish();
        if StepDoc(P, 3) then;
        Log.Take();
    end;

    local procedure ModalSecondLine(Base: Integer; Rows: Integer; Scene: Text; Step: Integer) Result: Text
    var
        Row: Record "LT GRE Head";
    begin
        Setup(Row, Base, Rows, Scene);
        SecondStep := Step;
        Log.Done(ModalTry(Row));
        SecondStep := 0;
        Result := Log.Finish();
    end;

    // A MessageHandler the close did not call has to run once, or the test runner fails the test.
    local procedure UseMessageHandler()
    begin
        Message('handler used');
        Log.Take();
    end;

    // SecondStep is the second action of a SecondAction cell, 0 in every other cell.
    [ModalPageHandler]
    procedure HC(var P: TestPage "LT GRE Card")
    begin
        Log.Take();
        Log.Done(StepCard(P, 1));
        if SecondStep <> 0 then
            Log.Done(StepCard(P, SecondStep));
        Log.Done(StepCard(P, 2));
    end;

    [ModalPageHandler]
    procedure HD(var P: TestPage "LT GRE Doc")
    begin
        Log.Take();
        Log.Done(StepDoc(P, 1));
        Log.Done(StepDoc(P, 2));
    end;

    [ModalPageHandler]
    procedure HO(var P: TestPage "LT GRE Other")
    begin
        Log.Add('handlerOther');
    end;

    [PageHandler]
    procedure PO(var P: TestPage "LT GRE Other")
    begin
        Log.Add('handlerOther');
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Log.Add('message ' + Message);
    end;

    // ----- manually bound subscribers on a card (90582) and a document (90583) page -----
    // How the subscriber "LT GRE Manual" is bound: 'test' by this codeunit, 'unbound' bound and unbound before the delete,
    // 'page' by the page in OnOpenPage, 'unbindAction' by the page and unbound by the action after the delete.
    // The answer depends on which instances are bound when the page closes. Manual is a global of this codeunit, so a
    // binding lives on into the next test; every cell unbinds it first.
    // Not asserted here: two instances bound at once (seen on 28.5: each bound instance receives the events).
    // Not measured: a binding made by a local variable.

    [Test]
    procedure BoundByTestOpenEditTwoRows()
    begin
        Bound('BndTestE2', 'E', 251, 2, 'test');
    end;

    [Test]
    procedure BoundByTestOpenEditOneRow()
    begin
        Bound('BndTestE1', 'E', 252, 1, 'test');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure BoundByTestRunModalTwoRows()
    begin
        Bound('BndTestM2', 'M', 253, 2, 'test');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure BoundByTestRunModalOneRow()
    begin
        Bound('BndTestM1', 'M', 254, 1, 'test');
    end;

    [Test]
    procedure UnboundBeforeDeleteOpenEditTwoRows()
    begin
        Bound('BndUnboundE2', 'E', 255, 2, 'unbound');
    end;

    [Test]
    procedure UnboundBeforeDeleteOpenEditOneRow()
    begin
        Bound('BndUnboundE1', 'E', 256, 1, 'unbound');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure UnboundBeforeDeleteRunModalTwoRows()
    begin
        Bound('BndUnboundM2', 'M', 257, 2, 'unbound');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure UnboundBeforeDeleteRunModalOneRow()
    begin
        Bound('BndUnboundM1', 'M', 258, 1, 'unbound');
    end;

    [Test]
    procedure BoundByPageOpenEditTwoRows()
    begin
        Bound('BndPageE2', 'E', 259, 2, 'page');
    end;

    [Test]
    procedure BoundByPageOpenEditOneRow()
    begin
        Bound('BndPageE1', 'E', 260, 1, 'page');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure BoundByPageRunModalTwoRows()
    begin
        Bound('BndPageM2', 'M', 261, 2, 'page');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure BoundByPageRunModalOneRow()
    begin
        Bound('BndPageM1', 'M', 262, 1, 'page');
    end;

    [Test]
    procedure UnboundByActionOpenEditTwoRows()
    begin
        Bound('BndActE2', 'E', 263, 2, 'unbindAction');
    end;

    [Test]
    procedure UnboundByActionOpenEditOneRow()
    begin
        Bound('BndActE1', 'E', 264, 1, 'unbindAction');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure UnboundByActionRunModalTwoRows()
    begin
        Bound('BndActM2', 'M', 265, 2, 'unbindAction');
    end;

    [Test]
    [HandlerFunctions('HCB')]
    procedure UnboundByActionRunModalOneRow()
    begin
        Bound('BndActM1', 'M', 266, 1, 'unbindAction');
    end;

    [Test]
    procedure BoundByTestDocumentOpenEditTwoRows()
    begin
        Bound('DocBndTestE2', 'D', 267, 2, 'test');
    end;

    [Test]
    procedure BoundByTestDocumentOpenEditOneRow()
    begin
        Bound('DocBndTestE1', 'D', 268, 1, 'test');
    end;

    [Test]
    [HandlerFunctions('HDB')]
    procedure BoundByTestDocumentRunModalTwoRows()
    begin
        Bound('DocBndTestM2', 'N', 269, 2, 'test');
    end;

    [Test]
    [HandlerFunctions('HDB')]
    procedure BoundByTestDocumentRunModalOneRow()
    begin
        Bound('DocBndTestM1', 'N', 270, 1, 'test');
    end;

    // Host: E card OpenEdit, M card RunModal, D document OpenEdit, N document RunModal.
    local procedure Bound(Cell: Text; Host: Text; Base: Integer; Rows: Integer; How: Text)
    var
        Row: Record "LT GRE Head";
        Actual: Text;
        Events: Text;
        Tail: Text;
        State: Text;
        NotOpen: Label 'raised;err=TestPageNotOpened|The TestPage is not open.;', Locked = true;
    begin
        State := '0 false';
        if Rows = 2 then
            State := Format(Base * 100 + 20) + ' true';
        Events := 'T.close ' + State + ';';
        if (How = 'test') or (How = 'page') then
            Events := 'E.query ' + State + ';' + Events + 'E.close ' + State + ';';
        Tail := NotOpen + NotOpen;
        if (Host = 'M') or (Host = 'N') then
            Tail := NotOpen + 'result LookupCancel;ok;err=|;';
        case Host of
            'E':
                Actual := BoundCardLine(Base, Rows, How);
            'D':
                Actual := BoundDocLine(Base, Rows, How);
            'M':
                Actual := BoundModalLine(Base, Rows, How, Page::"LT GRE Card B");
            'N':
                Actual := BoundModalLine(Base, Rows, How, Page::"LT GRE Doc B");
        end;
        Assert.AreEqual('rows=' + Format(Rows - 1) + ' ' + Events + 'ok;err=PageCloseRequest|;' + Tail, Actual, 'Cell ' + Cell);
    end;

    local procedure BindBy(How: Text)
    begin
        Log.SetBind(How);
        if UnbindSubscription(Manual) then;
        if (How = 'test') or (How = 'unbound') then
            BindSubscription(Manual);
        if How = 'unbound' then
            UnbindSubscription(Manual);
    end;

    local procedure BoundCardLine(Base: Integer; Rows: Integer; How: Text): Text
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Card B";
        Step: Integer;
    begin
        Log.Init(Row, Base, Rows, '', '');
        BindBy(How);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for Step := 1 to 3 do
            Log.Done(StepCardB(P, Step));
        exit(Log.Finish());
    end;

    local procedure BoundDocLine(Base: Integer; Rows: Integer; How: Text): Text
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Doc B";
        Step: Integer;
    begin
        Log.Init(Row, Base, Rows, '', '');
        BindBy(How);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for Step := 1 to 3 do
            Log.Done(StepDocB(P, Step));
        exit(Log.Finish());
    end;

    local procedure BoundModalLine(Base: Integer; Rows: Integer; How: Text; PageId: Integer): Text
    var
        Row: Record "LT GRE Head";
    begin
        Log.Init(Row, Base, Rows, '', '');
        BindBy(How);
        Log.Done(BoundModalTry(PageId, Row));
        exit(Log.Finish());
    end;

    [TryFunction]
    local procedure BoundModalTry(PageId: Integer; var Row: Record "LT GRE Head")
    begin
        Log.Add('result ' + Format(Page.RunModal(PageId, Row)));
    end;

    [TryFunction]
    local procedure StepCardB(var P: TestPage "LT GRE Card B"; Step: Integer)
    begin
        case Step of
            1:
                P.Delete.Invoke();
            2:
                Log.Add('shown ' + P.IdCtl.Value());
            3:
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure StepDocB(var P: TestPage "LT GRE Doc B"; Step: Integer)
    begin
        case Step of
            1:
                P.Delete.Invoke();
            2:
                Log.Add('shown ' + P.IdCtl.Value());
            3:
                P.Close();
        end;
    end;

    [ModalPageHandler]
    procedure HCB(var P: TestPage "LT GRE Card B")
    begin
        Log.Take();
        Log.Done(StepCardB(P, 1));
        Log.Done(StepCardB(P, 2));
    end;

    [ModalPageHandler]
    procedure HDB(var P: TestPage "LT GRE Doc B")
    begin
        Log.Take();
        Log.Done(StepDocB(P, 1));
        Log.Done(StepDocB(P, 2));
    end;

    [MessageHandler]
    procedure Bad(Message: Text[1024])
    begin
        Log.Add('message ' + Message);
        Error('raised in handler');
    end;

    [StrMenuHandler]
    procedure Menu(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Log.Add('strmenu ' + Options);
        Choice := 2;
    end;

    [ConfirmHandler]
    procedure Cf(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('asked ' + Question);
        Reply := true;
    end;
}
