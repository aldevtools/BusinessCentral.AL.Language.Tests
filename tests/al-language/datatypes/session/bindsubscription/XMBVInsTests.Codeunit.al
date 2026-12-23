// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the XMB V objects of XRecManualBindTrigObjects.al (78160-78164), "XMB Log".
// Probe (al-runner issue 6924, second part): the xRec a table procedure reads when the subscriber of an event raised under a
//   trigger calls it on its Rec, for one act (Ins), over the raise sites and publishers, with static, manual and manual
//   SingleInstance subscribers side by side. Written against BC 29.0, 28.5 and 27.5 in a standalone app with the same objects;
//   all three gave the same values.
// Acts: Val = Get, Mark := 'NEW', Validate(Fld, 'f1'); ValM = the same, the subscriber also calls Rec.Modify(false); Ins = Init,
//   Fld 'f0', Mark 'NEW', Insert(true); Mod = Get, Mark := 'NEW', Fld := 'f1', Modify(true); Del = Get, Mark := 'NEW',
//   Delete(true). The stored row before the act holds f0|g0.
// Raise sites (Via): TD table event straight from the trigger, TX table event with (Rec, xRec) straight from the trigger, TP
//   table event from a table procedure the trigger calls, CD codeunit event through a codeunit procedure the trigger calls with
//   Rec by var, CP the same through a table procedure. Subscribers: S static, M manual bound, M0 manual never bound, M2 two
//   manual instances bound (ids 1 and 2), I manual SingleInstance bound.
// Facts:
//   - Static, manual and manual SingleInstance subscribers see the same values on every act and raise site. A never bound
//     manual subscriber runs nothing; each bound instance runs once, in binding order, the second sees the first's changes.
//   - The table procedure the subscriber calls on its Rec reads the trigger's xRec on every raise site and publisher: Validate
//     f0|NEW (the record before the Validate, not the stored row f0|g0); OnInsert, OnModify and OnDelete the record as handed
//     to Insert, Modify or Delete (f0|NEW, f1|NEW, f0|NEW). It reads it again after the subscriber changed Rec.Mark, also after
//     Rec.Modify(false): xRec keeps the trigger's value. On TX a change of the xRec parameter is what the procedure and the
//     trigger read after.
//   - The subscriber's Rec changes reach the trigger and the caller. Validate writes nothing (db f0|g0) unless the subscriber
//     calls Rec.Modify(false) (db holds the change). OnInsert and OnModify changes are stored; Delete leaves no row.
// BC versions: 27, 28, 29

