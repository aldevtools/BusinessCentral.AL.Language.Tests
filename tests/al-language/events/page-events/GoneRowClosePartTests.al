// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowClosePartFixtures.al (tables 75067-75068, log 75031, subscribers 75032, pages 75579-75588, page extensions 75007-75009)
// Probe: every expected line was recorded on a BC 28.5 service tier with a standalone app (al-runner issue 12725).
// local object: the test codeunit and the fixtures in GoneRowClosePartFixtures.al.
// Facts: a card or document page with a part closes because an action on it deleted the page's row. The close events run,
//   in this order: part OnQueryClosePage, the part's page extension, page OnQueryClosePage, page event OnQueryClosePageEvent,
//   part OnClosePage, extension, page OnClosePage, page event OnClosePageEvent. The part's triggers see the deleted row's
//   number; the page's triggers and events see the remaining row (blank when none). OpenEdit and RunModal behave alike.
//   - An error in the part's OnQueryClosePage becomes a Message of its text: with no handler the page closes (MissingUIHandler,
//     TestWrapped when no row is left); with a MessageHandler the page stays open and the next Close() raises the error.
//   - An error in the part's OnClosePage gives TestWrapped "One or more errors occurred while closing the page.", with or
//     without a MessageHandler; the page's OnClosePage and OnClosePageEvent still run.
// Result lines: each test compares one line of everything that ran. 'P.' = part trigger, 'X.' = page extension of the part,
//   'T.' = page trigger, 'E.' = page event subscriber; 'ok'/'raised' and 'err=' follow each TestPage step or RunModal.
//   In the expected text: ~g = a step on the closed page fails with TestPageNotOpened; ~w = TestWrapped "One or more errors
//   occurred while closing the page."; ~o = the step succeeded and left PageCloseRequest as last error; ~m = RunModal
//   returned LookupCancel; ~u = "Unhandled UI: Message ".
// Related: the pages without a part are in GoneRowCloseEvents.al (corpus pull request 3152).
// Not measured: BC 27.5 and 29.0; a part that raises anything but Error; a part extension on a Document page without both triggers.
// BC versions: 27 to 29 (CI matrix)

