// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 94480 - 94495
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: observed on the corpus CI matrix; every literal asserted is what the BC service tier produced.
// Facts: a Worksheet over a temporary table (Insert/Modify/DeleteAllowed false). A header field's OnValidate or an action runs Reset,
//   DeleteAll, inserts keys, optionally FindFirst/FindLast/Get and CurrPage.Update. Cells vary: a page that is empty at the open or
//   holds 1, 2, 3 or 20 rows (some or all gone afterwards, or all kept), 0 to 45 rows afterwards, OpenView/OpenEdit, and pages with
//   OnAfterGetRecord, OnAfterGetCurrRecord, both, neither, and both without OnOpenPage. Log: O = OnOpenPage, R<key> =
//   OnAfterGetRecord, C<key> = OnAfterGetCurrRecord, T / E = start / end of the trigger that refills.
// Result (BC 27.5, 28.5, 29.0 alike): in every cell the page shows the row Rec is on when the trigger ends and lists exactly
//   the new rows. Exception: a header field that puts back the same keys, modifies the rows in place or touches none (Fld, Kept, Touched,
//   NoRefill) keeps the page on the row the client was on. After Update(true) such a field reads one row fewer than after Update(false) or none. Otherwise, cells that differ only in the CurrPage.Update call (false, true, none) or in OpenView against OpenEdit record the same values; no Find records what FindLast does.
//   With both row triggers or only OnAfterGetCurrRecord the reads end in OnAfterGetCurrRecord of the shown row; with only
//   OnAfterGetRecord they end with the rows read. The order of the reads is in each test.
// Names: E_ = empty at the open, G_ = the page held rows. Fld / Act = the header field or the action refills. View / Edit = OpenView /
//   OpenEdit. Page: AGR = only OnAfterGetRecord, AGCR = only OnAfterGetCurrRecord, BOTH, NONE, BARE = both and no OnOpenPage.
//   N<n> = n rows after. H<h>_S<s> = h rows held, the client on row s; then All<n> = n new keys, ShownGone / OneOtherGone /
//   OthersGone = the shown row, one other row, or every other row is gone, Kept = no row changes; NoRefill = the trigger runs and touches nothing, Touched = it modifies
//   each row. NoFind / First / Last / Get102 =
//   the Find the refill ends with. NoUpd / UpdF / UpdT = no CurrPage.Update, Update(false), Update(true).
// Not measured: OpenNew, a table with another key or a filter, a part or a modal page, a page with OnFindRecord or OnNextRecord,
//   more than 45 rows, a page that held rows and ends with none, a second refill.

