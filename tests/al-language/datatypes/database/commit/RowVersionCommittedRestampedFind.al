// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 74905 to 74907 and codeunits 74908 to 74910
// Probe: finds on SystemRowVersion over a row that an earlier transaction inserted and committed, when the open transaction later inserts a
// second row (AL Runner issue 10929; the neighbours RowVersionCommitSend.al and RowVersionReReadShapes.al pin the row version a row gets
// when it is sent, this file pins what a later find returns once that row is committed). Row R (Id 20) is inserted first, then a send step,
// then R is committed. Row S (Id 10) is inserted and committed afterwards. The ids are chosen so that primary key order (S, R) differs
// from SystemRowVersion order (R, S). Every find lists the Ids it returns in the order it returns them.
// Send step before the commit (the version of R relative to the other table's row): 1 insert and Modify of a row of "RCF Other" and a re-read
// of R before the commit, 2 a read of the table and an Insert and Get of "RCF Other" and a re-read, 3 a read of LastUsedRowVersion() and a re-read,
// 4 no re-read before the commit (R's version is read after it), 5 no send step (re-read only). Commit: Commit() (tests A1 to A5), a Commit()
// inside Codeunit.Run (B1), and the end of the test (C1 inserts R, C2 is the next test of the codeunit and finds).
// Finds (Mark0 = LastUsedRowVersion() before R is inserted, Mark1 = LastUsedRowVersion() after R's commit and before S, Mark2 after S's
// commit, RVer = SystemRowVersion of R re-read, OtherVer that of the other table's row): unfiltered; filtered with no key set: >Mark0,
// >Mark0&<=Mark1, >OtherVer, <OtherVer, >Mark1, >RVer, >=RVer, >Mark1&<=Mark2, <=Mark1, >RVer&<=SVer; sorted by SetCurrentKey(SystemRowVersion),
// ascending and descending, unfiltered and filtered; Count, FindFirst, FindLast and IsEmpty over >Mark1; and a RecordRef FindSet over >Mark1 and
// >RVer. Observation names: mark0/R, S/R ver, mark1/R, mark2/S and R/other are relations (a version against another version; the
// ">=" ones are only asserted as at-least because another session's write may raise LastUsedRowVersion() between two reads), the others are
// the Ids of a find in the order found, or the result of the call.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three, in every send step and for every commit shape):
// - R's version lies above the other table's row (R/other greater) although R was inserted first (send steps 1 and 2 and the Codeunit.Run helper).
//   R lies above Mark0 (mark0/R less), S above R, and Mark1 is at least R's version.
// - An unfiltered find returns the rows in primary key order (S, R = 10, 20). A filter on SystemRowVersion alone does not change that order:
//   ">Mark0" and ">=RVer" and ">OtherVer" return 10, 20. Only SetCurrentKey(SystemRowVersion) orders by version: ascending 20, 10, descending 10, 20,
//   also with a filter on the key (sorted >Mark0 and sorted >=RVer give 20, 10).
// - A lower bound above R's version or above Mark1 (the LastUsedRowVersion() after R's commit) returns S only, for Find, FindFirst, FindLast,
//   Count (1), IsEmpty (No) and a RecordRef FindSet, sorted or not; ">Mark1&<=Mark2" and ">RVer&<=SVer" return S only; "<=Mark1" returns R only.
//   A lower bound at R's version (>=RVer) returns both rows; the window ">Mark0&<=Mark1" returns R only. No find raises an error.
// - The same for a row R committed by Commit(), by Commit() inside Codeunit.Run and by the end of the test (C1; C2 starts a new test and
//   reads it): a committed row is an ordinary row of the table, found or skipped by its version alone.
// BC versions: 27+

table 74905 "RCF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 74906 "RCF Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; V; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 74907 "RCF State"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; RVer; BigInteger) { }
        field(3; Mark0; BigInteger) { }
        field(4; OtherVer; BigInteger) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: Codeunit.Run target that inserts R and the other table's row and commits inside.
codeunit 74908 "RCF Run Helper"
{
    TableNo = "RCF State";

    trigger OnRun()
    var
        Row: Record "RCF Row";
        Other: Record "RCF Other";
    begin
        Row.Id := 20;
        Row.Insert();
        Other.Id := 1;
        Other.Insert();
        Other.V := 1;
        Other.Modify();
        Commit();
    end;
}