codeunit 75033 "LT GRP Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT GRP Log";

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Expected := Expected.Replace('~g', 'raised;err=TestPageNotOpened|The TestPage is not open.;');
        Expected := Expected.Replace('~w', 'raised;err=TestWrapped|One or more errors occurred while closing the page.\\');
        Expected := Expected.Replace('~o', 'ok;err=PageCloseRequest|;');
        Expected := Expected.Replace('~m', 'result LookupCancel;ok;err=|;');
        Expected := Expected.Replace('~u', 'Unhandled UI: Message ');
        Assert.AreEqual(Expected, Actual, 'BC 28.5 result line');
    end;

    local procedure Result(): Text
    var
        Row: Record "LT GRP Head";
    begin
        exit('rows=' + Format(Row.Count()) + ' ' + Log.Take());
    end;

    // A MessageHandler the close did not call has to run once, or the test runner fails the test.
    local procedure UseMessageHandler()
    begin
        Message('handler used');
        Log.Take();
    end;

    // A raise in the part's OnQueryClosePage with a MessageHandler leaves the page open on the server after its TestPage has
    // closed. Such a page closes during a later test's first action and runs its triggers there. This opens, uses and closes
    // another page with no raise armed, so the pages left over close here. The next Init drops its lines. The first test
    // without a handler after each group of such tests calls it; a test added there calls it too.
    local procedure CloseLeftOverPages()
    begin
        CardXB(299, 2);
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Log.Add('message ' + Message);
    end;

    // ----- drivers: open, position on the first row, delete it, read the field, close -----

    [TryFunction]
    local procedure StepCardP(var P: TestPage "LT GRP Card P"; Step: Integer)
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
    local procedure StepDocP(var P: TestPage "LT GRP Doc P"; Step: Integer)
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
    local procedure StepCardXQ(var P: TestPage "LT GRP Card XQ"; Step: Integer)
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
    local procedure StepCardXC(var P: TestPage "LT GRP Card XC"; Step: Integer)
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
    local procedure StepCardXB(var P: TestPage "LT GRP Card XB"; Step: Integer)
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
    local procedure StepDocXB(var P: TestPage "LT GRP Doc XB"; Step: Integer)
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

    local procedure CardP(Base: Integer; Rows: Integer; Place: Text) Line: Text
    var
        Row: Record "LT GRP Head";
        P: TestPage "LT GRP Card P";
        I: Integer;
    begin
        Log.Init(Row, Base, Rows, Place);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for I := 1 to 3 do
            Log.Done(StepCardP(P, I));
        Line := Result();
        Log.Disarm();
        if StepCardP(P, 3) then;
    end;

    local procedure DocP(Base: Integer; Rows: Integer; Place: Text) Line: Text
    var
        Row: Record "LT GRP Head";
        P: TestPage "LT GRP Doc P";
        I: Integer;
    begin
        Log.Init(Row, Base, Rows, Place);
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for I := 1 to 3 do
            Log.Done(StepDocP(P, I));
        Line := Result();
        Log.Disarm();
        if StepDocP(P, 3) then;
    end;

    local procedure CardXQ(Base: Integer; Rows: Integer) Line: Text
    var
        Row: Record "LT GRP Head";
        P: TestPage "LT GRP Card XQ";
        I: Integer;
    begin
        Log.Init(Row, Base, Rows, '');
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for I := 1 to 3 do
            Log.Done(StepCardXQ(P, I));
        Line := Result();
        if StepCardXQ(P, 3) then;
    end;

    local procedure CardXC(Base: Integer; Rows: Integer) Line: Text
    var
        Row: Record "LT GRP Head";
        P: TestPage "LT GRP Card XC";
        I: Integer;
    begin
        Log.Init(Row, Base, Rows, '');
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for I := 1 to 3 do
            Log.Done(StepCardXC(P, I));
        Line := Result();
        if StepCardXC(P, 3) then;
    end;

    local procedure CardXB(Base: Integer; Rows: Integer) Line: Text
    var
        Row: Record "LT GRP Head";
        P: TestPage "LT GRP Card XB";
        I: Integer;
    begin
        Log.Init(Row, Base, Rows, '');
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for I := 1 to 3 do
            Log.Done(StepCardXB(P, I));
        Line := Result();
        if StepCardXB(P, 3) then;
    end;

    local procedure DocXB(Base: Integer; Rows: Integer) Line: Text
    var
        Row: Record "LT GRP Head";
        P: TestPage "LT GRP Doc XB";
        I: Integer;
    begin
        Log.Init(Row, Base, Rows, '');
        P.OpenEdit();
        P.GoToRecord(Row);
        Log.Take();
        for I := 1 to 3 do
            Log.Done(StepDocXB(P, I));
        Line := Result();
        if StepDocXB(P, 3) then;
    end;

    [TryFunction]
    local procedure ModalTry(PageNo: Integer; var Row: Record "LT GRP Head")
    begin
        Log.Add('result ' + Format(Page.RunModal(PageNo, Row)));
    end;

    local procedure Modal(PageNo: Integer; Base: Integer; Rows: Integer; Place: Text): Text
    var
        Row: Record "LT GRP Head";
    begin
        Log.Init(Row, Base, Rows, Place);
        Log.Done(ModalTry(PageNo, Row));
        exit(Result());
    end;

    [ModalPageHandler]
    procedure HandleCardP(var P: TestPage "LT GRP Card P")
    begin
        Log.Take();
        Log.Done(StepCardP(P, 1));
        Log.Done(StepCardP(P, 2));
    end;

    [ModalPageHandler]
    procedure HandleDocP(var P: TestPage "LT GRP Doc P")
    begin
        Log.Take();
        Log.Done(StepDocP(P, 1));
        Log.Done(StepDocP(P, 2));
    end;

    [ModalPageHandler]
    procedure HandleCardXQ(var P: TestPage "LT GRP Card XQ")
    begin
        Log.Take();
        Log.Done(StepCardXQ(P, 1));
        Log.Done(StepCardXQ(P, 2));
    end;

    [ModalPageHandler]
    procedure HandleCardXC(var P: TestPage "LT GRP Card XC")
    begin
        Log.Take();
        Log.Done(StepCardXC(P, 1));
        Log.Done(StepCardXC(P, 2));
    end;

    [ModalPageHandler]
    procedure HandleCardXB(var P: TestPage "LT GRP Card XB")
    begin
        Log.Take();
        Log.Done(StepCardXB(P, 1));
        Log.Done(StepCardXB(P, 2));
    end;

    [ModalPageHandler]
    procedure HandleDocXB(var P: TestPage "LT GRP Doc XB")
    begin
        Log.Take();
        Log.Done(StepDocXB(P, 1));
        Log.Done(StepDocXB(P, 2));
    end;

    // ----- an error in the part's OnQueryClosePage ('pq') or OnClosePage ('pc'), Card -----

    [Test]
    procedure Raise_CE2pq()
    begin
        Check('rows=1 P.query None 20110;raised;err=MissingUIHandler|~uraised in pq;~g~g', CardP(201, 2, 'pq'));
    end;

    [Test]
    procedure Raise_CE1pq()
    begin
        Check('rows=0 P.query None 20210;raised;err=TestWrapped:MissingUIHandler|~uraised in pq;~g~g', CardP(202, 1, 'pq'));
    end;

    [Test]
    procedure Raise_CE2pc()
    begin
        Check('rows=1 P.query None 20310;T.query OK 20320 true;E.query 20320 true;P.close 20310;T.close 20320 true;E.close 20320 true;~wraised in pc;~g~g', CardP(203, 2, 'pc'));
    end;

    [Test]
    procedure Raise_CE1pc()
    begin
        Check('rows=0 P.query None 20410;T.query OK 0 false;E.query 0 false;P.close 20410;T.close 0 false;E.close 0 false;~wraised in pc;~g~g', CardP(204, 1, 'pc'));
    end;

    [Test]
    [HandlerFunctions('HandleCardP')]
    procedure Raise_CM2pq()
    begin
        Check('rows=1 P.query None 20510;raised;err=MissingUIHandler|~uraised in pq;~g~m', Modal(Page::"LT GRP Card P", 205, 2, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleCardP')]
    procedure Raise_CM1pq()
    begin
        Check('rows=0 P.query None 20610;raised;err=TestWrapped:MissingUIHandler|~uraised in pq;~g~m', Modal(Page::"LT GRP Card P", 206, 1, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleCardP')]
    procedure Raise_CM2pc()
    begin
        Check('rows=1 P.query None 20710;T.query LookupCancel 20720 true;E.query 20720 true;P.close 20710;T.close 20720 true;E.close 20720 true;~wraised in pc;~g~m', Modal(Page::"LT GRP Card P", 207, 2, 'pc'));
    end;

    [Test]
    [HandlerFunctions('HandleCardP')]
    procedure Raise_CM1pc()
    begin
        Check('rows=0 P.query None 20810;T.query LookupCancel 0 false;E.query 0 false;P.close 20810;T.close 0 false;E.close 0 false;~wraised in pc;~g~m', Modal(Page::"LT GRP Card P", 208, 1, 'pc'));
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_CE2pq_h()
    begin
        Check('rows=1 P.query None 20910;message raised in pq;~oshown 20920;ok;err=|;P.query None 20920;message raised in pq;ok;err=Dialog|raised in pq;', CardP(209, 2, 'pq'));
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_CE1pq_h()
    begin
        Check('rows=0 P.query None 21010;message raised in pq;~oshown ;ok;err=|;P.query None 0;message raised in pq;ok;err=Dialog|raised in pq;', CardP(210, 1, 'pq'));
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_CE2pc_h()
    begin
        Check('rows=1 P.query None 21110;T.query OK 21120 true;E.query 21120 true;P.close 21110;T.close 21120 true;E.close 21120 true;~wraised in pc;~g~g', CardP(211, 2, 'pc'));
        UseMessageHandler();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_CE1pc_h()
    begin
        Check('rows=0 P.query None 21210;T.query OK 0 false;E.query 0 false;P.close 21210;T.close 0 false;E.close 0 false;~wraised in pc;~g~g', CardP(212, 1, 'pc'));
        UseMessageHandler();
    end;

    [Test]
    [HandlerFunctions('HandleCardP,Msg')]
    procedure Raise_CM2pq_h()
    begin
        Check('rows=1 P.query None 21310;message raised in pq;~oshown 21320;ok;err=|;P.query None 21320;message raised in pq;result None;ok;err=Dialog|raised in pq;', Modal(Page::"LT GRP Card P", 213, 2, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleCardP,Msg')]
    procedure Raise_CM1pq_h()
    begin
        Check('rows=0 P.query None 21410;message raised in pq;~oshown ;ok;err=|;P.query None 0;message raised in pq;result None;ok;err=Dialog|raised in pq;', Modal(Page::"LT GRP Card P", 214, 1, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleCardP,Msg')]
    procedure Raise_CM2pc_h()
    begin
        Check('rows=1 P.query None 21510;T.query LookupCancel 21520 true;E.query 21520 true;P.close 21510;T.close 21520 true;E.close 21520 true;~wraised in pc;~g~m', Modal(Page::"LT GRP Card P", 215, 2, 'pc'));
        UseMessageHandler();
    end;

    [Test]
    [HandlerFunctions('HandleCardP,Msg')]
    procedure Raise_CM1pc_h()
    begin
        Check('rows=0 P.query None 21610;T.query LookupCancel 0 false;E.query 0 false;P.close 21610;T.close 0 false;E.close 0 false;~wraised in pc;~g~m', Modal(Page::"LT GRP Card P", 216, 1, 'pc'));
        UseMessageHandler();
    end;

    // ----- the same, Document -----

    [Test]
    procedure Raise_DocE2pq()
    begin
        CloseLeftOverPages();
        Check('rows=1 P.query None 21710;raised;err=MissingUIHandler|~uraised in pq;~g~g', DocP(217, 2, 'pq'));
    end;

    [Test]
    procedure Raise_DocE1pq()
    begin
        Check('rows=0 P.query None 21810;raised;err=TestWrapped:MissingUIHandler|~uraised in pq;~g~g', DocP(218, 1, 'pq'));
    end;

    [Test]
    procedure Raise_DocE2pc()
    begin
        Check('rows=1 P.query None 21910;T.query OK 21920 true;E.query 21920 true;P.close 21910;T.close 21920 true;E.close 21920 true;~wraised in pc;~g~g', DocP(219, 2, 'pc'));
    end;

    [Test]
    procedure Raise_DocE1pc()
    begin
        Check('rows=0 P.query None 22010;T.query OK 0 false;E.query 0 false;P.close 22010;T.close 0 false;E.close 0 false;~wraised in pc;~g~g', DocP(220, 1, 'pc'));
    end;

    [Test]
    [HandlerFunctions('HandleDocP')]
    procedure Raise_DocM2pq()
    begin
        Check('rows=1 P.query None 22110;raised;err=MissingUIHandler|~uraised in pq;~g~m', Modal(Page::"LT GRP Doc P", 221, 2, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleDocP')]
    procedure Raise_DocM1pq()
    begin
        Check('rows=0 P.query None 22210;raised;err=TestWrapped:MissingUIHandler|~uraised in pq;~g~m', Modal(Page::"LT GRP Doc P", 222, 1, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleDocP')]
    procedure Raise_DocM2pc()
    begin
        Check('rows=1 P.query None 22310;T.query LookupCancel 22320 true;E.query 22320 true;P.close 22310;T.close 22320 true;E.close 22320 true;~wraised in pc;~g~m', Modal(Page::"LT GRP Doc P", 223, 2, 'pc'));
    end;

    [Test]
    [HandlerFunctions('HandleDocP')]
    procedure Raise_DocM1pc()
    begin
        Check('rows=0 P.query None 22410;T.query LookupCancel 0 false;E.query 0 false;P.close 22410;T.close 0 false;E.close 0 false;~wraised in pc;~g~m', Modal(Page::"LT GRP Doc P", 224, 1, 'pc'));
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_DocE2pq_h()
    begin
        Check('rows=1 P.query None 22510;message raised in pq;~oshown 22520;ok;err=|;P.query None 22520;message raised in pq;ok;err=Dialog|raised in pq;', DocP(225, 2, 'pq'));
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_DocE1pq_h()
    begin
        Check('rows=0 P.query None 22610;message raised in pq;~oshown ;ok;err=|;P.query None 0;message raised in pq;ok;err=Dialog|raised in pq;', DocP(226, 1, 'pq'));
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_DocE2pc_h()
    begin
        Check('rows=1 P.query None 22710;T.query OK 22720 true;E.query 22720 true;P.close 22710;T.close 22720 true;E.close 22720 true;~wraised in pc;~g~g', DocP(227, 2, 'pc'));
        UseMessageHandler();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Raise_DocE1pc_h()
    begin
        Check('rows=0 P.query None 22810;T.query OK 0 false;E.query 0 false;P.close 22810;T.close 0 false;E.close 0 false;~wraised in pc;~g~g', DocP(228, 1, 'pc'));
        UseMessageHandler();
    end;

    [Test]
    [HandlerFunctions('HandleDocP,Msg')]
    procedure Raise_DocM2pq_h()
    begin
        Check('rows=1 P.query None 22910;message raised in pq;~oshown 22920;ok;err=|;P.query None 22920;message raised in pq;result None;ok;err=Dialog|raised in pq;', Modal(Page::"LT GRP Doc P", 229, 2, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleDocP,Msg')]
    procedure Raise_DocM1pq_h()
    begin
        Check('rows=0 P.query None 23010;message raised in pq;~oshown ;ok;err=|;P.query None 0;message raised in pq;result None;ok;err=Dialog|raised in pq;', Modal(Page::"LT GRP Doc P", 230, 1, 'pq'));
    end;

    [Test]
    [HandlerFunctions('HandleDocP,Msg')]
    procedure Raise_DocM2pc_h()
    begin
        Check('rows=1 P.query None 23110;T.query LookupCancel 23120 true;E.query 23120 true;P.close 23110;T.close 23120 true;E.close 23120 true;~wraised in pc;~g~m', Modal(Page::"LT GRP Doc P", 231, 2, 'pc'));
        UseMessageHandler();
    end;

    [Test]
    [HandlerFunctions('HandleDocP,Msg')]
    procedure Raise_DocM1pc_h()
    begin
        Check('rows=0 P.query None 23210;T.query LookupCancel 0 false;E.query 0 false;P.close 23210;T.close 0 false;E.close 0 false;~wraised in pc;~g~m', Modal(Page::"LT GRP Doc P", 232, 1, 'pc'));
        UseMessageHandler();
    end;

    // ----- a page extension on the part: OnQueryClosePage (XQ), OnClosePage (XC), both (XB) -----

    [Test]
    procedure Ext_XQE2()
    begin
        CloseLeftOverPages();
        Check('rows=1 P.query 23310;X.query 23310;T.query OK 23320 true;E.query 23320 true;P.close 23310;T.close 23320 true;E.close 23320 true;~o~g~g', CardXQ(233, 2));
    end;

    [Test]
    procedure Ext_XQE1()
    begin
        Check('rows=0 P.query 23410;X.query 23410;T.query OK 0 false;E.query 0 false;P.close 23410;T.close 0 false;E.close 0 false;~o~g~g', CardXQ(234, 1));
    end;

    [Test]
    [HandlerFunctions('HandleCardXQ')]
    procedure Ext_XQM2()
    begin
        Check('rows=1 P.query 23510;X.query 23510;T.query LookupCancel 23520 true;E.query 23520 true;P.close 23510;T.close 23520 true;E.close 23520 true;~o~g~m', Modal(Page::"LT GRP Card XQ", 235, 2, ''));
    end;

    [Test]
    [HandlerFunctions('HandleCardXQ')]
    procedure Ext_XQM1()
    begin
        Check('rows=0 P.query 23610;X.query 23610;T.query LookupCancel 0 false;E.query 0 false;P.close 23610;T.close 0 false;E.close 0 false;~o~g~m', Modal(Page::"LT GRP Card XQ", 236, 1, ''));
    end;

    [Test]
    procedure Ext_XCE2()
    begin
        Check('rows=1 P.query 23710;T.query OK 23720 true;E.query 23720 true;P.close 23710;X.close 23710;T.close 23720 true;E.close 23720 true;~o~g~g', CardXC(237, 2));
    end;

    [Test]
    procedure Ext_XCE1()
    begin
        Check('rows=0 P.query 23810;T.query OK 0 false;E.query 0 false;P.close 23810;X.close 23810;T.close 0 false;E.close 0 false;~o~g~g', CardXC(238, 1));
    end;

    [Test]
    [HandlerFunctions('HandleCardXC')]
    procedure Ext_XCM2()
    begin
        Check('rows=1 P.query 23910;T.query LookupCancel 23920 true;E.query 23920 true;P.close 23910;X.close 23910;T.close 23920 true;E.close 23920 true;~o~g~m', Modal(Page::"LT GRP Card XC", 239, 2, ''));
    end;

    [Test]
    [HandlerFunctions('HandleCardXC')]
    procedure Ext_XCM1()
    begin
        Check('rows=0 P.query 24010;T.query LookupCancel 0 false;E.query 0 false;P.close 24010;X.close 24010;T.close 0 false;E.close 0 false;~o~g~m', Modal(Page::"LT GRP Card XC", 240, 1, ''));
    end;

    [Test]
    procedure Ext_XBE2()
    begin
        Check('rows=1 P.query 24110;X.query 24110;T.query OK 24120 true;E.query 24120 true;P.close 24110;X.close 24110;T.close 24120 true;E.close 24120 true;~o~g~g', CardXB(241, 2));
    end;

    [Test]
    procedure Ext_XBE1()
    begin
        Check('rows=0 P.query 24210;X.query 24210;T.query OK 0 false;E.query 0 false;P.close 24210;X.close 24210;T.close 0 false;E.close 0 false;~o~g~g', CardXB(242, 1));
    end;

    [Test]
    [HandlerFunctions('HandleCardXB')]
    procedure Ext_XBM2()
    begin
        Check('rows=1 P.query 24310;X.query 24310;T.query LookupCancel 24320 true;E.query 24320 true;P.close 24310;X.close 24310;T.close 24320 true;E.close 24320 true;~o~g~m', Modal(Page::"LT GRP Card XB", 243, 2, ''));
    end;

    [Test]
    [HandlerFunctions('HandleCardXB')]
    procedure Ext_XBM1()
    begin
        Check('rows=0 P.query 24410;X.query 24410;T.query LookupCancel 0 false;E.query 0 false;P.close 24410;X.close 24410;T.close 0 false;E.close 0 false;~o~g~m', Modal(Page::"LT GRP Card XB", 244, 1, ''));
    end;

    [Test]
    procedure Ext_DocXBE2()
    begin
        Check('rows=1 P.query 24510;X.query 24510;T.query OK 24520 true;E.query 24520 true;P.close 24510;X.close 24510;T.close 24520 true;E.close 24520 true;~o~g~g', DocXB(245, 2));
    end;

    [Test]
    procedure Ext_DocXBE1()
    begin
        Check('rows=0 P.query 24610;X.query 24610;T.query OK 0 false;E.query 0 false;P.close 24610;X.close 24610;T.close 0 false;E.close 0 false;~o~g~g', DocXB(246, 1));
    end;

    [Test]
    [HandlerFunctions('HandleDocXB')]
    procedure Ext_DocXBM2()
    begin
        Check('rows=1 P.query 24710;X.query 24710;T.query LookupCancel 24720 true;E.query 24720 true;P.close 24710;X.close 24710;T.close 24720 true;E.close 24720 true;~o~g~m', Modal(Page::"LT GRP Doc XB", 247, 2, ''));
    end;

    [Test]
    [HandlerFunctions('HandleDocXB')]
    procedure Ext_DocXBM1()
    begin
        Check('rows=0 P.query 24810;X.query 24810;T.query LookupCancel 0 false;E.query 0 false;P.close 24810;X.close 24810;T.close 0 false;E.close 0 false;~o~g~m', Modal(Page::"LT GRP Doc XB", 248, 1, ''));
    end;
}
