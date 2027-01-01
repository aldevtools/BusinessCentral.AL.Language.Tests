// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner PR on login tables and Disabled isolation): the login writes SEVERAL tables. A test codeunit with
//   RequiredTestIsolation = Disabled changes one of them (A). Does a later codeunit (Codeunit or Function isolation) still read the
//   rows of the others (B) as the login wrote them, with no second login? (LgnDisabledLoginWrites.al has a login that writes one
//   table; its cells read the rows the Disabled codeunit deleted, never a second table.)
// Harness (see codeunits/run-onrun/RqIsolationModes.al): as LgnDisabledLoginWrites.al. BC 28+ legs run the codeunits through the
//   TestRunnerHub in ascending id order in one session; the test codeunits exist only on BC 28+ (#if BC28PLUS).
// Fixture: this file's login subscriber ("System Initialization".OnAfterLogin, Web session only) writes three rows into each of the
//   tables A1, A2, A3, A4 and B and counts its calls in a SingleInstance codeunit. A Disabled codeunit's first test (never fails)
//   writes a snapshot of every table's rows; later codeunits compare with it.
// Cells (every reader is a codeunit with one test; the Disabled changer's change is committed, none of the changers fails):
//   84670 anchor (Disabled, snapshot); 84671 control Codeunit, 84672 control Function (cell 4: no table changed yet);
//   84673 deletes the rows of A1 -> 84674 Codeunit, 84675 Function (cells 1 and 2, delete); 84676 modifies a row of A2 -> 84677,
//   84678 (modify); 84679 inserts a row into A3 -> 84680, 84681 (insert); every reader also reads A itself (cell 3). The changes
//   stay: a later reader sees the earlier changed tables changed too.
//   84682 Disabled changer of a row of Microsoft's "Guided Experience Item" (table 1990; it has rows when the anchor runs, written by
//   the standard login or the install; which of the two was not separated) -> 84683 Codeunit, 84684 Function read B; 84685 restores the row.
// Measured on BC 28.5 (28.5.54976.59048) and 29.0 (29.0.54011.59052), local BC on Linux legs that mirror the CI legs (2026-12-21);
//   every value is the same on both:
//   - The login ran once for the session (before the anchor's snapshot) and never again: 0 login runs since the snapshot in every
//     reader, Codeunit and Function isolation alike, in every cell. All 11 readers run in the one session of the snapshot.
//   - A Disabled codeunit's change to one login table (delete all rows of A1, modify a row of A2, insert a row into A3) stays for every
//     later reader, and the readers see it (A1: 0 rows; A2: the modified row; A3: 4 rows). The changes accumulate: a later reader
//     sees the earlier changed tables changed too.
//   - The other login tables are not written again: A4 and B read as the login wrote them (3 rows each) in every reader, including
//     the tables a Disabled codeunit changed before another table's change.
//   - Control (nothing changed): all five tables as the login wrote them, in Codeunit and Function isolation.
//   - Microsoft's "Guided Experience Item" (1990): a Disabled codeunit's modified row is read by the later Codeunit and Function readers
//     (1 row with the marker), and B stays as the login wrote it. Only stable facts are asserted (the table has rows when the anchor
//     runs, so the number of its rows is not asserted; the readers compare it with the snapshot).
// BC 27.5: not measured. The observing tests and codeunits exist only on BC 28+ (#if BC28PLUS); the CI 27 legs have no TestRunnerHub
//   and run every codeunit under 130450. The file compiles there (the tables and helper codeunits) and runs no test.
// Object ids 84660-84685.
// BC versions: 27.5, 28.5, 29.0

// local object: the rows are written by this file's login subscriber and must outlive the test codeunit that wrote them
table 84660 "LGN LTB A1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: see table 84660
table 84661 "LGN LTB A2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: see table 84660
table 84662 "LGN LTB A3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: see table 84660
table 84663 "LGN LTB A4"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: see table 84660
table 84664 "LGN LTB B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: what the anchor codeunit leaves for the later codeunits; it must be committed and read by a later codeunit
table 84665 "LGN LTB Mark"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Value; Integer) { }
        field(3; Txt; Text[250]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: the subscriber exists to be run by the login of the test session; it writes only in a Web session and never fails.
codeunit 84666 "LGN LTB Login Subs"
{
    local procedure Fill(TableNo: Integer; Tag: Text)
    var
        RecRef: RecordRef;
        i: Integer;
    begin
        RecRef.Open(TableNo);
        // the rows of an earlier login stay in the database: the next session on it inserts the same keys
        RecRef.DeleteAll();
        for i := 1 to 3 do begin
            RecRef.Init();
            RecRef.Field(1).Value := i;
            RecRef.Field(2).Value := CopyStr(Tag + '-r' + Format(i), 1, 30);
            RecRef.Insert();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Counter: Codeunit "LGN LTB Login Count";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Counter.Add();
        Fill(Database::"LGN LTB A1", 'a1');
        Fill(Database::"LGN LTB A2", 'a2');
        Fill(Database::"LGN LTB A3", 'a3');
        Fill(Database::"LGN LTB A4", 'a4');
        Fill(Database::"LGN LTB B", 'b');
    end;
}

// singleinstance-shared-on-purpose: the subject is whether the login runs again in the one session the test runner uses for several
// test codeunits; the counter is the session's memory of it, never reset, and every test reads it relative to the snapshot.
codeunit 84667 "LGN LTB Login Count"
{
    SingleInstance = true;

    var
        Calls: Integer;

    procedure Add()
    begin
        Calls += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Calls);
    end;
}

