// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the XMB V objects of XRecManualBindTrigObjects.al (78160-78164), "XMB Log".
// Probe (al-runner issue 6924, second part): the xRec a table procedure reads when the subscriber of an event raised under a
//   trigger calls it on its Rec, for one act (every act, manual SingleInstance subscriber), over the raise sites and publishers, with static, manual and manual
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

codeunit 78170 "XMB V SI Tests"
{
    Subtype = Test;

    [Test]
    procedure Val_TD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TD';
        R.Mark := 'NEW';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f1|NEW');
        Observer.Expect('l3', 'I V P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWIV;');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure Val_TX_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TX';
        R.Mark := 'NEW';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I VX rec=f1|NEW x=f0|NEW');
        Observer.Expect('l3', 'I VX P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I VX P2 rec=f1|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('caller', 'f1|NEWIVX;');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure Val_TP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TP';
        R.Mark := 'NEW';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f1|NEW');
        Observer.Expect('l3', 'I V P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWIV;');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure Val_CD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CD';
        R.Mark := 'NEW';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f1|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWICU;');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure Val_CP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CP';
        R.Mark := 'NEW';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f1|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWICU;');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure ValM_TD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TD';
        R.Mark := 'NEW';
        R.Flag := 'MOD';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f1|NEW');
        Observer.Expect('l3', 'I V P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWIV;');
        Observer.Expect('db', 'f1|NEWIV;');
        Observer.Verify();
    end;

    [Test]
    procedure ValM_TX_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TX';
        R.Mark := 'NEW';
        R.Flag := 'MOD';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I VX rec=f1|NEW x=f0|NEW');
        Observer.Expect('l3', 'I VX P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I VX P2 rec=f1|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('caller', 'f1|NEWIVX;');
        Observer.Expect('db', 'f1|NEWIVX;');
        Observer.Verify();
    end;

    [Test]
    procedure ValM_TP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TP';
        R.Mark := 'NEW';
        R.Flag := 'MOD';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f1|NEW');
        Observer.Expect('l3', 'I V P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWIV;');
        Observer.Expect('db', 'f1|NEWIV;');
        Observer.Verify();
    end;

    [Test]
    procedure ValM_CD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CD';
        R.Mark := 'NEW';
        R.Flag := 'MOD';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f1|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWICU;');
        Observer.Expect('db', 'f1|NEWICU;');
        Observer.Verify();
    end;

    [Test]
    procedure ValM_CP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CP';
        R.Mark := 'NEW';
        R.Flag := 'MOD';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T VAL pre rec=f1|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f1|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f1|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T VAL post rec=f1|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f1|NEWICU;');
        Observer.Expect('db', 'f1|NEWICU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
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
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f0|NEW');
        Observer.Expect('l3', 'I V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWIV;');
        Observer.Expect('db', 'f0|NEWIV;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TX_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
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
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I VX rec=f0|NEW x=f0|NEW');
        Observer.Expect('l3', 'I VX P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I VX P2 rec=f0|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('l5', 'T INS post rec=f0|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('caller', 'f0|NEWIVX;');
        Observer.Expect('db', 'f0|NEWIVX;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_TP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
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
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f0|NEW');
        Observer.Expect('l3', 'I V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWIV;');
        Observer.Expect('db', 'f0|NEWIV;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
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
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f0|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWICU;');
        Observer.Expect('db', 'f0|NEWICU;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_CP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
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
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T INS pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f0|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T INS post rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWICU;');
        Observer.Expect('db', 'f0|NEWICU;');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_TD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TD';
        R.Mark := 'NEW';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T MOD pre rec=f1|NEW x=f1|NEW');
        Observer.Expect('l2', 'I V rec=f1|NEW');
        Observer.Expect('l3', 'I V P1 rec=f1|NEW x=f1|NEW');
        Observer.Expect('l4', 'I V P2 rec=f1|NEWIV; x=f1|NEW');
        Observer.Expect('l5', 'T MOD post rec=f1|NEWIV; x=f1|NEW');
        Observer.Expect('caller', 'f1|NEWIV;');
        Observer.Expect('db', 'f1|NEWIV;');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_TX_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TX';
        R.Mark := 'NEW';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T MOD pre rec=f1|NEW x=f1|NEW');
        Observer.Expect('l2', 'I VX rec=f1|NEW x=f1|NEW');
        Observer.Expect('l3', 'I VX P1 rec=f1|NEW x=f1|NEW');
        Observer.Expect('l4', 'I VX P2 rec=f1|NEWIVX; x=f1|NEWxIVX;');
        Observer.Expect('l5', 'T MOD post rec=f1|NEWIVX; x=f1|NEWxIVX;');
        Observer.Expect('caller', 'f1|NEWIVX;');
        Observer.Expect('db', 'f1|NEWIVX;');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_TP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TP';
        R.Mark := 'NEW';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T MOD pre rec=f1|NEW x=f1|NEW');
        Observer.Expect('l2', 'I V rec=f1|NEW');
        Observer.Expect('l3', 'I V P1 rec=f1|NEW x=f1|NEW');
        Observer.Expect('l4', 'I V P2 rec=f1|NEWIV; x=f1|NEW');
        Observer.Expect('l5', 'T MOD post rec=f1|NEWIV; x=f1|NEW');
        Observer.Expect('caller', 'f1|NEWIV;');
        Observer.Expect('db', 'f1|NEWIV;');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_CD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CD';
        R.Mark := 'NEW';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T MOD pre rec=f1|NEW x=f1|NEW');
        Observer.Expect('l2', 'I CU rec=f1|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f1|NEW x=f1|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f1|NEWICU; x=f1|NEW');
        Observer.Expect('l5', 'T MOD post rec=f1|NEWICU; x=f1|NEW');
        Observer.Expect('caller', 'f1|NEWICU;');
        Observer.Expect('db', 'f1|NEWICU;');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_CP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CP';
        R.Mark := 'NEW';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T MOD pre rec=f1|NEW x=f1|NEW');
        Observer.Expect('l2', 'I CU rec=f1|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f1|NEW x=f1|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f1|NEWICU; x=f1|NEW');
        Observer.Expect('l5', 'T MOD post rec=f1|NEWICU; x=f1|NEW');
        Observer.Expect('caller', 'f1|NEWICU;');
        Observer.Expect('db', 'f1|NEWICU;');
        Observer.Verify();
    end;

    [Test]
    procedure Del_TD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TD';
        R.Mark := 'NEW';
        R.Delete(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T DEL pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f0|NEW');
        Observer.Expect('l3', 'I V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T DEL post rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWIV;');
        Observer.Expect('db', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_TX_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TX';
        R.Mark := 'NEW';
        R.Delete(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T DEL pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I VX rec=f0|NEW x=f0|NEW');
        Observer.Expect('l3', 'I VX P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I VX P2 rec=f0|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('l5', 'T DEL post rec=f0|NEWIVX; x=f0|NEWxIVX;');
        Observer.Expect('caller', 'f0|NEWIVX;');
        Observer.Expect('db', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_TP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'TP';
        R.Mark := 'NEW';
        R.Delete(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T DEL pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I V rec=f0|NEW');
        Observer.Expect('l3', 'I V P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I V P2 rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('l5', 'T DEL post rec=f0|NEWIV; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWIV;');
        Observer.Expect('db', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_CD_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CD';
        R.Mark := 'NEW';
        R.Delete(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T DEL pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f0|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T DEL post rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWICU;');
        Observer.Expect('db', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_CP_I()
    var
        R: Record "XMB V Row";
        Sub: Codeunit "XMB V Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Sub.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Via := 'CP';
        R.Mark := 'NEW';
        R.Delete(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R);
        UnbindSI();
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'T DEL pre rec=f0|NEW x=f0|NEW');
        Observer.Expect('l2', 'I CU rec=f0|NEW');
        Observer.Expect('l3', 'I CU P1 rec=f0|NEW x=f0|NEW');
        Observer.Expect('l4', 'I CU P2 rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('l5', 'T DEL post rec=f0|NEWICU; x=f0|NEW');
        Observer.Expect('caller', 'f0|NEWICU;');
        Observer.Expect('db', 'none');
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

    // UnbindSubscription three times through a fresh variable (the single instance): a binding a test left behind does not
    // reach the next test.
    local procedure UnbindSI()
    var
        Sub: Codeunit "XMB V Manual SI Sub";
    begin
        UnbindSubscription(Sub);
        UnbindSubscription(Sub);
        UnbindSubscription(Sub);
    end;
}
