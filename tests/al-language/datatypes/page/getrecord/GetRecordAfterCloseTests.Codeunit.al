// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-getrecord-method
// Scope: in-scope
// Fixtures used: GRB Line (96605), GRB Log (96610), GRB pages (96619-96624), all in GetRecordAfterCloseObjects.al.
//
// What Page.GetRecord gives after a page variable was closed (runner issue 12826). The view is SetRange("Doc No.",
// 'D') and no row matches, so the page lands on a blank record. Empty: the table is empty. OtherRow: one row that
// the filter excludes. The caller's record holds Other = 'OLD' before GetRecord. One test = one page, one open
// mode and one close. Each test compares the text "<result of RunModal> [Doc No.|N|Other]"; "GRB Proc" puts
// s + its Rec."Doc No." in front, "GRB Trig" q + Rec."Doc No." of OnQueryClosePage.
//
// Closes: Ok and LookupCancel (LookupMode) invoke that button; PageClose calls TestPage.Close (Run only);
// LeftOpen: the handler does nothing; Action: an action calls CurrPage.Close; NewRecCloses: OnNewRecord calls
// CurrPage.Close; NewRecError: OnNewRecord raises an error. In the last two the handler does nothing.
//
// Facts: after RunModal, GetRecord gives the key value of the filter, for every close and page type here,
// LookupCancel too. After Page.Run it gives a blank record, and overwrites the caller's values.
//
// Not measured here: closes after which AL does not reach GetRecord (TestPage.Close under RunModal, an error in
// the handler, OK in lookup mode and Cancel outside it), Run of a Worksheet or ListPlus, a Card or other page
// types, a page with rows in the view.
//
// Probe: written against local BC 28.5; every text below is what that tier gave. The corpus CI checks 27 and 29.

