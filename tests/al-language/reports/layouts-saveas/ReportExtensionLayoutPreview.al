// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunits 98354-98356, reports 97600-97632, 98372, 98373 and 98377-98398 and their extensions below, report 87971
// "XLP PS H2" from ReportExtensionLayoutPreviewShapes.al; layout files in ./xlpv.
// Facts, part 3: an extension's rendering layout without a layout property counts as a layout of its kind: RDLC alone shows Preview,
// Word or Excel does not, and next to an own layout the report's default layout decides. Preview is enabled even when hidden.
// Preview.Visible is the same for Report.Run, Report.RunModal and a report variable's Run and RunModal; the page RunRequestPage
// opens has no Preview action.
// Facts, part 4: with an Excel rendering default the request page has no OK action under any of those four ways; Cancel and a handler
// that returns end the run without an error; Preview and Print raise ReportUnsupportedOperation; so does a run without request page.
// Probe: measured with a standalone app on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Facts, part 1: the built-in actions of a request page. Preview is visible exactly when the default layout is an RDLC layout, the
// report's own or an extension's. Extension triggers and the number of extensions make no difference.
// Facts, part 2: a report whose default layout is an Excel rendering layout. Report extensions change nothing but their own trigger
// in the log. Signature per route (1 Report.Run, 2 report variable Run, 3 Execute, 4 SaveAs Xml, 5 SaveAs Excel, 6 SaveAs Pdf,
// 7 and 8 are routes 1 and 2 with Preview instead of Print on the request page): ok and whether the stream has data, or the
// error (RUO = ReportUnsupportedOperation, RUF = ReportUnsupportedFormat, each with its text), then the trigger log.
// local object: the report and report extension definitions are under test.
// A DefaultLayout property without its file alone is no layout: Preview is shown only when the default kind is RDLC and an RDLC
// layout property or rendering layout exists on the report or an extension.
// Not measured: own RDLC and Word layout properties with DefaultLayout = Word; extensions from two apps.

// Part 1.

report 98372 "XLP PV None"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

report 98373 "XLP PV OwnRdlc"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/layouts-saveas/xlpv/c1.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

report 98377 "XLP PV OwnWord"
{
    DefaultLayout = Word;
    WordLayout = './reports/layouts-saveas/xlpv/c2.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

report 98378 "XLP PV OwnRendRdlc"
{
    DefaultRenderingLayout = OwnRdlc;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(OwnRdlc) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/c3.rdlc'; } }
    var Opt: Integer;
}

report 98379 "XLP PV OwnRendExcel"
{
    DefaultRenderingLayout = OwnExcel;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(OwnExcel) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/c6.xlsx'; } }
    var Opt: Integer;
}

report 98380 "XLP PV ProcessingOnly"
{
    ProcessingOnly = true;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

report 98381 "XLP PV xRdlc"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98357 "XLP PV x xRdlc" extends "XLP PV xRdlc"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/a1.rdlc';
}

report 98382 "XLP PV xRdlcTrig"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98377 "XLP PV x xRdlcTrig" extends "XLP PV xRdlcTrig"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/a2.rdlc';
    trigger OnPreReport() begin end;
}

report 98383 "XLP PV xRdlc yTrig"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98378 "XLP PV x xRdlc yTrig" extends "XLP PV xRdlc yTrig"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/a3.rdlc';
}
reportextension 98379 "XLP PV y xRdlc yTrig" extends "XLP PV xRdlc yTrig"
{
    trigger OnPreReport() begin end;
}

report 98384 "XLP PV xRdlc yRdlc"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98380 "XLP PV x xRdlc yRdlc" extends "XLP PV xRdlc yRdlc"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/a4.rdlc';
}
reportextension 98381 "XLP PV y xRdlc yRdlc" extends "XLP PV xRdlc yRdlc"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/a4b.rdlc';
}

report 98385 "XLP PV xWord"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98382 "XLP PV x xWord" extends "XLP PV xWord"
{
    WordLayout = './reports/layouts-saveas/xlpv/a5.docx';
}

