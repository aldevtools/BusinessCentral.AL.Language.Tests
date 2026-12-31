// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of MdtObjects.al
// Probe: al-runner issue 12595. Measured in a standalone app on BC 28.5; 27.5 and 29.0 by the corpus CI.
// Facts:
//   - a TryFunction does not catch the cancel of a report over its MaximumDatasetSize: not for Report.Run, RunModal, the report
//     variable's Run and RunModal, SaveAs as a statement (static and variable), Execute, a nested TryFunction, a TryFunction in the
//     trigger of another report, a Codeunit.Run statement in between, with the result of the TryFunction used or not;
//   - asserterror, a Codeunit.Run with its result used and a SaveAs with its result used catch it, also inside a TryFunction;
//   - the same TryFunction catches the report's own Error, a plain Error, and an Error with the text of the cancel.
// Every cell runs a quiet report before and after: BC 27 can raise the cancel once more in the next report run (MdsTests.al).
// BC versions: 27 - 29

codeunit 61989 "LT MDT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT MDT Log";
        Calls: Codeunit "LT MDT Calls";
        LimitTxt: Label 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.', Locked = true;

    local procedure Drain()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Commit();
        TempBlob.CreateOutStream(OutS);
        if Report.SaveAs(Report::"LT MDT Quiet", '', ReportFormat::Xml, OutS) then;
        ClearLastError();
    end;

    // 'DONE ...' in the result means that the statement returned; without it the error left the statement.
    local procedure Cell(How: Text; What: Text) Result: Text
    var
        Ok: Boolean;
    begin
        Drain();
        Log.Reset();
        asserterror
        begin
            case How of
                'plain':
                    Calls.Go(What);
                'try':
                    Ok := Calls.TryGo(What);
                'tryunused':
                    Calls.TryGo(What);
                'runoftry':
                    Ok := Codeunit.Run(Codeunit::"LT MDT Try Go");
            end;
            Error('DONE ok=%1 last=%2 %3', Ok, GetLastErrorCode(), GetLastErrorText());
        end;
        Result := 'log=' + Log.Taken() + ' error=' + GetLastErrorCode() + ' | ' + GetLastErrorText();
        Drain();
    end;

    local procedure Raised(): Text
    begin
        exit('log= error=AL:OperationCanceled | ' + LimitTxt);
    end;

    local procedure Check(How: Text; What: Text; Expected: Text)
    begin
        Observer.Observe('out', Cell(How, What));
        Observer.Expect('out', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure MDT_Plain_ReportRun_Raises()
    begin
        Check('plain', 'proc', Raised());
    end;

    [Test]
    procedure MDT_Try_ReportRun_NotCaught()
    begin
        Check('try', 'proc', Raised());
    end;

    [Test]
    procedure MDT_Try_ReportRunModal_NotCaught()
    begin
        Check('try', 'procmodal', Raised());
    end;

    [Test]
    procedure MDT_Try_ReportVarRun_NotCaught()
    begin
        Check('try', 'procvar', Raised());
    end;

    [Test]
    procedure MDT_Try_ReportVarRunModal_NotCaught()
    begin
        Check('try', 'procvarmodal', Raised());
    end;

    [Test]
    procedure MDT_Try_SaveAsStatement_NotCaught()
    begin
        Check('try', 'saveas', Raised());
    end;

    [Test]
    procedure MDT_Try_VarSaveAsStatement_NotCaught()
    begin
        Check('try', 'saveasvar', Raised());
    end;

    [Test]
    procedure MDT_Try_Execute_NotCaught()
    begin
        Check('try', 'execute', Raised());
    end;

    [Test]
    procedure MDT_Try_Nested_NotCaught()
    begin
        Check('try', 'nested', Raised());
    end;

    [Test]
    procedure MDT_Try_InOtherReportTrigger_NotCaught()
    begin
        Check('try', 'outer', Raised());
    end;

    [Test]
    procedure MDT_Plain_TryInOtherReportTrigger_NotCaught()
    begin
        Check('plain', 'outer', Raised());
    end;

    [Test]
    procedure MDT_Try_CodeunitRunStatement_NotCaught()
    begin
        Check('try', 'unguarded', Raised());
    end;

    [Test]
    procedure MDT_TryResultUnused_NotCaught()
    begin
        Check('tryunused', 'proc', Raised());
    end;

    [Test]
    procedure MDT_Try_UsedSaveAs_Catches()
    begin
        Check('try', 'saveasused', 'log=saveas=No;after; error=Dialog | DONE ok=Yes last=AL:OperationCanceled ' + LimitTxt);
    end;

    [Test]
    procedure MDT_Try_Asserterror_Catches()
    begin
        Check('try', 'asserted', 'log=asserted AL:OperationCanceled;after; error=Dialog | DONE ok=Yes last=AL:OperationCanceled ' + LimitTxt);
    end;

    [Test]
    procedure MDT_Try_UsedCodeunitRun_Catches()
    begin
        Check('try', 'guarded', 'log=guarded=No AL:OperationCanceled;after; error=Dialog | DONE ok=Yes last=AL:OperationCanceled ' + LimitTxt);
    end;

    [Test]
    procedure MDT_UsedCodeunitRunOfTry_Catches()
    begin
        Check('runoftry', 'proc', 'log= error=Dialog | DONE ok=No last=AL:OperationCanceled ' + LimitTxt);
    end;

    [Test]
    procedure MDT_Try_ReportOwnError_Caught()
    begin
        Check('try', 'raises', 'log= error=Dialog | DONE ok=No last=Dialog own error');
    end;

    [Test]
    procedure MDT_Try_PlainError_Caught()
    begin
        Check('try', 'error', 'log= error=Dialog | DONE ok=No last=Dialog plain error');
    end;

    [Test]
    procedure MDT_Try_ErrorWithCancelText_Caught()
    begin
        Check('try', 'copied', 'log= error=Dialog | DONE ok=No last=Dialog ' + LimitTxt);
    end;
}
