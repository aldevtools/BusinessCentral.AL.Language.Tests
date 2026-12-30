// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunit 60703, reportextensions 88520-88555 (below), reports 88521-88556 of XApp A (XlpxXaObjects.al), layout
// files in ./xlpvx.
// Facts: a layout property of a reportextension in another app than the report. Preview is visible with RDLCLayout from the other app
// on a report with no layout declaration, DefaultLayout = RDLC or a WordLayout or ExcelLayout without DefaultLayout; WordLayout and
// ExcelLayout from the other app do not show it there. A report with its own RDLC layout shows Preview with any of the three. A Word
// or Excel default layout hides it. Preview is enabled even when hidden. Each test asserts Report.Run, Report.RunModal and a report
// variable's Run and RunModal, per extension property in the order RDLCLayout, WordLayout, ExcelLayout.
// Probe: measured with two standalone apps on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Not measured here: reports with two layout properties of their own.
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
}
