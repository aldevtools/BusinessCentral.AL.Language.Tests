// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), the objects of TypedNumberObjects.al
// Probe: what a text typed into a number control of a test page reads as: calculations, blanks, bounds and Integer controls.
// Result: asserted.
// Values observed on 28.5.

codeunit 63213 "TP Typed Number Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it

    // * and / come before + and -, left to right; a sign in front of an operand counts, and one at the end belongs to the whole text.
    [Test]
    procedure Typed_Calc1()
    begin
        Typed('T02', '1+2*3');
        Typed('T02', '2*3+1');
        Typed('T02', '1+2-3');
        Typed('T02', '8/2/2');
        Typed('T02', '9-2-3');
        Typed('T02', '1 + 2');
        Typed('T02', '1+ 2');
        Typed('T02', '1/0');
        Typed('T02', '1/(1-1)');
        Observer.Expect('T02 1+2*3', '7');
        Observer.Expect('T02 2*3+1', '7');
        Observer.Expect('T02 1+2-3', '0');
        Observer.Expect('T02 8/2/2', '2');
        Observer.Expect('T02 9-2-3', '4');
        Observer.Expect('T02 1 + 2', '3');
        Observer.Expect('T02 1+ 2', '3');
        Observer.Expect('T02 1/0|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1/0'' is not an acceptable value for ''T02''. You cannot use an expression that divides by zero. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1/0|code', 'TestValidation');
        Observer.Expect('T02 1/0', '0');
        Observer.Expect('T02 1/(1-1)|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1/(1-1)'' is not an acceptable value for ''T02''. You cannot use an expression that divides by zero. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1/(1-1)|code', 'TestValidation');
        Observer.Expect('T02 1/(1-1)', '0');
        Observer.Verify();
    end;

    // * and / come before + and -, left to right; a sign in front of an operand counts, and one at the end belongs to the whole text.
    [Test]
    procedure Typed_Calc2()
    begin
        Typed('T02', '2*-3');
        Typed('T02', '2+-3');
        Typed('T02', '-1+2');
        Typed('T02', '-1-2');
        Typed('T02', '-(1+2)');
        Typed('T02', '+(1+2)');
        Typed('T02', '(1+2)*(3+4)');
        Typed('T02', '((1.234))');
        Typed('T02', '( 1.2 )');
        Typed('T02', '(1.234)-');
        Observer.Expect('T02 2*-3', '-6');
        Observer.Expect('T02 2+-3', '-1');
        Observer.Expect('T02 -1+2', '1');
        Observer.Expect('T02 -1-2', '-3');
        Observer.Expect('T02 -(1+2)', '-3');
        Observer.Expect('T02 +(1+2)', '3');
        Observer.Expect('T02 (1+2)*(3+4)', '21');
        Observer.Expect('T02 ((1.234))', '1.23');
        Observer.Expect('T02 ( 1.2 )', '1.2');
        Observer.Expect('T02 (1.234)-', '-1.23');
        Observer.Verify();
    end;

    // * and / come before + and -, left to right; a sign in front of an operand counts, and one at the end belongs to the whole text.
    [Test]
    procedure Typed_Calc3()
    begin
        Typed('T02', '(1+2');
        Typed('T02', '1+2)');
        Typed('T02', '1+');
        Typed('T02', '*2');
        Typed('T02', '()');
        Typed('T02', '2(3)');
        Typed('T02', '(2)(3)');
        Typed('T02', '2^3');
        Typed('T02', '1.5%2');
        Typed('T02', '10 5');
        Typed('T02', '3-1.');
        Typed('T02', '1,000+1');
        Typed('T02', '--5');
        Typed('T02', '+-5');
        Observer.Expect('T02 (1+2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(1+2'' is not an acceptable value for ''T02''. A character is missing at the end of the expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (1+2|code', 'TestValidation');
        Observer.Expect('T02 (1+2', '0');
        Observer.Expect('T02 1+2)|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1+2)'' is not an acceptable value for ''T02''. No opening parenthesis to match closing parenthesis. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1+2)|code', 'TestValidation');
        Observer.Expect('T02 1+2)', '0');
        Observer.Expect('T02 1+', '1');
        Observer.Expect('T02 *2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''*2'' is not an acceptable value for ''T02''. ''*2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 *2|code', 'TestValidation');
        Observer.Expect('T02 *2', '0');
        Observer.Expect('T02 ()|text', 'Validation error for Field: T02,  Message = ''Your entry of ''()'' is not an acceptable value for ''T02''. '')'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 ()|code', 'TestValidation');
        Observer.Expect('T02 ()', '0');
        Observer.Expect('T02 2(3)|text', 'Validation error for Field: T02,  Message = ''Your entry of ''2(3)'' is not an acceptable value for ''T02''. ''2(3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 2(3)|code', 'TestValidation');
        Observer.Expect('T02 2(3)', '0');
        Observer.Expect('T02 (2)(3)|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(2)(3)'' is not an acceptable value for ''T02''. No opening parenthesis to match closing parenthesis. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (2)(3)|code', 'TestValidation');
        Observer.Expect('T02 (2)(3)', '0');
        Observer.Expect('T02 2^3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''2^3'' is not an acceptable value for ''T02''. ''2^3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 2^3|code', 'TestValidation');
        Observer.Expect('T02 2^3', '0');
        Observer.Expect('T02 1.5%2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.5%2'' is not an acceptable value for ''T02''. ''1.5%2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.5%2|code', 'TestValidation');
        Observer.Expect('T02 1.5%2', '0');
        Observer.Expect('T02 10 5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''10 5'' is not an acceptable value for ''T02''. ''10 5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 10 5|code', 'TestValidation');
        Observer.Expect('T02 10 5', '0');
        Observer.Expect('T02 3-1.', '2');
        Observer.Expect('T02 1,000+1', '1,001');
        Observer.Expect('T02 --5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''--5'' is not an acceptable value for ''T02''. ''--5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 --5|code', 'TestValidation');
        Observer.Expect('T02 --5', '0');
        Observer.Expect('T02 +-5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''+-5'' is not an acceptable value for ''T02''. ''+-5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 +-5|code', 'TestValidation');
        Observer.Expect('T02 +-5', '0');
        Observer.Verify();
    end;

    // Blanks around a number do not count; one behind a sign in front or between digits makes it no number.
    [Test]
    procedure Typed_Blank()
    begin
        Typed('T02', '1.234 ');
        Typed('T02', '1.234  ');
        Typed('T02', ' 1.234');
        Typed('T02', ' -1.234');
        Typed('T02', '-1.234 ');
        Typed('T02', ' (1.234)');
        Typed('T02', '1.234 -');
        Typed('T02', ' ');
        Typed('T02', '+ 1.234');
        Typed('T02', '1.23 4');
        Observer.Expect('T02 1.234 |text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234 '' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234 |code', 'TestValidation');
        Observer.Expect('T02 1.234 ', '0');
        Observer.Expect('T02 1.234  |text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234  '' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234  |code', 'TestValidation');
        Observer.Expect('T02 1.234  ', '0');
        Observer.Expect('T02  1.234|text', 'Validation error for Field: T02,  Message = ''Your entry of '' 1.234'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02  1.234|code', 'TestValidation');
        Observer.Expect('T02  1.234', '0');
        Observer.Expect('T02  -1.234', '-1.23');
        Observer.Expect('T02 -1.234 ', '-1.23');
        Observer.Expect('T02  (1.234)', '1.23');
        Observer.Expect('T02 1.234 -', '-1.23');
        Observer.Expect('T02  ', '0');
        Observer.Expect('T02 + 1.234|text', 'Validation error for Field: T02,  Message = ''Your entry of ''+ 1.234'' is not an acceptable value for ''T02''. ''+ 1.234'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 + 1.234|code', 'TestValidation');
        Observer.Expect('T02 + 1.234', '0');
        Observer.Expect('T02 1.23 4|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23 4'' is not an acceptable value for ''T02''. ''1.23 4'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.23 4|code', 'TestValidation');
        Observer.Expect('T02 1.23 4', '0');
        Observer.Verify();
    end;

    // The refusal quotes the part of the text that is no number.
    [Test]
    procedure Typed_Form()
    begin
        Typed('T02', '$5');
        Typed('T02', '5$');
        Typed('T02', '.5');
        Typed('T02', '.');
        Typed('T02', '-');
        Typed('T02', '+');
        Typed('T02', '1,,2');
        Typed('T02', ',5');
        Typed('T02', '5,');
        Typed('T02', '1.2,3');
        Typed('T02', '1.,');
        Typed('T02', 'E5');
        Typed('T02', '1E');
        Typed('T02', '1.234E');
        Typed('T02', '1.5E+1');
        Typed('T02', '1E-');
        Typed('T02', '1e-2');
        Typed('T02', '1 E3');
        Typed('T02', '0x10');
        Typed('T02', '5-3E2');
        Observer.Expect('T02 $5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''$5'' is not an acceptable value for ''T02''. ''$5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 $5|code', 'TestValidation');
        Observer.Expect('T02 $5', '0');
        Observer.Expect('T02 5$|text', 'Validation error for Field: T02,  Message = ''Your entry of ''5$'' is not an acceptable value for ''T02''. ''5$'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 5$|code', 'TestValidation');
        Observer.Expect('T02 5$', '0');
        Observer.Expect('T02 .5', '0.5');
        Observer.Expect('T02 .|text', 'Validation error for Field: T02,  Message = ''Your entry of ''.'' is not an acceptable value for ''T02''. ''.'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 .|code', 'TestValidation');
        Observer.Expect('T02 .', '0');
        Observer.Expect('T02 -|text', 'Validation error for Field: T02,  Message = ''Your entry of ''-'' is not an acceptable value for ''T02''. A character is missing at the end of the expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 -|code', 'TestValidation');
        Observer.Expect('T02 -', '0');
        Observer.Expect('T02 +|text', 'Validation error for Field: T02,  Message = ''Your entry of ''+'' is not an acceptable value for ''T02''. A character is missing at the end of the expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 +|code', 'TestValidation');
        Observer.Expect('T02 +', '0');
        Observer.Expect('T02 1,,2', '12');
        Observer.Expect('T02 ,5|text', 'Validation error for Field: T02,  Message = ''Your entry of '',5'' is not an acceptable value for ''T02''. '',5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 ,5|code', 'TestValidation');
        Observer.Expect('T02 ,5', '0');
        Observer.Expect('T02 5,', '5');
        Observer.Expect('T02 1.2,3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.2,3'' is not an acceptable value for ''T02''. ''1.2,3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.2,3|code', 'TestValidation');
        Observer.Expect('T02 1.2,3', '0');
        Observer.Expect('T02 1.,|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.,'' is not an acceptable value for ''T02''. ''1.,'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.,|code', 'TestValidation');
        Observer.Expect('T02 1.,', '0');
        Observer.Expect('T02 E5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''E5'' is not an acceptable value for ''T02''. ''E5'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 E5|code', 'TestValidation');
        Observer.Expect('T02 E5', '0');
        Observer.Expect('T02 1E|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1E'' is not an acceptable value for ''T02''. ''1E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1E|code', 'TestValidation');
        Observer.Expect('T02 1E', '0');
        Observer.Expect('T02 1.234E|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.234E'' is not an acceptable value for ''T02''. ''1.234E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.234E|code', 'TestValidation');
        Observer.Expect('T02 1.234E', '0');
        Observer.Expect('T02 1.5E+1|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.5E+1'' is not an acceptable value for ''T02''. ''1.5E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.5E+1|code', 'TestValidation');
        Observer.Expect('T02 1.5E+1', '0');
        Observer.Expect('T02 1E-|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1E-'' is not an acceptable value for ''T02''. ''1E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1E-|code', 'TestValidation');
        Observer.Expect('T02 1E-', '0');
        Observer.Expect('T02 1e-2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1e-2'' is not an acceptable value for ''T02''. ''1e'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1e-2|code', 'TestValidation');
        Observer.Expect('T02 1e-2', '0');
        Observer.Expect('T02 1 E3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1 E3'' is not an acceptable value for ''T02''. ''1 E3'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1 E3|code', 'TestValidation');
        Observer.Expect('T02 1 E3', '0');
        Observer.Expect('T02 0x10|text', 'Validation error for Field: T02,  Message = ''Your entry of ''0x10'' is not an acceptable value for ''T02''. ''0x10'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 0x10|code', 'TestValidation');
        Observer.Expect('T02 0x10', '0');
        Observer.Expect('T02 5-3E2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''5-3E2'' is not an acceptable value for ''T02''. ''3E2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 5-3E2|code', 'TestValidation');
        Observer.Expect('T02 5-3E2', '0');
        Observer.Verify();
    end;

    // A Text in a Variant takes one sign on either side and no calculation; every other text raises the Evaluate error.
    [Test]
    procedure Variant_Form1()
    begin
        InVariant('T02', '$5', '$5');
        InVariant('T02', '5$', '5$');
        InVariant('T02', '.5', '.5');
        InVariant('T02', '1.', '1.');
        InVariant('T02', '.', '.');
        InVariant('T02', '-', '-');
        InVariant('T02', '+', '+');
        InVariant('T02', '1,,2', '1,,2');
        InVariant('T02', ',5', ',5');
        InVariant('T02', '5,', '5,');
        InVariant('T02', '1.2,3', '1.2,3');
        InVariant('T02', '1 000', '1 000');
        InVariant('T02', '1.2.3', '1.2.3');
#if BC28PLUS
        Observer.Expect('T02 $5|text', 'The value "$5" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 $5|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 $5|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 $5|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 $5', '0');
#if BC28PLUS
        Observer.Expect('T02 5$|text', 'The value "5$" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 5$|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 5$|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 5$|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 5$', '0');
        Observer.Expect('T02 .5', '0.5');
        Observer.Expect('T02 1.', '1');
#if BC28PLUS
        Observer.Expect('T02 .|text', 'The value "." can''t be evaluated into type Decimal.');
        Observer.Expect('T02 .|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 .|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 .|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 .', '0');
#if BC28PLUS
        Observer.Expect('T02 -|text', 'The value "-" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 -|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 -|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 -|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 -', '0');
#if BC28PLUS
        Observer.Expect('T02 +|text', 'The value "+" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 +|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 +|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 +|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 +', '0');
        Observer.Expect('T02 1,,2', '12');
#if BC28PLUS
        Observer.Expect('T02 ,5|text', 'The value ",5" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 ,5|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 ,5|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 ,5|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 ,5', '0');
        Observer.Expect('T02 5,', '5');
#if BC28PLUS
        Observer.Expect('T02 1.2,3|text', 'The value "1.2,3" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1.2,3|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.2,3|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1.2,3|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.2,3', '0');
#if BC28PLUS
        Observer.Expect('T02 1 000|text', 'The value "1 000" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1 000|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1 000|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1 000|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1 000', '0');
#if BC28PLUS
        Observer.Expect('T02 1.2.3|text', 'The value "1.2.3" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1.2.3|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1.2.3|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1.2.3|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1.2.3', '0');
        Observer.Verify();
    end;

    // A Text in a Variant takes one sign on either side and no calculation; every other text raises the Evaluate error.
    [Test]
    procedure Variant_Form2()
    begin
        InVariant('T02', '1.234 ', '1.234 ');
        InVariant('T02', ' -1.234', ' -1.234');
        InVariant('T02', '-1.234 ', '-1.234 ');
        InVariant('T02', '1.234 -', '1.234 -');
        InVariant('T02', '- 1', '- 1');
        InVariant('T02', '+ 1', '+ 1');
        InVariant('T02', '+1.234', '+1.234');
        InVariant('T02', '1+', '1+');
        InVariant('T02', '1.234+', '1.234+');
        InVariant('T02', '-1,234.567', '-1,234.567');
        InVariant('T02', '1E', '1E');
        InVariant('T02', '5%', '5%');
        InVariant('T02', '--5', '--5');
        InVariant('T02', '-5-', '-5-');
        InVariant('T02', ' ', ' ');
        Observer.Expect('T02 1.234 ', '1.23');
        Observer.Expect('T02  -1.234', '-1.23');
        Observer.Expect('T02 -1.234 ', '-1.23');
        Observer.Expect('T02 1.234 -', '-1.23');
#if BC28PLUS
        Observer.Expect('T02 - 1|text', 'The value "- 1" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 - 1|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 - 1|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 - 1|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 - 1', '0');
#if BC28PLUS
        Observer.Expect('T02 + 1|text', 'The value "+ 1" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 + 1|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 + 1|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 + 1|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 + 1', '0');
        Observer.Expect('T02 +1.234', '1.23');
        Observer.Expect('T02 1+', '1');
        Observer.Expect('T02 1.234+', '1.23');
        Observer.Expect('T02 -1,234.567', '-1,234.57');
#if BC28PLUS
        Observer.Expect('T02 1E|text', 'The value "1E" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 1E|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 1E|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 1E|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 1E', '0');
#if BC28PLUS
        Observer.Expect('T02 5%|text', 'The value "5%" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 5%|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 5%|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 5%|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 5%', '0');
#if BC28PLUS
        Observer.Expect('T02 --5|text', 'The value "--5" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 --5|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 --5|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 --5|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 --5', '0');
#if BC28PLUS
        Observer.Expect('T02 -5-|text', 'The value "-5-" can''t be evaluated into type Decimal.');
        Observer.Expect('T02 -5-|code', 'Evaluate:Format');
#else
        Observer.Expect('T02 -5-|text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02 -5-|code', 'NotSupportedType');
#endif
        Observer.Expect('T02 -5-', '0');
#if BC28PLUS
        Observer.Expect('T02  |text', 'The value " " can''t be evaluated into type Decimal.');
        Observer.Expect('T02  |code', 'Evaluate:Format');
#else
        Observer.Expect('T02  |text', 'The type NavDecimal is unknown.');
        Observer.Expect('T02  |code', 'NotSupportedType');
#endif
        Observer.Expect('T02  ', '0');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText1()
    begin
        Typed('Bounded', '99.5');
        Typed('Bounded', '99.50');
        Typed('Bounded', '99.10');
        Typed('Bounded', '099');
        Typed('Bounded', '1,234');
        Typed('Bounded', '-5');
        Typed('Bounded', '5+95');
        Typed('Bounded', '99-');
        Typed('Bounded', '0');
        Typed('Bounded', '0.5');
        Typed('Bounded', '99.');
        Typed('Bounded', '98.996');
        Observer.Expect('Bounded 99.5|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99.5|code', 'TestValidation');
        Observer.Expect('Bounded 99.5', '0');
        Observer.Expect('Bounded 99.50|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99.50. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99.50|code', 'TestValidation');
        Observer.Expect('Bounded 99.50', '0');
        Observer.Expect('Bounded 99.10|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99.10. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99.10|code', 'TestValidation');
        Observer.Expect('Bounded 99.10', '0');
        Observer.Expect('Bounded 099|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 099|code', 'TestValidation');
        Observer.Expect('Bounded 099', '0');
        Observer.Expect('Bounded 1,234|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 1234. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 1,234|code', 'TestValidation');
        Observer.Expect('Bounded 1,234', '0');
        Observer.Expect('Bounded -5|text', 'Validation error for Field: Bounded,  Message = ''The value must be greater than or equal to 1. Value: -5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded -5|code', 'TestValidation');
        Observer.Expect('Bounded -5', '0');
        Observer.Expect('Bounded 5+95|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 100. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 5+95|code', 'TestValidation');
        Observer.Expect('Bounded 5+95', '0');
        Observer.Expect('Bounded 99-|text', 'Validation error for Field: Bounded,  Message = ''The value must be greater than or equal to 1. Value: -99. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99-|code', 'TestValidation');
        Observer.Expect('Bounded 99-', '0');
        Observer.Expect('Bounded 0|text', 'Validation error for Field: Bounded,  Message = ''The value must be greater than or equal to 1. Value: 0. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 0|code', 'TestValidation');
        Observer.Expect('Bounded 0', '0');
        Observer.Expect('Bounded 0.5|text', 'Validation error for Field: Bounded,  Message = ''The value must be greater than or equal to 1. Value: 0.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 0.5|code', 'TestValidation');
        Observer.Expect('Bounded 0.5', '0');
        Observer.Expect('Bounded 99.|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99.|code', 'TestValidation');
        Observer.Expect('Bounded 99.', '0');
        Observer.Expect('Bounded 98.996|text', 'Validation error for Field: Bounded,  Message = ''Your entry of ''98.996'' is not an acceptable value for ''Bounded''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 98.996|code', 'TestValidation');
        Observer.Expect('Bounded 98.996', '0');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText2()
    begin
        Typed('Bound22', '99');
        Typed('Bound22', '99.5');
        Typed('Bound22', '0.5');
        Typed('Bound22', '1,234');
        Typed('Bound22', '5+95.5');
        Observer.Expect('Bound22 99|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 99|code', 'TestValidation');
        Observer.Expect('Bound22 99', '0.00');
        Observer.Expect('Bound22 99.5|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 99.5|code', 'TestValidation');
        Observer.Expect('Bound22 99.5', '0.00');
        Observer.Expect('Bound22 0.5|text', 'Validation error for Field: Bound22,  Message = ''The value must be greater than or equal to 1. Value: 0.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 0.5|code', 'TestValidation');
        Observer.Expect('Bound22 0.5', '0.00');
        Observer.Expect('Bound22 1,234|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 1234. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 1,234|code', 'TestValidation');
        Observer.Expect('Bound22 1,234', '0.00');
        Observer.Expect('Bound22 5+95.5|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 100.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 5+95.5|code', 'TestValidation');
        Observer.Expect('Bound22 5+95.5', '0.00');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText3()
    begin
        Typed('Bound04', '99');
        Typed('Bound04', '99.5');
        Typed('Bound04', '99.1234');
        Typed('Bound04', '99.1200');
        Typed('Bound04', '10.00001');
        Typed('Bound04', '5+95.1239');
        Observer.Expect('Bound04 99|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99|code', 'TestValidation');
        Observer.Expect('Bound04 99', '0');
        Observer.Expect('Bound04 99.5|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99.5|code', 'TestValidation');
        Observer.Expect('Bound04 99.5', '0');
        Observer.Expect('Bound04 99.1234|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.1234. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99.1234|code', 'TestValidation');
        Observer.Expect('Bound04 99.1234', '0');
        Observer.Expect('Bound04 99.1200|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.1200. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99.1200|code', 'TestValidation');
        Observer.Expect('Bound04 99.1200', '0');
        Observer.Expect('Bound04 10.00001|text', 'Validation error for Field: Bound04,  Message = ''Your entry of ''10.00001'' is not an acceptable value for ''Bound04''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 10.00001|code', 'TestValidation');
        Observer.Expect('Bound04 10.00001', '0');
        Observer.Expect('Bound04 5+95.1239|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 100.1239. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 5+95.1239|code', 'TestValidation');
        Observer.Expect('Bound04 5+95.1239', '0');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText4()
    begin
        Typed('PBound', '99');
        Typed('PBound', '99.5');
        Typed('PBound', '0.5');
        Typed('PBound', '99.50');
        Observer.Expect('PBound 99|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('PBound 99|code', 'TestValidation');
        Observer.Expect('PBound 99', '0');
        Observer.Expect('PBound 99.5|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('PBound 99.5|code', 'TestValidation');
        Observer.Expect('PBound 99.5', '0');
        Observer.Expect('PBound 0.5|text', 'Validation error for Field: PBound,  Message = ''The value must be greater than or equal to 1. Value: 0.5. (Select Refresh to discard errors)''');
        Observer.Expect('PBound 0.5|code', 'TestValidation');
        Observer.Expect('PBound 0.5', '0');
        Observer.Expect('PBound 99.50|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99.50. (Select Refresh to discard errors)''');
        Observer.Expect('PBound 99.50|code', 'TestValidation');
        Observer.Expect('PBound 99.50', '0');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText5()
    begin
        Typed('VBound', '99.5');
        Typed('VBound', '0.5');
        Typed('VBound', '99.50');
        Typed('VBound', '1,234');
        Typed('VBound', '5+95.5');
        Observer.Expect('VBound 99.5|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.5.''');
        Observer.Expect('VBound 99.5|code', 'TestValidation');
        Observer.Expect('VBound 99.5', '0.00');
        Observer.Expect('VBound 0.5|text', 'Validation error for Field: VBound,  Message = ''The value must be greater than or equal to 1. Value: 0.5.''');
        Observer.Expect('VBound 0.5|code', 'TestValidation');
        Observer.Expect('VBound 0.5', '0.00');
        Observer.Expect('VBound 99.50|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.50.''');
        Observer.Expect('VBound 99.50|code', 'TestValidation');
        Observer.Expect('VBound 99.50', '0.00');
        Observer.Expect('VBound 1,234|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 1234.''');
        Observer.Expect('VBound 1,234|code', 'TestValidation');
        Observer.Expect('VBound 1,234', '0.00');
        Observer.Expect('VBound 5+95.5|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 100.5.''');
        Observer.Expect('VBound 5+95.5|code', 'TestValidation');
        Observer.Expect('VBound 5+95.5', '0.00');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText6()
    begin
        Typed('VBound04', '99');
        Typed('VBound04', '99.5');
        Typed('VBound04', '99.1234');
        Observer.Expect('VBound04 99|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.''');
        Observer.Expect('VBound04 99|code', 'TestValidation');
        Observer.Expect('VBound04 99', '0');
        Observer.Expect('VBound04 99.5|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.5.''');
        Observer.Expect('VBound04 99.5|code', 'TestValidation');
        Observer.Expect('VBound04 99.5', '0');
        Observer.Expect('VBound04 99.1234|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.1234.''');
        Observer.Expect('VBound04 99.1234|code', 'TestValidation');
        Observer.Expect('VBound04 99.1234', '0');
        Observer.Verify();
    end;

    // The MinValue / MaxValue refusal shows a typed number with the decimal places it was typed with.
    [Test]
    procedure Typed_BoundText7()
    begin
        Typed('BoundInt', '99');
        Typed('BoundInt', '1,234');
        Typed('BoundInt', '099');
        Typed('BoundInt', '0');
        Observer.Expect('BoundInt 99|text', 'Validation error for Field: BoundInt,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('BoundInt 99|code', 'TestValidation');
        Observer.Expect('BoundInt 99', '0');
        Observer.Expect('BoundInt 1,234|text', 'Validation error for Field: BoundInt,  Message = ''The value must be less than or equal to 10. Value: 1234. (Select Refresh to discard errors)''');
        Observer.Expect('BoundInt 1,234|code', 'TestValidation');
        Observer.Expect('BoundInt 1,234', '0');
        Observer.Expect('BoundInt 099|text', 'Validation error for Field: BoundInt,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('BoundInt 099|code', 'TestValidation');
        Observer.Expect('BoundInt 099', '0');
        Observer.Expect('BoundInt 0|text', 'Validation error for Field: BoundInt,  Message = ''The value must be greater than or equal to 1. Value: 0. (Select Refresh to discard errors)''');
        Observer.Expect('BoundInt 0|code', 'TestValidation');
        Observer.Expect('BoundInt 0', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Variant_Bound1()
    begin
        InVariant('Bounded', '99', '99');
        InVariant('Bounded', '99.5', '99.5');
        InVariant('Bounded', '0.5', '0.5');
        Observer.Expect('Bounded 99|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99|code', 'TestValidation');
        Observer.Expect('Bounded 99', '0');
        Observer.Expect('Bounded 99.5|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 99.5|code', 'TestValidation');
        Observer.Expect('Bounded 99.5', '0');
        Observer.Expect('Bounded 0.5|text', 'Validation error for Field: Bounded,  Message = ''The value must be greater than or equal to 1. Value: 0.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded 0.5|code', 'TestValidation');
        Observer.Expect('Bounded 0.5', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Variant_Bound2()
    begin
        InVariant('Bound22', '99', '99');
        InVariant('Bound22', '99.5', '99.5');
        Observer.Expect('Bound22 99|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 99.00. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 99|code', 'TestValidation');
        Observer.Expect('Bound22 99', '0.00');
        Observer.Expect('Bound22 99.5|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 99.50. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 99.5|code', 'TestValidation');
        Observer.Expect('Bound22 99.5', '0.00');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Variant_Bound3()
    begin
        InVariant('Bound04', '99', '99');
        InVariant('Bound04', '99.5', '99.5');
        InVariant('Bound04', '99.1234', '99.1234');
        InVariant('Bound04', '99.12345', '99.12345');
        Observer.Expect('Bound04 99|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99|code', 'TestValidation');
        Observer.Expect('Bound04 99', '0');
        Observer.Expect('Bound04 99.5|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99.5|code', 'TestValidation');
        Observer.Expect('Bound04 99.5', '0');
        Observer.Expect('Bound04 99.1234|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.1234. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99.1234|code', 'TestValidation');
        Observer.Expect('Bound04 99.1234', '0');
        Observer.Expect('Bound04 99.12345|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.1235. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 99.12345|code', 'TestValidation');
        Observer.Expect('Bound04 99.12345', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Variant_Bound4()
    begin
        InVariant('PBound', '99', '99');
        InVariant('PBound', '99.5', '99.5');
        Observer.Expect('PBound 99|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('PBound 99|code', 'TestValidation');
        Observer.Expect('PBound 99', '0');
        Observer.Expect('PBound 99.5|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('PBound 99.5|code', 'TestValidation');
        Observer.Expect('PBound 99.5', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Variant_Bound5()
    begin
        InVariant('VBound04', '99', '99');
        InVariant('VBound04', '99.5', '99.5');
        InVariant('VBound04', '99.1234', '99.1234');
        Observer.Expect('VBound04 99|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.''');
        Observer.Expect('VBound04 99|code', 'TestValidation');
        Observer.Expect('VBound04 99', '0');
        Observer.Expect('VBound04 99.5|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.5.''');
        Observer.Expect('VBound04 99.5|code', 'TestValidation');
        Observer.Expect('VBound04 99.5', '0');
        Observer.Expect('VBound04 99.1234|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.1234.''');
        Observer.Expect('VBound04 99.1234|code', 'TestValidation');
        Observer.Expect('VBound04 99.1234', '0');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_Integer1()
    begin
        Typed('Whole', '1,234');
        Typed('Whole', '12,34');
        Typed('Whole', '1,,2');
        Typed('Whole', ',5');
        Typed('Whole', '5,');
        Typed('Whole', ' 5');
        Typed('Whole', '5 ');
        Typed('Whole', '+5');
        Typed('Whole', '5-');
        Typed('Whole', '-5');
        Observer.Expect('Whole 1,234', '1234');
        Observer.Expect('Whole 12,34', '1234');
        Observer.Expect('Whole 1,,2', '12');
        Observer.Expect('Whole ,5|text', 'Validation error for Field: Whole,  Message = ''Your entry of '',5'' is not an acceptable value for ''Whole''. The value ",5" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole ,5|code', 'TestValidation');
        Observer.Expect('Whole ,5', '0');
        Observer.Expect('Whole 5,', '5');
        Observer.Expect('Whole  5', '5');
        Observer.Expect('Whole 5 ', '5');
        Observer.Expect('Whole +5', '5');
        Observer.Expect('Whole 5-', '-5');
        Observer.Expect('Whole -5', '-5');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_Integer2()
    begin
        Typed('Whole', '1+1');
        Typed('Whole', '2*3');
        Typed('Whole', '(5)');
        Typed('Whole', '1.0');
        Typed('Whole', '5.');
        Typed('Whole', '1/2');
        Typed('Whole', '2147483648');
        Typed('Whole', '-1,234');
        Typed('Whole', '1 234');
        Typed('Whole', '- 5');
        Observer.Expect('Whole 1+1|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''1+1'' is not an acceptable value for ''Whole''. The value "1+1" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole 1+1|code', 'TestValidation');
        Observer.Expect('Whole 1+1', '0');
        Observer.Expect('Whole 2*3|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''2*3'' is not an acceptable value for ''Whole''. The value "2*3" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole 2*3|code', 'TestValidation');
        Observer.Expect('Whole 2*3', '0');
        Observer.Expect('Whole (5)', '-5');
        Observer.Expect('Whole 1.0', '1');
        Observer.Expect('Whole 5.', '5');
        Observer.Expect('Whole 1/2|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''1/2'' is not an acceptable value for ''Whole''. The value "1/2" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole 1/2|code', 'TestValidation');
        Observer.Expect('Whole 1/2', '0');
        Observer.Expect('Whole 2147483648|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''2147483648'' is not an acceptable value for ''Whole''. The value "2147483648" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole 2147483648|code', 'TestValidation');
        Observer.Expect('Whole 2147483648', '0');
        Observer.Expect('Whole -1,234', '-1234');
        Observer.Expect('Whole 1 234|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''1 234'' is not an acceptable value for ''Whole''. The value "1 234" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole 1 234|code', 'TestValidation');
        Observer.Expect('Whole 1 234', '0');
        Observer.Expect('Whole - 5|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''- 5'' is not an acceptable value for ''Whole''. The value "- 5" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole - 5|code', 'TestValidation');
        Observer.Expect('Whole - 5', '0');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_Integer3()
    begin
        Typed('Big', '1,234');
        Typed('Big', '12,34');
        Typed('Big', ',5');
        Typed('Big', '5,');
        Typed('Big', '+5');
        Typed('Big', '5-');
        Typed('Big', '1+1');
        Typed('Big', '1.0');
        Observer.Expect('Big 1,234', '1234');
        Observer.Expect('Big 12,34', '1234');
        Observer.Expect('Big ,5|text', 'Validation error for Field: Big,  Message = ''Your entry of '',5'' is not an acceptable value for ''Big''. The value ",5" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('Big ,5|code', 'TestValidation');
        Observer.Expect('Big ,5', '0');
        Observer.Expect('Big 5,', '5');
        Observer.Expect('Big +5', '5');
        Observer.Expect('Big 5-', '-5');
        Observer.Expect('Big 1+1|text', 'Validation error for Field: Big,  Message = ''Your entry of ''1+1'' is not an acceptable value for ''Big''. The value "1+1" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('Big 1+1|code', 'TestValidation');
        Observer.Expect('Big 1+1', '0');
        Observer.Expect('Big 1.0', '1');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_Integer4()
    begin
        Typed('VInt', '1,234');
        Typed('VInt', '5,');
        Typed('VInt', '+5');
        Typed('VInt', '5-');
        Typed('VInt', '1+1');
        Typed('VInt', '1.0');
        Observer.Expect('VInt 1,234', '1234');
        Observer.Expect('VInt 5,', '5');
        Observer.Expect('VInt +5', '5');
        Observer.Expect('VInt 5-', '-5');
        Observer.Expect('VInt 1+1|text', 'Validation error for Field: VInt,  Message = ''Your entry of ''1+1'' is not an acceptable value for ''VInt''. The value "1+1" can''t be evaluated into type Integer.''');
        Observer.Expect('VInt 1+1|code', 'TestValidation');
        Observer.Expect('VInt 1+1', '0');
        Observer.Expect('VInt 1.0', '1');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_Integer5()
    begin
        Typed('BoundInt', '12,34');
        Typed('BoundInt', '+5');
        Typed('BoundInt', '5-');
        Typed('BoundInt', '5,');
        Typed('BoundInt', '0,5');
        Observer.Expect('BoundInt 12,34|text', 'Validation error for Field: BoundInt,  Message = ''The value must be less than or equal to 10. Value: 1234. (Select Refresh to discard errors)''');
        Observer.Expect('BoundInt 12,34|code', 'TestValidation');
        Observer.Expect('BoundInt 12,34', '0');
        Observer.Expect('BoundInt +5', '5');
        Observer.Expect('BoundInt 5-|text', 'Validation error for Field: BoundInt,  Message = ''The value must be greater than or equal to 1. Value: -5. (Select Refresh to discard errors)''');
        Observer.Expect('BoundInt 5-|code', 'TestValidation');
        Observer.Expect('BoundInt 5-', '0');
        Observer.Expect('BoundInt 5,', '5');
        Observer.Expect('BoundInt 0,5', '5');
        Observer.Verify();
    end;

    // A Text in a Variant is not read this way: the Evaluate error.
    [Test]
    procedure Variant_Int()
    begin
        InVariant('Whole', '1,234', '1,234');
        InVariant('Whole', '5,', '5,');
        InVariant('Whole', '+5', '+5');
        InVariant('Whole', '5-', '5-');
        InVariant('Whole', ' 5', ' 5');
        InVariant('Whole', '1.0', '1.0');
#if BC28PLUS
        Observer.Expect('Whole 1,234|text', 'The value "1,234" can''t be evaluated into type Integer.');
        Observer.Expect('Whole 1,234|code', 'Evaluate:Format');
#else
        Observer.Expect('Whole 1,234|text', 'The type NavInteger is unknown.');
        Observer.Expect('Whole 1,234|code', 'NotSupportedType');
#endif
        Observer.Expect('Whole 1,234', '0');
#if BC28PLUS
        Observer.Expect('Whole 5,|text', 'The value "5," can''t be evaluated into type Integer.');
        Observer.Expect('Whole 5,|code', 'Evaluate:Format');
#else
        Observer.Expect('Whole 5,|text', 'The type NavInteger is unknown.');
        Observer.Expect('Whole 5,|code', 'NotSupportedType');
#endif
        Observer.Expect('Whole 5,', '0');
        Observer.Expect('Whole +5', '5');
#if BC28PLUS
        Observer.Expect('Whole 5-|text', 'The value "5-" can''t be evaluated into type Integer.');
        Observer.Expect('Whole 5-|code', 'Evaluate:Format');
#else
        Observer.Expect('Whole 5-|text', 'The type NavInteger is unknown.');
        Observer.Expect('Whole 5-|code', 'NotSupportedType');
#endif
        Observer.Expect('Whole 5-', '0');
        Observer.Expect('Whole  5', '5');
#if BC28PLUS
        Observer.Expect('Whole 1.0|text', 'The value "1.0" can''t be evaluated into type Integer.');
        Observer.Expect('Whole 1.0|code', 'Evaluate:Format');
#else
        Observer.Expect('Whole 1.0|text', 'The type NavInteger is unknown.');
        Observer.Expect('Whole 1.0|code', 'NotSupportedType');
#endif
        Observer.Expect('Whole 1.0', '0');
        Observer.Verify();
    end;

    // A calculation that ends where a value has to follow names the character in front.
    [Test]
    procedure Typed_Rest1()
    begin
        Typed('T02', '2--3');
        Typed('T02', '5*');
        Typed('T02', '(2)3');
        Typed('T02', '1+2-');
        Typed('T02', '1+2+');
        Typed('T02', '1*2-');
        Typed('T02', '1 + 3E2');
        Typed('T02', '2 * 3 4');
        Typed('T02', '1 / 0');
        Typed('T02', '(1)(');
        Observer.Expect('T02 2--3', '5');
        Observer.Expect('T02 5*|text', 'Validation error for Field: T02,  Message = ''Your entry of ''5*'' is not an acceptable value for ''T02''. Value is missing after *. (Select Refresh to discard errors)''');
        Observer.Expect('T02 5*|code', 'TestValidation');
        Observer.Expect('T02 5*', '0');
        Observer.Expect('T02 (2)3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(2)3'' is not an acceptable value for ''T02''. Value is missing after 3. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (2)3|code', 'TestValidation');
        Observer.Expect('T02 (2)3', '0');
        Observer.Expect('T02 1+2-', '-3');
        Observer.Expect('T02 1+2+', '3');
        Observer.Expect('T02 1*2-', '-2');
        Observer.Expect('T02 1 + 3E2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1 + 3E2'' is not an acceptable value for ''T02''. '' 3E2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1 + 3E2|code', 'TestValidation');
        Observer.Expect('T02 1 + 3E2', '0');
        Observer.Expect('T02 2 * 3 4|text', 'Validation error for Field: T02,  Message = ''Your entry of ''2 * 3 4'' is not an acceptable value for ''T02''. '' 3 4'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 2 * 3 4|code', 'TestValidation');
        Observer.Expect('T02 2 * 3 4', '0');
        Observer.Expect('T02 1 / 0|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1 / 0'' is not an acceptable value for ''T02''. You cannot use an expression that divides by zero. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1 / 0|code', 'TestValidation');
        Observer.Expect('T02 1 / 0', '0');
        Observer.Expect('T02 (1)(|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(1)('' is not an acceptable value for ''T02''. Value is missing after (. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (1)(|code', 'TestValidation');
        Observer.Expect('T02 (1)(', '0');
        Observer.Verify();
    end;

    // A calculation that ends where a value has to follow names the character in front.
    [Test]
    procedure Typed_Rest2()
    begin
        Typed('T02', '1+-');
        Typed('T02', '3-(');
        Typed('T02', '5/');
        Typed('T02', '(1+2)*');
        Typed('T02', '1.5 E');
        Typed('T02', '(1.5');
        Typed('T02', '1+)');
        Typed('T02', '(1)-(2');
        Observer.Expect('T02 1+-|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1+-'' is not an acceptable value for ''T02''. Value is missing after +. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1+-|code', 'TestValidation');
        Observer.Expect('T02 1+-', '0');
        Observer.Expect('T02 3-(|text', 'Validation error for Field: T02,  Message = ''Your entry of ''3-('' is not an acceptable value for ''T02''. Value is missing after (. (Select Refresh to discard errors)''');
        Observer.Expect('T02 3-(|code', 'TestValidation');
        Observer.Expect('T02 3-(', '0');
        Observer.Expect('T02 5/|text', 'Validation error for Field: T02,  Message = ''Your entry of ''5/'' is not an acceptable value for ''T02''. Value is missing after /. (Select Refresh to discard errors)''');
        Observer.Expect('T02 5/|code', 'TestValidation');
        Observer.Expect('T02 5/', '0');
        Observer.Expect('T02 (1+2)*|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(1+2)*'' is not an acceptable value for ''T02''. Value is missing after *. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (1+2)*|code', 'TestValidation');
        Observer.Expect('T02 (1+2)*', '0');
        Observer.Expect('T02 1.5 E|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.5 E'' is not an acceptable value for ''T02''. ''1.5 E'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1.5 E|code', 'TestValidation');
        Observer.Expect('T02 1.5 E', '0');
        Observer.Expect('T02 (1.5|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(1.5'' is not an acceptable value for ''T02''. A character is missing at the end of the expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (1.5|code', 'TestValidation');
        Observer.Expect('T02 (1.5', '0');
        Observer.Expect('T02 1+)|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1+)'' is not an acceptable value for ''T02''. '')'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1+)|code', 'TestValidation');
        Observer.Expect('T02 1+)', '0');
        Observer.Expect('T02 (1)-(2|text', 'Validation error for Field: T02,  Message = ''Your entry of ''(1)-(2'' is not an acceptable value for ''T02''. A character is missing at the end of the expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 (1)-(2|code', 'TestValidation');
        Observer.Expect('T02 (1)-(2', '0');
        Observer.Verify();
    end;

    // A page variable gives the same reasons, without the Refresh hint.
    [Test]
    procedure Typed_Var()
    begin
        Typed('VDec', '1+');
        Typed('VDec', '1/0');
        Typed('VDec', '(1+2');
        Typed('VDec', '*2');
        Typed('VDec', '1.234');
        Typed('VDec', '1E2');
        Typed('VDec', '1+2)');
        Typed('VDec', 'abc');
        Observer.Expect('VDec 1+', '1.00');
        Observer.Expect('VDec 1/0|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''1/0'' is not an acceptable value for ''VDec''. You cannot use an expression that divides by zero.''');
        Observer.Expect('VDec 1/0|code', 'TestValidation');
        Observer.Expect('VDec 1/0', '0.00');
        Observer.Expect('VDec (1+2|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''(1+2'' is not an acceptable value for ''VDec''. A character is missing at the end of the expression.''');
        Observer.Expect('VDec (1+2|code', 'TestValidation');
        Observer.Expect('VDec (1+2', '0.00');
        Observer.Expect('VDec *2|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''*2'' is not an acceptable value for ''VDec''. ''*2'' is not a part of a valid decimal expression.''');
        Observer.Expect('VDec *2|code', 'TestValidation');
        Observer.Expect('VDec *2', '0.00');
        Observer.Expect('VDec 1.234|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''1.234'' is not an acceptable value for ''VDec''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VDec 1.234|code', 'TestValidation');
        Observer.Expect('VDec 1.234', '0.00');
        Observer.Expect('VDec 1E2|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''1E2'' is not an acceptable value for ''VDec''. ''1E2'' is not a part of a valid decimal expression.''');
        Observer.Expect('VDec 1E2|code', 'TestValidation');
        Observer.Expect('VDec 1E2', '0.00');
        Observer.Expect('VDec 1+2)|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''1+2)'' is not an acceptable value for ''VDec''. No opening parenthesis to match closing parenthesis.''');
        Observer.Expect('VDec 1+2)|code', 'TestValidation');
        Observer.Expect('VDec 1+2)', '0.00');
        Observer.Expect('VDec abc|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''abc'' is not an acceptable value for ''VDec''. ''abc'' is not a part of a valid decimal expression.''');
        Observer.Expect('VDec abc|code', 'TestValidation');
        Observer.Expect('VDec abc', '0.00');
        Observer.Verify();
    end;

    // The reason is translated, the sentence in front of it is not.
    [Test]
    procedure Language_1031_Calculation()
    begin
        GlobalLanguage(1031);
        Typed('T02', '1/0');
        Typed('T02', '(1+2');
        Typed('T02', '1+2)');
        Typed('T02', '*2');
        Typed('T02', '1.234');
        GlobalLanguage(1033);
        Observer.Expect('T02 1/0|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''1/0'' is not an acceptable value for ''T02''. Ein Ausdruck, der durch null geteilt wird, darf nicht verwendet werden. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 1/0|code', 'TestValidation');
        Observer.Expect('T02 1/0', '0');
        Observer.Expect('T02 (1+2|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''(1+2'' is not an acceptable value for ''T02''. Am Ende des Ausdrucks fehlt ein Zeichen. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 (1+2|code', 'TestValidation');
        Observer.Expect('T02 (1+2', '0');
        Observer.Expect('T02 1+2)|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''1+2)'' is not an acceptable value for ''T02''. Der Klammerausdruck ist unvollständig (runde Klammer links fehlt). (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 1+2)|code', 'TestValidation');
        Observer.Expect('T02 1+2)', '0');
        Observer.Expect('T02 *2|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''*2'' is not an acceptable value for ''T02''. ''*2'' ist kein Teil eines gültigen Dezimalausdrucks. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 *2|code', 'TestValidation');
        Observer.Expect('T02 *2', '0');
        Observer.Expect('T02 1.234|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''1.234'' is not an acceptable value for ''T02''. Dieses Feld kann maximal 2 Dezimalstellen enthalten. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 1.234|code', 'TestValidation');
        Observer.Expect('T02 1.234', '0');
        Observer.Verify();
    end;

    // The reason is translated, the sentence in front of it is not.
    [Test]
    procedure Language_1043_Calculation()
    begin
        GlobalLanguage(1043);
        Typed('T02', '1/0');
        Typed('T02', '(1+2');
        Typed('T02', '1+2)');
        Typed('T02', '*2');
        Typed('T02', '1.234');
        GlobalLanguage(1033);
        Observer.Expect('T02 1/0|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''1/0'' is not an acceptable value for ''T02''. U kunt geen expressie met deling door nul gebruiken. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 1/0|code', 'TestValidation');
        Observer.Expect('T02 1/0', '0');
        Observer.Expect('T02 (1+2|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''(1+2'' is not an acceptable value for ''T02''. Er ontbreekt een teken aan het einde van de expressie. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 (1+2|code', 'TestValidation');
        Observer.Expect('T02 (1+2', '0');
        Observer.Expect('T02 1+2)|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''1+2)'' is not an acceptable value for ''T02''. Er is geen openingshaakje dat overeenkomt met het sluithaakje. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 1+2)|code', 'TestValidation');
        Observer.Expect('T02 1+2)', '0');
        Observer.Expect('T02 *2|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''*2'' is not an acceptable value for ''T02''. *2 maakt geen deel uit van een geldige decimale expressie. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 *2|code', 'TestValidation');
        Observer.Expect('T02 *2', '0');
        Observer.Expect('T02 1.234|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''1.234'' is not an acceptable value for ''T02''. Het veld kan maximaal 2 decimale posities bevatten. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 1.234|code', 'TestValidation');
        Observer.Expect('T02 1.234', '0');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_BigInteger2()
    begin
        Typed('Big', '(5)');
        Typed('Big', '5.');
        Typed('Big', '1,,2');
        Typed('Big', '-1,234');
        Typed('Big', '2147483648');
        Typed('Big', '- 5');
        Typed('Big', '1 234');
        Typed('Big', '1/2');
        Typed('Big', '0.50');
        Typed('Big', '9223372036854775808');
        Observer.Expect('Big (5)', '-5');
        Observer.Expect('Big 5.', '5');
        Observer.Expect('Big 1,,2', '12');
        Observer.Expect('Big -1,234', '-1234');
        Observer.Expect('Big 2147483648', '2147483648');
        Observer.Expect('Big - 5', '-5');
        Observer.Expect('Big 1 234|text', 'Validation error for Field: Big,  Message = ''Your entry of ''1 234'' is not an acceptable value for ''Big''. The value "1 234" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('Big 1 234|code', 'TestValidation');
        Observer.Expect('Big 1 234', '0');
        Observer.Expect('Big 1/2|text', 'Validation error for Field: Big,  Message = ''Your entry of ''1/2'' is not an acceptable value for ''Big''. The value "1/2" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('Big 1/2|code', 'TestValidation');
        Observer.Expect('Big 1/2', '0');
        Observer.Expect('Big 0.50|text', 'Validation error for Field: Big,  Message = ''Your entry of ''0.50'' is not an acceptable value for ''Big''. The value "0.50" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('Big 0.50|code', 'TestValidation');
        Observer.Expect('Big 0.50', '0');
        Observer.Expect('Big 9223372036854775808|text', 'Validation error for Field: Big,  Message = ''Your entry of ''9223372036854775808'' is not an acceptable value for ''Big''. The value "9223372036854775808" can''t be evaluated into type BigInteger. (Select Refresh to discard errors)''');
        Observer.Expect('Big 9223372036854775808|code', 'TestValidation');
        Observer.Expect('Big 9223372036854775808', '0');
        Observer.Verify();
    end;

    // An Integer control takes thousands separators behind the first digit, a sign on either side, parentheses and zeros behind the point.
    [Test]
    procedure Typed_IntegerForms()
    begin
        Typed('Whole', '(1,234)');
        Typed('Whole', '-(5)');
        Typed('Whole', '(-5)');
        Typed('Whole', '(5)-');
        Typed('Whole', '1.00');
        Typed('Whole', '1.01');
        Typed('Whole', '.0');
        Typed('Whole', '5 -');
        Typed('Whole', '( 5 )');
        Typed('Whole', '--5');
        Typed('Whole', '1.0-');
        Observer.Expect('Whole (1,234)', '-1234');
        Observer.Expect('Whole -(5)|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''-(5)'' is not an acceptable value for ''Whole''. The value "-(5)" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole -(5)|code', 'TestValidation');
        Observer.Expect('Whole -(5)', '0');
        Observer.Expect('Whole (-5)|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''(-5)'' is not an acceptable value for ''Whole''. The value "(-5)" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole (-5)|code', 'TestValidation');
        Observer.Expect('Whole (-5)', '0');
        Observer.Expect('Whole (5)-|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''(5)-'' is not an acceptable value for ''Whole''. The value "(5)-" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole (5)-|code', 'TestValidation');
        Observer.Expect('Whole (5)-', '0');
        Observer.Expect('Whole 1.00', '1');
        Observer.Expect('Whole 1.01|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''1.01'' is not an acceptable value for ''Whole''. The value "1.01" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole 1.01|code', 'TestValidation');
        Observer.Expect('Whole 1.01', '0');
        Observer.Expect('Whole .0', '0');
        Observer.Expect('Whole 5 -', '-5');
        Observer.Expect('Whole ( 5 )|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''( 5 )'' is not an acceptable value for ''Whole''. The value "( 5 )" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole ( 5 )|code', 'TestValidation');
        Observer.Expect('Whole ( 5 )', '0');
        Observer.Expect('Whole --5|text', 'Validation error for Field: Whole,  Message = ''Your entry of ''--5'' is not an acceptable value for ''Whole''. The value "--5" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('Whole --5|code', 'TestValidation');
        Observer.Expect('Whole --5', '0');
        Observer.Expect('Whole 1.0-', '-1');
        Observer.Verify();
    end;

    // A Text in a Variant is not read this way: the Evaluate error.
    [Test]
    procedure Variant_BigInteger()
    begin
        InVariant('Big', '1,234', '1,234');
        InVariant('Big', '5', '5');
        InVariant('Big', '5-', '5-');
        InVariant('Big', 'abc', 'abc');
#if BC28PLUS
        Observer.Expect('Big 1,234|text', 'The value "1,234" can''t be evaluated into type BigInteger.');
        Observer.Expect('Big 1,234|code', 'Evaluate:Format');
#else
        Observer.Expect('Big 1,234|text', 'The type NavBigInteger is unknown.');
        Observer.Expect('Big 1,234|code', 'NotSupportedType');
#endif
        Observer.Expect('Big 1,234', '0');
        Observer.Expect('Big 5', '5');
#if BC28PLUS
        Observer.Expect('Big 5-|text', 'The value "5-" can''t be evaluated into type BigInteger.');
        Observer.Expect('Big 5-|code', 'Evaluate:Format');
#else
        Observer.Expect('Big 5-|text', 'The type NavBigInteger is unknown.');
        Observer.Expect('Big 5-|code', 'NotSupportedType');
#endif
        Observer.Expect('Big 5-', '0');
#if BC28PLUS
        Observer.Expect('Big abc|text', 'The value "abc" can''t be evaluated into type BigInteger.');
        Observer.Expect('Big abc|code', 'Evaluate:Format');
#else
        Observer.Expect('Big abc|text', 'The type NavBigInteger is unknown.');
        Observer.Expect('Big abc|code', 'NotSupportedType');
#endif
        Observer.Expect('Big abc', '0');
        Observer.Verify();
    end;

    // A Text in a Variant is not read this way: the Evaluate error.
    [Test]
    procedure Variant_IntegerForms()
    begin
        InVariant('Whole', 'abc', 'abc');
        InVariant('Whole', '(5)', '(5)');
#if BC28PLUS
        Observer.Expect('Whole abc|text', 'The value "abc" can''t be evaluated into type Integer.');
        Observer.Expect('Whole abc|code', 'Evaluate:Format');
#else
        Observer.Expect('Whole abc|text', 'The type NavInteger is unknown.');
        Observer.Expect('Whole abc|code', 'NotSupportedType');
#endif
        Observer.Expect('Whole abc', '0');
#if BC28PLUS
        Observer.Expect('Whole (5)|text', 'The value "(5)" can''t be evaluated into type Integer.');
        Observer.Expect('Whole (5)|code', 'Evaluate:Format');
#else
        Observer.Expect('Whole (5)|text', 'The type NavInteger is unknown.');
        Observer.Expect('Whole (5)|code', 'NotSupportedType');
#endif
        Observer.Expect('Whole (5)', '0');
        Observer.Verify();
    end;

    // A page variable gives the same reasons, without the Refresh hint.
    [Test]
    procedure Typed_VariableForms()
    begin
        Typed('VDec', '5*');
        Typed('VDec', '(2)3');
        Observer.Expect('VDec 5*|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''5*'' is not an acceptable value for ''VDec''. Value is missing after *.''');
        Observer.Expect('VDec 5*|code', 'TestValidation');
        Observer.Expect('VDec 5*', '0.00');
        Observer.Expect('VDec (2)3|text', 'Validation error for Field: VDec,  Message = ''Your entry of ''(2)3'' is not an acceptable value for ''VDec''. Value is missing after 3.''');
        Observer.Expect('VDec (2)3|code', 'TestValidation');
        Observer.Expect('VDec (2)3', '0.00');
        Observer.Verify();
    end;

    // Blanks around a number do not count; one behind a sign in front or between digits makes it no number.
    [Test]
    procedure Typed_Blank2()
    begin
        Typed('T02', ' 1E2');
        Typed('T02', '1E2 ');
        Typed('T02', '(2)(3');
        Typed('T02', '( 1+2 )');
        Typed('T02', '--');
        Typed('T02', '1+2)+3');
        Observer.Expect('T02  1E2|text', 'Validation error for Field: T02,  Message = ''Your entry of '' 1E2'' is not an acceptable value for ''T02''. ''1E2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02  1E2|code', 'TestValidation');
        Observer.Expect('T02  1E2', '0');
        Observer.Expect('T02 1E2 |text', 'Validation error for Field: T02,  Message = ''Your entry of ''1E2 '' is not an acceptable value for ''T02''. ''1E2'' is not a part of a valid decimal expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1E2 |code', 'TestValidation');
        Observer.Expect('T02 1E2 ', '0');
        Observer.Expect('T02 (2)(3', '2');
        Observer.Expect('T02 ( 1+2 )', '3');
        Observer.Expect('T02 --|text', 'Validation error for Field: T02,  Message = ''Your entry of ''--'' is not an acceptable value for ''T02''. A character is missing at the end of the expression. (Select Refresh to discard errors)''');
        Observer.Expect('T02 --|code', 'TestValidation');
        Observer.Expect('T02 --', '0');
        Observer.Expect('T02 1+2)+3|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1+2)+3'' is not an acceptable value for ''T02''. No opening parenthesis to match closing parenthesis. (Select Refresh to discard errors)''');
        Observer.Expect('T02 1+2)+3|code', 'TestValidation');
        Observer.Expect('T02 1+2)+3', '0');
        Observer.Verify();
    end;

    // The reason is translated, the sentence in front of it is not.
    [Test]
    procedure Language_1031_NoValue()
    begin
        GlobalLanguage(1031);
        Typed('T02', '5*');
        Typed('T02', '(2)3');
        GlobalLanguage(1033);
        Observer.Expect('T02 5*|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''5*'' is not an acceptable value for ''T02''. Ein Wert fehlt nach ''*''. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 5*|code', 'TestValidation');
        Observer.Expect('T02 5*', '0');
        Observer.Expect('T02 (2)3|text', 'Überprüfungsfehler für das Feld ''T02''. Fehlermeldung: Your entry of ''(2)3'' is not an acceptable value for ''T02''. Ein Wert fehlt nach ''3''. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('T02 (2)3|code', 'TestValidation');
        Observer.Expect('T02 (2)3', '0');
        Observer.Verify();
    end;

    // The reason is translated, the sentence in front of it is not.
    [Test]
    procedure Language_1043_NoValue()
    begin
        GlobalLanguage(1043);
        Typed('T02', '5*');
        Typed('T02', '(2)3');
        GlobalLanguage(1033);
        Observer.Expect('T02 5*|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''5*'' is not an acceptable value for ''T02''. Waarde ontbreekt na *. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 5*|code', 'TestValidation');
        Observer.Expect('T02 5*', '0');
        Observer.Expect('T02 (2)3|text', 'Validatiefout voor veld: T02, bericht = ''Your entry of ''(2)3'' is not an acceptable value for ''T02''. Waarde ontbreekt na 3. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('T02 (2)3|code', 'TestValidation');
        Observer.Expect('T02 (2)3', '0');
        Observer.Verify();
    end;

    // An Integer control under another GlobalLanguage.
    [Test]
    procedure Language_1031_Integer()
    begin
        GlobalLanguage(1031);
        Typed('Whole', '1,234');
        Typed('Whole', '5-');
        Typed('Whole', 'abc');
        GlobalLanguage(1033);
        Observer.Expect('Whole 1,234', '1234');
        Observer.Expect('Whole 5-', '-5');
        Observer.Expect('Whole abc|text', 'Überprüfungsfehler für das Feld ''Whole''. Fehlermeldung: Your entry of ''abc'' is not an acceptable value for ''Whole''. Der Wert „abc“ kann nicht in Typ Integer ausgewertet werden. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('Whole abc|code', 'TestValidation');
        Observer.Expect('Whole abc', '0');
        Observer.Verify();
    end;

    // An Integer control under another GlobalLanguage.
    [Test]
    procedure Language_1043_Integer()
    begin
        GlobalLanguage(1043);
        Typed('Whole', '1,234');
        Typed('Whole', '5-');
        Typed('Whole', 'abc');
        GlobalLanguage(1033);
        Observer.Expect('Whole 1,234', '1234');
        Observer.Expect('Whole 5-', '-5');
        Observer.Expect('Whole abc|text', 'Validatiefout voor veld: Whole, bericht = ''Your entry of ''abc'' is not an acceptable value for ''Whole''. De waarde "abc" kan niet worden geëvalueerd tot type Integer. (Selecteer Vernieuwen om fouten te verwijderen)''');
        Observer.Expect('Whole abc|code', 'TestValidation');
        Observer.Expect('Whole abc', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Decimal_Bound1()
    begin
        InVariant('Bounded', 'd99', 99.0);
        InVariant('Bounded', 'd99.5', 99.5);
        InVariant('Bounded', 'd0.5', 0.5);
        InVariant('Bounded', 'd1234', 1234.0);
        Observer.Expect('Bounded d99|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded d99|code', 'TestValidation');
        Observer.Expect('Bounded d99', '0');
        Observer.Expect('Bounded d99.5|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded d99.5|code', 'TestValidation');
        Observer.Expect('Bounded d99.5', '0');
        Observer.Expect('Bounded d0.5|text', 'Validation error for Field: Bounded,  Message = ''The value must be greater than or equal to 1. Value: 0.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded d0.5|code', 'TestValidation');
        Observer.Expect('Bounded d0.5', '0');
        Observer.Expect('Bounded d1234|text', 'Validation error for Field: Bounded,  Message = ''The value must be less than or equal to 10. Value: 1234. (Select Refresh to discard errors)''');
        Observer.Expect('Bounded d1234|code', 'TestValidation');
        Observer.Expect('Bounded d1234', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Decimal_Bound2()
    begin
        InVariant('Bound22', 'd99', 99.0);
        InVariant('Bound22', 'd99.5', 99.5);
        Observer.Expect('Bound22 d99|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 99.00. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 d99|code', 'TestValidation');
        Observer.Expect('Bound22 d99', '0.00');
        Observer.Expect('Bound22 d99.5|text', 'Validation error for Field: Bound22,  Message = ''The value must be less than or equal to 10. Value: 99.50. (Select Refresh to discard errors)''');
        Observer.Expect('Bound22 d99.5|code', 'TestValidation');
        Observer.Expect('Bound22 d99.5', '0.00');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Decimal_Bound3()
    begin
        InVariant('Bound04', 'd99', 99.0);
        InVariant('Bound04', 'd99.5', 99.5);
        InVariant('Bound04', 'd99.1234', 99.1234);
        InVariant('Bound04', 'd99.12345', 99.12345);
        Observer.Expect('Bound04 d99|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 d99|code', 'TestValidation');
        Observer.Expect('Bound04 d99', '0');
        Observer.Expect('Bound04 d99.5|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 d99.5|code', 'TestValidation');
        Observer.Expect('Bound04 d99.5', '0');
        Observer.Expect('Bound04 d99.1234|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.1234. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 d99.1234|code', 'TestValidation');
        Observer.Expect('Bound04 d99.1234', '0');
        Observer.Expect('Bound04 d99.12345|text', 'Validation error for Field: Bound04,  Message = ''The value must be less than or equal to 10. Value: 99.1235. (Select Refresh to discard errors)''');
        Observer.Expect('Bound04 d99.12345|code', 'TestValidation');
        Observer.Expect('Bound04 d99.12345', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Decimal_Bound4()
    begin
        InVariant('PBound', 'd99', 99.0);
        InVariant('PBound', 'd99.5', 99.5);
        Observer.Expect('PBound d99|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99. (Select Refresh to discard errors)''');
        Observer.Expect('PBound d99|code', 'TestValidation');
        Observer.Expect('PBound d99', '0');
        Observer.Expect('PBound d99.5|text', 'Validation error for Field: PBound,  Message = ''The value must be less than or equal to 10. Value: 99.5. (Select Refresh to discard errors)''');
        Observer.Expect('PBound d99.5|code', 'TestValidation');
        Observer.Expect('PBound d99.5', '0');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Decimal_Bound5()
    begin
        InVariant('VBound', 'd99', 99.0);
        InVariant('VBound', 'd99.5', 99.5);
        InVariant('VBound', 'd1234', 1234.0);
        Observer.Expect('VBound d99|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.00.''');
        Observer.Expect('VBound d99|code', 'TestValidation');
        Observer.Expect('VBound d99', '0.00');
        Observer.Expect('VBound d99.5|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 99.50.''');
        Observer.Expect('VBound d99.5|code', 'TestValidation');
        Observer.Expect('VBound d99.5', '0.00');
        Observer.Expect('VBound d1234|text', 'Validation error for Field: VBound,  Message = ''The value must be less than or equal to 10. Value: 1234.00.''');
        Observer.Expect('VBound d1234|code', 'TestValidation');
        Observer.Expect('VBound d1234', '0.00');
        Observer.Verify();
    end;

    // A number that is not typed is shown with the decimal places of the control.
    [Test]
    procedure Decimal_Bound6()
    begin
        InVariant('VBound04', 'd99', 99.0);
        InVariant('VBound04', 'd99.5', 99.5);
        InVariant('VBound04', 'd99.1234', 99.1234);
        InVariant('VBound04', 'd99.12345', 99.12345);
        Observer.Expect('VBound04 d99|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.''');
        Observer.Expect('VBound04 d99|code', 'TestValidation');
        Observer.Expect('VBound04 d99', '0');
        Observer.Expect('VBound04 d99.5|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.5.''');
        Observer.Expect('VBound04 d99.5|code', 'TestValidation');
        Observer.Expect('VBound04 d99.5', '0');
        Observer.Expect('VBound04 d99.1234|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.1234.''');
        Observer.Expect('VBound04 d99.1234|code', 'TestValidation');
        Observer.Expect('VBound04 d99.1234', '0');
        Observer.Expect('VBound04 d99.12345|text', 'Validation error for Field: VBound04,  Message = ''The value must be less than or equal to 10. Value: 99.1235.''');
        Observer.Expect('VBound04 d99.12345|code', 'TestValidation');
        Observer.Expect('VBound04 d99.12345', '0');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_A2Dp()
    begin
        InVariant('A2Dp', 'd', 1.123456789);
        Typed('A2Dp', '1.1234567');
        Typed('A2Dp', '1.5');
        Observer.Expect('A2Dp d', '1.12346');
        Observer.Expect('A2Dp 1.1234567|text', 'Validation error for Field: A2Dp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''A2Dp''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('A2Dp 1.1234567|code', 'TestValidation');
        Observer.Expect('A2Dp 1.1234567', '0.00');
        Observer.Expect('A2Dp 1.5', '1.50');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_A11Dp()
    begin
        InVariant('A11Dp', 'd', 1.123456789);
        Typed('A11Dp', '1.1234567');
        Typed('A11Dp', '1.5');
        Observer.Expect('A11Dp d', '1.123');
        Observer.Expect('A11Dp 1.1234567|text', 'Validation error for Field: A11Dp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''A11Dp''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('A11Dp 1.1234567|code', 'TestValidation');
        Observer.Expect('A11Dp 1.1234567', '0');
        Observer.Expect('A11Dp 1.5', '1.5');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_PA2OverDp()
    begin
        InVariant('PA2OverDp', 'd', 1.123456789);
        Typed('PA2OverDp', '1.1234567');
        Typed('PA2OverDp', '1.5');
        Observer.Expect('PA2OverDp d', '1.12346');
        Observer.Expect('PA2OverDp 1.1234567|text', 'Validation error for Field: PA2OverDp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''T06''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('PA2OverDp 1.1234567|code', 'TestValidation');
        Observer.Expect('PA2OverDp 1.1234567', '0.00');
        Observer.Expect('PA2OverDp 1.5', '1.50');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_PA11OverDp()
    begin
        InVariant('PA11OverDp', 'd', 1.123456789);
        Typed('PA11OverDp', '1.1234567');
        Typed('PA11OverDp', '1.5');
        Observer.Expect('PA11OverDp d', '1.123');
        Observer.Expect('PA11OverDp 1.1234567|text', 'Validation error for Field: PA11OverDp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''T06''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('PA11OverDp 1.1234567|code', 'TestValidation');
        Observer.Expect('PA11OverDp 1.1234567', '0');
        Observer.Expect('PA11OverDp 1.5', '1.5');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_PA2AndDp()
    begin
        InVariant('PA2AndDp', 'd', 1.123456789);
        Typed('PA2AndDp', '1.1234567');
        Typed('PA2AndDp', '1.5');
        Observer.Expect('PA2AndDp d', '1.12346');
        Observer.Expect('PA2AndDp 1.1234567|text', 'Validation error for Field: PA2AndDp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''T06''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('PA2AndDp 1.1234567|code', 'TestValidation');
        Observer.Expect('PA2AndDp 1.1234567', '0.00');
        Observer.Expect('PA2AndDp 1.5', '1.50');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_PA11AndDp()
    begin
        InVariant('PA11AndDp', 'd', 1.123456789);
        Typed('PA11AndDp', '1.1234567');
        Typed('PA11AndDp', '1.5');
        Observer.Expect('PA11AndDp d', '1.123');
        Observer.Expect('PA11AndDp 1.1234567|text', 'Validation error for Field: PA11AndDp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''T06''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('PA11AndDp 1.1234567|code', 'TestValidation');
        Observer.Expect('PA11AndDp 1.1234567', '0');
        Observer.Expect('PA11AndDp 1.5', '1.5');
        Observer.Verify();
    end;

    // AutoFormatType 2 and 11 beat DecimalPlaces beside it, type 0 does not.
    [Test]
    procedure Kind_PA0AndDp()
    begin
        InVariant('PA0AndDp', 'd', 1.123456789);
        Typed('PA0AndDp', '1.1234567');
        Typed('PA0AndDp', '1.5');
        Observer.Expect('PA0AndDp d', '1.1');
        Observer.Expect('PA0AndDp 1.1234567|text', 'Validation error for Field: PA0AndDp,  Message = ''Your entry of ''1.1234567'' is not an acceptable value for ''T06''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('PA0AndDp 1.1234567|code', 'TestValidation');
        Observer.Expect('PA0AndDp 1.1234567', '0');
        Observer.Expect('PA0AndDp 1.5', '1.5');
        Observer.Verify();
    end;

    local procedure Typed(Ctl: Text; Entry: Text)
    var
        Card: TestPage "TP Typed Number Card";
    begin
        SetRow();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not Put(Card, Ctl, Entry) then
            Observer.ObserveError(Ctl + ' ' + Entry);
        Observer.Observe(Ctl + ' ' + Entry, Shown(Card, Ctl));
        Card.Close();
    end;

    local procedure InVariant(Ctl: Text; Name: Text; Entry: Variant)
    var
        Card: TestPage "TP Typed Number Card";
    begin
        SetRow();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not PutVariant(Card, Ctl, Entry) then
            Observer.ObserveError(Ctl + ' ' + Name);
        Observer.Observe(Ctl + ' ' + Name, Shown(Card, Ctl));
        Card.Close();
    end;

    local procedure SetRow()
    var
        Row: Record "TP Typed Number Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit(); // a refused SetValue rolls back
    end;

    [TryFunction]
    local procedure Put(var Card: TestPage "TP Typed Number Card"; Ctl: Text; Entry: Text)
    begin
        case Ctl of
            'T02':
                Card.T02.SetValue(Entry);
            'Bounded':
                Card.Bounded.SetValue(Entry);
            'Bound22':
                Card.Bound22.SetValue(Entry);
            'Bound04':
                Card.Bound04.SetValue(Entry);
            'PBound':
                Card.PBound.SetValue(Entry);
            'BoundInt':
                Card.BoundInt.SetValue(Entry);
            'VBound':
                Card.VBound.SetValue(Entry);
            'VBound04':
                Card.VBound04.SetValue(Entry);
            'A2Dp':
                Card.A2Dp.SetValue(Entry);
            'A11Dp':
                Card.A11Dp.SetValue(Entry);
            'PA2OverDp':
                Card.PA2OverDp.SetValue(Entry);
            'PA11OverDp':
                Card.PA11OverDp.SetValue(Entry);
            'PA2AndDp':
                Card.PA2AndDp.SetValue(Entry);
            'PA11AndDp':
                Card.PA11AndDp.SetValue(Entry);
            'PA0AndDp':
                Card.PA0AndDp.SetValue(Entry);
            'Whole':
                Card.Whole.SetValue(Entry);
            'Big':
                Card.Big.SetValue(Entry);
            'VInt':
                Card.VInt.SetValue(Entry);
            'VDec':
                Card.VDec.SetValue(Entry);
        end;
    end;

    [TryFunction]
    local procedure PutVariant(var Card: TestPage "TP Typed Number Card"; Ctl: Text; Entry: Variant)
    begin
        case Ctl of
            'T02':
                Card.T02.SetValue(Entry);
            'Bounded':
                Card.Bounded.SetValue(Entry);
            'Bound22':
                Card.Bound22.SetValue(Entry);
            'Bound04':
                Card.Bound04.SetValue(Entry);
            'PBound':
                Card.PBound.SetValue(Entry);
            'BoundInt':
                Card.BoundInt.SetValue(Entry);
            'VBound':
                Card.VBound.SetValue(Entry);
            'VBound04':
                Card.VBound04.SetValue(Entry);
            'A2Dp':
                Card.A2Dp.SetValue(Entry);
            'A11Dp':
                Card.A11Dp.SetValue(Entry);
            'PA2OverDp':
                Card.PA2OverDp.SetValue(Entry);
            'PA11OverDp':
                Card.PA11OverDp.SetValue(Entry);
            'PA2AndDp':
                Card.PA2AndDp.SetValue(Entry);
            'PA11AndDp':
                Card.PA11AndDp.SetValue(Entry);
            'PA0AndDp':
                Card.PA0AndDp.SetValue(Entry);
            'Whole':
                Card.Whole.SetValue(Entry);
            'Big':
                Card.Big.SetValue(Entry);
            'VInt':
                Card.VInt.SetValue(Entry);
            'VDec':
                Card.VDec.SetValue(Entry);
        end;
    end;

    local procedure Shown(var Card: TestPage "TP Typed Number Card"; Ctl: Text): Text
    begin
        case Ctl of
            'T02':
                exit(Card.T02.Value());
            'Bounded':
                exit(Card.Bounded.Value());
            'Bound22':
                exit(Card.Bound22.Value());
            'Bound04':
                exit(Card.Bound04.Value());
            'PBound':
                exit(Card.PBound.Value());
            'BoundInt':
                exit(Card.BoundInt.Value());
            'VBound':
                exit(Card.VBound.Value());
            'VBound04':
                exit(Card.VBound04.Value());
            'A2Dp':
                exit(Card.A2Dp.Value());
            'A11Dp':
                exit(Card.A11Dp.Value());
            'PA2OverDp':
                exit(Card.PA2OverDp.Value());
            'PA11OverDp':
                exit(Card.PA11OverDp.Value());
            'PA2AndDp':
                exit(Card.PA2AndDp.Value());
            'PA11AndDp':
                exit(Card.PA11AndDp.Value());
            'PA0AndDp':
                exit(Card.PA0AndDp.Value());
            'Whole':
                exit(Card.Whole.Value());
            'Big':
                exit(Card.Big.Value());
            'VInt':
                exit(Card.VInt.Value());
            'VDec':
                exit(Card.VDec.Value());
        end;
    end;
}
