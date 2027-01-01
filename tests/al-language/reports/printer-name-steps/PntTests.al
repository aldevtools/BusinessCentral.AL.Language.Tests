// What BC does when only ReportManagement's integration events have listeners in a report run (al-runner 12693).
// Measured on BC 28.5.
// - A subscriber to a platform event that is bound during the printer name or paper tray event is called in the same run.
// - A run that reads no row raises the empty-report error; PrintOnlyIfDetail counts only a row whose child row is read.
// Go(report, route, rows of A, rows of B, bound before the run, binding event, bound during it, expected).
// Routes: 1 Report.Run, 2 RunModal, 3 Execute, 4 variable Run, 5 variable RunModal.
// Expected: the log of events and triggers, then ok, or ERR EMPTY for the empty-report error text.
// - Order: printer name, paper tray, merge strategy, SetupPrinters, GetFilename, OnPreReport. Execute of a Word report
//   raises no SetupPrinters.
// Not measured: a subscriber bound by one that was itself bound during the event; two static subscribers of one
// codeunit; PrintOnlyIfDetail with skipped child rows; SaveAs routes; the payload values of GetFilename; the caption
// argument of a report with a Caption property.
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
        // KEYS: the names in the ObjectPayload of OnGetFilename, in order.
        Expected := Expected.Replace('KEYS', 'filterviews version objectname objectid documenttype invokedby invokeddatetime companyname printername duplex color defaultcopies papertray intent layoutmodel layoutname layoutmimetype layoutapplicationid reportrunid');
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

    // All_<report>_<route>_<rows>: a listener on every platform event. Reports: D = default UseRequestPage, N = UseRequestPage
    // false, W = Word with the default, X = Word with UseRequestPage false.
    [Test] procedure All_D_run_1() begin Go(60150, 1, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure All_D_modal_1() begin Go(60150, 2, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure All_D_exec_1() begin Go(60150, 3, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure All_D_var_1() begin Go(60150, 4, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure All_D_varmodal_1() begin Go(60150, 5, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure All_D_record_1() begin Go(60150, 6, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure All_D_run_0() begin Go(60150, 1, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure All_D_modal_0() begin Go(60150, 2, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure All_D_exec_0() begin Go(60150, 3, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure All_D_var_0() begin Go(60150, 4, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure All_D_varmodal_0() begin Go(60150, 5, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure All_D_record_0() begin Go(60150, 6, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure All_N_run_1() begin Go(60157, 1, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_N_modal_1() begin Go(60157, 2, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_N_exec_1() begin Go(60157, 3, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_N_var_1() begin Go(60157, 4, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_N_varmodal_1() begin Go(60157, 5, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_N_run_0() begin Go(60157, 1, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_N_modal_0() begin Go(60157, 2, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_N_exec_0() begin Go(60157, 3, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_N_var_0() begin Go(60157, 4, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_N_varmodal_0() begin Go(60157, 5, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_W_run_1() begin Go(60151, 1, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_W_modal_1() begin Go(60151, 2, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_W_exec_1() begin Go(60151, 3, 1, 0, 'pAll', '', '', 'N;T;M;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_W_var_1() begin Go(60151, 4, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_W_varmodal_1() begin Go(60151, 5, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_W_run_0() begin Go(60151, 1, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_W_modal_0() begin Go(60151, 2, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_W_exec_0() begin Go(60151, 3, 0, 0, 'pAll', '', '', 'N;T;M;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_W_var_0() begin Go(60151, 4, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_W_varmodal_0() begin Go(60151, 5, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_X_run_1() begin Go(60158, 1, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_X_modal_1() begin Go(60158, 2, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_X_exec_1() begin Go(60158, 3, 1, 0, 'pAll', '', '', 'N;T;M;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_X_var_1() begin Go(60158, 4, 1, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE;A;R;D;POST|ok'); end;
    [Test] procedure All_X_run_0() begin Go(60158, 1, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_X_modal_0() begin Go(60158, 2, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;
    [Test] procedure All_X_var_0() begin Go(60158, 4, 0, 0, 'pAll', '', '', 'N;T;M;S;GF;PRE|ERR EMPTY'); end;

    // Fwd_: a listener on every forward of ReportManagement instead.
    [Test] procedure Fwd_D_run_1() begin Go(60150, 1, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A<;A;A>;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_D_modal_1() begin Go(60150, 2, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A<;A;A>;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_D_exec_1() begin Go(60150, 3, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A<;A;A>;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_D_var_1() begin Go(60150, 4, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A<;A;A>;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_D_varmodal_1() begin Go(60150, 5, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A<;A;A>;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_D_run_0() begin Go(60150, 1, 0, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Fwd_N_run_1() begin Go(60157, 1, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_N_run_0() begin Go(60157, 1, 0, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE|ERR EMPTY'); end;
    [Test] procedure Fwd_W_run_1() begin Go(60151, 1, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A;fR;fD;POST|ok'); end;
    [Test] procedure Fwd_X_run_1() begin Go(60158, 1, 1, 0, 'fAll+OF', '', '', 'fN;fT;fS;OF;PRE;A;fR;fD;POST|ok'); end;

    // Only_<listener>_<report>_<rows>: nobody listens to another event.
    [Test] procedure Only_Strategy_D_1() begin Go(60150, 1, 1, 0, 'Strategy', '', '', 'Strategy;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure Only_Setup_D_1() begin Go(60150, 1, 1, 0, 'Setup', '', '', 'Setup;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure Only_DocReady_D_1() begin Go(60150, 1, 1, 0, 'DocReady', '', '', 'PRE;A<;A;A>;DocReady;POST|ok'); end;
    [Test] procedure Only_fDocReady_D_1() begin Go(60150, 1, 1, 0, 'fDocReady', '', '', 'PRE;A<;A;A>;fDocReady;POST|ok'); end;
    [Test] procedure Only_Download_D_1() begin Go(60150, 1, 1, 0, 'Download', '', '', 'PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure Only_GF_D_1() begin Go(60150, 1, 1, 0, 'GF', '', '', 'GF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure Only_OF_D_1() begin Go(60150, 1, 1, 0, 'OF', '', '', 'OF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure Only_GF_D_0() begin Go(60150, 1, 0, 0, 'GF', '', '', 'GF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Only_OF_D_0() begin Go(60150, 1, 0, 0, 'OF', '', '', 'OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Only_Download_D_0() begin Go(60150, 1, 0, 0, 'Download', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Only_DocReady_D_0() begin Go(60150, 1, 0, 0, 'DocReady', '', '', 'PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Only_GF_N_1() begin Go(60157, 1, 1, 0, 'GF', '', '', 'GF;PRE;A;POST|ok'); end;
    [Test] procedure Only_OF_N_1() begin Go(60157, 1, 1, 0, 'OF', '', '', 'OF;PRE;A;POST|ok'); end;
    [Test] procedure Only_GF_W_1() begin Go(60151, 1, 1, 0, 'GF', '', '', 'GF;PRE;A;POST|ok'); end;

    // Args_<report>_<route>: what BC passes. Set_, Add_: what a subscriber's answer changes.
    [Test] procedure Args_D_run() begin Go(60150, 1, 1, 0, 'pArgs', '', '', 'M(60150,Lay,No);S(0);GF(60150,PNT One,KEYS,.pdf,none,PNT One.pdf,No);PRE;A<;A;A>;R(60150,application/pdf,No);D(60150,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_D_modal() begin Go(60150, 2, 1, 0, 'pArgs', '', '', 'M(60150,Lay,No);S(0);GF(60150,PNT One,KEYS,.pdf,none,PNT One.pdf,No);PRE;A<;A;A>;R(60150,application/pdf,No);D(60150,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_D_exec() begin Go(60150, 3, 1, 0, 'pArgs', '', '', 'M(60150,Lay,No);S(0);GF(60150,PNT One,KEYS,.pdf,none,PNT One.pdf,No);PRE;A<;A;A>;R(60150,application/pdf,No);D(60150,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_D_var() begin Go(60150, 4, 1, 0, 'pArgs', '', '', 'M(60150,Lay,No);S(0);GF(60150,PNT One,KEYS,.pdf,none,PNT One.pdf,No);PRE;A<;A;A>;R(60150,application/pdf,No);D(60150,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_D_record() begin Go(60150, 6, 1, 0, 'pArgs', '', '', 'M(60150,Lay,No);S(0);GF(60150,PNT One,KEYS,.pdf,60150/VERSION(1) SORTING(Field1) WHERE(Field1=1(1)),PNT One.pdf,No);PRE;A<;A;A>;R(60150,application/pdf,No);D(60150,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_N_run() begin Go(60157, 1, 1, 0, 'pArgs', '', '', 'M(60157,Lay,No);S(0);GF(60157,PNT No Page,KEYS,.pdf,none,PNT No Page.pdf,No);PRE;A;R(60157,application/pdf,No);D(60157,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_W_run() begin Go(60151, 1, 1, 0, 'pArgs', '', '', 'M(60151,Lay,No);S(0);GF(60151,PNT Word,KEYS,.pdf,none,PNT Word.pdf,No);PRE;A;R(60151,application/pdf,No);D(60151,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_X_run() begin Go(60158, 1, 1, 0, 'pArgs', '', '', 'M(60158,Lay,No);S(0);GF(60158,PNT Word No Page,KEYS,.pdf,none,PNT Word No Page.pdf,No);PRE;A;R(60158,application/pdf,No);D(60158,application/pdf,No);POST|ok'); end;
    [Test] procedure Args_D_run_0() begin Go(60150, 1, 0, 0, 'pArgs', '', '', 'M(60150,Lay,No);S(0);GF(60150,PNT One,KEYS,.pdf,none,PNT One.pdf,No);PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Set_File_1() begin Go(60150, 1, 1, 0, 'GFset+Download', '', '', 'GFset;PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure Set_File_0() begin Go(60150, 1, 0, 0, 'GFset', '', '', 'GFset;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure Add_Printer_1() begin Go(60150, 1, 1, 0, 'SetupAdd+Download', '', '', 'Sadd;PRE;A<;A;A>;Download;POST|ok'); end;
    [Test] procedure Add_Printer_0() begin Go(60150, 1, 0, 0, 'SetupAdd', '', '', 'Sadd;PRE;A<;A>|ERR EMPTY'); end;

    // Bound while the printer name, paper tray or file name event runs.
    [Test] procedure loF_GF() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'GF', 'lo.F;bind;lo.TF;GF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_OF() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'OF', 'lo.F;bind;lo.TF;OF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loTF_GF() begin Go(60150, 1, 1, 0, 'bLo', 'TF', 'GF', 'lo.F;lo.TF;bind;GF;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loTF_OF_0() begin Go(60150, 1, 0, 0, 'bLo', 'TF', 'OF', 'lo.F;lo.TF;bind;OF;PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure loF_SetupArg() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'SetupArg', 'lo.F;bind;lo.TF;S(0);PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_SetupArg_0() begin Go(60150, 1, 0, 0, 'bLo', 'F', 'SetupArg', 'lo.F;bind;lo.TF;S(0);PRE;A<;A>|ERR EMPTY'); end;
    [Test] procedure loF_SetupAdd() begin Go(60150, 1, 1, 0, 'bLo', 'F', 'SetupAdd', 'lo.F;bind;lo.TF;Sadd;PRE;A<;A;A>;POST|ok'); end;
    [Test] procedure loF_SetupArg_N() begin Go(60157, 1, 1, 0, 'bLo', 'F', 'SetupArg', 'lo.F;bind;lo.TF;S(0);PRE;A;POST|ok'); end;
    [Test] procedure loF_SetupArg_W() begin Go(60151, 1, 1, 0, 'bLo', 'F', 'SetupArg', 'lo.F;bind;lo.TF;S(0);PRE;A;POST|ok'); end;
    [Test] procedure fileOF_fAll() begin Go(60150, 1, 1, 0, 'bOF', 'OF', 'fAll', 'bo.OF;bind;PRE;A<;A;A>;fR;fD;POST|ok'); end;
    [Test] procedure fileOF_pAll() begin Go(60150, 1, 1, 0, 'bOF', 'OF', 'pAll', 'bo.OF;bind;GF;PRE;A<;A;A>;R;D;POST|ok'); end;
    [Test] procedure fileOF_pAll_0() begin Go(60150, 1, 0, 0, 'bOF', 'OF', 'pAll', 'bo.OF;bind;GF;PRE;A<;A>|ERR EMPTY'); end;
}
