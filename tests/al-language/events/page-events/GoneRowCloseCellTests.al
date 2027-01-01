// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowCloseCellFixtures.al (table 91580, log and objects from 91580)
// Probe: every expected line was recorded on a BC 28.5 service tier with a standalone app (al-runner issue 12725).
// local object: the test codeunit and the fixtures in GoneRowCloseCellFixtures.al.
// Facts: what runs, and what the page variable or the page still reads, when a page closes because an action on it took
//   the row away. Each test starts from a fresh set of rows and compares one line of everything that ran.
// Cell names: opening (E OpenEdit, M RunModal of a Page variable, V Run of a Page variable, G RunModal and then
//   GetRecord), page (B, S, D, N; BT, ST, DT, NT with a temporary source), action (DelA: an OnAction deletes the row,
//   DelR: a RunObject codeunit does), rows before the delete.
//   C, CT, K, KT, X: the V pages; DelU adds CurrPage.Update(false), OthR deletes through another record variable; L_ lookup
//   mode; Static_ Page.RunModal by object id; _V a subscriber vetoes the close, _E it raises an error.
//   In a log line, "run" is the codeunit the action runs, "E." an event subscriber, "X." the page extension, and
//   "1:7 c0" is Id, Num and Count of the Rec that the step sees.
// Not measured here: BC 27.5 and 29.0.
// BC versions: 27 to 29 (CI matrix)

