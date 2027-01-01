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
// codeunit; PrintOnlyIfDetail with skipped child rows; SaveAs routes; the payload values of GetFilename; a file name
// from a caption with a backslash after its last dot, or longer than 250 characters; SetRecord (reports have none).
// GetFilename arguments: Caption is the report's caption in the session language (object name without one). FileName is
// that caption with each '/' replaced by '_' and the text from its last dot replaced by the extension; empty stays empty.
// The record is passed only by a run that takes a record. A filter set on another report variable changes nothing.
// Routes also: 6/12/13 Run with a record (row 1, unfiltered, no row), 7/8/15 another variable holds SetTableView,
// 9/10/11 SetTableView on the running variable (row 1, unfiltered, no row), 14 Run in language 1031.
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
    // A report without triggers and with a request page default: its caption and file name, one row or none.
    local procedure Names(Id: Integer; Rows: Integer; Caption: Text; FileName: Text)
    var
        Tail: Text;
    begin
        Tail := '|ERR EMPTY';
        if Rows > 0 then
            Tail := StrSubstNo(';R(%1,application/pdf,No);D(%1,application/pdf,No)|ok', Id);
        Go(Id, 1, Rows, 0, 'pArgs', '', '', StrSubstNo('M(%1,Lay,No);S(0);GF(%1,%2,KEYS,.pdf,none,%3,No)', Id, Caption, FileName) + Tail);
    end;

    // A report without a caption, per route: PNT One (60150) or a Word report. Execute of a Word report has no S(0).
    local procedure Doc(Id: Integer; Route: Integer; Rows: Integer; Name: Text; RecordView: Text; Read: Boolean)
    var
        Setup: Text;
        Body: Text;
        Tail: Text;
    begin
        if (Route <> 3) or (Id = 60150) then
            Setup := 'S(0);';
        Body := 'PRE';
        if Id = 60150 then
            Body := 'PRE;A<';
        if Read then begin
            if Id = 60150 then
                Body += ';A;A>'
            else
                Body += ';A';
            Tail := StrSubstNo(';R(%1,application/pdf,No);D(%1,application/pdf,No);POST|ok', Id);
        end else begin
            if Id = 60150 then
                Body += ';A>';
            Tail := '|ERR EMPTY';
        end;
        Go(Id, Route, Rows, 0, 'pArgs', '', '', StrSubstNo('M(%1,Lay,No);', Id) + Setup +
            StrSubstNo('GF(%1,%2,KEYS,.pdf,%3,%2.pdf,No);', Id, Name, RecordView) + Body + Tail);
    end;

    [Test] procedure Args_W_run_0() begin Doc(60151, 1, 0, 'PNT Word', 'none', false); end;
    [Test] procedure Args_W_modal() begin Doc(60151, 2, 1, 'PNT Word', 'none', true); end;
    [Test] procedure Args_W_modal_0() begin Doc(60151, 2, 0, 'PNT Word', 'none', false); end;
    [Test] procedure Args_W_exec() begin Doc(60151, 3, 1, 'PNT Word', 'none', true); end;
    [Test] procedure Args_W_exec_0() begin Doc(60151, 3, 0, 'PNT Word', 'none', false); end;
    [Test] procedure Args_W_var() begin Doc(60151, 4, 1, 'PNT Word', 'none', true); end;
    [Test] procedure Args_W_var_0() begin Doc(60151, 4, 0, 'PNT Word', 'none', false); end;
    [Test] procedure Args_W_varmodal() begin Doc(60151, 5, 1, 'PNT Word', 'none', true); end;
    [Test] procedure Args_W_varmodal_0() begin Doc(60151, 5, 0, 'PNT Word', 'none', false); end;
    [Test] procedure Args_X_run_0() begin Doc(60158, 1, 0, 'PNT Word No Page', 'none', false); end;
    [Test] procedure Args_X_modal() begin Doc(60158, 2, 1, 'PNT Word No Page', 'none', true); end;
    [Test] procedure Args_X_modal_0() begin Doc(60158, 2, 0, 'PNT Word No Page', 'none', false); end;
    [Test] procedure Args_X_exec() begin Doc(60158, 3, 1, 'PNT Word No Page', 'none', true); end;
    [Test] procedure Args_X_exec_0() begin Doc(60158, 3, 0, 'PNT Word No Page', 'none', false); end;
    [Test] procedure Args_X_var() begin Doc(60158, 4, 1, 'PNT Word No Page', 'none', true); end;
    [Test] procedure Args_X_var_0() begin Doc(60158, 4, 0, 'PNT Word No Page', 'none', false); end;
    [Test] procedure Args_X_varmodal() begin Doc(60158, 5, 1, 'PNT Word No Page', 'none', true); end;
    [Test] procedure Args_X_varmodal_0() begin Doc(60158, 5, 0, 'PNT Word No Page', 'none', false); end;
    [Test] procedure Args_D_modal_0() begin Doc(60150, 2, 0, 'PNT One', 'none', false); end;
    [Test] procedure Args_D_exec_0() begin Doc(60150, 3, 0, 'PNT One', 'none', false); end;
    [Test] procedure Args_D_var_0() begin Doc(60150, 4, 0, 'PNT One', 'none', false); end;

    [Test] procedure Name_Cap_R() begin Names(60160, 1, 'Cap Only', 'Cap Only.pdf'); end;
    [Test] procedure Name_Cap_W() begin Names(60161, 1, 'Cap Only', 'Cap Only.pdf'); end;
    [Test] procedure Name_Cap_R_0() begin Names(60160, 0, 'Cap Only', 'Cap Only.pdf'); end;
    [Test] procedure Name_Cap_W_exec() begin Go(60161, 3, 1, 0, 'pArgs', '', '', 'M(60161,Lay,No);GF(60161,Cap Only,KEYS,.pdf,none,Cap Only.pdf,No);R(60161,application/pdf,No);D(60161,application/pdf,No)|ok'); end;
    [Test] procedure Name_Cap_R_record() begin Go(60160, 6, 1, 0, 'pArgs', '', '', 'M(60160,Lay,No);S(0);GF(60160,Cap Only,KEYS,.pdf,60150/VERSION(1) SORTING(Field1) WHERE(Field1=1(1)),Cap Only.pdf,No);R(60160,application/pdf,No);D(60160,application/pdf,No)|ok'); end;
    [Test] procedure Name_Cap_R_deu() begin Go(60160, 14, 1, 0, 'pArgs', '', '', 'M(60160,Lay,Nein);S(0);GF(60160,Cap Only,KEYS,.pdf,none,Cap Only.pdf,Nein);R(60160,application/pdf,Nein);D(60160,application/pdf,Nein)|ok'); end;
    [Test] procedure Name_ML1_R() begin Names(60162, 1, 'ML One', 'ML One.pdf'); end;
    [Test] procedure Name_ML1_W() begin Names(60163, 1, 'ML One', 'ML One.pdf'); end;
    [Test] procedure Name_ML1_R_0() begin Names(60162, 0, 'ML One', 'ML One.pdf'); end;
    [Test] procedure Name_ML1_R_deu() begin Go(60162, 14, 1, 0, 'pArgs', '', '', 'M(60162,Lay,Nein);S(0);GF(60162,ML One,KEYS,.pdf,none,ML One.pdf,Nein);R(60162,application/pdf,Nein);D(60162,application/pdf,Nein)|ok'); end;
    [Test] procedure Name_ML2_R() begin Names(60164, 1, 'ML Enu', 'ML Enu.pdf'); end;
    [Test] procedure Name_ML2_W() begin Names(60165, 1, 'ML Enu', 'ML Enu.pdf'); end;
    [Test] procedure Name_ML2_R_deu() begin Go(60164, 14, 1, 0, 'pArgs', '', '', 'M(60164,Lay,Nein);S(0);GF(60164,ML Deu,KEYS,.pdf,none,ML Deu.pdf,Nein);R(60164,application/pdf,Nein);D(60164,application/pdf,Nein)|ok'); end;
    [Test] procedure Name_ML2_W_deu() begin Go(60165, 14, 1, 0, 'pArgs', '', '', 'M(60165,Lay,Nein);S(0);GF(60165,ML Deu,KEYS,.pdf,none,ML Deu.pdf,Nein);R(60165,application/pdf,Nein);D(60165,application/pdf,Nein)|ok'); end;
    [Test] procedure Name_CapBad_R() begin Names(60166, 1, 'a/b\c:d*e?f"g<h>i|j&k.l', 'a_b\c:d*e?f"g<h>i|j&k.pdf'); end;
    [Test] procedure Name_CapBad_W() begin Names(60167, 1, 'a/b\c:d*e?f"g<h>i|j&k.l', 'a_b\c:d*e?f"g<h>i|j&k.pdf'); end;
    [Test] procedure Name_CapEnd_R() begin Names(60168, 1, ' Lead trail. ', ' Lead trail.pdf'); end;
    [Test] procedure Name_CapEnd_W() begin Names(60169, 1, ' Lead trail. ', ' Lead trail.pdf'); end;
    [Test] procedure Name_CapNone_R() begin Names(60170, 1, '', ''); end;
    [Test] procedure Name_CapNone_W() begin Names(60171, 1, '', ''); end;
    [Test] procedure Name_Slash_R() begin Names(60172, 1, 'PNT A/B R', 'PNT A_B R.pdf'); end;
    [Test] procedure Name_Slash_W() begin Names(60173, 1, 'PNT A/B W', 'PNT A_B W.pdf'); end;
    [Test] procedure Name_Colon_R() begin Names(60174, 1, 'PNT C:D R', 'PNT C:D R.pdf'); end;
    [Test] procedure Name_Colon_W() begin Names(60175, 1, 'PNT C:D W', 'PNT C:D W.pdf'); end;
    [Test] procedure Name_Quote_R() begin Names(60176, 1, 'PNT E"F R', 'PNT E"F R.pdf'); end;
    [Test] procedure Name_Quote_W() begin Names(60177, 1, 'PNT E"F W', 'PNT E"F W.pdf'); end;
    [Test] procedure Name_Amp_R() begin Names(60178, 1, 'PNT G&H R', 'PNT G&H R.pdf'); end;
    [Test] procedure Name_Amp_W() begin Names(60179, 1, 'PNT G&H W', 'PNT G&H W.pdf'); end;
    [Test] procedure Name_Dot_R() begin Names(60180, 1, 'PNT I.J R', 'PNT I.pdf'); end;
    [Test] procedure Name_Dot_W() begin Names(60181, 1, 'PNT I.J W', 'PNT I.pdf'); end;
    [Test] procedure Name_EndDot_R() begin Names(60182, 1, 'PNT K.R.', 'PNT K.R.pdf'); end;
    [Test] procedure Name_EndDot_W() begin Names(60183, 1, 'PNT K.W.', 'PNT K.W.pdf'); end;
    [Test] procedure Name_Space_R() begin Names(60184, 1, 'PNT SpR ', 'PNT SpR .pdf'); end;
    [Test] procedure Name_Space_W() begin Names(60185, 1, 'PNT SpW ', 'PNT SpW .pdf'); end;
    [Test] procedure Name_Many_R() begin Names(60186, 1, 'PNT \*?<>| R', 'PNT \*?<>| R.pdf'); end;
    [Test] procedure Name_Many_W() begin Names(60187, 1, 'PNT \*?<>| W', 'PNT \*?<>| W.pdf'); end;

    [Test] procedure View_Other2() begin Doc(60150, 7, 1, 'PNT One', 'none', true); end;
    [Test] procedure View_Other2_0() begin Doc(60150, 7, 0, 'PNT One', 'none', false); end;
    [Test] procedure View_OtherSame() begin Doc(60150, 8, 1, 'PNT One', 'none', true); end;
    [Test] procedure View_OtherSame_0() begin Doc(60150, 8, 0, 'PNT One', 'none', false); end;
    [Test] procedure View_OtherOpen() begin Doc(60150, 15, 1, 'PNT One', 'none', true); end;
    [Test] procedure View_OtherOpen_0() begin Doc(60150, 15, 0, 'PNT One', 'none', false); end;
    [Test] procedure View_Other2_W() begin Doc(60151, 7, 1, 'PNT Word', 'none', true); end;
    [Test] procedure View_Other2_W_0() begin Doc(60151, 7, 0, 'PNT Word', 'none', false); end;
    [Test] procedure View_Own() begin Doc(60150, 9, 1, 'PNT One', 'none', true); end;
    [Test] procedure View_Own_0() begin Doc(60150, 9, 0, 'PNT One', 'none', false); end;
    [Test] procedure View_OwnOpen() begin Doc(60150, 10, 1, 'PNT One', 'none', true); end;
    [Test] procedure View_OwnOpen_0() begin Doc(60150, 10, 0, 'PNT One', 'none', false); end;
    [Test] procedure View_OwnNone() begin Doc(60150, 11, 1, 'PNT One', 'none', false); end;
    [Test] procedure View_OwnNone_0() begin Doc(60150, 11, 0, 'PNT One', 'none', false); end;
    [Test] procedure View_Own_W() begin Doc(60151, 9, 1, 'PNT Word', 'none', true); end;
    [Test] procedure View_Own_W_0() begin Doc(60151, 9, 0, 'PNT Word', 'none', false); end;
    [Test] procedure View_Rec() begin Doc(60150, 6, 1, 'PNT One', '60150/VERSION(1) SORTING(Field1) WHERE(Field1=1(1))', true); end;
    [Test] procedure View_Rec_0() begin Doc(60150, 6, 0, 'PNT One', '60150/VERSION(1) SORTING(Field1) WHERE(Field1=1(1))', false); end;
    [Test] procedure View_RecOpen() begin Doc(60150, 12, 1, 'PNT One', '60150/VERSION(1) SORTING(Field1)', true); end;
    [Test] procedure View_RecOpen_0() begin Doc(60150, 12, 0, 'PNT One', '60150/VERSION(1) SORTING(Field1)', false); end;
    [Test] procedure View_RecNone() begin Doc(60150, 13, 1, 'PNT One', '60150/VERSION(1) SORTING(Field1) WHERE(Field1=1(99))', false); end;
    [Test] procedure View_RecNone_0() begin Doc(60150, 13, 0, 'PNT One', '60150/VERSION(1) SORTING(Field1) WHERE(Field1=1(99))', false); end;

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
