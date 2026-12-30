// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473HeldRunObjects.al
// Probe: al-runner pull request 12473, review round 4: a report run or an error inside the trigger that saves the
//   current TestPage row, and what the page does at the next action, the next SetValue and the close.
// Trace: modify/acted = runs of the saving trigger and of the action on another page, vec = ValidationErrorCount.
//   The action turns the report run off, except where the name says ConditionStaysOn or NoReport.
// Not measured: nothing of this list on a List page. Condition-stays-on cells equal their pair and are pinned once.
// Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 87530 "RVQ H Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ H Log";

    [Test]
    procedure ReportRunModal_InModifyTrigger_SaveHeldOnce()
    begin
        ActThenClose(1, 1, true, false, true, 1, false, HeldOnce());
    end;

    [Test]
    procedure ReportRunModal_ConditionStaysOn_SaveHeldOnce()
    begin
        ActThenClose(1, 1, true, false, false, 1, false, HeldOnce());
    end;

    [Test]
    procedure RequestPage_InModifyTrigger_SaveHeldOnce()
    begin
        ActThenClose(2, 1, true, false, true, 1, false, HeldOnce());
    end;

    [Test]
    procedure NoReport_InModifyTrigger_TypedValueSaved()
    begin
        ActThenClose(1, 1, false, false, false, 1, false,
            'act1: modify=1 acted=1 vec=0 stored=typed; closed(stored=typed) close:NOERR modify=1 acted=1 after=a');
    end;

    [Test]
    procedure ReportRunModal_ConditionInDatabase_SaveHeldOnce()
    begin
        ActThenClose(1, 1, true, true, true, 1, false, HeldOnce());
    end;

    [Test]
    procedure ReportRunModal_TwoActions_SaveNotRetried()
    begin
        ActThenClose(1, 1, true, false, true, 2, false,
            'act1: modify=1 acted=1 vec=1 stored=a; act2: modify=1 acted=2 vec=1 stored=a; ' +
            'closed(stored=a) close:NOERR modify=1 acted=2 after=a');
    end;

    [Test]
    procedure ReportRunModal_CloseByOk_NoErrorNoRetry()
    begin
        ActThenClose(1, 1, true, false, true, 1, true, HeldOnce());
    end;

    [Test]
    procedure ReportRunModal_InPageModifyTrigger_SaveHeldOnce()
    begin
        ActThenClose(1, 2, true, false, true, 1, false, HeldOnce());
    end;

    [Test]
    procedure ReportRunModal_SetValueAfterHeld_ShownNotSaved()
    begin
        ActSetClose(1, true, SetAfterHeld());
    end;

    [Test]
    procedure RequestPage_SetValueAfterHeld_ShownNotSaved()
    begin
        ActSetClose(2, true, SetAfterHeld());
    end;

    [Test]
    procedure Error_SetValueAfterHeld_ShownNotSaved()
    begin
        ActSetClose(5, true, SetAfterHeld());
    end;

    [Test]
    procedure CodeunitRunOfReportRun_InModifyTrigger_SaveHeld()
    begin
        ActSetClose(3, false, HeldNoSet());
    end;

    [Test]
    procedure CodeunitRunOfRunModal_InModifyTrigger_SaveHeld()
    begin
        ActSetClose(4, false, HeldNoSet());
    end;

    [Test]
    procedure CodeunitRunOfVarRun_InModifyTrigger_SaveHeld()
    begin
        ActSetClose(6, false, HeldNoSet());
    end;

    [Test]
    procedure CodeunitRunOfRunWithArgs_InModifyTrigger_SaveHeld()
    begin
        ActSetClose(7, false, HeldNoSet());
    end;

    [Test]
    procedure CodeunitRunOfVarRunModal_InModifyTrigger_SaveHeld()
    begin
        ActSetClose(8, false, HeldNoSet());
    end;

    [Test]
    procedure CodeunitRunOfVarRequestPage_InModifyTrigger_SaveHeld()
    begin
        ActSetClose(9, false, HeldNoSet());
    end;

    // A request page handler or report handler is bound, and the saving trigger reaches the report only
    // through Codeunit.Run.

    [Test]
    [HandlerFunctions('CancelRequest')]
    procedure CodeunitRunOfRunModal_RequestPageHandlerBound_SavedOnce()
    begin
        ActCloseBehind(4, HandledOnce('request page'));
    end;

    [Test]
    [HandlerFunctions('CancelRequest')]
    procedure CodeunitRunOfReportRun_RequestPageHandlerBound_SavedOnce()
    begin
        ActCloseBehind(3, HandledOnce('request page'));
    end;

    [Test]
    [HandlerFunctions('TakeReport')]
    procedure CodeunitRunOfRunModal_ReportHandlerBound_SavedOnce()
    begin
        ActCloseBehind(4, HandledOnce('report handler'));
    end;

    [Test]
    [HandlerFunctions('TakeReport')]
    procedure CodeunitRunOfReportRun_ReportHandlerBound_SavedOnce()
    begin
        ActCloseBehind(3, HandledOnce('report handler'));
    end;

    [RequestPageHandler]
    procedure CancelRequest(var RequestPage: TestRequestPage "RVQ H Report")
    begin
        Log.Step('request page');
        RequestPage.Cancel().Invoke();
    end;

    [ReportHandler]
    procedure TakeReport(var Rep: Report "RVQ H Report")
    begin
        Log.Step('report handler');
    end;

    local procedure HandledOnce(Handler: Text): Text
    begin
        exit(Handler + '; act modify=1 acted=1 vec=0 stored=typed; closed modify=1 acted=1 stored=typed; ' +
            'err=NOERR end modify=1 acted=1 after=a');
    end;

    local procedure ActCloseBehind(Kind: Integer; Expected: Text)
    var
        Row: Record "RVQ H Behind Rec";
        Card: TestPage "RVQ H Behind Card";
        Other: TestPage "RVQ H Other Card";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Txt := 'a';
        Row.Insert();
        Commit();
        Log.Disarm();
        Other.OpenEdit();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.TxtF.SetValue('typed');
        Log.Arm(Kind, 1, true, false, true);
        ClearLastError();
        asserterror
        begin
            Other.Ping.Invoke();
            Row.Get(1);
            Log.Step(StrSubstNo('act %1 vec=%2 stored=%3', Log.Counts(), Card.ValidationErrorCount(), Row.Txt));
            Card.Close();
            Row.Get(1);
            Log.Step(StrSubstNo('closed %1 stored=%2', Log.Counts(), Row.Txt));
            Error('NOERR');
        end;
        Row.Get(1);
        Assert.AreEqual(
            Expected,
            StrSubstNo('%1err=%2 end %3 after=%4', Log.AllSteps(), GetLastErrorText(), Log.Counts(), Row.Txt),
            'handler bound');
    end;

    local procedure HeldOnce(): Text
    begin
        exit('act1: modify=1 acted=1 vec=1 stored=a; closed(stored=a) close:NOERR modify=1 acted=1 after=a');
    end;

    local procedure SetAfterHeld(): Text
    begin
        exit('act modify=1 acted=1 vec=1 stored=a; set modify=1 acted=1 vec=1 stored=a shown=again; ' +
            'closed modify=1 acted=1 stored=a; err=NOERR end modify=1 acted=1 after=a');
    end;

    local procedure HeldNoSet(): Text
    begin
        exit('act modify=1 acted=1 vec=1 stored=a; closed modify=1 acted=1 stored=a; ' +
            'err=NOERR end modify=1 acted=1 after=a');
    end;

    local procedure ActThenClose(Kind: Integer; Where: Integer; Start: Boolean; FromDb: Boolean; Clear: Boolean; Times: Integer; UseOk: Boolean; Expected: Text)
    var
        Row: Record "RVQ H Rec";
        Flag: Record "RVQ H Flag";
        Card: TestPage "RVQ H Card";
        Other: TestPage "RVQ H Other Card";
        Seen: Text;
        I: Integer;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Txt := 'a';
        Row.Insert();
        Flag.DeleteAll();
        Flag.Id := 1;
        Flag.On := Start;
        Flag.Insert();
        Commit();
        Log.Disarm();
        Other.OpenEdit();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.TxtF.SetValue('typed');
        Log.Arm(Kind, Where, Start, FromDb, Clear);
        for I := 1 to Times do begin
            Other.Ping.Invoke();
            Row.Get(1);
            Seen += StrSubstNo('act%1: %2 vec=%3 stored=%4; ', I, Log.Counts(), Card.ValidationErrorCount(), Row.Txt);
        end;
        ClearLastError();
        asserterror
        begin
            if UseOk then
                Card.OK().Invoke()
            else
                Card.Close();
            Row.Get(1);
            Seen += StrSubstNo('closed(stored=%1) ', Row.Txt);
            Error('NOERR');
        end;
        Row.Get(1);
        Assert.AreEqual(
            Expected,
            StrSubstNo('%1close:%2 %3 after=%4', Seen, GetLastErrorText(), Log.Counts(), Row.Txt),
            'held save');
    end;

    local procedure ActSetClose(Kind: Integer; SetAgain: Boolean; Expected: Text)
    var
        Row: Record "RVQ H Rec";
        Card: TestPage "RVQ H Card";
        Other: TestPage "RVQ H Other Card";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Txt := 'a';
        Row.Insert();
        Commit();
        Log.Disarm();
        Other.OpenEdit();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.TxtF.SetValue('typed');
        Log.Arm(Kind, 1, true, false, true);
        ClearLastError();
        asserterror
        begin
            Other.Ping.Invoke();
            Row.Get(1);
            Log.Step(StrSubstNo('act %1 vec=%2 stored=%3', Log.Counts(), Card.ValidationErrorCount(), Row.Txt));
            if SetAgain then begin
                Card.TxtF.SetValue('again');
                Row.Get(1);
                Log.Step(StrSubstNo('set %1 vec=%2 stored=%3 shown=%4', Log.Counts(), Card.ValidationErrorCount(), Row.Txt, Card.TxtF.Value));
            end;
            Card.Close();
            Row.Get(1);
            Log.Step(StrSubstNo('closed %1 stored=%2', Log.Counts(), Row.Txt));
            Error('NOERR');
        end;
        Row.Get(1);
        Assert.AreEqual(
            Expected,
            StrSubstNo('%1err=%2 end %3 after=%4', Log.AllSteps(), GetLastErrorText(), Log.Counts(), Row.Txt),
            'held save');
    end;
}
