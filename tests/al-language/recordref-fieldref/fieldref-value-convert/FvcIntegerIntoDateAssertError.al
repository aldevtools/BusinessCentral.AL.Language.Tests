// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73490 "LT FVR Row" (FvcTemporalIntoNumberPlaces.al, field 5 DateF is the Date field); test
//   codeunit 73485
// Probe (AL Runner issue 9264, the issue's own shape): FR.Value(X) and FR.Value := X on the Date field, X an Integer of 0, 1 or 31, typed
//   or in a Variant, each wrapped in asserterror directly in the test method. FvcTemporalIntoNumberPlaces.al (codeunit 73493) and
//   FvcIntegerIntoDateRecordStates.al measure the same writes inside a TryFunction called from a helper procedure; this file measures them
//   with no procedure in between. Each cell runs in the test method's own frame, in this order: X set, ClearLastError, RR.Open on the
//   empty, non-temporary table, FR := RR.Field(5), then asserterror on the write. Nothing runs between RR.Field and the write. Each cell
//   uses its own RecordRef and FieldRef variables.
//   Readings per cell <x><value>_<call> (x: int for a typed Integer, var for a Variant; call: value for FR.Value(X), assign for
//   FR.Value := X): ObserveError (<cell>|text, <cell>|code) and <cell>_after, the field as Format(FR.Value, 0, 9) after the write.
//   Measured by this pull request's CI (run 47540417028: the observe round read every cell on 27.5, 28.5 and 29.0); the readings are
//   asserted verbatim.
//   Facts: every one of the 12 writes raises, on every version:
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month, and
//       year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion), n the value written (0, 1 or 31), typed or in a Variant, by Value(X) and Value := X.
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion).
//   The field stays blank after the failed write on every version. These are the same readings as the TryFunction cells of codeunit
//   73493.
// BC versions: 27, 28, 29 by CI
codeunit 73485 "LT FVR Date AsErr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
    end;

    // FR.Value(X) on the Date field, X a typed Integer of 0, 1 and 31.
    [Test]
    procedure TypedInteger_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Integer;
    begin
        Initialize();

        X := 0;
        ClearLastError();
        RR0.Open(Database::"LT FVR Row");
        FR0 := RR0.Field(5);
        asserterror FR0.Value(X);
        Observer.ObserveError('int0_value');
        Observer.Observe('int0_value_after', Format(FR0.Value, 0, 9));

        X := 1;
        ClearLastError();
        RR1.Open(Database::"LT FVR Row");
        FR1 := RR1.Field(5);
        asserterror FR1.Value(X);
        Observer.ObserveError('int1_value');
        Observer.Observe('int1_value_after', Format(FR1.Value, 0, 9));

        X := 31;
        ClearLastError();
        RR31.Open(Database::"LT FVR Row");
        FR31 := RR31.Field(5);
        asserterror FR31.Value(X);
        Observer.ObserveError('int31_value');
        Observer.Observe('int31_value_after', Format(FR31.Value, 0, 9));

#if BC28PLUS
        Observer.Expect('int0_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int0_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int0_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int0_value|code', 'Conversion');
#endif
        Observer.Expect('int0_value_after', '');
#if BC28PLUS
        Observer.Expect('int1_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int1_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int1_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int1_value|code', 'Conversion');
#endif
        Observer.Expect('int1_value_after', '');
#if BC28PLUS
        Observer.Expect('int31_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int31_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int31_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int31_value|code', 'Conversion');
#endif
        Observer.Expect('int31_value_after', '');
        Observer.Verify();
    end;

    // FR.Value := X on the Date field, X a typed Integer of 0, 1 and 31.
    [Test]
    procedure TypedInteger_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Integer;
    begin
        Initialize();

        X := 0;
        ClearLastError();
        RR0.Open(Database::"LT FVR Row");
        FR0 := RR0.Field(5);
        asserterror FR0.Value := X;
        Observer.ObserveError('int0_assign');
        Observer.Observe('int0_assign_after', Format(FR0.Value, 0, 9));

        X := 1;
        ClearLastError();
        RR1.Open(Database::"LT FVR Row");
        FR1 := RR1.Field(5);
        asserterror FR1.Value := X;
        Observer.ObserveError('int1_assign');
        Observer.Observe('int1_assign_after', Format(FR1.Value, 0, 9));

        X := 31;
        ClearLastError();
        RR31.Open(Database::"LT FVR Row");
        FR31 := RR31.Field(5);
        asserterror FR31.Value := X;
        Observer.ObserveError('int31_assign');
        Observer.Observe('int31_assign_after', Format(FR31.Value, 0, 9));

