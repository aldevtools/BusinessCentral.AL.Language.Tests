// What BC does when only ReportManagement's integration events have listeners in a report run (al-runner 12693).
// Measured on BC 28.5.
// - A subscriber to a platform event that is bound during the printer name or paper tray event is called in the same run.
// - A run that reads no row raises the empty-report error; PrintOnlyIfDetail counts only a row whose child row is read.
// Go(report, route, rows of A, rows of B, bound before the run, binding event, bound during it, expected).
// Routes: 1 Report.Run, 2 RunModal, 3 Execute, 4 variable Run, 5 variable RunModal.
// Expected: the log of events and triggers, then ok, or ERR EMPTY for the empty-report error text.
// Not measured: order of GetFilename against the paper tray event; a subscriber bound by one that was itself bound
// during the event; two static subscribers of one codeunit; PrintOnlyIfDetail with skipped child rows; SaveAs routes.
codeunit 52290 "Test PNT Forward"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Go(R: Integer; Route: Integer; RowsA: Integer; RowsB: Integer; Bound: Text; BindAt: Text; Target: Text; Expected: Text)
    var
        A: Record "PNT Row";
        B: Record "PNT Row2";
        L: Codeunit "PNT Log";
        Actual: Text;
        Res: Text;
        I: Integer;
    begin
        L.UnbindAll();
        A.DeleteAll();
        B.DeleteAll();
        for I := 1 to RowsA do begin
            A.No := I;
            A.Insert();
        end;
        for I := 1 to RowsB do begin
            B.No := I;
            B.Insert();
        end;
        L.Setup(R, Route, BindAt, Target);
        Commit();
        L.BindList(Bound);
        if Codeunit.Run(Codeunit::"PNT Runner") then
            Res := 'ok'
        else
            Res := 'ERR ' + CopyStr(GetLastErrorText(), 1, 200);
        L.UnbindAll();
        Actual := L.Take() + '|' + Res;
        Expected := Expected.Replace('ERR EMPTY', 'ERR The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        if Expected <> Actual then
            Error('expected %1, got %2', Expected, Actual);
    end;

    // Bound before the run: which platform events does the route raise at all.
    [Test] procedure ctl_Setup() begin Go(60150, 1, 1, 0, 'fN+Setup', '', '', 'fN;Setup;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure ctl_Download() begin Go(60150, 1, 1, 0, 'fN+Download', '', '', 'fN;PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure ctl_Merger() begin Go(60150, 1, 1, 0, 'fN+Merger', '', '', 'fN;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure ctl_Strategy() begin Go(60150, 1, 1, 0, 'fN+Strategy', '', '', 'fN;Strategy;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure ctl_PrintReady() begin Go(60150, 1, 1, 0, 'fN+PrintReady', '', '', 'fN;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure ctl_DocReady() begin Go(60150, 1, 1, 0, 'fN+DocReady', '', '', 'fN;PRE;A<;A;A>;DocReady;POST|ok'); end;
    [Test] procedure ctlW_Setup() begin Go(60151, 1, 1, 0, 'fN+Setup', '', '', 'fN;Setup;PRE;A;POST|ok'); end;
    [Test] procedure ctlW_Download() begin Go(60151, 1, 1, 0, 'fN+Download', '', '', 'fN;PRE;A;Download;POST|ok'); end;
    [Test] procedure ctlW_Merger() begin Go(60151, 1, 1, 0, 'fN+Merger', '', '', 'fN;PRE;A;POST|ok'); end;
    [Test] procedure ctlW_Strategy() begin Go(60151, 1, 1, 0, 'fN+Strategy', '', '', 'fN;Strategy;PRE;A;POST|ok'); end;
    [Test] procedure ctlW_PrintReady() begin Go(60151, 1, 1, 0, 'fN+PrintReady', '', '', 'fN;PRE;A;POST|ok'); end;
    [Test] procedure ctlW_DocReady() begin Go(60151, 1, 1, 0, 'fN+DocReady', '', '', 'fN;PRE;A;DocReady;POST|ok'); end;
    [Test] procedure ctlW_fAll() begin Go(60151, 1, 1, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A;fR;fD;POST|ok'); end;
    // <binder><event>_<bound during it>; W = Word report.
    [Test] procedure loF_Setup() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'Setup', 'lo.F;bind;lo.TF;Setup;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_Download() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'Download', 'lo.F;bind;lo.TF;PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure loF_Merger() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'Merger', 'lo.F;bind;lo.TF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_Strategy() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'Strategy', 'lo.F;bind;lo.TF;Strategy;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_PrintReady() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'PrintReady', 'lo.F;bind;lo.TF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_DocReady() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'DocReady', 'lo.F;bind;lo.TF;PRE;A<;A;A>;DocReady;POST|ok'); end;
    [Test] procedure loF_fSetup() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'fSetup', 'lo.F;bind;lo.TF;fSetup;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_fDownload() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'fDownload', 'lo.F;bind;lo.TF;PRE;A<;A;A>;fDownload;POST|ok'); end;
    [Test] procedure loF_fMerger() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'fMerger', 'lo.F;bind;lo.TF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_fPrintReady() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'fPrintReady', 'lo.F;bind;lo.TF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_fDocReady() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'fDocReady', 'lo.F;bind;lo.TF;PRE;A<;A;A>;fDocReady;POST|ok'); end;
    [Test] procedure hiF_Setup() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'Setup', 'hi.F;bind;hi.TF;Setup;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure hiF_Download() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'Download', 'hi.F;bind;hi.TF;PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure hiF_Merger() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'Merger', 'hi.F;bind;hi.TF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure hiF_Strategy() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'Strategy', 'hi.F;bind;hi.TF;Strategy;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure hiF_PrintReady() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'PrintReady', 'hi.F;bind;hi.TF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure hiF_DocReady() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'DocReady', 'hi.F;bind;hi.TF;PRE;A<;A;A>;DocReady;POST|ok'); end;
    [Test] procedure hiF_fDocReady() begin Go(60150, 1, 1, 0, 'bHi', 'F', 'fDocReady', 'hi.F;bind;hi.TF;PRE;A<;A;A>;fDocReady;POST|ok'); end;
    [Test] procedure loTF_Setup() begin Go(60150, 1, 1, 0, 'bLo', 'TF', 'Setup', 'lo.F;lo.TF;bind;Setup;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loTF_Download() begin Go(60150, 1, 1, 0, 'bLo', 'TF', 'Download', 'lo.F;lo.TF;bind;PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure loTF_DocReady() begin Go(60150, 1, 1, 0, 'bLo', 'TF', 'DocReady', 'lo.F;lo.TF;bind;PRE;A<;A;A>;DocReady;POST|ok'); end;
    [Test] procedure loWF_Setup() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'Setup', 'lo.F;bind;lo.TF;Setup;PRE;A;POST|ok'); end;
    [Test] procedure loWF_Download() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'Download', 'lo.F;bind;lo.TF;PRE;A;Download;POST|ok'); end;
    [Test] procedure loWF_Merger() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'Merger', 'lo.F;bind;lo.TF;PRE;A;POST|ok'); end;
    [Test] procedure loWF_Strategy() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'Strategy', 'lo.F;bind;lo.TF;Strategy;PRE;A;POST|ok'); end;
    [Test] procedure loWF_PrintReady() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'PrintReady', 'lo.F;bind;lo.TF;PRE;A;POST|ok'); end;
    [Test] procedure loWF_DocReady() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'DocReady', 'lo.F;bind;lo.TF;PRE;A;DocReady;POST|ok'); end;
    [Test] procedure loWF_fMerger() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'fMerger', 'lo.F;bind;lo.TF;PRE;A;POST|ok'); end;
    [Test] procedure loWF_fDocReady() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'fDocReady', 'lo.F;bind;lo.TF;PRE;A;fDocReady;POST|ok'); end;

    // No row. <report>_<route>_<listeners>.
    [Test] procedure One_run_none() begin Go(60150, 1, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_run_fN() begin Go(60150, 1, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_run_fAll() begin Go(60150, 1, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_run_fN_GF() begin Go(60150, 1, 0, 0, 'fN+GF', '', '', 'fN;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_run_fN_OF() begin Go(60150, 1, 0, 0, 'fN+OF', '', '', 'fN;OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_modal_none() begin Go(60150, 2, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_modal_fN() begin Go(60150, 2, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_modal_fAll() begin Go(60150, 2, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_modal_fN_GF() begin Go(60150, 2, 0, 0, 'fN+GF', '', '', 'fN;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_modal_fN_OF() begin Go(60150, 2, 0, 0, 'fN+OF', '', '', 'fN;OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_exec_none() begin Go(60150, 3, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_exec_fN() begin Go(60150, 3, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_exec_fAll() begin Go(60150, 3, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_exec_fN_GF() begin Go(60150, 3, 0, 0, 'fN+GF', '', '', 'fN;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_exec_fN_OF() begin Go(60150, 3, 0, 0, 'fN+OF', '', '', 'fN;OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_exec_fN_rows() begin Go(60150, 3, 1, 0, 'fN', '', '', 'fN;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure One_var_none() begin Go(60150, 4, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_var_fN() begin Go(60150, 4, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_var_fAll() begin Go(60150, 4, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_var_fN_GF() begin Go(60150, 4, 0, 0, 'fN+GF', '', '', 'fN;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_var_fN_OF() begin Go(60150, 4, 0, 0, 'fN+OF', '', '', 'fN;OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_var_fN_rows() begin Go(60150, 4, 1, 0, 'fN', '', '', 'fN;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure One_varmodal_none() begin Go(60150, 5, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_varmodal_fN() begin Go(60150, 5, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure One_varmodal_fAll() begin Go(60150, 5, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Word_run_fN() begin Go(60151, 1, 0, 0, 'fN', '', '', 'fN;PRE|ERR EMPTY'); end;
    [Test] procedure Word_run_fAll() begin Go(60151, 1, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE|ERR EMPTY'); end;
    [Test] procedure Word_exec_fN() begin Go(60151, 3, 0, 0, 'fN', '', '', 'fN;PRE|ERR EMPTY'); end;
    [Test] procedure Word_var_fN() begin Go(60151, 4, 0, 0, 'fN', '', '', 'fN;PRE|ERR EMPTY'); end;
    [Test] procedure Two00_run_none() begin Go(60152, 1, 0, 0, '', '', '', 'PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_run_fN() begin Go(60152, 1, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_run_fAll() begin Go(60152, 1, 0, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_run_fN_OF() begin Go(60152, 1, 0, 0, 'fN+OF', '', '', 'fN;OF;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_modal_fN() begin Go(60152, 2, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_exec_fN() begin Go(60152, 3, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_var_fN() begin Go(60152, 4, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two00_varmodal_fN() begin Go(60152, 5, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>;B<;B>|ERR EMPTY'); end;
    [Test] procedure Two01_run_none() begin Go(60152, 1, 0, 1, '', '', '', 'PRE;A<;A>;B<;B;B>;POST|ok'); end;
    [Test] procedure Two01_run_fN() begin Go(60152, 1, 0, 1, 'fN', '', '', 'fN;PRE;A<;A>;B<;B;B>;POST|ok'); end;
    [Test] procedure Two01_modal_fN() begin Go(60152, 2, 0, 1, 'fN', '', '', 'fN;PRE;A<;A>;B<;B;B>;POST|ok'); end;
    [Test] procedure Two01_exec_fN() begin Go(60152, 3, 0, 1, 'fN', '', '', 'fN;PRE;A<;A>;B<;B;B>;POST|ok'); end;
    [Test] procedure Two01_var_fN() begin Go(60152, 4, 0, 1, 'fN', '', '', 'fN;PRE;A<;A>;B<;B;B>;POST|ok'); end;
    [Test] procedure Two10_run_fN() begin Go(60152, 1, 1, 0, 'fN', '', '', 'fN;PRE;A<;A;A>;B<;B>;POST|ok'); end;

    // PrintOnlyIfDetail. Alone: no child item. Detail<a><b>: rows of parent and child. Off: PrintOnlyIfDetail false.
    [Test] procedure Alone0_run_none() begin Go(60154, 1, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Alone0_run_fN() begin Go(60154, 1, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Alone0_modal_fN() begin Go(60154, 2, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Alone2_run_none() begin Go(60154, 1, 2, 0, '', '', '', 'PRE;A<;A;A;A>|ERR EMPTY'); end;
    [Test] procedure Alone2_run_fN() begin Go(60154, 1, 2, 0, 'fN', '', '', 'fN;PRE;A<;A;A;A>|ERR EMPTY'); end;
    [Test] procedure Alone2_run_fAll() begin Go(60154, 1, 2, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A;A;A>|ERR EMPTY'); end;
    [Test] procedure Alone2_modal_none() begin Go(60154, 2, 2, 0, '', '', '', 'PRE;A<;A;A;A>|ERR EMPTY'); end;
    [Test] procedure Alone2_modal_fN() begin Go(60154, 2, 2, 0, 'fN', '', '', 'fN;PRE;A<;A;A;A>|ERR EMPTY'); end;
    [Test] procedure Detail00_run_none() begin Go(60153, 1, 0, 0, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Detail00_run_fN() begin Go(60153, 1, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Detail02_run_none() begin Go(60153, 1, 0, 2, '', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Detail02_run_fN() begin Go(60153, 1, 0, 2, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Detail20_run_none() begin Go(60153, 1, 2, 0, '', '', '', 'PRE;A<;A;B<;B>;A;B<;B>;A>|ERR EMPTY'); end;
    [Test] procedure Detail20_run_fN() begin Go(60153, 1, 2, 0, 'fN', '', '', 'fN;PRE;A<;A;B<;B>;A;B<;B>;A>|ERR EMPTY'); end;
    [Test] procedure Detail20_run_fAll() begin Go(60153, 1, 2, 0, 'fAll', '', '', 'fN;fT;fS;PRE;A<;A;B<;B>;A;B<;B>;A>|ERR EMPTY'); end;
    [Test] procedure Detail20_modal_none() begin Go(60153, 2, 2, 0, '', '', '', 'PRE;A<;A;B<;B>;A;B<;B>;A>|ERR EMPTY'); end;
    [Test] procedure Detail20_modal_fN() begin Go(60153, 2, 2, 0, 'fN', '', '', 'fN;PRE;A<;A;B<;B>;A;B<;B>;A>|ERR EMPTY'); end;
    [Test] procedure Detail22_run_none() begin Go(60153, 1, 2, 2, '', '', '', 'PRE;A<;A;B<;B;B;B>;A;B<;B;B;B>;A>;POST|ok'); end;
    [Test] procedure Detail22_run_fN() begin Go(60153, 1, 2, 2, 'fN', '', '', 'fN;PRE;A<;A;B<;B;B;B>;A;B<;B;B;B>;A>;POST|ok'); end;
    [Test] procedure Detail22_modal_fN() begin Go(60153, 2, 2, 2, 'fN', '', '', 'fN;PRE;A<;A;B<;B;B;B>;A;B<;B;B;B>;A>;POST|ok'); end;
    [Test] procedure Off20_run_none() begin Go(60155, 1, 2, 0, '', '', '', 'PRE;A<;A;B<;B>;A;B<;B>;A>;POST|ok'); end;
    [Test] procedure Off20_run_fN() begin Go(60155, 1, 2, 0, 'fN', '', '', 'fN;PRE;A<;A;B<;B>;A;B<;B>;A>;POST|ok'); end;
    [Test] procedure Off00_run_fN() begin Go(60155, 1, 0, 0, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Off02_run_fN() begin Go(60155, 1, 0, 2, 'fN', '', '', 'fN;PRE;A<;A>|ERR EMPTY'); end;
}
