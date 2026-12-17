// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: tables RX Rvw Row (96862), RX Rvw Kid (96863), reports 96870 - 96890 and codeunit RX Rvw Lib (96895) of RxRvwFixtures.al
// Probe (al-runner issue 10585, round 1 of its review): which saves of a report leave the Html that Email Message.Create takes, and the body
//   (GetBody) holds the layout's static rgba(1,2,3,1) as rgb(1, 2, 3). Report.SaveAs as Html into a Temp Blob, read back with one
//   InStream.Read, then Email Message.Create(..., HtmlFormatted = true) and GetBody. Each test asserts: GetBody holds rgb(1, 2, 3) and no
//   rgba(1,2,3,1).
//   Forms: the answer used (Ok := Report.SaveAs(..)) and the statement; the four-argument and the five-argument form with a RecordRef (a
//   Report Selections save is the statement with the RecordRef); no temporary selection, SetTempLayoutSelectedName('') and a temporary
//   Word tenant layout; the stored selection states of Report Layout Selection (RDLC of the company, of the empty company, both, Word
//   of the company, Word of another company) and Tenant Report Layout Selection.
// Results (same values on BC 27, 28, 29): the 75 cells of this file replace the body's rgba(1,2,3,1) with rgb(1, 2, 3) and leave the
//   other colors of the layout in effect as they are: every report of RxRvwFixtures.al under the forms above, the RecordRef of the head
//   table (filtered to a row or unfiltered) or of the only table of a one-item report, every stored state that does not select the RDLC
//   layout, and a temporary tenant layout. A stored RDLC row of the company on a report that has an RDLC layout (Decl, Decl Trigger,
//   Decl Var) still renders the Word layout: the body holds no text of the RDLC layout (the marker RXDRDLC).
//   The cells that raise or return false are in RXRvwRaiseTests.Codeunit.al (45 cells).
// Files: this test file is in datatypes/report/saveas; the layouts are in reports/html-email-body. They are hand-made source files
//   (no build step). The Base64 strings TenantDocx and StaticDocx in RxRvwFixtures.al are the Word layouts of the temporary tenant layout cells.
// Not measured: more than the 21 reports; Email Message.Create with Sanitize.
// BC versions: 27 - 29

