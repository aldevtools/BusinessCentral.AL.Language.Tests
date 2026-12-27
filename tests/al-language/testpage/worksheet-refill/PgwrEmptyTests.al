// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 94480 - 94495
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: observed on the corpus CI matrix; every literal asserted is what the BC service tier produced.
// Facts: a Worksheet over a temporary table (Insert/Modify/DeleteAllowed false). A header field's OnValidate or an action runs Reset,
//   DeleteAll, inserts keys, optionally FindFirst/FindLast/Get and CurrPage.Update. Cells vary: a page that is empty at the open or
//   holds 2 or 3 rows (some or all gone afterwards, or all kept), 0 to 45 rows afterwards, OpenView/OpenEdit/OpenNew, and pages with
//   OnAfterGetRecord, OnAfterGetCurrRecord, both, neither, and both without OnOpenPage. Log: O = OnOpenPage, R<key> =
//   OnAfterGetRecord, C<key> = OnAfterGetCurrRecord, T / E = start / end of the trigger that refills.
// Result (BC 27.5, 28.5, 29.0 alike): OpenNew raises "The view mode 'Create' is not supported by the page ID ...". In every other
//   cell the page shows the row Rec is on when the trigger ends and lists exactly the new rows. Cells that differ only in the
//   CurrPage.Update call (false, true, none) or in OpenView against OpenEdit record the same values; no Find records what FindLast does.
//   With both row triggers or only OnAfterGetCurrRecord the reads end in OnAfterGetCurrRecord of the shown row; with only
//   OnAfterGetRecord they end with the rows read. The order of the reads is in each test.
// Not measured: a table with another key or a filter, a part or a modal page, a page with OnFindRecord or OnNextRecord,
//   more than 45 rows, a page that held rows and ends with none, a second refill.

codeunit 94487 "PGWR Empty AGR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR Row Trigger"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR Row Trigger")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR Row Trigger")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR Row Trigger"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR Row Trigger"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR Row Trigger"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR Row Trigger"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR Row Trigger") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94481''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94481''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94481''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94481''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94481''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94481''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R103;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;R102;R102;R103;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;
}

codeunit 94488 "PGWR Empty AGCR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR Curr Trigger"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR Curr Trigger")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR Curr Trigger")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR Curr Trigger"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR Curr Trigger"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR Curr Trigger"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR Curr Trigger"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR Curr Trigger") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94482''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94482''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94482''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94482''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94482''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94482''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;
}

codeunit 94489 "PGWR Empty BOTH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR Both Triggers"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR Both Triggers")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR Both Triggers")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR Both Triggers"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR Both Triggers"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR Both Triggers"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR Both Triggers"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR Both Triggers") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94483''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94483''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94483''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C0;');
        Observer.Expect('shown', '');
        Observer.Expect('next', 'No|');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C0;');
        Observer.Expect('shown', '');
        Observer.Expect('next', 'No|');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R145;R144;R143;R142;R141;R140;R139;R138;R137;R136;R135;R134;R133;R132;R131;R130;R129;R128;R127;R126;R125;R145;R145;C145;');
        Observer.Expect('shown', '145');
        Observer.Expect('next', 'No|145');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R125;R124;R123;R122;R121;R120;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N1_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R145;R144;R143;R142;R141;R140;R139;R138;R137;R136;R135;R134;R133;R132;R131;R130;R129;R128;R127;R126;R125;R145;R145;C145;');
        Observer.Expect('shown', '145');
        Observer.Expect('next', 'No|145');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R125;R124;R123;R122;R121;R120;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N1_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94483''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94483''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94483''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C0;');
        Observer.Expect('shown', '');
        Observer.Expect('next', 'No|');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;C0;');
        Observer.Expect('shown', '');
        Observer.Expect('next', 'No|');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R145;R145;R144;R143;R142;R141;R140;R139;R138;R137;R136;R135;R134;R133;R132;R131;R130;R129;R128;R127;R126;R125;R145;R145;C145;');
        Observer.Expect('shown', '145');
        Observer.Expect('next', 'No|145');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R125;R124;R123;R122;R121;R120;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N1_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R145;R145;R144;R143;R142;R141;R140;R139;R138;R137;R136;R135;R134;R133;R132;R131;R130;R129;R128;R127;R126;R125;R145;R145;C145;');
        Observer.Expect('shown', '145');
        Observer.Expect('next', 'No|145');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R125;R124;R123;R122;R121;R120;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N1_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R103;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', 'R103;R103;C103;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('drive log', 'T;E;R102;R102;R103;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', 'R103;R103;C103;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;
}

codeunit 94490 "PGWR Empty NONE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR No Triggers"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR No Triggers")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR No Triggers")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR No Triggers"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR No Triggers"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR No Triggers"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR No Triggers"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR No Triggers") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94484''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94484''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_New_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94484''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N2_First_UpdT()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94484''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94484''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_New_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if TryOpen(Ws, 2) then;
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''94484''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N2_First_UpdT()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;
}

codeunit 94491 "PGWR Empty BARE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR No Open Trigger"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR No Open Trigger")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR No Open Trigger")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR No Open Trigger"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR No Open Trigger"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR No Open Trigger"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR No Open Trigger"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR No Open Trigger") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_Edit_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Fld_View_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'C0;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_Edit_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure E_Act_View_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'C0;');
        Observer.Expect('drive log', 'T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;
}
