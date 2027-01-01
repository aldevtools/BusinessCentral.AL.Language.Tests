// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowPositionFixtures.al (tables 92750 and 92751, log and objects from 92750)
// Probe: every expected value was recorded on a BC 28.5 service tier with a standalone app (al-runner PR 12752).
// local object: the test codeunit and the fixtures in GoneRowPositionFixtures.al.
// Facts: an action of a modal card deletes the row of the card. Does the place of that row among the rows matter for
//   what Rec holds in the close triggers, in the close events and for the caller? RunModal answers OK in every cell.
//   Temporary source and RunObject codeunit: Rec keeps the deleted row, wherever it was. OnAction on a database source:
//   Rec moves to the next row of the current key and filters, else to the previous one.
// Test names: route (T temporary source, R RunObject, C database OnAction), o without a part and p with one ListPart,
//   then what the action does to the view of Rec before the delete. all: a range that holds every row; rin: a range of
//   this row; rout: a range that holds no row; key: SetCurrentKey to a key in reverse order; desc: Ascending(false);
//   mdel: mark of this row plus MarkedOnly; moth: mark of a neighbor row plus MarkedOnly.
//   Tnav and Cnav reach the row with TestPage GoToKey instead of opening on it.
// Each test runs the cells rows.position: 1.1, 2.1, 2.2, 3.1, 3.2, 3.3, 20.1, 20.10, 20.20 (moth has no 1.1).
//   In a log line, "in" is Rec before and "did" after the delete, "q" and "x" the page triggers, "Eq" and "Ec" the
//   events, "a" the answer, "n" a procedure of the page, "g" GetRecord, "db" count and sum of Id of the table rows.
//   "3:7c2" is Id, Num and Count of that Rec.
// Not measured here: BC 27.5 and 29.0.
// BC versions: 27 to 29 (CI matrix)

