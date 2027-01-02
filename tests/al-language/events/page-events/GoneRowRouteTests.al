// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowRouteFixtures.al (table 91182, log and objects from 91180)
// Probe: every expected line was recorded on a BC 28.5 service tier with a standalone app (al-runner issue 12725).
// local object: the test codeunit and the fixtures in GoneRowRouteFixtures.al.
// Facts: what runs, and what the page variable or the page still reads, when an action deletes the row of a card or
//   moves it out of the page's view. Each test starts from a fresh set of rows and compares one line of everything that ran.
// Cell names: opening (E OpenEdit, M RunModal of a Page variable, V Run of a Page variable, G RunModal and then
//   GetRecord), page (N, B, X, S, U, D; NT, BT, XT, ST, DT with a temporary source), action (DelA: an OnAction deletes
//   the row, OutA: it moves the row out of the view; DelR, OutR: a RunObject codeunit does), rows before the action.
//   C: the V page, AllR deletes every row. X_DelA_W: the V page whose extension answers false to the close.
//   In a log line, "run" is the codeunit the action runs, "E." an event subscriber, "X." the page extension, and
//   "1:7 c0" is Id, Num and Count of the Rec that the step sees.
// Not measured here: BC 27.5 and 29.0.
// BC versions: 27 to 29 (CI matrix)