#if BC28PLUS
        Observer.Expect('int0_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int0_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int0_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int0_assign|code', 'Conversion');
#endif
        Observer.Expect('int0_assign_after', '');
#if BC28PLUS
        Observer.Expect('int1_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int1_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int1_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int1_assign|code', 'Conversion');
#endif
        Observer.Expect('int1_assign_after', '');
#if BC28PLUS
        Observer.Expect('int31_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int31_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int31_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int31_assign|code', 'Conversion');
#endif
        Observer.Expect('int31_assign_after', '');
        Observer.Verify();
    end;

    // FR.Value(X) on the Date field, X a Variant holding an Integer of 0, 1 and 31.
    [Test]
    procedure VariantInteger_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Variant;
    begin
        Initialize();

        X := 0;
        ClearLastError();
        RR0.Open(Database::"LT FVR Row");
        FR0 := RR0.Field(5);
        asserterror FR0.Value(X);
        Observer.ObserveError('var0_value');
        Observer.Observe('var0_value_after', Format(FR0.Value, 0, 9));

        X := 1;
        ClearLastError();
        RR1.Open(Database::"LT FVR Row");
        FR1 := RR1.Field(5);
        asserterror FR1.Value(X);
        Observer.ObserveError('var1_value');
        Observer.Observe('var1_value_after', Format(FR1.Value, 0, 9));

        X := 31;
        ClearLastError();
        RR31.Open(Database::"LT FVR Row");
        FR31 := RR31.Field(5);
        asserterror FR31.Value(X);
        Observer.ObserveError('var31_value');
        Observer.Observe('var31_value_after', Format(FR31.Value, 0, 9));

#if BC28PLUS
        Observer.Expect('var0_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('var0_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('var0_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('var0_value|code', 'Conversion');
#endif
        Observer.Expect('var0_value_after', '');
#if BC28PLUS
        Observer.Expect('var1_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('var1_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('var1_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('var1_value|code', 'Conversion');
#endif
        Observer.Expect('var1_value_after', '');
#if BC28PLUS
        Observer.Expect('var31_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('var31_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('var31_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('var31_value|code', 'Conversion');
#endif
        Observer.Expect('var31_value_after', '');
        Observer.Verify();
    end;

    // FR.Value := X on the Date field, X a Variant holding an Integer of 0, 1 and 31.
    [Test]
    procedure VariantInteger_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Variant;
    begin
        Initialize();

        X := 0;
        ClearLastError();
        RR0.Open(Database::"LT FVR Row");
        FR0 := RR0.Field(5);
        asserterror FR0.Value := X;
        Observer.ObserveError('var0_assign');
        Observer.Observe('var0_assign_after', Format(FR0.Value, 0, 9));

        X := 1;
        ClearLastError();
        RR1.Open(Database::"LT FVR Row");
        FR1 := RR1.Field(5);
        asserterror FR1.Value := X;
        Observer.ObserveError('var1_assign');
        Observer.Observe('var1_assign_after', Format(FR1.Value, 0, 9));

        X := 31;
        ClearLastError();
        RR31.Open(Database::"LT FVR Row");
        FR31 := RR31.Field(5);
        asserterror FR31.Value := X;
        Observer.ObserveError('var31_assign');
        Observer.Observe('var31_assign_after', Format(FR31.Value, 0, 9));

#if BC28PLUS
        Observer.Expect('var0_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('var0_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('var0_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('var0_assign|code', 'Conversion');
#endif
        Observer.Expect('var0_assign_after', '');
#if BC28PLUS
        Observer.Expect('var1_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('var1_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('var1_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('var1_assign|code', 'Conversion');
#endif
        Observer.Expect('var1_assign_after', '');
#if BC28PLUS
        Observer.Expect('var31_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('var31_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47540417028 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('var31_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('var31_assign|code', 'Conversion');
#endif
        Observer.Expect('var31_assign_after', '');
        Observer.Verify();
    end;
}
