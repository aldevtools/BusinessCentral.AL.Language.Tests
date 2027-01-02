// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunit 60703, reportextensions 88520-88555 and 99700-99736 and reports 99700-99706 (below), reports 88521-88556
// and 88557-88559, 88565, 88567-88599 and 99189 of XApp A (XlpxXaObjects.al), layout files in ./xlpvx.
// Facts: a layout property of a reportextension in another app than the report. Preview is visible with RDLCLayout from the other app
// on a report with no layout declaration, DefaultLayout = RDLC or a WordLayout or ExcelLayout without DefaultLayout; WordLayout and
// ExcelLayout from the other app do not show it there. A report with its own RDLC layout shows Preview with any of the three. A Word
// or Excel default layout hides it. Preview is enabled even when hidden. Each test asserts Report.Run, Report.RunModal and a report
// variable's Run and RunModal, per extension property in the order RDLCLayout, WordLayout, ExcelLayout.
// With two layout properties of its own (reports H) a report starts with a variable's RunModal and Report.Run, the two starts
// measured: RDLCLayout with WordLayout or ExcelLayout shows Preview unless the default layout is Word or Excel; WordLayout with
// ExcelLayout shows it only with RDLCLayout from the other app and no or an RDLC default layout.
// Reports C (no extension) are the controls. Reports E: DefaultLayout = Excel with ExcelLayout, report and reportextension in this
// app or no reportextension; Preview is hidden in all of them.
// Probe: measured with two standalone apps on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Not measured here: the Run and Report.RunModal starts of reports H; DefaultLayout = Excel with RDLCLayout and WordLayout (does
// not compile).
// local object: the report extension definitions are under test.

reportextension 88520 "XLPX x B01" extends "XLPX B01" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88521 "XLPX x B02" extends "XLPX B02" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88522 "XLPX x B03" extends "XLPX B03" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88523 "XLPX x B04" extends "XLPX B04" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88524 "XLPX x B05" extends "XLPX B05" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88525 "XLPX x B06" extends "XLPX B06" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88526 "XLPX x B07" extends "XLPX B07" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88527 "XLPX x B08" extends "XLPX B08" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88528 "XLPX x B09" extends "XLPX B09" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88529 "XLPX x B10" extends "XLPX B10" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88530 "XLPX x B11" extends "XLPX B11" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88531 "XLPX x B12" extends "XLPX B12" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88532 "XLPX x B13" extends "XLPX B13" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88533 "XLPX x B14" extends "XLPX B14" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88534 "XLPX x B15" extends "XLPX B15" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88535 "XLPX x B16" extends "XLPX B16" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88536 "XLPX x B17" extends "XLPX B17" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88537 "XLPX x B18" extends "XLPX B18" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88538 "XLPX x B19" extends "XLPX B19" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88539 "XLPX x B20" extends "XLPX B20" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88540 "XLPX x B21" extends "XLPX B21" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88541 "XLPX x F02" extends "XLPX F02" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88542 "XLPX x F03" extends "XLPX F03" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88543 "XLPX x F04" extends "XLPX F04" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88544 "XLPX x F06" extends "XLPX F06" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88545 "XLPX x F07" extends "XLPX F07" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88546 "XLPX x F08" extends "XLPX F08" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88547 "XLPX x F10" extends "XLPX F10" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88548 "XLPX x F11" extends "XLPX F11" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88549 "XLPX x F12" extends "XLPX F12" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88550 "XLPX x G02" extends "XLPX G02" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88551 "XLPX x G03" extends "XLPX G03" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88552 "XLPX x G04" extends "XLPX G04" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 88553 "XLPX x G06" extends "XLPX G06" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 88554 "XLPX x G07" extends "XLPX G07" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 88555 "XLPX x G08" extends "XLPX G08" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99700 "XLPX x H01" extends "XLPX H01" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99701 "XLPX x H02" extends "XLPX H02" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99702 "XLPX x H03" extends "XLPX H03" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99703 "XLPX x H04" extends "XLPX H04" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99704 "XLPX x H05" extends "XLPX H05" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99705 "XLPX x H06" extends "XLPX H06" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99706 "XLPX x H07" extends "XLPX H07" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99707 "XLPX x H08" extends "XLPX H08" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99708 "XLPX x H09" extends "XLPX H09" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99709 "XLPX x H13" extends "XLPX H13" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99710 "XLPX x H14" extends "XLPX H14" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99711 "XLPX x H15" extends "XLPX H15" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99712 "XLPX x H16" extends "XLPX H16" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99713 "XLPX x H17" extends "XLPX H17" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99714 "XLPX x H18" extends "XLPX H18" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99715 "XLPX x H19" extends "XLPX H19" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99716 "XLPX x H20" extends "XLPX H20" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99717 "XLPX x H21" extends "XLPX H21" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99718 "XLPX x H22" extends "XLPX H22" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99719 "XLPX x H23" extends "XLPX H23" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99720 "XLPX x H24" extends "XLPX H24" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99721 "XLPX x H25" extends "XLPX H25" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99722 "XLPX x H26" extends "XLPX H26" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99723 "XLPX x H27" extends "XLPX H27" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99724 "XLPX x H28" extends "XLPX H28" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99725 "XLPX x H29" extends "XLPX H29" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99726 "XLPX x H30" extends "XLPX H30" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99727 "XLPX x H31" extends "XLPX H31" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99728 "XLPX x H32" extends "XLPX H32" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99729 "XLPX x H33" extends "XLPX H33" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }
reportextension 99730 "XLPX x H34" extends "XLPX H34" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99731 "XLPX x H35" extends "XLPX H35" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }
reportextension 99732 "XLPX x H36" extends "XLPX H36" { ExcelLayout = './reports/layouts-saveas/xlpvx/e.xlsx'; }

