// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), reports and report extensions of LtRlpLayoutListReports.al
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced. The name of a file layout is its path as written from the
//   app root (./reports/extensions/layout-list/<file>); the helper cuts the folder, so a move of this folder does not change an expected text.
// Facts: the rows of the system table "Report Layout List" (9650) of one report when the base report and report extensions declare layouts. One row
//   per layout, in the order of the Name (the file as written, or the layout name of a rendering section), whatever the order of the extensions;
//   a layout of an extension is added to the layouts of the base report and of other extensions (no replace, no merge); an extension with two or
//   three layout properties gives two or three rows; the rows carry the extended report's id and none carries the extension's own id. Every row
//   of a report has the same "Runtime Package ID", which is not the app id. Not pinned here, as it needs no probe: the single row of a report
//   extension on a base report without layout (corpus:"LT Y Report Ext Tests"/ReportExtension_RDLCLayout_IsSelectedAndUsed and its Word and Excel
//   neighbours).
// Not testable in the corpus: a base report and an extension (or two extensions) that name the same file stop the publish of the app on BC 28.5
//   (error code 85132273), so no test can run them.
// BC versions: 27-29

codeunit 95903 "LT RLP Layout Helper"
{
    // Rows of Report Layout List of one report: one entry per row in the order the platform returns them. pkg is the index of the row's
    // Runtime Package ID among those seen so far, so equal packages show equal numbers; pkgIsApp tells whether it equals the app id.
    procedure Rows(ReportId: Integer): Text
    var
        LayoutList: Record "Report Layout List";
        Info: ModuleInfo;
        Packages: List of [Guid];
        Result: Text;
        Count: Integer;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        LayoutList.SetRange("Report ID", ReportId);
        if LayoutList.FindSet() then
            repeat
                Count += 1;
                if not Packages.Contains(LayoutList."Runtime Package ID") then
                    Packages.Add(LayoutList."Runtime Package ID");
                Result += '[' + FileName(LayoutList.Name) + ' caption=' + FileName(LayoutList.Caption) + ' ' + Format(LayoutList."Layout Format") + ' multi=' + Format(LayoutList.ExcelLayoutMultipleDataSheets, 0, 2) + ' app=' + Format(LayoutList."Application ID" = Info.Id()) + ' pkg=' + Format(Packages.IndexOf(LayoutList."Runtime Package ID")) + ' pkgIsApp=' + Format(LayoutList."Runtime Package ID" = Info.Id()) + ']';
            until LayoutList.Next() = 0;
        exit('count=' + Format(Count) + ' ' + Result);
    end;

    // The layout name of a file layout is its path as written from the app root; the folder of the file is not the subject, so only the file name is compared.
    local procedure FileName(Path: Text): Text
    var
        Slash: Integer;
    begin
        Slash := StrLen(Path);
        while Slash > 0 do begin
            if Path[Slash] = '/' then
                exit(CopyStr(Path, Slash + 1));
            Slash -= 1;
        end;
        exit(Path);
    end;
}