// The reads and writes every test codeunit of this file shares.
codeunit 84668 "LGN LTB Probe"
{
    procedure Digest(TableNo: Integer): Text
    var
        RecRef: RecordRef;
        Result: Text;
    begin
        RecRef.Open(TableNo);
        Result := Format(RecRef.Count()) + ':';
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value) + '=' + Format(RecRef.Field(2).Value) + ';';
            until RecRef.Next() = 0;
        exit(Result);
    end;

    procedure Put(MarkKey: Code[30]; NewValue: Integer; NewText: Text)
    var
        Mark: Record "LGN LTB Mark";
    begin
        if not Mark.Get(MarkKey) then begin
            Mark."Key" := MarkKey;
            Mark.Insert();
        end;
        Mark.Value := NewValue;
        Mark.Txt := CopyStr(NewText, 1, 250);
        Mark.Modify();
    end;

    procedure GetTxt(MarkKey: Code[30]): Text
    var
        Mark: Record "LGN LTB Mark";
    begin
        if Mark.Get(MarkKey) then
            exit(Mark.Txt);
        exit('<none>');
    end;

    procedure GetVal(MarkKey: Code[30]): Integer
    var
        Mark: Record "LGN LTB Mark";
    begin
        if Mark.Get(MarkKey) then
            exit(Mark.Value);
        exit(-1);
    end;

    // Snapshot of a Disabled codeunit's first test: the session, the login calls so far and the rows of A1 to A4 and B.
    procedure Snap()
    var
        Counter: Codeunit "LGN LTB Login Count";
        i: Integer;
    begin
        Put('S', SessionId(), '');
        Put('CALLS', Counter.Get(), '');
        for i := 0 to 4 do
            Put('T' + Format(i), 0, Digest(84660 + i));
        Put('GEI COUNT', GeiRows(), '');
    end;

    procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Counter: Codeunit "LGN LTB Login Count";
        Names: List of [Text];
        i: Integer;
        Rows: Text;
    begin
        Names.AddRange('A1', 'A2', 'A3', 'A4', 'B');
        Observer.Observe('snapshot found', Format(GetVal('S') <> -1));
        Observer.Observe('same session as the snapshot', Format(SessionId() = GetVal('S')));
        Observer.Observe('login runs since the snapshot', Format(Counter.Get() - GetVal('CALLS')));
        for i := 0 to 4 do begin
            Rows := Digest(84660 + i);
            Observer.Observe(Names.Get(i + 1) + ' rows', Rows);
            Observer.Observe(Names.Get(i + 1) + ' as the login wrote it', Format(Rows = GetTxt('T' + Format(i))));
        end;
    end;

    // "Guided Experience Item" (1990) is not accessible from AL code of an extension, so it is read through a RecordRef.
    procedure GeiRows(): Integer
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(1990);
        exit(RecRef.Count());
    end;

    procedure GeiShortTitleField(var RecRef: RecordRef): Integer
    var
        i: Integer;
    begin
        for i := 1 to RecRef.FieldCount() do
            if RecRef.FieldIndex(i).Name = 'Short Title' then
                exit(RecRef.FieldIndex(i).Number);
        exit(0);
    end;

    procedure ObserveGei(var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        FldNo: Integer;
    begin
        RecRef.Open(1990);
        FldNo := GeiShortTitleField(RecRef);
        Observer.Observe('GEI rows as at the snapshot', Format(RecRef.Count() = GetVal('GEI COUNT')));
        RecRef.Field(FldNo).SetRange('LTBMOD');
        Observer.Observe('GEI rows with the marker', Format(RecRef.Count()));
    end;
}

