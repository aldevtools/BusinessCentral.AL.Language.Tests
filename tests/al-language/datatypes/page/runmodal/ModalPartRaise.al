// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: own objects in ModalPartRaiseFixtures.al (names start with LT MXE)
// Area: a part's OnQueryClosePageEvent subscriber raises while the host closes; a modal page handler catches the error.
// Probe: from al-runner issue 11616.
// What BC did (measured on 28.5): an error that reaches the ModalPageHandler closes the page. Nothing is asked again and no
//   close trigger runs; a handler that returns gives RunModal the action of its OK. Error('') of the subscriber shows no
//   message and leaves an empty last error: a modal OK returns and the platform close asks again, TestPage.Close returns,
//   TestPage.OK returns and the page is asked again later.
// BC versions: 27, 28, 29
// Test names: Host_Kind_{A allows, R refuses}{1 raises once, N every time}_WhatTheHandlerDoes. Host_{R,A}... for Error('').
codeunit 87018 "LT MXE Caught Raise"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT MXE Log";

    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_return() begin Card('S', false, false, 'return', false, Returned('S', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_return() begin Card('S', false, true, 'return', false, Returned('S', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_RN_return() begin Card('S', true, false, 'return', false, Returned('S', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_R1_return() begin Card('S', true, true, 'return', false, Returned('S', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_AN_return() begin Card('Q', false, false, 'return', false, Returned('Q', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_A1_return() begin Card('Q', false, true, 'return', false, Returned('Q', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_RN_return() begin Card('Q', true, false, 'return', false, Returned('Q', 'OK')); end;
    [Test] [HandlerFunctions('HC')] procedure CardLookup_S_A1_return() begin Card('S', false, true, 'return', true, Returned('S', 'LookupOK')); end;

    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_own() begin Card('S', false, false, 'own', false, Own('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_own() begin Card('S', false, true, 'own', false, Own('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_RN_own() begin Card('S', true, false, 'own', false, Own('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_R1_own() begin Card('S', true, true, 'own', false, Own('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_AN_own() begin Card('Q', false, false, 'own', false, Own('Q')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_A1_own() begin Card('Q', false, true, 'own', false, Own('Q')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_RN_own() begin Card('Q', true, false, 'own', false, Own('Q')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_R1_own() begin Card('Q', true, true, 'own', false, Own('Q')); end;
    [Test] [HandlerFunctions('HC')] procedure CardLookup_S_AN_own() begin Card('S', false, false, 'own', true, Own('S')); end;
    [Test] [HandlerFunctions('HC')] procedure CardLookup_S_A1_own() begin Card('S', false, true, 'own', true, Own('S')); end;

    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_cancel() begin Card('S', false, false, 'cancel', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_cancel() begin Card('S', false, true, 'cancel', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_RN_cancel() begin Card('S', true, false, 'cancel', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_R1_cancel() begin Card('S', true, true, 'cancel', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_AN_cancel() begin Card('Q', false, false, 'cancel', false, NotOpen('Q')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_Q_A1_cancel() begin Card('Q', false, true, 'cancel', false, NotOpen('Q')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_ok() begin Card('S', false, false, 'ok', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_ok() begin Card('S', false, true, 'ok', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_close() begin Card('S', false, false, 'close', false, NotOpen('S')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_close() begin Card('S', false, true, 'close', false, NotOpen('S')); end;

    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_same() begin Card('S', false, false, 'same', false, Ended('S', 'Unhandled UI: Message SUBERR', 'Dialog')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_same() begin Card('S', false, true, 'same', false, Ended('S', 'Unhandled UI: Message SUBERR', 'Dialog')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_AN_empty() begin Card('S', false, false, 'empty', false, Ended('S', '', 'Dialog')); end;
    [Test] [HandlerFunctions('HC')] procedure Card_S_A1_empty() begin Card('S', false, true, 'empty', false, Ended('S', '', 'Dialog')); end;

    [Test] [HandlerFunctions('HL')] procedure List_S_AN_return() begin List('S', false, false, 'return', Returned('S', 'OK')); end;
    [Test] [HandlerFunctions('HL')] procedure List_S_A1_return() begin List('S', false, true, 'return', Returned('S', 'OK')); end;
    [Test] [HandlerFunctions('HL')] procedure List_S_AN_own() begin List('S', false, false, 'own', Own('S')); end;
    [Test] [HandlerFunctions('HL')] procedure List_S_A1_own() begin List('S', false, true, 'own', Own('S')); end;
    [Test] [HandlerFunctions('HL')] procedure List_S_AN_cancel() begin List('S', false, false, 'cancel', NotOpen('S')); end;
    [Test] [HandlerFunctions('HL')] procedure List_S_A1_cancel() begin List('S', false, true, 'cancel', NotOpen('S')); end;

    local procedure UiText(Kind: Text): Text
    begin
        if Kind = 'Q' then
            exit('Unhandled UI: Confirm SUBQ');
        exit('Unhandled UI: Message SUBERR');
    end;

    local procedure UiCode(Kind: Text): Text
    begin
        if Kind = 'Q' then
            exit('TestWrapped');
        exit('TestWrapped:MissingUIHandler');
    end;

    local procedure CaughtTrace(Kind: Text): Text
    begin
        exit('R.t|R.s|caught(' + UiCode(Kind) + ',' + UiText(Kind) + ')|');
    end;

    local procedure Returned(Kind: Text; CloseAction: Text): Text
    begin
        exit('RES trace=' + CaughtTrace(Kind) + 'hret|A=' + CloseAction + '| msg= [back err=' + UiText(Kind) + ' code=' + UiCode(Kind) + ' w=0] err=RETURNED code=Dialog w=0');
    end;

    local procedure Ended(Kind: Text; LastText: Text; LastCode: Text): Text
    begin
        exit('RES trace=' + CaughtTrace(Kind) + ' msg= [] err=' + LastText + ' code=' + LastCode + ' w=0');
    end;

    local procedure Own(Kind: Text): Text
    begin
        exit(Ended(Kind, 'OWN', 'Dialog'));
    end;

    local procedure NotOpen(Kind: Text): Text
    begin
        exit(Ended(Kind, 'The TestPage is not open.', 'TestPageNotOpened'));
    end;

    local procedure RunCard(Lookup: Boolean)
    var
        P: Page "LT MXE Card";
        CloseAction: Action;
    begin
        P.LookupMode(Lookup);
        CloseAction := P.RunModal();
        Log.Mark('A=' + Format(CloseAction, 0, 9));
        Log.Back();
    end;

    local procedure RunList()
    var
        P: Page "LT MXE List";
        CloseAction: Action;
    begin
        CloseAction := P.RunModal();
        Log.Mark('A=' + Format(CloseAction, 0, 9));
        Log.Back();
    end;

    local procedure Card(Kind: Text; Refuse: Boolean; Once: Boolean; Next: Text; Lookup: Boolean; Expected: Text)
    begin
        Log.Arm(Kind, Refuse, Once, Next);
        asserterror RunCard(Lookup);
        Assert.AreEqual(Expected, Log.Result(), 'what BC showed');
    end;

    local procedure List(Kind: Text; Refuse: Boolean; Once: Boolean; Next: Text; Expected: Text)
    begin
        Log.Arm(Kind, Refuse, Once, Next);
        asserterror RunList();
        Assert.AreEqual(Expected, Log.Result(), 'what BC showed');
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "LT MXE Card")
    begin
        asserterror P.OK().Invoke();
        Log.Caught();
        case Log.HandlerNext() of
            'own':
                Error('OWN');
            'same':
                Error(GetLastErrorText());
            'empty':
                Error('');
            'cancel':
                P.Cancel().Invoke();
            'ok':
                P.OK().Invoke();
            'close':
                P.Close();
        end;
        Log.Mark('hret');
    end;

    [ModalPageHandler]
    procedure HL(var P: TestPage "LT MXE List")
    begin
        asserterror P.OK().Invoke();
        Log.Caught();
        case Log.HandlerNext() of
            'own':
                Error('OWN');
            'cancel':
                P.Cancel().Invoke();
        end;
        Log.Mark('hret');
    end;
}

// Error('') of the subscriber. MH = with a MessageHandler (the test sends END itself), No = without one.
codeunit 87019 "LT MXE Empty Raise"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT MXE Log";

    [Test] [HandlerFunctions('MH,HC')] procedure Card_RN_MH() begin DoModal(true, false, 1, true, Asked('[END];', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('HC')] procedure Card_RN_No() begin DoModal(true, false, 1, false, Asked('', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('MH,HC')] procedure Card_AN_MH() begin DoModal(false, false, 1, true, Asked('[END];', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('HC')] procedure Card_AN_No() begin DoModal(false, false, 1, false, Asked('', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('HP')] procedure CardCP_RN_No() begin DoModal(true, false, 2, false, Asked('', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('HF')] procedure CardFB_RN_No() begin DoModal(true, false, 3, false, Asked('', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('HL')] procedure List_RN_No() begin DoModal(true, false, 4, false, Asked('', '', 'Dialog', 2)); end;
    [Test] [HandlerFunctions('HL')] procedure List_AN_No() begin DoModal(false, false, 4, false, Asked('', '', 'Dialog', 2)); end;

    // Raised once: the second walk asks again, and here the refusal or the host answers.
    [Test] [HandlerFunctions('HC')] procedure Card_R1_No() begin DoModal(true, true, 1, false, Asked('', 'The page cannot be closed at this time.', 'FormCloseNotAllowed', 1)); end;
    [Test] [HandlerFunctions('HC')] procedure Card_A1_No() begin DoModal(false, true, 1, false, 'RES trace=R.t|R.s|hret|R.t|R.s|O.t|H.t(OK)|R.c|O.c|H.c|A=OK| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0'); end;

    // The handler catches nothing from the OK, so its asserterror fails and the platform close does not ask again.
    [Test] [HandlerFunctions('HCatch')] procedure Card_RN_Catch() begin DoModal(true, false, 1, false, NoErrorCaught()); end;
    [Test] [HandlerFunctions('HCatch')] procedure Card_AN_Catch() begin DoModal(false, false, 1, false, NoErrorCaught()); end;

    [Test] [HandlerFunctions('MH')] procedure CardClose_RN_MH() begin DoOpened(true, 'CardClose', true, Closed('[END];')); end;
    [Test] procedure CardClose_RN_No() begin DoOpened(true, 'CardClose', false, Closed('')); end;
    [Test] procedure CardClose_AN_No() begin DoOpened(false, 'CardClose', false, Closed('')); end;
    [Test] procedure CardViewClose_RN_No() begin DoOpened(true, 'CardViewClose', false, Closed('')); end;
    [Test] procedure ListClose_RN_No() begin DoOpened(true, 'ListClose', false, Closed('')); end;
    [Test] procedure CardOk_RN_No() begin DoOpened(true, 'CardOk', false, AskedLater()); end;
    [Test] procedure CardOk_AN_No() begin DoOpened(false, 'CardOk', false, AskedLater()); end;
    [Test] procedure ListOk_RN_No() begin DoOpened(true, 'ListOk', false, AskedLater()); end;

    local procedure Asked(Messages: Text; LastText: Text; LastCode: Text; Writes: Integer): Text
    var
        CloseAction: Text;
    begin
        CloseAction := 'None';
        exit(StrSubstNo('RES trace=R.t|R.s|hret|R.t|R.s|A=%1| msg=%2 [back err=%3 code=%4 w=%5] err=RETURNED code=Dialog w=0', CloseAction, Messages, LastText, LastCode, Writes));
    end;

    local procedure NoErrorCaught(): Text
    begin
        exit('RES trace=R.t|R.s|R.t|R.s| msg= [] err=An error was expected inside an ASSERTERROR statement. code=AssertError w=0');
    end;

    local procedure Closed(Messages: Text): Text
    begin
        exit('RES trace=R.t|R.s|ret| msg=' + Messages + ' [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0');
    end;

    local procedure AskedLater(): Text
    begin
        exit('RES trace=R.t|R.s|ret|R.t|R.s| msg= [back err= code=Dialog w=1] err= code=Dialog w=0');
    end;

    local procedure Modal(Host: Integer)
    var
        C: Page "LT MXE Card";
        P: Page "LT MXE Card CP";
        F: Page "LT MXE Card FB";
        L: Page "LT MXE List";
        CloseAction: Action;
    begin
        case Host of
            1:
                CloseAction := C.RunModal();
            2:
                CloseAction := P.RunModal();
            3:
                CloseAction := F.RunModal();
            4:
                CloseAction := L.RunModal();
        end;
        Log.Mark('A=' + Format(CloseAction, 0, 9));
        Log.Back();
    end;

    local procedure Opened(What: Text)
    var
        C: TestPage "LT MXE Card";
        L: TestPage "LT MXE List";
    begin
        case What of
            'CardClose':
                begin
                    C.OpenEdit();
                    C.Close();
                end;
            'CardViewClose':
                begin
                    C.OpenView();
                    C.Close();
                end;
            'CardOk':
                begin
                    C.OpenEdit();
                    C.OK().Invoke();
                end;
            'ListClose':
                begin
                    L.OpenEdit();
                    L.Close();
                end;
            'ListOk':
                begin
                    L.OpenEdit();
                    L.OK().Invoke();
                end;
        end;
        Log.Mark('ret');
        Log.Back();
    end;

    local procedure DoModal(Refuse: Boolean; Once: Boolean; Host: Integer; Send: Boolean; Expected: Text)
    begin
        Log.Arm('E', Refuse, Once, '');
        asserterror Modal(Host);
        if Send then
            Message('END');
        Assert.AreEqual(Expected, Log.Result(), 'what BC showed');
    end;

    local procedure DoOpened(Refuse: Boolean; What: Text; Send: Boolean; Expected: Text)
    begin
        Log.Arm('E', Refuse, false, '');
        asserterror Opened(What);
        if Send then
            Message('END');
        Assert.AreEqual(Expected, Log.Result(), 'what BC showed');
    end;

    [MessageHandler]
    procedure MH(Message: Text[1024])
    begin
        Log.Msg('[' + Message + ']');
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "LT MXE Card")
    begin
        P.OK().Invoke();
        Log.Mark('hret');
    end;

    [ModalPageHandler]
    procedure HCatch(var P: TestPage "LT MXE Card")
    begin
        asserterror P.OK().Invoke();
        Log.Caught();
        Log.Mark('hret');
    end;

    [ModalPageHandler]
    procedure HP(var P: TestPage "LT MXE Card CP")
    begin
        P.OK().Invoke();
        Log.Mark('hret');
    end;

    [ModalPageHandler]
    procedure HF(var P: TestPage "LT MXE Card FB")
    begin
        P.OK().Invoke();
        Log.Mark('hret');
    end;

    [ModalPageHandler]
    procedure HL(var P: TestPage "LT MXE List")
    begin
        P.OK().Invoke();
        Log.Mark('hret');
    end;
}