codeunit 95904 "LT RLP Layout List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT RLP Layout Helper";

    // CLAIM: BaseWithoutLayoutAndNoExtension, NoRows: the Report Layout List of the base report has 0 row(s).
    [Test]
    procedure ReportLayoutList_BaseWithoutLayoutAndNoExtension_NoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B NoneAlone"));
        Observer.Expect('rows', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseRdlcProperty, OneRow: the Report Layout List of the base report has 1 row(s).
    [Test]
    procedure ReportLayoutList_BaseRdlcProperty_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RdlcAlone"));
        Observer.Expect('rows', 'count=1 [LtRlpBRdlcAloneBase.rdlc caption=LtRlpBRdlcAloneBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseWordProperty, OneRow: the Report Layout List of the base report has 1 row(s).
    [Test]
    procedure ReportLayoutList_BaseWordProperty_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B WordAlone"));
        Observer.Expect('rows', 'count=1 [LtRlpBWordAloneBase.docx caption=LtRlpBWordAloneBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseExcelProperty, OneRow: the Report Layout List of the base report has 1 row(s).
    [Test]
    procedure ReportLayoutList_BaseExcelProperty_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B ExcelAlone"));
        Observer.Expect('rows', 'count=1 [LtRlpBExcelAloneBase.xlsx caption=LtRlpBExcelAloneBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseRenderingSection, OneRow: the Report Layout List of the base report has 1 row(s).
    [Test]
    procedure ReportLayoutList_BaseRenderingSection_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RenderAlone"));
        Observer.Expect('rows', 'count=1 [RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseRdlcAndExtensionRdlc, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseRdlcAndExtensionRdlc_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RdlcXR"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56720));
        Observer.Expect('rows', 'count=2 [LtRlpBRdlcXR1.rdlc caption=LtRlpBRdlcXR1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBRdlcXRBase.rdlc caption=LtRlpBRdlcXRBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseWordAndExtensionWord, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseWordAndExtensionWord_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B WordXW"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56721));
        Observer.Expect('rows', 'count=2 [LtRlpBWordXWBase.docx caption=LtRlpBWordXWBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBWordXWX1.docx caption=LtRlpBWordXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseExcelAndExtensionExcel, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseExcelAndExtensionExcel_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B ExcelXX"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56722));
        Observer.Expect('rows', 'count=2 [LtRlpBExcelXXBase.xlsx caption=LtRlpBExcelXXBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBExcelXXX1.xlsx caption=LtRlpBExcelXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseRdlcAndExtensionWord, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseRdlcAndExtensionWord_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RdlcXW"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56723));
        Observer.Expect('rows', 'count=2 [LtRlpBRdlcXWBase.rdlc caption=LtRlpBRdlcXWBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBRdlcXWX1.docx caption=LtRlpBRdlcXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseWordAndExtensionExcel, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseWordAndExtensionExcel_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B WordXX"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56724));
        Observer.Expect('rows', 'count=2 [LtRlpBWordXXBase.docx caption=LtRlpBWordXXBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBWordXXX1.xlsx caption=LtRlpBWordXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseExcelAndExtensionRdlc, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseExcelAndExtensionRdlc_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B ExcelXR"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56725));
        Observer.Expect('rows', 'count=2 [LtRlpBExcelXR0.rdlc caption=LtRlpBExcelXR0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBExcelXRBase.xlsx caption=LtRlpBExcelXRBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseRenderingAndExtensionRdlc, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseRenderingAndExtensionRdlc_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RenderXR"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56726));
        Observer.Expect('rows', 'count=2 [LtRlpBRenderXR1.rdlc caption=LtRlpBRenderXR1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseRenderingAndExtensionWord, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseRenderingAndExtensionWord_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RenderXW"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56727));
        Observer.Expect('rows', 'count=2 [LtRlpBRenderXWX1.docx caption=LtRlpBRenderXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseRenderingAndExtensionExcel, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseRenderingAndExtensionExcel_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RenderXX"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56728));
        Observer.Expect('rows', 'count=2 [LtRlpBRenderXXX1.xlsx caption=LtRlpBRenderXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: TwoExtensionsRdlcRdlc, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_TwoExtensionsRdlcRdlc_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B None2R"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56729));
        Observer.Expect('rows', 'count=2 [LtRlpBNone2R0.rdlc caption=LtRlpBNone2R0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBNone2R1.rdlc caption=LtRlpBNone2R1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: TwoExtensionsRdlcWord, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_TwoExtensionsRdlcWord_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B None2RW"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56731));
        Observer.Expect('rows', 'count=2 [LtRlpBNone2RW0.rdlc caption=LtRlpBNone2RW0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBNone2RWX2.docx caption=LtRlpBNone2RWX2.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: ThreeExtensionsRdlcWordExcel, ThreeRows: the Report Layout List of the base report has 3 row(s).
    [Test]
    procedure ReportLayoutList_ThreeExtensionsRdlcWordExcel_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B None3RWX"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56733));
        Observer.Expect('rows', 'count=3 [LtRlpBNone3RWX0.rdlc caption=LtRlpBNone3RWX0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBNone3RWXX2.docx caption=LtRlpBNone3RWXX2.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBNone3RWXX3.xlsx caption=LtRlpBNone3RWXX3.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: ThreeExtensionsRdlc, ThreeRows: the Report Layout List of the base report has 3 row(s).
    [Test]
    procedure ReportLayoutList_ThreeExtensionsRdlc_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B None3R"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56736));
        Observer.Expect('rows', 'count=3 [LtRlpBNone3R0.rdlc caption=LtRlpBNone3R0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBNone3R1.rdlc caption=LtRlpBNone3R1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBNone3R2.rdlc caption=LtRlpBNone3R2.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: BaseRdlcAndTwoExtensionsRdlc, ThreeRows: the Report Layout List of the base report has 3 row(s).
    [Test]
    procedure ReportLayoutList_BaseRdlcAndTwoExtensionsRdlc_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B Rdlc2R"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56739));
        Observer.Expect('rows', 'count=3 [LtRlpBRdlc2R1.rdlc caption=LtRlpBRdlc2R1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBRdlc2R2.rdlc caption=LtRlpBRdlc2R2.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBRdlc2RBase.rdlc caption=LtRlpBRdlc2RBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: OneExtensionRdlcAndWord, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_OneExtensionRdlcAndWord_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B OneXTwoProps"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56741));
        Observer.Expect('rows', 'count=2 [LtRlpBOneXTwoProps0.rdlc caption=LtRlpBOneXTwoProps0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBOneXTwoPropsW.docx caption=LtRlpBOneXTwoPropsW.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: OneExtensionRdlcWordExcel, ThreeRows: the Report Layout List of the base report has 3 row(s).
    [Test]
    procedure ReportLayoutList_OneExtensionRdlcWordExcel_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B OneXThreeProps"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56742));
        Observer.Expect('rows', 'count=3 [LtRlpBOneXThreeProps0.rdlc caption=LtRlpBOneXThreeProps0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBOneXThreePropsW.docx caption=LtRlpBOneXThreePropsW.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBOneXThreePropsX.xlsx caption=LtRlpBOneXThreePropsX.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

    // CLAIM: TwoExtensions, RowsSortedByNameNotByExtensionOrder: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_TwoExtensions_RowsSortedByNameNotByExtensionOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B Order"));
        Observer.Observe('rows under the first extension id', Helper.Rows(56743));
        Observer.Expect('rows', 'count=2 [LtRlpBOrderEarly.xlsx caption=LtRlpBOrderEarly.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBOrderLate.xlsx caption=LtRlpBOrderLate.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;


    // CLAIM: BaseWordAndExtensionRdlc, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseWordAndExtensionRdlc_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B WordXR"));
        Observer.Expect('rows', 'count=2 [LtRlpBWordXRBase.docx caption=LtRlpBWordXRBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBWordXRX1.rdlc caption=LtRlpBWordXRX1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseRdlcAndExtensionExcel, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseRdlcAndExtensionExcel_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B RdlcXX"));
        Observer.Expect('rows', 'count=2 [LtRlpBRdlcXXBase.rdlc caption=LtRlpBRdlcXXBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBRdlcXXX1.xlsx caption=LtRlpBRdlcXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseExcelAndExtensionWord, TwoRows: the Report Layout List of the base report has 2 row(s).
    [Test]
    procedure ReportLayoutList_BaseExcelAndExtensionWord_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B ExcelXW"));
        Observer.Expect('rows', 'count=2 [LtRlpBExcelXWBase.xlsx caption=LtRlpBExcelXWBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][LtRlpBExcelXWX1.docx caption=LtRlpBExcelXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;
}
