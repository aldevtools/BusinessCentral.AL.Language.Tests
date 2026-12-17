// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-call-dotnet-from-al
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; own dotnet aliases LtDt*; codeunit 99042
// Probe: sub-millisecond ticks of a DotNet System.DateTime and what a trip through AL does to them (aldevtools/BusinessCentral.AL.Runner#9399).
// Moments parsed with DateTime.Parse (7 fraction digits, Z suffix unless named): .1234567, 12:00:59.9999999, .0005000, .0004999,
//   .0015000, .0025000, and .1234567 without a suffix. Per moment: Ticks, ToFileTime(), ToString('o'), Millisecond, the Ticks of a
//   DotNet-to-DotNet copy, the AL DateTime it gives (Format 9 and milliseconds after 12:00:00), the Ticks and 'o' of that AL DateTime
//   back in DotNet, a Variant round trip (DotNet -> Variant -> DotNet, and Variant -> AL), "DotNet DateTime + 0 Duration",
//   AddTicks(1) and ToUniversalTime().Ticks. Also Now / UtcNow sub-millisecond ticks, Now through AL, CurrentDateTime and an AL
//   literal with .123.
// Measured locally on BC on Linux 27.5, 28.5 and 29.0 (the CI leg setup); all three gave the same values.
//   - A DotNet DateTime keeps all 7 digits: Ticks, ToFileTime, 'o', a DotNet copy, AddTicks(1) (+1) and ToUniversalTime keep them.
//   - Every trip through AL TRUNCATES to the millisecond (never rounds): .0005000 and .0004999 give .000, .0015000 gives .001,
//     .0025000 gives .002, 12:00:59.9999999 gives 12:00:59.999. That holds for AL := Dn, a Variant (DotNet -> Variant -> DotNet as
//     well) and "Dn + Duration". Back in DotNet the value has whole-millisecond ticks and kind Utc.
//   - DateTime.Now and UtcNow have sub-millisecond ticks; Now through AL and CurrentDateTime in DotNet have Ticks mod 10000 = 0.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtDtDateTime) { }
    }
}

