// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: own objects in ModalCloseHostMatrixFixtures.al (names start with LT MXS)
// Area: close order, refusal and error of a part per host page type, part kind, part area and close route.
// Probe: from al-runner issue 11616.
// What BC did (measured on 28.5): the host page type and the part kind change nothing. The part under test is asked first
//   (trigger, then subscriber), then the other part, then the host. A part that refuses or raises ends that walk. A modal
//   OK asks a second time when the handler has returned. A subscriber error after an allowing trigger is shown as a
//   message like one after a refusing trigger; without a MessageHandler the close fails with Unhandled UI. Error('')
//   shows nothing. A page left open closes after its test and keeps what the subscriber wrote. A Worksheet cannot be
//   opened with OpenNew.
// BC versions: 27, 28, 29
// Kinds: P plain, R trigger refuses, V subscriber refuses, TS / TE trigger Error with text / empty, SA / EA subscriber
//   Error with text / empty after an allowing trigger, SR / ER the same after a refusing trigger.
// Not measured: the built-in Cancel of a page that is not in lookup mode (BC finds no such action).

codeunit 95398 "LT MXS Modal Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT MXS Log";
        PlainTok: Label 'trace=R.t|R.s|O.t|H.t|R.c|O.c|H.c|hret|A=OK| msg= [back err= code= w=1] err=RETURNED code=Dialog', Locked = true;
        LookupPlainTok: Label 'trace=R.t|R.s|O.t|H.t|R.c|O.c|H.c|hret|A=LookupOK| msg= [back err= code= w=1] err=RETURNED code=Dialog', Locked = true;
        StaticPlainTok: Label 'trace=R.t|R.s|O.t|H.t|R.c|O.c|H.c|hret|A=None| msg= [back err= code= w=1] err=RETURNED code=Dialog', Locked = true;
        RefusedTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg= [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=2] err=RETURNED code=Dialog', Locked = true;
        TriggerTextTok: Label 'trace=R.t|hret|R.t|A=None| msg=[TRIGERR][TRIGERR] [back err=TRIGERR code=Dialog w=2] err=RETURNED code=Dialog', Locked = true;
        TriggerEmptyTok: Label 'trace=R.t|hret|R.t|A=None| msg= [back err= code=Dialog w=2] err=RETURNED code=Dialog', Locked = true;
        SubTextTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg=[SUBERR][SUBERR] [back err=SUBERR code=Dialog w=2] err=RETURNED code=Dialog', Locked = true;
        SubEmptyTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg= [back err= code=Dialog w=2] err=RETURNED code=Dialog', Locked = true;
        RaiseUnhandledTok: Label 'trace=R.t|R.s| msg= [] err=Unhandled UI: Message SUBERR code=TestWrapped:MissingUIHandler w=0', Locked = true;
        RaiseShownTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg=[SUBERR];[SUBERR];[END]; [back err=SUBERR code=Dialog w=2] err=RETURNED code=Dialog w=0', Locked = true;
        RaiseEmptyTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg= [back err= code=Dialog w=2] err=RETURNED code=Dialog w=0', Locked = true;
        RaiseEmptyHandlerTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg=[END]; [back err= code=Dialog w=2] err=RETURNED code=Dialog w=0', Locked = true;

    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12')] procedure Ok_P() begin Modal('P', 1, 12, PlainTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12')] procedure Ok_R() begin Modal('R', 1, 12, RefusedTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12')] procedure Ok_V() begin Modal('V', 1, 12, RefusedTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12,MH')] procedure Ok_TS() begin Modal('TS', 1, 12, TriggerTextTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12')] procedure Ok_TE() begin Modal('TE', 1, 12, TriggerEmptyTok); end;
    [Test] [HandlerFunctions('H11,H12,MH')] procedure Ok_FactBox_SA() begin Modal('SA', 11, 12, SubTextTok); end;
    [Test] [HandlerFunctions('H11,H12')] procedure Ok_FactBox_EA() begin Modal('EA', 11, 12, SubEmptyTok); end;
    [Test] [HandlerFunctions('H11,H12,MH')] procedure Ok_FactBox_SR() begin Modal('SR', 11, 12, SubTextTok); end;
    [Test] [HandlerFunctions('H11,H12')] procedure Ok_FactBox_ER() begin Modal('ER', 11, 12, SubEmptyTok); end;

    // Forms of a modal run on Document, ListPlus and Worksheet: L a Page variable in lookup mode, S static
    // Page.RunModal(Id), T static Page.RunModal(Id, Rec).
    [Test] [HandlerFunctions('H5,H7,H9')] procedure Form_L_P() begin Forms('L', 'P', LookupPlainTok); end;
    [Test] [HandlerFunctions('H5,H7,H9')] procedure Form_L_R() begin Forms('L', 'R', RefusedTok); end;
    [Test] [HandlerFunctions('H5,H7,H9,MH')] procedure Form_L_SA() begin Forms('L', 'SA', SubTextTok); end;
    [Test] [HandlerFunctions('H5,H7,H9')] procedure Form_S_P() begin Forms('S', 'P', StaticPlainTok); end;
    [Test] [HandlerFunctions('H5,H7,H9')] procedure Form_S_R() begin Forms('S', 'R', RefusedTok); end;
    [Test] [HandlerFunctions('H5,H7,H9,MH')] procedure Form_S_SA() begin Forms('S', 'SA', SubTextTok); end;
    [Test] [HandlerFunctions('H5,H7,H9')] procedure Form_T_P() begin Forms('T', 'P', StaticPlainTok); end;
    [Test] [HandlerFunctions('H5,H7,H9')] procedure Form_T_R() begin Forms('T', 'R', RefusedTok); end;
    [Test] [HandlerFunctions('H5,H7,H9,MH')] procedure Form_T_SA() begin Forms('T', 'SA', SubTextTok); end;

    // The subscriber writes and raises, per host: without and with a MessageHandler.
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10')] procedure Raise_SA() begin RaiseModal('SA', false, RaiseUnhandledTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10')] procedure Raise_EA() begin RaiseModal('EA', false, RaiseEmptyTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10')] procedure Raise_ER() begin RaiseModal('ER', false, RaiseEmptyTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,MH')] procedure Raise_SA_Handler() begin RaiseModal('SA', true, RaiseShownTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,MH')] procedure Raise_EA_Handler() begin RaiseModal('EA', true, RaiseEmptyHandlerTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,MH')] procedure Raise_ER_Handler() begin RaiseModal('ER', true, RaiseEmptyHandlerTok); end;

    local procedure Modal(Kind: Text; First: Integer; Last: Integer; Expected: Text)
    var
        N: Integer;
    begin
        for N := First to Last do begin
            T.Arm(Kind, false);
            asserterror Run(N);
            Assert.AreEqual(Expected, T.State(), StrSubstNo('host H%1', N));
        end;
    end;

    local procedure Forms(Form: Text; Kind: Text; Expected: Text)
    var
        N: Integer;
    begin
        foreach N in Hosts() do begin
            T.Arm(Kind, false);
            asserterror RunForm(N, Form);
            Assert.AreEqual(Expected, T.State(), StrSubstNo('host H%1', N));
        end;
    end;

    local procedure RaiseModal(Kind: Text; Handler: Boolean; Expected: Text)
    var
        N: Integer;
    begin
        for N := 1 to 10 do begin
            T.Arm(Kind, true);
            asserterror Run(N);
            if Handler then
                Message('END');
            Assert.AreEqual(Expected, T.StateAndRows(), StrSubstNo('host H%1', N));
        end;
    end;

    local procedure Hosts() Result: List of [Integer]
    begin
        Result.Add(5);
        Result.Add(7);
        Result.Add(9);
    end;

    local procedure Run(N: Integer)
    var
        P1: Page "LT MXS H1";
        P2: Page "LT MXS H2";
        P3: Page "LT MXS H3";
        P4: Page "LT MXS H4";
        P5: Page "LT MXS H5";
        P6: Page "LT MXS H6";
        P7: Page "LT MXS H7";
        P8: Page "LT MXS H8";
        P9: Page "LT MXS H9";
        P10: Page "LT MXS H10";
        P11: Page "LT MXS H11";
        P12: Page "LT MXS H12";
        A: Action;
    begin
        case N of
            1: A := P1.RunModal();
            2: A := P2.RunModal();
            3: A := P3.RunModal();
            4: A := P4.RunModal();
            5: A := P5.RunModal();
            6: A := P6.RunModal();
            7: A := P7.RunModal();
            8: A := P8.RunModal();
            9: A := P9.RunModal();
            10: A := P10.RunModal();
            11: A := P11.RunModal();
            12: A := P12.RunModal();
        end;
        T.Mark('A=' + Format(A, 0, 9));
        T.Back();
    end;

    local procedure RunForm(N: Integer; Form: Text)
    var
        Row: Record "LT MXS Row";
        P5: Page "LT MXS H5";
        P7: Page "LT MXS H7";
        P9: Page "LT MXS H9";
        A: Action;
    begin
        case Form of
            'L':
                case N of
                    5:
                        begin
                            P5.LookupMode(true);
                            A := P5.RunModal();
                        end;
                    7:
                        begin
                            P7.LookupMode(true);
                            A := P7.RunModal();
                        end;
                    9:
                        begin
                            P9.LookupMode(true);
                            A := P9.RunModal();
                        end;
                end;
            'S':
                case N of
                    5: Page.RunModal(Page::"LT MXS H5");
                    7: Page.RunModal(Page::"LT MXS H7");
                    9: Page.RunModal(Page::"LT MXS H9");
                end;
            'T':
                case N of
                    5: Page.RunModal(Page::"LT MXS H5", Row);
                    7: Page.RunModal(Page::"LT MXS H7", Row);
                    9: Page.RunModal(Page::"LT MXS H9", Row);
                end;
        end;
        T.Mark('A=' + Format(A, 0, 9));
        T.Back();
    end;

    [MessageHandler] procedure MH(Message: Text[1024]) begin T.Msg(Message); end;
    [ModalPageHandler] procedure H1(var P: TestPage "LT MXS H1") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H2(var P: TestPage "LT MXS H2") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H3(var P: TestPage "LT MXS H3") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H4(var P: TestPage "LT MXS H4") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H5(var P: TestPage "LT MXS H5") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H6(var P: TestPage "LT MXS H6") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H7(var P: TestPage "LT MXS H7") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H8(var P: TestPage "LT MXS H8") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H9(var P: TestPage "LT MXS H9") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H10(var P: TestPage "LT MXS H10") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H11(var P: TestPage "LT MXS H11") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure H12(var P: TestPage "LT MXS H12") begin P.OK().Invoke(); T.Mark('hret'); end;
}