codeunit 91587 "LT GRC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT GRC Trace";
        Seen: Text;

    [Test]
    procedure E_B_DelA_1()
    begin
        EB('DelA', 1);
        Check('query OK 0:7 c0;close 0:7 c0;');
    end;

    [Test]
    procedure E_B_DelR_1()
    begin
        EB('DelR', 1);
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure E_B_DelR_2()
    begin
        EB('DelR', 2);
        Check('run 1:7 c2 false;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure E_D_DelA_1()
    begin
        ED('DelA', 1);
        Check('query OK 0:7 c0;close 0:7 c0;');
    end;

    [Test]
    procedure E_D_DelR_1()
    begin
        ED('DelR', 1);
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure E_S_DelA_1()
    begin
        ES('DelA', 1);
        Check('query OK 0:7 c0;E.query 0:7 c0;close 0:7 c0;E.close 0:7 c0;');
    end;

    [Test]
    procedure E_S_DelR_1()
    begin
        ES('DelR', 1);
        Check('run 1:7 c1 false;query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure G_N_DelR_1()
    begin
        GN('DelR');
        Check('run 1:7 c1 false;ans OK;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HB')]
    procedure M_B_DelR_1()
    begin
        MB('DelR');
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure M_D_DelR_1()
    begin
        MD('DelR');
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure M_N_DelR_1()
    begin
        MN('DelR');
        Check('run 1:7 c1 false;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure M_S_DelA_1()
    begin
        MS('DelA');
        Check('query OK 0:7 c0;E.query 0:7 c0;close 0:7 c0;E.close 0:7 c0;ans OK;now 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure M_S_DelR_1()
    begin
        MS('DelR');
        Check('run 1:7 c1 false;query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    procedure V_B_DelA_1()
    begin
        VB('DelA');
        Check('query OK 0:7 c0;close 0:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure V_B_DelR_1()
    begin
        VB('DelR');
        Check('run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure E_BT_DelA_1()
    begin
        EBT('DelA', 1);
        Check('query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure E_BT_DelA_2()
    begin
        EBT('DelA', 2);
        Check('query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure E_BT_DelR_1()
    begin
        EBT('DelR', 1);
        Check('run 1:7 c1 true;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure E_BT_DelR_2()
    begin
        EBT('DelR', 2);
        Check('run 1:7 c2 true;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure E_DT_DelA_1()
    begin
        EDT('DelA', 1);
        Check('query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure E_DT_DelR_1()
    begin
        EDT('DelR', 1);
        Check('run 1:7 c1 true;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure E_ST_DelA_1()
    begin
        EST('DelA', 1);
        Check('query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;');
    end;

    [Test]
    procedure E_ST_DelR_1()
    begin
        EST('DelR', 1);
        Check('run 1:7 c1 true;query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure G_NT_DelA_1()
    begin
        GNT('DelA');
        Check('ans OK;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure G_NT_DelR_1()
    begin
        GNT('DelR');
        Check('run 1:7 c1 true;ans OK;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('HBT')]
    procedure M_BT_DelA_1()
    begin
        MBT('DelA');
        Check('query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HBT')]
    procedure M_BT_DelR_1()
    begin
        MBT('DelR');
        Check('run 1:7 c1 true;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HDT')]
    procedure M_DT_DelA_1()
    begin
        MDT('DelA');
        Check('query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HDT')]
    procedure M_DT_DelR_1()
    begin
        MDT('DelR');
        Check('run 1:7 c1 true;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure M_NT_DelA_1()
    begin
        MNT('DelA');
        Check('ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HNT')]
    procedure M_NT_DelR_1()
    begin
        MNT('DelR');
        Check('run 1:7 c1 true;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HST')]
    procedure M_ST_DelA_1()
    begin
        MST('DelA');
        Check('query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('HST')]
    procedure M_ST_DelR_1()
    begin
        MST('DelR');
        Check('run 1:7 c1 true;query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;');
    end;

    [Test]
    procedure V_BT_DelA_1()
    begin
        VBT('DelA');
        Check('query OK 1:7 c0;close 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure V_BT_DelR_1()
    begin
        VBT('DelR');
        Check('run 1:7 c1 true;query OK 1:7 c0;close 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure CT_DelA_1()
    begin
        CT('DelA', 1);
        Check('agr 1;agcr 1;act;agr 1;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure CT_DelA_2()
    begin
        CT('DelA', 2);
        Check('agr 1;agcr 1;act;agr 1;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure CT_DelR_1()
    begin
        CT('DelR', 1);
        Check('agr 1;agcr 1;act;run 1:7 c1 true;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure CT_DelR_2()
    begin
        CT('DelR', 2);
        Check('agr 1;agcr 1;act;run 1:7 c2 true;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure CT_DelU_1()
    begin
        CT('DelU', 1);
        Check('agr 1;agcr 1;act;agr 1;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure CT_DelU_2()
    begin
        CT('DelU', 2);
        Check('agr 1;agcr 1;act;agr 1;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure C_DelR_1()
    begin
        C('DelR', 1);
        Check('agr 1;agcr 1;act;run 1:7 c1 false;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure C_DelR_2()
    begin
        C('DelR', 2);
        Check('agr 1;agcr 1;act;run 1:7 c2 false;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure C_OthR_1()
    begin
        C('OthR', 1);
        Check('agr 1;agcr 1;act;query OK 1:7 c0;close 1:7 c0;');
    end;

    [Test]
    procedure C_OthR_2()
    begin
        C('OthR', 2);
        Check('agr 1;agcr 1;act;query OK 1:7 c1;close 1:7 c1;');
    end;

    [Test]
    procedure KT_DelA_E_1()
    begin
        KT('DelA', 1, 'E');
        Check('E.query 1:7 c0;false MissingUIHandler|Unhandled UI: Message boom;false TestPageNotOpened|The TestPage is not open.;false TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure KT_DelA_V_1()
    begin
        KT('DelA', 1, 'V');
        Check('E.query 1:7 c0;true PageCloseRequest|;shown ;true |;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;true |;');
    end;

    [Test]
    procedure KT_DelA_V_2()
    begin
        KT('DelA', 2, 'V');
        Check('E.query 1:7 c1;true PageCloseRequest|;shown ;true |;E.query 1:7 c1;close 1:7 c1;E.close 1:7 c1;true |;');
    end;

    [Test]
    procedure KT_DelR_E_2()
    begin
        KT('DelR', 2, 'E');
        Check('run 1:7 c2 true;E.query 1:7 c1;false MissingUIHandler|Unhandled UI: Message boom;false TestPageNotOpened|The TestPage is not open.;false TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure KT_DelR_V_1()
    begin
        KT('DelR', 1, 'V');
        Check('run 1:7 c1 true;E.query 1:7 c0;true PageCloseRequest|;shown ;true |;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;true |;');
    end;

    [Test]
    procedure K_DelR_E_1()
    begin
        K('DelR', 1, 'E');
        Check('run 1:7 c1 false;E.query 1:7 c0;false MissingUIHandler|Unhandled UI: Message boom;false TestPageNotOpened|The TestPage is not open.;false TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure K_DelR_E_2()
    begin
        K('DelR', 2, 'E');
        Check('run 1:7 c2 false;E.query 1:7 c1;false MissingUIHandler|Unhandled UI: Message boom;false TestPageNotOpened|The TestPage is not open.;false TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure K_DelR_V_1()
    begin
        K('DelR', 1, 'V');
        Check('run 1:7 c1 false;E.query 1:7 c0;true PageCloseRequest|;shown ;true |;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;true |;');
    end;

    [Test]
    procedure K_DelR_V_2()
    begin
        K('DelR', 2, 'V');
        Check('run 1:7 c2 false;E.query 1:7 c1;true PageCloseRequest|;shown ;true |;E.query 1:7 c1;close 1:7 c1;E.close 1:7 c1;true |;');
    end;

    [Test]
    [HandlerFunctions('HCT')]
    procedure L_CT_DelA()
    begin
        LCT('DelA');
        Check('agr 1;agcr 1;agr 1;query LookupCancel 1:7 c0;close 1:7 c0;ans LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('HCT')]
    procedure L_CT_DelR()
    begin
        LCT('DelR');
        Check('agr 1;agcr 1;run 1:7 c1 true;query LookupCancel 1:7 c0;close 1:7 c0;ans LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure L_C_DelR()
    begin
        LC('DelR');
        Check('agr 1;agcr 1;run 1:7 c1 false;query LookupCancel 1:7 c0;close 1:7 c0;ans LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('HCT')]
    procedure Static_CT_DelA()
    begin
        T.Start('DelA', 1);
        T.Add('ans ' + Format(Page.RunModal(Page::"LT GRC V CT")));
        Seen := T.Take();
        Check('agr 1;agcr 1;agr 1;query LookupCancel 1:7 c0;close 1:7 c0;ans LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure Static_C_DelR()
    begin
        T.Start('DelR', 1);
        T.Add('ans ' + Format(Page.RunModal(Page::"LT GRC V C")));
        Seen := T.Take();
        Check('agr 1;agcr 1;run 1:7 c1 false;query LookupCancel 1:7 c0;close 1:7 c0;ans LookupCancel;');
    end;

    [Test]
    procedure X_DelA()
    begin
        X('DelA', '');
        Check('query OK 0:7 c0;X.query OK 0:7 c0;E.query 0:7 c0;close 0:7 c0;X.close 0:7 c0;E.close 0:7 c0;true PageCloseRequest|;false TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure X_DelA_V()
    begin
        X('DelA', 'V');
        Check('query OK 0:7 c0;X.query OK 0:7 c0;E.query 0:7 c0;true PageCloseRequest|;shown ;true |;');
    end;

    [Test]
    procedure X_DelR()
    begin
        X('DelR', '');
        Check('run 1:7 c1 false;query OK 1:7 c0;X.query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;X.close 1:7 c0;E.close 1:7 c0;true PageCloseRequest|;false TestPageNotOpened|The TestPage is not open.;');
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen, 'what ran in this cell');
    end;

    local procedure EB(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC B";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HB(P);
        Seen := T.Take();
    end;

    local procedure ES(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC S";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HS(P);
        Seen := T.Take();
    end;

    local procedure ED(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC D";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HD(P);
        Seen := T.Take();
    end;

    local procedure MN(Act: Text)
    var
        P: Page "LT GRC N";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MB(Act: Text)
    var
        P: Page "LT GRC B";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MS(Act: Text)
    var
        P: Page "LT GRC S";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MD(Act: Text)
    var
        P: Page "LT GRC D";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure VB(Act: Text)
    var
        P: Page "LT GRC B";
        H: TestPage "LT GRC B";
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
        P: Page "LT GRC N";
        Row: Record "LT GRC Row";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        P.GetRecord(Row);
        T.Add('get ' + T.State(Row));
        Seen := T.Take();
    end;

    local procedure EBT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC BT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HBT(P);
        Seen := T.Take();
    end;

    local procedure EST(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC ST";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HST(P);
        Seen := T.Take();
    end;

    local procedure EDT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC DT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        HDT(P);
        Seen := T.Take();
    end;

    local procedure MNT(Act: Text)
    var
        P: Page "LT GRC NT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MBT(Act: Text)
    var
        P: Page "LT GRC BT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MST(Act: Text)
    var
        P: Page "LT GRC ST";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure MDT(Act: Text)
    var
        P: Page "LT GRC DT";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        Seen := T.Take();
    end;

    local procedure VBT(Act: Text)
    var
        P: Page "LT GRC BT";
        H: TestPage "LT GRC BT";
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
        P: Page "LT GRC NT";
        Row: Record "LT GRC Row";
    begin
        T.Start(Act, 1);
        T.Add('ans ' + Format(P.RunModal()));
        P.GetRecord(Row);
        T.Add('get ' + T.State(Row));
        Seen := T.Take();
    end;

    local procedure C(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC V C";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        T.Add('act');
        HC(P);
        Seen := T.Take();
    end;

    local procedure LC(Act: Text)
    var
        P: Page "LT GRC V C";
    begin
        T.Start(Act, 1);
        P.LookupMode(true);
        T.Add('ans ' + Format(P.RunModal()));
        Seen := T.Take();
    end;

    local procedure CT(Act: Text; Rows: Integer)
    var
        P: TestPage "LT GRC V CT";
    begin
        T.Start(Act, Rows);
        P.OpenEdit();
        T.Add('act');
        HCT(P);
        Seen := T.Take();
    end;

    local procedure LCT(Act: Text)
    var
        P: Page "LT GRC V CT";
    begin
        T.Start(Act, 1);
        P.LookupMode(true);
        T.Add('ans ' + Format(P.RunModal()));
        Seen := T.Take();
    end;

    local procedure K(Act: Text; Rows: Integer; Mode: Text)
    var
        P: TestPage "LT GRC V K";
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
    local procedure TryK(var P: TestPage "LT GRC V K")
    begin
        if T.Which() = 'DelA' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [TryFunction]
    local procedure ReadK(var P: TestPage "LT GRC V K")
    begin
        T.Add('shown ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure CloseK(var P: TestPage "LT GRC V K")
    begin
        P.Close();
    end;

    local procedure KT(Act: Text; Rows: Integer; Mode: Text)
    var
        P: TestPage "LT GRC V KT";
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
    local procedure TryKT(var P: TestPage "LT GRC V KT")
    begin
        if T.Which() = 'DelA' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [TryFunction]
    local procedure ReadKT(var P: TestPage "LT GRC V KT")
    begin
        T.Add('shown ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure CloseKT(var P: TestPage "LT GRC V KT")
    begin
        P.Close();
    end;

    local procedure X(Act: Text; Mode: Text)
    var
        P: TestPage "LT GRC V X";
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
    local procedure TryX(var P: TestPage "LT GRC V X")
    begin
        if T.Which() = 'DelA' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [TryFunction]
    local procedure ReadX(var P: TestPage "LT GRC V X")
    begin
        T.Add('shown ' + P.IdCtl.Value());
    end;

    [ModalPageHandler]
    procedure HN(var P: TestPage "LT GRC N")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HB(var P: TestPage "LT GRC B")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HS(var P: TestPage "LT GRC S")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HD(var P: TestPage "LT GRC D")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HNT(var P: TestPage "LT GRC NT")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HBT(var P: TestPage "LT GRC BT")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HST(var P: TestPage "LT GRC ST")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HDT(var P: TestPage "LT GRC DT")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "LT GRC V C")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelU':
                P.DelU.Invoke();
            'AllR':
                P.AllR.Invoke();
            'OthR':
                P.OthR.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HCT(var P: TestPage "LT GRC V CT")
    begin
        case T.Which() of
            'DelA':
                P.DelA.Invoke();
            'DelU':
                P.DelU.Invoke();
            'DelR':
                P.DelR.Invoke();
        end;
    end;

    local procedure Say(Ok: Boolean)
    begin
        T.Add(Format(Ok, 0, 9) + ' ' + GetLastErrorCode() + '|' + GetLastErrorText());
        ClearLastError();
    end;
}
