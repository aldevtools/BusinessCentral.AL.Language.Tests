// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowCloseShapesFixtures.al (table 90570, log 90570, subscribers 90571, pages 90580-90584)
// Probe: every expected line was recorded on a BC 28.5 service tier with a standalone app (al-runner issue 12725).
// local object: the test codeunit and the fixtures in GoneRowCloseShapesFixtures.al.
// Facts: a card or document page closes because an action on it deleted the page's row, and a subscriber of
//   OnQueryClosePageEvent or OnClosePageEvent raises an error. Five ways to raise it: Get of the deleted row, Modify after
//   setting the deleted row's number, FieldError, a division by zero, Error(ErrorInfo).
//   - OnClosePageEvent: "One or more errors occurred while closing the page." (TestWrapped) with the error text on the next
//     line, with or without a MessageHandler.
//   - OnQueryClosePageEvent, no MessageHandler: the text is shown as a Message, so the call fails with MissingUIHandler
//     (TestWrapped:MissingUIHandler when no row is left) and the page closes.
//   - OnQueryClosePageEvent, with a MessageHandler: the page stays open, and the next Close() raises the error with its own
//     error code. After the failed Modify with no row left, that second close shows the deleted row's number.
// Each cell runs one page from a fresh set of rows and compares one line of everything that ran: 'T.' = page trigger,
//   'E.' = event subscriber; 'ok'/'raised' and 'err=' follow each TestPage step or RunModal. Cell names: E = OpenEdit,
//   M = RunModal, DocE = OpenEdit of a Document page; 2/1 = rows before the delete; q/c = OnQueryClosePageEvent /
//   OnClosePageEvent; _h = with a MessageHandler.
// Not measured: BC 27.5 and 29.0; the page's own triggers raising these five kinds; a page with a part.
// BC versions: 27 to 29 (CI matrix)

codeunit 90573 "LT GRE Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT GRE Log";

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
        end;
    end;

    [TryFunction]
    local procedure ModalTry(var Row: Record "LT GRE Head")
    begin
        Log.Add('result ' + Format(Page.RunModal(Page::"LT GRE Card", Row)));
    end;

    // A MessageHandler the close did not call has to run once, or the test runner fails the test.
    local procedure UseMessageHandler()
    begin
        Message('handler used');
        Log.Take();
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "LT GRE Card")
    begin
        Log.Take();
        Log.Done(StepCard(P, 1));
        Log.Done(StepCard(P, 2));
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Log.Add('message ' + Message);
    end;
}
