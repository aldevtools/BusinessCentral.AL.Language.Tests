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
// Results (local observation on BC 27.5, 28.5 and 29.0; identical on all three): 77 of the 91 cells of the matrix replace the body's
//   rgba(1,2,3,1) with rgb(1, 2, 3): every report of RxRvwFixtures.al under the forms above, the RecordRef of the head table (filtered
//   to a row or unfiltered) or of the only table of a one-item report, every stored state that does not select the RDLC layout, and
//   a temporary tenant layout. The other 14 cells raise on BC (a RecordRef of a table that no data item of the report reads; a head
//   filtered to a row that does not exist; a stored RDLC row of the company, alone or with the empty-company row, on a report with no
//   RDLC layout; the five cells of the answer used among them return false instead of raising) and are not part of this file.
// Not measured: more than the 21 reports; Email Message.Create with Sanitize; a stored Report Layout Selection row of a report that has an
//   RDLC layout.
// BC versions: 27 - 29

codeunit 96896 "RX Rvw Body Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    // Rows(2), the stored state, the temporary selection, the save in the form with the record reference, and the check of the body.
    local procedure Run(ReportId: Integer; Form: Integer; Temp: Integer; Stored: Integer; Rec: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Got: Text;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.Store(ReportId, Stored);
        Lib.SetTemp(ReportId, Temp);
        Lib.Save(ReportId, Form, Rec, TempBlob);
        Got := Lib.Body(TempBlob);
        if (StrPos(Got, 'rgb(1, 2, 3)') = 0) or (StrPos(Got, 'rgba(1,2,3,1)') > 0) then
            Error('RX Rvw body not replaced: length %1, rgba(1,2,3,1) %2, rgb(1, 2, 3) %3', StrLen(Got), StrPos(Got, 'rgba(1,2,3,1)'), StrPos(Got, 'rgb(1, 2, 3)'));
        Lib.Cleanup(ReportId);
    end;

    [Test] procedure PcLegacy_UsedPlain() begin Run(Report::"RX Rvw PC Legacy", 0, 0, 0, 0); end;
    [Test] procedure PcLegacy_SelectionsForm() begin Run(Report::"RX Rvw PC Legacy", 2, 2, 0, 0); end;
    [Test] procedure FanLegacy_UsedPlain() begin Run(Report::"RX Rvw Fan Legacy", 0, 0, 0, 0); end;
    [Test] procedure FanLegacy_SelectionsForm() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 0, 0); end;
    [Test] procedure PcRender_SelectionsForm() begin Run(Report::"RX Rvw PC Render", 2, 2, 0, 0); end;
    [Test] procedure FanRender_UsedPlain() begin Run(Report::"RX Rvw Fan Render", 0, 0, 0, 0); end;
    [Test] procedure FanRender_SelectionsForm() begin Run(Report::"RX Rvw Fan Render", 2, 2, 0, 0); end;
    [Test] procedure Decl_StatementPlain() begin Run(Report::"RX Rvw Decl", 1, 1, 0, 0); end;
    [Test] procedure Decl_StatementRecord() begin Run(Report::"RX Rvw Decl", 2, 1, 0, 0); end;
    [Test] procedure Decl_UsedRecord() begin Run(Report::"RX Rvw Decl", 3, 1, 0, 0); end;
    [Test] procedure Decl_UsedPlain() begin Run(Report::"RX Rvw Decl", 0, 1, 0, 0); end;
    [Test] procedure PcChildTrigger_UsedPlain() begin Run(Report::"RX Rvw PC ChildTrigger", 0, 0, 0, 0); end;
    [Test] procedure PcChildTrigger_SelectionsForm() begin Run(Report::"RX Rvw PC ChildTrigger", 2, 2, 0, 0); end;
    [Test] procedure PcChildVar_UsedPlain() begin Run(Report::"RX Rvw PC ChildVar", 0, 0, 0, 0); end;
    [Test] procedure PcChildVar_SelectionsForm() begin Run(Report::"RX Rvw PC ChildVar", 2, 2, 0, 0); end;
    [Test] procedure FanLineTrigger_UsedPlain() begin Run(Report::"RX Rvw Fan LineTrigger", 0, 0, 0, 0); end;
    [Test] procedure FanLineTrigger_SelectionsForm() begin Run(Report::"RX Rvw Fan LineTrigger", 2, 2, 0, 0); end;
    [Test] procedure FanHeadTrigger_UsedPlain() begin Run(Report::"RX Rvw Fan HeadTrigger", 0, 0, 0, 0); end;
    [Test] procedure FanHeadTrigger_SelectionsForm() begin Run(Report::"RX Rvw Fan HeadTrigger", 2, 2, 0, 0); end;
    [Test] procedure FanLineVar_UsedPlain() begin Run(Report::"RX Rvw Fan LineVar", 0, 0, 0, 0); end;
    [Test] procedure FanLineVar_SelectionsForm() begin Run(Report::"RX Rvw Fan LineVar", 2, 2, 0, 0); end;
    [Test] procedure FanHeadVar_UsedPlain() begin Run(Report::"RX Rvw Fan HeadVar", 0, 0, 0, 0); end;
    [Test] procedure FanHeadVar_SelectionsForm() begin Run(Report::"RX Rvw Fan HeadVar", 2, 2, 0, 0); end;
    [Test] procedure FanAltLink_UsedPlain() begin Run(Report::"RX Rvw Fan AltLink", 0, 0, 0, 0); end;
    [Test] procedure FanAltLink_SelectionsForm() begin Run(Report::"RX Rvw Fan AltLink", 2, 2, 0, 0); end;
    [Test] procedure FanKidLink_UsedPlain() begin Run(Report::"RX Rvw Fan KidLink", 0, 0, 0, 0); end;
    [Test] procedure FanKidLink_SelectionsForm() begin Run(Report::"RX Rvw Fan KidLink", 2, 2, 0, 0); end;
    [Test] procedure FanNoMatch_UsedPlain() begin Run(Report::"RX Rvw Fan NoMatch", 0, 0, 0, 0); end;
    [Test] procedure FanNoMatch_SelectionsForm() begin Run(Report::"RX Rvw Fan NoMatch", 2, 2, 0, 0); end;
    [Test] procedure FanAncestor_UsedPlain() begin Run(Report::"RX Rvw Fan Ancestor", 0, 0, 0, 0); end;
    [Test] procedure FanAncestor_SelectionsForm() begin Run(Report::"RX Rvw Fan Ancestor", 2, 2, 0, 0); end;
    [Test] procedure FanIntSiblings_UsedPlain() begin Run(Report::"RX Rvw Fan IntSiblings", 0, 0, 0, 0); end;
    [Test] procedure FanIntSiblings_SelectionsForm() begin Run(Report::"RX Rvw Fan IntSiblings", 2, 2, 0, 0); end;
    [Test] procedure FanMixed7_UsedPlain() begin Run(Report::"RX Rvw Fan Mixed7", 0, 0, 0, 0); end;
    [Test] procedure FanMixed7_SelectionsForm() begin Run(Report::"RX Rvw Fan Mixed7", 2, 2, 0, 0); end;
    [Test] procedure FanRenderExtraWord_UsedPlain() begin Run(Report::"RX Rvw Fan RenderExtraWord", 0, 0, 0, 0); end;
    [Test] procedure FanRenderExtraWord_SelectionsForm() begin Run(Report::"RX Rvw Fan RenderExtraWord", 2, 2, 0, 0); end;
    [Test] procedure FanRenderExtraRdlc_UsedPlain() begin Run(Report::"RX Rvw Fan RenderExtraRdlc", 0, 0, 0, 0); end;
    [Test] procedure FanRenderExtraRdlc_SelectionsForm() begin Run(Report::"RX Rvw Fan RenderExtraRdlc", 2, 2, 0, 0); end;
    [Test] procedure DeclTrigger_StatementPlain() begin Run(Report::"RX Rvw Decl Trigger", 1, 1, 0, 0); end;
    [Test] procedure DeclTrigger_StatementRecord() begin Run(Report::"RX Rvw Decl Trigger", 2, 1, 0, 0); end;
    [Test] procedure DeclTrigger_UsedRecord() begin Run(Report::"RX Rvw Decl Trigger", 3, 1, 0, 0); end;
    [Test] procedure DeclVar_StatementPlain() begin Run(Report::"RX Rvw Decl Var", 1, 1, 0, 0); end;
    [Test] procedure DeclVar_StatementRecord() begin Run(Report::"RX Rvw Decl Var", 2, 1, 0, 0); end;
    [Test] procedure DeclVar_UsedRecord() begin Run(Report::"RX Rvw Decl Var", 3, 1, 0, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_HeadUnfiltered() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 0, 1); end;
    [Test] procedure FanKidLink_SelectionsForm_HeadUnfiltered() begin Run(Report::"RX Rvw Fan KidLink", 2, 2, 0, 1); end;
    [Test] procedure Decl_StatementRecord_HeadUnfiltered() begin Run(Report::"RX Rvw Decl", 2, 1, 0, 1); end;
    [Test] procedure Decl_UsedRecord_HeadUnfiltered() begin Run(Report::"RX Rvw Decl", 3, 1, 0, 1); end;
    [Test] procedure FanKidLink_SelectionsForm_ChildUnfiltered() begin Run(Report::"RX Rvw Fan KidLink", 2, 2, 0, 2); end;
    [Test] procedure FanKidLink_SelectionsForm_ChildFiltered() begin Run(Report::"RX Rvw Fan KidLink", 2, 2, 0, 3); end;
    [Test] procedure FanLegacy_UsedRecord() begin Run(Report::"RX Rvw Fan Legacy", 3, 0, 0, 0); end;
    [Test] procedure FanLegacy_StatementPlain() begin Run(Report::"RX Rvw Fan Legacy", 1, 0, 0, 0); end;
    [Test] procedure FanLegacy_UsedRecord_Empty() begin Run(Report::"RX Rvw Fan Legacy", 3, 2, 0, 0); end;
    [Test] procedure FanLegacy_StatementPlain_Empty() begin Run(Report::"RX Rvw Fan Legacy", 1, 2, 0, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_NoSetter() begin Run(Report::"RX Rvw Fan Legacy", 2, 0, 0, 0); end;
    [Test] procedure FanLegacy_UsedPlain_NoSetter() begin Run(Report::"RX Rvw Fan Legacy", 0, 0, 0, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_Empty() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 0, 0); end;
    [Test] procedure FanLegacy_UsedPlain_Empty() begin Run(Report::"RX Rvw Fan Legacy", 0, 2, 0, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_TenantGuid() begin Run(Report::"RX Rvw Fan Legacy", 2, 1, 0, 0); end;
    [Test] procedure FanLegacy_UsedPlain_TenantGuid() begin Run(Report::"RX Rvw Fan Legacy", 0, 1, 0, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_ClearedAfterGuid() begin Run(Report::"RX Rvw Fan Legacy", 2, 3, 0, 0); end;
    [Test] procedure FanLegacy_UsedPlain_ClearedAfterGuid() begin Run(Report::"RX Rvw Fan Legacy", 0, 3, 0, 0); end;
    [Test] procedure Decl_StatementRecord_StoredRdlcCompany() begin Run(Report::"RX Rvw Decl", 2, 1, 1, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredRdlcEmptyCompany() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 2, 0); end;
    [Test] procedure FanLegacy_UsedPlain_StoredRdlcEmptyCompany() begin Run(Report::"RX Rvw Fan Legacy", 0, 0, 2, 0); end;
    [Test] procedure Decl_StatementRecord_StoredRdlcEmptyCompany() begin Run(Report::"RX Rvw Decl", 2, 1, 2, 0); end;
    [Test] procedure Decl_StatementRecord_StoredRdlcBoth() begin Run(Report::"RX Rvw Decl", 2, 1, 3, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredWordCompany() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 4, 0); end;
    [Test] procedure FanLegacy_UsedPlain_StoredWordCompany() begin Run(Report::"RX Rvw Fan Legacy", 0, 0, 4, 0); end;
    [Test] procedure Decl_StatementRecord_StoredWordCompany() begin Run(Report::"RX Rvw Decl", 2, 1, 4, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredWordOtherCompany() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 5, 0); end;
    [Test] procedure FanLegacy_UsedPlain_StoredWordOtherCompany() begin Run(Report::"RX Rvw Fan Legacy", 0, 0, 5, 0); end;
    [Test] procedure Decl_StatementRecord_StoredWordOtherCompany() begin Run(Report::"RX Rvw Decl", 2, 1, 5, 0); end;
    [Test] procedure FanLegacy_SelectionsForm_StoredTenantRow() begin Run(Report::"RX Rvw Fan Legacy", 2, 2, 6, 0); end;
    [Test] procedure FanLegacy_UsedPlain_StoredTenantRow() begin Run(Report::"RX Rvw Fan Legacy", 0, 0, 6, 0); end;
    [Test] procedure Decl_StatementRecord_StoredTenantRow() begin Run(Report::"RX Rvw Decl", 2, 1, 6, 0); end;
}
