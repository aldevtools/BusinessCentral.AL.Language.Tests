// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-decimalplaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maxvalue-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); helper codeunit 73590 ("LT DOV Probe", its Show) of DecimalOverflowCells.al; own tables
//   73117 and 73118, test codeunit 73119
// local object: table 73117 holds Decimal fields with DecimalPlaces (0:2, 2:5), MaxValue = 100 and MinValue = -100, the properties
//   under test.
// local object: table 73118 is TableType = Temporary, the property under test.
// Probe (the Decimal field shapes AL Runner pull request 9471 named for later; for AL Runner pull request 9564, the var-argument
//   range check): each shape through Rec.Field := V (form assign) and through a var argument, SetTo(var D: Decimal; V: Decimal)
//   called as SetTo(Rec.Field, V) (form var); the MaxValue and MinValue shapes also through Rec.Validate(Field, V) (form validate),
//   to show which check fires first:
//   - DecimalPlaces: 0:2 with 1.23456 and 1.005, 2:5 with 1.1234567: the field's value after, and after Insert and Get;
//   - MaxValue = 100 with 500 (past MaxValue, inside +-999,999,999,999,999.99) and 1E16 (past both); MinValue = -100 with -500 and
//     -1E16;
//   - a BigInteger into a Decimal field: 123456789012 (in range), 1000000000000000 (1E15, past the range) and 9223372036854775807;
//   - a TableType = Temporary table's Decimal field with 1E16 and -1E16;
//   - review cells (the tests after TemporaryTable_Cells): the DecimalPlaces fields with 1E16 and -1E16 through assign and var, and
//     Validate on the in-range DecimalPlaces values.
//   The var cells of MaxValue (max100_500_var, max100_1e16_var) overlap the var cells on the field "Max Amount" (MaxValue = 100) of
//   DecimalOverflowMore.al (prop_max_500, prop_max_1e16); they are kept here beside the assign and Validate forms.
//   Each cell presets the field to 1, runs in a TryFunction and records "ok: <field>" or "E: <GetLastErrorText> |
//   <GetLastErrorCode>; after <field>" (the DecimalPlaces cells add "; stored <field after Insert and Get>"). A value outside the
//   range Format accepts is shown as 'big <value / 10^15> e15' (Show of DecimalOverflowCells.al).
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). The first five tests: CI on 27.5 gave the same readings, both
//   27.5 legs alike, so they hold on every version with no version guard. The review cells are asserted for BC 28 and later; on BC
//   27.5 they are an observe round.
// BC versions: 27, 28, 29 by CI
table 73117 "DEC FieldShapes Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dp02; Decimal) { DecimalPlaces = 0 : 2; }
        field(3; Dp25; Decimal) { DecimalPlaces = 2 : 5; }
        field(4; Max100; Decimal) { MaxValue = 100; }
        field(5; MinM100; Decimal) { MinValue = -100; }
        field(6; Amount; Decimal) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 73118 "DEC FieldShapes Temp Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 73119 "DEC FieldShapes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Dov: Codeunit "LT DOV Probe";

    local procedure SetTo(var D: Decimal; V: Decimal)
    begin
        D := V;
    end;

    [TryFunction]
    local procedure TryCell(Cell: Text; var Row: Record "DEC FieldShapes Row"; var TT: Record "DEC FieldShapes Temp Row")
    var
        B: BigInteger;
    begin
        case Cell of
            'dp02_1_23456_assign':
                Row.Dp02 := 1.23456;
            'dp02_1_23456_var':
                SetTo(Row.Dp02, 1.23456);
            'dp02_1_005_assign':
                Row.Dp02 := 1.005;
            'dp02_1_005_var':
                SetTo(Row.Dp02, 1.005);
            'dp25_1_1234567_assign':
                Row.Dp25 := 1.1234567;
            'dp25_1_1234567_var':
                SetTo(Row.Dp25, 1.1234567);
            'dp02_1e16_assign':
                Row.Dp02 := 10000000000000000.0;
            'dp02_1e16_var':
                SetTo(Row.Dp02, 10000000000000000.0);
            'dp02_m1e16_assign':
                Row.Dp02 := -10000000000000000.0;
            'dp02_m1e16_var':
                SetTo(Row.Dp02, -10000000000000000.0);
            'dp25_1e16_assign':
                Row.Dp25 := 10000000000000000.0;
            'dp25_1e16_var':
                SetTo(Row.Dp25, 10000000000000000.0);
            'dp25_m1e16_assign':
                Row.Dp25 := -10000000000000000.0;
            'dp25_m1e16_var':
                SetTo(Row.Dp25, -10000000000000000.0);
            'dp02_1_23456_validate':
                Row.Validate(Dp02, 1.23456);
            'dp25_1_1234567_validate':
                Row.Validate(Dp25, 1.1234567);
            'max100_500_assign':
                Row.Max100 := 500;
            'max100_500_var':
                SetTo(Row.Max100, 500);
            'max100_500_validate':
                Row.Validate(Max100, 500);
            'max100_1e16_assign':
                Row.Max100 := 10000000000000000.0;
            'max100_1e16_var':
                SetTo(Row.Max100, 10000000000000000.0);
            'max100_1e16_validate':
                Row.Validate(Max100, 10000000000000000.0);
            'minm100_m500_assign':
                Row.MinM100 := -500;
            'minm100_m500_var':
                SetTo(Row.MinM100, -500);
            'minm100_m500_validate':
                Row.Validate(MinM100, -500);
            'minm100_m1e16_assign':
                Row.MinM100 := -10000000000000000.0;
            'minm100_m1e16_var':
                SetTo(Row.MinM100, -10000000000000000.0);
            'minm100_m1e16_validate':
                Row.Validate(MinM100, -10000000000000000.0);
            'big_123456789012_assign':
                begin
                    B := 123456789012L;
                    Row.Amount := B;
                end;
            'big_123456789012_var':
                begin
                    B := 123456789012L;
                    SetTo(Row.Amount, B);
                end;
            'big_1e15_assign':
                begin
                    B := 1000000000000000L;
                    Row.Amount := B;
                end;
            'big_1e15_var':
                begin
                    B := 1000000000000000L;
                    SetTo(Row.Amount, B);
                end;
            'big_max_assign':
                begin
                    B := 9223372036854775807L;
                    Row.Amount := B;
                end;
            'big_max_var':
                begin
                    B := 9223372036854775807L;
                    SetTo(Row.Amount, B);
                end;
            'temptable_1e16_assign':
                TT.Amount := 10000000000000000.0;
            'temptable_1e16_var':
                SetTo(TT.Amount, 10000000000000000.0);
            'temptable_m1e16_assign':
                TT.Amount := -10000000000000000.0;
            'temptable_m1e16_var':
                SetTo(TT.Amount, -10000000000000000.0);
        end;
    end;

    local procedure Target(Cell: Text; var Row: Record "DEC FieldShapes Row"; var TT: Record "DEC FieldShapes Temp Row"): Decimal
    begin
        case true of
            Cell.StartsWith('dp02'):
                exit(Row.Dp02);
            Cell.StartsWith('dp25'):
                exit(Row.Dp25);
            Cell.StartsWith('max100'):
                exit(Row.Max100);
            Cell.StartsWith('minm100'):
                exit(Row.MinM100);
            Cell.StartsWith('temptable'):
                exit(TT.Amount);
        end;
        exit(Row.Amount);
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Row: Record "DEC FieldShapes Row";
        Stored: Record "DEC FieldShapes Row";
        TT: Record "DEC FieldShapes Temp Row";
        Ok: Boolean;
        T: Text;
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Dp02 := 1;
        Row.Dp25 := 1;
        Row.Max100 := 1;
        Row.MinM100 := 1;
        Row.Amount := 1;
        TT.Init();
        TT.Id := 1;
        TT.Amount := 1;
        ClearLastError();
        Ok := TryCell(Name, Row, TT);
        T := Dov.Show(Target(Name, Row, TT));
        if Ok then
            T := 'ok: ' + T
        else
            T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + '; after ' + T;
        ClearLastError();
        if Ok and Name.StartsWith('dp') then begin
            Row.Insert();
            Stored.Get(1);
            T += '; stored ' + Dov.Show(Target(Name, Stored, TT));
        end;
        Observer.Observe(Name, T);
    end;

    [Test]
    procedure DecimalPlaces_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'dp02_1_23456_assign');
        Cell(Observer, 'dp02_1_23456_var');
        Cell(Observer, 'dp02_1_005_assign');
        Cell(Observer, 'dp02_1_005_var');
        Cell(Observer, 'dp25_1_1234567_assign');
        Cell(Observer, 'dp25_1_1234567_var');
        Observer.Expect('dp02_1_23456_assign', 'ok: 1.23456; stored 1.23456');
        Observer.Expect('dp02_1_23456_var', 'ok: 1.23456; stored 1.23456');
        Observer.Expect('dp02_1_005_assign', 'ok: 1.005; stored 1.005');
        Observer.Expect('dp02_1_005_var', 'ok: 1.005; stored 1.005');
        Observer.Expect('dp25_1_1234567_assign', 'ok: 1.1234567; stored 1.1234567');
        Observer.Expect('dp25_1_1234567_var', 'ok: 1.1234567; stored 1.1234567');
        Observer.Verify();
    end;

    [Test]
    procedure MaxValue_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'max100_500_assign');
        Cell(Observer, 'max100_500_var');
        Cell(Observer, 'max100_500_validate');
        Cell(Observer, 'max100_1e16_assign');
        Cell(Observer, 'max100_1e16_var');
        Cell(Observer, 'max100_1e16_validate');
        Observer.Expect('max100_500_assign', 'ok: 500');
        Observer.Expect('max100_500_var', 'ok: 500');
        Observer.Expect('max100_500_validate', 'ok: 500');
        Observer.Expect('max100_1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('max100_1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('max100_1e16_validate', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Verify();
    end;

    [Test]
    procedure MinValue_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'minm100_m500_assign');
        Cell(Observer, 'minm100_m500_var');
        Cell(Observer, 'minm100_m500_validate');
        Cell(Observer, 'minm100_m1e16_assign');
        Cell(Observer, 'minm100_m1e16_var');
        Cell(Observer, 'minm100_m1e16_validate');
        Observer.Expect('minm100_m500_assign', 'ok: -500');
        Observer.Expect('minm100_m500_var', 'ok: -500');
        Observer.Expect('minm100_m500_validate', 'ok: -500');
        Observer.Expect('minm100_m1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('minm100_m1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('minm100_m1e16_validate', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'big_123456789012_assign');
        Cell(Observer, 'big_123456789012_var');
        Cell(Observer, 'big_1e15_assign');
        Cell(Observer, 'big_1e15_var');
        Cell(Observer, 'big_max_assign');
        Cell(Observer, 'big_max_var');
        Observer.Expect('big_123456789012_assign', 'ok: 123456789012');
        Observer.Expect('big_123456789012_var', 'ok: 123456789012');
        Observer.Expect('big_1e15_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('big_1e15_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('big_max_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 9,223,372,036,854,775,810. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('big_max_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 9,223,372,036,854,775,810. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryTable_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'temptable_1e16_assign');
        Cell(Observer, 'temptable_1e16_var');
        Cell(Observer, 'temptable_m1e16_assign');
        Cell(Observer, 'temptable_m1e16_var');
        Observer.Expect('temptable_1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('temptable_1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('temptable_m1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('temptable_m1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Verify();
    end;

    // Review of corpus pull request 1690: the DecimalPlaces fields past the range, and Validate on in-range DecimalPlaces values.
    [Test]
    procedure DecimalPlaces_PastRange_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'dp02_1e16_assign');
        Cell(Observer, 'dp02_1e16_var');
        Cell(Observer, 'dp02_m1e16_assign');
        Cell(Observer, 'dp02_m1e16_var');
#if BC28PLUS
        Observer.Expect('dp02_1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('dp02_1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('dp02_m1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('dp02_m1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure DecimalPlaces25_PastRange_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'dp25_1e16_assign');
        Cell(Observer, 'dp25_1e16_var');
        Cell(Observer, 'dp25_m1e16_assign');
        Cell(Observer, 'dp25_m1e16_var');
#if BC28PLUS
        Observer.Expect('dp25_1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('dp25_1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('dp25_m1e16_assign', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Expect('dp25_m1e16_var', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange; after 1');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure DecimalPlaces_Validate_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'dp02_1_23456_validate');
        Cell(Observer, 'dp25_1_1234567_validate');
#if BC28PLUS
        Observer.Expect('dp02_1_23456_validate', 'ok: 1.23456; stored 1.23456');
        Observer.Expect('dp25_1_1234567_validate', 'ok: 1.1234567; stored 1.1234567');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