codeunit 92754 "LT GPO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT GPO Trace";

    [Test] [HandlerFunctions('H_Temp')] procedure To_none() begin Cells('T', false, 'none', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_all() begin Cells('T', false, 'all', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_rin() begin Cells('T', false, 'rin', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_rout() begin Cells('T', false, 'rout', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_reset() begin Cells('T', false, 'reset', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_key() begin Cells('T', false, 'key', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_desc() begin Cells('T', false, 'desc', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_mdel() begin Cells('T', false, 'mdel', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure To_moth() begin Cells('T', false, 'moth', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_none() begin Cells('R', false, 'none', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_all() begin Cells('R', false, 'all', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_rin() begin Cells('R', false, 'rin', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_rout() begin Cells('R', false, 'rout', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_reset() begin Cells('R', false, 'reset', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_key() begin Cells('R', false, 'key', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_desc() begin Cells('R', false, 'desc', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_mdel() begin Cells('R', false, 'mdel', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Ro_moth() begin Cells('R', false, 'moth', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_none() begin Cells('C', false, 'none', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_all() begin Cells('C', false, 'all', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_rin() begin Cells('C', false, 'rin', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_rout() begin Cells('C', false, 'rout', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_reset() begin Cells('C', false, 'reset', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_key() begin Cells('C', false, 'key', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_desc() begin Cells('C', false, 'desc', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_mdel() begin Cells('C', false, 'mdel', false); end;
    [Test] [HandlerFunctions('H_Db')] procedure Co_moth() begin Cells('C', false, 'moth', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_none() begin Cells('T', true, 'none', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_all() begin Cells('T', true, 'all', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_rin() begin Cells('T', true, 'rin', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_rout() begin Cells('T', true, 'rout', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_reset() begin Cells('T', true, 'reset', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_key() begin Cells('T', true, 'key', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_desc() begin Cells('T', true, 'desc', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_mdel() begin Cells('T', true, 'mdel', false); end;
    [Test] [HandlerFunctions('H_TempPart')] procedure Tp_moth() begin Cells('T', true, 'moth', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_none() begin Cells('R', true, 'none', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_all() begin Cells('R', true, 'all', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_rin() begin Cells('R', true, 'rin', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_rout() begin Cells('R', true, 'rout', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_reset() begin Cells('R', true, 'reset', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_key() begin Cells('R', true, 'key', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_desc() begin Cells('R', true, 'desc', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_mdel() begin Cells('R', true, 'mdel', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Rp_moth() begin Cells('R', true, 'moth', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_none() begin Cells('C', true, 'none', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_all() begin Cells('C', true, 'all', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_rin() begin Cells('C', true, 'rin', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_rout() begin Cells('C', true, 'rout', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_reset() begin Cells('C', true, 'reset', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_key() begin Cells('C', true, 'key', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_desc() begin Cells('C', true, 'desc', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_mdel() begin Cells('C', true, 'mdel', false); end;
    [Test] [HandlerFunctions('H_DbPart')] procedure Cp_moth() begin Cells('C', true, 'moth', false); end;
    [Test] [HandlerFunctions('H_Temp')] procedure Tnav_none() begin Cells('T', false, 'none', true); end;
    [Test] [HandlerFunctions('H_Db')] procedure Cnav_none() begin Cells('C', false, 'none', true); end;

    local procedure Cells(Route: Text; Part: Boolean; View: Text; Nav: Boolean)
    var
        Wrong: Text;
    begin
        Cell(Wrong, Route, Part, View, Nav, 1, 1);
        Cell(Wrong, Route, Part, View, Nav, 2, 1);
        Cell(Wrong, Route, Part, View, Nav, 2, 2);
        Cell(Wrong, Route, Part, View, Nav, 3, 1);
        Cell(Wrong, Route, Part, View, Nav, 3, 2);
        Cell(Wrong, Route, Part, View, Nav, 3, 3);
        Cell(Wrong, Route, Part, View, Nav, 20, 1);
        Cell(Wrong, Route, Part, View, Nav, 20, 10);
        Cell(Wrong, Route, Part, View, Nav, 20, 20);
        Assert.AreEqual('', Wrong, 'Cells that differ from what BC showed');
    end;

    local procedure Cell(var Wrong: Text; Route: Text; Part: Boolean; View: Text; Nav: Boolean; N: Integer; K: Integer)
    var
        Row: Record "LT GPO Row";
        Got: Record "LT GPO Row";
        Temp: Page "LT GPO Temp";
        TempPart: Page "LT GPO Temp Part";
        Db: Page "LT GPO Db";
        DbPart: Page "LT GPO Db Part";
        Seen: Text;
        Want: Text;
    begin
        if (View = 'moth') and (N = 1) then
            exit;
        T.Start(Route, View, N, K, Nav);
        if (Route <> 'T') and (not Nav) then
            Row.Get(K);
        case true of
            (Route = 'T') and (not Part):
                begin
                    T.Add('a ' + Format(Temp.RunModal()));
                    T.Add('n ' + Temp.Now());
                    Temp.GetRecord(Got);
                end;
            (Route = 'T') and Part:
                begin
                    T.Add('a ' + Format(TempPart.RunModal()));
                    T.Add('n ' + TempPart.Now());
                    TempPart.GetRecord(Got);
                end;
            not Part:
                begin
                    if not Nav then
                        Db.SetRecord(Row);
                    T.Add('a ' + Format(Db.RunModal()));
                    T.Add('n ' + Db.Now());
                    Db.GetRecord(Got);
                end;
            else begin
                DbPart.SetRecord(Row);
                T.Add('a ' + Format(DbPart.RunModal()));
                T.Add('n ' + DbPart.Now());
                DbPart.GetRecord(Got);
            end;
        end;
        T.Add('g ' + T.State(Got));
        T.Add('db ' + T.Db());
        Seen := T.Take();
        Want := Expected(Route, View, N, K);
        if Seen <> Want then
            Wrong += StrSubstNo('[%1.%2 expected <%3> got <%4>]', N, K, Want, Seen);
    end;

    // The rule the standalone run showed, cell by cell.
    local procedure Expected(Route: Text; View: Text; N: Integer; K: Integer): Text
    var
        Before: Integer;
        Visible: Integer;
        Shown: Text;
        Got: Text;
        Db: Text;
        DbRows: Integer;
        DbSum: Integer;
        Target: Integer;
    begin
        // Rows the action leaves in the view of Rec: before the delete and after it.
        Before := N;
        Visible := N - 1;
        case View of
            'rin':
                begin
                    Before := N;
                    Visible := 0;
                end;
            'rout', 'mdel':
                Visible := 0;
            'moth':
                Visible := 1;
        end;

        // A temporary source leaves the database table as it was.
        DbRows := N;
        DbSum := N * (N + 1) div 2;
        if Route <> 'T' then begin
            DbRows := N - 1;
            DbSum := DbSum - K;
        end;
        Db := Format(DbRows) + '/' + Format(DbSum, 0, 9);

        if Route <> 'C' then begin
            Shown := Format(K) + ':7c' + Format(Visible);
            Got := Format(K) + ':7c' + Format(DbRows);
        end else begin
            case View of
                'rin':
                    Target := K;
                'rout':
                    Target := 99;
                'mdel':
                    Target := 0;
                'key', 'desc':
                    if K > 1 then
                        Target := K - 1
                    else
                        if N > 1 then
                            Target := K + 1
                        else
                            Target := 0;
                else
                    if K < N then
                        Target := K + 1
                    else
                        Target := K - 1;
            end;
            if (View = 'reset') and (N = 1) then begin
                Shown := '0:0c0';
                Got := '0:0c0';
            end else begin
                Shown := Format(Target) + ':7c' + Format(Visible);
                Got := Format(Target) + ':7c' + Format(DbRows);
            end;
        end;

        exit(
          'in ' + Format(K) + ':7c' + Format(Before) + ';did ' + Format(K) + ':7c' + Format(Visible) +
          ';q ' + Shown + ';Eq ' + Shown + ';x ' + Shown + ';Ec ' + Shown + ';a OK;n ' + Shown +
          ';g ' + Got + ';db ' + Db + ';');
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "LT GPO Temp")
    begin
        if T.Navigates() then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TempPart(var P: TestPage "LT GPO Temp Part")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Db(var P: TestPage "LT GPO Db")
    begin
        if T.Navigates() then
            P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DbPart(var P: TestPage "LT GPO Db Part")
    begin
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;
}
