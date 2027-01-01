// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: tables RX Rvw Row (96862) and RX Rvw Kid (96863), report 96882 and codeunit RX Rvw Lib (96895) of RxRvwFixtures.al,
//   reports 96891 - 96894 of RxRvwSplitFixtures.al
// Probe (al-runner issue 10585): more shapes of RXRvwBodyTests.Codeunit.al. A Report Selections save (statement, RecordRef) whose
//   RecordRef is the child table filtered to a row that does not exist, or to one row; and a report whose second rendering layout is
//   of Type Excel or Custom. Each test asserts that GetBody holds the colors of the Word layout in effect, rgba(1,2,3,1) as rgb(1, 2, 3).
// BC versions: 27 - 29

codeunit 96898 "RX Rvw Split Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    [Test]
    procedure KidLinkLegacy_KidNoRow()
    begin
        SelectionsSave(Report::"RX Rvw Fan KidLink", 99);
    end;

    [Test]
    procedure KidLinkRender_KidNoRow()
    begin
        SelectionsSave(Report::"RX Rvw KidLink Render", 99);
    end;

    [Test]
    procedure PcKidLink_KidNoRow()
    begin
        SelectionsSave(Report::"RX Rvw PC KidLink", 99);
    end;

    [Test]
    procedure PcKidLink_KidOneRow()
    begin
        SelectionsSave(Report::"RX Rvw PC KidLink", 1);
    end;

    [Test]
    procedure PcKidLink_UsedPlain()
    begin
        UsedSave(Report::"RX Rvw PC KidLink");
    end;

    [Test]
    procedure RenderExtraExcel_SelectionsForm()
    begin
        SelectionsSave(Report::"RX Rvw Fan RenderExtraExcel", 0);
    end;

    [Test]
    procedure RenderExtraExcel_UsedPlain()
    begin
        UsedSave(Report::"RX Rvw Fan RenderExtraExcel");
    end;

    [Test]
    procedure RenderExtraCustom_SelectionsForm()
    begin
        SelectionsSave(Report::"RX Rvw Fan RenderExtraCustom", 0);
    end;

    [Test]
    procedure RenderExtraCustom_UsedPlain()
    begin
        UsedSave(Report::"RX Rvw Fan RenderExtraCustom");
    end;

    // The statement with a RecordRef and an empty temporary layout selection. KidId: the child table filtered to that Id (99 is no row);
    // 0: the head table, unfiltered.
    local procedure SelectionsSave(ReportId: Integer; KidId: Integer)
    var
        Row: Record "RX Rvw Row";
        Kid: Record "RX Rvw Kid";
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(ReportId, "RX Rvw Temp"::EmptySelection);
        if KidId <> 0 then begin
            Kid.SetRange(Id, KidId);
            RecRef.GetTable(Kid);
        end else
            RecRef.GetTable(Row);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(ReportId, '', ReportFormat::Html, OutS, RecRef);
        Check(ReportId, "RX Rvw Temp"::EmptySelection, TempBlob);
    end;

    // The four-argument form with its answer used, without a temporary layout selection.
    local procedure UsedSave(ReportId: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(ReportId, "RX Rvw Temp"::None);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        if not Report.SaveAs(ReportId, '', ReportFormat::Html, OutS) then
            Error('RX Rvw: the answer was false: %1', GetLastErrorText());
        Check(ReportId, "RX Rvw Temp"::None, TempBlob);
    end;

    local procedure Prepare(ReportId: Integer; Temp: Enum "RX Rvw Temp")
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.SetTemp(ReportId, Temp.AsInteger());
    end;

    // The body is read whole (it ends with the closing html tag) and holds exactly the colors the layout in effect puts into it.
    local procedure Check(ReportId: Integer; Temp: Enum "RX Rvw Temp"; var TempBlob: Codeunit "Temp Blob")
    var
        Got: Text;
        Colors: Text;
    begin
        Got := Lib.Body(TempBlob);
        Colors := Lib.Colors(Got);
        Lib.Cleanup(ReportId);
        if (Colors <> Lib.ExpectedColors(ReportId, Temp)) or not Got.TrimEnd().EndsWith('</html>') then
            Error('RX Rvw body: length %1, colors %2, want %3, ends with </html> %4', StrLen(Got), Colors, Lib.ExpectedColors(ReportId, Temp), Got.TrimEnd().EndsWith('</html>'));
    end;
}
