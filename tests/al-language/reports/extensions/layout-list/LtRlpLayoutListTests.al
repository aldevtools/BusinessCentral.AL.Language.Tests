// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), reports and report extensions of LtRlpLayoutListReports.al
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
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

codeunit 56603 "LT RLP Layout Helper"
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
                Result += '[' + LayoutList.Name + ' caption=' + LayoutList.Caption + ' ' + Format(LayoutList."Layout Format") + ' multi=' + Format(LayoutList.ExcelLayoutMultipleDataSheets, 0, 2) + ' app=' + Format(LayoutList."Application ID" = Info.Id()) + ' pkg=' + Format(Packages.IndexOf(LayoutList."Runtime Package ID")) + ' pkgIsApp=' + Format(LayoutList."Runtime Package ID" = Info.Id()) + ']';
            until LayoutList.Next() = 0;
        exit('count=' + Format(Count) + ' ' + Result);
    end;
}

codeunit 56604 "LT RLP Layout List Tests"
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
        Observer.Expect('rows', 'count=1 [./reports/extensions/layout-list/LtRlpBRdlcAloneBase.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlcAloneBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseWordProperty, OneRow: the Report Layout List of the base report has 1 row(s).
    [Test]
    procedure ReportLayoutList_BaseWordProperty_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B WordAlone"));
        Observer.Expect('rows', 'count=1 [./reports/extensions/layout-list/LtRlpBWordAloneBase.docx caption=./reports/extensions/layout-list/LtRlpBWordAloneBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Verify();
    end;

    // CLAIM: BaseExcelProperty, OneRow: the Report Layout List of the base report has 1 row(s).
    [Test]
    procedure ReportLayoutList_BaseExcelProperty_OneRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Helper.Rows(Report::"LT RLP B ExcelAlone"));
        Observer.Expect('rows', 'count=1 [./reports/extensions/layout-list/LtRlpBExcelAloneBase.xlsx caption=./reports/extensions/layout-list/LtRlpBExcelAloneBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBRdlcXR1.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlcXR1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBRdlcXRBase.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlcXRBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBWordXWBase.docx caption=./reports/extensions/layout-list/LtRlpBWordXWBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBWordXWX1.docx caption=./reports/extensions/layout-list/LtRlpBWordXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBExcelXXBase.xlsx caption=./reports/extensions/layout-list/LtRlpBExcelXXBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBExcelXXX1.xlsx caption=./reports/extensions/layout-list/LtRlpBExcelXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBRdlcXWBase.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlcXWBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBRdlcXWX1.docx caption=./reports/extensions/layout-list/LtRlpBRdlcXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBWordXXBase.docx caption=./reports/extensions/layout-list/LtRlpBWordXXBase.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBWordXXX1.xlsx caption=./reports/extensions/layout-list/LtRlpBWordXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBExcelXR0.rdlc caption=./reports/extensions/layout-list/LtRlpBExcelXR0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBExcelXRBase.xlsx caption=./reports/extensions/layout-list/LtRlpBExcelXRBase.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBRenderXR1.rdlc caption=./reports/extensions/layout-list/LtRlpBRenderXR1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBRenderXWX1.docx caption=./reports/extensions/layout-list/LtRlpBRenderXWX1.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBRenderXXX1.xlsx caption=./reports/extensions/layout-list/LtRlpBRenderXXX1.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][RLayout caption=RLayout caption RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBNone2R0.rdlc caption=./reports/extensions/layout-list/LtRlpBNone2R0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBNone2R1.rdlc caption=./reports/extensions/layout-list/LtRlpBNone2R1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBNone2RW0.rdlc caption=./reports/extensions/layout-list/LtRlpBNone2RW0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBNone2RWX2.docx caption=./reports/extensions/layout-list/LtRlpBNone2RWX2.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=3 [./reports/extensions/layout-list/LtRlpBNone3RWX0.rdlc caption=./reports/extensions/layout-list/LtRlpBNone3RWX0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBNone3RWXX2.docx caption=./reports/extensions/layout-list/LtRlpBNone3RWXX2.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBNone3RWXX3.xlsx caption=./reports/extensions/layout-list/LtRlpBNone3RWXX3.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=3 [./reports/extensions/layout-list/LtRlpBNone3R0.rdlc caption=./reports/extensions/layout-list/LtRlpBNone3R0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBNone3R1.rdlc caption=./reports/extensions/layout-list/LtRlpBNone3R1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBNone3R2.rdlc caption=./reports/extensions/layout-list/LtRlpBNone3R2.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=3 [./reports/extensions/layout-list/LtRlpBRdlc2R1.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlc2R1.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBRdlc2R2.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlc2R2.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBRdlc2RBase.rdlc caption=./reports/extensions/layout-list/LtRlpBRdlc2RBase.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBOneXTwoProps0.rdlc caption=./reports/extensions/layout-list/LtRlpBOneXTwoProps0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBOneXTwoPropsW.docx caption=./reports/extensions/layout-list/LtRlpBOneXTwoPropsW.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=3 [./reports/extensions/layout-list/LtRlpBOneXThreeProps0.rdlc caption=./reports/extensions/layout-list/LtRlpBOneXThreeProps0.rdlc RDLC multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBOneXThreePropsW.docx caption=./reports/extensions/layout-list/LtRlpBOneXThreePropsW.docx Word multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBOneXThreePropsX.xlsx caption=./reports/extensions/layout-list/LtRlpBOneXThreePropsX.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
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
        Observer.Expect('rows', 'count=2 [./reports/extensions/layout-list/LtRlpBOrderEarly.xlsx caption=./reports/extensions/layout-list/LtRlpBOrderEarly.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No][./reports/extensions/layout-list/LtRlpBOrderLate.xlsx caption=./reports/extensions/layout-list/LtRlpBOrderLate.xlsx Excel multi=0 app=Yes pkg=1 pkgIsApp=No]');
        Observer.Expect('rows under the first extension id', 'count=0 ');
        Observer.Verify();
    end;

}
