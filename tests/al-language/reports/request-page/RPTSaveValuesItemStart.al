// With which view each data item of a SaveValues report starts on a second run: the stored filter, key and direction, what
// a procedure or OnInitReport sets, the caller's SetTableView, parameters of Execute and SaveAs, and RunRequestPage.
// Generated from cells measured on a real Business Central 28.5 (build 28.5.54976.60419, BC on Linux). Each expected value
// is the text that build logged.
// StoreP / StoreL store a run first: 'F' a filter 3..5, 'D' descending, 'K' key Grp (each through SetTableView), 'V' only the
// request page, 'G' a group 2 filter set by OnOpenPage, 'GF' that and the filter. The log's "page" entry is what the test
// request page shows: A No./Grp, B No., C No./Grp.
// Fixtures used: RPTSaveValuesItemStartFixtures.al, Probe Observer (codeunit 69160).
codeunit 88185 "RPT SVS Item Start Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Item Log";
        Storing: Boolean;

    local procedure Prepare()
    var
        ObjectOptions: Record "Object Options";
    begin
        AddA(1, 2, 3); AddA(2, 1, 1); AddA(3, 2, 5); AddA(4, 1, 2); AddA(5, 2, 4);
        AddB(1, 2, 3); AddB(2, 1, 1); AddB(3, 2, 5); AddB(4, 1, 2); AddB(5, 2, 4);
        AddC(1, 2, 3); AddC(2, 1, 1); AddC(3, 2, 5); AddC(4, 1, 2); AddC(5, 2, 4);
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Item Processing", Report::"RPT SVS Item Dataset");
        ObjectOptions.DeleteAll();
        Commit();
        Storing := false;
        Log.Code('', '', '');
        Log.Take();
    end;

    local procedure AddA(No: Integer; Grp: Integer; Qty: Integer)
    var
        Row: Record "RPT SVS Item Row A";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Qty := Qty;
        if Row.Insert() then;
    end;

    local procedure AddB(No: Integer; Grp: Integer; Qty: Integer)
    var
        Row: Record "RPT SVS Item Row B";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Qty := Qty;
        if Row.Insert() then;
    end;

    local procedure AddC(No: Integer; Grp: Integer; Qty: Integer)
    var
        Row: Record "RPT SVS Item Row C";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Qty := Qty;
        if Row.Insert() then;
    end;

    local procedure StoreP(What: Text)
    var
        RowA: Record "RPT SVS Item Row A";
        RowB: Record "RPT SVS Item Row B";
        RowC: Record "RPT SVS Item Row C";
        Other: Report "RPT SVS Item Processing";
    begin
        Log.Code('', '', '');
        if What in ['G', 'GF'] then
            Log.Code('', 'G2', '');
        case What of
            'F':
                begin
                    RowA.SetRange("No.", 3, 5); RowB.SetRange("No.", 3, 5); RowC.SetRange("No.", 3, 5);
                end;
            'D':
                begin
                    RowA.Ascending(false); RowB.Ascending(false); RowC.Ascending(false);
                end;
            'K':
                begin
                    RowA.SetCurrentKey(Grp); RowB.SetCurrentKey(Grp); RowC.SetCurrentKey(Grp);
                end;
            'GF':
                begin
                    RowA.SetRange("No.", 3, 5); RowB.SetRange("No.", 3, 5); RowC.SetRange("No.", 3, 5);
                end;
        end;
        Commit();
        if not (What in ['V', 'G']) then begin
            Other.SetTableView(RowA);
            Other.SetTableView(RowB);
            Other.SetTableView(RowC);
        end;
        Storing := true;
        Other.UseRequestPage(true);
        Other.RunModal();
        Storing := false;
        Commit();
        Log.Code('', '', '');
        Log.Take();
    end;

    local procedure StoreL(What: Text)
    var
        RowA: Record "RPT SVS Item Row A";
        RowB: Record "RPT SVS Item Row B";
        RowC: Record "RPT SVS Item Row C";
        Other: Report "RPT SVS Item Dataset";
    begin
        Log.Code('', '', '');
        if What in ['G', 'GF'] then
            Log.Code('', 'G2', '');
        case What of
            'F':
                begin
                    RowA.SetRange("No.", 3, 5); RowB.SetRange("No.", 3, 5); RowC.SetRange("No.", 3, 5);
                end;
            'D':
                begin
                    RowA.Ascending(false); RowB.Ascending(false); RowC.Ascending(false);
                end;
            'K':
                begin
                    RowA.SetCurrentKey(Grp); RowB.SetCurrentKey(Grp); RowC.SetCurrentKey(Grp);
                end;
            'GF':
                begin
                    RowA.SetRange("No.", 3, 5); RowB.SetRange("No.", 3, 5); RowC.SetRange("No.", 3, 5);
                end;
        end;
        Commit();
        if not (What in ['V', 'G']) then begin
            Other.SetTableView(RowA);
            Other.SetTableView(RowB);
            Other.SetTableView(RowC);
        end;
        Storing := true;
        Other.UseRequestPage(true);
        Other.RunModal();
        Storing := false;
        Commit();
        Log.Code('', '', '');
        Log.Take();
    end;

    local procedure Show(Expected: Text)
    begin
        Log.Code('', '', '');
        Obs.Observe('log', Log.Take());
        Obs.Expect('log', Expected);
        Obs.Verify();
    end;

    [RequestPageHandler]
    procedure HandlerP(var RP: TestRequestPage "RPT SVS Item Processing")
    begin
        if not Storing then
            Log.Add('page A ' + RP.ItemA.GetFilter("No.") + '/' + RP.ItemA.GetFilter(Grp) + ' B ' + RP.ItemB.GetFilter("No.") + ' C ' + RP.ItemC.GetFilter("No.") + '/' + RP.ItemC.GetFilter(Grp));
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HandlerL(var RP: TestRequestPage "RPT SVS Item Dataset")
    begin
        RP.SaveAsXml('svsitemp.xml', 'svsitemd.xml');
    end;


    // Which view each data item starts with on a second run. Item C has a DataItemTableView; items A and B have none.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure Start_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure Start_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('N');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure Start_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Rep.SetItems('N');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredFromPage_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredFromPage_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('N');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Start_StoredFromPage_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('V');
        Rep.SetItems('N');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 3..5/ B 3..5 C 3..5/;A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('N');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Start_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Rep.SetItems('N');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('N');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Start_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Rep.SetItems('N');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredKey_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredKey_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('N');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Start_StoredKey_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('N');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Start_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('K');
        Rep.SetItems('N');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;


    // What a procedure of the report variable or OnInitReport sets on a data item, over each stored state.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRange_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('SR');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetRange_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Log.Code('SR', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRange_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('SR');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_SetRange_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Log.Code('SR', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRange_StoredKey_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('SR');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure OnInit_SetRangeCleared_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('SRC', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRangeCleared_StoredFromPage_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('SRC');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_SetRangeCleared_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Log.Code('SRC', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRangeCleared_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('SRC');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetRangeCleared_StoredKey_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Log.Code('SRC', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure Procedure_SetRangeGrp_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('SG');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_SetRangeGrp_StoredFromPage_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('V');
        Log.Code('SG', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRangeGrp_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('SG');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 3..5/ B 3..5 C 3..5/;A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetRangeGrp_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('SG', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRangeGrp_StoredKey_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('SG');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure OnInit_Group2_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Log.Code('G2', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Group2_StoredFromPage_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('G2');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('G2', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Group2_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('G2');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Group2_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('K');
        Log.Code('G2', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyGrp_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('KG');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_KeyGrp_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Log.Code('KG', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyGrp_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('KG');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_KeyGrp_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Log.Code('KG', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyGrp_StoredKey_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('KG');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure OnInit_KeyQty_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('KQ', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field3);a2;a4;a1;a5;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyQty_StoredFromPage_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('KQ');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_KeyQty_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Log.Code('KQ', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyQty_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('KQ');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_KeyQty_StoredKey_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Log.Code('KQ', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure Procedure_Descending_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('AD');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Descending_StoredFromPage_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('V');
        Log.Code('AD', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Descending_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('AD');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 3..5/ B 3..5 C 3..5/;A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Descending_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('AD', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Descending_StoredKey_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('AD');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure OnInit_Ascending_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Log.Code('AA', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Ascending_StoredFromPage_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('AA');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Ascending_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('AA', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Ascending_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('AA');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Ascending_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('K');
        Log.Code('AA', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyGrpDesc_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('KGD');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_KeyGrpDesc_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Log.Code('KGD', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyGrpDesc_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('KGD');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_KeyGrpDesc_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Log.Code('KGD', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_KeyGrpDesc_StoredKey_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('KGD');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure OnInit_SetView_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('SV', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4));a3;a4;a2;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4));c3;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetView_StoredFromPage_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('SV');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_SetView_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Log.Code('SV', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(3..5));a5;a4;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetView_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('SV');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetView_StoredKey_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Log.Code('SV', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2) ORDER(1);a5;a3;a1;a4;a2;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure Procedure_Reset_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('RS');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Reset_StoredFromPage_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('V');
        Log.Code('RS', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Reset_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('RS');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 3..5/ B 3..5 C 3..5/;A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Reset_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('RS', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Reset_StoredKey_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('RS');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure OnInit_MarkedOnly_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Log.Code('MM', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) MO;a2*;a4*;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) MO;c2*;c4*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_MarkedOnly_StoredFromPage_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Rep.SetItems('MM');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_MarkedOnly_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('MM', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5)) MO;a4*;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5)) MO;c4*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_MarkedOnly_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('MM');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_MarkedOnly_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('K');
        Log.Code('MM', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2) MO;a2*;a4*;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2) MO;c2*;c4*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Marks_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('MK');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Marks_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Log.Code('MK', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2*;a3;a4*;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2*;c4*;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Marks_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('MK');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Marks_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Log.Code('MK', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4*;a3;a2*;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4*;c2*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Marks_StoredKey_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('K');
        Rep.SetItems('MK');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;


    // SetAscending in a procedure or in OnInitReport.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetAscending_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('SP');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetAscending_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('SP');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetAscending_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        asserterror Rep.SetItems('SP');
        Obs.Observe('error', GetLastErrorText());
        Obs.Expect('error', 'The specified sorting could not be set on field ''No.'' with the key consisting of ''Grp''.');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetAscending_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        asserterror Rep.SetItems('SP');
        Obs.Observe('error', GetLastErrorText());
        Obs.Expect('error', 'The specified sorting could not be set on field ''No.'' with the key consisting of ''Grp''.');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Procedure_SetAscending_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('K');
        asserterror Rep.SetItems('SP');
        Obs.Observe('error', GetLastErrorText());
        Obs.Expect('error', 'The specified sorting could not be set on field ''No.'' with the key consisting of ''Grp''.');
        Obs.Verify();
    end;

    [Test]
    procedure OnInit_SetAscending_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('SP', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetAscending_StoredFromPage_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('V');
        Log.Code('SP', '', '');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetAscending_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SP', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(3..5));a5;a4;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetAscending_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('SP', '', '');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_SetAscending_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('K');
        Log.Code('SP', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;


    // SetTableView of the caller wins whole: what OnInitReport set on that item does not count with it, also for a view
    // without a filter and without a sort order.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_OnInitSetRange_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('SR', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C 2..4/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4));c2;c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_OnInitSetRangeGrp_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SG', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_OnInitGroup2_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('G2', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/2;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;');
    end;

    [Test]
    procedure ViewNoFilter_OnInitKeyGrp_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('KG', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_OnInitDescending_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('AD', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B 3..5 C 3..5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_OnInitMarkedOnly_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('MM', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1) MO;c4*;c2*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_OnInitSetView_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('SV', '', '');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C 2..4/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4));c3;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewFilter_OnInitSetRange_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SR', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewFilter_OnInitSetRangeGrp_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('D');
        Log.Code('SG', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure ViewFilter_OnInitGroup2_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('G2', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewFilter_OnInitKeyGrp_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('F');
        Log.Code('KG', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewFilter_OnInitDescending_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('AD', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure ViewFilter_OnInitMarkedOnly_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('MM', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) MO;c2*;c4*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewFilter_OnInitSetView_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SV', '', '');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_OnInitSetRange_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('SR', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_OnInitSetRangeGrp_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('SG', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/2;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field2=1(2));c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_OnInitGroup2_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('G2', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_OnInitKeyGrp_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('KG', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure ViewDesc_OnInitDescending_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('AD', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_OnInitMarkedOnly_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('MM', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B 3..5 C 3..5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5)) MO;c4*;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_OnInitSetView_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('SV', '', '');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure ViewKey_OnInitSetRange_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('SR', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4));c2;c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewKey_OnInitSetRangeGrp_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SG', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewKey_OnInitGroup2_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('D');
        Log.Code('G2', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;');
    end;

    [Test]
    procedure ViewKey_OnInitKeyGrp_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('KG', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewKey_OnInitDescending_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('F');
        Log.Code('AD', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewKey_OnInitMarkedOnly_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        Log.Code('MM', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1) MO;c4*;c2*;');
    end;

    [Test]
    procedure ViewKey_OnInitSetView_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Log.Code('SV', '', '');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4));c3;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_NothingStored_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_StoredFromPage_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('V');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewNoFilter_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('D');
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewNoFilter_StoredKey_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('K');
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure ViewFilter_NothingStored_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewFilter_StoredFromPage_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('V');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewFilter_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('F');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewFilter_StoredDesc_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 1..2/ B  C <>5/;A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewFilter_StoredKey_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('K');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2));a1;a2;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure ViewDesc_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewDesc_StoredFromPage_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('V');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_StoredFilter_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B 3..5 C 3..5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_StoredDesc_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewDesc_StoredKey_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('K');
        ViewA.Ascending(false);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure ViewKey_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewKey_StoredFromPage_Page()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('V');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewKey_StoredFilter_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ViewKey_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ViewKey_StoredKey_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreL('K');
        ViewA.SetCurrentKey(Grp);
        Rep.SetTableView(ViewA);
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field2);a2;a4;a1;a3;a5;B VERSION(1) SORTING(Field2);b2;b4;b1;b3;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;


    // A filter of group 2 in the stored record is not kept.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Nothing_StoredGroup2_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetRange_StoredGroup2_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Log.Code('SR', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetRangeGrp_StoredGroup2_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Log.Code('SG', '', '');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Group2_StoredGroup2_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('G');
        Log.Code('G2', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a3;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Descending_StoredGroup2_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Log.Code('AD', '', '');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A / B  C <>5/;A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRange_StoredGroup2_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Rep.SetItems('SR');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_Group2_StoredGroup2_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Rep.SetItems('G2');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Nothing_StoredFilterGroup2_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_SetRange_StoredFilterGroup2_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Log.Code('SR', '', '');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_SetRangeGrp_StoredFilterGroup2_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('GF');
        Log.Code('SG', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2_StoredFilterGroup2_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Log.Code('G2', '', '');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 3..5/2 B 3..5 C <>5/2;A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Descending_StoredFilterGroup2_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Log.Code('AD', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(3..5));a5;a4;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Procedure_SetRange_StoredFilterGroup2_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Rep.SetItems('SR');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Procedure_Group2_StoredFilterGroup2_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('GF');
        Rep.SetItems('G2');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;


    // A group 2 filter that OnInitReport sets on the field the DataItemTableView of item C filters.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2OnViewField_StoredGroup2_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Log.Code('G2B', '', '');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 1..3/ B  C <>5/;A VERSION(1) SORTING(Field1);a1;a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2OnViewField_StoredGroup2_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Log.Code('G2B', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2OnViewField_StoredGroup2_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('G');
        Log.Code('G2B', '', '');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Group2OnViewField_StoredGroup2_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('G');
        Log.Code('G2B', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2OnViewField_StoredFilterGroup2_Page()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Log.Code('G2B', '', '');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show('page A 1..3/ B 3..5 C <>5/;A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2OnViewField_StoredFilterGroup2_NoPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Log.Code('G2B', '', '');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure OnInit_Group2OnViewField_StoredFilterGroup2_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('GF');
        Log.Code('G2B', '', '');
        Commit();
        Rep.Execute('');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure OnInit_Group2OnViewField_StoredFilterGroup2_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('GF');
        Log.Code('G2B', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;


    // Execute and SaveAs with parameters follow the same rule; the view in the parameters goes over it.
    [Test]
    procedure Params_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Params_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Params_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure ParamsNoItem_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1);a1;a2;a3;a4;a5;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    procedure Params_ProcedureSetRange_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Rep.SetItems('SR');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Params_ProcedureSetRange_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('SR');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Params_ProcedureSetRange_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Rep.SetItems('SR');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure ParamsNoItem_ProcedureSetRange_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Rep.SetItems('SR');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));a3;a4;a5;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    procedure Params_ProcedureDescending_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('AD');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2);c2;c4;c1;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Params_ProcedureDescending_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Rep.SetItems('AD');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Params_ProcedureDescending_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('AD');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ParamsNoItem_ProcedureDescending_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('AD');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) ORDER(1);a5;a4;a3;a2;a1;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure Params_OnInitSetRange_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Log.Code('SR', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4));c2;c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Params_OnInitSetRange_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SR', '', '');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));a2;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5));c4;c3;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Params_OnInitSetRange_StoredDesc_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('D');
        Log.Code('SR', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    procedure ParamsNoItem_OnInitSetRange_NothingStored_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        Log.Code('SR', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4));a2;a3;a4;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4));c2;c4;c3;');
    end;

    [Test]
    procedure Params_OnInitDescending_NothingStored_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('AD', '', '');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1);b1;b2;b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerL')]
    procedure Params_OnInitDescending_StoredFilter_SaveAs()
    var
        Rep: Report "RPT SVS Item Dataset";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Prepare();
        StoreL('F');
        Log.Code('AD', '', '');
        Commit();
        TempBlob.CreateOutStream(Output);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Dataset" id="88174"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Output);
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Params_OnInitDescending_StoredDesc_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('AD', '', '');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..3));a3;a2;B VERSION(1) SORTING(Field1) ORDER(1);b5;b4;b3;b2;b1;C VERSION(1) SORTING(Field2) ORDER(1);c3;c1;c4;c2;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure ParamsNoItem_OnInitDescending_StoredFilter_Execute()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('AD', '', '');
        Commit();
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">7</Field></Options><DataItems></DataItems></ReportParameters>');
        Show('A VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(3..5));a5;a4;a3;B VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5));b3;b4;b5;C VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5));c3;c4;');
    end;


    // RunRequestPage of a report variable shows the same start; the static call shows the default view.
    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_NothingStored_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_StoredFilter_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 3..5/ B 3..5 C 3..5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_StoredDesc_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ProcedureSetRange_NothingStored_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('SR');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ProcedureSetRange_StoredFilter_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('SR');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 3..5/ B 3..5 C 3..5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ProcedureSetRange_StoredDesc_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('SR');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ProcedureDescending_NothingStored_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Rep.SetItems('AD');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ProcedureDescending_StoredFilter_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Rep.SetItems('AD');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 3..5/ B 3..5 C 3..5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ProcedureDescending_StoredDesc_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Rep.SetItems('AD');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_OnInitSetRange_NothingStored_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('SR', '', '');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 2..4/ B  C 2..4/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_OnInitSetRange_StoredFilter_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('SR', '', '');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 3..5/ B 3..5 C 3..5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_OnInitSetRange_StoredDesc_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('SR', '', '');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_OnInitDescending_NothingStored_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        Log.Code('AD', '', '');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_OnInitDescending_StoredFilter_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('F');
        Log.Code('AD', '', '');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 3..5/ B 3..5 C 3..5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(3..5))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_OnInitDescending_StoredDesc_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
    begin
        Prepare();
        StoreP('D');
        Log.Code('AD', '', '');
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Static_NothingStored_StaticRequestPage()
    begin
        Prepare();
        Commit();
        Log.Add('params ' + Report.RunRequestPage(Report::"RPT SVS Item Processing"));
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Static_OnInitSetRange_NothingStored_StaticRequestPage()
    begin
        Prepare();
        Log.Code('SR', '', '');
        Commit();
        Log.Add('params ' + Report.RunRequestPage(Report::"RPT SVS Item Processing"));
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ViewFilter_NothingStored_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 1..2/ B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Static_StoredFilter_StaticRequestPage()
    begin
        Prepare();
        StoreP('F');
        Commit();
        Log.Add('params ' + Report.RunRequestPage(Report::"RPT SVS Item Processing"));
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Static_OnInitSetRange_StoredFilter_StaticRequestPage()
    begin
        Prepare();
        StoreP('F');
        Log.Code('SR', '', '');
        Commit();
        Log.Add('params ' + Report.RunRequestPage(Report::"RPT SVS Item Processing"));
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ViewFilter_StoredFilter_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('F');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 1..2/ B 3..5 C 3..5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) WHERE(Field1=1(3..5))</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) WHERE(Field1=1(3..5))</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Static_StoredDesc_StaticRequestPage()
    begin
        Prepare();
        StoreP('D');
        Commit();
        Log.Add('params ' + Report.RunRequestPage(Report::"RPT SVS Item Processing"));
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Static_OnInitSetRange_StoredDesc_StaticRequestPage()
    begin
        Prepare();
        StoreP('D');
        Log.Code('SR', '', '');
        Commit();
        Log.Add('params ' + Report.RunRequestPage(Report::"RPT SVS Item Processing"));
        Show('page A / B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2)</DataItem></DataItems></ReportParameters>;');
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure Var_ViewFilter_StoredDesc_RunRequestPage()
    var
        Rep: Report "RPT SVS Item Processing";
        ViewA: Record "RPT SVS Item Row A";
    begin
        Prepare();
        StoreP('D');
        ViewA.SetRange("No.", 1, 2);
        Rep.SetTableView(ViewA);
        Commit();
        Log.Add('params ' + Rep.RunRequestPage());
        Show('page A 1..2/ B  C <>5/;params <?xml version="1.0" standalone="yes"?><ReportParameters name="RPT SVS Item Processing" id="88173"><Options><Field name="Qty">0</Field></Options><DataItems><DataItem name="ItemA">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="ItemB">VERSION(1) SORTING(Field1) ORDER(1)</DataItem><DataItem name="ItemC">VERSION(1) SORTING(Field2) ORDER(1)</DataItem></DataItems></ReportParameters>;');
    end;
}