report 98386 "XLP PV xRendExcel"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98383 "XLP PV x xRendExcel" extends "XLP PV xRendExcel"
{
    rendering { layout(ExtExcel) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/a6.xlsx'; } }
}

report 98387 "XLP PV xTrig"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98384 "XLP PV x xTrig" extends "XLP PV xTrig"
{
    trigger OnPreReport() begin end;
}

report 98388 "XLP PV xWordTrig"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 98385 "XLP PV x xWordTrig" extends "XLP PV xWordTrig"
{
    WordLayout = './reports/layouts-saveas/xlpv/a9.docx';
    trigger OnPreReport() begin end;
}

codeunit 98354 "XLP Preview Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Text;

    local procedure ActionValues(PreviewVisible: Boolean; PreviewEnabled: Boolean; PrintVisible: Boolean; PrintEnabled: Boolean; ScheduleVisible: Boolean; ScheduleEnabled: Boolean; CancelVisible: Boolean; CancelEnabled: Boolean): Text
    begin
        exit(
          'Preview=' + Format(PreviewVisible, 0, 9) + ',' + Format(PreviewEnabled, 0, 9) +
          ' Print=' + Format(PrintVisible, 0, 9) + ',' + Format(PrintEnabled, 0, 9) +
          ' Schedule=' + Format(ScheduleVisible, 0, 9) + ',' + Format(ScheduleEnabled, 0, 9) +
          ' Cancel=' + Format(CancelVisible, 0, 9) + ',' + Format(CancelEnabled, 0, 9));
    end;

    local procedure AssertActions(PreviewVisible: Text)
    begin
        Assert.AreEqual(
          'Preview=' + PreviewVisible + ',true Print=true,true Schedule=true,true Cancel=true,true OK: The built-in action = OK is not found on the page.',
          Seen, 'request page actions');
    end;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NoLayout_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV None");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure NoneHandler(var P: TestRequestPage "XLP PV None")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('OwnRdlcHandler')]
    procedure OwnRdlc_PreviewIsShown()
    begin
        Commit();
        Report.Run(Report::"XLP PV OwnRdlc");
        AssertActions('true');
    end;

    [RequestPageHandler]
    procedure OwnRdlcHandler(var P: TestRequestPage "XLP PV OwnRdlc")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('OwnWordHandler')]
    procedure OwnWord_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV OwnWord");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure OwnWordHandler(var P: TestRequestPage "XLP PV OwnWord")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('OwnRendRdlcHandler')]
    procedure OwnRenderingRdlc_PreviewIsShown()
    begin
        Commit();
        Report.Run(Report::"XLP PV OwnRendRdlc");
        AssertActions('true');
    end;

    [RequestPageHandler]
    procedure OwnRendRdlcHandler(var P: TestRequestPage "XLP PV OwnRendRdlc")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('OwnRendExcelHandler')]
    procedure OwnRenderingExcel_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV OwnRendExcel");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure OwnRendExcelHandler(var P: TestRequestPage "XLP PV OwnRendExcel")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('ProcessingOnlyHandler')]
    procedure ProcessingOnly_PreviewAndPrintAreNotFound()
    begin
        Commit();
        Report.Run(Report::"XLP PV ProcessingOnly");
        Assert.AreEqual(
          'Preview: The built-in action = Preview is not found on the page. Print: The built-in action = Print is not found on the page.' +
          ' Schedule=true,true OK=true,true Cancel=true,true',
          Seen, 'request page actions');
    end;

    [RequestPageHandler]
    procedure ProcessingOnlyHandler(var P: TestRequestPage "XLP PV ProcessingOnly")
    var
        B: Boolean;
    begin
        asserterror B := P.Preview().Visible();
        Seen := 'Preview: ' + GetLastErrorText();
        asserterror B := P.Print().Visible();
        Seen += ' Print: ' + GetLastErrorText();
        Seen += ' Schedule=' + Format(P.Schedule().Visible(), 0, 9) + ',' + Format(P.Schedule().Enabled(), 0, 9);
        Seen += ' OK=' + Format(P.OK().Visible(), 0, 9) + ',' + Format(P.OK().Enabled(), 0, 9);
        Seen += ' Cancel=' + Format(P.Cancel().Visible(), 0, 9) + ',' + Format(P.Cancel().Enabled(), 0, 9);
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XRdlcHandler')]
    procedure ExtRdlc_PreviewIsShown()
    begin
        Commit();
        Report.Run(Report::"XLP PV xRdlc");
        AssertActions('true');
    end;

    [RequestPageHandler]
    procedure XRdlcHandler(var P: TestRequestPage "XLP PV xRdlc")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XRdlcTrigHandler')]
    procedure ExtRdlcWithTrigger_PreviewIsShown()
    begin
        Commit();
        Report.Run(Report::"XLP PV xRdlcTrig");
        AssertActions('true');
    end;

    [RequestPageHandler]
    procedure XRdlcTrigHandler(var P: TestRequestPage "XLP PV xRdlcTrig")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XRdlcYTrigHandler')]
    procedure ExtRdlcThenExtTrigger_PreviewIsShown()
    begin
        Commit();
        Report.Run(Report::"XLP PV xRdlc yTrig");
        AssertActions('true');
    end;

    [RequestPageHandler]
    procedure XRdlcYTrigHandler(var P: TestRequestPage "XLP PV xRdlc yTrig")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XRdlcYRdlcHandler')]
    procedure TwoExtRdlc_PreviewIsShown()
    begin
        Commit();
        Report.Run(Report::"XLP PV xRdlc yRdlc");
        AssertActions('true');
    end;

    [RequestPageHandler]
    procedure XRdlcYRdlcHandler(var P: TestRequestPage "XLP PV xRdlc yRdlc")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XWordHandler')]
    procedure ExtWord_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV xWord");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure XWordHandler(var P: TestRequestPage "XLP PV xWord")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XRendExcelHandler')]
    procedure ExtRenderingExcel_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV xRendExcel");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure XRendExcelHandler(var P: TestRequestPage "XLP PV xRendExcel")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XTrigHandler')]
    procedure ExtTriggerOnly_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV xTrig");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure XTrigHandler(var P: TestRequestPage "XLP PV xTrig")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('XWordTrigHandler')]
    procedure ExtWordWithTrigger_PreviewIsHidden()
    begin
        Commit();
        Report.Run(Report::"XLP PV xWordTrig");
        AssertActions('false');
    end;

    [RequestPageHandler]
    procedure XWordTrigHandler(var P: TestRequestPage "XLP PV xWordTrig")
    var
        B: Boolean;
    begin
        Seen := ActionValues(P.Preview().Visible(), P.Preview().Enabled(), P.Print().Visible(), P.Print().Enabled(), P.Schedule().Visible(), P.Schedule().Enabled(), P.Cancel().Visible(), P.Cancel().Enabled());
        asserterror B := P.OK().Visible();
        Seen += ' OK: ' + GetLastErrorText();
        P.Cancel().Invoke();
    end;

    // Preview per way of opening the request page: 1 Report.Run, 2 Report.RunModal, 3 variable Run, 4 variable RunModal,
    // 5 Report.RunRequestPage, 6 variable RunRequestPage. The page RunRequestPage opens has no Preview action.
    [TryFunction]
    local procedure Open(Id: Integer; Opener: Integer)
    var
        NoLayout: Report "XLP PV None";
        OwnRdlc: Report "XLP PV OwnRdlc";
        ExtRdlc: Report "XLP PV xRdlc";
        OwnWord: Report "XLP PV OwnWord";
        ExtWord: Report "XLP PV xWord";
        OwnExcel: Report "XLP PV OwnRendExcel";
        ExtExcel: Report "XLP PV xRendExcel";
        Parameters: Text;
    begin
        case Opener of
            1:
                Report.Run(Id);
            2:
                Report.RunModal(Id);
            3:
                case Id of
                    Report::"XLP PV None":
                        NoLayout.Run();
                    Report::"XLP PV OwnRdlc":
                        OwnRdlc.Run();
                    Report::"XLP PV xRdlc":
                        ExtRdlc.Run();
                    Report::"XLP PV OwnWord":
                        OwnWord.Run();
                    Report::"XLP PV xWord":
                        ExtWord.Run();
                    Report::"XLP PV OwnRendExcel":
                        OwnExcel.Run();
                    Report::"XLP PV xRendExcel":
                        ExtExcel.Run();
                end;
            4:
                case Id of
                    Report::"XLP PV None":
                        NoLayout.RunModal();
                    Report::"XLP PV OwnRdlc":
                        OwnRdlc.RunModal();
                    Report::"XLP PV xRdlc":
                        ExtRdlc.RunModal();
                    Report::"XLP PV OwnWord":
                        OwnWord.RunModal();
                    Report::"XLP PV xWord":
                        ExtWord.RunModal();
                    Report::"XLP PV OwnRendExcel":
                        OwnExcel.RunModal();
                    Report::"XLP PV xRendExcel":
                        ExtExcel.RunModal();
                end;
            5:
                Parameters := Report.RunRequestPage(Id);
            6:
                case Id of
                    Report::"XLP PV None":
                        Parameters := NoLayout.RunRequestPage();
                    Report::"XLP PV OwnRdlc":
                        Parameters := OwnRdlc.RunRequestPage();
                    Report::"XLP PV xRdlc":
                        Parameters := ExtRdlc.RunRequestPage();
                    Report::"XLP PV OwnWord":
                        Parameters := OwnWord.RunRequestPage();
                    Report::"XLP PV xWord":
                        Parameters := ExtWord.RunRequestPage();
                    Report::"XLP PV OwnRendExcel":
                        Parameters := OwnExcel.RunRequestPage();
                    Report::"XLP PV xRendExcel":
                        Parameters := ExtExcel.RunRequestPage();
                end;
        end;
    end;

    local procedure OpenedState(Id: Integer; Opener: Integer): Text
    begin
        Seen := '';
        Commit();
        ClearLastError();
        if Open(Id, Opener) then
            exit(Seen);
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    local procedure AssertEveryOpener(Id: Integer; Expected: Text)
    var
        Opener: Integer;
    begin
        for Opener := 1 to 4 do
            Assert.AreEqual(Expected, OpenedState(Id, Opener), 'opener ' + Format(Opener));
        for Opener := 5 to 6 do
            Assert.AreEqual(
              'TestActionNotFound The built-in action = Preview is not found on the page.', OpenedState(Id, Opener),
              'opener ' + Format(Opener));
    end;

    local procedure PreviewState(Visible: Boolean; Enabled: Boolean): Text
    begin
        exit('visible=' + Format(Visible, 0, 9) + ' enabled=' + Format(Enabled, 0, 9));
    end;

    [Test]
    [HandlerFunctions('PvNoneHandler')]
    procedure EveryOpener_NoLayout()
    begin
        AssertEveryOpener(Report::"XLP PV None", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('PvOwnRdlcHandler')]
    procedure EveryOpener_OwnRdlc()
    begin
        AssertEveryOpener(Report::"XLP PV OwnRdlc", 'visible=true enabled=true');
    end;

    [Test]
    [HandlerFunctions('PvXRdlcHandler')]
    procedure EveryOpener_ExtRdlc()
    begin
        AssertEveryOpener(Report::"XLP PV xRdlc", 'visible=true enabled=true');
    end;

    [Test]
    [HandlerFunctions('PvOwnWordHandler')]
    procedure EveryOpener_OwnWord()
    begin
        AssertEveryOpener(Report::"XLP PV OwnWord", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('PvXWordHandler')]
    procedure EveryOpener_ExtWord()
    begin
        AssertEveryOpener(Report::"XLP PV xWord", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('PvOwnExcelHandler')]
    procedure EveryOpener_OwnRenderingExcel()
    begin
        AssertEveryOpener(Report::"XLP PV OwnRendExcel", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('PvXExcelHandler')]
    procedure EveryOpener_ExtRenderingExcel()
    begin
        AssertEveryOpener(Report::"XLP PV xRendExcel", 'visible=false enabled=true');
    end;

    [RequestPageHandler]
    procedure PvNoneHandler(var P: TestRequestPage "XLP PV None")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvOwnRdlcHandler(var P: TestRequestPage "XLP PV OwnRdlc")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvXRdlcHandler(var P: TestRequestPage "XLP PV xRdlc")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvOwnWordHandler(var P: TestRequestPage "XLP PV OwnWord")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvXWordHandler(var P: TestRequestPage "XLP PV xWord")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvOwnExcelHandler(var P: TestRequestPage "XLP PV OwnRendExcel")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvXExcelHandler(var P: TestRequestPage "XLP PV xRendExcel")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    // Part 3: an extension's rendering layout without a layout property, under Report.Run and Report.RunModal.
    local procedure AssertRunAndRunModal(Id: Integer; Expected: Text)
    var
        Opener: Integer;
    begin
        for Opener := 1 to 2 do
            Assert.AreEqual(Expected, PageState(Id, Opener), 'opener ' + Format(Opener));
    end;

    local procedure PageState(Id: Integer; Opener: Integer): Text
    begin
        Seen := '';
        Commit();
        if Opener = 1 then
            Report.Run(Id)
        else
            Report.RunModal(Id);
        exit(Seen);
    end;

    [Test]
    [HandlerFunctions('W0Handler')]
    procedure ExtRenderingWord_PreviewIsHidden()
    begin
        AssertRunAndRunModal(Report::"XLP PV W0", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('W1Handler')]
    procedure OwnWordAndExtRenderingWord_PreviewIsHidden()
    begin
        AssertRunAndRunModal(Report::"XLP PV W1", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('W2Handler')]
    procedure OwnRenderingWordAndExtRenderingWord_PreviewIsHidden()
    begin
        AssertRunAndRunModal(Report::"XLP PV W2", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('X1Handler')]
    procedure OwnExcelAndExtRenderingExcel_PreviewIsHidden()
    begin
        AssertRunAndRunModal(Report::"XLP PV X1", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('X2Handler')]
    procedure OwnRenderingExcelAndExtRenderingExcel_PreviewIsHidden()
    begin
        AssertRunAndRunModal(Report::"XLP PV X2", 'visible=false enabled=true');
    end;

    [Test]
    [HandlerFunctions('R0Handler')]
    procedure ExtRenderingRdlc_PreviewIsShown()
    begin
        AssertRunAndRunModal(Report::"XLP PV R0", 'visible=true enabled=true');
    end;

    [Test]
    [HandlerFunctions('M1Handler')]
    procedure OwnRdlcAndExtRenderingWord_PreviewIsShown()
    begin
        AssertRunAndRunModal(Report::"XLP PV M1", 'visible=true enabled=true');
    end;

    [Test]
    [HandlerFunctions('M2Handler')]
    procedure OwnRdlcAndExtRenderingExcel_PreviewIsShown()
    begin
        AssertRunAndRunModal(Report::"XLP PV M2", 'visible=true enabled=true');
    end;

    [Test]
    [HandlerFunctions('M3Handler')]
    procedure OwnWordAndExtRenderingRdlc_PreviewIsHidden()
    begin
        AssertRunAndRunModal(Report::"XLP PV M3", 'visible=false enabled=true');
    end;

    [RequestPageHandler]
    procedure W0Handler(var P: TestRequestPage "XLP PV W0")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure W1Handler(var P: TestRequestPage "XLP PV W1")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure W2Handler(var P: TestRequestPage "XLP PV W2")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure X1Handler(var P: TestRequestPage "XLP PV X1")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure X2Handler(var P: TestRequestPage "XLP PV X2")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure R0Handler(var P: TestRequestPage "XLP PV R0")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure M1Handler(var P: TestRequestPage "XLP PV M1")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure M2Handler(var P: TestRequestPage "XLP PV M2")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure M3Handler(var P: TestRequestPage "XLP PV M3")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    // Part 3, the report variable route: the same pairs under a variable's Run and RunModal.

    [Test]
    [HandlerFunctions('R0Handler')]
    procedure NoLayoutExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV R0";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'NoLayoutExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('R0Handler')]
    procedure NoLayoutExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV R0";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'NoLayoutExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('W0Handler')]
    procedure NoLayoutExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV W0";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'NoLayoutExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('W0Handler')]
    procedure NoLayoutExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV W0";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'NoLayoutExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('N1Handler')]
    procedure OwnRdlcExtRenderingRdlc_ReportRun()
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLP PV N1");
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingRdlc_ReportRun');
    end;

    [Test]
    [HandlerFunctions('N1Handler')]
    procedure OwnRdlcExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV N1";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('N1Handler')]
    procedure OwnRdlcExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV N1";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('M1Handler')]
    procedure OwnRdlcExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV M1";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('M1Handler')]
    procedure OwnRdlcExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV M1";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('M2Handler')]
    procedure OwnRdlcExtRenderingExcel_VarRun()
    var
        Rep: Report "XLP PV M2";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('M2Handler')]
    procedure OwnRdlcExtRenderingExcel_VarRunModal()
    var
        Rep: Report "XLP PV M2";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'OwnRdlcExtRenderingExcel_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('M3Handler')]
    procedure OwnWordExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV M3";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'OwnWordExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('M3Handler')]
    procedure OwnWordExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV M3";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'OwnWordExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('W1Handler')]
    procedure OwnWordExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV W1";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'OwnWordExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('W1Handler')]
    procedure OwnWordExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV W1";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'OwnWordExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('N2Handler')]
    procedure WordLayoutOnlyExtRenderingWord_ReportRun()
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLP PV N2");
        Assert.AreEqual('visible=false enabled=true', Seen, 'WordLayoutOnlyExtRenderingWord_ReportRun');
    end;

    [Test]
    [HandlerFunctions('N2Handler')]
    procedure WordLayoutOnlyExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV N2";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'WordLayoutOnlyExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('N2Handler')]
    procedure WordLayoutOnlyExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV N2";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'WordLayoutOnlyExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('X1Handler')]
    procedure OwnExcelExtRenderingExcel_VarRun()
    var
        Rep: Report "XLP PV X1";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'OwnExcelExtRenderingExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('PvH2Handler')]
    procedure RenderingRdlcExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PS H2";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'RenderingRdlcExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('PvH2Handler')]
    procedure RenderingRdlcExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PS H2";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'RenderingRdlcExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('W2Handler')]
    procedure RenderingWordExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV W2";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingWordExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('W2Handler')]
    procedure RenderingWordExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV W2";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingWordExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('N3Handler')]
    procedure RenderingExcelExtRenderingRdlc_ReportRun()
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLP PV N3");
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingRdlc_ReportRun');
    end;

    [Test]
    [HandlerFunctions('N3Handler')]
    procedure RenderingExcelExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV N3";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('N3Handler')]
    procedure RenderingExcelExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV N3";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('N4Handler')]
    procedure RenderingExcelExtRenderingWord_ReportRun()
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLP PV N4");
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingWord_ReportRun');
    end;

    [Test]
    [HandlerFunctions('N4Handler')]
    procedure RenderingExcelExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV N4";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('N4Handler')]
    procedure RenderingExcelExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV N4";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('X2Handler')]
    procedure RenderingExcelExtRenderingExcel_VarRun()
    var
        Rep: Report "XLP PV X2";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('X2Handler')]
    procedure RenderingExcelExtRenderingExcel_VarRunModal()
    var
        Rep: Report "XLP PV X2";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'RenderingExcelExtRenderingExcel_VarRunModal');
    end;

    [RequestPageHandler]
    procedure N1Handler(var P: TestRequestPage "XLP PV N1")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure N2Handler(var P: TestRequestPage "XLP PV N2")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure N3Handler(var P: TestRequestPage "XLP PV N3")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure N4Handler(var P: TestRequestPage "XLP PV N4")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PvH2Handler(var P: TestRequestPage "XLP PS H2")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    // Part 3, a default layout property without its file, and more than one layout kind.

    [Test]
    [HandlerFunctions('Q03Handler')]
    procedure DefaultRdlcNoFile_ExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV Q03";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q03Handler')]
    procedure DefaultRdlcNoFile_ExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV Q03";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q04Handler')]
    procedure DefaultRdlcNoFile_ExtRenderingExcel_VarRun()
    var
        Rep: Report "XLP PV Q04";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtRenderingExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q04Handler')]
    procedure DefaultRdlcNoFile_ExtRenderingExcel_VarRunModal()
    var
        Rep: Report "XLP PV Q04";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtRenderingExcel_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q07Handler')]
    procedure DefaultWordNoFile_ExtRenderingWord_VarRun()
    var
        Rep: Report "XLP PV Q07";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtRenderingWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q07Handler')]
    procedure DefaultWordNoFile_ExtRenderingWord_VarRunModal()
    var
        Rep: Report "XLP PV Q07";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtRenderingWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q08Handler')]
    procedure DefaultWordNoFile_ExtRenderingExcel_VarRun()
    var
        Rep: Report "XLP PV Q08";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtRenderingExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q08Handler')]
    procedure DefaultWordNoFile_ExtRenderingExcel_VarRunModal()
    var
        Rep: Report "XLP PV Q08";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtRenderingExcel_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q11Handler')]
    procedure DefaultRdlcNoFile_ExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV Q11";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'DefaultRdlcNoFile_ExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q11Handler')]
    procedure DefaultRdlcNoFile_ExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV Q11";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'DefaultRdlcNoFile_ExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q12Handler')]
    procedure DefaultWordNoFile_ExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV Q12";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q12Handler')]
    procedure DefaultWordNoFile_ExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV Q12";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q14Handler')]
    procedure WordLayoutOnly_ExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV Q14";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'WordLayoutOnly_ExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q14Handler')]
    procedure WordLayoutOnly_ExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV Q14";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'WordLayoutOnly_ExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q15Handler')]
    procedure DefaultRdlcWordLayout_ExtRenderingRdlc_VarRun()
    var
        Rep: Report "XLP PV Q15";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'DefaultRdlcWordLayout_ExtRenderingRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q15Handler')]
    procedure DefaultRdlcWordLayout_ExtRenderingRdlc_VarRunModal()
    var
        Rep: Report "XLP PV Q15";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'DefaultRdlcWordLayout_ExtRenderingRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q16Handler')]
    procedure NoLayout_ExtRenderingRdlcAndWord_VarRun()
    var
        Rep: Report "XLP PV Q16";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'NoLayout_ExtRenderingRdlcAndWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q16Handler')]
    procedure NoLayout_ExtRenderingRdlcAndWord_VarRunModal()
    var
        Rep: Report "XLP PV Q16";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'NoLayout_ExtRenderingRdlcAndWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q21Handler')]
    procedure DefaultRdlcNoFile_NoExtension_VarRun()
    var
        Rep: Report "XLP PV Q21";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_NoExtension_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q21Handler')]
    procedure DefaultRdlcNoFile_NoExtension_VarRunModal()
    var
        Rep: Report "XLP PV Q21";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_NoExtension_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q22Handler')]
    procedure DefaultWordNoFile_NoExtension_VarRun()
    var
        Rep: Report "XLP PV Q22";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_NoExtension_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q22Handler')]
    procedure DefaultWordNoFile_NoExtension_VarRunModal()
    var
        Rep: Report "XLP PV Q22";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_NoExtension_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q37Handler')]
    procedure DefaultRdlcNoFile_ExtPropertyRdlc_VarRun()
    var
        Rep: Report "XLP PV Q37";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=true enabled=true', Seen, 'DefaultRdlcNoFile_ExtPropertyRdlc_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q37Handler')]
    procedure DefaultRdlcNoFile_ExtPropertyRdlc_VarRunModal()
    var
        Rep: Report "XLP PV Q37";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=true enabled=true', Seen, 'DefaultRdlcNoFile_ExtPropertyRdlc_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q38Handler')]
    procedure DefaultRdlcNoFile_ExtPropertyWord_VarRun()
    var
        Rep: Report "XLP PV Q38";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtPropertyWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q38Handler')]
    procedure DefaultRdlcNoFile_ExtPropertyWord_VarRunModal()
    var
        Rep: Report "XLP PV Q38";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtPropertyWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q39Handler')]
    procedure DefaultRdlcNoFile_ExtPropertyExcel_VarRun()
    var
        Rep: Report "XLP PV Q39";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtPropertyExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q39Handler')]
    procedure DefaultRdlcNoFile_ExtPropertyExcel_VarRunModal()
    var
        Rep: Report "XLP PV Q39";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultRdlcNoFile_ExtPropertyExcel_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q43Handler')]
    procedure DefaultWordNoFile_ExtPropertyWord_VarRun()
    var
        Rep: Report "XLP PV Q43";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtPropertyWord_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q43Handler')]
    procedure DefaultWordNoFile_ExtPropertyWord_VarRunModal()
    var
        Rep: Report "XLP PV Q43";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtPropertyWord_VarRunModal');
    end;

    [Test]
    [HandlerFunctions('Q44Handler')]
    procedure DefaultWordNoFile_ExtPropertyExcel_VarRun()
    var
        Rep: Report "XLP PV Q44";
    begin
        Seen := '';
        Commit();
        Rep.Run();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtPropertyExcel_VarRun');
    end;

    [Test]
    [HandlerFunctions('Q44Handler')]
    procedure DefaultWordNoFile_ExtPropertyExcel_VarRunModal()
    var
        Rep: Report "XLP PV Q44";
    begin
        Seen := '';
        Commit();
        Rep.RunModal();
        Assert.AreEqual('visible=false enabled=true', Seen, 'DefaultWordNoFile_ExtPropertyExcel_VarRunModal');
    end;

    [RequestPageHandler]
    procedure Q03Handler(var P: TestRequestPage "XLP PV Q03")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q04Handler(var P: TestRequestPage "XLP PV Q04")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q07Handler(var P: TestRequestPage "XLP PV Q07")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q08Handler(var P: TestRequestPage "XLP PV Q08")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q11Handler(var P: TestRequestPage "XLP PV Q11")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q12Handler(var P: TestRequestPage "XLP PV Q12")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q14Handler(var P: TestRequestPage "XLP PV Q14")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q15Handler(var P: TestRequestPage "XLP PV Q15")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q16Handler(var P: TestRequestPage "XLP PV Q16")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q21Handler(var P: TestRequestPage "XLP PV Q21")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q22Handler(var P: TestRequestPage "XLP PV Q22")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q37Handler(var P: TestRequestPage "XLP PV Q37")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q38Handler(var P: TestRequestPage "XLP PV Q38")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q39Handler(var P: TestRequestPage "XLP PV Q39")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q43Handler(var P: TestRequestPage "XLP PV Q43")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure Q44Handler(var P: TestRequestPage "XLP PV Q44")
    begin
        Seen := PreviewState(P.Preview().Visible(), P.Preview().Enabled());
        P.Cancel().Invoke();
    end;
}

