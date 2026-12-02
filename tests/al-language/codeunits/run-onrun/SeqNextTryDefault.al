// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT SQH Install" (73339) of SeqNextHubFunction.al makes the sequences
// Probe (AL Runner issue 8002, the L1 shape): what the next test of the same test codeunit reads of a number sequence after an earlier,
//   passing test took NumberSequence.Next(Name) one, two or three times INSIDE A [TryFunction], with the overloads the No. Series
//   "Sequence" implementation uses (no CompanySpecific argument, so the sequence is company-specific). A neighbour of SeqNextHubFunction.al
//   (one Next, called directly, CompanySpecific false or true), whose install code also makes the sequences of this file. The sequence exists
//   before any test codeunit runs: install code made it with Insert(Name, 1, 1) and no Next. Test a takes the numbers and passes; test b reads
//   Current, takes Next and observes.
// Cells, each one test codeunit with two tests (a and b), the sequence of each named LTSQT<cell>:
//   - L1: three Next through a TryFunction that succeeds. Variants: no RequiredTestIsolation (the default), Function, Disabled, Codeunit;
//   - L2, L3: one and two Next through a TryFunction that succeeds (default and Function);
//   - L4: two Next, then an Error, all inside the TryFunction; the try fails, test a handles it and passes (default and Function);
//   - L5: three Next called directly, no TryFunction (default and Function);
//   - L6: two Next, then an Error, inside asserterror (default and Function).
//   - L4T, L6T (74588-74591): L4 and L6 with three Next calls instead of two (default and Function); the sequences are LTSQTL4T, LTSQTL4TF, LTSQTL6T and LTSQTL6TF.
// Numbers are relative to the first number test a took (S): Next of a fresh sequence hands out its seed first, but a repeated pass of a codeunit
// would start higher, so the absolute first number is observed and not asserted. 'cur=' is Current, 'error' would be a Current that raises.
// Measured on a local BC 27.5, 28.5 and 29.0 (a standalone app with the same objects), the same on all three, in every cell and variant:
//   - Every Next of test a stays taken when test b starts: after one, two or three Next (through a TryFunction or not) Current reads S, S+1 or
//     S+2 (the last number test a took) and Next gives the number after it; the next Current is that number.
//   - A TryFunction that fails after its Next calls (L4) and an asserterror around them (L6) keep the numbers taken too: no Next is undone.
//   - RequiredTestIsolation (none, Function, Disabled, Codeunit) changes nothing in these readings; the codeunit's globals survive test a.
//   - L4T and L6T (three Next, then an Error inside the TryFunction or asserterror) read like L4 and L6: cur=S+2, Next gives S+3, no Next undone.
//   - The same shapes under the runner codeunits 61300 (Function), 61301 (Codeunit), 130450, 130451 (Disabled) and 61304 (Disabled, custom) are cells T1-T6 of
//     tests/al-language-isolation-probe/src/SqNextThree.al (Windows nightly app; measured on a remote 27.5, 28.5 and 29.0 container): the same readings, no Next undone.
// Object ids 74573-74591.
// BC versions: 27.5, 28.5, 29.0

codeunit 74573 "LT SQT Seq"
{
    // Count x NumberSequence.Next(Name) (the overload without CompanySpecific, as the No. Series "Sequence" implementation calls it)
    // inside a TryFunction; with Fail the TryFunction raises after the last Next.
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

    // The same calls with no TryFunction around them.
    procedure Nexts(Name: Text; Count: Integer; var Values: List of [BigInteger])
    var
        i: Integer;
    begin
        for i := 1 to Count do
            Values.Add(NumberSequence.Next(Name));
    end;

    // The same calls, then an error: for asserterror.
    procedure NextsThenError(Name: Text; Count: Integer; var Values: List of [BigInteger])
    begin
        Nexts(Name, Count, Values);
        Error('raised after the Next calls');
    end;

    // The numbers taken, relative to the first one taken: 'S', 'S+1', 'S+2'; comma-separated.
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

    // 'cur=' and the Current value relative to Base, or 'error' when Current raises.
    procedure RelCurrent(Name: Text; Base: BigInteger): Text
    var
        Value: BigInteger;
    begin
        if not TryCurrent(Name, Value) then begin
            ClearLastError();
            exit('error');
        end;
        exit('cur=' + Offset(Value, Base));
    end;

    [TryFunction]
    local procedure TryCurrent(Name: Text; var Value: BigInteger)
    begin
        Value := NumberSequence.Current(Name);
    end;

    procedure RelNext(Name: Text; Base: BigInteger): Text
    begin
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

// L1: 3 NumberSequence.Next through a [TryFunction], the try succeeds; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL1' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74574 "LT SQT L1 Three Try"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, false, Values);
        if not Ok then
            Error('a TryFunction that takes 3 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL1');
    end;
}

