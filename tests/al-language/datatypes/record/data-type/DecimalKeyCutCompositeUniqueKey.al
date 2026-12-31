// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: DecimalKeyCutShapeTables.al (tables and steps), Probe Observer (69160)
// Probe: written against local BC 28.5; AL Runner pull request 10988. The facts, values and row ids are in the header of
//   DecimalKeyCutShapeTables.al. Key shape of this file: key(PK; Id) { Clustered = true; } key(UniqueDc; Dc, Grp) { Unique = true; }
// BC versions: 27+

codeunit 55379 "Dec Key Unique Composite Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Read_SetRange_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'eq', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'eq', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'eq', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '2');
        Observer.Expect('walk_first', '2');
        Observer.Expect('walk_last', '2');
        Observer.Expect('walk_set', '2');
        Observer.Expect('calcsums', '10');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_SetRange_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'eq', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FilterSubstitution_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'eqf', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'eqf', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'eqf', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '2');
        Observer.Expect('walk_first', '2');
        Observer.Expect('walk_last', '2');
        Observer.Expect('walk_set', '2');
        Observer.Expect('calcsums', '10');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_FilterSubstitution_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'eqf', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Read_LessThan_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'lt', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'lt', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'lt', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '1');
        Observer.Expect('findlast', '1');
        Observer.Expect('walk_first', '1');
        Observer.Expect('walk_last', '1');
        Observer.Expect('walk_set', '1');
        Observer.Expect('calcsums', '1');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_LessThan_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'lt', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '1');
        Observer.Expect('deleteall', '23');
        Observer.Expect('deleteall_trig', '23');
        Observer.Expect('deleteloop', '23');
        Observer.Expect('modifyloop', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Read_GreaterThan_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'gt', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'gt', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'gt', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '3');
        Observer.Expect('findlast', '3');
        Observer.Expect('walk_first', '3');
        Observer.Expect('walk_last', '3');
        Observer.Expect('walk_set', '3');
        Observer.Expect('calcsums', '100');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Write_GreaterThan_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'gt', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '3');
        Observer.Expect('deleteall', '12');
        Observer.Expect('deleteall_trig', '12');
        Observer.Expect('deleteloop', '12');
        Observer.Expect('modifyloop', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Read_AtMost_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'le', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'le', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'le', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'le', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'le', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'le', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'le', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'le', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '1');
        Observer.Expect('findlast', '2');
        Observer.Expect('walk_first', '12');
        Observer.Expect('walk_last', '21');
        Observer.Expect('walk_set', '12');
        Observer.Expect('calcsums', '11');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AtMost_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'le', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '12');
        Observer.Expect('deleteall', '3');
        Observer.Expect('deleteall_trig', '3');
        Observer.Expect('deleteloop', '3');
        Observer.Expect('modifyloop', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Read_AtLeast_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'ge', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'ge', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'ge', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '3');
        Observer.Expect('walk_first', '23');
        Observer.Expect('walk_last', '32');
        Observer.Expect('walk_set', '23');
        Observer.Expect('calcsums', '110');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AtLeast_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'ge', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Read_NotEqual_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'ne', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'ne', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'ne', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '1');
        Observer.Expect('findlast', '3');
        Observer.Expect('walk_first', '13');
        Observer.Expect('walk_last', '31');
        Observer.Expect('walk_set', '13');
        Observer.Expect('calcsums', '101');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '13');
        Observer.Verify();
    end;

    [Test]
    procedure Write_NotEqual_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'ne', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '13');
        Observer.Expect('deleteall', '2');
        Observer.Expect('deleteall_trig', '2');
        Observer.Expect('deleteloop', '2');
        Observer.Expect('modifyloop', '13');
        Observer.Verify();
    end;

    [Test]
    procedure Read_RangeUpTo_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'rngto', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'rngto', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'rngto', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '1');
        Observer.Expect('findlast', '2');
        Observer.Expect('walk_first', '12');
        Observer.Expect('walk_last', '21');
        Observer.Expect('walk_set', '12');
        Observer.Expect('calcsums', '11');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Write_RangeUpTo_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'rngto', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '12');
        Observer.Expect('deleteall', '3');
        Observer.Expect('deleteall_trig', '3');
        Observer.Expect('deleteloop', '3');
        Observer.Expect('modifyloop', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Read_RangeFrom_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'rngfrom', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'rngfrom', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'rngfrom', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '3');
        Observer.Expect('walk_first', '23');
        Observer.Expect('walk_last', '32');
        Observer.Expect('walk_set', '23');
        Observer.Expect('calcsums', '110');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_RangeFrom_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'rngfrom', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Read_EitherValue_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'or', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'or', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'or', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'or', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'or', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'or', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'or', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'or', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '3');
        Observer.Expect('walk_first', '23');
        Observer.Expect('walk_last', '32');
        Observer.Expect('walk_set', '23');
        Observer.Expect('calcsums', '110');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_EitherValue_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'or', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Read_FilterGroup2_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'fg2', 28);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'fg2', 28);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'fg2', 28);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '2');
        Observer.Expect('walk_first', '2');
        Observer.Expect('walk_last', '2');
        Observer.Expect('walk_set', '2');
        Observer.Expect('calcsums', '10');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_FilterGroup2_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'fg2', 28);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Read_SetRange_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'eq', 20);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'eq', 20);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'eq', 20);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '2');
        Observer.Expect('walk_first', '2');
        Observer.Expect('walk_last', '2');
        Observer.Expect('walk_set', '2');
        Observer.Expect('calcsums', '10');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Write_SetRange_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'eq', 20);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '2');
        Observer.Expect('deleteall', '13');
        Observer.Expect('deleteall_trig', '13');
        Observer.Expect('deleteloop', '13');
        Observer.Expect('modifyloop', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Read_AtLeast_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'ge', 20);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'ge', 20);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'ge', 20);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '2');
        Observer.Expect('findlast', '3');
        Observer.Expect('walk_first', '23');
        Observer.Expect('walk_last', '32');
        Observer.Expect('walk_set', '23');
        Observer.Expect('calcsums', '110');
        Observer.Expect('idkey_count', '2');
        Observer.Expect('idkey_walk', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AtLeast_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'ge', 20);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '23');
        Observer.Expect('deleteall', '1');
        Observer.Expect('deleteall_trig', '1');
        Observer.Expect('deleteloop', '1');
        Observer.Expect('modifyloop', '23');
        Observer.Verify();
    end;

    [Test]
    procedure Read_LessThan_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('count', Format(R.Count()));
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('findfirst', Ops.IdOf(R.FindFirst(), R));
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('findlast', Ops.IdOf(R.FindLast(), R));
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('walk_first', Ops.Walk(R, '-', 1));
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('walk_last', Ops.Walk(R, '+', -1));
        Ops.SetF(R, 'lt', 20);
        Observer.Observe('walk_set', Ops.WalkSet(R));
        Ops.SetF(R, 'lt', 20);
        R.CalcSums(Amt);
        Observer.Observe('calcsums', Format(R.Amt));
        Ops.SetF(R, 'lt', 20);
        R.SetCurrentKey(Id);
        Observer.Observe('idkey_count', Format(R.Count()));
        Observer.Observe('idkey_walk', Ops.Walk(R, '-', 1));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', '1');
        Observer.Expect('findlast', '1');
        Observer.Expect('walk_first', '1');
        Observer.Expect('walk_last', '1');
        Observer.Expect('walk_set', '1');
        Observer.Expect('calcsums', '1');
        Observer.Expect('idkey_count', '1');
        Observer.Expect('idkey_walk', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_LessThan_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.ModifyAll(Info, 'x');
        Observer.Observe('modifyall', Ops.Rows('x'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.ModifyAll(Info, 'y', true);
        Observer.Observe('modifyall_trig', Ops.Rows('y'));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.DeleteAll();
        Observer.Observe('deleteall', Ops.Rows(''));
        Ops.Seed();
        Ops.SetF(R, 'lt', 20);
        R.DeleteAll(true);
        Observer.Observe('deleteall_trig', Ops.Rows(''));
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
        Observer.Expect('modifyall_trig', '1');
        Observer.Expect('deleteall', '23');
        Observer.Expect('deleteall_trig', '23');
        Observer.Expect('deleteloop', '23');
        Observer.Expect('modifyloop', '1');
        Observer.Verify();
    end;

    [Test]
    procedure AfterInsert_NextAndFind()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.PosState(R, 'insert', true);
        Observer.Observe('var_is_long', Format(R.Dc = Val.Val(28)));
        Observer.Observe('var_is_hit', Format(R.Dc = Val.Hit()));
        Ops.Fresh(F, 2);
        Observer.Observe('row_is_hit', Format(F.Dc = Val.Hit()));
        Observer.Observe('row_is_long', Format(F.Dc = Val.Val(28)));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_next_back', Ops.StepOf(R, -1));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_next', Ops.StepOf(R, 1));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_eq', Ops.IdOf(R.Find('='), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_gt', Ops.IdOf(R.Find('>'), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_lt', Ops.IdOf(R.Find('<'), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_lteq', Ops.IdOf(R.Find('<='), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_gteq', Ops.IdOf(R.Find('>='), R));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('dc_find_eqltgt', Ops.IdOf(R.Find('=<>'), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_next_back', Ops.StepOf(R, -1));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_next', Ops.StepOf(R, 1));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_eq', Ops.IdOf(R.Find('='), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_gt', Ops.IdOf(R.Find('>'), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_lt', Ops.IdOf(R.Find('<'), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_lteq', Ops.IdOf(R.Find('<='), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_gteq', Ops.IdOf(R.Find('>='), R));
        Ops.PosState(R, 'insert', false);
        Observer.Observe('id_find_eqltgt', Ops.IdOf(R.Find('=<>'), R));
        Observer.Expect('var_is_long', 'Yes');
        Observer.Expect('var_is_hit', 'No');
        Observer.Expect('row_is_hit', 'Yes');
        Observer.Expect('row_is_long', 'No');
        Observer.Expect('dc_next_back', '-1:1');
        Observer.Expect('dc_next', '1:3');
        Observer.Expect('dc_find_eq', 'none');
        Observer.Expect('dc_find_gt', '3');
        Observer.Expect('dc_find_lt', '1');
        Observer.Expect('dc_find_eqlt', '2');
        Observer.Expect('dc_find_eqgt', '2');
        Observer.Expect('dc_find_lteq', '1');
        Observer.Expect('dc_find_gteq', '3');
        Observer.Expect('dc_find_eqltgt', '2');
        Observer.Expect('id_next_back', '-1:1');
        Observer.Expect('id_next', '1:3');
        Observer.Expect('id_find_eq', '2');
        Observer.Expect('id_find_gt', '3');
        Observer.Expect('id_find_lt', '1');
        Observer.Expect('id_find_eqlt', '2');
        Observer.Expect('id_find_eqgt', '2');
        Observer.Expect('id_find_lteq', '1');
        Observer.Expect('id_find_gteq', '3');
        Observer.Expect('id_find_eqltgt', '2');
        Observer.Verify();
    end;

    [Test]
    procedure AfterInsert_MarkPositionModifyDelete()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.PosState(R, 'insert', true);
        R.Mark(true);
        Observer.Observe('mark_self', Format(R.Mark()));
        R.MarkedOnly(true);
        Observer.Observe('marked_count', Format(R.Count()));
        Observer.Observe('marked_findfirst', Ops.IdOf(R.FindFirst(), R));
        Observer.Observe('marked_mark_after_find', Format(R.Mark()));
        Ops.PosState(R, 'insert', true);
        R.Mark(true);
        Ops.Fresh(F, 2);
        R.Dc := F.Dc;
        Observer.Observe('mark_long_read_cut', Format(R.Mark()));
        Ops.PosState(R, 'insert', true);
        Ops.Fresh(F, 2);
        F.Mark(true);
        F.Dc := Val.Val(28);
        Observer.Observe('mark_cut_read_long', Format(F.Mark()));
        F.MarkedOnly(true);
        Observer.Observe('mark_cut_count', Format(F.Count()));
        Ops.PosState(R, 'insert', true);
        Ops.Fresh(F, 2);
        Observer.Observe('recordid_same', Format(Format(R.RecordId()) = Format(F.RecordId())));
        Observer.Observe('position_same', Format(R.GetPosition() = F.GetPosition()));
        R.Info := 'm';
        Observer.Observe('modify', Format(R.Modify()));
        Observer.Observe('modify_rows', Ops.Rows('m'));
        Ops.PosState(R, 'insert', true);
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('delete_rows', Ops.Rows(''));
        Observer.Expect('mark_self', 'Yes');
        Observer.Expect('marked_count', '1');
        Observer.Expect('marked_findfirst', '2');
        Observer.Expect('marked_mark_after_find', 'Yes');
        Observer.Expect('mark_long_read_cut', 'Yes');
        Observer.Expect('mark_cut_read_long', 'Yes');
        Observer.Expect('mark_cut_count', '1');
        Observer.Expect('recordid_same', 'Yes');
        Observer.Expect('position_same', 'Yes');
        Observer.Expect('modify', 'Yes');
        Observer.Expect('modify_rows', '2');
        Observer.Expect('delete', 'Yes');
        Observer.Expect('delete_rows', '13');
        Observer.Verify();
    end;

    [Test]
    procedure AfterInsert_InsertSameValueAgain()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.PosState(R, 'insert', true);
        F := R;
        F.Id := 4;
        Observer.Observe('insert_again', Format(F.Insert()));
        Observer.Observe('insert_again_rows', Ops.Rows(''));
        Observer.Expect('insert_again', 'No');
        Observer.Expect('insert_again_rows', '123');
        Observer.Verify();
    end;

    [Test]
    procedure AfterModify_NextAndFind()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.PosState(R, 'modify', true);
        Observer.Observe('var_is_long', Format(R.Dc = Val.Val(28)));
        Observer.Observe('var_is_hit', Format(R.Dc = Val.Hit()));
        Ops.Fresh(F, 2);
        Observer.Observe('row_is_hit', Format(F.Dc = Val.Hit()));
        Observer.Observe('row_is_long', Format(F.Dc = Val.Val(28)));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_next_back', Ops.StepOf(R, -1));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_next', Ops.StepOf(R, 1));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_eq', Ops.IdOf(R.Find('='), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_gt', Ops.IdOf(R.Find('>'), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_lt', Ops.IdOf(R.Find('<'), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_lteq', Ops.IdOf(R.Find('<='), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_gteq', Ops.IdOf(R.Find('>='), R));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('dc_find_eqltgt', Ops.IdOf(R.Find('=<>'), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_next_back', Ops.StepOf(R, -1));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_next', Ops.StepOf(R, 1));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_eq', Ops.IdOf(R.Find('='), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_gt', Ops.IdOf(R.Find('>'), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_lt', Ops.IdOf(R.Find('<'), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_lteq', Ops.IdOf(R.Find('<='), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_gteq', Ops.IdOf(R.Find('>='), R));
        Ops.PosState(R, 'modify', false);
        Observer.Observe('id_find_eqltgt', Ops.IdOf(R.Find('=<>'), R));
        Observer.Expect('var_is_long', 'Yes');
        Observer.Expect('var_is_hit', 'No');
        Observer.Expect('row_is_hit', 'Yes');
        Observer.Expect('row_is_long', 'No');
        Observer.Expect('dc_next_back', '-1:1');
        Observer.Expect('dc_next', '1:3');
        Observer.Expect('dc_find_eq', 'none');
        Observer.Expect('dc_find_gt', '3');
        Observer.Expect('dc_find_lt', '1');
        Observer.Expect('dc_find_eqlt', '2');
        Observer.Expect('dc_find_eqgt', '2');
        Observer.Expect('dc_find_lteq', '1');
        Observer.Expect('dc_find_gteq', '3');
        Observer.Expect('dc_find_eqltgt', '2');
        Observer.Expect('id_next_back', '-1:1');
        Observer.Expect('id_next', '1:3');
        Observer.Expect('id_find_eq', '2');
        Observer.Expect('id_find_gt', '3');
        Observer.Expect('id_find_lt', '1');
        Observer.Expect('id_find_eqlt', '2');
        Observer.Expect('id_find_eqgt', '2');
        Observer.Expect('id_find_lteq', '1');
        Observer.Expect('id_find_gteq', '3');
        Observer.Expect('id_find_eqltgt', '2');
        Observer.Verify();
    end;

    [Test]
    procedure AfterModify_MarkPositionModifyDelete()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.PosState(R, 'modify', true);
        R.Mark(true);
        Observer.Observe('mark_self', Format(R.Mark()));
        R.MarkedOnly(true);
        Observer.Observe('marked_count', Format(R.Count()));
        Observer.Observe('marked_findfirst', Ops.IdOf(R.FindFirst(), R));
        Observer.Observe('marked_mark_after_find', Format(R.Mark()));
        Ops.PosState(R, 'modify', true);
        R.Mark(true);
        Ops.Fresh(F, 2);
        R.Dc := F.Dc;
        Observer.Observe('mark_long_read_cut', Format(R.Mark()));
        Ops.PosState(R, 'modify', true);
        Ops.Fresh(F, 2);
        F.Mark(true);
        F.Dc := Val.Val(28);
        Observer.Observe('mark_cut_read_long', Format(F.Mark()));
        F.MarkedOnly(true);
        Observer.Observe('mark_cut_count', Format(F.Count()));
        Ops.PosState(R, 'modify', true);
        Ops.Fresh(F, 2);
        Observer.Observe('recordid_same', Format(Format(R.RecordId()) = Format(F.RecordId())));
        Observer.Observe('position_same', Format(R.GetPosition() = F.GetPosition()));
        R.Info := 'm';
        Observer.Observe('modify', Format(R.Modify()));
        Observer.Observe('modify_rows', Ops.Rows('m'));
        Ops.PosState(R, 'modify', true);
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('delete_rows', Ops.Rows(''));
        Observer.Expect('mark_self', 'Yes');
        Observer.Expect('marked_count', '1');
        Observer.Expect('marked_findfirst', '2');
        Observer.Expect('marked_mark_after_find', 'Yes');
        Observer.Expect('mark_long_read_cut', 'Yes');
        Observer.Expect('mark_cut_read_long', 'Yes');
        Observer.Expect('mark_cut_count', '1');
        Observer.Expect('recordid_same', 'Yes');
        Observer.Expect('position_same', 'Yes');
        Observer.Expect('modify', 'Yes');
        Observer.Expect('modify_rows', '2');
        Observer.Expect('delete', 'Yes');
        Observer.Expect('delete_rows', '13');
        Observer.Verify();
    end;

    [Test]
    procedure AfterModify_InsertSameValueAgain()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.PosState(R, 'modify', true);
        F := R;
        F.Id := 4;
        Observer.Observe('insert_again', Format(F.Insert()));
        Observer.Observe('insert_again_rows', Ops.Rows(''));
        Observer.Expect('insert_again', 'No');
        Observer.Expect('insert_again_rows', '123');
        Observer.Verify();
    end;

    [Test]
    procedure FindByKeyValues_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_eq', Ops.IdOf(R.Find('='), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_gt', Ops.IdOf(R.Find('>'), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_lt', Ops.IdOf(R.Find('<'), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_lteq', Ops.IdOf(R.Find('<='), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_gteq', Ops.IdOf(R.Find('>='), R));
        Ops.KeyState(R, 20, 2);
        Observer.Observe('find_eqltgt', Ops.IdOf(R.Find('=<>'), R));
        Ops.KeyState(R, 20, 0);
        Observer.Observe('noid_find_eq', Ops.IdOf(R.Find('='), R));
        Ops.KeyState(R, 20, 0);
        Observer.Observe('noid_find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.KeyState(R, 20, 0);
        Observer.Observe('noid_find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Observer.Expect('find_eq', 'none');
        Observer.Expect('find_gt', '3');
        Observer.Expect('find_lt', '1');
        Observer.Expect('find_eqlt', '2');
        Observer.Expect('find_eqgt', '2');
        Observer.Expect('find_lteq', '1');
        Observer.Expect('find_gteq', '3');
        Observer.Expect('find_eqltgt', '2');
        Observer.Expect('noid_find_eq', 'none');
        Observer.Expect('noid_find_eqlt', '1');
        Observer.Expect('noid_find_eqgt', '2');
        Observer.Verify();
    end;

    [Test]
    procedure InsertSameValue_20Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Clear(R);
        R.Id := 4;
        R.Dc := Val.Val(20);
        Observer.Observe('insert_at_hit', Format(R.Insert()));
        Observer.Observe('insert_at_hit_rows', Ops.Rows(''));
        Observer.Expect('insert_at_hit', 'No');
        Observer.Expect('insert_at_hit_rows', '123');
        Observer.Verify();
    end;

    [Test]
    procedure FindByKeyValues_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_eq', Ops.IdOf(R.Find('='), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_gt', Ops.IdOf(R.Find('>'), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_lt', Ops.IdOf(R.Find('<'), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_lteq', Ops.IdOf(R.Find('<='), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_gteq', Ops.IdOf(R.Find('>='), R));
        Ops.KeyState(R, 28, 2);
        Observer.Observe('find_eqltgt', Ops.IdOf(R.Find('=<>'), R));
        Ops.KeyState(R, 28, 0);
        Observer.Observe('noid_find_eq', Ops.IdOf(R.Find('='), R));
        Ops.KeyState(R, 28, 0);
        Observer.Observe('noid_find_eqlt', Ops.IdOf(R.Find('=<'), R));
        Ops.KeyState(R, 28, 0);
        Observer.Observe('noid_find_eqgt', Ops.IdOf(R.Find('=>'), R));
        Observer.Expect('find_eq', 'none');
        Observer.Expect('find_gt', '3');
        Observer.Expect('find_lt', '1');
        Observer.Expect('find_eqlt', '2');
        Observer.Expect('find_eqgt', '2');
        Observer.Expect('find_lteq', '1');
        Observer.Expect('find_gteq', '3');
        Observer.Expect('find_eqltgt', '2');
        Observer.Expect('noid_find_eq', 'none');
        Observer.Expect('noid_find_eqlt', '1');
        Observer.Expect('noid_find_eqgt', '2');
        Observer.Verify();
    end;

    [Test]
    procedure InsertSameValue_28Decimals()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
    begin
        Ops.Seed();
        Clear(R);
        R.Id := 4;
        R.Dc := Val.Val(28);
        Observer.Observe('insert_at_hit', Format(R.Insert()));
        Observer.Observe('insert_at_hit_rows', Ops.Rows(''));
        Observer.Expect('insert_at_hit', 'No');
        Observer.Expect('insert_at_hit_rows', '123');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFields()
    var
        R: Record "Dec Key Unique Composite";
        F: Record "Dec Key Unique Composite";
        Ops: Codeunit "Dec Key Unique Composite Ops";
        Val: Codeunit "Dec Key Values";
        H: Record "Dec Key Lookup Header";
    begin
        Ops.Seed();
        Clear(H);
        H.K := Val.Val(20);
        H.CalcFields("Sum Unique Composite", "Cnt Unique Composite");
        Observer.Observe('sum_k20', Format(H."Sum Unique Composite"));
        Observer.Observe('cnt_k20', Format(H."Cnt Unique Composite"));
        Clear(H);
        H.K := Val.Val(28);
        H.CalcFields("Sum Unique Composite", "Cnt Unique Composite");
        Observer.Observe('sum_k28', Format(H."Sum Unique Composite"));
        Observer.Observe('cnt_k28', Format(H."Cnt Unique Composite"));
        Clear(H);
        H.SetRange(KF, Val.Val(28));
        H.CalcFields("SumF Unique Composite");
        Observer.Observe('flowfilter_eq', Format(H."SumF Unique Composite"));
        Clear(H);
        H.SetFilter(KF, '<%1', Val.Val(28));
        H.CalcFields("SumF Unique Composite");
        Observer.Observe('flowfilter_lt', Format(H."SumF Unique Composite"));
        Clear(H);
        H.SetFilter(KF, '>=%1', Val.Val(28));
        H.CalcFields("SumF Unique Composite");
        Observer.Observe('flowfilter_ge', Format(H."SumF Unique Composite"));
        Clear(H);
        H.SetFilter(KF, '<>%1', Val.Val(28));
        H.CalcFields("SumF Unique Composite");
        Observer.Observe('flowfilter_ne', Format(H."SumF Unique Composite"));
        Observer.Expect('sum_k20', '10');
        Observer.Expect('cnt_k20', '1');
        Observer.Expect('sum_k28', '10');
        Observer.Expect('cnt_k28', '1');
        Observer.Expect('flowfilter_eq', '10');
        Observer.Expect('flowfilter_lt', '1');
        Observer.Expect('flowfilter_ge', '110');
        Observer.Expect('flowfilter_ne', '101');
        Observer.Verify();
    end;
}
