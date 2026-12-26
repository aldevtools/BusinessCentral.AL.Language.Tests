namespace ALLanguage.IsolationProbe;

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: NumberSequence.Next (the overload without CompanySpecific, company-specific sequence) taken one, two or three times by a passing test
// a, read by the next test b of the same test codeunit, under the test runner codeunit with TestIsolation = Function (61300), its
// TestIsolation = Codeunit control (61301) and Microsoft's Test Runner - Isol. Codeunit (130450) and - Isol. Disabled (130451).
// Fixtures used: none (the helper "LT SQT3 Seq" is in this file).
// Probe (AL Runner issue 8002, the L1 shape under runner codeunits): the neighbour of tests/al-language/datatypes/numbersequence/data-type/SeqNextTryDefault.al
// (cells L1-L6, measured under the TestRunnerHub on 28.5 and 29.0 and under 130450 on 27.5). That file cannot run a custom runner; this one is
// run by the Windows nightly (and by a remote BC container through a runner codeunit) only. The sequence exists before test a: OnRun makes it
// with Insert(Name, 1, 1) and commits when it is missing. Test a takes the numbers and passes; test b reports every reading in its failure
// message when they differ from what BC gave (every runner gave the same readings). Readings: onrun = 'found' or 'created'; initialized = the codeunit's globals survived test a;
// a_taken = the numbers test a took relative to the first, S; a_ok = whether the TryFunction returned true; b_start, b_taken, b_after =
// Current, the number Next hands out and Current again in test b, relative to S.
// Cells T1-T6 are L1, L2, L3, L4, L5, L6 of SeqNextTryDefault.al with the same shapes.
// Cells T7-T10 (AL Runner issue 8002, review of the runner fix): the three Next with a guarded Codeunit.Run or a table row in test a.
// T7 = the three Next inside an `if Runee.Run()` whose OnRun raises after them; T8 = a succeeding guarded run (it commits) before the three Next;
// T9 = a succeeding guarded run after the three Next; T10 = a table row insert, then the three Next.
// Object ids 79368-79379 and 79395 (T10; 79380 is taken by SqNextNoCommit.al).
// BC versions: the Windows nightly's.

codeunit 79368 "LT SQT3 Seq"
{
    [TryFunction]
    procedure TryNexts(Name: Text; Count: Integer; Fail: Boolean; var Values: List of [BigInteger])
    var
        i: Integer;
    begin
        for i := 1 to Count do
            Values.Add(NumberSequence.Next(Name));
        if Fail then
            Error('raised after the Next calls');
    end;

    procedure Nexts(Name: Text; Count: Integer; var Values: List of [BigInteger])
    var
        i: Integer;
    begin
        for i := 1 to Count do
            Values.Add(NumberSequence.Next(Name));
    end;

    procedure NextsThenError(Name: Text; Count: Integer; var Values: List of [BigInteger])
    begin
        Nexts(Name, Count, Values);
        Error('raised after the Next calls');
    end;

    procedure Prepare(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit('found');
        NumberSequence.Insert(Name, 1, 1);
        Commit();
        exit('created');
    end;

    procedure RelList(Values: List of [BigInteger]): Text
    var
        Value: BigInteger;
        Result: Text;
    begin
        if Values.Count() = 0 then
            exit('none');
        foreach Value in Values do begin
            if Result <> '' then
                Result += ',';
            Result += Offset(Value, Values.Get(1));
        end;
        exit(Result);
    end;

    procedure RelCurrent(Name: Text; Base: BigInteger): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit('cur=' + Offset(NumberSequence.Current(Name), Base));
    end;

    procedure RelNext(Name: Text; Base: BigInteger): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit(Offset(NumberSequence.Next(Name), Base));
    end;

    procedure Offset(Value: BigInteger; Base: BigInteger): Text
    begin
        if Value = Base then
            exit('S');
        if Value > Base then
            exit('S+' + Format(Value - Base));
        exit('S-' + Format(Base - Value));
    end;
}

// T1: 3 Next inside a succeeding TryFunction.
// T1a takes the numbers and passes; T1b asserts the readings.
codeunit 79369 "LT SQT3 T1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T1a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, false, Values);
        ClearLastError();
    end;

    [Test]
    procedure T1b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450, 130451 and 61304: the same under every runner.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=Yes; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T1');
    end;
}

// T2: 1 Next inside a succeeding TryFunction.
// T2a takes the numbers and passes; T2b asserts the readings.
codeunit 79370 "LT SQT3 T2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T2a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 1, false, Values);
        ClearLastError();
    end;

    [Test]
    procedure T2b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450, 130451 and 61304: the same under every runner.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S; a_ok=Yes; b_start=cur=S; b_taken=S+1; b_after=cur=S+1' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T2');
    end;
}

// T3: 2 Next inside a succeeding TryFunction.
// T3a takes the numbers and passes; T3b asserts the readings.
codeunit 79371 "LT SQT3 T3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T3a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 2, false, Values);
        ClearLastError();
    end;

    [Test]
    procedure T3b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450, 130451 and 61304: the same under every runner.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1; a_ok=Yes; b_start=cur=S+1; b_taken=S+2; b_after=cur=S+2' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T3');
    end;
}