codeunit 78167 "XMB V Ins Tests"
{
    Subtype = Test;

    [Test]
    procedure Ins_TD_S()
    var
        R: Record "XMB V Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'S';
        R.Via := 'TD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        ObserveAll(Observer, R);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'S V rec=f0|NEW');
        Observer.Expect('l3', 'S V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'S V P2 rec=f0|NEWSV; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWSV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWSV;');
        Observer.Expect('db', 'f0|NEWSV;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TD_M()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M V rec=f0|NEW');
        Observer.Expect('l3', 'M V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M V P2 rec=f0|NEWMV; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWMV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWMV;');
        Observer.Expect('db', 'f0|NEWMV;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TD_M0()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'T INS post rec=f0|NEW x=f0|NEW');
        Observer.Expect('caller', 'f0|NEW');
        Observer.Expect('db', 'f0|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TD_M2()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Sub2: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired1', '1');
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M1 V rec=f0|NEW');
        Observer.Expect('l3', 'M1 V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M1 V P2 rec=f0|NEWM1V; x=f0|NEW');
        Observer.Expect('l5', 'M2 V rec=f0|NEWM1V;');
        Observer.Expect('l6', 'M2 V P1 rec=f0|NEWM1V; x=f0|NEW');
        Observer.Expect('l7', 'M2 V P2 rec=f0|NEWM1V;M2V; x=f0|NEW');
        Observer.Expect('l8', 'T INS post rec=f0|NEWM1V;M2V; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWM1V;M2V;');
        Observer.Expect('db', 'f0|NEWM1V;M2V;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TX_S()
    var
        R: Record "XMB V Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'S';
        R.Via := 'TX';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        ObserveAll(Observer, R);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'S VX rec=f0|NEW x=f0|NEW');
        Observer.Expect('l3', 'S VX P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'S VX P2 rec=f0|NEWSVX; x=f0|NEWxSVX;');
        Observer.Expect('l5', 'T INS post rec=f0|NEWSVX; x=f0|NEWxSVX;');
        Observer.Expect('caller', 'f0|NEWSVX;');
        Observer.Expect('db', 'f0|NEWSVX;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TX_M()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TX';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M VX rec=f0|NEW x=f0|NEW');
        Observer.Expect('l3', 'M VX P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M VX P2 rec=f0|NEWMVX; x=f0|NEWxMVX;');
        Observer.Expect('l5', 'T INS post rec=f0|NEWMVX; x=f0|NEWxMVX;');
        Observer.Expect('caller', 'f0|NEWMVX;');
        Observer.Expect('db', 'f0|NEWMVX;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TX_M0()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TX';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'T INS post rec=f0|NEW x=f0|NEW');
        Observer.Expect('caller', 'f0|NEW');
        Observer.Expect('db', 'f0|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TX_M2()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Sub2: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TX';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired1', '1');
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M1 VX rec=f0|NEW x=f0|NEW');
        Observer.Expect('l3', 'M1 VX P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M1 VX P2 rec=f0|NEWM1VX; x=f0|NEWxM1VX;');
        Observer.Expect('l5', 'M2 VX rec=f0|NEWM1VX; x=f0|NEWxM1VX;');
        Observer.Expect('l6', 'M2 VX P1 rec=f0|NEWM1VX; x=f0|NEWxM1VX;');
        Observer.Expect('l7', 'M2 VX P2 rec=f0|NEWM1VX;M2VX; x=f0|NEWxM1VX;xM2VX;');
        Observer.Expect('l8', 'T INS post rec=f0|NEWM1VX;M2VX; x=f0|NEWxM1VX;xM2VX;');
        Observer.Expect('caller', 'f0|NEWM1VX;M2VX;');
        Observer.Expect('db', 'f0|NEWM1VX;M2VX;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TP_S()
    var
        R: Record "XMB V Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'S';
        R.Via := 'TP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        ObserveAll(Observer, R);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'S V rec=f0|NEW');
        Observer.Expect('l3', 'S V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'S V P2 rec=f0|NEWSV; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWSV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWSV;');
        Observer.Expect('db', 'f0|NEWSV;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TP_M()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M V rec=f0|NEW');
        Observer.Expect('l3', 'M V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M V P2 rec=f0|NEWMV; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWMV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWMV;');
        Observer.Expect('db', 'f0|NEWMV;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TP_M0()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'T INS post rec=f0|NEW x=f0|NEW');
        Observer.Expect('caller', 'f0|NEW');
        Observer.Expect('db', 'f0|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TP_M2()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Sub2: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'TP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired1', '1');
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M1 V rec=f0|NEW');
        Observer.Expect('l3', 'M1 V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M1 V P2 rec=f0|NEWM1V; x=f0|NEW');
        Observer.Expect('l5', 'M2 V rec=f0|NEWM1V;');
        Observer.Expect('l6', 'M2 V P1 rec=f0|NEWM1V; x=f0|NEW');
        Observer.Expect('l7', 'M2 V P2 rec=f0|NEWM1V;M2V; x=f0|NEW');
        Observer.Expect('l8', 'T INS post rec=f0|NEWM1V;M2V; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWM1V;M2V;');
        Observer.Expect('db', 'f0|NEWM1V;M2V;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CD_S()
    var
        R: Record "XMB V Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'S';
        R.Via := 'CD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        ObserveAll(Observer, R);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'S CU rec=f0|NEW');
        Observer.Expect('l3', 'S CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'S CU P2 rec=f0|NEWSCU; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWSCU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWSCU;');
        Observer.Expect('db', 'f0|NEWSCU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CD_M()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'CD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M CU rec=f0|NEW');
        Observer.Expect('l3', 'M CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M CU P2 rec=f0|NEWMCU; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWMCU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWMCU;');
        Observer.Expect('db', 'f0|NEWMCU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CD_M0()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'CD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'T INS post rec=f0|NEW x=f0|NEW');
        Observer.Expect('caller', 'f0|NEW');
        Observer.Expect('db', 'f0|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CD_M2()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Sub2: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'CD';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired1', '1');
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M1 CU rec=f0|NEW');
        Observer.Expect('l3', 'M1 CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M1 CU P2 rec=f0|NEWM1CU; x=f0|NEW');
        Observer.Expect('l5', 'M2 CU rec=f0|NEWM1CU;');
        Observer.Expect('l6', 'M2 CU P1 rec=f0|NEWM1CU; x=f0|NEW');
        Observer.Expect('l7', 'M2 CU P2 rec=f0|NEWM1CU;M2CU; x=f0|NEW');
        Observer.Expect('l8', 'T INS post rec=f0|NEWM1CU;M2CU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWM1CU;M2CU;');
        Observer.Expect('db', 'f0|NEWM1CU;M2CU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CP_S()
    var
        R: Record "XMB V Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'S';
        R.Via := 'CP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        ObserveAll(Observer, R);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'S CU rec=f0|NEW');
        Observer.Expect('l3', 'S CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'S CU P2 rec=f0|NEWSCU; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWSCU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWSCU;');
        Observer.Expect('db', 'f0|NEWSCU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CP_M()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'CP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M CU rec=f0|NEW');
        Observer.Expect('l3', 'M CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M CU P2 rec=f0|NEWMCU; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWMCU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWMCU;');
        Observer.Expect('db', 'f0|NEWMCU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CP_M0()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'CP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'T INS post rec=f0|NEW x=f0|NEW');
        Observer.Expect('caller', 'f0|NEW');
        Observer.Expect('db', 'f0|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CP_M2()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual Sub";
        Sub2: Codeunit "XMB V Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Via := 'CP';
        R.Fld := 'f0';
        R.Mark := 'NEW';
        R.Insert(true);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R);
        Observer.Expect('fired1', '1');
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'M1 CU rec=f0|NEW');
        Observer.Expect('l3', 'M1 CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'M1 CU P2 rec=f0|NEWM1CU; x=f0|NEW');
        Observer.Expect('l5', 'M2 CU rec=f0|NEWM1CU;');
        Observer.Expect('l6', 'M2 CU P1 rec=f0|NEWM1CU; x=f0|NEW');
        Observer.Expect('l7', 'M2 CU P2 rec=f0|NEWM1CU;M2CU; x=f0|NEW');
        Observer.Expect('l8', 'T INS post rec=f0|NEWM1CU;M2CU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWM1CU;M2CU;');
        Observer.Expect('db', 'f0|NEWM1CU;M2CU;');
        Observer.Verify();
    end;

    local procedure Start()
    var
        R: Record "XMB V Row";
        L: Record "XMB Log";
    begin
        R.DeleteAll(false);
        L.DeleteAll(false);
    end;

    // The row the Validate, Modify and Delete acts work on; written before any binding with Via blank (no event), then the log
    // is emptied.
    local procedure StartWithRow()
    var
        R: Record "XMB V Row";
        L: Record "XMB Log";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Fld := 'f0';
        R.Mark := 'g0';
        R.Insert(false);
        L.DeleteAll(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer"; var R: Record "XMB V Row")
    var
        L: Record "XMB Log";
        Db: Record "XMB V Row";
        i: Integer;
    begin
        Observer.Observe('lines', Format(L.Count()));
        if L.FindSet() then
            repeat
                i += 1;
                Observer.Observe('l' + Format(i), L.Line);
            until L.Next() = 0;
        Observer.Observe('caller', R.Fld + '|' + R.Mark);
        if Db.Get('A') then
            Observer.Observe('db', Db.Fld + '|' + Db.Mark)
        else
            Observer.Observe('db', 'none');
    end;
}
