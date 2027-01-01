// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 74395..74399 (BVR G1 Row, BVR G1 Other, BVR G1 Helper, BVR G1 Report, BVR G1 Tests)
// local object: probe written while measuring what a by-value Record parameter holds after a report procedure validates a field
//   (al-runner issue 10586, ByValueReportCaller.al). Every cell of that file shows the filter group 1 of the caller in the by-value
//   copy and no other group; these cells measure why.
// Probe: filter group 1 of a table is not a property of one record variable. A filter set in group 1 through one variable is read in
//   group 1 by every other record variable of the same table in the session (a variable declared earlier, one declared later, one in
//   another procedure, one in the test procedure, a temporary one), and a later set through another variable replaces it. The groups
//   0, 2, 3, 4, 5 and -1 are per variable. Reset(), Clear() and FilterGroup(1) followed by Reset() do not remove the group 1
//   filter; a SetRange(Field) with no value in group 1 removes the filter of that field. A second table does not see it.
// BC versions: values observed on BC 27.5, 28.5 and 29.0 (the same on all three); the CI run of the pull request confirms them.
table 74395 "BVR G1 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 74396 "BVR G1 Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 74397 "BVR G1 Helper"
{
    procedure SetOne(What: Text)
    var
        R: Record "BVR G1 Row";
    begin
        case What of
            'g1id':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                end;
            'g1name':
                begin
                    R.FilterGroup(1);
                    R.SetFilter(Name, '<>D');
                    R.FilterGroup(0);
                end;
            'g2id':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                end;
            'g0id':
                R.SetRange(Id, 2, 4);
            'g1id_standing':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                end;
            'g1id_then_reset':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    R.Reset();
                end;
            'g1id_then_clear':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id, 2, 4);
                    Clear(R);
                end;
            'reset':
                R.Reset();
            'reset_in_g1':
                begin
                    R.FilterGroup(1);
                    R.Reset();
                end;
            'clear':
                Clear(R);
            'remove_id':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id);
                    R.FilterGroup(0);
                end;
            'remove_all':
                begin
                    R.FilterGroup(1);
                    R.SetRange(Id);
                    R.SetRange(Name);
                    R.SetRange(Status);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure Fresh(): Text
    var
        R: Record "BVR G1 Row";
    begin
        exit(Describe(R));
    end;

    procedure FreshTemporary(): Text
    var
        R: Record "BVR G1 Row" temporary;
    begin
        exit(Describe(R));
    end;

    procedure Describe(var R: Record "BVR G1 Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit('gs={' + Result + '} n=' + Format(R.Count()));
    end;

    procedure TwoVariables(var Observer: Codeunit "Probe Observer")
    var
        R1: Record "BVR G1 Row";
        R2: Record "BVR G1 Row";
        R3: Record "BVR G1 Row";
    begin
        Observer.Observe('r1 fresh', Describe(R1));
        R1.FilterGroup(1);
        R1.SetRange(Id, 2, 4);
        R1.FilterGroup(0);
        Observer.Observe('r1 after its own set', Describe(R1));
        Observer.Observe('r2 declared before the set, read after', Describe(R2));
        R2.FilterGroup(1);
        R2.SetRange(Id, 1, 1);
        R2.FilterGroup(0);
        Observer.Observe('r2 after its own set', Describe(R2));
        Observer.Observe('r1 after the set through r2', Describe(R1));
        Observer.Observe('r3 declared after the sets', Describe(R3));
        R3.SetRange(Status, R3.Status::Posted);
        Observer.Observe('r1 after a group 0 filter on r3', Describe(R1));
        Observer.Observe('r3 with its group 0 filter', Describe(R3));
        R1.Reset();
        Observer.Observe('r1 after Reset', Describe(R1));
        Observer.Observe('r3 after Reset of r1', Describe(R3));
    end;

    procedure OtherTable(var Observer: Codeunit "Probe Observer")
    var
        A: Record "BVR G1 Row";
        B: Record "BVR G1 Other";
        C: Record "Item Attribute Value";
        D: Record "Item Attribute Value";
    begin
        A.FilterGroup(1);
        A.SetRange(Id, 7);
        B.FilterGroup(1);
        Observer.Observe('other table, group 1 filters', B.GetFilters());
        A.SetRange(Id);
        C.FilterGroup(1);
        C.SetRange("Attribute ID", 5);
        D.FilterGroup(1);
        Observer.Observe('Microsoft table, second variable, group 1 filters', D.GetFilters());
        C.SetRange("Attribute ID");
    end;
}

report 74398 "BVR G1 Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    procedure SetGroup1()
    var
        R: Record "BVR G1 Row";
    begin
        R.FilterGroup(1);
        R.SetRange(Id, 2, 4);
        R.FilterGroup(0);
    end;

    procedure ReadFresh(): Text
    var
        Helper: Codeunit "BVR G1 Helper";
        R: Record "BVR G1 Row";
    begin
        exit(Helper.Describe(R));
    end;
}

