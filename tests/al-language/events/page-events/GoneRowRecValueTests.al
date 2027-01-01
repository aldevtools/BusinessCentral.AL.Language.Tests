// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Fixtures used: GoneRowRecValueFixtures.al (tables 91180 and 91181, log and objects from 91180)
// Probe: every expected line was recorded on a BC 28.5 service tier with a standalone app (al-runner issue 12725).
// local object: the test codeunit and the fixtures in GoneRowRecValueFixtures.al.
// Facts: what Rec holds in the close triggers, in the close events and for the caller after an action deleted the row of
//   a card. Each test starts from a fresh set of rows and compares one line of everything that ran.
// Cell names: block _ variant _ route and rows. Route T: temporary source, OnAction. R: database, a RunObject codeunit
//   with TableNo. C: database, OnAction. Rows 2: the first of two rows; 1: the only row.
//   B1: no subscriber (none), an unbound (unb) or bound (bnd) manual subscriber; pages with (B) and without (N) close
//   triggers. B2: a ListPart (lp) or CardPart (cp) without close code. B3: Del, a write before the delete (WDel, VDel
//   with Validate) or after it (DelW); v: page with SourceTableView, o: without. B4: what the action does to the view of
//   Rec before the delete (marks, a filter, Reset, key, direction). B5: non-modal Run of a Page variable, then its
//   procedure, without or with a bound subscriber.
//   In a log line, "run" is the codeunit the action runs, "did" Rec after the delete, "E." an event subscriber, "now"
//   what a procedure of the page returns, "get" what GetRecord returns, and "1:7 c0" is Id, Num and Count of that Rec.
// Not measured here: BC 27.5 and 29.0.
// BC versions: 27 to 29 (CI matrix)


