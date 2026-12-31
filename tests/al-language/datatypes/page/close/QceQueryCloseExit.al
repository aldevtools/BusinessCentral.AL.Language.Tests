// What OnQueryClosePage answers, by the way the trigger ends.
// Measured: the trigger's Boolean return value starts as true. exit(x) replaces it, an assignment to a named
// return value replaces it, and a plain "exit;" or the end of the trigger answer the value it holds then.
// Forms: no trigger; no exit; "exit;" as the only statement; "exit;" before exit(false); exit(true) and
// exit(false); a named return value set or never assigned, ending with "exit;" or running to the end.
// Hosts: a card TestPage (Close, then OK), Page.RunModal and Report.RunModal request pages with and without a
// source table (handler presses OK, presses Cancel, or leaves the page open).
// Not measured: other page types, lookup mode, Page.Run, a page extension's trigger, an XmlPort request page,
// a stored source table on a request page, a return value of another trigger.
codeunit 92780 "QCE Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCE State";
        CardNoTriggerTok: Label '[close];CP;returned;error=The TestPage is not open.;[ok];CP;returned;error=The TestPage is not open.;', Locked = true;
        CardClosesTok: Label '[close];QC OK;CP;returned;error=The TestPage is not open.;[ok];QC OK;CP;returned;error=The TestPage is not open.;', Locked = true;
        CardStaysTok: Label '[close];QC OK;returned;error=The TestPage is not open.;[ok];QC OK;returned;open one;QC OK;', Locked = true;
        CardUnsetTok: Label '[close];QC OK result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK result=Yes;CP;returned;error=The TestPage is not open.;', Locked = true;
        ModalNoTriggerTok: Label '[ok];handler;CP;pressed;answer=LookupOK;[cancel];handler;CP;pressed;answer=LookupCancel;[leave];handler;pressed;CP;answer=LookupCancel;', Locked = true;
        ModalClosesTok: Label '[ok];handler;QC LookupOK;CP;pressed;answer=LookupOK;[cancel];handler;QC LookupCancel;CP;pressed;answer=LookupCancel;[leave];handler;pressed;QC LookupCancel;CP;answer=LookupCancel;', Locked = true;
        ModalStaysTok: Label '[ok];handler;QC LookupOK;pressed;QC LookupCancel;answer=None;[cancel];handler;QC LookupCancel;pressed;QC LookupCancel;answer=None;[leave];handler;pressed;QC LookupCancel;answer=None;', Locked = true;
        ModalUnsetTok: Label '[ok];handler;QC LookupOK result=Yes;CP;pressed;answer=LookupOK;[cancel];handler;QC LookupCancel result=Yes;CP;pressed;answer=LookupCancel;[leave];handler;pressed;QC LookupCancel result=Yes;CP;answer=LookupCancel;', Locked = true;
        RequestNoTriggerTok: Label '[ok];handler;CP;pressed;PRE;done;[cancel];handler;CP;pressed;done;[leave];handler;pressed;CP;done;', Locked = true;
        RequestClosesTok: Label '[ok];handler;QC OK;CP;pressed;PRE;done;[cancel];handler;QC Cancel;CP;pressed;done;[leave];handler;pressed;QC Cancel;CP;done;', Locked = true;
        RequestStaysTok: Label '[ok];handler;QC OK;pressed;QC Cancel;PRE;done;[cancel];handler;QC Cancel;pressed;QC Cancel;PRE;done;[leave];handler;pressed;QC Cancel;PRE;done;', Locked = true;
        RequestUnsetTok: Label '[ok];handler;QC OK result=Yes;CP;pressed;PRE;done;[cancel];handler;QC Cancel result=Yes;CP;pressed;done;[leave];handler;pressed;QC Cancel result=Yes;CP;done;', Locked = true;

    local procedure Start(UseFirst: Boolean; UseSecond: Boolean)
    var
        Row: Record "QCE Row";
    begin
        State.Start(UseFirst, UseSecond);
        if not Row.Get('R1') then begin
            Row.No := 'R1';
            Row.Name := 'one';
            Row.Insert();
        end;
        Commit();
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, State.Log(), 'log');
    end;

    local procedure Cards(Form: Integer)
    begin
        CardRun(Form, 'close');
        CardRun(Form, 'ok');
    end;

    local procedure CardRun(Form: Integer; Button: Text)
    begin
        State.Add('[' + Button + ']');
        State.SetButton(Button);
        if not CardTry(Form) then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure CardTry(Form: Integer)
    var
        C1: TestPage "QCE Card Absent";
        C2: TestPage "QCE Card Fall";
        C3: TestPage "QCE Card Only";
        C4: TestPage "QCE Card IfExit";
        C5: TestPage "QCE Card Literal";
        C6: TestPage "QCE Card Named";
        C7: TestPage "QCE Card Unset";
    begin
        case Form of
            1:
                begin
                    C1.OpenEdit();
                    if State.Button() = 'ok' then C1.OK().Invoke() else C1.Close();
                    State.Add('returned');
                    State.Add('open ' + C1.NameCtl.Value());
                end;
            2:
                begin
                    C2.OpenEdit();
                    if State.Button() = 'ok' then C2.OK().Invoke() else C2.Close();
                    State.Add('returned');
                    State.Add('open ' + C2.NameCtl.Value());
                end;
            3:
                begin
                    C3.OpenEdit();
                    if State.Button() = 'ok' then C3.OK().Invoke() else C3.Close();
                    State.Add('returned');
                    State.Add('open ' + C3.NameCtl.Value());
                end;
            4:
                begin
                    C4.OpenEdit();
                    if State.Button() = 'ok' then C4.OK().Invoke() else C4.Close();
                    State.Add('returned');
                    State.Add('open ' + C4.NameCtl.Value());
                end;
            5:
                begin
                    C5.OpenEdit();
                    if State.Button() = 'ok' then C5.OK().Invoke() else C5.Close();
                    State.Add('returned');
                    State.Add('open ' + C5.NameCtl.Value());
                end;
            6:
                begin
                    C6.OpenEdit();
                    if State.Button() = 'ok' then C6.OK().Invoke() else C6.Close();
                    State.Add('returned');
                    State.Add('open ' + C6.NameCtl.Value());
                end;
            7:
                begin
                    C7.OpenEdit();
                    if State.Button() = 'ok' then C7.OK().Invoke() else C7.Close();
                    State.Add('returned');
                    State.Add('open ' + C7.NameCtl.Value());
                end;
        end;
    end;

    local procedure Modals(Form: Integer)
    begin
        ModalRun(Form, 'ok');
        ModalRun(Form, 'cancel');
        ModalRun(Form, 'leave');
    end;

    local procedure ModalRun(Form: Integer; Button: Text)
    begin
        State.Add('[' + Button + ']');
        State.SetButton(Button);
        if not ModalTry(Form) then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure ModalTry(Form: Integer)
    var
        Row: Record "QCE Row";
        Answer: Action;
    begin
        Row.Get('R1');
        case Form of
            1:
                Answer := Page.RunModal(Page::"QCE Card Absent", Row);
            2:
                Answer := Page.RunModal(Page::"QCE Card Fall", Row);
            3:
                Answer := Page.RunModal(Page::"QCE Card Only", Row);
            4:
                Answer := Page.RunModal(Page::"QCE Card IfExit", Row);
            5:
                Answer := Page.RunModal(Page::"QCE Card Literal", Row);
            6:
                Answer := Page.RunModal(Page::"QCE Card Named", Row);
            7:
                Answer := Page.RunModal(Page::"QCE Card Unset", Row);
        end;
        State.Add('answer=' + Format(Answer));
    end;

    local procedure Requests(WithTable: Boolean; Form: Integer)
    begin
        RequestRun(WithTable, Form, 'ok');
        RequestRun(WithTable, Form, 'cancel');
        RequestRun(WithTable, Form, 'leave');
    end;

    local procedure RequestRun(WithTable: Boolean; Form: Integer; Button: Text)
    var
        Id: Integer;
    begin
        State.Add('[' + Button + ']');
        State.SetButton(Button);
        if WithTable then
            Id := Report::"QCE Src Absent" + Form - 1
        else
            Id := Report::"QCE Plain Absent" + Form - 1;
        if Form = 7 then
            if WithTable then
                Id := Report::"QCE Src Unset"
            else
                Id := Report::"QCE Plain Unset";
        if not RequestTry(Id) then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure RequestTry(Id: Integer)
    begin
        Report.RunModal(Id);
        State.Add('done');
    end;

    [ModalPageHandler]
    procedure M1(var P: TestPage "QCE Card Absent")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [ModalPageHandler]
    procedure M2(var P: TestPage "QCE Card Fall")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [ModalPageHandler]
    procedure M3(var P: TestPage "QCE Card Only")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [ModalPageHandler]
    procedure M4(var P: TestPage "QCE Card IfExit")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [ModalPageHandler]
    procedure M5(var P: TestPage "QCE Card Literal")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [ModalPageHandler]
    procedure M6(var P: TestPage "QCE Card Named")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [ModalPageHandler]
    procedure M7(var P: TestPage "QCE Card Unset")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S1(var R: TestRequestPage "QCE Src Absent")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S2(var R: TestRequestPage "QCE Src Fall")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S3(var R: TestRequestPage "QCE Src Only")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S4(var R: TestRequestPage "QCE Src IfExit")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S5(var R: TestRequestPage "QCE Src Literal")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S6(var R: TestRequestPage "QCE Src Named")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure S7(var R: TestRequestPage "QCE Src Unset")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N1(var R: TestRequestPage "QCE Plain Absent")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N2(var R: TestRequestPage "QCE Plain Fall")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N3(var R: TestRequestPage "QCE Plain Only")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N4(var R: TestRequestPage "QCE Plain IfExit")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N5(var R: TestRequestPage "QCE Plain Literal")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N6(var R: TestRequestPage "QCE Plain Named")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure N7(var R: TestRequestPage "QCE Plain Unset")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                R.OK().Invoke();
            'cancel':
                R.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [Test]
    procedure Card_Absent()
    begin
        Start(false, false);
        Cards(1);
        Check(CardNoTriggerTok);
    end;

    [Test]
    procedure Card_Fall()
    begin
        Start(false, false);
        Cards(2);
        Check(CardClosesTok);
    end;

    [Test]
    procedure Card_OnlyExit()
    begin
        Start(false, false);
        Cards(3);
        Check(CardNoTriggerTok);
    end;

    [Test]
    procedure Card_IfExit_PlainExit()
    begin
        Start(true, false);
        Cards(4);
        Check(CardClosesTok);
    end;

    [Test]
    procedure Card_IfExit_ExitFalse()
    begin
        Start(false, false);
        Cards(4);
        Check(CardStaysTok);
    end;

    [Test]
    procedure Card_ExitTrue()
    begin
        Start(true, false);
        Cards(5);
        Check(CardClosesTok);
    end;

    [Test]
    procedure Card_ExitFalse()
    begin
        Start(false, false);
        Cards(5);
        Check(CardStaysTok);
    end;

    [Test]
    procedure Card_NamedTrue_PlainExit()
    begin
        Start(true, true);
        Cards(6);
        Check(CardClosesTok);
    end;

    [Test]
    procedure Card_NamedFalse_PlainExit()
    begin
        Start(true, false);
        Cards(6);
        Check(CardStaysTok);
    end;

    [Test]
    procedure Card_NamedTrue_Fall()
    begin
        Start(false, true);
        Cards(6);
        Check(CardClosesTok);
    end;

    [Test]
    procedure Card_NamedFalse_Fall()
    begin
        Start(false, false);
        Cards(6);
        Check(CardStaysTok);
    end;

    [Test]
    procedure Card_NamedUnset_PlainExit()
    begin
        Start(true, false);
        Cards(7);
        Check(CardUnsetTok);
    end;

    [Test]
    procedure Card_NamedUnset_Fall()
    begin
        Start(false, false);
        Cards(7);
        Check(CardUnsetTok);
    end;

    [Test]
    [HandlerFunctions('M1')]
    procedure Modal_Absent()
    begin
        Start(false, false);
        Modals(1);
        Check(ModalNoTriggerTok);
    end;

    [Test]
    [HandlerFunctions('M2')]
    procedure Modal_Fall()
    begin
        Start(false, false);
        Modals(2);
        Check(ModalClosesTok);
    end;

    [Test]
    [HandlerFunctions('M3')]
    procedure Modal_OnlyExit()
    begin
        Start(false, false);
        Modals(3);
        Check(ModalNoTriggerTok);
    end;

    [Test]
    [HandlerFunctions('M4')]
    procedure Modal_IfExit_PlainExit()
    begin
        Start(true, false);
        Modals(4);
        Check(ModalClosesTok);
    end;

    [Test]
    [HandlerFunctions('M4')]
    procedure Modal_IfExit_ExitFalse()
    begin
        Start(false, false);
        Modals(4);
        Check(ModalStaysTok);
    end;

    [Test]
    [HandlerFunctions('M5')]
    procedure Modal_ExitTrue()
    begin
        Start(true, false);
        Modals(5);
        Check(ModalClosesTok);
    end;

    [Test]
    [HandlerFunctions('M5')]
    procedure Modal_ExitFalse()
    begin
        Start(false, false);
        Modals(5);
        Check(ModalStaysTok);
    end;

    [Test]
    [HandlerFunctions('M6')]
    procedure Modal_NamedTrue_PlainExit()
    begin
        Start(true, true);
        Modals(6);
        Check(ModalClosesTok);
    end;

    [Test]
    [HandlerFunctions('M6')]
    procedure Modal_NamedFalse_PlainExit()
    begin
        Start(true, false);
        Modals(6);
        Check(ModalStaysTok);
    end;

    [Test]
    [HandlerFunctions('M6')]
    procedure Modal_NamedTrue_Fall()
    begin
        Start(false, true);
        Modals(6);
        Check(ModalClosesTok);
    end;

    [Test]
    [HandlerFunctions('M6')]
    procedure Modal_NamedFalse_Fall()
    begin
        Start(false, false);
        Modals(6);
        Check(ModalStaysTok);
    end;

    [Test]
    [HandlerFunctions('M7')]
    procedure Modal_NamedUnset_PlainExit()
    begin
        Start(true, false);
        Modals(7);
        Check(ModalUnsetTok);
    end;

    [Test]
    [HandlerFunctions('M7')]
    procedure Modal_NamedUnset_Fall()
    begin
        Start(false, false);
        Modals(7);
        Check(ModalUnsetTok);
    end;

    [Test]
    [HandlerFunctions('S1')]
    procedure Src_Absent()
    begin
        Start(false, false);
        Requests(true, 1);
        Check(RequestNoTriggerTok);
    end;

    [Test]
    [HandlerFunctions('S2')]
    procedure Src_Fall()
    begin
        Start(false, false);
        Requests(true, 2);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('S3')]
    procedure Src_OnlyExit()
    begin
        Start(false, false);
        Requests(true, 3);
        Check(RequestNoTriggerTok);
    end;

    [Test]
    [HandlerFunctions('S4')]
    procedure Src_IfExit_PlainExit()
    begin
        Start(true, false);
        Requests(true, 4);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('S4')]
    procedure Src_IfExit_ExitFalse()
    begin
        Start(false, false);
        Requests(true, 4);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('S5')]
    procedure Src_ExitTrue()
    begin
        Start(true, false);
        Requests(true, 5);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('S5')]
    procedure Src_ExitFalse()
    begin
        Start(false, false);
        Requests(true, 5);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('S6')]
    procedure Src_NamedTrue_PlainExit()
    begin
        Start(true, true);
        Requests(true, 6);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('S6')]
    procedure Src_NamedFalse_PlainExit()
    begin
        Start(true, false);
        Requests(true, 6);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('S6')]
    procedure Src_NamedTrue_Fall()
    begin
        Start(false, true);
        Requests(true, 6);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('S6')]
    procedure Src_NamedFalse_Fall()
    begin
        Start(false, false);
        Requests(true, 6);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('S7')]
    procedure Src_NamedUnset_PlainExit()
    begin
        Start(true, false);
        Requests(true, 7);
        Check(RequestUnsetTok);
    end;

    [Test]
    [HandlerFunctions('S7')]
    procedure Src_NamedUnset_Fall()
    begin
        Start(false, false);
        Requests(true, 7);
        Check(RequestUnsetTok);
    end;

    [Test]
    [HandlerFunctions('N1')]
    procedure Plain_Absent()
    begin
        Start(false, false);
        Requests(false, 1);
        Check(RequestNoTriggerTok);
    end;

    [Test]
    [HandlerFunctions('N2')]
    procedure Plain_Fall()
    begin
        Start(false, false);
        Requests(false, 2);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('N3')]
    procedure Plain_OnlyExit()
    begin
        Start(false, false);
        Requests(false, 3);
        Check(RequestNoTriggerTok);
    end;

    [Test]
    [HandlerFunctions('N4')]
    procedure Plain_IfExit_PlainExit()
    begin
        Start(true, false);
        Requests(false, 4);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('N4')]
    procedure Plain_IfExit_ExitFalse()
    begin
        Start(false, false);
        Requests(false, 4);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('N5')]
    procedure Plain_ExitTrue()
    begin
        Start(true, false);
        Requests(false, 5);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('N5')]
    procedure Plain_ExitFalse()
    begin
        Start(false, false);
        Requests(false, 5);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('N6')]
    procedure Plain_NamedTrue_PlainExit()
    begin
        Start(true, true);
        Requests(false, 6);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('N6')]
    procedure Plain_NamedFalse_PlainExit()
    begin
        Start(true, false);
        Requests(false, 6);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('N6')]
    procedure Plain_NamedTrue_Fall()
    begin
        Start(false, true);
        Requests(false, 6);
        Check(RequestClosesTok);
    end;

    [Test]
    [HandlerFunctions('N6')]
    procedure Plain_NamedFalse_Fall()
    begin
        Start(false, false);
        Requests(false, 6);
        Check(RequestStaysTok);
    end;

    [Test]
    [HandlerFunctions('N7')]
    procedure Plain_NamedUnset_PlainExit()
    begin
        Start(true, false);
        Requests(false, 7);
        Check(RequestUnsetTok);
    end;

    [Test]
    [HandlerFunctions('N7')]
    procedure Plain_NamedUnset_Fall()
    begin
        Start(false, false);
        Requests(false, 7);
        Check(RequestUnsetTok);
    end;
}