#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
// The anchor: a Disabled codeunit whose first test writes the snapshot the later codeunits compare with.
codeunit 84670 "LGN LTB Anchor"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LTB_Anchor_Snap()
    // CLAIM: Setup, not a measurement: writes the snapshot that the later codeunits compare with.
    var
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.Snap();
    end;

    [Test]
    procedure LTB_Anchor_NoSecondLogin_AllTablesAsLoginWrote()
    // CLAIM: After the login, the anchor codeunit reads the rows of all five login tables as the login wrote them, with no login run since its snapshot.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Probe.ObserveGei(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '3:1=a1-r1;2=a1-r2;3=a1-r3;');
        Observer.Expect('A1 as the login wrote it', 'Yes');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-r2;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'Yes');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Expect('GEI rows as at the snapshot', 'Yes');
        Observer.Expect('GEI rows with the marker', '0');
        Observer.Verify();
    end;
}

// Cell 4: control, nothing changed yet.
codeunit 84671 "LGN LTB Control Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure LTB_Control_Codeunit_NoSecondLogin_AllTablesAsLoginWrote()
    // CLAIM: With no table changed, a Codeunit isolation codeunit reads every login table as the login wrote it, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Probe.ObserveGei(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '3:1=a1-r1;2=a1-r2;3=a1-r3;');
        Observer.Expect('A1 as the login wrote it', 'Yes');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-r2;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'Yes');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Expect('GEI rows as at the snapshot', 'Yes');
        Observer.Expect('GEI rows with the marker', '0');
        Observer.Verify();
    end;
}

codeunit 84672 "LGN LTB Control Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure LTB_Control_Function_NoSecondLogin_AllTablesAsLoginWrote()
    // CLAIM: With no table changed, a Function isolation codeunit reads every login table as the login wrote it, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Probe.ObserveGei(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '3:1=a1-r1;2=a1-r2;3=a1-r3;');
        Observer.Expect('A1 as the login wrote it', 'Yes');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-r2;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'Yes');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Expect('GEI rows as at the snapshot', 'Yes');
        Observer.Expect('GEI rows with the marker', '0');
        Observer.Verify();
    end;
}

// Cells 1 to 3, delete: a Disabled codeunit deletes the rows of A1.
codeunit 84673 "LGN LTB Delete Changer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LTB_Delete_ChangesA()
    var
        A: Record "LGN LTB A1";
    begin
        A.DeleteAll();
    end;
}

codeunit 84674 "LGN LTB Delete Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure LTB_Delete_Codeunit_NoSecondLogin_OtherTablesUnchanged()
    // CLAIM: After a Disabled codeunit deleted all rows of one login table, a Codeunit isolation codeunit reads that table empty and the other login tables as the login wrote them, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-r2;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'Yes');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Verify();
    end;
}

codeunit 84675 "LGN LTB Delete Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure LTB_Delete_Function_NoSecondLogin_OtherTablesUnchanged()
    // CLAIM: After a Disabled codeunit deleted all rows of one login table, a Function isolation codeunit reads that table empty and the other login tables as the login wrote them, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-r2;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'Yes');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Verify();
    end;
}

// Cells 1 to 3, modify: a Disabled codeunit modifies one row of A2.
codeunit 84676 "LGN LTB Modify Changer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LTB_Modify_ChangesA()
    var
        A: Record "LGN LTB A2";
    begin
        A.Get(2);
        A.Val := 'a2-changed';
        A.Modify();
    end;
}

codeunit 84677 "LGN LTB Modify Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure LTB_Modify_Codeunit_NoSecondLogin_OtherTablesUnchanged()
    // CLAIM: After a Disabled codeunit modified a row of a second login table, a Codeunit isolation codeunit reads the modified row and the untouched tables as the login wrote them, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-changed;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'No');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Verify();
    end;
}

codeunit 84678 "LGN LTB Modify Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure LTB_Modify_Function_NoSecondLogin_OtherTablesUnchanged()
    // CLAIM: After a Disabled codeunit modified a row of a second login table, a Function isolation codeunit reads the modified row and the untouched tables as the login wrote them, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-changed;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'No');
        Observer.Expect('A3 rows', '3:1=a3-r1;2=a3-r2;3=a3-r3;');
        Observer.Expect('A3 as the login wrote it', 'Yes');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Verify();
    end;
}

// Cells 1 to 3, insert: a Disabled codeunit inserts a fourth row into A3.
codeunit 84679 "LGN LTB Insert Changer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LTB_Insert_ChangesA()
    var
        A: Record "LGN LTB A3";
    begin
        A.Init();
        A."No." := 4;
        A.Val := 'a3-new';
        A.Insert();
    end;
}

