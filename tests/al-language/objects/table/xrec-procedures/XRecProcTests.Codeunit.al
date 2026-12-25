// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: own objects in XRecProcObjects.al
// Probe (al-runner issue 6924): which xRec a table or table extension procedure reads when other code calls it on a record
//   variable. Test names are <block>_<place>_<route>_<source>_<caller>. Place: the trigger or subscriber that runs (T table,
//   E table extension, S subscriber; V Validate, X validate of the extension field, I Insert, M Modify, D Delete, N Rename).
//   Route: the way from the place to the procedure. The log is tag{No./Name/Mode}: rec = Rec, the place tag = xRec of the
//   trigger (with > after the route), b = base table procedure, e = extension procedure, p = a var parameter given xRec,
//   w = before a write to xRec, < and > = start and end of a nested statement, in<place> = xRec of the nested trigger.
//   The last b after an operation reads the variable when nothing runs on it.
// Facts: a read gives the xRec of the innermost operation that runs on the variable; a by-value copy reads a blank xRec;
//   after the operation the read is blank, except after Rename. A nested Validate from the table's own trigger code shares
//   the outer xRec; one from a codeunit or subscriber, and every nested Modify, has its own, and the outer one is back after it.
//   A Validate that a procedure runs on another variable of the table has its own xRec too (XRecNestOpTests, the *_peer cells).
//   Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 89231 "LT XTP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        S: Codeunit "LT XTP State";
        Drv: Codeunit "LT XTP Driver";

    local procedure Seed(Oper: Text; Place: Text; Route: Text; Source: Text)
    var
        L: Record "LT XTP Line";
        O: Record "LT XTP Other";
    begin
        S.Start('', '', '', '');
        L.DeleteAll(false);
        O.DeleteAll(false);
        L."No." := 'A';
        L.Name := 'ROW';
        L.Mode := 1;
        L.Insert(false);
        L."No." := 'B';
        L.Name := 'BROW';
        L.Insert(false);
        S.Start(Oper, Place, Route, Source);
    end;

    [MessageHandler]
    procedure MsgH(M: Text[1024])
    begin
    end;

    // A read gives the xRec of the operation that runs on the variable, whoever calls the procedure.

    [Test]
    procedure R_TV_cu_std_cu()
    begin
        Seed('V', 'TV', 'cu', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'R_TV_cu_std_cu');
    end;

    [Test]
    procedure R_TV_oth_std_cu()
    begin
        Seed('V', 'TV', 'oth', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'R_TV_oth_std_cu');
    end;

    [Test]
    procedure R_TV_run_std_cu()
    begin
        Seed('V', 'TV', 'run', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'R_TV_run_std_cu');
    end;

    [Test]
    procedure R_SX_rec_std_cu()
    begin
        Seed('X', 'SX', 'rec', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} SX{A/BUF/2} b{A/BUF/2} e{A/BUF/2} SX>{A/BUF/2} > b{//0}', S.Take(), 'R_SX_rec_std_cu');
    end;

    [Test]
    procedure R_SV_ev_std_cu()
    begin
        Seed('V', 'SV', 'ev', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} SV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} SV>{A/BUF/2} > b{//0}', S.Take(), 'R_SV_ev_std_cu');
    end;

    [Test]
    procedure R_TI_ifc_std_cu()
    begin
        Seed('I', 'TI', 'ifc', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} TI{N/BUF/2} b{N/BUF/2} e{N/BUF/2} TI>{N/BUF/2} > b{//0}', S.Take(), 'R_TI_ifc_std_cu');
    end;

    [Test]
    procedure R_TM_deep_std_cu()
    begin
        Seed('M', 'TM', 'deep', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} TM{A/BUF/2} b{A/BUF/2} e{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TM>{A/BUF/2} > b{//0}', S.Take(), 'R_TM_deep_std_cu');
    end;

    [Test]
    procedure R_TD_si_std_cu()
    begin
        Seed('D', 'TD', 'si', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} TD{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TD>{A/BUF/2} > b{//0}', S.Take(), 'R_TD_si_std_cu');
    end;

    [Test]
    procedure R_TN_try_std_cu()
    begin
        Seed('N', 'TN', 'try', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{R/BUF/2} TN{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TN>{A/BUF/2} > b{A/BUF/2}', S.Take(), 'R_TN_try_std_cu');
    end;

    [Test]
    procedure R_EAI_evman_std_cu()
    begin
        Seed('I', 'EAI', 'evman', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} EAI{N/BUF/2} b{N/BUF/2} e{N/BUF/2} EAI>{N/BUF/2} > b{//0}', S.Take(), 'R_EAI_evman_std_cu');
    end;

    [Test]
    procedure R_EBI_own_std_cu()
    begin
        Seed('I', 'EBI', 'own', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} EBI{N/BUF/2} e{N/BUF/2} EBI>{N/BUF/2} > b{//0}', S.Take(), 'R_EBI_own_std_cu');
    end;

    [Test]
    procedure R_EV_rec_std_cu()
    begin
        Seed('V', 'EV', 'rec', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} EV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} EV>{A/BUF/2} > b{//0}', S.Take(), 'R_EV_rec_std_cu');
    end;

    [Test]
    procedure R_XV_rec_std_cu()
    begin
        Seed('X', 'XV', 'rec', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} XV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} XV>{A/BUF/2} > b{//0}', S.Take(), 'R_XV_rec_std_cu');
    end;

    // Subscribers, with and without an xRec parameter.

    [Test]
    procedure R_SM_cu_std_cu()
    begin
        Seed('M', 'SM', 'cu', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} SM{A/BUF/2} b{A/BUF/2} e{A/BUF/2} SM>{A/BUF/2} > b{//0}', S.Take(), 'R_SM_cu_std_cu');
    end;

    [Test]
    procedure R_SN_rec_std_cu()
    begin
        Seed('N', 'SN', 'rec', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{R/BUF/2} SN{A/BUF/2} b{A/BUF/2} e{A/BUF/2} SN>{A/BUF/2} > b{A/BUF/2}', S.Take(), 'R_SN_rec_std_cu');
    end;

    [Test]
    procedure R_SBI_own_std_cu()
    begin
        Seed('I', 'SBI', 'own', 'std');
        Drv.Op();
        Assert.AreEqual(' b{N/BUF/2} e{N/BUF/2} > b{//0}', S.Take(), 'R_SBI_own_std_cu');
    end;

    [Test]
    procedure R_SBI_write_std_cu()
    begin
        Seed('I', 'SBI', 'write', 'std');
        Drv.Op();
        Assert.AreEqual(' w{N/BUF/2} b{N/WRI/2} e{N/WRI/2} > b{//0}', S.Take(), 'R_SBI_write_std_cu');
    end;

    [Test]
    procedure R_SI_cu_std_cu()
    begin
        Seed('I', 'SI', 'cu', 'std');
        Drv.Op();
        Assert.AreEqual(' b{N/BUF/2} e{N/BUF/2} > b{//0}', S.Take(), 'R_SI_cu_std_cu');
    end;

    [Test]
    procedure R_SD_deep_std_cu()
    begin
        Seed('D', 'SD', 'deep', 'std');
        Drv.Op();
        Assert.AreEqual(' b{A/BUF/2} e{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} > b{//0}', S.Take(), 'R_SD_deep_std_cu');
    end;

    // A var parameter given xRec is that xRec; a by-value copy of the record has a blank xRec.

    [Test]
    procedure R_TV_pass_std_cu()
    begin
        Seed('V', 'TV', 'pass', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'R_TV_pass_std_cu');
    end;

    [Test]
    procedure R_SM_pass_std_cu()
    begin
        Seed('M', 'SM', 'pass', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} SM{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} SM>{A/BUF/2} > b{//0}', S.Take(), 'R_SM_pass_std_cu');
    end;

    [Test]
    procedure R_TV_cuval_std_cu()
    begin
        Seed('V', 'TV', 'cuval', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{//0} e{//0} TV>{A/BUF/2} > b{//0}', S.Take(), 'R_TV_cuval_std_cu');
    end;

    [Test]
    procedure R_TI_cuval_std_cu()
    begin
        Seed('I', 'TI', 'cuval', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} TI{N/BUF/2} b{//0} e{//0} TI>{N/BUF/2} > b{//0}', S.Take(), 'R_TI_cuval_std_cu');
    end;

    // A write to xRec in the procedure stays, also for the running trigger.

    [Test]
    procedure R_TV_write_std_cu()
    begin
        Seed('V', 'TV', 'write', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} w{A/BUF/2} b{A/WRI/2} e{A/WRI/2} TV>{A/WRI/2} > b{//0}', S.Take(), 'R_TV_write_std_cu');
    end;

    [Test]
    procedure R_SM_write_std_cu()
    begin
        Seed('M', 'SM', 'write', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} SM{A/BUF/2} w{A/BUF/2} b{A/WRI/2} e{A/WRI/2} SM>{A/WRI/2} > b{//0}', S.Take(), 'R_SM_write_std_cu');
    end;

    // The caller of the operation is no fact.

    [Test]
    procedure C_TV_cu_std_test()
    var
        L: Record "LT XTP Line";
    begin
        Seed('V', 'TV', 'cu', 'std');
        L.Get('A');
        L.Name := 'BUF';
        L.Mode := 2;
        L.Validate(Mode, 5);
        S.Nest(false);
        L.BaseRead();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_test');
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure C_TV_cu_std_handler()
    begin
        Seed('V', 'TV', 'cu', 'std');
        Drv.Op();
        Message('done');
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_handler');
    end;

    [Test]
    procedure C_TV_cu_std_run()
    begin
        Seed('V', 'TV', 'cu', 'std');
        Codeunit.Run(Codeunit::"LT XTP Driver");
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_run');
    end;

    [Test]
    procedure C_TV_cu_std_grun()
    begin
        Seed('V', 'TV', 'cu', 'std');
        Commit();
        if Codeunit.Run(Codeunit::"LT XTP Driver") then;
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_grun');
    end;

    [Test]
    procedure C_TV_cu_std_try()
    begin
        Seed('V', 'TV', 'cu', 'std');
        if Drv.TryOp() then;
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_try');
    end;

    [Test]
    procedure C_TV_cu_std_oval()
    var
        O: Record "LT XTP Other";
    begin
        Seed('V', 'TV', 'cu', 'std');
        O.Validate(Go, 1);
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_oval');
    end;

    [Test]
    procedure C_TV_cu_std_oins()
    var
        O: Record "LT XTP Other";
    begin
        Seed('V', 'TV', 'cu', 'std');
        O.Insert(true);
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_oins');
    end;

    [Test]
    procedure C_TV_cu_std_sub()
    begin
        Seed('V', 'TV', 'cu', 'std');
        Drv.RaiseOp();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_sub');
    end;

    [Test]
    procedure C_TV_cu_std_action()
    var
        C: TestPage "LT XTP Card";
    begin
        Seed('V', 'TV', 'cu', 'std');
        C.OpenEdit();
        C.Go.Invoke();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'C_TV_cu_std_action');
    end;

    [Test]
    procedure C_TI_ev_std_oins()
    var
        O: Record "LT XTP Other";
    begin
        Seed('I', 'TI', 'ev', 'std');
        O.Insert(true);
        Assert.AreEqual(' rec{N/BUF/2} TI{N/BUF/2} b{N/BUF/2} e{N/BUF/2} TI>{N/BUF/2} > b{//0}', S.Take(), 'C_TI_ev_std_oins');
    end;

    [Test]
    procedure C_TD_cu_std_action()
    var
        C: TestPage "LT XTP Card";
    begin
        Seed('D', 'TD', 'cu', 'std');
        C.OpenEdit();
        C.Go.Invoke();
        Assert.AreEqual(' rec{A/BUF/2} TD{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TD>{A/BUF/2} > b{//0}', S.Take(), 'C_TD_cu_std_action');
    end;

    [Test]
    procedure C_TN_cu_std_grun()
    begin
        Seed('N', 'TN', 'cu', 'std');
        Commit();
        if Codeunit.Run(Codeunit::"LT XTP Driver") then;
        Assert.AreEqual(' rec{R/BUF/2} TN{A/BUF/2} b{A/BUF/2} e{A/BUF/2} TN>{A/BUF/2} > b{A/BUF/2}', S.Take(), 'C_TN_cu_std_grun');
    end;

    // The source of the record is no fact.

    [Test]
    procedure S_TV_cu_asg_cu()
    begin
        Seed('V', 'TV', 'cu', 'asg');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/1} b{A/BUF/1} e{A/BUF/1} TV>{A/BUF/1} > b{//0}', S.Take(), 'S_TV_cu_asg_cu');
    end;

    [Test]
    procedure S_TV_cu_find_cu()
    begin
        Seed('V', 'TV', 'cu', 'find');
        Drv.Op();
        Assert.AreEqual(' rec{A/ROW/5} TV{A/ROW/1} b{A/ROW/1} e{A/ROW/1} TV>{A/ROW/1} > b{//0}', S.Take(), 'S_TV_cu_find_cu');
    end;

    [Test]
    procedure S_TV_cu_temp_cu()
    begin
        Seed('V', 'TV', 'cu', 'temp');
        Drv.Op();
        Assert.AreEqual(' rec{A/TBUF/5} TV{A/TBUF/2} b{A/TBUF/2} e{A/TBUF/2} TV>{A/TBUF/2} > b{//0}', S.Take(), 'S_TV_cu_temp_cu');
    end;

    [Test]
    procedure S_EOI_extpass_loop_cu()
    begin
        Seed('I', 'EOI', 'extpass', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} EOI{N2/BROW/1} p{N2/BROW/1} b{N2/BROW/1} e{N2/BROW/1} EOI>{N2/BROW/1} > b{//0}', S.Take(), 'S_EOI_extpass_loop_cu');
    end;

    [Test]
    procedure S_SX_cu_fresh_cu()
    begin
        Seed('X', 'SX', 'cu', 'fresh');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} SX{N/BUF/2} b{N/BUF/2} e{N/BUF/2} SX>{N/BUF/2} > b{//0}', S.Take(), 'S_SX_cu_fresh_cu');
    end;

    // A nest on the same variable: codeunit or subscriber Validate and any Modify get their own xRec, then the outer is back.

    [Test]
    procedure N_TV_cVQ_std_cu()
    begin
        Seed('V', 'TV', 'cVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < inTQ{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_cVQ_std_cu');
    end;

    [Test]
    procedure N_TV_oMT_std_cu()
    begin
        Seed('V', 'TV', 'oMT', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < inEBM{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} inTM{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} inEAM{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} inSM{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_oMT_std_cu');
    end;

    [Test]
    procedure N_TV_cMF_std_cu()
    begin
        Seed('V', 'TV', 'cMF', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < inSM{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_cMF_std_cu');
    end;

    [Test]
    procedure N_SV_oVQ_std_cu()
    begin
        Seed('V', 'SV', 'oVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} SV{A/BUF/2} b{A/BUF/2} < inTQ{A/CHG/5} p{A/CHG/5} b{A/CHG/5} e{A/CHG/5} > b{A/BUF/2} e{A/BUF/2} SV>{A/BUF/2} > b{//0}', S.Take(), 'N_SV_oVQ_std_cu');
    end;

    [Test]
    procedure N_SX_cVQ_std_cu()
    begin
        Seed('X', 'SX', 'cVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} SX{A/BUF/2} b{A/BUF/2} < inTQ{A/CHG/2} p{A/CHG/2} b{A/CHG/2} e{A/CHG/2} > b{A/BUF/2} e{A/BUF/2} SX>{A/BUF/2} > b{//0}', S.Take(), 'N_SX_cVQ_std_cu');
    end;

    [Test]
    procedure N_TI_cVM_std_cu()
    begin
        Seed('I', 'TI', 'cVM', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} TI{N/BUF/2} b{N/BUF/2} < inSBV{N/CHG/2} p{N/CHG/2} b{N/CHG/2} e{N/CHG/2} inTV{N/CHG/2} p{N/CHG/2} b{N/CHG/2} e{N/CHG/2} inEV{N/CHG/2} p{N/CHG/2} b{N/CHG/2} e{N/CHG/2} inSV{N/CHG/2} p{N/CHG/2} b{N/CHG/2} e{N/CHG/2} > b{N/BUF/2} e{N/BUF/2} TI>{N/BUF/2} > b{//0}', S.Take(), 'N_TI_cVM_std_cu');
    end;

    // A Validate that the own code of the table nests shares the outer xRec.

    [Test]
    procedure N_TV_oVQ_std_cu()
    begin
        Seed('V', 'TV', 'oVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < inTQ{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_oVQ_std_cu');
    end;

    [Test]
    procedure N_EV_oVQ_std_cu()
    begin
        Seed('V', 'EV', 'oVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} EV{A/BUF/2} b{A/BUF/2} < inTQ{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} > b{A/BUF/2} e{A/BUF/2} EV>{A/BUF/2} > b{//0}', S.Take(), 'N_EV_oVQ_std_cu');
    end;

    [Test]
    procedure N_TI_oVQ_std_cu()
    begin
        Seed('I', 'TI', 'oVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} TI{N/BUF/2} b{N/BUF/2} < inTQ{N/BUF/2} p{N/BUF/2} b{N/BUF/2} e{N/BUF/2} > b{N/BUF/2} e{N/BUF/2} TI>{N/BUF/2} > b{//0}', S.Take(), 'N_TI_oVQ_std_cu');
    end;

    [Test]
    procedure N_TM_oVQ_std_cu()
    begin
        Seed('M', 'TM', 'oVQ', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/2} TM{A/BUF/2} b{A/BUF/2} < inTQ{A/BUF/2} p{A/BUF/2} b{A/BUF/2} e{A/BUF/2} > b{A/BUF/2} e{A/BUF/2} TM>{A/BUF/2} > b{//0}', S.Take(), 'N_TM_oVQ_std_cu');
    end;

    // Get, Init, assignment and TransferFields on the variable leave xRec unchanged.

    [Test]
    procedure N_TV_cGet_std_cu()
    begin
        Seed('V', 'TV', 'cGet', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_cGet_std_cu');
    end;

    [Test]
    procedure N_TV_cInit_std_cu()
    begin
        Seed('V', 'TV', 'cInit', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_cInit_std_cu');
    end;

    [Test]
    procedure N_TV_cSet_std_cu()
    begin
        Seed('V', 'TV', 'cSet', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_cSet_std_cu');
    end;

    [Test]
    procedure N_TV_cTF_std_cu()
    begin
        Seed('V', 'TV', 'cTF', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'N_TV_cTF_std_cu');
    end;

    // A write inside a write on another variable of the same table: each operation has its own xRec.

    [Test]
    procedure O_EOI_kI_loop_cu()
    begin
        Seed('I', 'EOI', 'kI', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} EOI{N2/BROW/1} b{N2/BROW/1} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{N2/BROW/1} e{N2/BROW/1} EOI>{N2/BROW/1} > b{//0}', S.Take(), 'O_EOI_kI_loop_cu');
    end;

    [Test]
    procedure O_EOI_dI_std_cu()
    begin
        Seed('I', 'EOI', 'dI', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{N/BUF/2} EOI{N/BUF/2} b{N/BUF/2} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{N/BUF/2} e{N/BUF/2} EOI>{N/BUF/2} > b{//0}', S.Take(), 'O_EOI_dI_std_cu');
    end;

    [Test]
    procedure O_TI_cI_loop_cu()
    begin
        Seed('I', 'TI', 'cI', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} TI{N2/BROW/1} b{N2/BROW/1} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{N2/BROW/1} e{N2/BROW/1} TI>{N2/BROW/1} > b{//0}', S.Take(), 'O_TI_cI_loop_cu');
    end;

    [Test]
    procedure O_TI_iI_loop_cu()
    begin
        Seed('I', 'TI', 'iI', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} TI{N2/BROW/1} b{N2/BROW/1} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{N2/BROW/1} e{N2/BROW/1} TI>{N2/BROW/1} > b{//0}', S.Take(), 'O_TI_iI_loop_cu');
    end;

    [Test]
    procedure O_EOI_xI_loop_cu()
    begin
        Seed('I', 'EOI', 'xI', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} EOI{N2/BROW/1} b{N2/BROW/1} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{N2/BROW/1} e{N2/BROW/1} EOI>{N2/BROW/1} > b{//0}', S.Take(), 'O_EOI_xI_loop_cu');
    end;

    [Test]
    procedure O_TV_kI_std_cu()
    begin
        Seed('V', 'TV', 'kI', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} TV{A/BUF/2} b{A/BUF/2} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{A/BUF/2} e{A/BUF/2} TV>{A/BUF/2} > b{//0}', S.Take(), 'O_TV_kI_std_cu');
    end;

    [Test]
    procedure O_SV_hI_std_cu()
    begin
        Seed('V', 'SV', 'hI', 'std');
        Drv.Op();
        Assert.AreEqual(' rec{A/BUF/5} SV{A/BUF/2} b{A/BUF/2} < b{LOC/LBUF/0} e{LOC/LBUF/0} inEBI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inTI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEOI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} inEAI{LOC/LBUF/0} p{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} b{LOC/LBUF/0} e{LOC/LBUF/0} > b{A/BUF/2} e{A/BUF/2} SV>{A/BUF/2} > b{//0}', S.Take(), 'O_SV_hI_std_cu');
    end;

    [Test]
    procedure O_EOI_cM_loop_cu()
    begin
        Seed('I', 'EOI', 'cM', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} EOI{N2/BROW/1} b{N2/BROW/1} < inEBM{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} inTM{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} inEAM{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} inSM{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} > b{N2/BROW/1} e{N2/BROW/1} EOI>{N2/BROW/1} > b{//0}', S.Take(), 'O_EOI_cM_loop_cu');
    end;

    [Test]
    procedure O_EOI_zD_loop_cu()
    begin
        Seed('I', 'EOI', 'zD', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} EOI{N2/BROW/1} b{N2/BROW/1} < inEBD{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} inTD{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} inEAD{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} > b{N2/BROW/1} e{N2/BROW/1} EOI>{N2/BROW/1} > b{//0}', S.Take(), 'O_EOI_zD_loop_cu');
    end;

    [Test]
    procedure O_EOI_kV_loop_cu()
    begin
        Seed('I', 'EOI', 'kV', 'loop');
        Drv.Op();
        Assert.AreEqual(' rec{N2/BROW/1} EOI{N2/BROW/1} b{N2/BROW/1} < inTQ{B/LBUF/1} p{B/LBUF/1} b{B/LBUF/1} e{B/LBUF/1} > b{N2/BROW/1} e{N2/BROW/1} EOI>{N2/BROW/1} > b{//0}', S.Take(), 'O_EOI_kV_loop_cu');
    end;
}