// T4: 3 Next, then an Error, all inside the TryFunction (the try fails, test a passes).
// T4a takes the numbers and passes; T4b asserts the readings.
codeunit 79372 "LT SQT3 T4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T4a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, true, Values);
        ClearLastError();
    end;

    [Test]
    procedure T4b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450, 130451 and 61304: the same under every runner.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=No; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T4');
    end;
}

// T5: 3 Next called directly, no TryFunction.
// T5a takes the numbers and passes; T5b asserts the readings.
codeunit 79373 "LT SQT3 T5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T5a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Seq.Nexts(Name(), 3, Values);
        Ok := true;
    end;

    [Test]
    procedure T5b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450, 130451 and 61304: the same under every runner.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=Yes; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T5');
    end;
}

// T6: 3 Next, then an Error, inside asserterror (test a passes).
// T6a takes the numbers and passes; T6b asserts the readings.
codeunit 79374 "LT SQT3 T6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T6a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        asserterror Seq.NextsThenError(Name(), 3, Values);
        ClearLastError();
    end;

    [Test]
    procedure T6b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450, 130451 and 61304: the same under every runner.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=No; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T6');
    end;
}

table 79375 "LT SQT3 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[40]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// The codeunit that test a runs with `if Runee.Run()`: Count Next calls on Name, then an Error when Fail is set.
codeunit 79376 "LT SQT3 Runee"
{
    var
        SeqName: Text;
        NextCount: Integer;
        FailAfter: Boolean;
        Taken: List of [BigInteger];

    procedure Setup(NewName: Text; NewCount: Integer; NewFail: Boolean)
    begin
        SeqName := NewName;
        NextCount := NewCount;
        FailAfter := NewFail;
        Clear(Taken);
    end;

    procedure GetTaken(var Values: List of [BigInteger])
    var
        Value: BigInteger;
    begin
        foreach Value in Taken do
            Values.Add(Value);
    end;

    trigger OnRun()
    var
        i: Integer;
    begin
        for i := 1 to NextCount do
            Taken.Add(NumberSequence.Next(SeqName));
        if FailAfter then
            Error('raised after the Next calls');
    end;
}

// T7: 3 Next inside a guarded run (`if Runee.Run()`) whose OnRun raises after them; the run returns false, test a passes.
// T7a takes the numbers and passes; T7b asserts the readings.
codeunit 79377 "LT SQT3 T7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Runee: Codeunit "LT SQT3 Runee";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T7a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Runee.Setup(Name(), 3, true);
        Ok := Runee.Run();
        Runee.GetTaken(Values);
        ClearLastError();
    end;

    [Test]
    procedure T7b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450 and 130451: no Next is undone.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=No; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T7');
    end;
}

// T8: a succeeding guarded run (it commits) BEFORE the 3 Next.
// T8a takes the numbers and passes; T8b asserts the readings.
codeunit 79378 "LT SQT3 T8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Runee: Codeunit "LT SQT3 Runee";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T8a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Runee.Setup(Name(), 0, false);
        Ok := Runee.Run();
        Seq.Nexts(Name(), 3, Values);
    end;

    [Test]
    procedure T8b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450 and 130451: no Next is undone.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=Yes; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T8');
    end;
}

// T9: a succeeding guarded run (it commits) AFTER the 3 Next.
// T9a takes the numbers and passes; T9b asserts the readings.
codeunit 79379 "LT SQT3 T9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Runee: Codeunit "LT SQT3 Runee";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T9a_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Seq.Nexts(Name(), 3, Values);
        Runee.Setup(Name(), 0, false);
        Ok := Runee.Run();
    end;

    [Test]
    procedure T9b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450 and 130451: no Next is undone.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=Yes; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T9');
    end;
}

// T10: a table row insert in test a, then the 3 Next.
// T10a takes the numbers and passes; T10b asserts the readings.
codeunit 79395 "LT SQT3 T10"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name());
    end;

    var
        Seq: Codeunit "LT SQT3 Seq";
        Runee: Codeunit "LT SQT3 Runee";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;

    [Test]
    procedure T10a_TakesNextAndPasses()
    var
        Row: Record "LT SQT3 Row";
    begin
        IsInitialized := true;
        Row.Init();
        Row."Key" := CopyStr(Format(CreateGuid()), 1, MaxStrLen(Row."Key"));
        Row.Insert();
        Seq.Nexts(Name(), 3, Values);
        Ok := true;
    end;

    [Test]
    procedure T10b_ReadsAndAsserts()
    var
        Base: BigInteger;
        Readings: Text;
    begin
        if Values.Count() > 0 then
            Base := Values.Get(1);
        Readings := StrSubstNo('onrun=%1; initialized=%2; a_taken=%3; a_ok=%4; b_start=%5; b_taken=%6; b_after=%7',
            OnRunState, IsInitialized, Seq.RelList(Values), Ok,
            Seq.RelCurrent(Name(), Base), Seq.RelNext(Name(), Base), Seq.RelCurrent(Name(), Base));
        // Measured on 27.5, 28.5 and 29.0 under 61300, 61301, 130450 and 130451: no Next is undone.
        if Readings <> 'onrun=found; initialized=Yes; a_taken=S,S+1,S+2; a_ok=Yes; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3' then
            Error('readings differ: %1', Readings);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQT3T10');
    end;
}