codeunit 91184 "LT GRR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT GRR Trace";
        Seen: Text;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B1_none_B_T2()
    begin
        TB('Del', 2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B1_none_B_T1()
    begin
        TB('Del', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B1_none_B_R2()
    begin
        DB('Del', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B1_none_B_R1()
    begin
        DB('Del', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B1_none_B_C2()
    begin
        DB('Del', 2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B1_none_B_C1()
    begin
        DB('Del', 1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TN')]
    procedure B1_none_N_T2()
    begin
        TN('Del', 2);
        Check('did 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TN')]
    procedure B1_none_N_T1()
    begin
        TN('Del', 1);
        Check('did 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DN')]
    procedure B1_none_N_R2()
    begin
        DN('Del', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DN')]
    procedure B1_none_N_R1()
    begin
        DN('Del', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DN')]
    procedure B1_none_N_C2()
    begin
        DN('Del', 2, false);
        Check('did 1:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DN')]
    procedure B1_none_N_C1()
    begin
        DN('Del', 1, false);
        Check('did 1:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TBS')]
    procedure B1_unb_B_T2()
    begin
        TBS(2, false);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TBS')]
    procedure B1_unb_B_T1()
    begin
        TBS(1, false);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_unb_B_R2()
    begin
        DBS(2, true, false);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_unb_B_R1()
    begin
        DBS(1, true, false);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_unb_B_C2()
    begin
        DBS(2, false, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_unb_B_C1()
    begin
        DBS(1, false, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TNS')]
    procedure B1_unb_N_T2()
    begin
        TNS(2, false);
        Check('did 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TNS')]
    procedure B1_unb_N_T1()
    begin
        TNS(1, false);
        Check('did 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_unb_N_R2()
    begin
        DNS(2, true, false);
        Check('run 1:7 c2 false;did 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_unb_N_R1()
    begin
        DNS(1, true, false);
        Check('run 1:7 c1 false;did 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_unb_N_C2()
    begin
        DNS(2, false, false);
        Check('did 1:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_unb_N_C1()
    begin
        DNS(1, false, false);
        Check('did 1:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TBS')]
    procedure B1_bnd_B_T2()
    begin
        TBS(2, true);
        Check('did 1:7 c1;query OK 1:7 c1;E.query 1:7 c1;close 1:7 c1;E.close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TBS')]
    procedure B1_bnd_B_T1()
    begin
        TBS(1, true);
        Check('did 1:7 c0;query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_bnd_B_R2()
    begin
        DBS(2, true, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;E.query 1:7 c1;close 1:7 c1;E.close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_bnd_B_R1()
    begin
        DBS(1, true, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;E.query 1:7 c0;close 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_bnd_B_C2()
    begin
        DBS(2, false, true);
        Check('did 1:7 c1;query OK 2:7 c1;E.query 2:7 c1;close 2:7 c1;E.close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DBS')]
    procedure B1_bnd_B_C1()
    begin
        DBS(1, false, true);
        Check('did 1:7 c0;query OK 0:7 c0;E.query 0:7 c0;close 0:7 c0;E.close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TNS')]
    procedure B1_bnd_N_T2()
    begin
        TNS(2, true);
        Check('did 1:7 c1;E.query 1:7 c1;E.close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TNS')]
    procedure B1_bnd_N_T1()
    begin
        TNS(1, true);
        Check('did 1:7 c0;E.query 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_bnd_N_R2()
    begin
        DNS(2, true, true);
        Check('run 1:7 c2 false;did 1:7 c1;E.query 1:7 c1;E.close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_bnd_N_R1()
    begin
        DNS(1, true, true);
        Check('run 1:7 c1 false;did 1:7 c0;E.query 1:7 c0;E.close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_bnd_N_C2()
    begin
        DNS(2, false, true);
        Check('did 1:7 c1;E.query 2:7 c1;E.close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DNS')]
    procedure B1_bnd_N_C1()
    begin
        DNS(1, false, true);
        Check('did 1:7 c0;E.query 0:7 c0;E.close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TL')]
    procedure B2_lp_T2()
    begin
        TL(2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TL')]
    procedure B2_lp_T1()
    begin
        TL(1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DL')]
    procedure B2_lp_R2()
    begin
        DL(2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DL')]
    procedure B2_lp_R1()
    begin
        DL(1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DL')]
    procedure B2_lp_C2()
    begin
        DL(2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DL')]
    procedure B2_lp_C1()
    begin
        DL(1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TC')]
    procedure B2_cp_T2()
    begin
        TC(2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TC')]
    procedure B2_cp_T1()
    begin
        TC(1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DC')]
    procedure B2_cp_R2()
    begin
        DC(2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DC')]
    procedure B2_cp_R1()
    begin
        DC(1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DC')]
    procedure B2_cp_C2()
    begin
        DC(2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DC')]
    procedure B2_cp_C1()
    begin
        DC(1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B3_WDel_v_T2()
    begin
        TB('WDel', 2);
        Check('did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B3_WDel_v_T1()
    begin
        TB('WDel', 1);
        Check('did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_WDel_v_R2()
    begin
        DB('WDel', 2, true);
        Check('run 1:7 c2 false;did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_WDel_v_R1()
    begin
        DB('WDel', 1, true);
        Check('run 1:7 c1 false;did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_WDel_v_C2()
    begin
        DB('WDel', 2, false);
        Check('did 1:9 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_WDel_v_C1()
    begin
        DB('WDel', 1, false);
        Check('did 1:9 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B3_VDel_v_T2()
    begin
        TB('VDel', 2);
        Check('did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B3_VDel_v_T1()
    begin
        TB('VDel', 1);
        Check('did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_VDel_v_R2()
    begin
        DB('VDel', 2, true);
        Check('run 1:7 c2 false;did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_VDel_v_R1()
    begin
        DB('VDel', 1, true);
        Check('run 1:7 c1 false;did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_VDel_v_C2()
    begin
        DB('VDel', 2, false);
        Check('did 1:9 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_VDel_v_C1()
    begin
        DB('VDel', 1, false);
        Check('did 1:9 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B3_DelW_v_T2()
    begin
        TB('DelW', 2);
        Check('did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B3_DelW_v_T1()
    begin
        TB('DelW', 1);
        Check('did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_DelW_v_R2()
    begin
        DB('DelW', 2, true);
        Check('run 1:7 c2 false;did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_DelW_v_R1()
    begin
        DB('DelW', 1, true);
        Check('run 1:7 c1 false;did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_DelW_v_C2()
    begin
        DB('DelW', 2, false);
        Check('did 1:9 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B3_DelW_v_C1()
    begin
        DB('DelW', 1, false);
        Check('did 1:9 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_Del_o_T2()
    begin
        TV0('Del', 2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_Del_o_T1()
    begin
        TV0('Del', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_Del_o_R2()
    begin
        DV0('Del', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_Del_o_R1()
    begin
        DV0('Del', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_Del_o_C2()
    begin
        DV0('Del', 2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_Del_o_C1()
    begin
        DV0('Del', 1, false);
        Check('did 1:7 c0;query OK 0:0 c0;close 0:0 c0;ans OK;now 0:0 c0;get 0:0 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_WDel_o_T2()
    begin
        TV0('WDel', 2);
        Check('did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_WDel_o_T1()
    begin
        TV0('WDel', 1);
        Check('did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_WDel_o_R2()
    begin
        DV0('WDel', 2, true);
        Check('run 1:7 c2 false;did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_WDel_o_R1()
    begin
        DV0('WDel', 1, true);
        Check('run 1:7 c1 false;did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_WDel_o_C2()
    begin
        DV0('WDel', 2, false);
        Check('did 1:9 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_WDel_o_C1()
    begin
        DV0('WDel', 1, false);
        Check('did 1:9 c0;query OK 0:0 c0;close 0:0 c0;ans OK;now 0:0 c0;get 0:0 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_VDel_o_T2()
    begin
        TV0('VDel', 2);
        Check('did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_VDel_o_T1()
    begin
        TV0('VDel', 1);
        Check('did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_VDel_o_R2()
    begin
        DV0('VDel', 2, true);
        Check('run 1:7 c2 false;did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_VDel_o_R1()
    begin
        DV0('VDel', 1, true);
        Check('run 1:7 c1 false;did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_VDel_o_C2()
    begin
        DV0('VDel', 2, false);
        Check('did 1:9 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_VDel_o_C1()
    begin
        DV0('VDel', 1, false);
        Check('did 1:9 c0;query OK 0:0 c0;close 0:0 c0;ans OK;now 0:0 c0;get 0:0 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_DelW_o_T2()
    begin
        TV0('DelW', 2);
        Check('did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TV0')]
    procedure B3_DelW_o_T1()
    begin
        TV0('DelW', 1);
        Check('did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_DelW_o_R2()
    begin
        DV0('DelW', 2, true);
        Check('run 1:7 c2 false;did 1:9 c1;query OK 1:9 c1;close 1:9 c1;ans OK;now 1:9 c1;get 1:9 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_DelW_o_R1()
    begin
        DV0('DelW', 1, true);
        Check('run 1:7 c1 false;did 1:9 c0;query OK 1:9 c0;close 1:9 c0;ans OK;now 1:9 c0;get 1:9 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_DelW_o_C2()
    begin
        DV0('DelW', 2, false);
        Check('did 1:9 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DV0')]
    procedure B3_DelW_o_C1()
    begin
        DV0('DelW', 1, false);
        Check('did 1:9 c0;query OK 0:0 c0;close 0:0 c0;ans OK;now 0:0 c0;get 0:0 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_MarkDel_T2()
    begin
        TB('MarkDel', 2);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_MarkDel_T1()
    begin
        TB('MarkDel', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkDel_R2()
    begin
        DB('MarkDel', 2, true);
        Check('run 1:7 c2 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkDel_R1()
    begin
        DB('MarkDel', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkDel_C2()
    begin
        DB('MarkDel', 2, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkDel_C1()
    begin
        DB('MarkDel', 1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_MarkOpen_T2()
    begin
        TB('MarkOpen', 2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_MarkOpen_T1()
    begin
        TB('MarkOpen', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkOpen_R2()
    begin
        DB('MarkOpen', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkOpen_R1()
    begin
        DB('MarkOpen', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkOpen_C2()
    begin
        DB('MarkOpen', 2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_MarkOpen_C1()
    begin
        DB('MarkOpen', 1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_RangeIn_T2()
    begin
        TB('RangeIn', 2);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_RangeIn_T1()
    begin
        TB('RangeIn', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeIn_R2()
    begin
        DB('RangeIn', 2, true);
        Check('run 1:7 c2 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeIn_R1()
    begin
        DB('RangeIn', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeIn_C2()
    begin
        DB('RangeIn', 2, false);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeIn_C1()
    begin
        DB('RangeIn', 1, false);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_RangeOut_T2()
    begin
        TB('RangeOut', 2);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_RangeOut_T1()
    begin
        TB('RangeOut', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeOut_R2()
    begin
        DB('RangeOut', 2, true);
        Check('run 1:7 c2 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeOut_R1()
    begin
        DB('RangeOut', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeOut_C2()
    begin
        DB('RangeOut', 2, false);
        Check('did 1:7 c0;query OK 99:7 c0;close 99:7 c0;ans OK;now 99:7 c0;get 99:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_RangeOut_C1()
    begin
        DB('RangeOut', 1, false);
        Check('did 1:7 c0;query OK 99:7 c0;close 99:7 c0;ans OK;now 99:7 c0;get 99:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_Reset_T2()
    begin
        TB('Reset', 2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_Reset_T1()
    begin
        TB('Reset', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Reset_R2()
    begin
        DB('Reset', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Reset_R1()
    begin
        DB('Reset', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Reset_C2()
    begin
        DB('Reset', 2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Reset_C1()
    begin
        DB('Reset', 1, false);
        Check('did 1:7 c0;query OK 0:0 c0;close 0:0 c0;ans OK;now 0:0 c0;get 0:0 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_Key_T2()
    begin
        TB('Key', 2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_Key_T1()
    begin
        TB('Key', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Key_R2()
    begin
        DB('Key', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Key_R1()
    begin
        DB('Key', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Key_C2()
    begin
        DB('Key', 2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Key_C1()
    begin
        DB('Key', 1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_Desc_T2()
    begin
        TB('Desc', 2);
        Check('did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c2;');
    end;

    [Test]
    [HandlerFunctions('H_TB')]
    procedure B4_Desc_T1()
    begin
        TB('Desc', 1);
        Check('did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Desc_R2()
    begin
        DB('Desc', 2, true);
        Check('run 1:7 c2 false;did 1:7 c1;query OK 1:7 c1;close 1:7 c1;ans OK;now 1:7 c1;get 1:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Desc_R1()
    begin
        DB('Desc', 1, true);
        Check('run 1:7 c1 false;did 1:7 c0;query OK 1:7 c0;close 1:7 c0;ans OK;now 1:7 c0;get 1:7 c0;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Desc_C2()
    begin
        DB('Desc', 2, false);
        Check('did 1:7 c1;query OK 2:7 c1;close 2:7 c1;ans OK;now 2:7 c1;get 2:7 c1;');
    end;

    [Test]
    [HandlerFunctions('H_DB')]
    procedure B4_Desc_C1()
    begin
        DB('Desc', 1, false);
        Check('did 1:7 c0;query OK 0:7 c0;close 0:7 c0;ans OK;now 0:7 c0;get 0:7 c0;');
    end;

    [Test]
    procedure B5_none_T2()
    var
        P: Page "LT GRR TN";
        H: TestPage "LT GRR TN";
    begin
        T.Start('Del', 2, false);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_TN(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c1;now 0:0 c0;');
    end;

    [Test]
    procedure B5_none_T1()
    var
        P: Page "LT GRR TN";
        H: TestPage "LT GRR TN";
    begin
        T.Start('Del', 1, false);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_TN(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure B5_none_R2()
    var
        P: Page "LT GRR DN";
        H: TestPage "LT GRR DN";
    begin
        T.Start('Del', 2, true);
        H.Trap();
        P.Run();
        H.DelR.Invoke();
        T.Add('now ' + P.Now());
        if Close_DN(H) then T.Add('was open');
        Seen := T.Take();
        Check('run 1:7 c2 false;did 1:7 c1;now 0:0 c1;');
    end;

    [Test]
    procedure B5_none_R1()
    var
        P: Page "LT GRR DN";
        H: TestPage "LT GRR DN";
    begin
        T.Start('Del', 1, true);
        H.Trap();
        P.Run();
        H.DelR.Invoke();
        T.Add('now ' + P.Now());
        if Close_DN(H) then T.Add('was open');
        Seen := T.Take();
        Check('run 1:7 c1 false;did 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure B5_none_C2()
    var
        P: Page "LT GRR DN";
        H: TestPage "LT GRR DN";
    begin
        T.Start('Del', 2, false);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_DN(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c1;now 0:0 c1;');
    end;

    [Test]
    procedure B5_none_C1()
    var
        P: Page "LT GRR DN";
        H: TestPage "LT GRR DN";
    begin
        T.Start('Del', 1, false);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_DN(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure B5_bnd_T2()
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR TNS";
        H: TestPage "LT GRR TNS";
    begin
        T.Start('Del', 2, false);
        BindSubscription(S);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_TNS(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c1;E.query 1:7 c1;E.close 1:7 c1;now 0:0 c0;');
    end;

    [Test]
    procedure B5_bnd_T1()
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR TNS";
        H: TestPage "LT GRR TNS";
    begin
        T.Start('Del', 1, false);
        BindSubscription(S);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_TNS(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c0;E.query 1:7 c0;E.close 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure B5_bnd_R2()
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR DNS";
        H: TestPage "LT GRR DNS";
    begin
        T.Start('Del', 2, true);
        BindSubscription(S);
        H.Trap();
        P.Run();
        H.DelR.Invoke();
        T.Add('now ' + P.Now());
        if Close_DNS(H) then T.Add('was open');
        Seen := T.Take();
        Check('run 1:7 c2 false;did 1:7 c1;E.query 1:7 c1;E.close 1:7 c1;now 0:0 c1;');
    end;

    [Test]
    procedure B5_bnd_R1()
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR DNS";
        H: TestPage "LT GRR DNS";
    begin
        T.Start('Del', 1, true);
        BindSubscription(S);
        H.Trap();
        P.Run();
        H.DelR.Invoke();
        T.Add('now ' + P.Now());
        if Close_DNS(H) then T.Add('was open');
        Seen := T.Take();
        Check('run 1:7 c1 false;did 1:7 c0;E.query 1:7 c0;E.close 1:7 c0;now 0:0 c0;');
    end;

    [Test]
    procedure B5_bnd_C2()
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR DNS";
        H: TestPage "LT GRR DNS";
    begin
        T.Start('Del', 2, false);
        BindSubscription(S);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_DNS(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c1;E.query 2:7 c1;E.close 2:7 c1;now 0:0 c1;');
    end;

    [Test]
    procedure B5_bnd_C1()
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR DNS";
        H: TestPage "LT GRR DNS";
    begin
        T.Start('Del', 1, false);
        BindSubscription(S);
        H.Trap();
        P.Run();
        H.DelA.Invoke();
        T.Add('now ' + P.Now());
        if Close_DNS(H) then T.Add('was open');
        Seen := T.Take();
        Check('did 1:7 c0;E.query 0:7 c0;E.close 0:7 c0;now 0:0 c0;');
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen, 'what ran in this cell');
    end;

    [TryFunction]
    local procedure Close_TN(var H: TestPage "LT GRR TN")
    begin
        H.Close();
    end;

    [TryFunction]
    local procedure Close_DN(var H: TestPage "LT GRR DN")
    begin
        H.Close();
    end;

    [TryFunction]
    local procedure Close_TNS(var H: TestPage "LT GRR TNS")
    begin
        H.Close();
    end;

    [TryFunction]
    local procedure Close_DNS(var H: TestPage "LT GRR DNS")
    begin
        H.Close();
    end;

    local procedure TB(Op: Text; Rows: Integer)
    var
        P: Page "LT GRR TB";
        R: Record "LT GRR Row";
    begin
        T.Start(Op, Rows, false);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure TN(Op: Text; Rows: Integer)
    var
        P: Page "LT GRR TN";
        R: Record "LT GRR Row";
    begin
        T.Start(Op, Rows, false);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DB(Op: Text; Rows: Integer; RunObj: Boolean)
    var
        P: Page "LT GRR DB";
        R: Record "LT GRR Row";
    begin
        T.Start(Op, Rows, RunObj);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DN(Op: Text; Rows: Integer; RunObj: Boolean)
    var
        P: Page "LT GRR DN";
        R: Record "LT GRR Row";
    begin
        T.Start(Op, Rows, RunObj);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure TBS(Rows: Integer; Bind: Boolean)
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR TBS";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, false);
        if Bind then BindSubscription(S);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure TNS(Rows: Integer; Bind: Boolean)
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR TNS";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, false);
        if Bind then BindSubscription(S);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DBS(Rows: Integer; RunObj: Boolean; Bind: Boolean)
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR DBS";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, RunObj);
        if Bind then BindSubscription(S);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DNS(Rows: Integer; RunObj: Boolean; Bind: Boolean)
    var
        S: Codeunit "LT GRR Subs";
        P: Page "LT GRR DNS";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, RunObj);
        if Bind then BindSubscription(S);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure TL(Rows: Integer)
    var
        P: Page "LT GRR TL";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, false);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure TC(Rows: Integer)
    var
        P: Page "LT GRR TC";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, false);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DL(Rows: Integer; RunObj: Boolean)
    var
        P: Page "LT GRR DL";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, RunObj);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DC(Rows: Integer; RunObj: Boolean)
    var
        P: Page "LT GRR DC";
        R: Record "LT GRR Row";
    begin
        T.Start('Del', Rows, RunObj);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure TV0(Op: Text; Rows: Integer)
    var
        P: Page "LT GRR TV0";
        R: Record "LT GRR Row";
    begin
        T.Start(Op, Rows, false);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    local procedure DV0(Op: Text; Rows: Integer; RunObj: Boolean)
    var
        P: Page "LT GRR DV0";
        R: Record "LT GRR Row";
    begin
        T.Start(Op, Rows, RunObj);
        T.Add('ans ' + Format(P.RunModal()));
        T.Add('now ' + P.Now());
        P.GetRecord(R);
        T.Add('get ' + T.State(R));
        Seen := T.Take();
    end;

    [ModalPageHandler]
    procedure H_TB(var P: TestPage "LT GRR TB")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TN(var P: TestPage "LT GRR TN")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TBS(var P: TestPage "LT GRR TBS")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TNS(var P: TestPage "LT GRR TNS")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TL(var P: TestPage "LT GRR TL")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TC(var P: TestPage "LT GRR TC")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TV0(var P: TestPage "LT GRR TV0")
    begin
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DB(var P: TestPage "LT GRR DB")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DN(var P: TestPage "LT GRR DN")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DBS(var P: TestPage "LT GRR DBS")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DNS(var P: TestPage "LT GRR DNS")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DL(var P: TestPage "LT GRR DL")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DC(var P: TestPage "LT GRR DC")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure H_DV0(var P: TestPage "LT GRR DV0")
    begin
        if T.UsesRunObject() then P.DelR.Invoke() else P.DelA.Invoke();
    end;
}