// L1 Function: 3 NumberSequence.Next through a [TryFunction], the try succeeds; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL1F' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74575 "LT SQT L1 Three Try F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, false, Values);
        if not Ok then
            Error('a TryFunction that takes 3 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL1F');
    end;
}

// L1 Disabled: 3 NumberSequence.Next through a [TryFunction], the try succeeds; RequiredTestIsolation = Disabled.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL1D' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74576 "LT SQT L1 Three Try D"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, false, Values);
        if not Ok then
            Error('a TryFunction that takes 3 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL1D');
    end;
}

// L1 Codeunit: 3 NumberSequence.Next through a [TryFunction], the try succeeds; RequiredTestIsolation = Codeunit.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL1C' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74577 "LT SQT L1 Three Try C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, false, Values);
        if not Ok then
            Error('a TryFunction that takes 3 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL1C');
    end;
}

// L2: 1 NumberSequence.Next through a [TryFunction], the try succeeds; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL2' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74578 "LT SQT L2 One Try"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 1, false, Values);
        if not Ok then
            Error('a TryFunction that takes 1 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '1');
        Observer.Expect('a_taken', 'S');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S');
        Observer.Expect('b_taken', 'S+1');
        Observer.Expect('b_after', 'cur=S+1');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL2');
    end;
}

// L2 Function: 1 NumberSequence.Next through a [TryFunction], the try succeeds; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL2F' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74579 "LT SQT L2 One Try F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 1, false, Values);
        if not Ok then
            Error('a TryFunction that takes 1 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '1');
        Observer.Expect('a_taken', 'S');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S');
        Observer.Expect('b_taken', 'S+1');
        Observer.Expect('b_after', 'cur=S+1');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL2F');
    end;
}

// L3: 2 NumberSequence.Next through a [TryFunction], the try succeeds; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL3' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74580 "LT SQT L3 Two Try"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 2, false, Values);
        if not Ok then
            Error('a TryFunction that takes 2 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '2');
        Observer.Expect('a_taken', 'S,S+1');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S+1');
        Observer.Expect('b_taken', 'S+2');
        Observer.Expect('b_after', 'cur=S+2');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL3');
    end;
}

// L3 Function: 2 NumberSequence.Next through a [TryFunction], the try succeeds; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL3F' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74581 "LT SQT L3 Two Try F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 2, false, Values);
        if not Ok then
            Error('a TryFunction that takes 2 Next calls failed: %1', GetLastErrorText());
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '2');
        Observer.Expect('a_taken', 'S,S+1');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'Yes');
        Observer.Expect('b_current', 'cur=S+1');
        Observer.Expect('b_taken', 'S+2');
        Observer.Expect('b_after', 'cur=S+2');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL3F');
    end;
}

// L4: 2 NumberSequence.Next, then an Error, all in one [TryFunction]; the try fails and test a passes; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL4' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74582 "LT SQT L4 Two Then Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 2, true, Values);
        if Ok then
            Error('the TryFunction was expected to fail');
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '2');
        Observer.Expect('a_taken', 'S,S+1');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'No');
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+1');
        Observer.Expect('b_taken', 'S+2');
        Observer.Expect('b_after', 'cur=S+2');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL4');
    end;
}

// L4 Function: 2 NumberSequence.Next, then an Error, all in one [TryFunction]; the try fails and test a passes; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL4F' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74583 "LT SQT L4 Two Then Error F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 2, true, Values);
        if Ok then
            Error('the TryFunction was expected to fail');
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '2');
        Observer.Expect('a_taken', 'S,S+1');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'No');
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+1');
        Observer.Expect('b_taken', 'S+2');
        Observer.Expect('b_after', 'cur=S+2');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL4F');
    end;
}

// L5: 3 NumberSequence.Next called directly, no TryFunction; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL5' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74584 "LT SQT L5 Three Direct"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Seq.Nexts(Name(), 3, Values);
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL5');
    end;
}

