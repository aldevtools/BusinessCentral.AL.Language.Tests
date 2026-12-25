// With which filter group and filters the data item of a SaveValues report starts: the group that is active on it at the store
// and at the start, set by OnInitReport, a procedure, OnOpenPage, OnPreReport or the caller's SetTableView.
// The cells run without a request page (_U), by Execute (_E) and by Report.RunModal without one (_SU).
// Generated from cells measured on a real Business Central 28.5 (BC on Linux). Each expected value is the text that build
// logged for the data item of this report.
// A test is named <who set the group>_<group>_<what the store held>_<how the report runs>. StoreP / StoreL clear the
// saved values of the report and then store a run.
// Fixtures used: RPTSaveValuesActiveGroupFixtures.al, Probe Observer (codeunit 69160).
codeunit 88187 "RPT SVS Group NoPage Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Group Log";
        Storing: Boolean;

    [Test]
    procedure None_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure Pre_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'G');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_GS_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[Grp: 2];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_GS_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('GS', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    procedure Pre_GS_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'GS');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure None_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_G_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[];after 2[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_G_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure Pre_G_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'G');
        Commit();
        Rep.Execute('');
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_GS_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[];after 2[Grp: 2];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_GS_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('GS', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    procedure Pre_GS_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'GS');
        Commit();
        Rep.Execute('');
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('G', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', 'G');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[Grp: 2];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('GS', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_V_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', 'GS');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[];after 2[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('G', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', 'G');
        Commit();
        Rep.Execute('');
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[];after 2[Grp: 2];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('GS', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_V_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('V');
        Log.Code('', 'GS');
        Commit();
        Rep.Execute('');
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'G');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[Grp: 2];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('GS', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'GS');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure None_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[No.: 3..5];after 2[];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_G_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'G');
        Commit();
        Rep.Execute('');
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_GS_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[No.: 3..5];after 2[Grp: 2];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_GS_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('GS', '');
        Commit();
        Rep.Execute('');
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Pre_GS_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'GS');
        Commit();
        Rep.Execute('');
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_G3_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 3[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_G3_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G3', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 3 [];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    procedure InitProc_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 2[];after 3[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure InitRead_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('x');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 2[];after 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure View_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure View_GF_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    procedure ViewProc_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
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
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure ViewInit_G_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure StaticInit_G_N_SU()
    begin
        StoreP('');
        Log.Code('G', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure StaticPre_G_N_SU()
    begin
        StoreP('');
        Log.Code('', 'G');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure StaticInit_GS_N_SU()
    begin
        StoreP('');
        Log.Code('GS', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    procedure StaticPre_GS_N_SU()
    begin
        StoreP('');
        Log.Code('', 'GS');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Proc_G3_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 3[];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Init_G3_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G3', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 3 [No.: 3..5];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitProc_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 2[No.: 3..5];after 3[];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitRead_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('x');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 2[No.: 3..5];after 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure View_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure View_GF_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ViewProc_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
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
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ViewInit_G_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticInit_G_F_SU()
    begin
        StoreP('F');
        Log.Code('G', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticPre_G_F_SU()
    begin
        StoreP('F');
        Log.Code('', 'G');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticInit_GS_F_SU()
    begin
        StoreP('F');
        Log.Code('GS', '');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure StaticPre_GS_F_SU()
    begin
        StoreP('F');
        Log.Code('', 'GS');
        Commit();
        Report.RunModal(Report::"RPT SVS Group Processing", false);
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_IG_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('IG');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_IGS_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('IGS');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [Grp: 2];A set group 0 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_WG_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('WG');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_WGF_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('WGF');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitPre_G0_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', 'G0');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure ProcPre_G0_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitPre_G3_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', 'G3');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure ProcPre_G3_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[];after 2[];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitViewPre_G0_N_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('G', 'G0');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[No.: 2..5];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitPre_G0_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', 'G0');
        Commit();
        Rep.Execute('');
        Show('prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure ProcPre_G0_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[];after 2[];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitPre_G3_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('G', 'G3');
        Commit();
        Rep.Execute('');
        Show('prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure ProcPre_G3_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[];after 2[];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitViewPre_G0_N_E()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('');
        Log.Code('G', 'G0');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('prereport 0[No.: 2..5];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G0_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', 'G0');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G0_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G3_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', 'G3');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G3_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('before 0[No.: 3..5];after 2[];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitViewPre_G0_F_U()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('G', 'G0');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('prereport 0[No.: 2..5];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G0_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', 'G0');
        Commit();
        Rep.Execute('');
        Show('prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G0_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[No.: 3..5];after 2[];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitPre_G3_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('G', 'G3');
        Commit();
        Rep.Execute('');
        Show('prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcPre_G3_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('F');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        Rep.Execute('');
        Show('before 0[No.: 3..5];after 2[];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure InitViewPre_G0_F_E()
    var
        Rep: Report "RPT SVS Group Processing";
        ViewA: Record "RPT SVS Group Row";
    begin
        StoreP('F');
        Log.Code('G', 'G0');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('prereport 0[No.: 2..5];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_OG_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('OG');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Stored_OGS_U()
    var
        Rep: Report "RPT SVS Group Processing";
    begin
        StoreP('OGS');
        Log.Code('', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A pre group 0 [Grp: 2];A set group 0 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 4..6, Grp: 2];');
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
        Other: Report "RPT SVS Group Processing";
        ObjectOptions: Record "Object Options";
    begin
        AddRows();
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Group Processing");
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
        Other: Report "RPT SVS Group Dataset";
        ObjectOptions: Record "Object Options";
    begin
        AddRows();
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Group Dataset");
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
    procedure PageHandler(var RequestPage: TestRequestPage "RPT SVS Group Processing")
    begin
        if not Storing then
            Log.Add('page A[' + RequestPage.ItemA.GetFilter("No.") + '|' + RequestPage.ItemA.GetFilter(Grp) + ']');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetPageHandler(var RequestPage: TestRequestPage "RPT SVS Group Dataset")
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