codeunit 99042 "LT DotNet DtSubMsTicks"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Utc(Moment: Text): DateTime
    var
        Dt: DateTime;
    begin
        Evaluate(Dt, Moment, 9);
        exit(Dt);
    end;

    [TryFunction]
    local procedure DoStep(Moment: Text; Step: Text; var R: Text)
    var
        Dn: DotNet LtDtDateTime;
        Dn2: DotNet LtDtDateTime;
        Al: DateTime;
        Base: DateTime;
        V: Variant;
        Ms: BigInteger;
        Zero: Duration;
    begin
        Dn := Dn.Parse(Moment);
        case Step of
            'ticks':
                R := Format(Dn.Ticks);
            'tofiletime':
                R := Format(Dn.ToFileTime());
            'tostring-o':
                R := Dn.ToString('o');
            'millisecond':
                R := Format(Dn.Millisecond);
            'dotnet-copy-ticks':
                begin
                    Dn2 := Dn;
                    R := Format(Dn2.Ticks);
                end;
            'al-format9':
                begin
                    Al := Dn;
                    R := Format(Al, 0, 9);
                end;
            'al-ms-after-noon':
                begin
                    Al := Dn;
                    Base := Utc('2023-01-15T12:00:00Z');
                    Ms := Al - Base;
                    R := Format(Ms);
                end;
            'al-back-ticks':
                begin
                    Al := Dn;
                    Dn2 := Al;
                    R := Format(Dn2.Ticks);
                end;
            'al-back-o':
                begin
                    Al := Dn;
                    Dn2 := Al;
                    R := Dn2.ToString('o');
                end;
            'variant-back-ticks':
                begin
                    V := Dn;
                    Dn2 := V;
                    R := Format(Dn2.Ticks);
                end;
            'variant-to-al-format9':
                begin
                    V := Dn;
                    Al := V;
                    R := Format(Al, 0, 9);
                end;
            'plus-zero-duration-format9':
                begin
                    Al := Dn + Zero;
                    R := Format(Al, 0, 9);
                end;
            'addticks-1':
                R := Format(Dn.AddTicks(1).Ticks - Dn.Ticks);
            'touniversal-ticks':
                R := Format(Dn.ToUniversalTime().Ticks);
        end;
    end;

    local procedure Run(Moment: Text; Step: Text): Text
    var
        R: Text;
    begin
        ClearLastError();
        if DoStep(Moment, Step, R) then
            exit('ok:' + R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ObserveMoment(Moment: Text; var Obs: Codeunit "Probe Observer")
    begin
        Obs.Observe('ticks', Run(Moment, 'ticks'));
        Obs.Observe('tofiletime', Run(Moment, 'tofiletime'));
        Obs.Observe('tostring-o', Run(Moment, 'tostring-o'));
        Obs.Observe('millisecond', Run(Moment, 'millisecond'));
        Obs.Observe('dotnet-copy-ticks', Run(Moment, 'dotnet-copy-ticks'));
        Obs.Observe('al-format9', Run(Moment, 'al-format9'));
        Obs.Observe('al-ms-after-noon', Run(Moment, 'al-ms-after-noon'));
        Obs.Observe('al-back-ticks', Run(Moment, 'al-back-ticks'));
        Obs.Observe('al-back-o', Run(Moment, 'al-back-o'));
        Obs.Observe('variant-back-ticks', Run(Moment, 'variant-back-ticks'));
        Obs.Observe('variant-to-al-format9', Run(Moment, 'variant-to-al-format9'));
        Obs.Observe('plus-zero-duration-format9', Run(Moment, 'plus-zero-duration-format9'));
        Obs.Observe('addticks-1', Run(Moment, 'addticks-1'));
        Obs.Observe('touniversal-ticks', Run(Moment, 'touniversal-ticks'));
    end;

    [Test]
    procedure Ticks_SevenDigits_1234567()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:00.1234567Z', Obs);
        Obs.Expect('ticks', 'ok:638093808001234567');
        Obs.Expect('tofiletime', 'ok:133182576001234567');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:00.1234567+00:00');
        Obs.Expect('millisecond', 'ok:123');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808001234567');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:00.123Z');
        Obs.Expect('al-ms-after-noon', 'ok:123');
        Obs.Expect('al-back-ticks', 'ok:638093808001230000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:00.1230000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808001230000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:00.123Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:00.123Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808001234567');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_SevenDigits_9999999_SecondBoundary()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:59.9999999Z', Obs);
        Obs.Expect('ticks', 'ok:638093808599999999');
        Obs.Expect('tofiletime', 'ok:133182576599999999');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:59.9999999+00:00');
        Obs.Expect('millisecond', 'ok:999');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808599999999');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:59.999Z');
        Obs.Expect('al-ms-after-noon', 'ok:59999');
        Obs.Expect('al-back-ticks', 'ok:638093808599990000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:59.9990000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808599990000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:59.999Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:59.999Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808599999999');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_HalfMillisecond_0005000()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:00.0005000Z', Obs);
        Obs.Expect('ticks', 'ok:638093808000005000');
        Obs.Expect('tofiletime', 'ok:133182576000005000');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:00.0005000+00:00');
        Obs.Expect('millisecond', 'ok:0');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808000005000');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('al-ms-after-noon', 'ok:0');
        Obs.Expect('al-back-ticks', 'ok:638093808000000000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808000000000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808000005000');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_BelowHalfMillisecond_0004999()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:00.0004999Z', Obs);
        Obs.Expect('ticks', 'ok:638093808000004999');
        Obs.Expect('tofiletime', 'ok:133182576000004999');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:00.0004999+00:00');
        Obs.Expect('millisecond', 'ok:0');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808000004999');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('al-ms-after-noon', 'ok:0');
        Obs.Expect('al-back-ticks', 'ok:638093808000000000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808000000000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808000004999');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_HalfMillisecondOdd_0015000()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:00.0015000Z', Obs);
        Obs.Expect('ticks', 'ok:638093808000015000');
        Obs.Expect('tofiletime', 'ok:133182576000015000');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:00.0015000+00:00');
        Obs.Expect('millisecond', 'ok:1');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808000015000');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:00.001Z');
        Obs.Expect('al-ms-after-noon', 'ok:1');
        Obs.Expect('al-back-ticks', 'ok:638093808000010000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:00.0010000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808000010000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:00.001Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:00.001Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808000015000');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_HalfMillisecondEven_0025000()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:00.0025000Z', Obs);
        Obs.Expect('ticks', 'ok:638093808000025000');
        Obs.Expect('tofiletime', 'ok:133182576000025000');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:00.0025000+00:00');
        Obs.Expect('millisecond', 'ok:2');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808000025000');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:00.002Z');
        Obs.Expect('al-ms-after-noon', 'ok:2');
        Obs.Expect('al-back-ticks', 'ok:638093808000020000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:00.0020000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808000020000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:00.002Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:00.002Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808000025000');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_NoSuffix_1234567()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveMoment('2023-01-15T12:00:00.1234567', Obs);
        Obs.Expect('ticks', 'ok:638093808001234567');
        Obs.Expect('tofiletime', 'ok:133182576001234567');
        Obs.Expect('tostring-o', 'ok:2023-01-15T12:00:00.1234567');
        Obs.Expect('millisecond', 'ok:123');
        Obs.Expect('dotnet-copy-ticks', 'ok:638093808001234567');
        Obs.Expect('al-format9', 'ok:2023-01-15T12:00:00.123Z');
        Obs.Expect('al-ms-after-noon', 'ok:123');
        Obs.Expect('al-back-ticks', 'ok:638093808001230000');
        Obs.Expect('al-back-o', 'ok:2023-01-15T12:00:00.1230000Z');
        Obs.Expect('variant-back-ticks', 'ok:638093808001230000');
        Obs.Expect('variant-to-al-format9', 'ok:2023-01-15T12:00:00.123Z');
        Obs.Expect('plus-zero-duration-format9', 'ok:2023-01-15T12:00:00.123Z');
        Obs.Expect('addticks-1', 'ok:1');
        Obs.Expect('touniversal-ticks', 'ok:638093808001234567');
        Obs.Verify();
    end;

    [Test]
    procedure Ticks_ClockAndAlOrigins()
    var
        Obs: Codeunit "Probe Observer";
        Dn: DotNet LtDtDateTime;
        Dn2: DotNet LtDtDateTime;
        Al: DateTime;
        AnySubMs: Boolean;
        i: Integer;
    begin
        // DateTime.Now / UtcNow: at least one of 3 reads has ticks that are not whole milliseconds (one read alone is a whole
        // millisecond with a chance of 1 in 10000).
        AnySubMs := false;
        for i := 1 to 3 do begin
            Dn := Dn.Now;
            if Dn.Ticks mod 10000 <> 0 then
                AnySubMs := true;
        end;
        Obs.Observe('now_has_submillisecond_ticks', Format(AnySubMs));
        AnySubMs := false;
        for i := 1 to 3 do begin
            Dn := Dn.UtcNow;
            if Dn.Ticks mod 10000 <> 0 then
                AnySubMs := true;
        end;
        Obs.Observe('utcnow_has_submillisecond_ticks', Format(AnySubMs));
        Dn := Dn.Now;
        Al := Dn;
        Dn2 := Al;
        Obs.Observe('now_through_al_ticks_mod_10000', Format(Dn2.Ticks mod 10000));
        Obs.Observe('now_through_al_not_after_now', Format(Dn2.Ticks <= Dn.ToUniversalTime().Ticks));
        Obs.Observe('now_through_al_within_1ms', Format(Dn.ToUniversalTime().Ticks - Dn2.Ticks < 10000));
        Dn := CurrentDateTime();
        Obs.Observe('currentdatetime_ticks_mod_10000', Format(Dn.Ticks mod 10000));
        Dn := Utc('2023-01-15T12:00:00.123Z');
        Obs.Observe('al_123ms_ticks', Format(Dn.Ticks));
        Obs.Observe('al_123ms_o', Dn.ToString('o'));
        Obs.Expect('now_has_submillisecond_ticks', 'Yes');
        Obs.Expect('utcnow_has_submillisecond_ticks', 'Yes');
        Obs.Expect('now_through_al_ticks_mod_10000', '0');
        Obs.Expect('now_through_al_not_after_now', 'Yes');
        Obs.Expect('now_through_al_within_1ms', 'Yes');
        Obs.Expect('currentdatetime_ticks_mod_10000', '0');
        Obs.Expect('al_123ms_ticks', '638093808001230000');
        Obs.Expect('al_123ms_o', '2023-01-15T12:00:00.1230000Z');
        Obs.Verify();
    end;
}
