// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunits 98354-98356, reports 98372, 98373 and 98377-98398 and their extensions below; layout files in ./xlpv.
// Probe: measured with a standalone app on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Facts, part 1: the built-in actions of a request page. Preview is visible exactly when the default layout is an RDLC layout, the
// report's own or an extension's. Extension triggers and the number of extensions make no difference.
// Facts, part 2: a report whose default layout is an Excel rendering layout. Report extensions change nothing but their own trigger
// in the log. Signature per route (1 Report.Run, 2 report variable Run, 3 Execute, 4 SaveAs Xml, 5 SaveAs Excel, 6 SaveAs Pdf,
// 7 and 8 are routes 1 and 2 with Preview instead of Print on the request page): ok and whether the stream has data, or the
// error (RUO = ReportUnsupportedOperation, RUF = ReportUnsupportedFormat, each with its text), then the trigger log.
// local object: the report and report extension definitions are under test.
// Not measured: two layout kinds at once (an extension's RDLC with an extension's Word layout, an own Word layout with an
// extension's RDLC layout, own RDLC and Word layouts with DefaultLayout = Word); extensions from two apps.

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
}

// Part 2: F = no request page, T = request page.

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
}
