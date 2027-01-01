// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onaftergetcurrrecord
// Scope: in-scope
// Probe: al-runner issue 12826. A list page over a view that holds no row lands on a blank record. That record takes every
//   primary-key filter that allows one value, and an error raised while it lands is held or raised by the open.
codeunit 93879"BKF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BKF Log";
        Assert: Codeunit Assert;
        L: Record "BKF Line";

    local procedure Init(Mode: Integer)
    var
        Head: Record "BKF Head";
        One: Record "BKF One";
        Val: Record "BKF Val";
        Rel: Record "BKF Rel";
    begin
        L.Reset();
        L.DeleteAll();
        Head.DeleteAll();
        One.DeleteAll();
        Val.DeleteAll();
        Rel.DeleteAll();
        Commit();
        Clear(L);
        Log.Reset(Mode);
        ClearLastError();
    end;

    local procedure InitD()
    begin
        Init(0);
        L.SetRange("Doc No.", 'D');
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'What the page code saw');
    end;

    local procedure RunQC()
    begin
        Page.RunModal(Page::"BKF QC", L);
    end;

    [ModalPageHandler]
    procedure QCH(var P: TestPage "BKF QC")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure QCNoActionH(var P: TestPage "BKF QC")
    begin
    end;

    [PageHandler]
    procedure QCRunH(var P: TestPage "BKF QC")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CLH(var P: TestPage "BKF CL")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OPH(var P: TestPage "BKF OP")
    begin
        P.Show.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ACRH(var P: TestPage "BKF ACR")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NoneH(var P: TestPage "BKF None")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NRH(var P: TestPage "BKF NR")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlusH(var P: TestPage "BKF Plus")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RoH(var P: TestPage "BKF Ro")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure StvH(var P: TestPage "BKF Stv")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OoH(var P: TestPage "BKF Oo")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OoGroupH(var P: TestPage "BKF Oo Group")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PopH(var P: TestPage "BKF Pop")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TempH(var P: TestPage "BKF Temp")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CtlH(var P: TestPage "BKF Ctl")
    begin
        Log.Add('ctl=' + P.Doc.Value());
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OneH(var P: TestPage "BKF One List")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ValH(var P: TestPage "BKF Val List")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RelH(var P: TestPage "BKF Rel List")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure QueryCloseReadsTheKeyFilterValue()
    begin
        InitD();
        RunQC();
        Check('qc=D/0/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('CLH')]
    procedure ClosePageReadsTheKeyFilterValue()
    begin
        InitD();
        Page.RunModal(Page::"BKF CL", L);
        Check('close=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('OPH')]
    procedure OpenPageIsBlankAndAnActionReadsTheValue()
    begin
        InitD();
        Page.RunModal(Page::"BKF OP", L);
        Check('open=/0/No/; act=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('ACRH')]
    procedure AfterGetCurrRecordRunsWithTheValue()
    begin
        InitD();
        Page.RunModal(Page::"BKF ACR", L);
        Check('acr=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('NoneH')]
    procedure TheCallersRecordStaysBlank()
    begin
        InitD();
        Page.RunModal(Page::"BKF None", L);
        Log.Note('caller', L);
        Check('caller=/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('NRH')]
    procedure NewRecordRunsWithTheValue()
    begin
        InitD();
        Page.RunModal(Page::"BKF NR", L);
        Check('new=D/0/No/; qc=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('PlusH')]
    procedure ListPlusTakesTheValue()
    begin
        InitD();
        Page.RunModal(Page::"BKF Plus", L);
        Check('qc=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('RoH')]
    procedure PageThatIsNotEditableStaysBlank()
    begin
        InitD();
        Page.RunModal(Page::"BKF Ro", L);
        Check('qc=/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('QCRunH')]
    procedure PageRunTakesTheValue()
    begin
        InitD();
        Page.Run(Page::"BKF QC", L);
        Check('qc=D/0/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('QCNoActionH')]
    procedure CloseWithoutAnActionTakesTheValue()
    begin
        InitD();
        RunQC();
        Check('qc=D/0/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure SetTableViewFilterGivesTheValue()
    var
        P: Page "BKF QC";
    begin
        InitD();
        P.SetTableView(L);
        P.RunModal();
        Check('qc=D/0/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('StvH')]
    procedure SourceTableViewGivesTheValues()
    begin
        Init(0);
        Page.RunModal(Page::"BKF Stv");
        Check('qc=D/7/No/; ');
    end;

    [Test]
    [HandlerFunctions('OoH')]
    procedure OnOpenPageFilterGivesTheValue()
    begin
        Init(0);
        Page.RunModal(Page::"BKF Oo");
        Check('qc=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('OoGroupH')]
    procedure OnOpenPageFilterGroupGivesTheValue()
    begin
        Init(0);
        Page.RunModal(Page::"BKF Oo Group");
        Check('qc=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure RangeOfManyValuesStaysBlank()
    begin
        Init(0);
        L.SetRange("Doc No.", 'A', 'C');
        RunQC();
        Check('qc=/0/No/; x=; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure EqualsFilterGivesTheUpperCaseValue()
    begin
        Init(0);
        L.SetFilter("Doc No.", '=d');
        L.SetFilter("Line No.", '5..');
        RunQC();
        Check('qc=D/0/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure FiltersOfTwoGroupsBothGiveValues()
    begin
        Init(0);
        L.FilterGroup(2);
        L.SetRange("Doc No.", 'D');
        L.FilterGroup(4);
        L.SetRange("Line No.", 4);
        L.FilterGroup(0);
        RunQC();
        Check('qc=D/4/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure TwoGroupsWithTwoValuesLeaveTheFieldBlank()
    begin
        InitD();
        L.FilterGroup(2);
        L.SetRange("Doc No.", 'E');
        L.FilterGroup(0);
        L.SetRange("Line No.", 2);
        RunQC();
        Check('qc=/2/No/; x=; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure BothKeyFieldsTakeTheirValues()
    begin
        InitD();
        L.SetRange("Line No.", 500);
        RunQC();
        Check('qc=D/500/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('PopH')]
    procedure PopulateAllFieldsAddsTheOtherFields()
    begin
        InitD();
        L.SetRange(Flag, true);
        L.SetRange(Other, 'X');
        Page.RunModal(Page::"BKF Pop", L);
        Check('qc=D/0/Yes/X; ');
    end;

    [Test]
    [HandlerFunctions('TempH')]
    procedure TemporarySourceTakesTheValue()
    begin
        InitD();
        Page.RunModal(Page::"BKF Temp", L);
        Check('qc=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('QCH')]
    procedure HandedRecordBufferIsDropped()
    begin
        InitD();
        L."Line No." := 77;
        L.Other := 'BUF';
        RunQC();
        Check('qc=D/0/No/; x=D; ');
    end;

    [Test]
    [HandlerFunctions('CtlH')]
    procedure TheControlReadsBlank()
    begin
        InitD();
        Page.RunModal(Page::"BKF Ctl", L);
        Check('ctl=; qc=D/0/No/; ');
    end;

    [Test]
    [HandlerFunctions('OneH')]
    procedure SingleFieldKeyTakesTheValue()
    var
        One: Record "BKF One";
    begin
        Init(0);
        One.SetRange("Doc No.", 'D');
        Page.RunModal(Page::"BKF One List", One);
        Check('qc=D/; ');
    end;

    [Test]
    [HandlerFunctions('ValH')]
    procedure TheKeyValueIsValidated()
    var
        Val: Record "BKF Val";
    begin
        Init(0);
        Val.SetRange("Doc No.", 'D');
        Val.SetRange("Line No.", 5);
        Val.SetRange(Rel, 'NONE');
        Page.RunModal(Page::"BKF Val List", Val);
        Check('val=D; qc=D/5/; ');
    end;

    [Test]
    [HandlerFunctions('RelH')]
    procedure KeyValueWithItsRelatedRowIsTaken()
    var
        Head: Record "BKF Head";
        Rel: Record "BKF Rel";
    begin
        Init(0);
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Rel.SetRange("Doc No.", 'H1');
        Page.RunModal(Page::"BKF Rel List", Rel);
        Check('qc=H1/0; ');
    end;

    // Errors raised while the blank record lands.
    local procedure Modal(Mode: Integer)
    begin
        InitD();
        Log.Reset(Mode);
        asserterror
        begin
            Page.RunModal(Page::"BKF Err", L);
            Log.Last('back');
            Error('DONE');
        end;
        Log.Last('end');
    end;

    local procedure Held(Before: Text; Text: Text; Code: Text)
    var
        Seen: Text;
    begin
        Seen := '[' + Text + '|' + Code + ']';
        Check(Before + 'h' + Seen + '; qc=D; back' + Seen + '; end[DONE|Dialog]; ');
    end;

    [ModalPageHandler]
    procedure ErrH(var P: TestPage "BKF Err")
    begin
        Log.Last('h');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure ErrRunH(var P: TestPage "BKF Err")
    begin
        Log.Last('h');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure ErrorInNewRecordIsHeld()
    begin
        Modal(1);
        Held('new=D; ', 'BOOM new', 'Dialog:TargetInvocation');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure FailedGetInNewRecordIsHeld()
    begin
        Modal(2);
        Held('new=D; ', 'The BKF Line does not exist. Identification fields and values: Doc No.=''NOPE'',Line No.=''0''', 'DB:RecordNotFound');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure ErrorInAfterGetCurrRecordIsHeld()
    begin
        Modal(4);
        Held('new=D; acr=D; ', 'BOOM acr', 'Dialog:TargetInvocation');
    end;

    [Test]
    [HandlerFunctions('ErrRunH')]
    procedure ErrorInAfterGetCurrRecordIsHeldUnderPageRun()
    begin
        InitD();
        Log.Reset(4);
        asserterror
        begin
            Page.Run(Page::"BKF Err", L);
            Log.Last('back');
            Error('DONE');
        end;
        Log.Last('end');
        Held('new=D; acr=D; ', 'BOOM acr', 'Dialog:TargetInvocation');
    end;

    [Test]
    procedure ErrorHeldOnATrappedPageLeavesNoRow()
    var
        P: TestPage "BKF Err";
    begin
        InitD();
        Log.Reset(4);
        asserterror
        begin
            P.Trap();
            Page.Run(Page::"BKF Err", L);
            Log.Last('open');
            Log.Add('first=' + Format(P.First()));
            Log.Add('flag=' + P.Flag.Value());
            P.Close();
            Log.Last('closed');
            Error('DONE');
        end;
        Log.Last('end');
        Check('new=D; acr=D; open[BOOM acr|Dialog:TargetInvocation]; first=No; flag=; qc=D; closed[BOOM acr|Dialog:TargetInvocation]; end[DONE|Dialog]; ');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure FailedGetInAfterGetCurrRecordIsHeld()
    begin
        Modal(5);
        Held('new=D; acr=D; ', 'The BKF Line does not exist. Identification fields and values: Doc No.=''NOPE'',Line No.=''0''', 'DB:RecordNotFound');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure ErrorInTheNewRecordEventIsHeld()
    begin
        Modal(9);
        Held('new=D; ', 'BOOM newsub', 'Dialog:TargetInvocation');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure ErrorInTheAfterGetCurrRecordEventIsHeld()
    begin
        Modal(10);
        Held('new=D; acr=D; ', 'BOOM acrsub', 'Dialog:TargetInvocation');
    end;

    // The handler of these four is declared and never called: the open itself raises. Without a handler BC answers
    // "Unhandled UI" instead.
    [Test]
    [HandlerFunctions('ErrH')]
    procedure TestFieldInNewRecordEndsThePage()
    begin
        Modal(3);
        Check('new=D; end[Other must have a value in BKF Line: Doc No.=D, Line No.=0. It cannot be zero or empty.|ClientPageAbort:FormAbort]; ');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure TestFieldInAfterGetCurrRecordEndsThePage()
    begin
        Modal(6);
        Check('new=D; acr=D; end[Other must have a value in BKF Line: Doc No.=D, Line No.=0. It cannot be zero or empty.|ClientPageAbort:FormAbort]; ');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure FieldErrorIsRaisedByTheOpen()
    begin
        Modal(7);
        Check('new=D; acr=D; end[You must specify Other in BKF Line Doc No.=''D'',Line No.=''0''.|NCLCSRTS:TableErrorStr]; ');
    end;

    [Test]
    [HandlerFunctions('ErrH')]
    procedure DivisionByZeroEndsThePage()
    begin
        Modal(8);
        Check('new=D; acr=D; end[Attempted to divide by zero.|ClientPageAbort:FormAbort]; ');
    end;

    [ModalPageHandler]
    procedure ErrValH(var P: TestPage "BKF Err Val")
    begin
        Log.Last('h');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ErrValH')]
    procedure ErrorInTheKeyFieldValidationIsHeld()
    var
        Val: Record "BKF Err Val";
    begin
        Init(0);
        Val.SetRange("Doc No.", 'D');
        asserterror
        begin
            Page.RunModal(Page::"BKF Err Val", Val);
            Log.Last('back');
            Error('DONE');
        end;
        Log.Last('end');
        Held('val=D; ', 'BOOM val', 'Dialog:TargetInvocation');
    end;

    [ModalPageHandler]
    procedure TwoH(var P: TestPage "BKF Two")
    begin
        Log.Last('h');
        P.OK().Invoke();
    end;

    local procedure RunTwo(Mode: Integer)
    var
        Two: Record "BKF Two";
    begin
        Init(Mode);
        Two.SetRange(K1, 'D');
        Two.SetRange(K2, 5);
        asserterror
        begin
            Page.RunModal(Page::"BKF Two", Two);
            Log.Last('back');
            Error('DONE');
        end;
        Log.Last('end');
    end;

    [Test]
    [HandlerFunctions('TwoH')]
    procedure BothKeyValuesAreSetBeforeTheFirstValidation()
    begin
        RunTwo(1);
        Check('v1=D/5; h[BOOM v1|Dialog:TargetInvocation]; qc=D/5; back[BOOM v1|Dialog:TargetInvocation]; end[DONE|Dialog]; ');
    end;

    [Test]
    [HandlerFunctions('TwoH')]
    procedure ErrorInTheSecondKeyValidationIsHeld()
    begin
        RunTwo(2);
        Check('v1=D/5; v2=D/5; h[BOOM v2|Dialog:TargetInvocation]; qc=D/5; back[BOOM v2|Dialog:TargetInvocation]; end[DONE|Dialog]; ');
    end;
}