codeunit 91193 "LT GRK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT GRK Trace";
        Seen: Text;

    [Test]
    procedure E_B_OutA_1()
    begin
        EB('OutA', 1);
        Check('');
    end;

    [Test]
    procedure E_B_OutR_1()
    begin
        EB('OutR', 1);
        Check('run 1:7 c1 false;');
    end;

    [Test]
    procedure E_B_DelA_2()
    begin
        EB('DelA', 2);
        Check('query OK 2:7 c1;close 2:7 c1;');
    end;

    [Test]
    procedure E_B_OutA_2()
    begin
        EB('OutA', 2);
        Check('');
    end;

    [Test]
    procedure E_B_OutR_2()
    begin
        EB('OutR', 2);
        Check('run 1:7 c2 false;');
    end;

    [Test]
    procedure E_X_DelA_1()
    begin
        EX('DelA', 1);
        Check('X.query OK 0:7 c0;X.close 0:7 c0;');
    end;

    [Test]
    procedure E_X_OutA_1()
    begin
        EX('OutA', 1);
        Check('');
    end;

    [Test]
    procedure E_X_DelR_1()
    begin
        EX('DelR', 1);
        Check('run 1:7 c1 false;X.query OK 1:7 c0;X.close 1:7 c0;');
    end;

    [Test]
    procedure E_X_OutR_1()
    begin
        EX('OutR', 1);
        Check('run 1:7 c1 false;');
    end;

    [Test]
    procedure E_S_OutA_1()
    begin
        ES('OutA', 1);
        Check('');
    end;

    [Test]
    procedure E_S_OutR_1()
    begin
        ES('OutR', 1);
        Check('run 1:7 c1 false;');
    end;

    [Test]
    procedure E_U_DelA_1()
    begin
        EU('DelA', 1);
        Check('query OK 0:7 c0;close 0:7 c0;E.close 0:7 c0;');
    end;

    [Test]
    procedure E_U_OutA_1()
    begin
        EU('OutA', 1);
        Check('');
    end;

    [Test]
    procedure E_U_DelR_1()
    begin
        EU('DelR', 1);
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;E.close 1:7 c0;');
    end;

    [Test]
    procedure E_U_OutR_1()
    begin
        EU('OutR', 1);
        Check('run 1:7 c1 false;');
    end;

    [Test]
    procedure E_D_OutA_1()
    begin
        ED('OutA', 1);
        Check('');
    end;

    [Test]
    procedure E_D_OutR_1()
    begin
        ED('OutR', 1);
        Check('run 1:7 c1 false;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure M_N_DelA_1()
    begin
        MN('DelA');
        Check('ans OK;now 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure M_N_OutA_1()
    begin
        MN('OutA');
        Check('ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure M_N_OutR_1()
    begin
        MN('OutR');
        Check('run 1:7 c1 false;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HB')]
    procedure M_B_DelA_1()
    begin
        MB('DelA');
        Check('query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HB')]
    procedure M_B_OutA_1()
    begin
        MB('OutA');
        Check('query OK 1:8 c0;close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HB')]
    procedure M_B_OutR_1()
    begin
        MB('OutR');
        Check('run 1:7 c1 false;query OK 1:8 c0;close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HX')]
    procedure M_X_DelA_1()
    begin
        MX('DelA');
        Check('X.query OK 0:7 c0;X.close 0:7 c0;ans OK;now 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HX')]
    procedure M_X_OutA_1()
    begin
        MX('OutA');
        Check('X.query OK 1:8 c0;X.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HX')]
    procedure M_X_DelR_1()
    begin
        MX('DelR');
        Check('run 1:7 c1 false;X.query OK 1:7 c0;X.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HX')]
    procedure M_X_OutR_1()
    begin
        MX('OutR');
        Check('run 1:7 c1 false;X.query OK 1:8 c0;X.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure M_S_OutA_1()
    begin
        MS('OutA');
        Check('query OK 1:8 c0;E.query 1:8 c0;close 1:8 c0;E.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure M_S_OutR_1()
    begin
        MS('OutR');
        Check('run 1:7 c1 false;query OK 1:8 c0;E.query 1:8 c0;close 1:8 c0;E.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HU')]
    procedure M_U_DelA_1()
    begin
        MU('DelA');
        Check('query OK 0:7 c0;close 0:7 c0;E.close 0:7 c0;ans OK;now 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HU')]
    procedure M_U_OutA_1()
    begin
        MU('OutA');
        Check('query OK 1:8 c0;close 1:8 c0;E.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HU')]
    procedure M_U_DelR_1()
    begin
        MU('DelR');
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HU')]
    procedure M_U_OutR_1()
    begin
        MU('OutR');
        Check('run 1:7 c1 false;query OK 1:8 c0;close 1:8 c0;E.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure M_D_DelA_1()
    begin
        MD('DelA');
        Check('query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure M_D_OutA_1()
    begin
        MD('OutA');
        Check('query OK 1:8 c0;close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure M_D_OutR_1()
    begin
        MD('OutR');
        Check('run 1:7 c1 false;query OK 1:8 c0;close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    procedure V_N_DelA_1()
    begin
        VN('DelA');
        Check('now 0:0 c0;');
    end;

    [Test]
    procedure V_N_OutA_1()
    begin
        VN('OutA');
        Check('now 0:0 c1;');
    end;

    [Test]
    procedure V_N_DelR_1()
    begin
        VN('DelR');
        Check('run 1:7 c1 false;now 0:0 c0;');
    end;

    [Test]
    procedure V_N_OutR_1()
    begin
        VN('OutR');
        Check('run 1:7 c1 false;now 0:0 c1;');
    end;

    [Test]
    procedure V_B_OutA_1()
    begin
        VB('OutA');
        Check('now 0:0 c1;');
    end;

    [Test]
    procedure V_B_OutR_1()
    begin
        VB('OutR');
        Check('run 1:7 c1 false;now 0:0 c1;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure G_N_DelA_1()
    begin
        GN('DelA');
        Check('ans OK;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure G_N_OutA_1()
    begin
        GN('OutA');
        Check('ans OK;get 1:8 c1;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure G_N_OutR_1()
    begin
        GN('OutR');
        Check('run 1:7 c1 false;ans OK;get 1:8 c1;');
    end;

    [Test]
    procedure E_BT_OutA_1()
    begin
        asserterror EBT('OutA', 1);
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    procedure E_BT_OutR_1()
    begin
        EBT('OutR', 1);
        Check('run 1:7 c1 true;');
    end;

    [Test]
    procedure E_BT_OutA_2()
    begin
        EBT('OutA', 2);
        Check('');
    end;

    [Test]
    procedure E_BT_OutR_2()
    begin
        EBT('OutR', 2);
        Check('run 1:7 c2 true;');
    end;

    [Test]
    procedure E_XT_DelA_1()
    begin
        EXT('DelA', 1);
        Check('X.query OK 1:7 c0;X.close 1:7 c0;');
    end;

    [Test]
    procedure E_XT_OutA_1()
    begin
        asserterror EXT('OutA', 1);
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    procedure E_XT_DelR_1()
    begin
        EXT('DelR', 1);
        Check('run 1:7 c1 true;X.query OK 1:7 c0;X.close 1:7 c0;');
    end;

    [Test]
    procedure E_XT_OutR_1()
    begin
        EXT('OutR', 1);
        Check('run 1:7 c1 true;');
    end;

    [Test]
    procedure E_ST_OutA_1()
    begin
        asserterror EST('OutA', 1);
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    procedure E_ST_OutR_1()
    begin
        EST('OutR', 1);
        Check('run 1:7 c1 true;');
    end;

    [Test]
    procedure E_DT_OutA_1()
    begin
        asserterror EDT('OutA', 1);
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    procedure E_DT_OutR_1()
    begin
        EDT('OutR', 1);
        Check('run 1:7 c1 true;');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure M_NT_OutA_1()
    begin
        asserterror MNT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure M_NT_OutR_1()
    begin
        MNT('OutR');
        Check('run 1:7 c1 true;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HBT')]
    procedure M_BT_OutA_1()
    begin
        asserterror MBT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    [HandlerFunctions('HBT')]
    procedure M_BT_OutR_1()
    begin
        MBT('OutR');
        Check('run 1:7 c1 true;query OK 1:8 c0;close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HXT')]
    procedure M_XT_DelA_1()
    begin
        MXT('DelA');
        Check('X.query OK 1:7 c0;X.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HXT')]
    procedure M_XT_OutA_1()
    begin
        asserterror MXT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    [HandlerFunctions('HXT')]
    procedure M_XT_DelR_1()
    begin
        MXT('DelR');
        Check('run 1:7 c1 true;X.query OK 1:7 c0;X.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HXT')]
    procedure M_XT_OutR_1()
    begin
        MXT('OutR');
        Check('run 1:7 c1 true;X.query OK 1:8 c0;X.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HST')]
    procedure M_ST_OutA_1()
    begin
        asserterror MST('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    [HandlerFunctions('HST')]
    procedure M_ST_OutR_1()
    begin
        MST('OutR');
        Check('run 1:7 c1 true;query OK 1:8 c0;E.query 1:8 c0;close 1:8 c0;E.close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    [HandlerFunctions('HDT')]
    procedure M_DT_OutA_1()
    begin
        asserterror MDT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    [HandlerFunctions('HDT')]
    procedure M_DT_OutR_1()
    begin
        MDT('OutR');
        Check('run 1:7 c1 true;query OK 1:8 c0;close 1:8 c0;ans OK;now 1:8 c0;');
    end;

    [Test]
    procedure V_NT_DelA_1()
    begin
        VNT('DelA');
        Check('now 0:0 c0;');
    end;

    [Test]
    procedure V_NT_OutA_1()
    begin
        asserterror VNT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    procedure V_NT_DelR_1()
    begin
        VNT('DelR');
        Check('run 1:7 c1 true;now 0:0 c0;');
    end;

    [Test]
    procedure V_NT_OutR_1()
    begin
        VNT('OutR');
        Check('run 1:7 c1 true;now 0:0 c0;');
    end;

    [Test]
    procedure V_BT_OutA_1()
    begin
        asserterror VBT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    procedure V_BT_OutR_1()
    begin
        VBT('OutR');
        Check('run 1:7 c1 true;now 0:0 c0;');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure G_NT_OutA_1()
    begin
        asserterror GNT('OutA');
        CheckError('Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure G_NT_OutR_1()
    begin
        GNT('OutR');
        Check('run 1:7 c1 true;ans OK;get 1:8 c1;');
    end;

    [Test]
    procedure C_AllR_1()
    begin
        C('AllR', 1);
        Check('agr 1;agcr 1;act;agcr 0;');
    end;

    [Test]
    procedure C_AllR_2()
    begin
        C('AllR', 2);
        Check('agr 1;agcr 1;act;agcr 0;');
    end;

    [Test]
    procedure X_DelA_W()
    begin
        X('DelA', 'W');
        Check('query OK 0:7 c0;X.query OK 0:7 c0;E.query 0:7 c0;true PageCloseRequest|;shown ;true |;');
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen, 'what ran in this cell');
    end;

    local procedure CheckError(Expected: Text)
    begin
        Assert.AreEqual(Expected, GetLastErrorText(), 'the error that ended this cell');
    end;

    local procedure EB(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK B";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HB(P);
        Seen := T.Take();
    end;

    local procedure EX(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK X";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HX(P);
        Seen := T.Take();
    end;

    local procedure ES(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK S";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HS(P);
        Seen := T.Take();
    end;

    local procedure EU(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK U";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HU(P);
        Seen := T.Take();
    end;

    local procedure ED(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK D";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HD(P);
        Seen := T.Take();
    end;

    local procedure MN(Act: Text)
    var
        P: Page "LT GRK N";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MB(Act: Text)
    var
        P: Page "LT GRK B";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MX(Act: Text)
    var
        P: Page "LT GRK X";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MS(Act: Text)
    var
        P: Page "LT GRK S";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MU(Act: Text)
    var
        P: Page "LT GRK U";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MD(Act: Text)
    var
        P: Page "LT GRK D";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure VN(Act: Text)
    var
        P: Page "LT GRK N";
        H: TestPage "LT GRK N";
    begin
        T.Start(Act, 1);
        H.Trap();
        P.Run();
        HN(H);
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure VB(Act: Text)
    var
        P: Page "LT GRK B";
        H: TestPage "LT GRK B";
    begin
        T.Start(Act, 1);
        H.Trap();
        P.Run();
        HB(H);
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure GN(Act: Text)
    var
        P: Page "LT GRK N";
        Row: Record "LT GRK Row";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        P.GetRecord(Row);
        T.Add('get ' + T.State(Row));
        Seen := T.Take();
    end;

    [ModalPageHandler]
    procedure HN(var P: TestPage "LT GRK N")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HB(var P: TestPage "LT GRK B")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HX(var P: TestPage "LT GRK X")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HS(var P: TestPage "LT GRK S")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HU(var P: TestPage "LT GRK U")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HD(var P: TestPage "LT GRK D")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    local procedure EBT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK BT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HBT(P);
        Seen := T.Take();
    end;

    local procedure EXT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK XT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HXT(P);
        Seen := T.Take();
    end;

    local procedure EST(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK ST";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HST(P);
        Seen := T.Take();
    end;

    local procedure EDT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK DT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HDT(P);
        Seen := T.Take();
    end;

    local procedure MNT(Act: Text)
    var
        P: Page "LT GRK NT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MBT(Act: Text)
    var
        P: Page "LT GRK BT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MXT(Act: Text)
    var
        P: Page "LT GRK XT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MST(Act: Text)
    var
        P: Page "LT GRK ST";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MDT(Act: Text)
    var
        P: Page "LT GRK DT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure VNT(Act: Text)
    var
        P: Page "LT GRK NT";
        H: TestPage "LT GRK NT";
    begin
        T.Start(Act, 1);
        H.Trap();
        P.Run();
        HNT(H);
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure VBT(Act: Text)
    var
        P: Page "LT GRK BT";
        H: TestPage "LT GRK BT";
    begin
        T.Start(Act, 1);
        H.Trap();
        P.Run();
        HBT(H);
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure GNT(Act: Text)
    var
        P: Page "LT GRK NT";
        Row: Record "LT GRK Row";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        P.GetRecord(Row);
        T.Add('get ' + T.State(Row));
        Seen := T.Take();
    end;

    [ModalPageHandler]
    procedure HNT(var P: TestPage "LT GRK NT")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HBT(var P: TestPage "LT GRK BT")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HXT(var P: TestPage "LT GRK XT")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HST(var P: TestPage "LT GRK ST")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HDT(var P: TestPage "LT GRK DT")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'OutA': P.OutA.Invoke();
            'DelR': P.DelR.Invoke();
            'OutR': P.OutR.Invoke();
        end;
    end;

    local procedure C(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK V C";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        T.Add('act');
        HC(P);
        Seen := T.Take();
    end;

    local procedure CT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRK V CT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        T.Add('act');
        HCT(P);
        Seen := T.Take();
    end;

    local procedure LC(Act: Text)
    var
        P: Page "LT GRK V C";
    begin
        T.Start(Act, 1);
        P.LookupMode(true);
        T.Add('ans ' + Format(P.RunModal()));
        Seen := T.Take();
    end;

    local procedure LCT(Act: Text)
    var
        P: Page "LT GRK V CT";
    begin
        T.Start(Act, 1);
        P.LookupMode(true);
        T.Add('ans ' + Format(P.RunModal()));
        Seen := T.Take();
    end;

    local procedure K(Act: Text; Rows: Integer; Mode: Text)
    var
        P: TestPage "LT GRK V K";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        T.SetMode(Mode);
        Say(TryK(P));
        Say(ReadK(P));
        T.SetMode('');
        Say(CloseK(P));
        Seen := T.Take();
    end;

    [TryFunction]
    local procedure TryK(var P: TestPage "LT GRK V K")
    begin
        if T.Which() = 'DelA' then P.DelA.Invoke() else P.DelR.Invoke();
    end;

    [TryFunction]
    local procedure ReadK(var P: TestPage "LT GRK V K")
    begin
        T.Add('shown ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure CloseK(var P: TestPage "LT GRK V K")
    begin
        P.Close();
    end;

    local procedure KT(Act: Text; Rows: Integer; Mode: Text)
    var
        P: TestPage "LT GRK V KT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        T.SetMode(Mode);
        Say(TryKT(P));
        Say(ReadKT(P));
        T.SetMode('');
        Say(CloseKT(P));
        Seen := T.Take();
    end;

    [TryFunction]
    local procedure TryKT(var P: TestPage "LT GRK V KT")
    begin
        if T.Which() = 'DelA' then P.DelA.Invoke() else P.DelR.Invoke();
    end;

    [TryFunction]
    local procedure ReadKT(var P: TestPage "LT GRK V KT")
    begin
        T.Add('shown ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure CloseKT(var P: TestPage "LT GRK V KT")
    begin
        P.Close();
    end;

    local procedure X(Act: Text; Mode: Text)
    var
        P: TestPage "LT GRK V X";
    begin
        T.Start(Act, 1);
        P.OpenEdit();
        T.SetMode(Mode);
        Say(TryX(P));
        Say(ReadX(P));
        T.SetMode('');
        Seen := T.Take();
    end;

    [TryFunction]
    local procedure TryX(var P: TestPage "LT GRK V X")
    begin
        if T.Which() = 'DelA' then P.DelA.Invoke() else P.DelR.Invoke();
    end;

    [TryFunction]
    local procedure ReadX(var P: TestPage "LT GRK V X")
    begin
        T.Add('shown ' + P.IdCtl.Value());
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "LT GRK V C")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'DelU': P.DelU.Invoke();
            'DelR': P.DelR.Invoke();
            'AllR': P.AllR.Invoke();
            'OthR': P.OthR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HCT(var P: TestPage "LT GRK V CT")
    begin
        case T.Which() of
            'DelA': P.DelA.Invoke();
            'DelU': P.DelU.Invoke();
            'DelR': P.DelR.Invoke();
        end;
    end;

    local procedure Say(Ok: Boolean)
    begin
        T.Add(Format(Ok, 0, 9) + ' ' + GetLastErrorCode() + '|' + GetLastErrorText());
        ClearLastError();
    end;
}
