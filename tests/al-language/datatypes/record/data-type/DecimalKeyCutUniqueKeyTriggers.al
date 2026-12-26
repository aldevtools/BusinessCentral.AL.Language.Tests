// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: DecimalKeyCutShapeTables.al (tables and steps), Probe Observer (69160)
// Probe: written against local BC 28.5; AL Runner pull request 10988. The facts, values and row ids are in the header of
//   DecimalKeyCutShapeTables.al. Key shape of this file: key(PK; Id) { Clustered = true; } key(UniqueDc; Dc) { Unique = true; }
// BC versions: 27+

codeunit 55383 "Dec Key Unique Triggers Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Write_SetRange_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '2');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_FilterSubstitution_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '2');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_LessThan_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '1');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '1');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '23');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '23');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '23');
        Observer.Expect('modifyloop', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_GreaterThan_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '3');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '3');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '12');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '12');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '12');
        Observer.Expect('modifyloop', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AtMost_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '12');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '12');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '3');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '3');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '3');
        Observer.Expect('modifyloop', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AtLeast_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '23');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_NotEqual_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '13');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '13');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '2');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '2');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '2');
        Observer.Expect('modifyloop', '13');
        Observer.Verify();
    end;

    [Test]
    procedure Write_RangeUpTo_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '12');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '12');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '3');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '3');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '3');
        Observer.Expect('modifyloop', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Write_RangeFrom_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '23');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_EitherValue_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '23');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_FilterGroup2_28Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '2');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_SetRange_20Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '2');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AtLeast_20Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '23');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('modifyall_trig_log', '2');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteall_trig_log', '2');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_LessThan_20Decimals()
    var
        R: Record "Dec Key Unique Triggers";
        F: Record "Dec Key Unique Triggers";
        Ops: Codeunit "Dec Key Unique Triggers Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Observer.Observe('modifyall_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Observer.Observe('modifyall_trig_log', Val.Logged('M'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Observer.Observe('deleteall_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
        Observer.Observe('deleteall_trig_log', Val.Logged('D'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        if R.FindSet() then
            repeat
                R.Delete();
            until R.Next() = 0;
        Observer.Observe('deleteloop', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        if R.FindSet() then
            repeat
                R.Info := 'z';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('modifyloop', Ops.Rows('z'));
        Observer.Expect('modifyall', '1');
        Observer.Expect('modifyall_log', '0');
        Observer.Expect('modifyall_trig', '1');
        Observer.Expect('modifyall_trig_log', '1');
        Observer.Expect('deleteall', '23');
        Observer.Expect('deleteall_log', '0');
        Observer.Expect('deleteall_trig', '23');
        Observer.Expect('deleteall_trig_log', '1');
        Observer.Expect('deleteloop', '23');
        Observer.Expect('modifyloop', '1');
        Observer.Verify();
    end;
}