codeunit 95399 "LT MXS Close Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT MXS Log";
        PlainTok: Label 'trace=open|R.t|R.s|O.t|H.t|R.c|O.c|H.c|ret| msg= [back err= code= w=1] err=RETURNED code=Dialog', Locked = true;
        RefusedTok: Label 'trace=open|R.t|R.s|ret| msg= [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=1] err=RETURNED code=Dialog', Locked = true;
        TriggerTextTok: Label 'trace=open|R.t|ret| msg=[TRIGERR] [back err=TRIGERR code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        TriggerEmptyTok: Label 'trace=open|R.t|ret| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        SubTextTok: Label 'trace=open|R.t|R.s|ret| msg=[SUBERR] [back err=SUBERR code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        SubEmptyTok: Label 'trace=open|R.t|R.s|ret| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        NoCreateTok: Label 'trace= msg= [] err=The view mode ''Create'' is not supported by the page ID ''%1''. code=NotSupportedPageViewMode', Locked = true;
        RaiseUnhandledTok: Label 'trace=open|R.t|R.s| msg= [] err=Unhandled UI: Message SUBERR code=MissingUIHandler w=0', Locked = true;
        RaiseShownTok: Label 'trace=open|R.t|R.s|ret| msg=[SUBERR];[END]; [back err=SUBERR code=Dialog w=1] err=RETURNED code=Dialog w=0', Locked = true;
        RaiseEmptyTok: Label 'trace=open|R.t|R.s|ret| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0', Locked = true;
        RaiseEmptyHandlerTok: Label 'trace=open|R.t|R.s|ret| msg=[END]; [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0', Locked = true;

    // TestPage.Close() after OpenEdit (E), OpenView (V) and OpenNew (N).
    [Test] procedure Close_P() begin Close('P', 1, 12, PlainTok); end;
    [Test] procedure Close_R() begin Close('R', 1, 12, RefusedTok); end;
    [Test] procedure Close_V() begin Close('V', 1, 12, RefusedTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_TS() begin Close('TS', 1, 12, TriggerTextTok); end;
    [Test] procedure Close_TE() begin Close('TE', 1, 12, TriggerEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_FactBox_SA() begin Close('SA', 11, 12, SubTextTok); end;
    [Test] procedure Close_FactBox_EA() begin Close('EA', 11, 12, SubEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_FactBox_SR() begin Close('SR', 11, 12, SubTextTok); end;
    [Test] procedure Close_FactBox_ER() begin Close('ER', 11, 12, SubEmptyTok); end;

    // The subscriber writes and raises, per host: without and with a MessageHandler. OpenNew on hosts 1 to 8.
    [Test] procedure Raise_SA() begin RaiseClose('SA', false, RaiseUnhandledTok); end;
    [Test] procedure Raise_EA() begin RaiseClose('EA', false, RaiseEmptyTok); end;
    [Test] procedure Raise_ER() begin RaiseClose('ER', false, RaiseEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure Raise_SA_Handler() begin RaiseClose('SA', true, RaiseShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure Raise_EA_Handler() begin RaiseClose('EA', true, RaiseEmptyHandlerTok); end;
    [Test] [HandlerFunctions('MH')] procedure Raise_ER_Handler() begin RaiseClose('ER', true, RaiseEmptyHandlerTok); end;

    local procedure Close(Kind: Text; First: Integer; Last: Integer; Expected: Text)
    var
        N: Integer;
        Mode: Text;
        Wanted: Text;
    begin
        for N := First to Last do
            foreach Mode in 'E,V,N'.Split(',') do begin
                Wanted := Expected;
                if (Mode = 'N') and (N = 9) then
                    Wanted := StrSubstNo(NoCreateTok, Format(Page::"LT MXS H9", 0, 9));
                if (Mode = 'N') and (N = 10) then
                    Wanted := StrSubstNo(NoCreateTok, Format(Page::"LT MXS H10", 0, 9));
                T.Arm(Kind, false);
                asserterror Run(N, Mode);
                Assert.AreEqual(Wanted, T.State(), StrSubstNo('host H%1 mode %2', N, Mode));
            end;
    end;

    local procedure RaiseClose(Kind: Text; Handler: Boolean; Expected: Text)
    var
        N: Integer;
        Mode: Text;
    begin
        for N := 1 to 10 do
            foreach Mode in 'E,V,N'.Split(',') do
                if (Mode <> 'N') or (N <= 8) then begin
                    T.Arm(Kind, true);
                    asserterror Run(N, Mode);
                    if Handler then
                        Message('END');
                    Assert.AreEqual(Expected, T.StateAndRows(), StrSubstNo('host H%1 mode %2', N, Mode));
                end;
    end;

    local procedure Run(N: Integer; Mode: Text)
    var
        P1: TestPage "LT MXS H1";
        P2: TestPage "LT MXS H2";
        P3: TestPage "LT MXS H3";
        P4: TestPage "LT MXS H4";
        P5: TestPage "LT MXS H5";
        P6: TestPage "LT MXS H6";
        P7: TestPage "LT MXS H7";
        P8: TestPage "LT MXS H8";
        P9: TestPage "LT MXS H9";
        P10: TestPage "LT MXS H10";
        P11: TestPage "LT MXS H11";
        P12: TestPage "LT MXS H12";
    begin
        case N of
            1:
                begin
                    case Mode of
                        'E': P1.OpenEdit();
                        'V': P1.OpenView();
                        'N': P1.OpenNew();
                    end;
                    T.Mark('open');
                    P1.Close();
                end;
            2:
                begin
                    case Mode of
                        'E': P2.OpenEdit();
                        'V': P2.OpenView();
                        'N': P2.OpenNew();
                    end;
                    T.Mark('open');
                    P2.Close();
                end;
            3:
                begin
                    case Mode of
                        'E': P3.OpenEdit();
                        'V': P3.OpenView();
                        'N': P3.OpenNew();
                    end;
                    T.Mark('open');
                    P3.Close();
                end;
            4:
                begin
                    case Mode of
                        'E': P4.OpenEdit();
                        'V': P4.OpenView();
                        'N': P4.OpenNew();
                    end;
                    T.Mark('open');
                    P4.Close();
                end;
            5:
                begin
                    case Mode of
                        'E': P5.OpenEdit();
                        'V': P5.OpenView();
                        'N': P5.OpenNew();
                    end;
                    T.Mark('open');
                    P5.Close();
                end;
            6:
                begin
                    case Mode of
                        'E': P6.OpenEdit();
                        'V': P6.OpenView();
                        'N': P6.OpenNew();
                    end;
                    T.Mark('open');
                    P6.Close();
                end;
            7:
                begin
                    case Mode of
                        'E': P7.OpenEdit();
                        'V': P7.OpenView();
                        'N': P7.OpenNew();
                    end;
                    T.Mark('open');
                    P7.Close();
                end;
            8:
                begin
                    case Mode of
                        'E': P8.OpenEdit();
                        'V': P8.OpenView();
                        'N': P8.OpenNew();
                    end;
                    T.Mark('open');
                    P8.Close();
                end;
            9:
                begin
                    case Mode of
                        'E': P9.OpenEdit();
                        'V': P9.OpenView();
                        'N': P9.OpenNew();
                    end;
                    T.Mark('open');
                    P9.Close();
                end;
            10:
                begin
                    case Mode of
                        'E': P10.OpenEdit();
                        'V': P10.OpenView();
                        'N': P10.OpenNew();
                    end;
                    T.Mark('open');
                    P10.Close();
                end;
            11:
                begin
                    case Mode of
                        'E': P11.OpenEdit();
                        'V': P11.OpenView();
                        'N': P11.OpenNew();
                    end;
                    T.Mark('open');
                    P11.Close();
                end;
            12:
                begin
                    case Mode of
                        'E': P12.OpenEdit();
                        'V': P12.OpenView();
                        'N': P12.OpenNew();
                    end;
                    T.Mark('open');
                    P12.Close();
                end;
        end;
        T.Mark('ret');
        T.Back();
    end;

    [MessageHandler] procedure MH(Message: Text[1024]) begin T.Msg(Message); end;
}

// Each test leaves its page open. The next test stores what the close left, and the last test reads all of them, so the
// tests run in the order written here.
codeunit 94395 "LT MXS Left Open Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT MXS Log";
        LeftTok: Label 'trace=R.t|R.s| msg= [] err= code= w=1', Locked = true;
        LeftShownTok: Label 'trace=R.t|R.s| msg=[END];[SUBERR]; [] err= code= w=1', Locked = true;
        LeftEmptyHandlerTok: Label 'trace=R.t|R.s| msg=[END]; [] err= code= w=1', Locked = true;

    [Test] procedure Left_SA_1() var P: TestPage "LT MXS H1"; begin Leave('SA_1', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_2() var P: TestPage "LT MXS H2"; begin Leave('SA_2', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_3() var P: TestPage "LT MXS H3"; begin Leave('SA_3', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_4() var P: TestPage "LT MXS H4"; begin Leave('SA_4', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_5() var P: TestPage "LT MXS H5"; begin Leave('SA_5', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_6() var P: TestPage "LT MXS H6"; begin Leave('SA_6', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_7() var P: TestPage "LT MXS H7"; begin Leave('SA_7', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_8() var P: TestPage "LT MXS H8"; begin Leave('SA_8', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_9() var P: TestPage "LT MXS H9"; begin Leave('SA_9', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_SA_10() var P: TestPage "LT MXS H10"; begin Leave('SA_10', 'SA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_1() var P: TestPage "LT MXS H1"; begin Leave('EA_1', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_2() var P: TestPage "LT MXS H2"; begin Leave('EA_2', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_3() var P: TestPage "LT MXS H3"; begin Leave('EA_3', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_4() var P: TestPage "LT MXS H4"; begin Leave('EA_4', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_5() var P: TestPage "LT MXS H5"; begin Leave('EA_5', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_6() var P: TestPage "LT MXS H6"; begin Leave('EA_6', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_7() var P: TestPage "LT MXS H7"; begin Leave('EA_7', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_8() var P: TestPage "LT MXS H8"; begin Leave('EA_8', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_9() var P: TestPage "LT MXS H9"; begin Leave('EA_9', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_EA_10() var P: TestPage "LT MXS H10"; begin Leave('EA_10', 'EA'); P.OpenEdit(); end;
    [Test] procedure Left_ER_1() var P: TestPage "LT MXS H1"; begin Leave('ER_1', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_2() var P: TestPage "LT MXS H2"; begin Leave('ER_2', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_3() var P: TestPage "LT MXS H3"; begin Leave('ER_3', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_4() var P: TestPage "LT MXS H4"; begin Leave('ER_4', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_5() var P: TestPage "LT MXS H5"; begin Leave('ER_5', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_6() var P: TestPage "LT MXS H6"; begin Leave('ER_6', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_7() var P: TestPage "LT MXS H7"; begin Leave('ER_7', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_8() var P: TestPage "LT MXS H8"; begin Leave('ER_8', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_9() var P: TestPage "LT MXS H9"; begin Leave('ER_9', 'ER'); P.OpenEdit(); end;
    [Test] procedure Left_ER_10() var P: TestPage "LT MXS H10"; begin Leave('ER_10', 'ER'); P.OpenEdit(); end;

    [Test] [HandlerFunctions('MH')] procedure Left_SAm_1() var P: TestPage "LT MXS H1"; begin Leave('SAm_1', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_2() var P: TestPage "LT MXS H2"; begin Leave('SAm_2', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_3() var P: TestPage "LT MXS H3"; begin Leave('SAm_3', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_4() var P: TestPage "LT MXS H4"; begin Leave('SAm_4', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_5() var P: TestPage "LT MXS H5"; begin Leave('SAm_5', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_6() var P: TestPage "LT MXS H6"; begin Leave('SAm_6', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_7() var P: TestPage "LT MXS H7"; begin Leave('SAm_7', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_8() var P: TestPage "LT MXS H8"; begin Leave('SAm_8', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_9() var P: TestPage "LT MXS H9"; begin Leave('SAm_9', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_SAm_10() var P: TestPage "LT MXS H10"; begin Leave('SAm_10', 'SA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_1() var P: TestPage "LT MXS H1"; begin Leave('EAm_1', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_2() var P: TestPage "LT MXS H2"; begin Leave('EAm_2', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_3() var P: TestPage "LT MXS H3"; begin Leave('EAm_3', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_4() var P: TestPage "LT MXS H4"; begin Leave('EAm_4', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_5() var P: TestPage "LT MXS H5"; begin Leave('EAm_5', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_6() var P: TestPage "LT MXS H6"; begin Leave('EAm_6', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_7() var P: TestPage "LT MXS H7"; begin Leave('EAm_7', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_8() var P: TestPage "LT MXS H8"; begin Leave('EAm_8', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_9() var P: TestPage "LT MXS H9"; begin Leave('EAm_9', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_EAm_10() var P: TestPage "LT MXS H10"; begin Leave('EAm_10', 'EA'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_1() var P: TestPage "LT MXS H1"; begin Leave('ERm_1', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_2() var P: TestPage "LT MXS H2"; begin Leave('ERm_2', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_3() var P: TestPage "LT MXS H3"; begin Leave('ERm_3', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_4() var P: TestPage "LT MXS H4"; begin Leave('ERm_4', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_5() var P: TestPage "LT MXS H5"; begin Leave('ERm_5', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_6() var P: TestPage "LT MXS H6"; begin Leave('ERm_6', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_7() var P: TestPage "LT MXS H7"; begin Leave('ERm_7', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_8() var P: TestPage "LT MXS H8"; begin Leave('ERm_8', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_9() var P: TestPage "LT MXS H9"; begin Leave('ERm_9', 'ER'); P.OpenEdit(); Message('END'); end;
    [Test] [HandlerFunctions('MH')] procedure Left_ERm_10() var P: TestPage "LT MXS H10"; begin Leave('ERm_10', 'ER'); P.OpenEdit(); Message('END'); end;

    [Test]
    procedure Left_Result()
    begin
        T.Next('');
        Stored('SA', LeftTok);
        Stored('EA', LeftTok);
        Stored('ER', LeftTok);
        Stored('SAm', LeftShownTok);
        Stored('EAm', LeftEmptyHandlerTok);
        Stored('ERm', LeftEmptyHandlerTok);
    end;

    local procedure Leave(Name: Text; Kind: Text)
    begin
        T.Next(Name);
        T.Arm(Kind, true);
    end;

    local procedure Stored(Prefix: Text; Expected: Text)
    var
        N: Integer;
        Name: Text;
    begin
        for N := 1 to 10 do begin
            Name := Prefix + '_' + Format(N, 0, 9);
            Assert.AreEqual(Expected, T.LeftState(Name), Name);
        end;
    end;

    [MessageHandler] procedure MH(Message: Text[1024]) begin T.Msg(Message); end;
}
