// With which filter group and filters the data item of a SaveValues report starts: the group that is active on it at the store
// and at the start, set by OnInitReport, a procedure, OnOpenPage, OnPreReport or the caller's SetTableView.
// The cells run with the request page (_P) and by Report.RunModal with it (_SP).
// Generated from cells measured on a real Business Central 28.5 (BC on Linux). Each expected value is the text that build
// logged for the data item of this report.
// A test is named <who set the group>_<group>_<what the store held>_<how the report runs>. StoreP / StoreL clear the
// saved values of the report and then store a run.
// Fixtures used: RPTSaveValuesActiveGroupFixtures.al, Probe Observer (codeunit 69160).
codeunit 88188 "RPT SVS Group Page Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Page Grp Log";
        Storing: Boolean;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[];page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', 'G');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[Grp: 2];page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('GS', '');
        Commit();
        Rep.RunModal();
        Show('page A[|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', 'GS');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[];page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('G', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('', 'G');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[Grp: 2];page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('GS', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_V_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('V');
        Log.Code('', 'GS');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];page A[3..5|];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', 'G');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[Grp: 2];page A[3..5|];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('GS', '');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', 'GS');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G3_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 3[];page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G3_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G3', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 3 [];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitProc_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 2[];after 3[];page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitRead_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('x');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 2[];after 2[];page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure View_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure View_GF_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.RunModal();
        Show('page A[2..5|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ViewProc_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[];page A[2..5|];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ViewInit_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.RunModal();
        Show('page A[2..5|];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticInit_G_N_SP()
    begin
        StoreP('');
        Log.Code('G', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticPre_G_N_SP()
    begin
        StoreP('');
        Log.Code('', 'G');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticInit_GS_N_SP()
    begin
        StoreP('');
        Log.Code('GS', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticPre_GS_N_SP()
    begin
        StoreP('');
        Log.Code('', 'GS');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G3_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 3[];page A[3..5|];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G3_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G3', '');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 3 [No.: 3..5];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitProc_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 2[No.: 3..5];after 3[];page A[3..5|];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitRead_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('x');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 2[No.: 3..5];after 2[No.: 3..5];page A[3..5|];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure View_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure View_GF_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.RunModal();
        Show('page A[2..5|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ViewProc_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];page A[2..5|];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ViewInit_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.RunModal();
        Show('page A[2..5|];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticInit_G_F_SP()
    begin
        StoreP('F');
        Log.Code('G', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[3..5|];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticPre_G_F_SP()
    begin
        StoreP('F');
        Log.Code('', 'G');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[3..5|];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticInit_GS_F_SP()
    begin
        StoreP('F');
        Log.Code('GS', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[3..5|];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticPre_GS_F_SP()
    begin
        StoreP('F');
        Log.Code('', 'GS');
        Commit();
        Report.RunModal(Report::"RPT SVS Page Grp Processing", true);
        Show('page A[3..5|];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_IG_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('IG');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_IGS_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('IGS');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|2];A pre group 0 [Grp: 2];A set group 0 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_WG_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('WG');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_WGF_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('WGF');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G0_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G', 'G0');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G0_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[];page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G3_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G', 'G3');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G3_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 2[];page A[|];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Open_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.SetOpen('G');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcOpen_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.SetOpen('G');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 3[];page A[|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitOpen_G0_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Log.SetOpen('G0');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPre_G0_G_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', 'G0');
        Log.SetOpen('G');
        Commit();
        Rep.RunModal();
        Show('page A[|];prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Open_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.SetOpen('GS');
        Commit();
        Rep.RunModal();
        Show('page A[|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcOpen_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.SetOpen('GS');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[];after 3[];page A[|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitOpen_G0_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('GS', '');
        Log.SetOpen('G0');
        Commit();
        Rep.RunModal();
        Show('page A[|2];A pre group 0 [];A set group 0 [No.: 4..6];a5;A filters0 [No.: 4..6];A filters2 [Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPre_G0_GS_N_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('');
        Log.Code('', 'G0');
        Log.SetOpen('GS');
        Commit();
        Rep.RunModal();
        Show('page A[|2];prereport 2[Grp: 2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G0_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G', 'G0');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G0_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];page A[3..5|];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G3_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G', 'G3');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G3_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];page A[3..5|];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Open_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.SetOpen('G');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;A filters0 [No.: 3..5];A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcOpen_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.SetOpen('G');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 3[];page A[3..5|];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;A filters0 [No.: 3..5];A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitOpen_G0_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Log.SetOpen('G0');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;A filters0 [No.: 4..6];A filters2 [No.: 3..5];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPre_G0_G_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', 'G0');
        Log.SetOpen('G');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;A filters0 [No.: 3..5];A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Open_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.SetOpen('GS');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 3..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcOpen_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.SetOpen('GS');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 3[];page A[3..5|2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 3..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitOpen_G0_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('GS', '');
        Log.SetOpen('G0');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;A filters0 [No.: 4..6];A filters2 [No.: 3..5];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPre_G0_GS_F_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('F');
        Log.Code('', 'G0');
        Log.SetOpen('GS');
        Commit();
        Rep.RunModal();
        Show('page A[3..5|2];prereport 2[Grp: 2];A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 3..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_OG_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('OG');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_OGS_P()
    var
        Rep: Report "RPT SVS Page Grp Processing";
    begin
        StoreP('OGS');
        Log.Code('', '');
        Commit();
        Rep.RunModal();
        Show('page A[|2];A pre group 0 [Grp: 2];A set group 0 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 4..6, Grp: 2];');
    end;

    local procedure Show(Expected: Text)
    begin
        Obs.Observe('log', Log.Take());
        Obs.Expect('log', Expected);
        Obs.Verify();
    end;

    local procedure StoreP(What: Text)
    var
        RowA: Record "RPT SVS Group Row";
        Other: Report "RPT SVS Page Grp Processing";
        ObjectOptions: Record "Object Options";
    begin
        AddRows();
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Page Grp Processing");
        ObjectOptions.DeleteAll();
        Log.Code('', '');
        Log.Take();
        Commit();
        case What of
            '':
                exit;
            'F':
                begin
                    RowA.SetRange("No.", 3, 5);
                end;
            'IG':
                Log.Code('G', '');
            'IGS':
                Log.Code('GS', '');
            'OG':
                Log.SetOpen('G');
            'OGS':
                Log.SetOpen('GS');
            'WG':
                begin
                    RowA.FilterGroup(2);
                end;
            'WGF':
                begin
                    RowA.SetRange("No.", 3, 5);
                    RowA.FilterGroup(2);
                end;
        end;
        if What in ['F', 'WG', 'WGF'] then begin
            Other.SetTableView(RowA);
        end;
        Other.UseRequestPage(true);
        Storing := true;
        Other.RunModal();
        Storing := false;
        Commit();
        Log.Code('', '');
        Log.Take();
    end;

    local procedure StoreL(What: Text)
    var
        RowA: Record "RPT SVS Group Row";
        Other: Report "RPT SVS Page Grp Dataset";
        ObjectOptions: Record "Object Options";
    begin
        AddRows();
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Page Grp Dataset");
        ObjectOptions.DeleteAll();
        Log.Code('', '');
        Log.Take();
        Commit();
        case What of
            '':
                exit;
            'F':
                begin
                    RowA.SetRange("No.", 3, 5);
                end;
            'IG':
                Log.Code('G', '');
            'IGS':
                Log.Code('GS', '');
            'OG':
                Log.SetOpen('G');
            'OGS':
                Log.SetOpen('GS');
            'WG':
                begin
                    RowA.FilterGroup(2);
                end;
            'WGF':
                begin
                    RowA.SetRange("No.", 3, 5);
                    RowA.FilterGroup(2);
                end;
        end;
        if What in ['F', 'WG', 'WGF'] then begin
            Other.SetTableView(RowA);
        end;
        Other.UseRequestPage(true);
        Storing := true;
        Other.RunModal();
        Storing := false;
        Commit();
        Log.Code('', '');
        Log.Take();
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RPT SVS Page Grp Processing")
    begin
        if not Storing then
            Log.Add('page A[' + RequestPage.ItemA.GetFilter("No.") + '|' + RequestPage.ItemA.GetFilter(Grp) + ']');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetPageHandler(var RequestPage: TestRequestPage "RPT SVS Page Grp Dataset")
    begin
        if not Storing then
            Log.Add('page A[' + RequestPage.ItemA.GetFilter("No.") + '|' + RequestPage.ItemA.GetFilter(Grp) + ']');
        RequestPage.SaveAsXml('svsgroupp.xml', 'svsgroupd.xml');
    end;

    local procedure AddRows()
    var
        RowA: Record "RPT SVS Group Row";
        No: Integer;
    begin
        for No := 1 to 7 do begin
            RowA."No." := No;
            RowA.Grp := 1 + No mod 2;
            if RowA.Insert() then;
        end;
    end;
}