codeunit 96612 "GRB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "GRB Log";
        Assert: Codeunit Assert;

    [Test]
    [HandlerFunctions('BareM')]
    procedure Modal_Bare_Ok_Empty()
    begin
        Start(1, false);
        asserterror OpenBare(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('BareM')]
    procedure Modal_Bare_LeftOpen_Empty()
    begin
        Start(4, false);
        asserterror OpenBare(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('BareM')]
    procedure Modal_Bare_LookupCancel_Empty()
    begin
        Start(10, false);
        asserterror OpenBare(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('BareM')]
    procedure Modal_Bare_Ok_OtherRow()
    begin
        Start(1, true);
        asserterror OpenBare(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('BareM')]
    procedure Modal_Bare_LeftOpen_OtherRow()
    begin
        Start(4, true);
        asserterror OpenBare(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('BareM')]
    procedure Modal_Bare_LookupCancel_OtherRow()
    begin
        Start(10, true);
        asserterror OpenBare(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_Ok_Empty()
    begin
        Start(1, false);
        asserterror OpenAct(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_LeftOpen_Empty()
    begin
        Start(4, false);
        asserterror OpenAct(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_Action_Empty()
    begin
        Start(5, false);
        asserterror OpenAct(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_LookupCancel_Empty()
    begin
        Start(10, false);
        asserterror OpenAct(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_Ok_OtherRow()
    begin
        Start(1, true);
        asserterror OpenAct(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_LeftOpen_OtherRow()
    begin
        Start(4, true);
        asserterror OpenAct(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_Action_OtherRow()
    begin
        Start(5, true);
        asserterror OpenAct(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ActM')]
    procedure Modal_Act_LookupCancel_OtherRow()
    begin
        Start(10, true);
        asserterror OpenAct(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_Ok_Empty()
    begin
        Start(1, false);
        asserterror OpenProc(true);
        Check('sD,<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_LeftOpen_Empty()
    begin
        Start(4, false);
        asserterror OpenProc(true);
        Check('sD,<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_Action_Empty()
    begin
        Start(5, false);
        asserterror OpenProc(true);
        Check('sD,<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_LookupCancel_Empty()
    begin
        Start(10, false);
        asserterror OpenProc(true);
        Check('sD,<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_Ok_OtherRow()
    begin
        Start(1, true);
        asserterror OpenProc(true);
        Check('sD,<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_LeftOpen_OtherRow()
    begin
        Start(4, true);
        asserterror OpenProc(true);
        Check('sD,<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_Action_OtherRow()
    begin
        Start(5, true);
        asserterror OpenProc(true);
        Check('sD,<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcM')]
    procedure Modal_Proc_LookupCancel_OtherRow()
    begin
        Start(10, true);
        asserterror OpenProc(true);
        Check('sD,<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_Ok_Empty()
    begin
        Start(1, false);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_LeftOpen_Empty()
    begin
        Start(4, false);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_Action_Empty()
    begin
        Start(5, false);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_NewRecCloses_Empty()
    begin
        Start(7, false);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_NewRecError_Empty()
    begin
        Start(8, false);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_LookupCancel_Empty()
    begin
        Start(10, false);
        asserterror OpenTrig(true);
        Check('qD<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_Ok_OtherRow()
    begin
        Start(1, true);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_LeftOpen_OtherRow()
    begin
        Start(4, true);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_Action_OtherRow()
    begin
        Start(5, true);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_NewRecCloses_OtherRow()
    begin
        Start(7, true);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_NewRecError_OtherRow()
    begin
        Start(8, true);
        asserterror OpenTrig(true);
        Check('qD<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigM')]
    procedure Modal_Trig_LookupCancel_OtherRow()
    begin
        Start(10, true);
        asserterror OpenTrig(true);
        Check('qD<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_Ok_Empty()
    begin
        Start(1, false);
        asserterror OpenWork(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_LeftOpen_Empty()
    begin
        Start(4, false);
        asserterror OpenWork(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_Action_Empty()
    begin
        Start(5, false);
        asserterror OpenWork(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_LookupCancel_Empty()
    begin
        Start(10, false);
        asserterror OpenWork(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_Ok_OtherRow()
    begin
        Start(1, true);
        asserterror OpenWork(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_LeftOpen_OtherRow()
    begin
        Start(4, true);
        asserterror OpenWork(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_Action_OtherRow()
    begin
        Start(5, true);
        asserterror OpenWork(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('WorkM')]
    procedure Modal_Work_LookupCancel_OtherRow()
    begin
        Start(10, true);
        asserterror OpenWork(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_Ok_Empty()
    begin
        Start(1, false);
        asserterror OpenPlus(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_LeftOpen_Empty()
    begin
        Start(4, false);
        asserterror OpenPlus(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_Action_Empty()
    begin
        Start(5, false);
        asserterror OpenPlus(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_LookupCancel_Empty()
    begin
        Start(10, false);
        asserterror OpenPlus(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_Ok_OtherRow()
    begin
        Start(1, true);
        asserterror OpenPlus(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_LeftOpen_OtherRow()
    begin
        Start(4, true);
        asserterror OpenPlus(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_Action_OtherRow()
    begin
        Start(5, true);
        asserterror OpenPlus(true);
        Check('<OK> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('PlusM')]
    procedure Modal_Plus_LookupCancel_OtherRow()
    begin
        Start(10, true);
        asserterror OpenPlus(true);
        Check('<LookupCancel> [D|0|]');
    end;

    [Test]
    [HandlerFunctions('BareR')]
    procedure Run_Bare_Ok()
    begin
        Start(1, false);
        asserterror OpenBare(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('BareR')]
    procedure Run_Bare_PageClose()
    begin
        Start(3, false);
        asserterror OpenBare(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('BareR')]
    procedure Run_Bare_LeftOpen()
    begin
        Start(4, false);
        asserterror OpenBare(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('BareR')]
    procedure Run_Bare_LookupCancel()
    begin
        Start(10, false);
        asserterror OpenBare(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ActR')]
    procedure Run_Act_Ok()
    begin
        Start(1, false);
        asserterror OpenAct(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ActR')]
    procedure Run_Act_PageClose()
    begin
        Start(3, false);
        asserterror OpenAct(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ActR')]
    procedure Run_Act_LeftOpen()
    begin
        Start(4, false);
        asserterror OpenAct(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ActR')]
    procedure Run_Act_Action()
    begin
        Start(5, false);
        asserterror OpenAct(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ActR')]
    procedure Run_Act_LookupCancel()
    begin
        Start(10, false);
        asserterror OpenAct(false);
        Check('<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcR')]
    procedure Run_Proc_Ok()
    begin
        Start(1, false);
        asserterror OpenProc(false);
        Check('s,<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcR')]
    procedure Run_Proc_PageClose()
    begin
        Start(3, false);
        asserterror OpenProc(false);
        Check('s,<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcR')]
    procedure Run_Proc_LeftOpen()
    begin
        Start(4, false);
        asserterror OpenProc(false);
        Check('s,<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcR')]
    procedure Run_Proc_Action()
    begin
        Start(5, false);
        asserterror OpenProc(false);
        Check('s,<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('ProcR')]
    procedure Run_Proc_LookupCancel()
    begin
        Start(10, false);
        asserterror OpenProc(false);
        Check('s,<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_Ok()
    begin
        Start(1, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_PageClose()
    begin
        Start(3, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_LeftOpen()
    begin
        Start(4, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_Action()
    begin
        Start(5, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_NewRecCloses()
    begin
        Start(7, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_NewRecError()
    begin
        Start(8, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    [Test]
    [HandlerFunctions('TrigR')]
    procedure Run_Trig_LookupCancel()
    begin
        Start(10, false);
        asserterror OpenTrig(false);
        Check('qD<None> [|0|]');
    end;

    local procedure Start(Way: Integer; OtherRow: Boolean)
    var
        Line: Record "GRB Line";
    begin
        Line.DeleteAll();
        if OtherRow then begin
            Line."Doc No." := 'X';
            Line.Insert();
        end;
        Commit();
        ClearLastError();
        Log.Take();
        Log.Start(Way);
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual('END', GetLastErrorText(), 'the cell ran to its end');
        Assert.AreEqual(Expected, Log.Take(), 'result of RunModal and record of GetRecord');
    end;

    local procedure OpenBare(Modal: Boolean)
    var
        Line: Record "GRB Line";
        Back: Record "GRB Line";
        P: Page "GRB Bare";
        Result: Action;
    begin
        Line.SetRange("Doc No.", 'D');
        Back.Other := 'OLD';
        P.SetTableView(Line);
        if Log.Way() = 10 then
            P.LookupMode(true);
        if Modal then
            Result := P.RunModal()
        else
            P.Run();
        P.GetRecord(Back);
        Log.Add('<' + Format(Result) + '> [' + Back."Doc No." + '|' + Format(Back.N) + '|' + Back.Other + ']');
        Error('END');
    end;

    local procedure OpenAct(Modal: Boolean)
    var
        Line: Record "GRB Line";
        Back: Record "GRB Line";
        P: Page "GRB Act";
        Result: Action;
    begin
        Line.SetRange("Doc No.", 'D');
        Back.Other := 'OLD';
        P.SetTableView(Line);
        if Log.Way() = 10 then
            P.LookupMode(true);
        if Modal then
            Result := P.RunModal()
        else
            P.Run();
        P.GetRecord(Back);
        Log.Add('<' + Format(Result) + '> [' + Back."Doc No." + '|' + Format(Back.N) + '|' + Back.Other + ']');
        Error('END');
    end;

    local procedure OpenProc(Modal: Boolean)
    var
        Line: Record "GRB Line";
        Back: Record "GRB Line";
        P: Page "GRB Proc";
        Result: Action;
    begin
        Line.SetRange("Doc No.", 'D');
        Back.Other := 'OLD';
        P.SetTableView(Line);
        if Log.Way() = 10 then
            P.LookupMode(true);
        if Modal then
            Result := P.RunModal()
        else
            P.Run();
        Log.Add('s' + P.Shown() + ',');
        P.GetRecord(Back);
        Log.Add('<' + Format(Result) + '> [' + Back."Doc No." + '|' + Format(Back.N) + '|' + Back.Other + ']');
        Error('END');
    end;

    local procedure OpenTrig(Modal: Boolean)
    var
        Line: Record "GRB Line";
        Back: Record "GRB Line";
        P: Page "GRB Trig";
        Result: Action;
    begin
        Line.SetRange("Doc No.", 'D');
        Back.Other := 'OLD';
        P.SetTableView(Line);
        if Log.Way() = 10 then
            P.LookupMode(true);
        if Modal then
            Result := P.RunModal()
        else
            P.Run();
        P.GetRecord(Back);
        Log.Add('<' + Format(Result) + '> [' + Back."Doc No." + '|' + Format(Back.N) + '|' + Back.Other + ']');
        Error('END');
    end;

    local procedure OpenWork(Modal: Boolean)
    var
        Line: Record "GRB Line";
        Back: Record "GRB Line";
        P: Page "GRB Work";
        Result: Action;
    begin
        Line.SetRange("Doc No.", 'D');
        Back.Other := 'OLD';
        P.SetTableView(Line);
        if Log.Way() = 10 then
            P.LookupMode(true);
        if Modal then
            Result := P.RunModal()
        else
            P.Run();
        P.GetRecord(Back);
        Log.Add('<' + Format(Result) + '> [' + Back."Doc No." + '|' + Format(Back.N) + '|' + Back.Other + ']');
        Error('END');
    end;

    local procedure OpenPlus(Modal: Boolean)
    var
        Line: Record "GRB Line";
        Back: Record "GRB Line";
        P: Page "GRB Plus";
        Result: Action;
    begin
        Line.SetRange("Doc No.", 'D');
        Back.Other := 'OLD';
        P.SetTableView(Line);
        if Log.Way() = 10 then
            P.LookupMode(true);
        if Modal then
            Result := P.RunModal()
        else
            P.Run();
        P.GetRecord(Back);
        Log.Add('<' + Format(Result) + '> [' + Back."Doc No." + '|' + Format(Back.N) + '|' + Back.Other + ']');
        Error('END');
    end;

    [ModalPageHandler]
    procedure BareM(var P: TestPage "GRB Bare")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
        end;
    end;

    [ModalPageHandler]
    procedure ActM(var P: TestPage "GRB Act")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure ProcM(var P: TestPage "GRB Proc")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure TrigM(var P: TestPage "GRB Trig")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure WorkM(var P: TestPage "GRB Work")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure PlusM(var P: TestPage "GRB Plus")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [PageHandler]
    procedure BareR(var P: TestPage "GRB Bare")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
        end;
    end;

    [PageHandler]
    procedure ActR(var P: TestPage "GRB Act")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [PageHandler]
    procedure ProcR(var P: TestPage "GRB Proc")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;

    [PageHandler]
    procedure TrigR(var P: TestPage "GRB Trig")
    begin
        case Log.Way() of
            1:
                P.OK().Invoke();
            10:
                P.Cancel().Invoke();
            3:
                P.Close();
            5:
                P.CloseIt.Invoke();
        end;
    end;
}