report 97613 "XLP PV N1"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/layouts-saveas/xlpv/c1.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97611 "XLP PV x N1" extends "XLP PV N1"
{
    rendering { layout(ExtN1) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97614 "XLP PV N2"
{
    WordLayout = './reports/layouts-saveas/xlpv/c2.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97612 "XLP PV x N2" extends "XLP PV N2"
{
    rendering { layout(ExtN2) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97615 "XLP PV N3"
{
    DefaultRenderingLayout = OwnN3;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(OwnN3) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/c6.xlsx'; } }
    var Opt: Integer;
}

reportextension 97613 "XLP PV x N3" extends "XLP PV N3"
{
    rendering { layout(ExtN3) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97616 "XLP PV N4"
{
    DefaultRenderingLayout = OwnN4;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(OwnN4) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/c6.xlsx'; } }
    var Opt: Integer;
}

reportextension 97614 "XLP PV x N4" extends "XLP PV N4"
{
    rendering { layout(ExtN4) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

// Part 3, a default layout property without its file, and more than one layout kind. Q numbers are the probe's cell numbers.

report 97617 "XLP PV Q03"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97615 "XLP PV x Q03" extends "XLP PV Q03"
{
    rendering { layout(ExtQ03) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97618 "XLP PV Q04"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97616 "XLP PV x Q04" extends "XLP PV Q04"
{
    rendering { layout(ExtQ04) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/a6.xlsx'; } }
}

report 97619 "XLP PV Q07"
{
    DefaultLayout = Word;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97617 "XLP PV x Q07" extends "XLP PV Q07"
{
    rendering { layout(ExtQ07) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97620 "XLP PV Q08"
{
    DefaultLayout = Word;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97618 "XLP PV x Q08" extends "XLP PV Q08"
{
    rendering { layout(ExtQ08) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/a6.xlsx'; } }
}

report 97621 "XLP PV Q11"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97619 "XLP PV x Q11" extends "XLP PV Q11"
{
    rendering { layout(ExtQ11) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97622 "XLP PV Q12"
{
    DefaultLayout = Word;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97620 "XLP PV x Q12" extends "XLP PV Q12"
{
    rendering { layout(ExtQ12) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97623 "XLP PV Q14"
{
    WordLayout = './reports/layouts-saveas/xlpv/c2.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97621 "XLP PV x Q14" extends "XLP PV Q14"
{
    rendering { layout(ExtQ14) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97624 "XLP PV Q15"
{
    DefaultLayout = RDLC;
    WordLayout = './reports/layouts-saveas/xlpv/c2.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97622 "XLP PV x Q15" extends "XLP PV Q15"
{
    rendering { layout(ExtQ15) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97625 "XLP PV Q16"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97623 "XLP PV x Q16" extends "XLP PV Q16"
{
    rendering
    {
        layout(ExtQ16R) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; }
        layout(ExtQ16W) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; }
    }
}

report 97626 "XLP PV Q21"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

report 97627 "XLP PV Q22"
{
    DefaultLayout = Word;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

report 97628 "XLP PV Q37"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97624 "XLP PV x Q37" extends "XLP PV Q37"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/a1.rdlc';
}

report 97629 "XLP PV Q38"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97625 "XLP PV x Q38" extends "XLP PV Q38"
{
    WordLayout = './reports/layouts-saveas/xlpv/a5.docx';
}

report 97630 "XLP PV Q39"
{
    DefaultLayout = RDLC;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97626 "XLP PV x Q39" extends "XLP PV Q39"
{
    ExcelLayout = './reports/layouts-saveas/xlpv/a6.xlsx';
}

report 97631 "XLP PV Q43"
{
    DefaultLayout = Word;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97627 "XLP PV x Q43" extends "XLP PV Q43"
{
    WordLayout = './reports/layouts-saveas/xlpv/a5.docx';
}

report 97632 "XLP PV Q44"
{
    DefaultLayout = Word;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}

reportextension 97628 "XLP PV x Q44" extends "XLP PV Q44"
{
    ExcelLayout = './reports/layouts-saveas/xlpv/a6.xlsx';
}

// Part 2: F = no request page, T = request page; A = no OnInitReport and request page, B = no OnInitReport and none.

codeunit 98356 "XLP XD Log"
{
    SingleInstance = true;

    var
        Items: Text;

    procedure A(Item: Text)
    begin
        if Items <> '' then
            Items += ',';
        Items += Item;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Items;
        Items := '';
        exit(Result);
    end;
}

report 98389 "XLP XD F0"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f0.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}

report 98390 "XLP XD F1"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f1.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}
reportextension 98386 "XLP XD x F1" extends "XLP XD F1"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/f1.rdlc';
}
reportextension 98389 "XLP XD y F1" extends "XLP XD F1"
{
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}

report 98391 "XLP XD F2"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f2.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}
reportextension 98390 "XLP XD x F2" extends "XLP XD F2"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/f2.rdlc';
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}

report 98392 "XLP XD F3"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f3.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}
reportextension 98391 "XLP XD x F3" extends "XLP XD F3"
{
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}
reportextension 98392 "XLP XD y F3" extends "XLP XD F3"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/f3.rdlc';
}

report 98393 "XLP XD F4"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f4.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}
reportextension 98393 "XLP XD x F4" extends "XLP XD F4"
{
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}

report 98394 "XLP XD T0"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t0.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}

report 98395 "XLP XD T1"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t1.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}
reportextension 98394 "XLP XD x T1" extends "XLP XD T1"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/t1.rdlc';
}
reportextension 98395 "XLP XD y T1" extends "XLP XD T1"
{
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}

report 98396 "XLP XD T2"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t2.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}
reportextension 98396 "XLP XD x T2" extends "XLP XD T2"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/t2.rdlc';
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}

report 98397 "XLP XD T3"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t3.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}
reportextension 98397 "XLP XD x T3" extends "XLP XD T3"
{
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}
reportextension 98398 "XLP XD y T3" extends "XLP XD T3"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/t3.rdlc';
}

report 98398 "XLP XD T4"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t4.xlsx'; } }
    trigger OnInitReport() begin L.A('Init'); end;
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}
reportextension 98399 "XLP XD x T4" extends "XLP XD T4"
{
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP XD Log";
}

codeunit 98355 "XLP Excel Default Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        L: Codeunit "XLP XD Log";
        Size: Integer;
        UsePreview: Boolean;
        CloseBy: Integer;

    [TryFunction]
    local procedure Go(Id: Integer; Route: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Size := 0;
        UsePreview := Route >= 7;
        case Route of
            1, 7:
                Report.Run(Id);
            2, 8:
                RunVariable(Id);
            3:
                Report.Execute(Id, '');
            4, 5, 6:
                begin
                    TempBlob.CreateOutStream(OutS);
                    case Route of
                        4:
                            Report.SaveAs(Id, '', ReportFormat::Xml, OutS);
                        5:
                            Report.SaveAs(Id, '', ReportFormat::Excel, OutS);
                        6:
                            Report.SaveAs(Id, '', ReportFormat::Pdf, OutS);
                    end;
                    Size := TempBlob.Length();
                end;
        end;
    end;

    local procedure RunVariable(Id: Integer)
    var
        F0: Report "XLP XD F0";
        F1: Report "XLP XD F1";
        F2: Report "XLP XD F2";
        F3: Report "XLP XD F3";
        F4: Report "XLP XD F4";
        T0: Report "XLP XD T0";
        T1: Report "XLP XD T1";
        T2: Report "XLP XD T2";
        T3: Report "XLP XD T3";
        T4: Report "XLP XD T4";
    begin
        case Id of
            Report::"XLP XD F0":
                F0.Run();
            Report::"XLP XD F1":
                F1.Run();
            Report::"XLP XD F2":
                F2.Run();
            Report::"XLP XD F3":
                F3.Run();
            Report::"XLP XD F4":
                F4.Run();
            Report::"XLP XD T0":
                T0.Run();
            Report::"XLP XD T1":
                T1.Run();
            Report::"XLP XD T2":
                T2.Run();
            Report::"XLP XD T3":
                T3.Run();
            Report::"XLP XD T4":
                T4.Run();
        end;
    end;

    local procedure ErrorName(): Text
    begin
        if (GetLastErrorCode() = 'ReportUnsupportedOperation') and
           (GetLastErrorText() = 'The current report operation is not supported for Excel Layout reports.')
        then
            exit('RUO');
        if (GetLastErrorCode() = 'ReportUnsupportedFormat') and
           (GetLastErrorText() = 'The Pdf output format is not supported by the current report layout format.')
        then
            exit('RUF');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    local procedure Signature(Id: Integer; LastRoute: Integer): Text
    var
        Route: Integer;
        Result: Text;
    begin
        Commit();
        for Route := 1 to LastRoute do begin
            if L.Take() <> '' then;
            ClearLastError();
            Result += Format(Route) + ':';
            if Go(Id, Route) then
                Result += 'ok,' + Format(Size > 0, 0, 9)
            else
                Result += ErrorName();
            Result += ' ' + L.Take() + '; ';
        end;
        exit(Result);
    end;

    [Test]
    procedure NoRequestPage_NoExtension()
    begin
        Assert.AreEqual(
          '1:RUO Init; 2:RUO Init; 3:RUO Init; 4:ok,true Init,Pre,Row,Row,Post; 5:ok,true Init,Pre,Row,Row,Post; 6:RUF Init; ',
          Signature(Report::"XLP XD F0", 6), 'F0');
    end;

    [Test]
    procedure NoRequestPage_ExtRdlcThenExtTrigger()
    begin
        Assert.AreEqual(
          '1:RUO Init; 2:RUO Init; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; ',
          Signature(Report::"XLP XD F1", 6), 'F1');
    end;

    [Test]
    procedure NoRequestPage_ExtRdlcAndTriggerInOne()
    begin
        Assert.AreEqual(
          '1:RUO Init; 2:RUO Init; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; ',
          Signature(Report::"XLP XD F2", 6), 'F2');
    end;

    [Test]
    procedure NoRequestPage_ExtTriggerThenExtRdlc()
    begin
        Assert.AreEqual(
          '1:RUO Init; 2:RUO Init; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; ',
          Signature(Report::"XLP XD F3", 6), 'F3');
    end;

    [Test]
    procedure NoRequestPage_ExtTriggerOnly()
    begin
        Assert.AreEqual(
          '1:RUO Init; 2:RUO Init; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; ',
          Signature(Report::"XLP XD F4", 6), 'F4');
    end;

    [Test]
    [HandlerFunctions('T0Handler')]
    procedure RequestPage_NoExtension()
    begin
        Assert.AreEqual(
          '1:RUO Init,Pagefalse; 2:RUO Init,Pagefalse; 3:RUO Init; 4:ok,true Init,Pre,Row,Row,Post; 5:ok,true Init,Pre,Row,Row,Post; 6:RUF Init; 7:RUO Init,Pagefalse; 8:RUO Init,Pagefalse; ',
          Signature(Report::"XLP XD T0", 8), 'T0');
    end;

    [Test]
    [HandlerFunctions('T1Handler')]
    procedure RequestPage_ExtRdlcThenExtTrigger()
    begin
        Assert.AreEqual(
          '1:RUO Init,Pagefalse; 2:RUO Init,Pagefalse; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; 7:RUO Init,Pagefalse; 8:RUO Init,Pagefalse; ',
          Signature(Report::"XLP XD T1", 8), 'T1');
    end;

    [Test]
    [HandlerFunctions('T2Handler')]
    procedure RequestPage_ExtRdlcAndTriggerInOne()
    begin
        Assert.AreEqual(
          '1:RUO Init,Pagefalse; 2:RUO Init,Pagefalse; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; 7:RUO Init,Pagefalse; 8:RUO Init,Pagefalse; ',
          Signature(Report::"XLP XD T2", 8), 'T2');
    end;

    [Test]
    [HandlerFunctions('T3Handler')]
    procedure RequestPage_ExtTriggerThenExtRdlc()
    begin
        Assert.AreEqual(
          '1:RUO Init,Pagefalse; 2:RUO Init,Pagefalse; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; 7:RUO Init,Pagefalse; 8:RUO Init,Pagefalse; ',
          Signature(Report::"XLP XD T3", 8), 'T3');
    end;

    [Test]
    [HandlerFunctions('T4Handler')]
    procedure RequestPage_ExtTriggerOnly()
    begin
        Assert.AreEqual(
          '1:RUO Init,Pagefalse; 2:RUO Init,Pagefalse; 3:RUO Init; 4:ok,true Init,Pre,XPre,Row,Row,Post; 5:ok,true Init,Pre,XPre,Row,Row,Post; 6:RUF Init; 7:RUO Init,Pagefalse; 8:RUO Init,Pagefalse; ',
          Signature(Report::"XLP XD T4", 8), 'T4');
    end;

    [RequestPageHandler]
    procedure T0Handler(var P: TestRequestPage "XLP XD T0")
    begin
        L.A('Page' + Format(P.Preview().Visible(), 0, 9));
        if UsePreview then
            P.Preview().Invoke()
        else
            P.Print().Invoke();
    end;

    [RequestPageHandler]
    procedure T1Handler(var P: TestRequestPage "XLP XD T1")
    begin
        L.A('Page' + Format(P.Preview().Visible(), 0, 9));
        if UsePreview then
            P.Preview().Invoke()
        else
            P.Print().Invoke();
    end;

    [RequestPageHandler]
    procedure T2Handler(var P: TestRequestPage "XLP XD T2")
    begin
        L.A('Page' + Format(P.Preview().Visible(), 0, 9));
        if UsePreview then
            P.Preview().Invoke()
        else
            P.Print().Invoke();
    end;

    [RequestPageHandler]
    procedure T3Handler(var P: TestRequestPage "XLP XD T3")
    begin
        L.A('Page' + Format(P.Preview().Visible(), 0, 9));
        if UsePreview then
            P.Preview().Invoke()
        else
            P.Print().Invoke();
    end;

    [RequestPageHandler]
    procedure T4Handler(var P: TestRequestPage "XLP XD T4")
    begin
        L.A('Page' + Format(P.Preview().Visible(), 0, 9));
        if UsePreview then
            P.Preview().Invoke()
        else
            P.Print().Invoke();
    end;

    // Part 4: how the request page is closed, per way of running: 1 Report.Run, 2 Report.RunModal, 3 variable Run,
    // 4 variable RunModal. There is no OK action; Cancel and a handler that just returns end the run without an error.
    [TryFunction]
    local procedure Open(Id: Integer; Opener: Integer)
    begin
        case Opener of
            1:
                Report.Run(Id);
            2:
                Report.RunModal(Id);
            3:
                OpenVariable(Id, false);
            4:
                OpenVariable(Id, true);
        end;
    end;

    local procedure OpenVariable(Id: Integer; Modal: Boolean)
    var
        A00: Report "XLP XD A00";
        T0: Report "XLP XD T0";
        A10: Report "XLP XD A10";
        T2: Report "XLP XD T2";
        B00: Report "XLP XD B00";
        F0: Report "XLP XD F0";
        B10: Report "XLP XD B10";
        F2: Report "XLP XD F2";
    begin
        case Id of
            Report::"XLP XD A00":
                if Modal then A00.RunModal() else A00.Run();
            Report::"XLP XD T0":
                if Modal then T0.RunModal() else T0.Run();
            Report::"XLP XD A10":
                if Modal then A10.RunModal() else A10.Run();
            Report::"XLP XD T2":
                if Modal then T2.RunModal() else T2.Run();
            Report::"XLP XD B00":
                if Modal then B00.RunModal() else B00.Run();
            Report::"XLP XD F0":
                if Modal then F0.RunModal() else F0.Run();
            Report::"XLP XD B10":
                if Modal then B10.RunModal() else B10.Run();
            Report::"XLP XD F2":
                if Modal then F2.RunModal() else F2.Run();
        end;
    end;

    local procedure Outcome(Id: Integer; Opener: Integer): Text
    begin
        Commit();
        if L.Take() <> '' then;
        ClearLastError();
        if Open(Id, Opener) then
            exit('ok ' + L.Take());
        if (GetLastErrorCode() = 'TestActionNotFound') and
           (GetLastErrorText() = 'The built-in action = OK is not found on the page.')
        then
            exit('NOK ' + L.Take());
        exit(ErrorName() + ' ' + L.Take());
    end;

    local procedure AssertCloses(Id: Integer; Log: Text)
    var
        Opener: Integer;
        Result: Text;
    begin
        for Opener := 1 to 4 do begin
            Result := '';
            for CloseBy := 1 to 5 do
                Result += Format(CloseBy) + ':' + Outcome(Id, Opener) + '; ';
            Assert.AreEqual(
              '1:NOK ' + Log + '; 2:ok ' + Log + '; 3:RUO ' + Log + '; 4:RUO ' + Log + '; 5:ok ' + Log + '; ', Result,
              'opener ' + Format(Opener));
        end;
    end;

    local procedure AssertNoRequestPage(Id: Integer; Log: Text)
    var
        Opener: Integer;
    begin
        for Opener := 1 to 4 do
            Assert.AreEqual('RUO ' + Log, Outcome(Id, Opener), 'opener ' + Format(Opener));
    end;

    [Test]
    [HandlerFunctions('A00Close')]
    procedure Closes_NoExtension()
    begin
        AssertCloses(Report::"XLP XD A00", 'Page');
    end;

    [Test]
    [HandlerFunctions('T0Close')]
    procedure Closes_NoExtensionWithOnInitReport()
    begin
        AssertCloses(Report::"XLP XD T0", 'Init,Page');
    end;

    [Test]
    [HandlerFunctions('A10Close')]
    procedure Closes_ExtRdlcAndTrigger()
    begin
        AssertCloses(Report::"XLP XD A10", 'Page');
    end;

    [Test]
    [HandlerFunctions('T2Close')]
    procedure Closes_ExtRdlcAndTriggerWithOnInitReport()
    begin
        AssertCloses(Report::"XLP XD T2", 'Init,Page');
    end;

    [Test]
    procedure NoRequestPageEveryOpener_NoExtension()
    begin
        AssertNoRequestPage(Report::"XLP XD B00", '');
    end;

    [Test]
    procedure NoRequestPageEveryOpener_NoExtensionWithOnInitReport()
    begin
        AssertNoRequestPage(Report::"XLP XD F0", 'Init');
    end;

    [Test]
    procedure NoRequestPageEveryOpener_ExtRdlcAndTrigger()
    begin
        AssertNoRequestPage(Report::"XLP XD B10", '');
    end;

    [Test]
    procedure NoRequestPageEveryOpener_ExtRdlcAndTriggerWithOnInitReport()
    begin
        AssertNoRequestPage(Report::"XLP XD F2", 'Init');
    end;

    [RequestPageHandler]
    procedure A00Close(var P: TestRequestPage "XLP XD A00")
    begin
        L.A('Page');
        case CloseBy of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Preview().Invoke();
            4:
                P.Print().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure T0Close(var P: TestRequestPage "XLP XD T0")
    begin
        L.A('Page');
        case CloseBy of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Preview().Invoke();
            4:
                P.Print().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure A10Close(var P: TestRequestPage "XLP XD A10")
    begin
        L.A('Page');
        case CloseBy of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Preview().Invoke();
            4:
                P.Print().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure T2Close(var P: TestRequestPage "XLP XD T2")
    begin
        L.A('Page');
        case CloseBy of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Preview().Invoke();
            4:
                P.Print().Invoke();
        end;
    end;
}

// Part 3 reports: an extension adds a rendering layout and no layout property.
report 97604 "XLP PV W0"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97602 "XLP PV x W0" extends "XLP PV W0"
{
    rendering { layout(ExtW0) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97605 "XLP PV W1"
{
    DefaultLayout = Word;
    WordLayout = './reports/layouts-saveas/xlpv/c2.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97603 "XLP PV x W1" extends "XLP PV W1"
{
    rendering { layout(ExtW1) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97606 "XLP PV W2"
{
    DefaultRenderingLayout = OwnW2;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(OwnW2) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/c2.docx'; } }
    var Opt: Integer;
}
reportextension 97604 "XLP PV x W2" extends "XLP PV W2"
{
    rendering { layout(ExtW2) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97607 "XLP PV X1"
{
    DefaultLayout = Excel;
    ExcelLayout = './reports/layouts-saveas/xlpv/c6.xlsx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97605 "XLP PV x X1" extends "XLP PV X1"
{
    rendering { layout(ExtX1) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/a6.xlsx'; } }
}

report 97608 "XLP PV X2"
{
    DefaultRenderingLayout = OwnX2;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(OwnX2) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/c6.xlsx'; } }
    var Opt: Integer;
}
reportextension 97606 "XLP PV x X2" extends "XLP PV X2"
{
    rendering { layout(ExtX2) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/a6.xlsx'; } }
}

report 97609 "XLP PV R0"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97607 "XLP PV x R0" extends "XLP PV R0"
{
    rendering { layout(ExtR0) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

report 97610 "XLP PV M1"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/layouts-saveas/xlpv/c1.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97608 "XLP PV x M1" extends "XLP PV M1"
{
    rendering { layout(ExtM1) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpv/a5.docx'; } }
}

report 97611 "XLP PV M2"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/layouts-saveas/xlpv/c1.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97609 "XLP PV x M2" extends "XLP PV M2"
{
    rendering { layout(ExtM2) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/a6.xlsx'; } }
}

report 97612 "XLP PV M3"
{
    DefaultLayout = Word;
    WordLayout = './reports/layouts-saveas/xlpv/c2.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    var Opt: Integer;
}
reportextension 97610 "XLP PV x M3" extends "XLP PV M3"
{
    rendering { layout(ExtM3) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpv/a1.rdlc'; } }
}

// Part 4 reports: an Excel rendering default without OnInitReport (A00, A10 with a request page; B00, B10 without).
report 97600 "XLP XD A00"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t0.xlsx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}

report 97601 "XLP XD A10"
{
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/t2.xlsx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log"; Opt: Integer;
}
reportextension 97600 "XLP XD x A10" extends "XLP XD A10"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/t2.rdlc';
    trigger OnPreReport() begin XL.A('XPre'); end;
    var XL: Codeunit "XLP XD Log";
}

report 97602 "XLP XD B00"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f0.xlsx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}

report 97603 "XLP XD B10"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlpv/f2.xlsx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP XD Log";
}
reportextension 97601 "XLP XD x B10" extends "XLP XD B10"
{
    RDLCLayout = './reports/layouts-saveas/xlpv/f2.rdlc';
    trigger OnPreReport() begin XL.A('XPre'); end;
    var XL: Codeunit "XLP XD Log";
}
