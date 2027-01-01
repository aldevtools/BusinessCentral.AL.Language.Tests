// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: ReportReadyMatrixFixtures.al
// Facts: the subscriber of ReportManagement.OnAfterDocumentReady runs under the report's format region (the property, or the
//   one set on the report variable, which wins) and under a GlobalLanguage that OnPreReport set, as OnPostReport does. It is
//   called when bound at any point before the items end, and not when bound in OnPostReport. An Error it raises ends the report
//   without OnPostReport. Quit in OnPostReport of a report does not take the document away, and keeps the OnPostReport of its
//   report extension from running. The own stream of a subscriber is what a save delivers.
// Starts: "S" SaveAs statement, "A" SaveAs with a used result, "V" and "B" the same on a report variable, "R" Run, "M"
//   RunModal, "X" Execute, "r" and "m" Run and RunModal on a report variable. "R"/"W"/"E" before them is the RDLC, Word or
//   Excel layout report.
// Not measured: a variable language other than 1036; a report extension on an Excel layout report; error texts raised from
//   an extension trigger; a start after a MaximumDatasetSize cancel (differs from run to run).

codeunit 52388 "Test Report Ready Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ReadyMx Log";
        Blob: Codeunit "Temp Blob";
        VariableLanguage: Integer;
        VariableRegion: Text;
        Prebind: Boolean;
        BindAt: Text;
        UnbindAt: Text;
        ErrorAt: Text;
        QuitAt: Text;
        SetLanguageAt: Text;
        Replace: Boolean;

    [Test]
    procedure FormatRegionProperty_SubscriberFormatsAsOnPostReport()
    begin
        Initialize();
        Prebind := true;
        AssertRegionStarts(Report::"LT ReadyMx Region Rdlc", Report::"LT ReadyMx Region Word",
            'RXS RPS RDS RES WXS WPS WDS WHS RXA R-R R-M R-X', '1.234,5|03.04.26');
    end;

    [Test]
    procedure VariableFormatRegion_SubscriberFormatsInThatRegion()
    begin
        Initialize();
        Prebind := true;
        VariableRegion := 'it-IT';
        AssertRegionStarts(Report::"LT ReadyMx Rdlc", Report::"LT ReadyMx Word",
            'RXV RPV RDV REV WXV WPV WDV WHV RXB R-r R-m', '1.234,5|03/04/26');
    end;

    [Test]
    procedure VariableFormatRegion_WinsOverTheProperty()
    begin
        Initialize();
        Prebind := true;
        VariableRegion := 'it-IT';
        AssertRegionStarts(Report::"LT ReadyMx Region Rdlc", Report::"LT ReadyMx Region Word",
            'RXV RPV RDV REV WXV WPV WDV WHV RXB R-r R-m', '1.234,5|03/04/26');
    end;

    [Test]
    procedure OnPreReportLanguage_SubscriberSeesItAndItStays()
    var
        Before: Text;
        Changed: Text;
        Label1: Text;
        OldLanguage: Integer;
        LanguageAfter: Integer;
    begin
        Initialize();
        Prebind := true;
        OldLanguage := GlobalLanguage();
        SetLanguageAt := 'Pre';
        foreach Label1 in 'RXS RPS RDS RES WXS WPS WDS WHS RXA R-R R-M R-X'.Split(' ') do begin
            Before := Log.Values();
            Run(Label1, Report::"LT ReadyMx Rdlc", Report::"LT ReadyMx Word");
            LanguageAfter := GlobalLanguage();
            Changed := Log.Values();
            // Restore before the asserts, so a failing one does not leave the language of the run in the session.
            GlobalLanguage(OldLanguage);
            // The language of OnPreReport is still in force after the call.
            Assert.AreEqual(1030, LanguageAfter, Label1 + ' after the call');
            Assert.AreEqual(StrSubstNo('Pre=%1;Ready=%2;Post=%2;', Before, Changed), Log.GetSeen(), Label1);
        end;
    end;

    [Test]
    procedure VariableLanguage_LeavesGlobalLanguageInTheSubscriber()
    var
        Before: Text;
        Label1: Text;
    begin
        Initialize();
        Prebind := true;
        VariableLanguage := 1036;
        foreach Label1 in 'RXV RPV RDV REV WXV WPV WDV WHV RXB R-r R-m'.Split(' ') do begin
            Before := Log.Values();
            Run(Label1, Report::"LT ReadyMx Rdlc", Report::"LT ReadyMx Word");
            Assert.AreEqual(StrSubstNo('Pre=%1;Ready=%1;Post=%1;', Before), Log.GetSeen(), Label1);
        end;
    end;

    [Test]
    procedure BoundInOnInitReport_IsCalled()
    begin
        Initialize();
        BindAt := 'Init';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure BoundInOnPreReport_IsCalled()
    begin
        Initialize();
        BindAt := 'Pre';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure BoundInTheLastOnAfterGetRecord_IsCalled()
    begin
        Initialize();
        BindAt := 'Get2';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure BoundInOnPostDataItem_IsCalled()
    begin
        Initialize();
        BindAt := 'PostItem';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure BoundInOnPostReport_IsNotCalled()
    begin
        Initialize();
        BindAt := 'Post';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Post,');
    end;

    [Test]
    procedure UnboundInOnPostReport_WasCalledBefore()
    begin
        Initialize();
        Prebind := true;
        UnbindAt := 'Post';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure SubscriberError_SkipsOnPostReport()
    begin
        Initialize();
        Prebind := true;
        ErrorAt := 'Ready';
        AssertPlainStarts('empty', 'ERR-Ready', 'Init,Pre,Get1,Get2,PostItem,Ready,');
    end;

    [Test]
    procedure SubscriberError_ExtendedReport_SkipsBothOnPostReport()
    begin
        Initialize();
        Prebind := true;
        ErrorAt := 'Ready';
        AssertExtendedStarts('empty', 'ERR-Ready', 'Ready,');
    end;

    [Test]
    procedure QuitInOnPostReport_DeliversTheDocument()
    begin
        Initialize();
        Prebind := true;
        QuitAt := 'Post';
        AssertPlainStarts('doc', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure QuitInOnPostReport_ExtendedReport_SkipsExtensionOnPostReport()
    begin
        Initialize();
        Prebind := true;
        QuitAt := 'Post';
        AssertExtendedStarts('doc', '', 'Ready,Post,');
    end;

    [Test]
    procedure QuitInExtensionOnPostReport_DeliversTheDocument()
    begin
        Initialize();
        Prebind := true;
        QuitAt := 'XPost';
        AssertExtendedStarts('doc', '', 'Ready,Post,XPost,');
    end;

    [Test]
    procedure SubscriberOwnStream_IsTheDocumentOfEveryStart()
    begin
        Initialize();
        Prebind := true;
        Replace := true;
        AssertPlainStarts('own4', '', 'Init,Pre,Get1,Get2,PostItem,Ready,Post,');
    end;

    [Test]
    procedure SubscriberOwnStream_ExtendedReport_RunsBothOnPostReportAfter()
    begin
        Initialize();
        Prebind := true;
        Replace := true;
        AssertExtendedStarts('own4', '', 'Ready,Post,XPost,');
    end;

    [Test]
    procedure SubscriberOwnStream_ReportAfterTheRunIsNotReplaced()
    var
        OutStr: OutStream;
    begin
        Initialize();
        Prebind := true;
        Replace := true;
        Run('RXS', Report::"LT ReadyMx Rdlc", Report::"LT ReadyMx Word");
        Assert.AreEqual('own4', Delivery(), 'during the run');
        Clear(Blob);
        Blob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"LT ReadyMx Rdlc", '', ReportFormat::Xml, OutStr);
        Assert.AreEqual('doc', Delivery(), 'after the run');
    end;

    local procedure Initialize()
    begin
        Log.Release();
        Log.Reset();
        BindAt := '';
        UnbindAt := '';
        ErrorAt := '';
        QuitAt := '';
        SetLanguageAt := '';
        Replace := false;
        VariableLanguage := 0;
        VariableRegion := '';
        Prebind := false;
    end;

    // The format of the report holds in OnPreReport, the event and OnPostReport, and is gone after the call.
    local procedure AssertRegionStarts(RdlcId: Integer; WordId: Integer; Starts: Text; Expected: Text)
    var
        Before: Text;
        Inside: Text;
        Label1: Text;
    begin
        foreach Label1 in Starts.Split(' ') do begin
            Before := Log.Values();
            Run(Label1, RdlcId, WordId);
            Inside := StrSubstNo('%1|%2|%3', Expected, GlobalLanguage(), WindowsLanguage());
            Assert.AreEqual(StrSubstNo('Pre=%1;Ready=%1;Post=%1;', Inside), Log.GetSeen(), Label1);
            Assert.AreEqual(Before, Log.Values(), Label1 + ' after the call');
        end;
    end;

    local procedure AssertPlainStarts(Stream: Text; ErrorText: Text; Trace: Text)
    var
        Label1: Text;
    begin
        foreach Label1 in 'RXS RPS RDS RES WXS WPS WDS WHS EES RXA RXV RXB WHV R-R R-M R-X R-r R-m W-R W-X'.Split(' ') do
            AssertStart(Label1, Report::"LT ReadyMx Rdlc", Report::"LT ReadyMx Word", Stream, ErrorText, Trace);
    end;

    local procedure AssertExtendedStarts(Stream: Text; ErrorText: Text; Trace: Text)
    var
        Label1: Text;
    begin
        foreach Label1 in 'RXS RPS RDS RES WXS WPS WDS WHS RXA RXV RXB WHV R-R R-M R-X R-r R-m W-R W-X'.Split(' ') do
            AssertStart(Label1, Report::"LT ReadyMx Ext Rdlc", Report::"LT ReadyMx Ext Word", Stream, ErrorText, Trace);
    end;

    local procedure AssertStart(Start: Text; RdlcId: Integer; WordId: Integer; Stream: Text; ErrorText: Text; Trace: Text)
    var
        Outcome: Text;
        Delivered: Text;
        Form: Text;
    begin
        Form := CopyStr(Start, 3, 1);
        Outcome := Run(Start, RdlcId, WordId);
        Delivered := Stream;
        if Form in ['R', 'M', 'X', 'r', 'm'] then
            Delivered := 'empty';
        if ErrorText = '' then begin
            if Form in ['A', 'B'] then
                Assert.AreEqual('true', Outcome, Start)
            else
                Assert.AreEqual('ok', Outcome, Start);
        end else
            if Form in ['A', 'B'] then
                Assert.AreEqual('false', Outcome, Start)
            else
                Assert.AreEqual('raised', Outcome, Start);
        Assert.AreEqual(ErrorText, GetLastErrorText(), Start);
        Assert.AreEqual(Delivered, Delivery(), Start);
        Assert.AreEqual(Trace, Log.GetTrace(), Start);
    end;

    // Runs one start and answers "ok", "raised", or the used result of a save.
    local procedure Run(Start: Text; RdlcId: Integer; WordId: Integer): Text
    var
        OutStr: OutStream;
        Form: Text;
        ReportId: Integer;
        Format1: ReportFormat;
        Answer: Boolean;
        Ok: Boolean;
    begin
        case CopyStr(Start, 1, 1) of
            'R':
                ReportId := RdlcId;
            'W':
                ReportId := WordId;
            'E':
                ReportId := Report::"LT ReadyMx Excel";
        end;
        case CopyStr(Start, 2, 1) of
            'X':
                Format1 := ReportFormat::Xml;
            'P':
                Format1 := ReportFormat::Pdf;
            'D':
                Format1 := ReportFormat::Word;
            'E':
                Format1 := ReportFormat::Excel;
            'H':
                Format1 := ReportFormat::Html;
        end;
        Form := CopyStr(Start, 3, 1);
        Log.Reset();
        ArmLog();
        if Prebind then
            Log.Bind();
        Clear(Blob);
        Blob.CreateOutStream(OutStr);
        ClearLastError();
        case Form of
            'S':
                Ok := TrySave(ReportId, Format1, OutStr);
            'A':
                Ok := TrySaveUsed(ReportId, Format1, OutStr, Answer);
            'V', 'B':
                Ok := TrySaveVariable(ReportId, Format1, OutStr, Form = 'B', Answer);
            'R', 'M', 'X':
                Ok := TryRun(ReportId, Form);
            'r', 'm':
                Ok := TryRunVariable(ReportId, Form);
        end;
        // Every start above is a TryFunction, so a failing one gets here too.
        Log.Release();
        if not Ok then
            exit('raised');
        if Form in ['A', 'B'] then
            exit(Format(Answer, 0, 9));
        exit('ok');
    end;

    local procedure ArmLog()
    begin
        if BindAt <> '' then
            Log.SetBindAt(BindAt);
        if UnbindAt <> '' then
            Log.SetUnbindAt(UnbindAt);
        if ErrorAt <> '' then
            Log.SetErrorAt(ErrorAt);
        if QuitAt <> '' then
            Log.SetQuitAt(QuitAt);
        if SetLanguageAt <> '' then
            Log.SetLanguageSetAt(SetLanguageAt);
        if Replace then
            Log.SetReplace();
    end;

    local procedure Delivery(): Text
    var
        InStr: InStream;
        Head: Text;
    begin
        if not Blob.HasValue() then
            exit('empty');
        Blob.CreateInStream(InStr);
        InStr.ReadText(Head, 4);
        if Head = 'REPL' then
            exit('own' + Format(Blob.Length(), 0, 9));
        exit('doc');
    end;

    [TryFunction]
    local procedure TrySave(ReportId: Integer; Format1: ReportFormat; var OutStr: OutStream)
    begin
        Report.SaveAs(ReportId, '', Format1, OutStr);
    end;

    [TryFunction]
    local procedure TrySaveUsed(ReportId: Integer; Format1: ReportFormat; var OutStr: OutStream; var Answer: Boolean)
    begin
        Answer := Report.SaveAs(ReportId, '', Format1, OutStr);
    end;

    [TryFunction]
    local procedure TryRun(ReportId: Integer; Form: Text)
    begin
        case Form of
            'R':
                Report.Run(ReportId, false);
            'M':
                Report.RunModal(ReportId, false);
            'X':
                Report.Execute(ReportId, '');
        end;
    end;

    [TryFunction]
    local procedure TrySaveVariable(ReportId: Integer; Format1: ReportFormat; var OutStr: OutStream; Used: Boolean; var Answer: Boolean)
    var
        Rdlc: Report "LT ReadyMx Rdlc";
        Word: Report "LT ReadyMx Word";
        Excel: Report "LT ReadyMx Excel";
        RegionRdlc: Report "LT ReadyMx Region Rdlc";
        RegionWord: Report "LT ReadyMx Region Word";
        ExtRdlc: Report "LT ReadyMx Ext Rdlc";
        ExtWord: Report "LT ReadyMx Ext Word";
    begin
        case ReportId of
            Report::"LT ReadyMx Rdlc":
                begin
                    if VariableLanguage <> 0 then
                        Rdlc.Language(VariableLanguage);
                    if VariableRegion <> '' then
                        Rdlc.FormatRegion(VariableRegion);
                    if Used then
                        Answer := Rdlc.SaveAs('', Format1, OutStr)
                    else
                        Rdlc.SaveAs('', Format1, OutStr);
                end;
            Report::"LT ReadyMx Word":
                begin
                    if VariableLanguage <> 0 then
                        Word.Language(VariableLanguage);
                    if VariableRegion <> '' then
                        Word.FormatRegion(VariableRegion);
                    if Used then
                        Answer := Word.SaveAs('', Format1, OutStr)
                    else
                        Word.SaveAs('', Format1, OutStr);
                end;
            Report::"LT ReadyMx Excel":
                begin
                    if VariableLanguage <> 0 then
                        Excel.Language(VariableLanguage);
                    if VariableRegion <> '' then
                        Excel.FormatRegion(VariableRegion);
                    if Used then
                        Answer := Excel.SaveAs('', Format1, OutStr)
                    else
                        Excel.SaveAs('', Format1, OutStr);
                end;
            Report::"LT ReadyMx Region Rdlc":
                begin
                    if VariableRegion <> '' then
                        RegionRdlc.FormatRegion(VariableRegion);
                    if Used then
                        Answer := RegionRdlc.SaveAs('', Format1, OutStr)
                    else
                        RegionRdlc.SaveAs('', Format1, OutStr);
                end;
            Report::"LT ReadyMx Region Word":
                begin
                    if VariableRegion <> '' then
                        RegionWord.FormatRegion(VariableRegion);
                    if Used then
                        Answer := RegionWord.SaveAs('', Format1, OutStr)
                    else
                        RegionWord.SaveAs('', Format1, OutStr);
                end;
            Report::"LT ReadyMx Ext Rdlc":
                if Used then
                    Answer := ExtRdlc.SaveAs('', Format1, OutStr)
                else
                    ExtRdlc.SaveAs('', Format1, OutStr);
            Report::"LT ReadyMx Ext Word":
                if Used then
                    Answer := ExtWord.SaveAs('', Format1, OutStr)
                else
                    ExtWord.SaveAs('', Format1, OutStr);
        end;
    end;

    [TryFunction]
    local procedure TryRunVariable(ReportId: Integer; Form: Text)
    var
        Rdlc: Report "LT ReadyMx Rdlc";
        RegionRdlc: Report "LT ReadyMx Region Rdlc";
        ExtRdlc: Report "LT ReadyMx Ext Rdlc";
    begin
        case ReportId of
            Report::"LT ReadyMx Rdlc":
                begin
                    if VariableLanguage <> 0 then
                        Rdlc.Language(VariableLanguage);
                    if VariableRegion <> '' then
                        Rdlc.FormatRegion(VariableRegion);
                    if Form = 'r' then
                        Rdlc.Run()
                    else
                        Rdlc.RunModal();
                end;
            Report::"LT ReadyMx Region Rdlc":
                begin
                    if VariableRegion <> '' then
                        RegionRdlc.FormatRegion(VariableRegion);
                    if Form = 'r' then
                        RegionRdlc.Run()
                    else
                        RegionRdlc.RunModal();
                end;
            Report::"LT ReadyMx Ext Rdlc":
                if Form = 'r' then
                    ExtRdlc.Run()
                else
                    ExtRdlc.RunModal();
        end;
    end;
}