codeunit 74399 "BVR G1 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVR G1 Row";
        Helper: Codeunit "BVR G1 Helper";
        i: Integer;
    begin
        Helper.SetOne('remove_all');
        for i := 1 to 5 do
            if not Row.Get(i) then begin
                Row.Init();
                Row.Id := i;
                Row.Name := CopyStr('ABCDE', i, 1);
                Row.Status := (i + 1) mod 2;
                Row.Amount := i * 10;
                Row.Insert();
            end;
        Commit();
    end;

    local procedure Step(var Observer: Codeunit "Probe Observer"; var Helper: Codeunit "BVR G1 Helper"; What: Text)
    begin
        Helper.SetOne(What);
        Observer.Observe(What, Helper.Fresh());
    end;

    [Test]
    procedure G1_OneVariableSetsAnotherReads()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVR G1 Helper";
    begin
        Seed();
        Observer.Observe('start', Helper.Fresh());
        Step(Observer, Helper, 'g1id');
        Step(Observer, Helper, 'g1name');
        Step(Observer, Helper, 'remove_id');
        Step(Observer, Helper, 'remove_all');
        Step(Observer, Helper, 'g2id');
        Step(Observer, Helper, 'g0id');
        Observer.Expect('start', 'gs={} n=5');
        Observer.Expect('g1id', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('g1name', 'gs={1:Id: 2..4, Name: <>D;} n=2');
        Observer.Expect('remove_id', 'gs={1:Name: <>D;} n=4');
        Observer.Expect('remove_all', 'gs={} n=5');
        Observer.Expect('g2id', 'gs={} n=5');
        Observer.Expect('g0id', 'gs={} n=5');
        Observer.Verify();
    end;

    [Test]
    procedure G1_ResetAndClearKeepIt()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVR G1 Helper";
    begin
        Seed();
        Step(Observer, Helper, 'g1id');
        Step(Observer, Helper, 'reset');
        Step(Observer, Helper, 'reset_in_g1');
        Step(Observer, Helper, 'clear');
        Step(Observer, Helper, 'g1id_then_reset');
        Step(Observer, Helper, 'g1id_then_clear');
        Step(Observer, Helper, 'g1id_standing');
        Step(Observer, Helper, 'remove_all');
        Observer.Expect('g1id', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('reset', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('reset_in_g1', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('clear', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('g1id_then_reset', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('g1id_then_clear', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('g1id_standing', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('remove_all', 'gs={} n=5');
        Observer.Verify();
    end;

    [Test]
    procedure G1_TwoVariablesOfOneProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVR G1 Helper";
    begin
        Seed();
        Helper.TwoVariables(Observer);
        Helper.SetOne('remove_all');
        Observer.Expect('r1 fresh', 'gs={} n=5');
        Observer.Expect('r1 after its own set', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('r2 declared before the set, read after', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('r2 after its own set', 'gs={1:Id: 1;} n=1');
        Observer.Expect('r1 after the set through r2', 'gs={1:Id: 1;} n=1');
        Observer.Expect('r3 declared after the sets', 'gs={1:Id: 1;} n=1');
        Observer.Expect('r1 after a group 0 filter on r3', 'gs={1:Id: 1;} n=1');
        Observer.Expect('r3 with its group 0 filter', 'gs={0:Status: Posted;1:Id: 1;} n=0');
        Observer.Expect('r1 after Reset', 'gs={1:Id: 1;} n=1');
        Observer.Expect('r3 after Reset of r1', 'gs={0:Status: Posted;1:Id: 1;} n=0');
        Observer.Verify();
    end;

    [Test]
    procedure G1_TemporaryVariableSeesIt()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVR G1 Helper";
    begin
        Seed();
        Helper.SetOne('g1id');
        Observer.Observe('temporary variable', Helper.FreshTemporary());
        Helper.SetOne('remove_all');
        Observer.Observe('temporary variable after removal', Helper.FreshTemporary());
        Observer.Expect('temporary variable', 'gs={1:Id: 2..4;} n=0');
        Observer.Expect('temporary variable after removal', 'gs={} n=0');
        Observer.Verify();
    end;

    [Test]
    procedure G1_OtherTables()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVR G1 Helper";
    begin
        Seed();
        Helper.OtherTable(Observer);
        Helper.SetOne('remove_all');
        Observer.Expect('other table, group 1 filters', '');
        Observer.Expect('Microsoft table, second variable, group 1 filters', 'Attribute ID: 5');
        Observer.Verify();
    end;

    [Test]
    procedure G1_ReportProcedureLocal()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVR G1 Helper";
        Rep: Report "BVR G1 Report";
        Rep2: Report "BVR G1 Report";
    begin
        Seed();
        Observer.Observe('report local before', Rep.ReadFresh());
        Rep.SetGroup1();
        Observer.Observe('same instance after', Rep.ReadFresh());
        Observer.Observe('another instance', Rep2.ReadFresh());
        Observer.Observe('codeunit local', Helper.Fresh());
        Observer.Observe('test procedure local', FreshHere());
        Helper.SetOne('remove_all');
        Observer.Observe('after removal', Rep2.ReadFresh());
        Observer.Expect('report local before', 'gs={} n=5');
        Observer.Expect('same instance after', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('another instance', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('codeunit local', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('test procedure local', 'gs={1:Id: 2..4;} n=3');
        Observer.Expect('after removal', 'gs={} n=5');
        Observer.Verify();
    end;

    local procedure FreshHere(): Text
    var
        R: Record "BVR G1 Row";
        Helper: Codeunit "BVR G1 Helper";
    begin
        exit(Helper.Describe(R));
    end;
}
