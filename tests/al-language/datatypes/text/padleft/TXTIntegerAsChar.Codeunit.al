// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-padleft-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"
// Probe: written for aldevtools/BusinessCentral.AL.Runner#11921. Values measured on a local BC 28.5; the CI run of this file
//   measures them on the other versions. BC does not compile a record's GetRangeMin of a Text or Code field as the fill
//   (AL0133, also for a length of 1), so no case passes one.
// Result: the fill argument of Text.PadLeft and Text.PadRight is a Char. A number passed as the fill is converted into that
//   Char: PadLeft(4, 0) fills with the character with code 0, not with the digit '0'. A Byte 255 gives character 160, as in any
//   Byte to Char conversion. A number that does not fit a Char raises ConversionCast, also when the width needs no fill.
//   A Variant passed as the fill converts as a Variant passed to a Char parameter: a digit text above one character is the
//   character with that code ('12' is character 12), a Boolean is character 1 or 0, an Option or Enum its ordinal. A Variant
//   error differs from the plain number's: BigInteger 3000000000 raises TypeConversion, Decimal 65.5 names System.Int32.
//   The Value, GetRangeMin and GetRangeMax of a FieldRef differ from a Variant variable: a number takes the plain number's
//   errors, and a Text or Code raises Conversion whatever it holds, also 'x' and '12'.
// BC versions: 27.5, 28.5, 29.0
// Lead: al-runner issue 11921.
//
// The area: each number type as the fill (literal, expression, variable, Variant), the range errors, and the same value given
// to other functions and containers that take a Char. Codes(x) is the length of x, then its character codes.