codeunit 84680 "LGN LTB Insert Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure LTB_Insert_Codeunit_NoSecondLogin_OtherTablesUnchanged()
    // CLAIM: After a Disabled codeunit inserted a row into a third login table, a Codeunit isolation codeunit reads the new row and the untouched tables as the login wrote them, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-changed;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'No');
        Observer.Expect('A3 rows', '4:1=a3-r1;2=a3-r2;3=a3-r3;4=a3-new;');
        Observer.Expect('A3 as the login wrote it', 'No');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Verify();
    end;
}

codeunit 84681 "LGN LTB Insert Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure LTB_Insert_Function_NoSecondLogin_OtherTablesUnchanged()
    // CLAIM: After a Disabled codeunit inserted a row into a third login table, a Function isolation codeunit reads the new row and the untouched tables as the login wrote them, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-changed;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'No');
        Observer.Expect('A3 rows', '4:1=a3-r1;2=a3-r2;3=a3-r3;4=a3-new;');
        Observer.Expect('A3 as the login wrote it', 'No');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Verify();
    end;
}

// Microsoft's table: a Disabled codeunit changes the "Short Title" of the first row of "Guided Experience Item"; the later codeunits
// read B and the table. The next codeunit but one puts the title back.
codeunit 84682 "LGN LTB Gei Changer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LTB_Gei_ChangesRow()
    var
        RecRef: RecordRef;
        Probe: Codeunit "LGN LTB Probe";
        FldNo: Integer;
    begin
        RecRef.Open(1990);
        FldNo := Probe.GeiShortTitleField(RecRef);
        if RecRef.FindFirst() then begin
            Probe.Put('GEI TITLE', 1, Format(RecRef.Field(FldNo).Value));
            RecRef.Field(FldNo).Value := 'LTBMOD';
            RecRef.Modify();
        end;
    end;
}

codeunit 84683 "LGN LTB Gei Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure LTB_Gei_Codeunit_NoSecondLogin_ChangeVisibleLoginTableUnchanged()
    // CLAIM: After a Disabled codeunit modified a row of Microsoft's Guided Experience Item table, a Codeunit isolation codeunit reads that change and the login table B as the login wrote it, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Probe.ObserveGei(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-changed;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'No');
        Observer.Expect('A3 rows', '4:1=a3-r1;2=a3-r2;3=a3-r3;4=a3-new;');
        Observer.Expect('A3 as the login wrote it', 'No');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Expect('GEI rows as at the snapshot', 'Yes');
        Observer.Expect('GEI rows with the marker', '1');
        Observer.Verify();
    end;
}

codeunit 84684 "LGN LTB Gei Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure LTB_Gei_Function_NoSecondLogin_ChangeVisibleLoginTableUnchanged()
    // CLAIM: After a Disabled codeunit modified a row of Microsoft's Guided Experience Item table, a Function isolation codeunit reads that change and the login table B as the login wrote it, with no second login.
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LGN LTB Probe";
    begin
        Probe.ObserveAll(Observer);
        Probe.ObserveGei(Observer);
        Observer.Expect('snapshot found', 'Yes');
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('login runs since the snapshot', '0');
        Observer.Expect('A1 rows', '0:');
        Observer.Expect('A1 as the login wrote it', 'No');
        Observer.Expect('A2 rows', '3:1=a2-r1;2=a2-changed;3=a2-r3;');
        Observer.Expect('A2 as the login wrote it', 'No');
        Observer.Expect('A3 rows', '4:1=a3-r1;2=a3-r2;3=a3-r3;4=a3-new;');
        Observer.Expect('A3 as the login wrote it', 'No');
        Observer.Expect('A4 rows', '3:1=a4-r1;2=a4-r2;3=a4-r3;');
        Observer.Expect('A4 as the login wrote it', 'Yes');
        Observer.Expect('B rows', '3:1=b-r1;2=b-r2;3=b-r3;');
        Observer.Expect('B as the login wrote it', 'Yes');
        Observer.Expect('GEI rows as at the snapshot', 'Yes');
        Observer.Expect('GEI rows with the marker', '1');
        Observer.Verify();
    end;
}

// Puts the "Short Title" of the changed row of "Guided Experience Item" back (the database is shared with the other test codeunits).
codeunit 84685 "LGN LTB Gei Restore"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure LTB_Gei_RestoresRow()
    var
        RecRef: RecordRef;
        Probe: Codeunit "LGN LTB Probe";
        FldNo: Integer;
    begin
        RecRef.Open(1990);
        FldNo := Probe.GeiShortTitleField(RecRef);
        RecRef.Field(FldNo).SetRange('LTBMOD');
        if RecRef.FindFirst() then begin
            RecRef.Field(FldNo).Value := Probe.GetTxt('GEI TITLE');
            RecRef.Modify();
        end;
    end;
}
#endif
