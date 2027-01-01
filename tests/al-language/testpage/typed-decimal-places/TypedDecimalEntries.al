// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), the objects of TypedDecimalObjects.al
// Probe: which text entries in a decimal control of a test page are refused, rounded or evaluated.
// Result: asserted. A Text argument is typed text: a plain number with more places than the control takes is refused, a
//   signed number or a calculation is evaluated and rounded, an exponent is refused. A Text held in a Variant is read
//   into the type of the control and rounded. A Decimal is rounded before MinValue and MaxValue are checked.
// Not measured: typed text with trailing blanks and more places than the control takes; a sign together with a leading
//   blank.
// Values observed on 28.5.

codeunit 63211 "TP Typed Decimal Entries"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it

    [Test]
    procedure Text_TrailingZeros_1()
    begin
        Typed('T02', '1.230');
        Typed('T02', '1.2300');
        Typed('T02', '1.000');
        Typed('T02', '0.000');
        Typed('T02', '1.23000000000');
        Observer.Expect('T02 1.230', '1.23 / 1.23');
        Observer.Expect('T02 1.2300', '1.23 / 1.23');
        Observer.Expect('T02 1.000', '1 / 1');
        Observer.Expect('T02 0.000', '0 / 0');
        Observer.Expect('T02 1.23000000000', '1.23 / 1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Text_TrailingZeros_2()
    begin
        Typed('T33', '1.2300');
        Typed('T33', '1.23450');
        Typed('T00', '1.0');
        Typed('T00', '1.');
        Typed('T00', '1.5');
        Observer.Expect('T33 1.2300', '1.230 / 1.230');
        Observer.Expect('T33 1.23450|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23450'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T33 1.23450|code', 'TestValidation');
        Observer.Expect('T33 1.23450', '0.000 / 0.000');
        Observer.Expect('T00 1.0', '1 / 1');
        Observer.Expect('T00 1.', '1 / 1');
        Observer.Expect('T00 1.5|text', 'Validation error for Field: T00,  Message = ''Your entry of ''1.5'' is not an acceptable value for ''T00''. The field can have a maximum of 0 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T00 1.5|code', 'TestValidation');
        Observer.Expect('T00 1.5', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Negative_1()
    begin
        Typed('T02', '-1.23');
        Typed('T02', '-1.234');
        Typed('T02', '-1.2300');
        Typed('T02', '1.234-');
        Typed('T02', '(1.234)');
        Observer.Expect('T02 -1.23', '-1.23 / -1.23');
        Observer.Expect('T02 -1.234', '-1.23 / -1.23');
        Observer.Expect('T02 -1.2300', '-1.23 / -1.23');
        Observer.Expect('T02 1.234-', '-1.23 / -1.23');
        Observer.Expect('T02 (1.234)', '1.23 / 1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Negative_2()
    begin
        Typed('T02', '+1.234');
        Typed('T02', '- 1.234');
        Observer.Expect('T02 +1.234', '1.23 / 1.23');
        Observer.Expect('T02 - 1.234|text', 'Validation error for Field: T02,  Message = ''Your entry of ''- 1.234'' is not an acceptable value for ''T02''. ''- 1.234'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 - 1.234|code', 'TestValidation');
        Observer.Expect('T02 - 1.234', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_ThousandsSeparator_1()
    begin
        Typed('T02', '1,234');
        Typed('T02', '1,234.5');
        Typed('T02', '1,234.567');
        Typed('T02', '12,34.5');
        Typed('T02', '1234567.891');
        Observer.Expect('T02 1,234', '1,234 / 1234');
        Observer.Expect('T02 1,234.5', '1,234.5 / 1234.5');
        Observer.Expect('T02 1,234.567|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1,234.567'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1,234.567|code', 'TestValidation');
        Observer.Expect('T02 1,234.567', '0 / 0');
        Observer.Expect('T02 12,34.5', '1,234.5 / 1234.5');
        Observer.Expect('T02 1234567.891|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1234567.891'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1234567.891|code', 'TestValidation');
        Observer.Expect('T02 1234567.891', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_ThousandsSeparator_2()
    begin
        Typed('T02', '-1,234.567');
        Typed('T00', '1,234');
        Typed('T00', '1,234.5');
        Observer.Expect('T02 -1,234.567', '-1,234.57 / -1234.57');
        Observer.Expect('T00 1,234', '1,234 / 1234');
        Observer.Expect('T00 1,234.5|text', 'Validation error for Field: T00,  Message = ''Your entry of ''1,234.5'' is not an acceptable value for ''T00''. The field can have a maximum of 0 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T00 1,234.5|code', 'TestValidation');
        Observer.Expect('T00 1,234.5', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Exponent_1()
    begin
        Typed('T02', '1E3');
        Typed('T02', '1.5E1');
        Typed('T02', '1.234E2');
        Typed('T02', '1.2345E2');
        Typed('T02', '1E-2');
        Observer.Expect('T02 1E3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1E3'' is not an acceptable value for ''T02''. ''1E3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1E3|code', 'TestValidation');
        Observer.Expect('T02 1E3', '0 / 0');
        Observer.Expect('T02 1.5E1|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.5E1'' is not an acceptable value for ''T02''. ''1.5E1'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.5E1|code', 'TestValidation');
        Observer.Expect('T02 1.5E1', '0 / 0');
        Observer.Expect('T02 1.234E2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234E2'' is not an acceptable value for ''T02''. ''1.234E2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234E2|code', 'TestValidation');
        Observer.Expect('T02 1.234E2', '0 / 0');
        Observer.Expect('T02 1.2345E2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.2345E2'' is not an acceptable value for ''T02''. ''1.2345E2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.2345E2|code', 'TestValidation');
        Observer.Expect('T02 1.2345E2', '0 / 0');
        Observer.Expect('T02 1E-2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1E-2'' is not an acceptable value for ''T02''. ''1E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1E-2|code', 'TestValidation');
        Observer.Expect('T02 1E-2', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Exponent_2()
    begin
        Typed('T02', '1E-3');
        Typed('T02', '1e3');
        Observer.Expect('T02 1E-3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1E-3'' is not an acceptable value for ''T02''. ''1E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1E-3|code', 'TestValidation');
        Observer.Expect('T02 1E-3', '0 / 0');
        Observer.Expect('T02 1e3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1e3'' is not an acceptable value for ''T02''. ''1e3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1e3|code', 'TestValidation');
        Observer.Expect('T02 1e3', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LeadingZeroAndBlanks_1()
    begin
        Typed('T02', '.12');
        Typed('T02', '.123');
        Typed('T02', ' 1.234');
        Typed('T02', ' 1.23 ');
        Typed('T02', '0.005');
        Observer.Expect('T02 .12', '0.12 / 0.12');
        Observer.Expect('T02 .123|text', 'Validation error for Field: T02,  Message = ''Your entry of ''.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 .123|code', 'TestValidation');
        Observer.Expect('T02 .123', '0 / 0');
        Observer.Expect('T02  1.234|text', 'Validation error for Field: T02,  Message = ''Your entry of '' 1.234'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02  1.234|code', 'TestValidation');
        Observer.Expect('T02  1.234', '0 / 0');
        Observer.Expect('T02  1.23 ', '1.23 / 1.23');
        Observer.Expect('T02 0.005|text', 'Validation error for Field: T02,  Message = ''Your entry of ''0.005'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 0.005|code', 'TestValidation');
        Observer.Expect('T02 0.005', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LeadingZeroAndBlanks_2()
    begin
        Typed('T02', '0.0049');
        Typed('T02', '00.123');
        Typed('T02', '');
        Observer.Expect('T02 0.0049|text', 'Validation error for Field: T02,  Message = ''Your entry of ''0.0049'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 0.0049|code', 'TestValidation');
        Observer.Expect('T02 0.0049', '0 / 0');
        Observer.Expect('T02 00.123|text', 'Validation error for Field: T02,  Message = ''Your entry of ''00.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 00.123|code', 'TestValidation');
        Observer.Expect('T02 00.123', '0 / 0');
        Observer.Expect('T02 ', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Calculation_1()
    begin
        Typed('T02', '1/3');
        Typed('T02', '1/4');
        Typed('T02', '1/8');
        Typed('T02', '1.111+1');
        Typed('T02', '1.11+1.11');
        Observer.Expect('T02 1/3', '0.33 / 0.33');
        Observer.Expect('T02 1/4', '0.25 / 0.25');
        Observer.Expect('T02 1/8', '0.13 / 0.13');
        Observer.Expect('T02 1.111+1', '2.11 / 2.11');
        Observer.Expect('T02 1.11+1.11', '2.22 / 2.22');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Calculation_2()
    begin
        Typed('T02', '0.5*0.5');
        Typed('T02', '0.125*2');
        Typed('T02', '1.234*0');
        Typed('T02', '(1+2)*1.5');
        Typed('T02', '=1.5');
        Observer.Expect('T02 0.5*0.5', '0.25 / 0.25');
        Observer.Expect('T02 0.125*2', '0.25 / 0.25');
        Observer.Expect('T02 1.234*0', '0 / 0');
        Observer.Expect('T02 (1+2)*1.5', '4.5 / 4.5');
        Observer.Expect('T02 =1.5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''=1.5'' is not an acceptable value for ''T02''. ''=1.5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 =1.5|code', 'TestValidation');
        Observer.Expect('T02 =1.5', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LongEntry_1()
    begin
        Typed('T02', '1.23456789012345678');
        Typed('T02', '1.234567890123456789');
        Typed('T02', '1.23456789012345678901234');
        Typed('T02', '1.2345678901234567890123456789');
        Typed('T02', '123456789012345.123');
        Observer.Expect('T02 1.23456789012345678|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456789012345678'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.23456789012345678|code', 'TestValidation');
        Observer.Expect('T02 1.23456789012345678', '0 / 0');
        Observer.Expect('T02 1.234567890123456789|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234567...23456789'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234567890123456789|code', 'TestValidation');
        Observer.Expect('T02 1.234567890123456789', '0 / 0');
        Observer.Expect('T02 1.23456789012345678901234|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234567...78901234'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.23456789012345678901234|code', 'TestValidation');
        Observer.Expect('T02 1.23456789012345678901234', '0 / 0');
        Observer.Expect('T02 1.2345678901234567890123456789|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234567...23456789'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.2345678901234567890123456789|code', 'TestValidation');
        Observer.Expect('T02 1.2345678901234567890123456789', '0 / 0');
        Observer.Expect('T02 123456789012345.123|text', 'Validation error for Field: T02,  Message = ''Your entry of ''123456789012345.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 123456789012345.123|code', 'TestValidation');
        Observer.Expect('T02 123456789012345.123', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LongEntry_2()
    begin
        Typed('T018', '1.1234567890123456789');
        Typed('T018', '1.123456789012345678');
        Observer.Expect('T018 1.1234567890123456789', '1.12345678901234567 / 1.12345678901234567');
        Observer.Expect('T018 1.123456789012345678', '1.12345678901234567 / 1.12345678901234567');
        Observer.Verify();
    end;

    [Test]
    procedure Text_NotANumber()
    begin
        Typed('T02', '1.234abc');
        Typed('T02', '1.2.3');
        Typed('T02', '1.234%');
        Typed('T02', '1.234.567');
        Observer.Expect('T02 1.234abc|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234abc'' is not an acceptable value for ''T02''. ''1.234abc'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234abc|code', 'TestValidation');
        Observer.Expect('T02 1.234abc', '0 / 0');
        Observer.Expect('T02 1.2.3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.2.3'' is not an acceptable value for ''T02''. ''1.2.3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.2.3|code', 'TestValidation');
        Observer.Expect('T02 1.2.3', '0 / 0');
        Observer.Expect('T02 1.234%|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234%'' is not an acceptable value for ''T02''. ''1.234%'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234%|code', 'TestValidation');
        Observer.Expect('T02 1.234%', '0 / 0');
        Observer.Expect('T02 1.234.567|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234.567'' is not an acceptable value for ''T02''. ''1.234.567'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234.567|code', 'TestValidation');
        Observer.Expect('T02 1.234.567', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_NoSourceProperty_1()
    begin
        Typed('VNone', '1.23');
        Typed('VNone', '1.230');
        Typed('VNone', '-1.234');
        Typed('VNone', '1,234.567');
        Typed('V03', '1.234');
        Observer.Expect('VNone 1.23', '1.23 / ');
        Observer.Expect('VNone 1.230', '1.23 / ');
        Observer.Expect('VNone -1.234', '-1.23 / ');
        Observer.Expect('VNone 1,234.567|text', 'Validation error for Field: VNone,  Message = ''Your entry of ''1,234.567'' is not an acceptable value for ''VNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VNone 1,234.567|code', 'TestValidation');
        Observer.Expect('VNone 1,234.567', '0.00 / ');
        Observer.Expect('V03 1.234', '1.234 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_NoSourceProperty_2()
    begin
        Typed('V03', '1.2340');
        Typed('V03', '-1.2345');
        Observer.Expect('V03 1.2340', '1.234 / ');
        Observer.Expect('V03 -1.2345', '-1.235 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_CaptionInMessage()
    begin
        Typed('NamedCtl', '1.234');
        Observer.Expect('NamedCtl 1.234|text', 'Validation error for Field: NamedCtl,  Message = ''Your entry of ''1.234'' is not an acceptable value for ''Unit Price''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('NamedCtl 1.234|code', 'TestValidation');
        Observer.Expect('NamedCtl 1.234', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_OtherTypes_1()
    begin
        Typed('WholeCtl', '1.5');
        Typed('WholeCtl', '7');
        Typed('BigCtl', '1.5');
        Typed('DurCtl', '1.2345 hours');
        Typed('DatCtl', '1.234');
        Observer.Expect('WholeCtl 1.5|text', 'Validation error for Field: WholeCtl,  Message = ''Your entry of ''1.5'' is not an acceptable value for ''Whole''. The value "1.5" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('WholeCtl 1.5|code', 'TestValidation');
        Observer.Expect('WholeCtl 1.5', '0 / 0');
        Observer.Expect('WholeCtl 7', '7 / 7');
        Observer.Expect('BigCtl 1.5|text', 'Validation error for Field: BigCtl,  Message = ''Your entry of ''1.5'' is not an acceptable value for ''Big''. The value "1.5" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('BigCtl 1.5|code', 'TestValidation');
        Observer.Expect('BigCtl 1.5', '0 / 0');
        Observer.Expect('DurCtl 1.2345 hours', '1 hour 14 minutes 4 seconds 200 milliseconds / P0DT1H14M4.2S');
        Observer.Expect('DatCtl 1.234', '1/23/2004 / 2004-01-23');
        Observer.Verify();
    end;

    [Test]
    procedure Text_OtherTypes_2()
    begin
        Typed('TxtCtl', '1.23456');
        Observer.Expect('TxtCtl 1.23456', '1.23456 / 1.23456');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Bounds_1()
    begin
        Typed('BoundedCtl', '99.123');
        Typed('BoundedCtl', '0.123');
        Typed('BoundedCtl', '99');
        Typed('BoundedCtl', '5.123');
        Typed('VBound', '99.123');
        Observer.Expect('BoundedCtl 99.123|text', 'Validation error for Field: BoundedCtl,  Message = ''Your entry of ''99.123'' is not an acceptable value for ''Bounded''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 99.123|code', 'TestValidation');
        Observer.Expect('BoundedCtl 99.123', '0 / 0');
        Observer.Expect('BoundedCtl 0.123|text', 'Validation error for Field: BoundedCtl,  Message = ''Your entry of ''0.123'' is not an acceptable value for ''Bounded''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 0.123|code', 'TestValidation');
        Observer.Expect('BoundedCtl 0.123', '0 / 0');
        Observer.Expect('BoundedCtl 99|text', 'Validation error for Field: BoundedCtl,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 99|code', 'TestValidation');
        Observer.Expect('BoundedCtl 99', '0 / 0');
        Observer.Expect('BoundedCtl 5.123|text', 'Validation error for Field: BoundedCtl,  Message = ''Your entry of ''5.123'' is not an acceptable value for ''Bounded''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 5.123|code', 'TestValidation');
        Observer.Expect('BoundedCtl 5.123', '0 / 0');
        Observer.Expect('VBound 99.123|text', 'Validation error for Field: VBound,  Message = ''Your entry of ''99.123'' is not an acceptable value for ''VBound''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VBound 99.123|code', 'TestValidation');
        Observer.Expect('VBound 99.123', '0.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Bounds_2()
    begin
        Typed('VBound', '0.123');
        Typed('VBound', '99');
        Typed('VBound', '5.123');
        Observer.Expect('VBound 0.123|text', 'Validation error for Field: VBound,  Message = ''Your entry of ''0.123'' is not an acceptable value for ''VBound''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VBound 0.123|code', 'TestValidation');
        Observer.Expect('VBound 0.123', '0.00 / ');
        Observer.Expect('VBound 99|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.''');
        Observer.Expect('VBound 99|code', 'TestValidation');
        Observer.Expect('VBound 99', '0.00 / ');
        Observer.Expect('VBound 5.123|text', 'Validation error for Field: VBound,  Message = ''Your entry of ''5.123'' is not an acceptable value for ''VBound''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VBound 5.123|code', 'TestValidation');
        Observer.Expect('VBound 5.123', '0.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_NotEditable()
    begin
        Typed('Locked', '1.234');
        Typed('Locked', '1.23');
        Typed('VSum', '1.2345');
        Typed('VSum', '1.23');
        Typed('VProc', '1.2345');
        Observer.Expect('Locked 1.234|text', 'Validation error for Field: Locked,  Message = ''Your entry of ''1.234'' is not an acceptable value for ''T05''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Locked 1.234|code', 'TestValidation');
        Observer.Expect('Locked 1.234', '0 / 0');
        Observer.Expect('Locked 1.23', '1.23 / 1.23');
        Observer.Expect('VSum 1.2345|text', 'Validation error for Field: VSum,  Message = ''Your entry of ''1.2345'' is not an acceptable value for ''VSum''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VSum 1.2345|code', 'TestValidation');
        Observer.Expect('VSum 1.2345', '0.00 / ');
        Observer.Expect('VSum 1.23', '0.00 / ');
        Observer.Expect('VProc 1.2345|text', 'Validation error for Field: VProc,  Message = ''Your entry of ''1.2345'' is not an acceptable value for ''VProc''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VProc 1.2345|code', 'TestValidation');
        Observer.Expect('VProc 1.2345', '0.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_TrailingZeros()
    begin
        InVariant('T02', '1.2300', '1.2300');
        InVariant('T02', '1.000', '1.000');
        InVariant('T33', '1.23450', '1.23450');
        InVariant('T00', '1.', '1.');
        InVariant('T00', '1.5', '1.5');
        Observer.Expect('T02 1.2300', '1.23 / 1.23');
        Observer.Expect('T02 1.000', '1 / 1');
        Observer.Expect('T33 1.23450', '1.235 / 1.235');
        Observer.Expect('T00 1.', '1 / 1');
        Observer.Expect('T00 1.5', '2 / 2');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Sign()
    begin
        InVariant('T02', '-1.234', '-1.234');
        InVariant('T02', '1.234-', '1.234-');
        InVariant('T02', '(1.234)', '(1.234)');
        InVariant('T02', '+1.234', '+1.234');
        InVariant('T02', '- 1.234', '- 1.234');
        Observer.Expect('T02 -1.234', '-1.23 / -1.23');
        Observer.Expect('T02 1.234-', '-1.23 / -1.23');
#if BC28PLUS
        Observer.Expect('T02 (1.234)|text', 'The value "(1.234)" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 (1.234)|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 (1.234)|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 (1.234)|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 (1.234)', '0 / 0');
        Observer.Expect('T02 +1.234', '1.23 / 1.23');
#if BC28PLUS
        Observer.Expect('T02 - 1.234|text', 'The value "- 1.234" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 - 1.234|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 - 1.234|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 - 1.234|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 - 1.234', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ThousandsSeparator()
    begin
        InVariant('T02', '1,234.567', '1,234.567');
        InVariant('T02', '12,34.5', '12,34.5');
        InVariant('T00', '1,234.5', '1,234.5');
        Observer.Expect('T02 1,234.567', '1,234.57 / 1234.57');
        Observer.Expect('T02 12,34.5', '1,234.5 / 1234.5');
        Observer.Expect('T00 1,234.5', '1,235 / 1235');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exponent()
    begin
        InVariant('T02', '1E3', '1E3');
        InVariant('T02', '1.2345E2', '1.2345E2');
        InVariant('T02', '1E-3', '1E-3');
#if BC28PLUS
        Observer.Expect('T02 1E3|text', 'The value "1E3" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1E3|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1E3|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1E3|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1E3', '0 / 0');
#if BC28PLUS
        Observer.Expect('T02 1.2345E2|text', 'The value "1.2345E2" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1.2345E2|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.2345E2|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1.2345E2|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.2345E2', '0 / 0');
#if BC28PLUS
        Observer.Expect('T02 1E-3|text', 'The value "1E-3" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1E-3|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1E-3|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1E-3|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1E-3', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_LeadingZeroAndBlanks()
    begin
        InVariant('T02', '.123', '.123');
        InVariant('T02', ' 1.234', ' 1.234');
        InVariant('T02', '0.005', '0.005');
        InVariant('T02', '0.0049', '0.0049');
        InVariant('T02', '', '');
        Observer.Expect('T02 .123', '0.12 / 0.12');
        Observer.Expect('T02  1.234', '1.23 / 1.23');
        Observer.Expect('T02 0.005', '0.01 / 0.01');
        Observer.Expect('T02 0.0049', '0 / 0');
#if BC28PLUS
        Observer.Expect('T02 |text', 'The value "" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 |code', 'Evaluate:Format');
#else
        Observer.Expect('T02 |text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 |code', 'NotSupportedType');
#endif
        Observer.Expect('T02 ', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_NotANumber()
    begin
        InVariant('T02', '1/3', '1/3');
        InVariant('T02', '=1.5', '=1.5');
        InVariant('T02', '1.234abc', '1.234abc');
        InVariant('T02', '1.234.567', '1.234.567');
#if BC28PLUS
        Observer.Expect('T02 1/3|text', 'The value "1/3" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1/3|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1/3|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1/3|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1/3', '0 / 0');
#if BC28PLUS
        Observer.Expect('T02 =1.5|text', 'The value "=1.5" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 =1.5|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 =1.5|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 =1.5|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 =1.5', '0 / 0');
#if BC28PLUS
        Observer.Expect('T02 1.234abc|text', 'The value "1.234abc" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1.234abc|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.234abc|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1.234abc|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.234abc', '0 / 0');
#if BC28PLUS
        Observer.Expect('T02 1.234.567|text', 'The value "1.234.567" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1.234.567|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.234.567|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1.234.567|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.234.567', '0 / 0');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_LongEntry()
    begin
        InVariant('T02', '1.2345678901234567890123456789', '1.2345678901234567890123456789');
        InVariant('T02', '123456789012345.123', '123456789012345.123');
        InVariant('T018', '1.1234567890123456789', '1.1234567890123456789');
        Observer.Expect('T02 1.2345678901234567890123456789', '1.23 / 1.23');
        Observer.Expect('T02 123456789012345.123', '123,456,789,012,345.12 / 123456789012345.12');
        Observer.Expect('T018 1.1234567890123456789', '1.12345678901234568 / 1.12345678901234568');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variables()
    begin
        InVariant('VNone', '1,234.567', '1,234.567');
        InVariant('V03', '1.2345', '1.2345');
        Observer.Expect('VNone 1,234.567', '1,234.57 / ');
        Observer.Expect('V03 1.2345', '1.235 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_OtherTypes()
    begin
        InVariant('WholeCtl', '1.5', '1.5');
        InVariant('WholeCtl', '7', '7');
        InVariant('BigCtl', '1.5', '1.5');
        InVariant('DurCtl', '1.2345 hours', '1.2345 hours');
        InVariant('DatCtl', '1.234', '1.234');
        InVariant('TxtCtl', '1.23456', '1.23456');
#if BC28PLUS
        Observer.Expect('WholeCtl 1.5|text', 'The value "1.5" can''t be evaluated into type Integer.');
        Observer.Expect('WholeCtl 1.5|code', 'Evaluate:Format');
#else
        Observer.Expect('WholeCtl 1.5|text', 'The type NavInteger is unknown.');
        Observer.Expect('WholeCtl 1.5|code', 'NotSupportedType');
#endif
        Observer.Expect('WholeCtl 1.5', '0 / 0');
        Observer.Expect('WholeCtl 7', '7 / 7');
#if BC28PLUS
        Observer.Expect('BigCtl 1.5|text', 'The value "1.5" can''t be evaluated into type BigInteger.');
        Observer.Expect('BigCtl 1.5|code', 'Evaluate:Format');
#else
        Observer.Expect('BigCtl 1.5|text', 'The type NavBigInteger is unknown.');
        Observer.Expect('BigCtl 1.5|code', 'NotSupportedType');
#endif
        Observer.Expect('BigCtl 1.5', '0 / 0');
#if BC28PLUS
        Observer.Expect('DurCtl 1.2345 hours|text', 'The value "1.2345 hours" can''t be evaluated into type Duration.');
        Observer.Expect('DurCtl 1.2345 hours|code', 'Evaluate:Format');
#else
        Observer.Expect('DurCtl 1.2345 hours|text', 'The type NavDuration is unknown.');
        Observer.Expect('DurCtl 1.2345 hours|code', 'NotSupportedType');
#endif
        Observer.Expect('DurCtl 1.2345 hours', ' / P0DT0H0M0.0S');
#if BC28PLUS
        Observer.Expect('DatCtl 1.234|text', 'The format of the Date ''1.234'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('DatCtl 1.234|code', 'Evaluate:Conversion');
#else
        Observer.Expect('DatCtl 1.234|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('DatCtl 1.234|code', 'Conversion');
#endif
        Observer.Expect('DatCtl 1.234', ' / ');
        Observer.Expect('TxtCtl 1.23456', '1.23456 / 1.23456');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Bounds()
    begin
        InVariant('BoundedCtl', '99.123', '99.123');
        InVariant('BoundedCtl', '5.123', '5.123');
        InVariant('VBound', '99.123', '99.123');
        InVariant('VBound', '99', '99');
        InVariant('VBound', '5.123', '5.123');
        Observer.Expect('BoundedCtl 99.123|text', 'Validation error for Field: BoundedCtl,  Message = ''The value must be less than or equal to 10. Value: 99.12. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 99.123|code', 'TestValidation');
        Observer.Expect('BoundedCtl 99.123', '0 / 0');
        Observer.Expect('BoundedCtl 5.123', '5.12 / 5.12');
        Observer.Expect('VBound 99.123|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.12.''');
        Observer.Expect('VBound 99.123|code', 'TestValidation');
        Observer.Expect('VBound 99.123', '0.00 / ');
        Observer.Expect('VBound 99|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.00.''');
        Observer.Expect('VBound 99|code', 'TestValidation');
        Observer.Expect('VBound 99', '0.00 / ');
        Observer.Expect('VBound 5.123', '5.12 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_NotEditable()
    begin
        InVariant('Locked', '1.234', '1.234');
        InVariant('VSum', '1.2345', '1.2345');
        InVariant('VProc', '1.2345', '1.2345');
        Observer.Expect('Locked 1.234', '1.23 / 1.23');
        Observer.Expect('VSum 1.2345', '0.00 / ');
        Observer.Expect('VProc 1.2345', '0.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Rounded()
    begin
        InVariant('T02', '1.234', 1.234);
        InVariant('T02', '1.235', 1.235);
        InVariant('T02', '1.225', 1.225);
        InVariant('T02', '-1.235', -1.235);
        InVariant('T02', '1234.567', 1234.567);
        InVariant('T02', '0.005', 0.005);
        InVariant('T02', '0.0049', 0.0049);
        InVariant('T02', '-0.004', -0.004);
        InVariant('T00', '0.5', 0.5);
        InVariant('T00', '1.5', 1.5);
        InVariant('T00', '2.5', 2.5);
        InVariant('T00', '-0.5', -0.5);
        InVariant('VNone', '1.235', 1.235);
        InVariant('V03', '1.2345', 1.2345);
        Observer.Expect('T02 1.234', '1.23 / 1.23');
        Observer.Expect('T02 1.235', '1.24 / 1.24');
        Observer.Expect('T02 1.225', '1.23 / 1.23');
        Observer.Expect('T02 -1.235', '-1.24 / -1.24');
        Observer.Expect('T02 1234.567', '1,234.57 / 1234.57');
        Observer.Expect('T02 0.005', '0.01 / 0.01');
        Observer.Expect('T02 0.0049', '0 / 0');
        Observer.Expect('T02 -0.004', '0 / 0');
        Observer.Expect('T00 0.5', '1 / 1');
        Observer.Expect('T00 1.5', '2 / 2');
        Observer.Expect('T00 2.5', '3 / 3');
        Observer.Expect('T00 -0.5', '-1 / -1');
        Observer.Expect('VNone 1.235', '1.24 / ');
        Observer.Expect('V03 1.2345', '1.235 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Bounds()
    begin
        InVariant('BoundedCtl', '99.123', 99.123);
        InVariant('BoundedCtl', '10.004', 10.004);
        InVariant('BoundedCtl', '10.005', 10.005);
        InVariant('BoundedCtl', '0.995', 0.995);
        InVariant('BoundedCtl', '0.994', 0.994);
        InVariant('VBound', '10.004', 10.004);
        Observer.Expect('BoundedCtl 99.123|text', 'Validation error for Field: BoundedCtl,  Message = ''The value must be less than or equal to 10. Value: 99.12. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 99.123|code', 'TestValidation');
        Observer.Expect('BoundedCtl 99.123', '0 / 0');
        Observer.Expect('BoundedCtl 10.004', '10 / 10');
        Observer.Expect('BoundedCtl 10.005|text', 'Validation error for Field: BoundedCtl,  Message = ''The value must be less than or equal to 10. Value: 10.01. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 10.005|code', 'TestValidation');
        Observer.Expect('BoundedCtl 10.005', '0 / 0');
        Observer.Expect('BoundedCtl 0.995', '1 / 1');
        Observer.Expect('BoundedCtl 0.994|text', 'Validation error for Field: BoundedCtl,  Message = ''The value must be greater than or equal to 1. Value: 0.99. (Select Refresh to discard errors)''');
        Observer.Expect('BoundedCtl 0.994|code', 'TestValidation');
        Observer.Expect('BoundedCtl 0.994', '0 / 0');
        Observer.Expect('VBound 10.004', '10.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Language_1031()
    var
        Before: Integer;
    begin
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        Typed('T02', '1,234');
        Typed('T02', '1,23');
        Typed('T02', '1.234');
        Typed('T02', '1.23');
        Typed('T02', '1.234,5');
        Typed('VNone', '1.234');
        GlobalLanguage(Before);
        Observer.Expect('T02 1,234', '1,234 / 1234');
        Observer.Expect('T02 1,23', '123 / 123');
        Observer.Expect('T02 1.234|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''1.234'' is not an acceptable value for ''T02''. Dieses Feld kann maximal 2 Dezimalstellen enthalten. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 1.234|code', 'TestValidation');
        Observer.Expect('T02 1.234', '0 / 0');
        Observer.Expect('T02 1.23', '1.23 / 1.23');
        Observer.Expect('T02 1.234,5|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''1.234,5'' is not an acceptable value for ''T02''. ''1.234,5'' ist kein Teil eines gültigen Dezimalausdrucks. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 1.234,5|code', 'TestValidation');
        Observer.Expect('T02 1.234,5', '0 / 0');
        Observer.Expect('VNone 1.234|text', 'Überprüfungsfehler für das Feld ''VNone''. Fehlermeldung: Your entry of ''1.234'' is not an acceptable value for ''VNone''. Dieses Feld kann maximal 2 Dezimalstellen enthalten.');
        Observer.Expect('VNone 1.234|code', 'TestValidation');
        Observer.Expect('VNone 1.234', '0.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Language_1031_InVariant()
    var
        Before: Integer;
    begin
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        InVariant('T02', '1,234', '1,234');
        InVariant('T02', '1,23', '1,23');
        InVariant('T02', '1.234', '1.234');
        InVariant('T02', '1.23', '1.23');
        InVariant('T02', '1.234,5', '1.234,5');
        InVariant('VNone', '1.234', '1.234');
        InVariant('T02', '1.234 decimal', 1.234);
        GlobalLanguage(Before);
        Observer.Expect('T02 1,234', '1,234 / 1234');
        Observer.Expect('T02 1,23', '123 / 123');
        Observer.Expect('T02 1.234', '1.23 / 1.23');
        Observer.Expect('T02 1.23', '1.23 / 1.23');
#if BC28PLUS
        Observer.Expect('T02 1.234,5|text', 'Der Wert „1.234,5“ kann nicht in Typ Decimal ausgewertet werden.');
        Observer.Expect('T02 1.234,5|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.234,5|text', 'Typ NavDecimal ist unbekannt.');
        Observer.Expect('T02 1.234,5|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.234,5', '0 / 0');
        Observer.Expect('VNone 1.234', '1.23 / ');
        Observer.Expect('T02 1.234 decimal', '1.23 / 1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Language_1043()
    var
        Before: Integer;
    begin
        Before := GlobalLanguage();
        GlobalLanguage(1043);
        Typed('T02', '1,234');
        Typed('T02', '1,23');
        Typed('T02', '1.234');
        Typed('T02', '1.23');
        Typed('T02', '1.234,5');
        Typed('VNone', '1.234');
        GlobalLanguage(Before);
        Observer.Expect('T02 1,234', '1,234 / 1234');
        Observer.Expect('T02 1,23', '123 / 123');
        Observer.Expect('T02 1.234|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''1.234'' is not an acceptable value for ''T02''. Het veld kan maximaal 2 decimale posities bevatten. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 1.234|code', 'TestValidation');
        Observer.Expect('T02 1.234', '0 / 0');
        Observer.Expect('T02 1.23', '1.23 / 1.23');
        Observer.Expect('T02 1.234,5|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''1.234,5'' is not an acceptable value for ''T02''. 1.234,5 maakt geen deel uit van een geldige decimale expressie. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 1.234,5|code', 'TestValidation');
        Observer.Expect('T02 1.234,5', '0 / 0');
        Observer.Expect('VNone 1.234|text', 'Validatiefout voor veld: VNone, bericht = ''Your entry of ''1.234'' is not an acceptable value for ''VNone''. Het veld kan maximaal 2 decimale posities bevatten.''');
        Observer.Expect('VNone 1.234|code', 'TestValidation');
        Observer.Expect('VNone 1.234', '0.00 / ');
        Observer.Verify();
    end;

    [Test]
    procedure Language_1043_InVariant()
    var
        Before: Integer;
    begin
        Before := GlobalLanguage();
        GlobalLanguage(1043);
        InVariant('T02', '1,234', '1,234');
        InVariant('T02', '1,23', '1,23');
        InVariant('T02', '1.234', '1.234');
        InVariant('T02', '1.23', '1.23');
        InVariant('T02', '1.234,5', '1.234,5');
        InVariant('VNone', '1.234', '1.234');
        InVariant('T02', '1.234 decimal', 1.234);
        GlobalLanguage(Before);
        Observer.Expect('T02 1,234', '1,234 / 1234');
        Observer.Expect('T02 1,23', '123 / 123');
        Observer.Expect('T02 1.234', '1.23 / 1.23');
        Observer.Expect('T02 1.23', '1.23 / 1.23');
#if BC28PLUS
        Observer.Expect('T02 1.234,5|text', 'De waarde "1.234,5" kan niet worden geëvalueerd tot type Decimal.');
        Observer.Expect('T02 1.234,5|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.234,5|text', 'Het type NavDecimal is onbekend.');
        Observer.Expect('T02 1.234,5|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.234,5', '0 / 0');
        Observer.Expect('VNone 1.234', '1.23 / ');
        Observer.Expect('T02 1.234 decimal', '1.23 / 1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Argument_Kinds()
    var
        Card: TestPage "TP Typed Places Card";
        TextVar: Text;
        CodeVar: Code[20];
        Lbl: Label '1.23456', Locked = true;
        CodeVariant: Variant;
        LabelVariant: Variant;
    begin
        SetRow();
        TextVar := Lbl;
        CodeVar := Lbl;
        CodeVariant := CodeVar;
        LabelVariant := Lbl;
        Card.OpenEdit();
        Card.GoToKey(1);
        asserterror begin Card.T02.SetValue(TextVar); Error('taken'); end;
        Observer.ObserveError('Text variable');
        asserterror begin Card.T02.SetValue(CodeVar); Error('taken'); end;
        Observer.ObserveError('Code variable');
        asserterror begin Card.T02.SetValue(Lbl); Error('taken'); end;
        Observer.ObserveError('Label');
        asserterror begin Card.T02.SetValue(Format(1.23456, 0, 9)); Error('taken'); end;
        Observer.ObserveError('Format');
        asserterror begin Card.T02.SetValue(CodeVariant); Error('taken'); end;
        Observer.ObserveError('Variant of a Code');
        asserterror begin Card.T02.SetValue(LabelVariant); Error('taken'); end;
        Observer.ObserveError('Variant of a Label');
        Card.Close();
        Observer.Expect('Text variable|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Text variable|code', 'TestValidation');
        Observer.Expect('Code variable|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Code variable|code', 'TestValidation');
        Observer.Expect('Label|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Label|code', 'TestValidation');
        Observer.Expect('Format|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Format|code', 'TestValidation');
        Observer.Expect('Variant of a Code|text', 'taken');
        Observer.Expect('Variant of a Code|code', 'Dialog');
        Observer.Expect('Variant of a Label|text', 'taken');
        Observer.Expect('Variant of a Label|code', 'Dialog');
        Observer.Verify();
    end;

    // One typed text on a fresh page: `shown / stored`, after an error too.
    local procedure Typed(Ctl: Text; Entry: Text)
    var
        Card: TestPage "TP Typed Places Card";
    begin
        SetRow();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not Put(Card, Ctl, Entry) then
            Observer.ObserveError(Ctl + ' ' + Entry);
        Finish(Card, Ctl, Entry);
    end;

    // The same with the value handed over in a Variant.
    local procedure InVariant(Ctl: Text; Name: Text; Entry: Variant)
    var
        Card: TestPage "TP Typed Places Card";
    begin
        SetRow();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not PutVariant(Card, Ctl, Entry) then
            Observer.ObserveError(Ctl + ' ' + Name);
        Finish(Card, Ctl, Name);
    end;

    local procedure Finish(var Card: TestPage "TP Typed Places Card"; Ctl: Text; Name: Text)
    var
        Row: Record "TP Typed Places Row";
        After: Text;
    begin
        After := Shown(Card, Ctl);
        Card.Close();
        Row.Get(1);
        Observer.Observe(Ctl + ' ' + Name, After + ' / ' + Stored(Row, Ctl));
    end;

    local procedure SetRow()
    var
        Row: Record "TP Typed Places Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure Put(var Card: TestPage "TP Typed Places Card"; Ctl: Text; Entry: Text)
    begin
        case Ctl of
            'T02':
                Card.T02.SetValue(Entry);
            'T33':
                Card.T33.SetValue(Entry);
            'T00':
                Card.T00.SetValue(Entry);
            'T018':
                Card.T018.SetValue(Entry);
            'VNone':
                Card.VNone.SetValue(Entry);
            'V03':
                Card.V03.SetValue(Entry);
            'NamedCtl':
                Card.NamedCtl.SetValue(Entry);
            'WholeCtl':
                Card.WholeCtl.SetValue(Entry);
            'BigCtl':
                Card.BigCtl.SetValue(Entry);
            'DurCtl':
                Card.DurCtl.SetValue(Entry);
            'DatCtl':
                Card.DatCtl.SetValue(Entry);
            'TxtCtl':
                Card.TxtCtl.SetValue(Entry);
            'BoundedCtl':
                Card.BoundedCtl.SetValue(Entry);
            'VBound':
                Card.VBound.SetValue(Entry);
            'Locked':
                Card.Locked.SetValue(Entry);
            'VSum':
                Card.VSum.SetValue(Entry);
            'VProc':
                Card.VProc.SetValue(Entry);
        end;
    end;

    [TryFunction]
    local procedure PutVariant(var Card: TestPage "TP Typed Places Card"; Ctl: Text; Entry: Variant)
    begin
        case Ctl of
            'T02':
                Card.T02.SetValue(Entry);
            'T33':
                Card.T33.SetValue(Entry);
            'T00':
                Card.T00.SetValue(Entry);
            'T018':
                Card.T018.SetValue(Entry);
            'VNone':
                Card.VNone.SetValue(Entry);
            'V03':
                Card.V03.SetValue(Entry);
            'NamedCtl':
                Card.NamedCtl.SetValue(Entry);
            'WholeCtl':
                Card.WholeCtl.SetValue(Entry);
            'BigCtl':
                Card.BigCtl.SetValue(Entry);
            'DurCtl':
                Card.DurCtl.SetValue(Entry);
            'DatCtl':
                Card.DatCtl.SetValue(Entry);
            'TxtCtl':
                Card.TxtCtl.SetValue(Entry);
            'BoundedCtl':
                Card.BoundedCtl.SetValue(Entry);
            'VBound':
                Card.VBound.SetValue(Entry);
            'Locked':
                Card.Locked.SetValue(Entry);
            'VSum':
                Card.VSum.SetValue(Entry);
            'VProc':
                Card.VProc.SetValue(Entry);
        end;
    end;

    local procedure Shown(var Card: TestPage "TP Typed Places Card"; Ctl: Text): Text
    begin
        case Ctl of
            'T02':
                exit(Card.T02.Value());
            'T33':
                exit(Card.T33.Value());
            'T00':
                exit(Card.T00.Value());
            'T018':
                exit(Card.T018.Value());
            'VNone':
                exit(Card.VNone.Value());
            'V03':
                exit(Card.V03.Value());
            'NamedCtl':
                exit(Card.NamedCtl.Value());
            'WholeCtl':
                exit(Card.WholeCtl.Value());
            'BigCtl':
                exit(Card.BigCtl.Value());
            'DurCtl':
                exit(Card.DurCtl.Value());
            'DatCtl':
                exit(Card.DatCtl.Value());
            'TxtCtl':
                exit(Card.TxtCtl.Value());
            'BoundedCtl':
                exit(Card.BoundedCtl.Value());
            'VBound':
                exit(Card.VBound.Value());
            'Locked':
                exit(Card.Locked.Value());
            'VSum':
                exit(Card.VSum.Value());
            'VProc':
                exit(Card.VProc.Value());
        end;
    end;

    local procedure Stored(Row: Record "TP Typed Places Row"; Ctl: Text): Text
    begin
        case Ctl of
            'T02':
                exit(Format(Row.T02, 0, 9));
            'T33':
                exit(Format(Row.T33, 0, 9));
            'T00':
                exit(Format(Row.T00, 0, 9));
            'T018':
                exit(Format(Row.T018, 0, 9));
            'NamedCtl':
                exit(Format(Row.Named, 0, 9));
            'WholeCtl':
                exit(Format(Row.Whole, 0, 9));
            'BigCtl':
                exit(Format(Row.Big, 0, 9));
            'DurCtl':
                exit(Format(Row.Dur, 0, 9));
            'DatCtl':
                exit(Format(Row.Dat, 0, 9));
            'TxtCtl':
                exit(Format(Row.Txt, 0, 9));
            'BoundedCtl':
                exit(Format(Row.Bounded, 0, 9));
            'Locked':
                exit(Format(Row.T05, 0, 9));
        end;
        exit('');
    end;
}