// DefaultLayout = Excel with ExcelLayout, everything in this app.
report 99700 "XLPX E01" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 99701 "XLPX E02" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; RDLCLayout = './reports/layouts-saveas/xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 99702 "XLPX E03" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 99703 "XLPX E04" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 99704 "XLPX E05" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; WordLayout = './reports/layouts-saveas/xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 99705 "XLPX E06" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 99706 "XLPX E07" { DefaultLayout = Excel; ExcelLayout = './reports/layouts-saveas/xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
reportextension 99733 "XLPX x E01" extends "XLPX E01" { rendering { layout(XlpxE01) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlpvx/e.rdlc'; } } }
reportextension 99734 "XLPX x E03" extends "XLPX E03" { RDLCLayout = './reports/layouts-saveas/xlpvx/e.rdlc'; }
reportextension 99735 "XLPX x E04" extends "XLPX E04" { rendering { layout(XlpxE04) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpvx/e.docx'; } } }
reportextension 99736 "XLPX x E06" extends "XLPX E06" { WordLayout = './reports/layouts-saveas/xlpvx/e.docx'; }

codeunit 60703 "XLPX Preview Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Text;

    local procedure Note(Visible: Boolean; Enabled: Boolean)
    begin
        Seen += 'visible=' + Format(Visible, 0, 9) + ' enabled=' + Format(Enabled, 0, 9) + ';';
    end;

    // The four ways of starting one report, all with the same state.
    local procedure Four(Visible: Boolean) Expected: Text
    var
        i: Integer;
    begin
        for i := 1 to 4 do
            Expected += 'visible=' + Format(Visible, 0, 9) + ' enabled=' + Format(true, 0, 9) + ';';
    end;

    // A variable's RunModal and Report.Run of one report, both with the same state.
    local procedure Two(Visible: Boolean) Expected: Text
    var
        i: Integer;
    begin
        for i := 1 to 2 do
            Expected += 'visible=' + Format(Visible, 0, 9) + ' enabled=' + Format(true, 0, 9) + ';';
    end;

    [Test]
    [HandlerFunctions('H01,H02,H03')]
    procedure OwnRdlcOwnWord_OtherAppLayoutProperty()
    var
        A: Report "XLPX H01";
        B: Report "XLPX H02";
        C: Report "XLPX H03";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H01");
        B.RunModal(); Report.Run(Report::"XLPX H02");
        C.RunModal(); Report.Run(Report::"XLPX H03");
        Assert.AreEqual(Two(true) + Two(true) + Two(true), Seen, 'OwnRdlcOwnWord');
    end;

    [Test]
    [HandlerFunctions('H04,H05,H06')]
    procedure DefaultRdlcOwnRdlcOwnWord_OtherAppLayoutProperty()
    var
        A: Report "XLPX H04";
        B: Report "XLPX H05";
        C: Report "XLPX H06";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H04");
        B.RunModal(); Report.Run(Report::"XLPX H05");
        C.RunModal(); Report.Run(Report::"XLPX H06");
        Assert.AreEqual(Two(true) + Two(true) + Two(true), Seen, 'DefaultRdlcOwnRdlcOwnWord');
    end;

    [Test]
    [HandlerFunctions('H07,H08,H09')]
    procedure DefaultWordOwnRdlcOwnWord_OtherAppLayoutProperty()
    var
        A: Report "XLPX H07";
        B: Report "XLPX H08";
        C: Report "XLPX H09";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H07");
        B.RunModal(); Report.Run(Report::"XLPX H08");
        C.RunModal(); Report.Run(Report::"XLPX H09");
        Assert.AreEqual(Two(false) + Two(false) + Two(false), Seen, 'DefaultWordOwnRdlcOwnWord');
    end;

    [Test]
    [HandlerFunctions('H13,H14,H15')]
    procedure OwnRdlcOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H13";
        B: Report "XLPX H14";
        C: Report "XLPX H15";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H13");
        B.RunModal(); Report.Run(Report::"XLPX H14");
        C.RunModal(); Report.Run(Report::"XLPX H15");
        Assert.AreEqual(Two(true) + Two(true) + Two(true), Seen, 'OwnRdlcOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H16,H17,H18')]
    procedure DefaultRdlcOwnRdlcOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H16";
        B: Report "XLPX H17";
        C: Report "XLPX H18";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H16");
        B.RunModal(); Report.Run(Report::"XLPX H17");
        C.RunModal(); Report.Run(Report::"XLPX H18");
        Assert.AreEqual(Two(true) + Two(true) + Two(true), Seen, 'DefaultRdlcOwnRdlcOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H19,H20,H21')]
    procedure DefaultWordOwnRdlcOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H19";
        B: Report "XLPX H20";
        C: Report "XLPX H21";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H19");
        B.RunModal(); Report.Run(Report::"XLPX H20");
        C.RunModal(); Report.Run(Report::"XLPX H21");
        Assert.AreEqual(Two(false) + Two(false) + Two(false), Seen, 'DefaultWordOwnRdlcOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H22,H23,H24')]
    procedure DefaultExcelOwnRdlcOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H22";
        B: Report "XLPX H23";
        C: Report "XLPX H24";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H22");
        B.RunModal(); Report.Run(Report::"XLPX H23");
        C.RunModal(); Report.Run(Report::"XLPX H24");
        Assert.AreEqual(Two(false) + Two(false) + Two(false), Seen, 'DefaultExcelOwnRdlcOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H25,H26,H27')]
    procedure OwnWordOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H25";
        B: Report "XLPX H26";
        C: Report "XLPX H27";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H25");
        B.RunModal(); Report.Run(Report::"XLPX H26");
        C.RunModal(); Report.Run(Report::"XLPX H27");
        Assert.AreEqual(Two(true) + Two(false) + Two(false), Seen, 'OwnWordOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H28,H29,H30')]
    procedure DefaultRdlcOwnWordOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H28";
        B: Report "XLPX H29";
        C: Report "XLPX H30";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H28");
        B.RunModal(); Report.Run(Report::"XLPX H29");
        C.RunModal(); Report.Run(Report::"XLPX H30");
        Assert.AreEqual(Two(true) + Two(false) + Two(false), Seen, 'DefaultRdlcOwnWordOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H31,H32,H33')]
    procedure DefaultWordOwnWordOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H31";
        B: Report "XLPX H32";
        C: Report "XLPX H33";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H31");
        B.RunModal(); Report.Run(Report::"XLPX H32");
        C.RunModal(); Report.Run(Report::"XLPX H33");
        Assert.AreEqual(Two(false) + Two(false) + Two(false), Seen, 'DefaultWordOwnWordOwnExcel');
    end;

    [Test]
    [HandlerFunctions('H34,H35,H36')]
    procedure DefaultExcelOwnWordOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX H34";
        B: Report "XLPX H35";
        C: Report "XLPX H36";
    begin
        Seen := '';
        Commit();
        A.RunModal(); Report.Run(Report::"XLPX H34");
        B.RunModal(); Report.Run(Report::"XLPX H35");
        C.RunModal(); Report.Run(Report::"XLPX H36");
        Assert.AreEqual(Two(false) + Two(false) + Two(false), Seen, 'DefaultExcelOwnWordOwnExcel');
    end;

    [Test]
    [HandlerFunctions('C01')]
    procedure RenderingRdlc_NoExtension()
    var
        A: Report "XLPX C01";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX C01"); Report.RunModal(Report::"XLPX C01"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(true), Seen, 'RenderingRdlc_NoExtension');
    end;

    [Test]
    [HandlerFunctions('C02')]
    procedure RenderingWord_NoExtension()
    var
        A: Report "XLPX C02";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX C02"); Report.RunModal(Report::"XLPX C02"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'RenderingWord_NoExtension');
    end;

    [Test]
    [HandlerFunctions('C03')]
    procedure RenderingExcel_NoExtension()
    var
        A: Report "XLPX C03";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX C03"); Report.RunModal(Report::"XLPX C03"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'RenderingExcel_NoExtension');
    end;

    [Test]
    [HandlerFunctions('C04')]
    procedure OwnWordNoDefault_NoExtension()
    var
        A: Report "XLPX C04";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX C04"); Report.RunModal(Report::"XLPX C04"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'OwnWordNoDefault_NoExtension');
    end;

    [Test]
    [HandlerFunctions('C05')]
    procedure OwnExcelNoDefault_NoExtension()
    var
        A: Report "XLPX C05";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX C05"); Report.RunModal(Report::"XLPX C05"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'OwnExcelNoDefault_NoExtension');
    end;

    [Test]
    [HandlerFunctions('E01')]
    procedure DefaultExcelOwnExcel_SameAppRdlcRenderingLayout()
    var
        A: Report "XLPX E01";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E01"); Report.RunModal(Report::"XLPX E01"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnExcel_SameAppRdlcRenderingLayout');
    end;

    [Test]
    [HandlerFunctions('E02')]
    procedure DefaultExcelOwnRdlcOwnExcel_OneAppNoExtension()
    var
        A: Report "XLPX E02";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E02"); Report.RunModal(Report::"XLPX E02"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnRdlcOwnExcel_OneAppNoExtension');
    end;

    [Test]
    [HandlerFunctions('E03')]
    procedure DefaultExcelOwnExcel_SameAppRdlcLayoutProperty()
    var
        A: Report "XLPX E03";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E03"); Report.RunModal(Report::"XLPX E03"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnExcel_SameAppRdlcLayoutProperty');
    end;

    [Test]
    [HandlerFunctions('E04')]
    procedure DefaultExcelOwnExcel_SameAppWordRenderingLayout()
    var
        A: Report "XLPX E04";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E04"); Report.RunModal(Report::"XLPX E04"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnExcel_SameAppWordRenderingLayout');
    end;

    [Test]
    [HandlerFunctions('E05')]
    procedure DefaultExcelOwnWordOwnExcel_OneAppNoExtension()
    var
        A: Report "XLPX E05";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E05"); Report.RunModal(Report::"XLPX E05"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnWordOwnExcel_OneAppNoExtension');
    end;

    [Test]
    [HandlerFunctions('E06')]
    procedure DefaultExcelOwnExcel_SameAppWordLayoutProperty()
    var
        A: Report "XLPX E06";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E06"); Report.RunModal(Report::"XLPX E06"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnExcel_SameAppWordLayoutProperty');
    end;

    [Test]
    [HandlerFunctions('E07')]
    procedure DefaultExcelOwnExcel_OneAppNoExtension()
    var
        A: Report "XLPX E07";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX E07"); Report.RunModal(Report::"XLPX E07"); A.Run(); Clear(A); A.RunModal();
        Assert.AreEqual(Four(false), Seen, 'DefaultExcelOwnExcel_OneAppNoExtension');
    end;

    [Test]
    [HandlerFunctions('B01,B02,B03')]
    procedure NoDeclaration_OtherAppLayoutProperty()
    var
        A: Report "XLPX B01";
        B: Report "XLPX B02";
        C: Report "XLPX B03";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B01"); Report.RunModal(Report::"XLPX B01"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B02"); Report.RunModal(Report::"XLPX B02"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B03"); Report.RunModal(Report::"XLPX B03"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(false) + Four(false), Seen, 'NoDeclaration');
    end;

    [Test]
    [HandlerFunctions('B04,B05,B06')]
    procedure DefaultRdlcNoFile_OtherAppLayoutProperty()
    var
        A: Report "XLPX B04";
        B: Report "XLPX B05";
        C: Report "XLPX B06";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B04"); Report.RunModal(Report::"XLPX B04"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B05"); Report.RunModal(Report::"XLPX B05"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B06"); Report.RunModal(Report::"XLPX B06"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(false) + Four(false), Seen, 'DefaultRdlcNoFile');
    end;

    [Test]
    [HandlerFunctions('B07,B08,B09')]
    procedure DefaultWordNoFile_OtherAppLayoutProperty()
    var
        A: Report "XLPX B07";
        B: Report "XLPX B08";
        C: Report "XLPX B09";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B07"); Report.RunModal(Report::"XLPX B07"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B08"); Report.RunModal(Report::"XLPX B08"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B09"); Report.RunModal(Report::"XLPX B09"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(false) + Four(false) + Four(false), Seen, 'DefaultWordNoFile');
    end;

    [Test]
    [HandlerFunctions('B10,B11,B12')]
    procedure OwnRdlc_OtherAppLayoutProperty()
    var
        A: Report "XLPX B10";
        B: Report "XLPX B11";
        C: Report "XLPX B12";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B10"); Report.RunModal(Report::"XLPX B10"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B11"); Report.RunModal(Report::"XLPX B11"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B12"); Report.RunModal(Report::"XLPX B12"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(true) + Four(true), Seen, 'OwnRdlc');
    end;

    [Test]
    [HandlerFunctions('B13,B14,B15')]
    procedure DefaultRdlcOwnRdlc_OtherAppLayoutProperty()
    var
        A: Report "XLPX B13";
        B: Report "XLPX B14";
        C: Report "XLPX B15";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B13"); Report.RunModal(Report::"XLPX B13"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B14"); Report.RunModal(Report::"XLPX B14"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B15"); Report.RunModal(Report::"XLPX B15"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(true) + Four(true), Seen, 'DefaultRdlcOwnRdlc');
    end;

    [Test]
    [HandlerFunctions('B16,B17,B18')]
    procedure DefaultWordOwnWord_OtherAppLayoutProperty()
    var
        A: Report "XLPX B16";
        B: Report "XLPX B17";
        C: Report "XLPX B18";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B16"); Report.RunModal(Report::"XLPX B16"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B17"); Report.RunModal(Report::"XLPX B17"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B18"); Report.RunModal(Report::"XLPX B18"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(false) + Four(false) + Four(false), Seen, 'DefaultWordOwnWord');
    end;

    [Test]
    [HandlerFunctions('B19,B20,B21')]
    procedure DefaultExcelOwnExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX B19";
        B: Report "XLPX B20";
        C: Report "XLPX B21";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX B19"); Report.RunModal(Report::"XLPX B19"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX B20"); Report.RunModal(Report::"XLPX B20"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX B21"); Report.RunModal(Report::"XLPX B21"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(false) + Four(false) + Four(false), Seen, 'DefaultExcelOwnExcel');
    end;

    [Test]
    [HandlerFunctions('F02,F03,F04')]
    procedure RenderingRdlc_OtherAppLayoutProperty()
    var
        A: Report "XLPX F02";
        B: Report "XLPX F03";
        C: Report "XLPX F04";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX F02"); Report.RunModal(Report::"XLPX F02"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX F03"); Report.RunModal(Report::"XLPX F03"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX F04"); Report.RunModal(Report::"XLPX F04"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(true) + Four(true), Seen, 'RenderingRdlc');
    end;

    [Test]
    [HandlerFunctions('F06,F07,F08')]
    procedure RenderingWord_OtherAppLayoutProperty()
    var
        A: Report "XLPX F06";
        B: Report "XLPX F07";
        C: Report "XLPX F08";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX F06"); Report.RunModal(Report::"XLPX F06"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX F07"); Report.RunModal(Report::"XLPX F07"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX F08"); Report.RunModal(Report::"XLPX F08"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(false) + Four(false) + Four(false), Seen, 'RenderingWord');
    end;

    [Test]
    [HandlerFunctions('F10,F11,F12')]
    procedure RenderingExcel_OtherAppLayoutProperty()
    var
        A: Report "XLPX F10";
        B: Report "XLPX F11";
        C: Report "XLPX F12";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX F10"); Report.RunModal(Report::"XLPX F10"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX F11"); Report.RunModal(Report::"XLPX F11"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX F12"); Report.RunModal(Report::"XLPX F12"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(false) + Four(false) + Four(false), Seen, 'RenderingExcel');
    end;

    [Test]
    [HandlerFunctions('G02,G03,G04')]
    procedure OwnWordNoDefault_OtherAppLayoutProperty()
    var
        A: Report "XLPX G02";
        B: Report "XLPX G03";
        C: Report "XLPX G04";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX G02"); Report.RunModal(Report::"XLPX G02"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX G03"); Report.RunModal(Report::"XLPX G03"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX G04"); Report.RunModal(Report::"XLPX G04"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(false) + Four(false), Seen, 'OwnWordNoDefault');
    end;

    [Test]
    [HandlerFunctions('G06,G07,G08')]
    procedure OwnExcelNoDefault_OtherAppLayoutProperty()
    var
        A: Report "XLPX G06";
        B: Report "XLPX G07";
        C: Report "XLPX G08";
    begin
        Seen := '';
        Commit();
        Report.Run(Report::"XLPX G06"); Report.RunModal(Report::"XLPX G06"); A.Run(); Clear(A); A.RunModal();
        Report.Run(Report::"XLPX G07"); Report.RunModal(Report::"XLPX G07"); B.Run(); Clear(B); B.RunModal();
        Report.Run(Report::"XLPX G08"); Report.RunModal(Report::"XLPX G08"); C.Run(); Clear(C); C.RunModal();
        Assert.AreEqual(Four(true) + Four(false) + Four(false), Seen, 'OwnExcelNoDefault');
    end;

    [RequestPageHandler] procedure B01(var P: TestRequestPage "XLPX B01") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B02(var P: TestRequestPage "XLPX B02") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B03(var P: TestRequestPage "XLPX B03") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B04(var P: TestRequestPage "XLPX B04") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B05(var P: TestRequestPage "XLPX B05") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B06(var P: TestRequestPage "XLPX B06") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B07(var P: TestRequestPage "XLPX B07") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B08(var P: TestRequestPage "XLPX B08") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B09(var P: TestRequestPage "XLPX B09") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B10(var P: TestRequestPage "XLPX B10") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B11(var P: TestRequestPage "XLPX B11") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B12(var P: TestRequestPage "XLPX B12") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B13(var P: TestRequestPage "XLPX B13") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B14(var P: TestRequestPage "XLPX B14") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B15(var P: TestRequestPage "XLPX B15") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B16(var P: TestRequestPage "XLPX B16") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B17(var P: TestRequestPage "XLPX B17") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B18(var P: TestRequestPage "XLPX B18") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B19(var P: TestRequestPage "XLPX B19") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B20(var P: TestRequestPage "XLPX B20") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure B21(var P: TestRequestPage "XLPX B21") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F02(var P: TestRequestPage "XLPX F02") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F03(var P: TestRequestPage "XLPX F03") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F04(var P: TestRequestPage "XLPX F04") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F06(var P: TestRequestPage "XLPX F06") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F07(var P: TestRequestPage "XLPX F07") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F08(var P: TestRequestPage "XLPX F08") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F10(var P: TestRequestPage "XLPX F10") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F11(var P: TestRequestPage "XLPX F11") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure F12(var P: TestRequestPage "XLPX F12") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure G02(var P: TestRequestPage "XLPX G02") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure G03(var P: TestRequestPage "XLPX G03") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure G04(var P: TestRequestPage "XLPX G04") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure G06(var P: TestRequestPage "XLPX G06") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure G07(var P: TestRequestPage "XLPX G07") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure G08(var P: TestRequestPage "XLPX G08") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H01(var P: TestRequestPage "XLPX H01") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H02(var P: TestRequestPage "XLPX H02") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H03(var P: TestRequestPage "XLPX H03") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H04(var P: TestRequestPage "XLPX H04") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H05(var P: TestRequestPage "XLPX H05") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H06(var P: TestRequestPage "XLPX H06") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H07(var P: TestRequestPage "XLPX H07") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H08(var P: TestRequestPage "XLPX H08") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H09(var P: TestRequestPage "XLPX H09") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H13(var P: TestRequestPage "XLPX H13") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H14(var P: TestRequestPage "XLPX H14") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H15(var P: TestRequestPage "XLPX H15") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H16(var P: TestRequestPage "XLPX H16") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H17(var P: TestRequestPage "XLPX H17") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H18(var P: TestRequestPage "XLPX H18") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H19(var P: TestRequestPage "XLPX H19") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H20(var P: TestRequestPage "XLPX H20") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H21(var P: TestRequestPage "XLPX H21") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H22(var P: TestRequestPage "XLPX H22") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H23(var P: TestRequestPage "XLPX H23") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H24(var P: TestRequestPage "XLPX H24") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H25(var P: TestRequestPage "XLPX H25") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H26(var P: TestRequestPage "XLPX H26") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H27(var P: TestRequestPage "XLPX H27") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H28(var P: TestRequestPage "XLPX H28") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H29(var P: TestRequestPage "XLPX H29") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H30(var P: TestRequestPage "XLPX H30") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H31(var P: TestRequestPage "XLPX H31") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H32(var P: TestRequestPage "XLPX H32") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H33(var P: TestRequestPage "XLPX H33") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H34(var P: TestRequestPage "XLPX H34") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H35(var P: TestRequestPage "XLPX H35") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure H36(var P: TestRequestPage "XLPX H36") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure C01(var P: TestRequestPage "XLPX C01") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure C02(var P: TestRequestPage "XLPX C02") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure C03(var P: TestRequestPage "XLPX C03") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure C04(var P: TestRequestPage "XLPX C04") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure C05(var P: TestRequestPage "XLPX C05") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E01(var P: TestRequestPage "XLPX E01") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E02(var P: TestRequestPage "XLPX E02") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E03(var P: TestRequestPage "XLPX E03") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E04(var P: TestRequestPage "XLPX E04") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E05(var P: TestRequestPage "XLPX E05") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E06(var P: TestRequestPage "XLPX E06") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
    [RequestPageHandler] procedure E07(var P: TestRequestPage "XLPX E07") begin Note(P.Preview().Visible(), P.Preview().Enabled()); P.Cancel().Invoke(); end;
}