// local object: the scenario steps and the finds, shared by every test.
codeunit 74909 "RCF Scenario"
{
    procedure Clear()
    var
        Row: Record "RCF Row";
        Other: Record "RCF Other";
        State: Record "RCF State";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        State.DeleteAll();
        Commit();
    end;

    procedure Rel(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    // Sender: 1 write of the other table, 2 read and insert of the other table, 3 read of LastUsedRowVersion, 4 write of the other table and
    // no re-read of R, 5 nothing.
    procedure InsertR(Sender: Integer; var Observer: Codeunit "Probe Observer"; var RVer: BigInteger; var Mark0: BigInteger; var OtherVer: BigInteger)
    var
        Row: Record "RCF Row";
        Other: Record "RCF Other";
        Last: BigInteger;
    begin
        Mark0 := LastUsedRowVersion();
        Row.Id := 20;
        Row.Insert();
        case Sender of
            1, 4:
                begin
                    Other.Id := 1;
                    Other.Insert();
                    Other.V := 1;
                    Other.Modify();
                end;
            2:
                begin
                    if Other.FindFirst() then;
                    Other.Id := 1;
                    Other.Insert();
                    Other.Get(1);
                end;
            3:
                Last := LastUsedRowVersion();
        end;
        OtherVer := 0;
        if Sender in [1, 2, 4] then begin
            Other.Get(1);
            OtherVer := Other.SystemRowVersion;
        end;
        if Sender = 4 then
            exit;
        Row.Get(20);
        RVer := Row.SystemRowVersion;
        Last := LastUsedRowVersion();
        Observer.Observe('R/last at reread', Rel(RVer, Last));
        if Sender in [1, 2] then
            Observer.Observe('R/other', Rel(RVer, OtherVer));
    end;

    procedure InsertS(var SVer: BigInteger; var Mark2: BigInteger)
    var
        Row: Record "RCF Row";
    begin
        Row.Id := 10;
        Row.Insert();
        Commit();
        Row.Get(10);
        SVer := Row.SystemRowVersion;
        Mark2 := LastUsedRowVersion();
    end;

    local procedure Ids(var Row: Record "RCF Row"): Text
    var
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ',';
            until Row.Next() = 0;
        exit('[' + Result + ']');
    end;

    local procedure RefIds(var RecRef: RecordRef): Text
    var
        Result: Text;
    begin
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value) + ',';
            until RecRef.Next() = 0;
        exit('[' + Result + ']');
    end;

    procedure Finds(var Observer: Codeunit "Probe Observer"; Mark0: BigInteger; OtherVer: BigInteger; Mark1: BigInteger; Mark2: BigInteger; RVer: BigInteger; SVer: BigInteger)
    var
        Row: Record "RCF Row";
        RecRef: RecordRef;
    begin
        Observer.Observe('mark0/R', Rel(Mark0, RVer));
        Observer.Observe('S/R ver', Rel(SVer, RVer));
        Observer.Observe('mark1 at least R', Format(Mark1 >= RVer));
        Observer.Observe('mark2 at least S', Format(Mark2 >= SVer));
        Observer.Observe('unfiltered', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1', Mark0);
        Observer.Observe('>mark0', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1&<=%2', Mark0, Mark1);
        Observer.Observe('>mark0&<=mark1', Ids(Row));
        Row.SetCurrentKey(SystemRowVersion);
        Row.SetFilter(SystemRowVersion, '>%1', Mark0);
        Observer.Observe('sorted >mark0', Ids(Row));
        Row.Reset();
        if OtherVer <> 0 then begin
            Row.SetFilter(SystemRowVersion, '>%1', OtherVer);
            Observer.Observe('>other', Ids(Row));
            Row.SetFilter(SystemRowVersion, '<%1', OtherVer);
            Observer.Observe('<other', Ids(Row));
            Row.Reset();
        end;
        Row.SetCurrentKey(SystemRowVersion);
        Observer.Observe('order srv asc', Ids(Row));
        Row.Reset();
        Row.SetCurrentKey(SystemRowVersion);
        Row.Ascending(false);
        Observer.Observe('order srv desc', Ids(Row));
        Row.Reset();
        Row.SetFilter(SystemRowVersion, '>%1', Mark1);
        Observer.Observe('>mark1', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1', RVer);
        Observer.Observe('>rver', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>=%1', RVer);
        Observer.Observe('>=rver', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1&<=%2', Mark1, Mark2);
        Observer.Observe('>mark1&<=mark2', Ids(Row));
        Row.SetFilter(SystemRowVersion, '<=%1', Mark1);
        Observer.Observe('<=mark1', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1&<=%2', RVer, SVer);
        Observer.Observe('>rver&<=sver', Ids(Row));
        Row.Reset();
        Row.SetCurrentKey(SystemRowVersion);
        Row.SetFilter(SystemRowVersion, '>%1', Mark1);
        Observer.Observe('sorted >mark1', Ids(Row));
        Row.Reset();
        Row.SetCurrentKey(SystemRowVersion);
        Row.SetFilter(SystemRowVersion, '>=%1', RVer);
        Observer.Observe('sorted >=rver', Ids(Row));
        Row.Reset();
        Row.SetCurrentKey(SystemRowVersion);
        Row.SetFilter(SystemRowVersion, '>=%1', RVer);
        Row.Ascending(false);
        Observer.Observe('sorted desc >=rver', Ids(Row));
        Row.Reset();
        Row.SetFilter(SystemRowVersion, '>%1', Mark1);
        Observer.Observe('count >mark1', Format(Row.Count()));
        Observer.Observe('findfirst >mark1', Format(Row.FindFirst()) + ' ' + Format(Row.Id));
        Observer.Observe('findlast >mark1', Format(Row.FindLast()) + ' ' + Format(Row.Id));
        Observer.Observe('isempty >mark1', Format(Row.IsEmpty()));
        Row.Reset();
        RecRef.Open(Database::"RCF Row");
        RecRef.Field(Row.FieldNo(SystemRowVersion)).SetFilter('>%1', Mark1);
        Observer.Observe('ref >mark1', RefIds(RecRef));
        RecRef.Field(Row.FieldNo(SystemRowVersion)).SetFilter('>%1', RVer);
        Observer.Observe('ref >rver', RefIds(RecRef));
        RecRef.Close();
    end;
}

codeunit 74910 "RCF Find Tests"
{
    Subtype = Test;

    local procedure ViaCommit(Sender: Integer; var Observer: Codeunit "Probe Observer")
    var
        Scenario: Codeunit "RCF Scenario";
        Row: Record "RCF Row";
        RVer: BigInteger;
        SVer: BigInteger;
        Mark0: BigInteger;
        OtherVer: BigInteger;
        Mark1: BigInteger;
        Mark2: BigInteger;
    begin
        Scenario.Clear();
        Scenario.InsertR(Sender, Observer, RVer, Mark0, OtherVer);
        Commit();
        Mark1 := LastUsedRowVersion();
        if Sender = 4 then begin
            Row.Get(20);
            RVer := Row.SystemRowVersion;
        end;
        Scenario.InsertS(SVer, Mark2);
        Scenario.Finds(Observer, Mark0, OtherVer, Mark1, Mark2, RVer, SVer);
    end;

    [Test]
    procedure A1_Commit_SendWriteOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViaCommit(1, Observer);
        Observer.Expect('R/last at reread', 'same');
        Observer.Expect('R/other', 'greater');
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('>other', '[10,20,]');
        Observer.Expect('<other', '[]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;

    [Test]
    procedure A2_Commit_SendReadOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViaCommit(2, Observer);
        Observer.Expect('R/last at reread', 'same');
        Observer.Expect('R/other', 'greater');
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('>other', '[10,20,]');
        Observer.Expect('<other', '[]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;

    [Test]
    procedure A3_Commit_SendLastUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViaCommit(3, Observer);
        Observer.Expect('R/last at reread', 'same');
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;

    [Test]
    procedure A4_Commit_NoRereadBeforeCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViaCommit(4, Observer);
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('>other', '[10,20,]');
        Observer.Expect('<other', '[]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;

    [Test]
    procedure A5_Commit_NoSend()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViaCommit(5, Observer);
        Observer.Expect('R/last at reread', 'same');
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;

    [Test]
    procedure B1_CodeunitRun_Commit()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCF Scenario";
        Helper: Codeunit "RCF Run Helper";
        State: Record "RCF State";
        Row: Record "RCF Row";
        Other: Record "RCF Other";
        RVer: BigInteger;
        SVer: BigInteger;
        Mark0: BigInteger;
        OtherVer: BigInteger;
        Mark1: BigInteger;
        Mark2: BigInteger;
    begin
        Scenario.Clear();
        Mark0 := LastUsedRowVersion();
        Helper.Run(State);
        Row.Get(20);
        RVer := Row.SystemRowVersion;
        Other.Get(1);
        OtherVer := Other.SystemRowVersion;
        Observer.Observe('R/other', Scenario.Rel(RVer, OtherVer));
        Mark1 := LastUsedRowVersion();
        Scenario.InsertS(SVer, Mark2);
        Scenario.Finds(Observer, Mark0, OtherVer, Mark1, Mark2, RVer, SVer);
        Observer.Expect('R/other', 'greater');
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('>other', '[10,20,]');
        Observer.Expect('<other', '[]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;

    [Test]
    procedure C1_TestEnd_InsertR()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCF Scenario";
        State: Record "RCF State";
        Row: Record "RCF Row";
        RVer: BigInteger;
        Mark0: BigInteger;
        OtherVer: BigInteger;
    begin
        Scenario.Clear();
        Scenario.InsertR(1, Observer, RVer, Mark0, OtherVer);
        State.Id := 1;
        State.RVer := RVer;
        State.Mark0 := Mark0;
        State.OtherVer := OtherVer;
        State.Insert();
        // C1 asserts nothing: the next test (C2) reads the rows this test leaves behind at its end.
        if not Row.Get(20) then
            Error('R was not inserted');
    end;

    [Test]
    procedure C2_TestEnd_FindsAfterTheNextTestStarted()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCF Scenario";
        State: Record "RCF State";
        Row: Record "RCF Row";
        SVer: BigInteger;
        Mark1: BigInteger;
        Mark2: BigInteger;
    begin
        Observer.Observe('state exists', Format(State.Get(1)));
        Observer.Observe('R exists', Format(Row.Get(20)));
        Mark1 := LastUsedRowVersion();
        Scenario.InsertS(SVer, Mark2);
        Scenario.Finds(Observer, State.Mark0, State.OtherVer, Mark1, Mark2, State.RVer, SVer);
        Observer.Expect('state exists', 'Yes');
        Observer.Expect('R exists', 'Yes');
        Observer.Expect('mark0/R', 'less');
        Observer.Expect('S/R ver', 'greater');
        Observer.Expect('mark1 at least R', 'Yes');
        Observer.Expect('mark2 at least S', 'Yes');
        Observer.Expect('unfiltered', '[10,20,]');
        Observer.Expect('>mark0', '[10,20,]');
        Observer.Expect('>mark0&<=mark1', '[20,]');
        Observer.Expect('sorted >mark0', '[20,10,]');
        Observer.Expect('>other', '[10,20,]');
        Observer.Expect('<other', '[]');
        Observer.Expect('order srv asc', '[20,10,]');
        Observer.Expect('order srv desc', '[10,20,]');
        Observer.Expect('>mark1', '[10,]');
        Observer.Expect('>rver', '[10,]');
        Observer.Expect('>=rver', '[10,20,]');
        Observer.Expect('>mark1&<=mark2', '[10,]');
        Observer.Expect('<=mark1', '[20,]');
        Observer.Expect('>rver&<=sver', '[10,]');
        Observer.Expect('sorted >mark1', '[10,]');
        Observer.Expect('sorted >=rver', '[20,10,]');
        Observer.Expect('sorted desc >=rver', '[10,20,]');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('findfirst >mark1', 'Yes 10');
        Observer.Expect('findlast >mark1', 'Yes 10');
        Observer.Expect('isempty >mark1', 'No');
        Observer.Expect('ref >mark1', '[10,]');
        Observer.Expect('ref >rver', '[10,]');
        Observer.Verify();
    end;
}
