

codeunit 73591 "LT DOV Overflow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Add_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'add_max_max');
        Probe.Cell(Observer, 'add_max_1');
        Probe.Cell(Observer, 'add_max_half');
        Probe.Cell(Observer, 'sub_negmax_max');
        Probe.Cell(Observer, 'sub_negmax_1');
        Probe.Cell(Observer, 'neg_max');
        Observer.Expect('add_max_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('add_max_1', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('add_max_half', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('sub_negmax_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('sub_negmax_1', 'ok: big -79228162514264.3375 e15');
        Observer.Expect('neg_max', 'ok: big -79228162514264.3375 e15');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'neg_negmax');
        Probe.Cell(Observer, 'abs_negmax');
        Probe.Cell(Observer, 'field_add_max_max');
        Probe.Cell(Observer, 'field_sub_negmax_max');
        Probe.Cell(Observer, 'argument_add_max_max');
        Probe.Cell(Observer, 'plusassign_max_max');
        Observer.Expect('neg_negmax', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('abs_negmax', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('field_add_max_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('field_sub_negmax_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('argument_add_max_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('plusassign_max_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'minusassign_negmax_max');
        Probe.Cell(Observer, 'field_plusassign_max_max');
        Probe.Cell(Observer, 'field_minusassign_negmax_max');
        Observer.Expect('minusassign_negmax_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('field_plusassign_max_max', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('field_minusassign_negmax_max', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: -79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Multiply_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'mul_max_10');
        Probe.Cell(Observer, 'mul_max_2');
        Probe.Cell(Observer, 'mul_issue_100');
        Probe.Cell(Observer, 'mul_1e20_intmax');
        Probe.Cell(Observer, 'mul_4e19_2e9');
        Probe.Cell(Observer, 'mul_max_var10');
        Observer.Expect('mul_max_10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_max_2', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_issue_100', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_1e20_intmax', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_4e19_2e9', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_max_var10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Multiply_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'mul_max_var3');
        Probe.Cell(Observer, 'mul_max_dec10');
        Probe.Cell(Observer, 'mul_10_max');
        Probe.Cell(Observer, 'mul_negmax_10');
        Probe.Cell(Observer, 'mul_max_neg10');
        Probe.Cell(Observer, 'mul_negmax_neg10');
        Observer.Expect('mul_max_var3', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_max_dec10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_10_max', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_negmax_10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_max_neg10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_negmax_neg10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Multiply_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'mul_max_big10');
        Probe.Cell(Observer, 'mul_1e19_bigmax');
        Probe.Cell(Observer, 'field_mul_max_10');
        Probe.Cell(Observer, 'argument_mul_max_10');
        Observer.Expect('mul_max_big10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('mul_1e19_bigmax', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('field_mul_max_10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('argument_mul_max_10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Convert_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'evaluate_30digits');
        Probe.Cell(Observer, 'evaluate_neg30digits');
        Probe.Cell(Observer, 'evaluate_1e29');
        Probe.Cell(Observer, 'evaluate_max');
        Probe.Cell(Observer, 'bigmax_to_dec');
        Probe.Cell(Observer, 'bigmax_times_1e10');
        Observer.Expect('evaluate_30digits', 'E: The value "792281625142643375935439503350" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('evaluate_neg30digits', 'E: The value "-792281625142643375935439503350" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('evaluate_1e29', 'E: The value "1E29" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('evaluate_max', 'E: The value "79228162514264337593543950335" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('bigmax_to_dec', 'ok: big 9223.37203685477581 e15');
        Observer.Expect('bigmax_times_1e10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Convert_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'variant_text_30digits');
        Probe.Cell(Observer, 'json_30digits');
        Probe.Cell(Observer, 'round_max_1');
        Probe.Cell(Observer, 'round_max_10');
        Probe.Cell(Observer, 'round_max_001');
        Probe.Cell(Observer, 'round_below_max_1');
        Observer.Expect('variant_text_30digits', 'E: The expression Variant cannot be type-converted to a Decimal value. | TypeConversion:Overflow');
        Observer.Expect('json_30digits', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18. | Conversion');
        Observer.Expect('round_max_1', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('round_max_10', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('round_max_001', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('round_below_max_1', 'ok: big 79228162514264.3375 e15');
        Observer.Verify();
    end;

    [Test]
    procedure Convert_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.Cell(Observer, 'literal_29digits');
        Probe.Cell(Observer, 'literal_29digits_times_10');
        Probe.Cell(Observer, 'max_literal');
        Probe.Cell(Observer, 'format_max');
        Probe.Cell(Observer, 'format_1e15');
        Probe.Cell(Observer, 'format_below_1e15');
        Observer.Expect('literal_29digits', 'ok: big 7922816251426.43376 e15');
        Observer.Expect('literal_29digits_times_10', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('max_literal', 'ok: big 79228162514264.3375 e15');
        Observer.Expect('format_max', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('format_1e15', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('format_below_1e15', 'ok: 999999999999999.99');
        Observer.Verify();
    end;

    // What a target holds after the assignment raised.
    [Test]
    procedure TargetAfterError_Cells()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT DOV Probe";
    begin
        Probe.AfterCell(Observer, 'after_assign_mul');
        Probe.AfterCell(Observer, 'after_assign_add');
        Probe.AfterCell(Observer, 'after_mulassign');
        Probe.AfterCell(Observer, 'after_plusassign');
        Probe.AfterCell(Observer, 'after_field_mul');
        Observer.Expect('after_assign_mul', 'E: Value was either too large or too small for a Decimal. | AL:Overflow; after 1');
        Observer.Expect('after_assign_add', 'E: Value was either too large or too small for a Decimal. | AL:Overflow; after 1');
        Observer.Expect('after_mulassign', 'E: Value was either too large or too small for a Decimal. | AL:Overflow; after big 79228162514264.3375 e15');
        Observer.Expect('after_plusassign', 'E: Value was either too large or too small for a Decimal. | AL:Overflow; after big 79228162514264.3375 e15');
        Observer.Expect('after_field_mul', 'E: Value was either too large or too small for a Decimal. | AL:Overflow; after 1');
        Observer.Verify();
    end;
}

// Review cells (corpus pull request 1630): the overflow boundary, a record field's range check, and division.
codeunit 73592 "LT DOV Boundary Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCell(Cell: Text; var Result: Text)
    var
        Probe: Codeunit "LT DOV Probe";
        Row: Record "LT DOV Row";
        D: Decimal;
        R: Decimal;
    begin
        case Cell of
            'plus_49999999999':
                begin
                    D := 79228162514264337500000000000.0;
                    R := D + 49999999999.0;
                    Result := Probe.Show(R) + StrSubstNo(' equals D=%1', R = D);
                end;
            'plus_50000000000':
                begin
                    D := 79228162514264337500000000000.0;
                    R := D + 50000000000.0;
                    Result := Probe.Show(R) + StrSubstNo(' equals D=%1', R = D);
                end;
            'plus_93543950335':
                begin
                    D := 79228162514264337500000000000.0;
                    R := D + 93543950335.0;
                    Result := Probe.Show(R) + StrSubstNo(' equals D=%1', R = D);
                end;
            'literal_19_digits':
                begin
                    D := 79228162514264337560000000000.0;
                    Result := Probe.Show(D) + StrSubstNo(' equals 79228162514264337500000000000=%1', D = 79228162514264337500000000000.0);
                end;
            'negative_minus_50000000000':
                begin
                    D := -79228162514264337500000000000.0;
                    R := D - 50000000000.0;
                    Result := Probe.Show(R) + StrSubstNo(' equals D=%1', R = D);
                end;
            'field_assign_max':
                begin
                    Row.Amount := Probe.Max();
                    Result := Probe.Show(Row.Amount);
                end;
            'field_assign_1e15':
                begin
                    Row.Amount := 1000000000000000.0;
                    Result := Probe.Show(Row.Amount);
                end;
            'field_assign_below_1e15':
                begin
                    Row.Amount := 999999999999999.99;
                    Result := Probe.Show(Row.Amount);
                end;
            'max_div_half':
                begin
                    D := Probe.Max();
                    R := D / 0.5;
                    Result := Probe.Show(R);
                end;
            '1e28_div_001':
                begin
                    D := 10000000000000000000000000000.0;
                    R := D / 0.01;
                    Result := Probe.Show(R);
                end;
        end;
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Result: Text;
        T: Text;
    begin
        ClearLastError();
        if TryCell(Name, Result) then
            T := 'ok: ' + Result
        else
            T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        Observer.Observe(Name, T);
    end;

    [Test]
    procedure Boundary_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'plus_49999999999');
        Cell(Observer, 'plus_50000000000');
        Cell(Observer, 'plus_93543950335');
        Cell(Observer, 'literal_19_digits');
        Cell(Observer, 'negative_minus_50000000000');
        Observer.Expect('plus_49999999999', 'ok: big 79228162514264.3375 e15 equals D=Yes');
        Observer.Expect('plus_50000000000', 'ok: big 79228162514264.3375 e15 equals D=Yes');
        Observer.Expect('plus_93543950335', 'ok: big 79228162514264.3375 e15 equals D=Yes');
        Observer.Expect('literal_19_digits', 'ok: big 79228162514264.3375 e15 equals 79228162514264337500000000000=Yes');
        Observer.Expect('negative_minus_50000000000', 'ok: big -79228162514264.3375 e15 equals D=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRange_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'field_assign_max');
        Cell(Observer, 'field_assign_1e15');
        Cell(Observer, 'field_assign_below_1e15');
        Observer.Expect('field_assign_max', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('field_assign_1e15', 'E: The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('field_assign_below_1e15', 'ok: 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    procedure Division_Cells()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'max_div_half');
        Cell(Observer, '1e28_div_001');
        Observer.Expect('max_div_half', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Expect('1e28_div_001', 'E: Value was either too large or too small for a Decimal. | AL:Overflow');
        Observer.Verify();
    end;
}
