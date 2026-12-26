// With which filter group and filters the data item of a SaveValues report starts: the group that is active on it at the store
// and at the start, set by OnInitReport, a procedure, OnOpenPage, OnPreReport or the caller's SetTableView.
// The cells run by SaveAs on a report variable (_S) and by Report.SaveAs (_SS).
// Generated from cells measured on a real Business Central 28.5 (BC on Linux). Each expected value is the text that build
// logged for the data item of this report.
// A test is named <who set the group>_<group>_<what the store held>_<how the report runs>. StoreP / StoreL clear the
// saved values of the report and then store a run.
// Fixtures used: RPTSaveValuesActiveGroupFixtures.al, Probe Observer (codeunit 69160).
codeunit 88189 "RPT SVS Group SaveAs Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Save Grp Log";
        Storing: Boolean;

    [Test]
    procedure None_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure Pre_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', 'G');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_GS_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[Grp: 2];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_GS_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('GS', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    procedure Pre_GS_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', 'GS');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure None_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Proc_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Init_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('G', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Pre_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', 'G');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Proc_GS_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[Grp: 2];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Init_GS_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('GS', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Pre_GS_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', 'GS');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure None_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Proc_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[No.: 3..5];after 2[];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Init_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Pre_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'G');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Proc_GS_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('GS');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[No.: 3..5];after 2[Grp: 2];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Init_GS_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('GS', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Pre_GS_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'GS');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Proc_G3_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 3[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure Init_G3_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G3', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 3 [];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    procedure InitProc_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 2[];after 3[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure InitRead_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('x');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 2[];after 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure View_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure View_GF_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    procedure ViewProc_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure ViewInit_G_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure StaticInit_G_N_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure StaticPre_G_N_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', 'G');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure StaticInit_GS_N_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('GS', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure StaticPre_GS_N_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', 'GS');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Proc_G3_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[No.: 3..5];after 3[];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Init_G3_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G3', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 3 [No.: 3..5];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure InitProc_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 2[No.: 3..5];after 3[];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure View_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure View_GF_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure ViewProc_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[No.: 3..5];after 2[];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure ViewInit_G_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticInit_G_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticPre_G_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'G');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticInit_GS_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('GS', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticPre_GS_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'GS');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure None_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticInit_G_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('G', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticPre_G_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', 'G');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticInit_GS_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('GS', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticPre_GS_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', 'GS');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Proc_G3_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 3[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Init_G3_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('G3', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 3 [];A set group 3 [No.: 4..6];a4;a5;a6;A filters3 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Pre_G3_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', 'G3');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticInit_G3_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('G3', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticPre_G3_V_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', 'G3');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure InitProc_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('G', '');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G3');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 2[];after 3[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure View_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        ViewA.FilterGroup(2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure View_GF_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5); ViewA.FilterGroup(2); ViewA.SetRange(Grp, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 2 [Grp: 2];A set group 2 [No.: 4..6, Grp: 2];a5;A filters0 [No.: 2..5];A filters2 [No.: 4..6, Grp: 2];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure ViewProc_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure ViewInit_G_V_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('V');
        Log.Code('G', '');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure None_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Pre_G3_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'G3');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticInit_G3_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G3', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure StaticPre_G3_F_SS()
    var
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'G3');
        Commit();
        TempBlob.CreateOutStream(Output);
        Report.SaveAs(Report::"RPT SVS Save Grp Dataset", '', ReportFormat::Xml, Output);
        Show('prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Stored_IG_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('IG');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Stored_WG_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('WG');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Stored_WGF_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('WGF');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitPre_G0_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', 'G0');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure ProcPre_G0_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitPre_G3_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', 'G3');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 2[];A pre group 2 [];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    procedure ProcPre_G3_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[];after 2[];prereport 0[];A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    procedure InitViewPre_G0_N_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('');
        Log.Code('G', 'G0');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[No.: 2..5];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure InitPre_G0_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', 'G0');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure ProcPre_G0_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'G0');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[No.: 3..5];after 2[];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure InitPre_G3_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', 'G3');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 2[No.: 3..5];A pre group 2 [No.: 3..5];A set group 2 [No.: 4..6];a4;a5;a6;A filters2 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure ProcPre_G3_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('', 'G3');
        Log.Add('before ' + Rep.Groups());
        Rep.SetItems('G');
        Log.Add('after ' + Rep.Groups());
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('before 0[No.: 3..5];after 2[];prereport 0[No.: 3..5];A pre group 0 [No.: 3..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure InitViewPre_G0_F_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        ViewA: Record "RPT SVS Group Row";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('F');
        Log.Code('G', 'G0');
        ViewA.SetRange("No.", 2, 5);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('prereport 0[No.: 2..5];A pre group 0 [No.: 2..5];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Stored_OG_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('OG');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A pre group 0 [];A set group 0 [No.: 4..6];a4;a5;a6;A filters0 [No.: 4..6];');
    end;

    [Test]
    [HandlerFunctions('DatasetPageHandler')]
    procedure Stored_OGS_S()
    var
        Rep: Report "RPT SVS Save Grp Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        StoreL('OGS');
        Log.Code('', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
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
        Other: Report "RPT SVS Save Grp Processing";
        ObjectOptions: Record "Object Options";
    begin
        AddRows();
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Save Grp Processing");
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
        Other: Report "RPT SVS Save Grp Dataset";
        ObjectOptions: Record "Object Options";
    begin
        AddRows();
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Save Grp Dataset");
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
    procedure PageHandler(var RequestPage: TestRequestPage "RPT SVS Save Grp Processing")
    begin
        if not Storing then
            Log.Add('page A[' + RequestPage.ItemA.GetFilter("No.") + '|' + RequestPage.ItemA.GetFilter(Grp) + ']');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetPageHandler(var RequestPage: TestRequestPage "RPT SVS Save Grp Dataset")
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
