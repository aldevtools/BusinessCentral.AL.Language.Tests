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
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages); the assertions follow.
// BC versions: 27, 28, 29 by CI
codeunit 73485 "LT FVR Date AsErr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // FR.Value(X) on the Date field, X a typed Integer of 0, 1 and 31.
    [Test]
    procedure TypedInteger_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();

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

        Observer.Finish();
    end;

    // FR.Value := X on the Date field, X a typed Integer of 0, 1 and 31.
    [Test]
    procedure TypedInteger_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();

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

        Observer.Finish();
    end;

    // FR.Value(X) on the Date field, X a Variant holding an Integer of 0, 1 and 31.
    [Test]
    procedure VariantInteger_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Variant;
    begin
        Row.DeleteAll();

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

        Observer.Finish();
    end;

    // FR.Value := X on the Date field, X a Variant holding an Integer of 0, 1 and 31.
    [Test]
    procedure VariantInteger_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR0: RecordRef;
        RR1: RecordRef;
        RR31: RecordRef;
        FR0: FieldRef;
        FR1: FieldRef;
        FR31: FieldRef;
        X: Variant;
    begin
        Row.DeleteAll();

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

        Observer.Finish();
    end;
}