codeunit 78095 "TXT Integer As Char Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Pad_Literal0()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 0)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 0)));
        Observer.Expect('left', '4: 0 0 97 98');
        Observer.Expect('right', '4: 97 98 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal5()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 5)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 5)));
        Observer.Expect('left', '4: 5 5 97 98');
        Observer.Expect('right', '4: 97 98 5 5');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal9()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 9)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 9)));
        Observer.Expect('left', '4: 9 9 97 98');
        Observer.Expect('right', '4: 97 98 9 9');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal48()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 48)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 48)));
        Observer.Expect('left', '4: 48 48 97 98');
        Observer.Expect('right', '4: 97 98 48 48');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal65()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 65)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 65)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal255()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 255)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 255)));
        Observer.Expect('left', '4: 255 255 97 98');
        Observer.Expect('right', '4: 97 98 255 255');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal256()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 256)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 256)));
        Observer.Expect('left', '4: 256 256 97 98');
        Observer.Expect('right', '4: 97 98 256 256');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Literal65535()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 65535)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 65535)));
        Observer.Expect('left', '4: 65535 65535 97 98');
        Observer.Expect('right', '4: 97 98 65535 65535');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_LiteralChar()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 'x')));
        Observer.Observe('right', Codes('ab'.PadRight(4, 'x')));
        Observer.Expect('left', '4: 120 120 97 98');
        Observer.Expect('right', '4: 97 98 120 120');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Expression()
    begin
        Observer.Observe('left', Codes('ab'.PadLeft(4, 40 + 8)));
        Observer.Observe('right', Codes('ab'.PadRight(4, 40 + 8)));
        Observer.Expect('left', '4: 48 48 97 98');
        Observer.Expect('right', '4: 97 98 48 48');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_IntegerVar0()
    var
        Fill: Integer;
    begin
        Fill := 0;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 0 0 97 98');
        Observer.Expect('right', '4: 97 98 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_IntegerVar5()
    var
        Fill: Integer;
    begin
        Fill := 5;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 5 5 97 98');
        Observer.Expect('right', '4: 97 98 5 5');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_IntegerVar48()
    var
        Fill: Integer;
    begin
        Fill := 48;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 48 48 97 98');
        Observer.Expect('right', '4: 97 98 48 48');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_IntegerVar65()
    var
        Fill: Integer;
    begin
        Fill := 65;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_IntegerVar65535()
    var
        Fill: Integer;
    begin
        Fill := 65535;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65535 65535 97 98');
        Observer.Expect('right', '4: 97 98 65535 65535');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_BigIntegerVar0()
    var
        Fill: BigInteger;
    begin
        Fill := 0;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 0 0 97 98');
        Observer.Expect('right', '4: 97 98 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_BigIntegerVar65()
    var
        Fill: BigInteger;
    begin
        Fill := 65;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_ByteVar0()
    var
        Fill: Byte;
    begin
        Fill := 0;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 0 0 97 98');
        Observer.Expect('right', '4: 97 98 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_ByteVar5()
    var
        Fill: Byte;
    begin
        Fill := 5;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 5 5 97 98');
        Observer.Expect('right', '4: 97 98 5 5');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_ByteVar65()
    var
        Fill: Byte;
    begin
        Fill := 65;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_ByteVar255()
    var
        Fill: Byte;
    begin
        Fill := 255;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 160 160 97 98');
        Observer.Expect('right', '4: 97 98 160 160');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_CharVar0()
    var
        Fill: Char;
    begin
        Fill := 0;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 0 0 97 98');
        Observer.Expect('right', '4: 97 98 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_CharVar5()
    var
        Fill: Char;
    begin
        Fill := 5;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 5 5 97 98');
        Observer.Expect('right', '4: 97 98 5 5');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_CharVar65()
    var
        Fill: Char;
    begin
        Fill := 65;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_CharVar65535()
    var
        Fill: Char;
    begin
        Fill := 65535;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65535 65535 97 98');
        Observer.Expect('right', '4: 97 98 65535 65535');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_DecimalVar65()
    var
        Fill: Decimal;
    begin
        Fill := 65;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_DurationVar65()
    var
        Fill: Duration;
    begin
        Fill := 65;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_OptionVar()
    var
        Fill: Option A,B;
    begin
        Fill := Fill::B;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Expect('right', '4: 97 98 1 1');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_TextElement()
    var
        Fill: Text;
    begin
        Fill := 'x';
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill[1])));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill[1])));
        Observer.Expect('left', '4: 120 120 97 98');
        Observer.Expect('right', '4: 97 98 120 120');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_Surrogate55296()
    var
        Fill: Integer;
    begin
        Fill := 55296;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 55296 55296 97 98');
        Observer.Expect('right', '4: 97 98 55296 55296');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_WidthBelowLength()
    var
        Fill: Integer;
    begin
        Fill := 65;
        Observer.Observe('left 1', Codes('ab'.PadLeft(1, Fill)));
        Observer.Observe('right 1', Codes('ab'.PadRight(1, Fill)));
        Observer.Observe('left 2', Codes('ab'.PadLeft(2, 0)));
        Observer.Observe('right 0', Codes('ab'.PadRight(0, 0)));
        Observer.Expect('left 1', '2: 97 98');
        Observer.Expect('right 1', '2: 97 98');
        Observer.Expect('left 2', '2: 97 98');
        Observer.Expect('right 0', '2: 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_IssueRepro()
    var
        Counter: Integer;
        Result: Text;
    begin
        Counter := 7;
        Result := Counter.ToText().PadLeft(4, 0);
        Observer.Observe('text', Codes(Result));
        Observer.Observe('length', Format(StrLen(Result)));
        Observer.Observe('is 0007', Format(Result = '0007', 0, 9));
        Observer.Expect('text', '4: 0 0 0 55');
        Observer.Expect('length', '4');
        Observer.Expect('is 0007', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure PadLeft_OutOfRange65536()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadLeft(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLeft_OutOfRange65601()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65601;
        if TryPadLeft(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65601 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLeft_OutOfRangeMinus1()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := -1;
        if TryPadLeft(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value -1 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLeft_OutOfRangeMax()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 2147483647;
        if TryPadLeft(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 2147483647 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLeft_OutOfRangeWidthBelow()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadLeft(Fill, 1, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadRight_OutOfRange65536()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadRight(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadRight_OutOfRange65601()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65601;
        if TryPadRight(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65601 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadRight_OutOfRangeMinus1()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := -1;
        if TryPadRight(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value -1 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadRight_OutOfRangeMax()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 2147483647;
        if TryPadRight(Fill, 4, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 2147483647 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadRight_OutOfRangeWidthBelow()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadRight(Fill, 1, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantInteger65()
    var
        Fill: Variant;
        Number: Integer;
    begin
        Number := 65;
        Fill := Number;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantByte255()
    var
        Fill: Variant;
        Number: Byte;
    begin
        Number := 255;
        Fill := Number;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 160 160 97 98');
        Observer.Expect('right', '4: 97 98 160 160');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantDecimal65()
    var
        Fill: Variant;
        Number: Decimal;
    begin
        Number := 65;
        Fill := Number;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantBigInteger65()
    var
        Fill: Variant;
        Number: BigInteger;
    begin
        Number := 65;
        Fill := Number;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantDuration65()
    var
        Fill: Variant;
        Number: Duration;
    begin
        Number := 65;
        Fill := Number;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantOption1()
    var
        Fill: Variant;
        Choice: Option A,B,C;
    begin
        Choice := Choice::B;
        Fill := Choice;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Expect('right', '4: 97 98 1 1');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantEnum1()
    var
        Fill: Variant;
        Status: Enum "ALT Status";
    begin
        Status := Status::Draft;
        Fill := Status;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Expect('right', '4: 97 98 1 1');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantBooleanTrue()
    var
        Fill: Variant;
    begin
        Fill := true;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Expect('right', '4: 97 98 1 1');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantBooleanFalse()
    var
        Fill: Variant;
    begin
        Fill := false;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 0 0 97 98');
        Observer.Expect('right', '4: 97 98 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantText5()
    var
        Fill: Variant;
    begin
        Fill := '5';
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 53 53 97 98');
        Observer.Expect('right', '4: 97 98 53 53');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantText12()
    var
        Fill: Variant;
    begin
        Fill := '12';
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 12 12 97 98');
        Observer.Expect('right', '4: 97 98 12 12');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantText65()
    var
        Fill: Variant;
    begin
        Fill := '65';
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantTextX()
    var
        Fill: Variant;
    begin
        Fill := 'x';
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 120 120 97 98');
        Observer.Expect('right', '4: 97 98 120 120');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantCode12()
    var
        Fill: Variant;
        Value: Code[10];
    begin
        Value := '12';
        Fill := Value;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 12 12 97 98');
        Observer.Expect('right', '4: 97 98 12 12');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantCodeX()
    var
        Fill: Variant;
        Value: Code[10];
    begin
        Value := 'x';
        Fill := Value;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 88 88 97 98');
        Observer.Expect('right', '4: 97 98 88 88');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantChar65()
    var
        Fill: Variant;
        Character: Char;
    begin
        Character := 65;
        Fill := Character;
        Observer.Observe('left', Codes('ab'.PadLeft(4, Fill)));
        Observer.Observe('right', Codes('ab'.PadRight(4, Fill)));
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Expect('right', '4: 97 98 65 65');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorDecimalFraction()
    var
        Fill: Variant;
        Number: Decimal;
        Result: Text;
    begin
        Number := 65.5;
        Fill := Number;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 65.5 to System.Int32.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Expect('right|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 65.5 to System.Int32.');
        Observer.Expect('right|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorBigInteger3000000000()
    var
        Fill: Variant;
        Number: BigInteger;
        Result: Text;
    begin
        Number := 3000000000L;
        Fill := Number;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Overflow');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorInteger65536()
    var
        Fill: Variant;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Expect('right|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('right|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorIntegerMinus1()
    var
        Fill: Variant;
        Result: Text;
    begin
        Fill := -1;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value -1 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Expect('right|text', 'Overflow under conversion of System.Int32 value -1 to System.Char.');
        Observer.Expect('right|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorText70000()
    var
        Fill: Variant;
        Result: Text;
    begin
        Fill := '70000';
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 70000 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Expect('right|text', 'Overflow under conversion of System.Int32 value 70000 to System.Char.');
        Observer.Expect('right|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorTextTwoLetters()
    var
        Fill: Variant;
        Result: Text;
    begin
        Fill := 'ab';
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Format');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Format');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorTextEmpty()
    var
        Fill: Variant;
        Result: Text;
    begin
        Fill := '';
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe('right', Codes(Result))
        else
            Observer.ObserveError('right');
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Format');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Format');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_OutOfRangeBigInteger65536()
    var
        Fill: BigInteger;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadBigInteger(Fill, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int64 value 65536 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_OutOfRangeDecimalFraction()
    var
        Fill: Decimal;
        Result: Text;
    begin
        Fill := 65.5;
        if TryPadDecimal(Fill, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 65.5 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_OutOfRangeDecimalMinus1()
    var
        Fill: Decimal;
        Result: Text;
    begin
        Fill := -1;
        if TryPadDecimal(Fill, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_OutOfRangeNegativeWidth()
    var
        Fill: Integer;
        Result: Text;
    begin
        Fill := 65536;
        if TryPadLeft(Fill, -1, Result) then
            Observer.Observe('text', Codes(Result))
        else
            Observer.ObserveError('error');
        Observer.Expect('error|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('error|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Other_CharProcedure0()
    begin
        Observer.Observe('r', Codes(FromChar(0)));
        Observer.Expect('r', '1: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Other_CharProcedure65()
    begin
        Observer.Observe('r', Codes(FromChar(65)));
        Observer.Expect('r', '1: 65');
        Observer.Verify();
    end;

    [Test]
    procedure CharList_Add0()
    var
        Chars: List of [Char];
    begin
        Chars.Add(0);
        Observer.Observe('contains', Format(Chars.Contains(0), 0, 9));
        Observer.Observe('index', Format(Chars.IndexOf(0), 0, 9));
        Observer.Observe('any', Format('xAyA'.IndexOfAny(Chars), 0, 9));
        Observer.Observe('split', Format('xAyA'.Split(Chars).Count(), 0, 9));
        Observer.Expect('contains', 'true');
        Observer.Expect('index', '1');
        Observer.Expect('any', '0');
        Observer.Expect('split', '1');
        Observer.Verify();
    end;

    [Test]
    procedure CharDictionary_Add0()
    var
        Chars: Dictionary of [Char, Integer];
    begin
        Chars.Add(0, 7);
        Observer.Observe('contains', Format(Chars.ContainsKey(0), 0, 9));
        Observer.Observe('get', Format(Chars.Get(0), 0, 9));
        Observer.Expect('contains', 'true');
        Observer.Expect('get', '7');
        Observer.Verify();
    end;

    [Test]
    procedure TextElement_Assign0()
    var
        Result: Text;
    begin
        Result := 'xy';
        Result[1] := 0;
        Observer.Observe('r', Codes(Result));
        Observer.Expect('r', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure CharList_Add65()
    var
        Chars: List of [Char];
    begin
        Chars.Add(65);
        Observer.Observe('contains', Format(Chars.Contains(65), 0, 9));
        Observer.Observe('index', Format(Chars.IndexOf(65), 0, 9));
        Observer.Observe('any', Format('xAyA'.IndexOfAny(Chars), 0, 9));
        Observer.Observe('split', Format('xAyA'.Split(Chars).Count(), 0, 9));
        Observer.Expect('contains', 'true');
        Observer.Expect('index', '1');
        Observer.Expect('any', '2');
        Observer.Expect('split', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CharDictionary_Add65()
    var
        Chars: Dictionary of [Char, Integer];
    begin
        Chars.Add(65, 7);
        Observer.Observe('contains', Format(Chars.ContainsKey(65), 0, 9));
        Observer.Observe('get', Format(Chars.Get(65), 0, 9));
        Observer.Expect('contains', 'true');
        Observer.Expect('get', '7');
        Observer.Verify();
    end;

    [Test]
    procedure TextElement_Assign65()
    var
        Result: Text;
    begin
        Result := 'xy';
        Result[1] := 65;
        Observer.Observe('r', Codes(Result));
        Observer.Expect('r', '2: 65 121');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefInteger65()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(2);
        FldRef.Value := 65;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorInteger70000()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(2);
        FldRef.Value := 70000;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 70000 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefDecimal65()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(3);
        FldRef.Value := 65;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorDecimalFraction()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(3);
        FldRef.Value := 65.5;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 65.5 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorBigInteger3000000000()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(4);
        FldRef.Value := 3000000000L;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int64 value 3000000000 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorText12()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(5);
        FldRef.Value := '12';
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorTextX()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(5);
        FldRef.Value := 'x';
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorTextEmpty()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(5);
        FldRef.Value := '';
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefBooleanTrue()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(6);
        FldRef.Value := true;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefOption()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(7);
        FldRef.Value := 1;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefEnum()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(8);
        FldRef.Value := Enum::"TXT Pad Fill Enum"::One;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorCodeX()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(9);
        FldRef.Value := 'x';
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefErrorCodeEmpty()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(9);
        FldRef.Value := '';
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefDuration()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(10);
        FldRef.Value := 65;
        if TryPadFieldRef(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMinInteger65()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(2);
        FldRef.SetRange(65);
        if TryPadRangeMin(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMaxErrorInteger70000()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(2);
        FldRef.SetRange(70000);
        if TryPadRangeMax(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 70000 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMaxErrorDecimalFraction()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(3);
        FldRef.SetRange(65.5);
        if TryPadRangeMax(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 65.5 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMinErrorBigInteger3000000000()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(4);
        FldRef.SetRange(3000000000L);
        if TryPadRangeMin(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int64 value 3000000000 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMinErrorText12()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(5);
        FldRef.SetRange('12');
        if TryPadRangeMin(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMaxErrorTextX()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(5);
        FldRef.SetRange('x');
        if TryPadRangeMax(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMaxBooleanTrue()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(6);
        FldRef.SetRange(true);
        if TryPadRangeMax(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMaxOption()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(7);
        FldRef.SetRange(1);
        if TryPadRangeMax(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMinEnum()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(8);
        FldRef.SetRange("TXT Pad Fill Enum"::One);
        if TryPadRangeMin(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 1 1 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMinErrorCodeX()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(9);
        FldRef.SetRange('x');
        if TryPadRangeMin(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMaxErrorCodeEmpty()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(9);
        FldRef.SetRange('');
        if TryPadRangeMax(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.Char.');
        Observer.Expect('left|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_FieldRefRangeMinDuration()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"TXT Pad Fill Row", true);
        FldRef := RecRef.Field(10);
        FldRef.SetRange(65);
        if TryPadRangeMin(FldRef, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_RecordRangeMinInteger65()
    var
        Row: Record "TXT Pad Fill Row" temporary;
        Result: Text;
    begin
        Row.SetRange(IntegerValue, 65);
        if TryPadRecordRangeMinIntegerValue(Row, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_RecordRangeMaxErrorDecimalFraction()
    var
        Row: Record "TXT Pad Fill Row" temporary;
        Result: Text;
    begin
        Row.SetRange(DecimalValue, 65.5);
        if TryPadRecordRangeMaxDecimalValue(Row, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 65.5 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorCodeEmpty()
    var
        Value: Code[10];
        Fill: Variant;
        Result: Text;
    begin
        Value := '';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Format');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorCode70000()
    var
        Value: Code[10];
        Fill: Variant;
        Result: Text;
    begin
        Value := '70000';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 70000 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorText65536()
    var
        Value: Text;
        Fill: Variant;
        Result: Text;
    begin
        Value := '65536';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorCode65536()
    var
        Value: Code[10];
        Fill: Variant;
        Result: Text;
    begin
        Value := '65536';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantText65535()
    var
        Value: Text;
        Fill: Variant;
        Result: Text;
    begin
        Value := '65535';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65535 65535 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantCode65535()
    var
        Value: Code[10];
        Fill: Variant;
        Result: Text;
    begin
        Value := '65535';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65535 65535 97 98');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorText2147483647()
    var
        Value: Text;
        Fill: Variant;
        Result: Text;
    begin
        Value := '2147483647';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 2147483647 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorCode2147483647()
    var
        Value: Code[10];
        Fill: Variant;
        Result: Text;
    begin
        Value := '2147483647';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left|text', 'Overflow under conversion of System.Int32 value 2147483647 to System.Char.');
        Observer.Expect('left|code', 'ConversionCast');
        Observer.Verify();
    end;

    // A digit text beyond Int32, as Text and as Code.
    [Test]
    procedure Pad_VariantErrorText2147483648()
    var
        Value: Text;
        Fill: Variant;
    begin
        Value := '2147483648';
        Fill := Value;
        ObserveBothSides('', Fill);
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Overflow');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorCode2147483648()
    var
        Value: Code[10];
        Fill: Variant;
    begin
        Value := '2147483648';
        Fill := Value;
        ObserveBothSides('', Fill);
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Overflow');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Overflow');
        Observer.Verify();
    end;

    // Far inside that range: beyond Int64 and beyond Decimal, as Text and as Code.
    [Test]
    procedure Pad_VariantErrorTextFiftyDigits()
    var
        Value: Text;
        Fill: Variant;
    begin
        Value := '99999999999999999999999999999999999999999999999999';
        Fill := Value;
        ObserveBothSides('', Fill);
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Overflow');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Pad_VariantErrorCodeFiftyDigits()
    var
        Value: Code[50];
        Fill: Variant;
    begin
        Value := '99999999999999999999999999999999999999999999999999';
        Fill := Value;
        ObserveBothSides('', Fill);
        Observer.Expect('left|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('left|code', 'TypeConversion:Overflow');
        Observer.Expect('right|text', 'The expression Variant cannot be type-converted to a Char value.');
        Observer.Expect('right|code', 'TypeConversion:Overflow');
        Observer.Verify();
    end;

    // Leading zeros do not count: this digit text holds 65.
    [Test]
    procedure Pad_VariantTextLeadingZeros()
    var
        Value: Text;
        Fill: Variant;
        Result: Text;
    begin
        Value := '000000000000000000000000000065';
        Fill := Value;
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe('left', Codes(Result))
        else
            Observer.ObserveError('left');
        Observer.Expect('left', '4: 65 65 97 98');
        Observer.Verify();
    end;

    // The ends of the digit text ranges with PadRight, as Text and as Code.
    [Test]
    procedure PadRight_VariantDigitTextEnds()
    var
        TextValue: Text;
        CodeValue: Code[10];
    begin
        TextValue := '65535';
        ObserveRight('text65535', TextValue);
        CodeValue := '65535';
        ObserveRight('code65535', CodeValue);
        TextValue := '65536';
        ObserveRight('text65536', TextValue);
        CodeValue := '65536';
        ObserveRight('code65536', CodeValue);
        TextValue := '2147483647';
        ObserveRight('textMax', TextValue);
        CodeValue := '2147483647';
        ObserveRight('codeMax', CodeValue);
        Observer.Expect('text65535', '4: 97 98 65535 65535');
        Observer.Expect('code65535', '4: 97 98 65535 65535');
        Observer.Expect('text65536|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('text65536|code', 'ConversionCast');
        Observer.Expect('code65536|text', 'Overflow under conversion of System.Int32 value 65536 to System.Char.');
        Observer.Expect('code65536|code', 'ConversionCast');
        Observer.Expect('textMax|text', 'Overflow under conversion of System.Int32 value 2147483647 to System.Char.');
        Observer.Expect('textMax|code', 'ConversionCast');
        Observer.Expect('codeMax|text', 'Overflow under conversion of System.Int32 value 2147483647 to System.Char.');
        Observer.Expect('codeMax|code', 'ConversionCast');
        Observer.Verify();
    end;

    // A record's GetRangeMin of a Text or Code field does not compile as the fill; held by a Variant it pads.
    [Test]
    procedure Pad_VariantRecordRangeBounds()
    var
        Row: Record "TXT Pad Fill Row" temporary;
        Fill: Variant;
    begin
        Row.SetRange(TextValue, 'x');
        Row.SetRange(CodeValue, 'x');
        Fill := Row.GetRangeMin(TextValue);
        ObserveBothSides('textMin ', Fill);
        Fill := Row.GetRangeMax(CodeValue);
        ObserveBothSides('codeMax ', Fill);
        Observer.Expect('textMin left', '4: 120 120 97 98');
        Observer.Expect('textMin right', '4: 97 98 120 120');
        Observer.Expect('codeMax left', '4: 88 88 97 98');
        Observer.Expect('codeMax right', '4: 97 98 88 88');
        Observer.Verify();
    end;

    [Test]
    procedure PadRight_FieldRefTextBounds()
    var
        Row: Record "TXT Pad Fill Row" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(TextValue));
        FldRef.SetRange('x');
        if TryPadRightRangeMin(FldRef, Result) then
            Observer.Observe('min', Codes(Result))
        else
            Observer.ObserveError('min');
        if TryPadRightRangeMax(FldRef, Result) then
            Observer.Observe('max', Codes(Result))
        else
            Observer.ObserveError('max');
        Observer.Expect('min|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('min|code', 'Conversion');
        Observer.Expect('max|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Char.');
        Observer.Expect('max|code', 'Conversion');
        Observer.Verify();
    end;

    local procedure ObserveBothSides(Prefix: Text; Fill: Variant)
    var
        Result: Text;
    begin
        if TryPadLeftVariant(Fill, Result) then
            Observer.Observe(Prefix + 'left', Codes(Result))
        else
            Observer.ObserveError(Prefix + 'left');
        ObserveRight(Prefix + 'right', Fill);
    end;

    local procedure ObserveRight(Name: Text; Fill: Variant)
    var
        Result: Text;
    begin
        if TryPadRightVariant(Fill, Result) then
            Observer.Observe(Name, Codes(Result))
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryPadRightRangeMin(FldRef: FieldRef; var Result: Text)
    begin
        Result := 'ab'.PadRight(4, FldRef.GetRangeMin);
    end;

    [TryFunction]
    local procedure TryPadRightRangeMax(FldRef: FieldRef; var Result: Text)
    begin
        Result := 'ab'.PadRight(4, FldRef.GetRangeMax);
    end;

    [TryFunction]
    local procedure TryPadFieldRef(FldRef: FieldRef; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, FldRef.Value);
    end;

    [TryFunction]
    local procedure TryPadRangeMin(FldRef: FieldRef; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, FldRef.GetRangeMin);
    end;

    [TryFunction]
    local procedure TryPadRangeMax(FldRef: FieldRef; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, FldRef.GetRangeMax);
    end;

    [TryFunction]
    local procedure TryPadRecordRangeMinIntegerValue(var Row: Record "TXT Pad Fill Row" temporary; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, Row.GetRangeMin(IntegerValue));
    end;

    [TryFunction]
    local procedure TryPadRecordRangeMaxDecimalValue(var Row: Record "TXT Pad Fill Row" temporary; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, Row.GetRangeMax(DecimalValue));
    end;

    [TryFunction]
    local procedure TryPadBigInteger(Fill: BigInteger; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, Fill);
    end;

    [TryFunction]
    local procedure TryPadDecimal(Fill: Decimal; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, Fill);
    end;

    [TryFunction]
    local procedure TryPadLeftVariant(Fill: Variant; var Result: Text)
    begin
        Result := 'ab'.PadLeft(4, Fill);
    end;

    [TryFunction]
    local procedure TryPadRightVariant(Fill: Variant; var Result: Text)
    begin
        Result := 'ab'.PadRight(4, Fill);
    end;

    [TryFunction]
    local procedure TryPadLeft(Fill: Integer; Width: Integer; var Result: Text)
    begin
        Result := 'ab'.PadLeft(Width, Fill);
    end;

    [TryFunction]
    local procedure TryPadRight(Fill: Integer; Width: Integer; var Result: Text)
    begin
        Result := 'ab'.PadRight(Width, Fill);
    end;

    local procedure FromChar(Value: Char): Text
    begin
        exit(Format(Value));
    end;

    // The length and the character codes of a text.
    local procedure Codes(Value: Text) Result: Text
    var
        Code: Integer;
        i: Integer;
    begin
        Result := Format(StrLen(Value)) + ':';
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            Result += ' ' + Format(Code, 0, 9);
        end;
    end;
}