// CLAIM: a page whose rows were refilled shows the row Rec is on and lists exactly the rows the table then has (a header field that puts back the same keys or modifies the rows in place keeps the client's row); each test adds the order of the row triggers (AGR page).
codeunit 94492 "PGWR Gone AGR Tests"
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
    procedure G_Act_Edit_AGR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R103;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R103;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S1_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R10;T;E;R20;R20;R30;R101;R102;R20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '20 30 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S1_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R10;T;E;R10;R10;R101;R102;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S1_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R10;T;E;R10;R10;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R10;R10;R30;R101;R102;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R20;R20;R101;R102;R20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '20 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R20;R20;R30;R20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S3_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R30;R30;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S3_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R30;R30;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R139;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S3_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R30;R30;T;E;R10;R10;R20;R101;R102;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S3_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R30;R30;T;E;R30;R30;R101;R102;R30;');
        Observer.Expect('shown', '30');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '30 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S3_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R30;R30;T;E;R20;R20;R30;R20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R103;R103;R102;R101;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R103;R103;R102;R101;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R102;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R103;R103;R102;R101;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R103;R103;R102;R101;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R103;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R103;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R102;R102;R103;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All45_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R121;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R141;R140;R141;R142;R143;R144;R145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_ShownGone_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 0);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R10;R10;R30;R101;R102;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGR_H3_S2_ShownGone_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 2);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;R20;T;E;R10;R10;R30;R101;R102;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 2 new rows.
    [Test]
    procedure G_Fld_Edit_AGR_H1_S1_All2_First_UpdF_Shows101Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(1, 1, 1);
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
        Observer.Expect('open log', 'O;R10;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 1 new row.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All1_First_UpdF_Shows101Of1Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 4 new rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All4_First_UpdF_Shows101Of4Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Log.AddKey(104);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R103;R104;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 20 new rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All20_First_UpdF_Shows101Of20Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 2 new rows.
    [Test]
    procedure G_Fld_Edit_AGR_H3_S3_All2_First_UpdF_Shows101Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R30;T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 3 new rows.
    [Test]
    procedure G_Fld_Edit_AGR_H20_S2_All3_First_UpdF_Shows101Of3Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(20, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R103;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 2 new rows.
    [Test]
    procedure G_Fld_View_AGR_H2_S2_All2_First_UpdF_Shows101Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 20 new rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_All20_First_NoUpd_Shows101Of20Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        AddKeys(101, 20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_Kept_First_UpdF_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R20;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_Kept_First_NoUpd_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R20;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_Kept_First_UpdT_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field modifies every row in place; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_Touched_First_UpdF_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.SetTouch();
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;R20;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 3 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H3_S2_Kept_First_UpdF_Shows20Of3Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('drive log', 'R20;T;E;R20;R20;R30;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 10 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S1_Kept_First_UpdF_Shows10Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'T;E;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: a header field that touches no row leaves the page on the client's row, 20, and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_AGR_H2_S2_NoRefill_NoUpd_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 0);
        Log.SetNoRefill();
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('drive log', 'R20;T;E;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;
}

// CLAIM: a page whose rows were refilled shows the row Rec is on and lists exactly the rows the table then has (a header field that puts back the same keys or modifies the rows in place keeps the client's row); each test adds the order of the row triggers (AGCR page).
codeunit 94493 "PGWR Gone AGCR Tests"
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
    procedure G_Act_Edit_AGCR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'C101;C102;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'C101;C102;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S1_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'C30;');
        Observer.Expect('rows', '20 30 101 102 ');
        Observer.Expect('walk log', 'C20;C30;C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S1_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', 'C101;');
        Observer.Expect('rows', '10 101 102 ');
        Observer.Expect('walk log', 'C10;C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S1_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'C30;');
        Observer.Expect('rows', '10 30 ');
        Observer.Expect('walk log', 'C10;C30;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S2_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'C30;');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', 'C10;C30;C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S2_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', 'C101;');
        Observer.Expect('rows', '20 101 102 ');
        Observer.Expect('walk log', 'C20;C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S2_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'C30;');
        Observer.Expect('rows', '20 30 ');
        Observer.Expect('walk log', 'C20;C30;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S3_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;C30;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S3_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;C30;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'C101;C102;C103;C104;C105;C106;C107;C108;C109;C110;C111;C112;C113;C114;C115;C116;C117;C118;C119;C120;C121;C122;C123;C124;C125;C126;C127;C128;C129;C130;C131;C132;C133;C134;C135;C136;C137;C138;C139;C140;C141;C142;C143;C144;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S3_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;C30;');
        Observer.Expect('drive log', 'T;E;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'C20;');
        Observer.Expect('rows', '10 20 101 102 ');
        Observer.Expect('walk log', 'C10;C20;C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S3_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;C30;');
        Observer.Expect('drive log', 'T;E;C30;');
        Observer.Expect('shown', '30');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', 'C101;');
        Observer.Expect('rows', '30 101 102 ');
        Observer.Expect('walk log', 'C30;C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H3_S3_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;C30;');
        Observer.Expect('drive log', 'T;E;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'C30;');
        Observer.Expect('rows', '20 30 ');
        Observer.Expect('walk log', 'C20;C30;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGCR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGCR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'C20;');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'C10;C20;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGCR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_AGCR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_AGCR_H2_S2_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'C20;');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'C10;C20;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGCR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGCR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;C10;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'C101;C102;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGCR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'C101;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_AGCR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;C10;C20;');
        Observer.Expect('drive log', 'T;E;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'C101;C102;C103;');
        Observer.Verify();
    end;
}

// CLAIM: a page whose rows were refilled shows the row Rec is on and lists exactly the rows the table then has (a header field that puts back the same keys or modifies the rows in place keeps the client's row); each test adds the order of the row triggers (BOTH page).
codeunit 94494 "PGWR Gone BOTH Tests"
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
    procedure G_Act_Edit_BOTH_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R103;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R103;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S1_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R20;R20;R30;R101;R102;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '20 30 101 102 ');
        Observer.Expect('walk log', 'R20;R20;C20;R30;R30;C30;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S1_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R10;R10;R101;R102;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', 'R101;R101;C101;');
        Observer.Expect('rows', '10 101 102 ');
        Observer.Expect('walk log', 'R10;R10;C10;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S1_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R10;R10;R30;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '10 30 ');
        Observer.Expect('walk log', 'R10;R10;C10;R30;R30;C30;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R10;R10;R30;R101;R102;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', 'R10;R10;C10;R30;R30;C30;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R20;R20;R101;R102;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', 'R101;R101;C101;');
        Observer.Expect('rows', '20 101 102 ');
        Observer.Expect('walk log', 'R20;R20;C20;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R20;R20;R30;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '20 30 ');
        Observer.Expect('walk log', 'R20;R20;C20;R30;R30;C30;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S3_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Expect('drive log', 'R30;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S3_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Expect('drive log', 'R30;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R120;R120;C120;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R141;R142;R143;R144;R145;R140;R140;C140;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S3_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Expect('drive log', 'R30;T;E;R10;R10;R20;R101;R102;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'R20;R20;C20;');
        Observer.Expect('rows', '10 20 101 102 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S3_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Expect('drive log', 'R30;T;E;R30;R30;R101;R102;R30;R30;C30;');
        Observer.Expect('shown', '30');
        Observer.Expect('next', 'Yes|101');
        Observer.Expect('next log', 'R101;R101;C101;');
        Observer.Expect('rows', '30 101 102 ');
        Observer.Expect('walk log', 'R30;R30;C30;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S3_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Expect('drive log', 'R30;T;E;R20;R20;R30;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '20 30 ');
        Observer.Expect('walk log', 'R20;R20;C20;R30;R30;C30;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_BOTH_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_BOTH_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R10;R10;R20;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'R20;R20;C20;');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_BOTH_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_View_BOTH_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R101;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R10;R10;R20;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'R20;R20;C20;');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R103;R103;R102;R101;R103;R103;C103;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R103;R103;R102;R101;R103;R103;C103;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R102;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'No|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R103;R103;R102;R101;R103;R103;C103;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R103;R103;R102;R101;R103;R103;C103;');
        Observer.Expect('shown', '103');
        Observer.Expect('next', 'No|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_BOTH_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_BOTH_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R103;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', 'R103;R103;C103;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R102;R102;R103;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', 'R103;R103;C103;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All45_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'R10;T;E;R102;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R121;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', 'R103;R103;C103;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R141;R121;R121;C121;R122;R122;C122;R123;R123;C123;R124;R124;C124;R125;R125;C125;R126;R126;C126;R127;R127;C127;R128;R128;C128;R129;R129;C129;R130;R130;C130;R131;R131;C131;R132;R132;C132;R133;R133;C133;R134;R134;C134;R135;R135;C135;R136;R136;C136;R137;R137;C137;R138;R138;C138;R139;R139;C139;R140;R140;C140;R141;R142;R143;R144;R145;R141;R141;C141;R142;R142;C142;R143;R143;C143;R144;R144;C144;R145;R145;C145;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_ShownGone_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 0);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R10;R10;R30;R101;R102;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', 'R10;R10;C10;R30;R30;C30;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Act_Edit_BOTH_H3_S2_ShownGone_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 2);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'R20;T;E;R10;R10;R30;R101;R102;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '10 30 101 102 ');
        Observer.Expect('walk log', 'R10;R10;C10;R30;R30;C30;R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 2 new rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H1_S1_All2_First_UpdF_Shows101Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(1, 1, 1);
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
        Observer.Expect('open log', 'O;R10;R10;C10;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 1 new row.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All1_First_UpdF_Shows101Of1Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'No|101');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 4 new rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All4_First_UpdF_Shows101Of4Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Log.AddKey(104);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 20 new rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All20_First_UpdF_Shows101Of20Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 2 new rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H3_S3_All2_First_UpdF_Shows101Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 3 new rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H20_S2_All3_First_UpdF_Shows101Of3Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(20, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 2 new rows.
    [Test]
    procedure G_Fld_View_BOTH_H2_S2_All2_First_UpdF_Shows101Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Ws.OpenView();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;');
        Observer.Verify();
    end;

    // CLAIM: the header field replaces every held row; the page shows 101 and lists the 20 new rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_All20_First_NoUpd_Shows101Of20Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        AddKeys(101, 20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_Kept_First_UpdF_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R20;R20;R10;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_Kept_First_NoUpd_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R20;R20;R10;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_Kept_First_UpdT_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(10);
        Log.AddKey(20);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R20;R10;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    // CLAIM: the header field modifies every row in place; the page shows 20 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_Touched_First_UpdF_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.SetTouch();
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R20;R20;R10;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 20 and lists the 3 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H3_S2_Kept_First_UpdF_Shows20Of3Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(30);
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R30;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;R20;R20;R30;R20;R10;R20;R20;C20;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', 'R30;R30;C30;');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;R30;R30;C30;');
        Observer.Verify();
    end;

    // CLAIM: the header field puts back the same keys; the page shows 10 and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S1_Kept_First_UpdF_Shows10Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;');
        Observer.Expect('drive log', 'T;E;R10;R20;R10;R10;C10;');
        Observer.Expect('shown', '10');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', 'R20;R20;C20;');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;

    // CLAIM: a header field that touches no row leaves the page on the client's row, 20, and lists the 2 rows.
    [Test]
    procedure G_Fld_Edit_BOTH_H2_S2_NoRefill_NoUpd_Shows20Of2Rows()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 0);
        Log.SetNoRefill();
        Ws.OpenEdit();
        Ws.Next();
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
        Observer.Expect('open log', 'O;R10;R20;R10;R10;C10;R20;R20;C20;');
        Observer.Expect('drive log', 'T;E;');
        Observer.Expect('shown', '20');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', 'R10;R10;C10;R20;R20;C20;');
        Observer.Verify();
    end;
}

// CLAIM: a page whose rows were refilled shows the row Rec is on and lists exactly the rows the table then has (a header field that puts back the same keys or modifies the rows in place keeps the client's row); the page has no row triggers (NONE page).
codeunit 94495 "PGWR Gone NONE Tests"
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
    procedure G_Act_Edit_NONE_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_NONE_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_NONE_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
}
