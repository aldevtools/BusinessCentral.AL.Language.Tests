namespace ALLanguage.IsolationProbe;

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: NumberSequence.Next (the overload without CompanySpecific, company-specific sequence) taken one, two or three times by a passing test
// a, read by the next test b of the same test codeunit, under the test runner codeunit with TestIsolation = Function (61300), its
// TestIsolation = Codeunit control (61301) and Microsoft's Test Runner - Isol. Codeunit (130450) and - Isol. Disabled (130451).
// Fixtures used: none (the helper "LT SQT3 Seq" is in this file).
// Probe (AL Runner issue 8002, the L1 shape under runner codeunits): the neighbour of tests/al-language/codeunits/run-onrun/SeqNextTryDefault.al
// (cells L1-L6, measured under the TestRunnerHub on 28.5 and 29.0 and under 130450 on 27.5). That file cannot run a custom runner; this one is
// run by the Windows nightly (and by a remote BC container through a runner codeunit) only. The sequence exists before test a: OnRun makes it
// with Insert(Name, 1, 1) and commits when it is missing. Test a takes the numbers and passes; test b reports every reading in its failure
// message when they differ from what BC gave (every runner gave the same readings). Readings: onrun = 'found' or 'created'; initialized = the codeunit's globals survived test a;
// a_taken = the numbers test a took relative to the first, S; a_ok = whether the TryFunction returned true; b_start, b_taken, b_after =
// Current, the number Next hands out and Current again in test b, relative to S.
// Cells T1-T6 are L1, L2, L3, L4, L5, L6 of SeqNextTryDefault.al with the same shapes.
// Object ids 79368-79374.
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
