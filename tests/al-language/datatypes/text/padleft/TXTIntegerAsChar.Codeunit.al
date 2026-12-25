// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-padleft-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"
// Probe: written for aldevtools/BusinessCentral.AL.Runner#11921. Values measured on a local BC 28.5; the CI run of this file
//   measures them on the other versions.
// Result: the fill argument of Text.PadLeft and Text.PadRight is a Char. A number passed as the fill is converted into that
//   Char: PadLeft(4, 0) fills with the character with code 0, not with the digit '0'. A Byte 255 gives character 160, as in any
//   Byte to Char conversion. A number that does not fit a Char raises ConversionCast, also when the width needs no fill.
//   A Variant passed as the fill converts as a Variant passed to a Char parameter: a digit text above one character is the
//   character with that code ('12' is character 12), a Boolean is character 1 or 0, an Option or Enum its ordinal. A Variant
//   error differs from the plain number's: BigInteger 3000000000 raises TypeConversion, Decimal 65.5 names System.Int32.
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