codeunit 96896 "RX Rvw Body Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    // Rows(2), the stored state, the temporary selection, the save in the form with the record reference, and the check of the body:
    // the body is read whole (it ends with the closing html tag) and holds exactly the colors the layout in effect puts into it.
    local procedure Run(ReportId: Integer; Form: Enum "RX Rvw Form"; Temp: Enum "RX Rvw Temp"; Stored: Enum "RX Rvw Stored"; Rec: Enum "RX Rvw Rec")
    var
        TempBlob: Codeunit "Temp Blob";
        Got: Text;
        Colors: Text;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.Store(ReportId, Stored.AsInteger());
        Lib.SetTemp(ReportId, Temp.AsInteger());
        Lib.Save(ReportId, Form.AsInteger(), Rec.AsInteger(), TempBlob);
        Got := Lib.Body(TempBlob);
        Colors := Lib.Colors(Got);
        if (Colors <> Lib.ExpectedColors(ReportId, Temp)) or not Got.TrimEnd().EndsWith('</html>') then
            Error('RX Rvw body: length %1, colors %2, want %3, ends with </html> %4', StrLen(Got), Colors, Lib.ExpectedColors(ReportId, Temp), Got.TrimEnd().EndsWith('</html>'));
        Lib.Cleanup(ReportId);
    end;

    [Test] procedure PcLegacy_UsedPlain() begin Run(Report::"RX Rvw PC Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure PcLegacy_SelectionsForm() begin Run(Report::"RX Rvw PC Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure PcRender_SelectionsForm() begin Run(Report::"RX Rvw PC Render", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanRender_UsedPlain() begin Run(Report::"RX Rvw Fan Render", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanRender_SelectionsForm() begin Run(Report::"RX Rvw Fan Render", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementPlain() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::Statement, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_UsedRecord() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::UsedRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_UsedPlain() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure PcChildTrigger_UsedPlain() begin Run(Report::"RX Rvw PC ChildTrigger", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure PcChildTrigger_SelectionsForm() begin Run(Report::"RX Rvw PC ChildTrigger", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure PcChildVar_UsedPlain() begin Run(Report::"RX Rvw PC ChildVar", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure PcChildVar_SelectionsForm() begin Run(Report::"RX Rvw PC ChildVar", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLineTrigger_UsedPlain() begin Run(Report::"RX Rvw Fan LineTrigger", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLineTrigger_SelectionsForm() begin Run(Report::"RX Rvw Fan LineTrigger", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanHeadTrigger_UsedPlain() begin Run(Report::"RX Rvw Fan HeadTrigger", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanHeadTrigger_SelectionsForm() begin Run(Report::"RX Rvw Fan HeadTrigger", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLineVar_UsedPlain() begin Run(Report::"RX Rvw Fan LineVar", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLineVar_SelectionsForm() begin Run(Report::"RX Rvw Fan LineVar", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanHeadVar_UsedPlain() begin Run(Report::"RX Rvw Fan HeadVar", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanHeadVar_SelectionsForm() begin Run(Report::"RX Rvw Fan HeadVar", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanAltLink_UsedPlain() begin Run(Report::"RX Rvw Fan AltLink", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanAltLink_SelectionsForm() begin Run(Report::"RX Rvw Fan AltLink", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanKidLink_UsedPlain() begin Run(Report::"RX Rvw Fan KidLink", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanKidLink_SelectionsForm() begin Run(Report::"RX Rvw Fan KidLink", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanNoMatch_UsedPlain() begin Run(Report::"RX Rvw Fan NoMatch", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanNoMatch_SelectionsForm() begin Run(Report::"RX Rvw Fan NoMatch", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanAncestor_UsedPlain() begin Run(Report::"RX Rvw Fan Ancestor", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanAncestor_SelectionsForm() begin Run(Report::"RX Rvw Fan Ancestor", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanIntSiblings_UsedPlain() begin Run(Report::"RX Rvw Fan IntSiblings", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanIntSiblings_SelectionsForm() begin Run(Report::"RX Rvw Fan IntSiblings", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanMixed7_UsedPlain() begin Run(Report::"RX Rvw Fan Mixed7", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanMixed7_SelectionsForm() begin Run(Report::"RX Rvw Fan Mixed7", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanRenderExtraWord_UsedPlain() begin Run(Report::"RX Rvw Fan RenderExtraWord", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanRenderExtraWord_SelectionsForm() begin Run(Report::"RX Rvw Fan RenderExtraWord", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanRenderExtraRdlc_UsedPlain() begin Run(Report::"RX Rvw Fan RenderExtraRdlc", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanRenderExtraRdlc_SelectionsForm() begin Run(Report::"RX Rvw Fan RenderExtraRdlc", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure DeclTrigger_StatementPlain() begin Run(Report::"RX Rvw Decl Trigger", "RX Rvw Form"::Statement, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure DeclTrigger_StatementRecord() begin Run(Report::"RX Rvw Decl Trigger", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure DeclTrigger_UsedRecord() begin Run(Report::"RX Rvw Decl Trigger", "RX Rvw Form"::UsedRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure DeclVar_StatementPlain() begin Run(Report::"RX Rvw Decl Var", "RX Rvw Form"::Statement, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure DeclVar_StatementRecord() begin Run(Report::"RX Rvw Decl Var", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure DeclVar_UsedRecord() begin Run(Report::"RX Rvw Decl Var", "RX Rvw Form"::UsedRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_HeadUnfiltered() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadUnfiltered); end;
    [Test] procedure FanKidLink_SelectionsForm_HeadUnfiltered() begin Run(Report::"RX Rvw Fan KidLink", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadUnfiltered); end;
    [Test] procedure Decl_StatementRecord_HeadUnfiltered() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadUnfiltered); end;
    [Test] procedure Decl_UsedRecord_HeadUnfiltered() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::UsedRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadUnfiltered); end;
    [Test] procedure FanKidLink_SelectionsForm_ChildUnfiltered() begin Run(Report::"RX Rvw Fan KidLink", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::ChildUnfiltered); end;
    [Test] procedure FanKidLink_SelectionsForm_ChildFiltered() begin Run(Report::"RX Rvw Fan KidLink", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::ChildFiltered); end;
    [Test] procedure FanLegacy_UsedRecord() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedRecord, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_StatementPlain() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::Statement, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedRecord_Empty() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_StatementPlain_Empty() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::Statement, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_NoSetter() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::None, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_Empty() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_TenantGuid() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_TenantGuid() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_ClearedAfterGuid() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantThenEmpty, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_ClearedAfterGuid() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::TenantThenEmpty, "RX Rvw Stored"::None, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord_StoredRdlcCompany() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::RdlcCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredRdlcEmptyCompany() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::RdlcEmptyCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_StoredRdlcEmptyCompany() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::RdlcEmptyCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord_StoredRdlcEmptyCompany() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::RdlcEmptyCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord_StoredRdlcBoth() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::RdlcBoth, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredWordCompany() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::WordCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_StoredWordCompany() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::WordCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord_StoredWordCompany() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::WordCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredWordOtherCompany() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::WordOtherCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_StoredWordOtherCompany() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::WordOtherCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord_StoredWordOtherCompany() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::WordOtherCompany, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredTenantRow() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, "RX Rvw Stored"::TenantRow, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure FanLegacy_UsedPlain_StoredTenantRow() begin Run(Report::"RX Rvw Fan Legacy", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, "RX Rvw Stored"::TenantRow, "RX Rvw Rec"::HeadFiltered); end;
    [Test] procedure Decl_StatementRecord_StoredTenantRow() begin Run(Report::"RX Rvw Decl", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::TenantLayout, "RX Rvw Stored"::TenantRow, "RX Rvw Rec"::HeadFiltered); end;
}