// L5 Function: 3 NumberSequence.Next called directly, no TryFunction; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL5F' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74585 "LT SQT L5 Three Direct F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Seq.Nexts(Name(), 3, Values);
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL5F');
    end;
}

// L6: 2 NumberSequence.Next, then an Error inside asserterror; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL6' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74586 "LT SQT L6 Two Asserterror"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        asserterror Seq.NextsThenError(Name(), 2, Values);
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '2');
        Observer.Expect('a_taken', 'S,S+1');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+1');
        Observer.Expect('b_taken', 'S+2');
        Observer.Expect('b_after', 'cur=S+2');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL6');
    end;
}

// L6 Function: 2 NumberSequence.Next, then an Error inside asserterror; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL6F' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74587 "LT SQT L6 Two Asserterror F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        asserterror Seq.NextsThenError(Name(), 2, Values);
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '2');
        Observer.Expect('a_taken', 'S,S+1');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+1');
        Observer.Expect('b_taken', 'S+2');
        Observer.Expect('b_after', 'cur=S+2');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL6F');
    end;
}

// L4 (three Next): 3 NumberSequence.Next, then an Error, all in one [TryFunction]; the try fails and test a passes; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL4T' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74588 "LT SQT L4 Three Then Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, true, Values);
        if Ok then
            Error('the TryFunction was expected to fail');
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'No');
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL4T');
    end;
}

// L4 Function (three Next): 3 NumberSequence.Next, then an Error, all in one [TryFunction]; the try fails and test a passes; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL4TF' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74589 "LT SQT L4 Three Then Error F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        Ok := Seq.TryNexts(Name(), 3, true, Values);
        if Ok then
            Error('the TryFunction was expected to fail');
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_try_ok', Format(Ok));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_try_ok', 'No');
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL4TF');
    end;
}

// L6 (three Next): 3 NumberSequence.Next, then an Error inside asserterror; no RequiredTestIsolation (default).
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL6T' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74590 "LT SQT L6 Three Asserterror"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        asserterror Seq.NextsThenError(Name(), 3, Values);
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL6T');
    end;
}

// L6 Function (three Next): 3 NumberSequence.Next, then an Error inside asserterror; RequiredTestIsolation = Function.
// Test a takes the numbers and passes. Test b reads Current, takes Next and observes. Sequence 'LTSQTL6TF' (default overloads, company-specific)
// is made by install code with Insert(Name, 1, 1) and no Next.
codeunit 74591 "LT SQT L6 Three Asserterror F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "LT SQT Seq";
        Values: List of [BigInteger];
        IsInitialized: Boolean;
        Ok: Boolean;
        TryError: Text;

    [Test]
    procedure A_TakesNextAndPasses()
    begin
        IsInitialized := true;
        asserterror Seq.NextsThenError(Name(), 3, Values);
        TryError := GetLastErrorText();
        ClearLastError();
    end;

    [Test]
    procedure B_ReadsAndObserves()
    var
        Observer: Codeunit "Probe Observer";
        First: BigInteger;
    begin
        Observer.Observe('initialized', Format(IsInitialized));
        Observer.Observe('a_count', Format(Values.Count()));
        Observer.Observe('a_taken', Seq.RelList(Values));
        Observer.Observe('a_first_absolute', Format(FirstOf()));
        Observer.Observe('a_error', TryError);
        First := FirstOf();
        Observer.Observe('b_current', Seq.RelCurrent(Name(), First));
        Observer.Observe('b_taken', Seq.RelNext(Name(), First));
        Observer.Observe('b_after', Seq.RelCurrent(Name(), First));
        Observer.Expect('initialized', 'Yes');
        Observer.Expect('a_count', '3');
        Observer.Expect('a_taken', 'S,S+1,S+2');
        Observer.Ignore('a_first_absolute'); // observed, not asserted: a repeated pass starts higher
        Observer.Expect('a_error', 'raised after the Next calls');
        Observer.Expect('b_current', 'cur=S+2');
        Observer.Expect('b_taken', 'S+3');
        Observer.Expect('b_after', 'cur=S+3');
        Observer.Verify();
    end;

    local procedure FirstOf(): BigInteger
    begin
        if Values.Count() = 0 then
            exit(0);
        exit(Values.Get(1));
    end;

    local procedure Name(): Text
    begin
        exit('LTSQTL6TF');
    end;
}
