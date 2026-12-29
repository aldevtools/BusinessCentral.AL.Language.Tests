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

// One test codeunit: the log codeunit is SingleInstance.
codeunit 95398 "LT MXS Close Matrix"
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

    var
        CPlainTok: Label 'trace=open|R.t|R.s|O.t|H.t|R.c|O.c|H.c|ret| msg= [back err= code= w=1] err=RETURNED code=Dialog', Locked = true;
        CRefusedTok: Label 'trace=open|R.t|R.s|ret| msg= [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=1] err=RETURNED code=Dialog', Locked = true;
        CTriggerTextTok: Label 'trace=open|R.t|ret| msg=[TRIGERR] [back err=TRIGERR code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        CTriggerEmptyTok: Label 'trace=open|R.t|ret| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        CSubTextTok: Label 'trace=open|R.t|R.s|ret| msg=[SUBERR] [back err=SUBERR code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        CSubEmptyTok: Label 'trace=open|R.t|R.s|ret| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog', Locked = true;
        NoCreateTok: Label 'trace= msg= [] err=The view mode ''Create'' is not supported by the page ID ''%1''. code=NotSupportedPageViewMode', Locked = true;
        CRaiseUnhandledTok: Label 'trace=open|R.t|R.s| msg= [] err=Unhandled UI: Message SUBERR code=MissingUIHandler w=0', Locked = true;
        CRaiseShownTok: Label 'trace=open|R.t|R.s|ret| msg=[SUBERR];[END]; [back err=SUBERR code=Dialog w=1] err=RETURNED code=Dialog w=0', Locked = true;
        CRaiseEmptyTok: Label 'trace=open|R.t|R.s|ret| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0', Locked = true;
        CRaiseEmptyHandlerTok: Label 'trace=open|R.t|R.s|ret| msg=[END]; [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0', Locked = true;

    // TestPage.Close() after OpenEdit (E), OpenView (V) and OpenNew (N).
    [Test] procedure Close_P() begin Close('P', 1, 12, CPlainTok); end;
    [Test] procedure Close_R() begin Close('R', 1, 12, CRefusedTok); end;
    [Test] procedure Close_V() begin Close('V', 1, 12, CRefusedTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_TS() begin Close('TS', 1, 12, CTriggerTextTok); end;
    [Test] procedure Close_TE() begin Close('TE', 1, 12, CTriggerEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_FactBox_SA() begin Close('SA', 11, 12, CSubTextTok); end;
    [Test] procedure Close_FactBox_EA() begin Close('EA', 11, 12, CSubEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_FactBox_SR() begin Close('SR', 11, 12, CSubTextTok); end;
    [Test] procedure Close_FactBox_ER() begin Close('ER', 11, 12, CSubEmptyTok); end;

    // The subscriber writes and raises, per host: without and with a MessageHandler. OpenNew on hosts 1 to 8.
    [Test] procedure Close_Raise_SA() begin RaiseClose('SA', false, CRaiseUnhandledTok); end;
    [Test] procedure Close_Raise_EA() begin RaiseClose('EA', false, CRaiseEmptyTok); end;
    [Test] procedure Close_Raise_ER() begin RaiseClose('ER', false, CRaiseEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_Raise_SA_Handler() begin RaiseClose('SA', true, CRaiseShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_Raise_EA_Handler() begin RaiseClose('EA', true, CRaiseEmptyHandlerTok); end;
    [Test] [HandlerFunctions('MH')] procedure Close_Raise_ER_Handler() begin RaiseClose('ER', true, CRaiseEmptyHandlerTok); end;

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
                asserterror RunClose(N, Mode);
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
                    asserterror RunClose(N, Mode);
                    if Handler then
                        Message('END');
                    Assert.AreEqual(Expected, T.StateAndRows(), StrSubstNo('host H%1 mode %2', N, Mode));
                end;
    end;

    local procedure RunClose(N: Integer; Mode: Text)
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

    // Each test below leaves its page open. The next test stores what the close left, and Left_Result reads all of them,
    // so these tests run in the order written here.
    var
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

    // The cells below run on twenty hosts: the four Card and four other page types, as ListPart and CardPart, with the
    // part in the content area (H pages) and in the FactBoxes area (F pages). The page N of the order below.
    var
        OkPlainTok: Label 'trace=open|R.t|R.s|O.t|H.t|R.c|O.c|H.c|done| msg= [back err= code= w=1] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        OkRefusedTok: Label 'trace=open|R.t|R.s|done| msg= [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=1] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkTriggerTextTok: Label 'trace=open|R.t| msg= [] err=Unhandled UI: Message TRIGERR code=TestWrapped:MissingUIHandler w=0 then  err=The TestPage is not open.', Locked = true;
        OkTriggerEmptyTok: Label 'trace=open|R.t|done| msg= [back err= code=Dialog w=0] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkSubTextTok: Label 'trace=open|R.t|R.s| msg= [] err=Unhandled UI: Message SUBERR code=TestWrapped:MissingUIHandler w=0 then  err=The TestPage is not open.', Locked = true;
        OkSubEmptyTok: Label 'trace=open|R.t|R.s|done| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkPlainShownTok: Label 'trace=open|R.t|R.s|O.t|H.t|R.c|O.c|H.c|done| msg=[END]; [back err= code= w=1] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        OkRefusedShownTok: Label 'trace=open|R.t|R.s|done| msg=[END]; [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=1] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkTriggerTextShownTok: Label 'trace=open|R.t|done| msg=[TRIGERR];[END]; [back err=TRIGERR code=Dialog w=0] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkTriggerEmptyShownTok: Label 'trace=open|R.t|done| msg=[END]; [back err= code=Dialog w=0] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkSubTextShownTok: Label 'trace=open|R.t|R.s|done| msg=[SUBERR];[END]; [back err=SUBERR code=Dialog w=1] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        OkSubEmptyShownTok: Label 'trace=open|R.t|R.s|done| msg=[END]; [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0 then R.t|R.s|O.t|H.t|R.c|O.c|H.c|closed| err=PROBED', Locked = true;
        CloseRefusedTok: Label 'trace=open|R.t|R.s|done| msg= [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=1] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        CloseTriggerTextShownTok: Label 'trace=open|R.t|done| msg=[TRIGERR];[END]; [back err=TRIGERR code=Dialog w=0] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        CloseTriggerTextTok: Label 'trace=open|R.t| msg= [] err=Unhandled UI: Message TRIGERR code=MissingUIHandler w=0 then  err=The TestPage is not open.', Locked = true;
        CloseTriggerEmptyTok: Label 'trace=open|R.t|done| msg= [back err= code=Dialog w=0] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        CloseSubTextTok: Label 'trace=open|R.t|R.s| msg= [] err=Unhandled UI: Message SUBERR code=MissingUIHandler w=0 then  err=The TestPage is not open.', Locked = true;
        CloseSubTextShownTok: Label 'trace=open|R.t|R.s|done| msg=[SUBERR];[END]; [back err=SUBERR code=Dialog w=1] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        CloseSubEmptyTok: Label 'trace=open|R.t|R.s|done| msg= [back err= code=Dialog w=1] err=RETURNED code=Dialog w=0 then  err=The TestPage is not open.', Locked = true;
        FBPlainTok: Label 'trace=R.t|R.s|O.t|H.t|R.c|O.c|H.c|hret|A=OK| msg= [back err= code= w=1] err=RETURNED code=Dialog w=0', Locked = true;
        FBRefusedTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg= [back err=The page cannot be closed at this time. code=FormCloseNotAllowed w=2] err=RETURNED code=Dialog w=0', Locked = true;
        FBTriggerTextTok: Label 'trace=R.t| msg= [] err=Unhandled UI: Message TRIGERR code=TestWrapped:MissingUIHandler w=0', Locked = true;
        FBTriggerTextShownTok: Label 'trace=R.t|hret|R.t|A=None| msg=[TRIGERR];[TRIGERR];[END]; [back err=TRIGERR code=Dialog w=0] err=RETURNED code=Dialog w=0', Locked = true;
        FBTriggerEmptyTok: Label 'trace=R.t|hret|R.t|A=None| msg= [back err= code=Dialog w=0] err=RETURNED code=Dialog w=0', Locked = true;
        FBSubTextTok: Label 'trace=R.t|R.s| msg= [] err=Unhandled UI: Message SUBERR code=TestWrapped:MissingUIHandler w=0', Locked = true;
        FBSubTextShownTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg=[SUBERR];[SUBERR];[END]; [back err=SUBERR code=Dialog w=2] err=RETURNED code=Dialog w=0', Locked = true;
        FBSubEmptyTok: Label 'trace=R.t|R.s|hret|R.t|R.s|A=None| msg= [back err= code=Dialog w=2] err=RETURNED code=Dialog w=0', Locked = true;

    // Test-page OK().Invoke() on a page the test opened.
    [Test] procedure TestOk_P() begin TestOk('P', false, OkPlainTok); end;
    [Test] procedure TestOk_R() begin TestOk('R', false, OkRefusedTok); end;
    [Test] procedure TestOk_V() begin TestOk('V', false, OkRefusedTok); end;
    [Test] procedure TestOk_TS() begin TestOk('TS', false, OkTriggerTextTok); end;
    [Test] procedure TestOk_TE() begin TestOk('TE', false, OkTriggerEmptyTok); end;
    [Test] procedure TestOk_SA() begin TestOk('SA', false, OkSubTextTok); end;
    [Test] procedure TestOk_EA() begin TestOk('EA', false, OkSubEmptyTok); end;
    [Test] procedure TestOk_SR() begin TestOk('SR', false, OkSubTextTok); end;
    [Test] procedure TestOk_ER() begin TestOk('ER', false, OkSubEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_P_MH() begin TestOk('P', true, OkPlainShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_R_MH() begin TestOk('R', true, OkRefusedShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_V_MH() begin TestOk('V', true, OkRefusedShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_TS_MH() begin TestOk('TS', true, OkTriggerTextShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_TE_MH() begin TestOk('TE', true, OkTriggerEmptyShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_SA_MH() begin TestOk('SA', true, OkSubTextShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_EA_MH() begin TestOk('EA', true, OkSubEmptyShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_SR_MH() begin TestOk('SR', true, OkSubTextShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TestOk_ER_MH() begin TestOk('ER', true, OkSubEmptyShownTok); end;

    // TestPage.Close: the FactBoxes hosts; SR, which no test above holds for it, on all hosts.
    [Test] procedure TClose_P() begin TClose('P', false, OkPlainTok); end;
    [Test] procedure TClose_R() begin TClose('R', false, CloseRefusedTok); end;
    [Test] procedure TClose_V() begin TClose('V', false, CloseRefusedTok); end;
    [Test] procedure TClose_TS() begin TClose('TS', false, CloseTriggerTextTok); end;
    [Test] procedure TClose_TE() begin TClose('TE', false, CloseTriggerEmptyTok); end;
    [Test] procedure TClose_SA() begin TClose('SA', false, CloseSubTextTok); end;
    [Test] procedure TClose_EA() begin TClose('EA', false, CloseSubEmptyTok); end;
    [Test] procedure TClose_SR() begin TClose('SR', false, CloseSubTextTok); end;
    [Test] procedure TClose_ER() begin TClose('ER', false, CloseSubEmptyTok); end;
    [Test] [HandlerFunctions('MH')] procedure TClose_TS_MH() begin TClose('TS', true, CloseTriggerTextShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TClose_SA_MH() begin TClose('SA', true, CloseSubTextShownTok); end;
    [Test] [HandlerFunctions('MH')] procedure TClose_SR_MH() begin TClose('SR', true, CloseSubTextShownTok); end;

    // Modal OK: the same hosts.
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_P() begin ModalFB('P', false, FBPlainTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_R() begin ModalFB('R', false, FBRefusedTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_V() begin ModalFB('V', false, FBRefusedTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_TS() begin ModalFB('TS', false, FBTriggerTextTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_TE() begin ModalFB('TE', false, FBTriggerEmptyTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_SA() begin ModalFB('SA', false, FBSubTextTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_EA() begin ModalFB('EA', false, FBSubEmptyTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12,HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_SR() begin ModalFB('SR', false, FBSubTextTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10')] procedure ModalFB_ER() begin ModalFB('ER', false, FBSubEmptyTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10,MH')] procedure ModalFB_TS_MH() begin ModalFB('TS', true, FBTriggerTextShownTok); end;
    [Test] [HandlerFunctions('HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10,MH')] procedure ModalFB_SA_MH() begin ModalFB('SA', true, FBSubTextShownTok); end;
    [Test] [HandlerFunctions('H1,H2,H3,H4,H5,H6,H7,H8,H9,H10,H11,H12,HF3,HF4,HF5,HF6,HF7,HF8,HF9,HF10,MH')] procedure ModalFB_SR_MH() begin ModalFB('SR', true, FBSubTextShownTok); end;

    [ModalPageHandler] procedure HF3(var P: TestPage "LT MXS F3") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF4(var P: TestPage "LT MXS F4") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF5(var P: TestPage "LT MXS F5") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF6(var P: TestPage "LT MXS F6") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF7(var P: TestPage "LT MXS F7") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF8(var P: TestPage "LT MXS F8") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF9(var P: TestPage "LT MXS F9") begin P.OK().Invoke(); T.Mark('hret'); end;
    [ModalPageHandler] procedure HF10(var P: TestPage "LT MXS F10") begin P.OK().Invoke(); T.Mark('hret'); end;

    local procedure PageName(N: Integer): Text
    begin
        exit(SelectStr(N, 'H1,H2,H11,H12,H3,H4,F3,F4,H5,H6,F5,F6,H7,H8,F7,F8,H9,H10,F9,F10'));
    end;

    local procedure IsFactBoxHost(N: Integer): Boolean
    begin
        exit(N in [7, 8, 11, 12, 15, 16, 19, 20]);
    end;

    local procedure ArmRows(Kind: Text)
    var
        Row: Record "LT MXS Row";
        L1: Record "LT MXS L1";
        L2: Record "LT MXS L2";
        L3: Record "LT MXS L3";
        L4: Record "LT MXS L4";
        A: Record "LT MXS Ask";
        I: Integer;
    begin
        T.Arm(Kind, true);
        L1.DeleteAll();
        L2.DeleteAll();
        L3.DeleteAll();
        L4.DeleteAll();
        A.DeleteAll();
        for I := 1 to 2 do begin
            L1.Id := I;
            L1.Insert();
            L2.Id := I;
            L2.Insert();
            L3.Id := I;
            L3.Insert();
            L4.Id := I;
            L4.Insert();
        end;
        Row.Id := 2;
        Row.Insert();
        A.Id := 1;
        A.Insert();
        Commit();
    end;

    local procedure TestOk(Kind: Text; MH: Boolean; Expected: Text)
    var
        N: Integer;
        Mode: Text;
    begin
        for N := 1 to 20 do
            foreach Mode in 'E,V,N'.Split(',') do
                // A Worksheet (the last four hosts) cannot be opened with OpenNew.
                if not ((Mode = 'N') and (N > 16)) then
                    TestPageCell('K', N, Mode, Kind, MH, Expected);
    end;

    local procedure TClose(Kind: Text; MH: Boolean; Expected: Text)
    var
        N: Integer;
        Mode: Text;
    begin
        for N := 1 to 20 do
            if (Kind = 'SR') or IsFactBoxHost(N) then
                foreach Mode in 'E,V,N'.Split(',') do
                    if not ((Mode = 'N') and (N > 16)) then
                        TestPageCell('C', N, Mode, Kind, MH, Expected);
    end;

    // The pages of a cell live in its own instance of the driver, as local variables do.
    local procedure TestPageCell(Call: Text; N: Integer; Mode: Text; Kind: Text; MH: Boolean; Expected: Text)
    var
        Pages: Codeunit "LT MXS Driver";
        S: Text;
    begin
        ArmRows(Kind);
        asserterror begin
            Pages.Step(N, Mode);
            T.Mark('open');
            Pages.Step(N, Call);
            T.Mark('done');
            T.Back();
        end;
        if MH then
            Message('END');
        S := T.StateAndRows();
        // Still open? A second Close, with the parts allowing.
        T.Probe();
        asserterror begin
            Pages.Step(N, 'C');
            T.Mark('closed');
            Error('PROBED');
        end;
        Assert.AreEqual(Expected, S + ' then ' + T.ProbeState(), PageName(N) + ' ' + Mode);
    end;

    local procedure ModalFB(Kind: Text; MH: Boolean; Expected: Text)
    var
        N: Integer;
    begin
        for N := 1 to 20 do
            if (Kind = 'SR') or IsFactBoxHost(N) then begin
                ArmRows(Kind);
                asserterror begin
                    RunPlain(N);
                    T.Back();
                end;
                if MH then
                    Message('END');
                Assert.AreEqual(Expected, T.StateAndRows(), PageName(N));
            end;
    end;

    local procedure RunPlain(N: Integer)
    var
        M1: Page "LT MXS H1";
        M2: Page "LT MXS H2";
        M3: Page "LT MXS H11";
        M4: Page "LT MXS H12";
        M5: Page "LT MXS H3";
        M6: Page "LT MXS H4";
        M7: Page "LT MXS F3";
        M8: Page "LT MXS F4";
        M9: Page "LT MXS H5";
        M10: Page "LT MXS H6";
        M11: Page "LT MXS F5";
        M12: Page "LT MXS F6";
        M13: Page "LT MXS H7";
        M14: Page "LT MXS H8";
        M15: Page "LT MXS F7";
        M16: Page "LT MXS F8";
        M17: Page "LT MXS H9";
        M18: Page "LT MXS H10";
        M19: Page "LT MXS F9";
        M20: Page "LT MXS F10";
        A: Action;
    begin
        case N of
            1: A := M1.RunModal();
            2: A := M2.RunModal();
            3: A := M3.RunModal();
            4: A := M4.RunModal();
            5: A := M5.RunModal();
            6: A := M6.RunModal();
            7: A := M7.RunModal();
            8: A := M8.RunModal();
            9: A := M9.RunModal();
            10: A := M10.RunModal();
            11: A := M11.RunModal();
            12: A := M12.RunModal();
            13: A := M13.RunModal();
            14: A := M14.RunModal();
            15: A := M15.RunModal();
            16: A := M16.RunModal();
            17: A := M17.RunModal();
            18: A := M18.RunModal();
            19: A := M19.RunModal();
            20: A := M20.RunModal();
        end;
        T.Mark('A=' + Format(A, 0, 9));
    end;
}
