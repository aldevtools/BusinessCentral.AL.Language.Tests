// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-procedure-overloading
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160), ALT Universal (60000), enums "LT BB Enum A" and "LT BB Enum B" (80853, 80854)
// Area: which overload of a procedure a call runs when the overloads differ in a scalar parameter type and the argument converts to
//   more than one of them: 13 parameter types in every pair, by 10 kinds of argument.
// Facts:
//   - every kind of argument has one order of parameter types, and the overload whose type comes first runs. The order of declaration
//     and the holder (own procedure, codeunit, interface, interface with an inherited member) do not matter;
//   - an Option variable, field, array element, parameter or result runs the Integer overload, not the Option one, whose members differ
//     from its own. The same members are ambiguous: must-not-compile 6543 (AL0196);
//   - an option member (O::B) has the order of an Integer: Integer, BigInteger, Decimal, Variant, Option;
//   - Boolean, Date, Guid, records, objects, lists and the other types beside them take none of these arguments;
//   - an overload the caller cannot reach does not compete: a local one (reached by the bare name or this in its own object only) and a
//     protected one outside the object and its extensions. An internal one competes everywhere in the app;
//   - an enum goes to its own enum, Integer, an enum with AssignmentCompatibility, an interface it implements, Variant, Option;
//   - a literal goes to a Byte up to 255 and to a Char up to 32767;
//   - of several parameters, the overload that is nowhere later and somewhere earlier runs.
// Left out: pairs the compiler rejects for the argument (AL0133, AL0196), and a BigInteger against an enum and an enum against a
//   BigInteger, where BC 29 compiles other calls than BC 27 and 28.
// BC versions: 27, 28, 29
interface "LANG Overload Order Both"
{
    procedure Pick(P: Option C,D): Text;
    procedure Pick(P: Integer): Text;
}

interface "LANG Overload Order Base"
{
    procedure Pick(P: Option C,D): Text;
}

interface "LANG Overload Order Wider" extends "LANG Overload Order Base"
{
    procedure Pick(P: Integer): Text;
}

// local object: the overloads under test are its own procedures, reached through a codeunit and two interfaces.
codeunit 90276 "LANG Overload Order Host" implements "LANG Overload Order Both", "LANG Overload Order Wider"
{
    procedure Pick(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure Pick(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure WithLocal(P: Option C,D): Text
    begin
        exit('public');
    end;

    local procedure WithLocal(P: Integer): Text
    begin
        exit('local');
    end;

    procedure WithInternal(P: Option C,D): Text
    begin
        exit('public');
    end;

    internal procedure WithInternal(P: Integer): Text
    begin
        exit('internal');
    end;

    procedure Inside(Restricted: Text): Text
    var
        Other: Codeunit "LANG Overload Order Host";
        O: Option A,B;
        I: Integer;
    begin
        case Restricted of
            'local':
                exit(WithLocal(O) + ' ' + WithLocal(O::B) + ' ' + WithLocal(I) + ' ' + this.WithLocal(O) + ' ' + this.WithLocal(O::B) + ' ' + this.WithLocal(I) + ' ' + Other.WithLocal(O) + ' ' + Other.WithLocal(O::B) + ' ' + Other.WithLocal(I));
            'internal':
                exit(WithInternal(O) + ' ' + WithInternal(O::B) + ' ' + WithInternal(I) + ' ' + this.WithInternal(O) + ' ' + this.WithInternal(O::B) + ' ' + this.WithInternal(I) + ' ' + Other.WithInternal(O) + ' ' + Other.WithInternal(O::B) + ' ' + Other.WithInternal(I));
        end;
    end;
}

// local object: an enum that implements the interface an overload takes.
enum 90276 "LANG Overload Order Kind" implements "LANG Overload Order Both"
{
    value(0; A)
    {
        Implementation = "LANG Overload Order Both" = "LANG Overload Order Host";
    }
    value(1; B)
    {
        Implementation = "LANG Overload Order Both" = "LANG Overload Order Host";
    }
}

// local object: the access of its procedures is under test.
table 90276 "LANG Overload Order Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { }
    }

    procedure WithLocal(P: Option C,D): Text
    begin
        exit('public');
    end;

    local procedure WithLocal(P: Integer): Text
    begin
        exit('local');
    end;

    procedure WithProtected(P: Option C,D): Text
    begin
        exit('public');
    end;

    protected procedure WithProtected(P: Integer): Text
    begin
        exit('protected');
    end;

    procedure WithInternal(P: Option C,D): Text
    begin
        exit('public');
    end;

    internal procedure WithInternal(P: Integer): Text
    begin
        exit('internal');
    end;

    procedure Inside(Restricted: Text): Text
    var
        Other: Record "LANG Overload Order Row";
        O: Option A,B;
        I: Integer;
    begin
        case Restricted of
            'local':
                exit(WithLocal(O) + ' ' + WithLocal(O::B) + ' ' + WithLocal(I) + ' ' + this.WithLocal(O) + ' ' + this.WithLocal(O::B) + ' ' + this.WithLocal(I) + ' ' + Rec.WithLocal(O) + ' ' + Rec.WithLocal(O::B) + ' ' + Rec.WithLocal(I) + ' ' + Other.WithLocal(O) + ' ' + Other.WithLocal(O::B) + ' ' + Other.WithLocal(I));
            'protected':
                exit(WithProtected(O) + ' ' + WithProtected(O::B) + ' ' + WithProtected(I) + ' ' + this.WithProtected(O) + ' ' + this.WithProtected(O::B) + ' ' + this.WithProtected(I) + ' ' + Rec.WithProtected(O) + ' ' + Rec.WithProtected(O::B) + ' ' + Rec.WithProtected(I) + ' ' + Other.WithProtected(O) + ' ' + Other.WithProtected(O::B) + ' ' + Other.WithProtected(I));
            'internal':
                exit(WithInternal(O) + ' ' + WithInternal(O::B) + ' ' + WithInternal(I) + ' ' + this.WithInternal(O) + ' ' + this.WithInternal(O::B) + ' ' + this.WithInternal(I) + ' ' + Rec.WithInternal(O) + ' ' + Rec.WithInternal(O::B) + ' ' + Rec.WithInternal(I) + ' ' + Other.WithInternal(O) + ' ' + Other.WithInternal(O::B) + ' ' + Other.WithInternal(I));
        end;
    end;
}

// local object: an extension of the table whose procedures are under test.
tableextension 90276 "LANG Overload Order Row Ext" extends "LANG Overload Order Row"
{
    procedure InsideExtension(Restricted: Text): Text
    var
        Other: Record "LANG Overload Order Row";
        O: Option A,B;
        I: Integer;
    begin
        case Restricted of
            'local':
                exit(WithLocal(O) + ' ' + WithLocal(O::B) + ' ' + WithLocal(I) + ' ' + Rec.WithLocal(O) + ' ' + Rec.WithLocal(O::B) + ' ' + Rec.WithLocal(I) + ' ' + Other.WithLocal(O) + ' ' + Other.WithLocal(O::B) + ' ' + Other.WithLocal(I));
            'protected':
                exit(WithProtected(O) + ' ' + WithProtected(O::B) + ' ' + WithProtected(I) + ' ' + Rec.WithProtected(O) + ' ' + Rec.WithProtected(O::B) + ' ' + Rec.WithProtected(I) + ' ' + Other.WithProtected(O) + ' ' + Other.WithProtected(O::B) + ' ' + Other.WithProtected(I));
            'internal':
                exit(WithInternal(O) + ' ' + WithInternal(O::B) + ' ' + WithInternal(I) + ' ' + Rec.WithInternal(O) + ' ' + Rec.WithInternal(O::B) + ' ' + Rec.WithInternal(I) + ' ' + Other.WithInternal(O) + ' ' + Other.WithInternal(O::B) + ' ' + Other.WithInternal(I));
        end;
    end;
}

// local object: the access of its procedures is under test.
page 90276 "LANG Overload Order Page"
{
    SourceTable = "LANG Overload Order Row";

    procedure WithLocal(P: Option C,D): Text
    begin
        exit('public');
    end;

    local procedure WithLocal(P: Integer): Text
    begin
        exit('local');
    end;

    procedure WithProtected(P: Option C,D): Text
    begin
        exit('public');
    end;

    protected procedure WithProtected(P: Integer): Text
    begin
        exit('protected');
    end;

    procedure WithInternal(P: Option C,D): Text
    begin
        exit('public');
    end;

    internal procedure WithInternal(P: Integer): Text
    begin
        exit('internal');
    end;
}

codeunit 90277 "LANG Overload Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalOption: Option A,B;

    [Test]
    procedure Overload_OptionVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
    begin
        Initialize();
        O := O::B;
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(O) + ' ' + OptionOrBigInteger(O) + ' ' + OptionOrDecimal(O) + ' ' + OptionOrVariant(O) + ' ' + OptionOrEnum(O) + ' ' + OptionOrEnumCompat(O) + ' ' + OptionOrChar(O) + ' ' + OptionOrByte(O) + ' ' + OptionOrDuration(O) + ' ' + OptionOrText(O) + ' ' + OptionOrCode(O) + ' ' + OptionOrBoolean(O));
        Observer.Observe('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrBigInteger(O) + ' ' + IntegerOrDecimal(O) + ' ' + IntegerOrVariant(O) + ' ' + IntegerOrEnum(O) + ' ' + IntegerOrEnumCompat(O) + ' ' + IntegerOrChar(O) + ' ' + IntegerOrByte(O) + ' ' + IntegerOrDuration(O) + ' ' + IntegerOrText(O) + ' ' + IntegerOrCode(O) + ' ' + IntegerOrBoolean(O));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(O) + ' ' + BigIntegerOrVariant(O) + ' ' + BigIntegerOrEnum(O) + ' ' + BigIntegerOrEnumCompat(O) + ' ' + BigIntegerOrChar(O) + ' ' + BigIntegerOrByte(O) + ' ' + BigIntegerOrDuration(O) + ' ' + BigIntegerOrText(O) + ' ' + BigIntegerOrCode(O) + ' ' + BigIntegerOrBoolean(O));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(O) + ' ' + DecimalOrEnum(O) + ' ' + DecimalOrEnumCompat(O) + ' ' + DecimalOrChar(O) + ' ' + DecimalOrByte(O) + ' ' + DecimalOrDuration(O) + ' ' + DecimalOrText(O) + ' ' + DecimalOrCode(O) + ' ' + DecimalOrBoolean(O));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(O) + ' ' + VariantOrEnumCompat(O) + ' ' + VariantOrChar(O) + ' ' + VariantOrByte(O) + ' ' + VariantOrDuration(O) + ' ' + VariantOrText(O) + ' ' + VariantOrCode(O) + ' ' + VariantOrBoolean(O));
        Observer.Observe('Enum against Char Byte Duration Text Code Boolean',
            EnumOrChar(O) + ' ' + EnumOrByte(O) + ' ' + EnumOrDuration(O) + ' ' + EnumOrText(O) + ' ' + EnumOrCode(O) + ' ' + EnumOrBoolean(O));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code Boolean',
            EnumCompatOrChar(O) + ' ' + EnumCompatOrByte(O) + ' ' + EnumCompatOrDuration(O) + ' ' + EnumCompatOrText(O) + ' ' + EnumCompatOrCode(O) + ' ' + EnumCompatOrBoolean(O));
        Observer.Observe('Char against Text Code Boolean',
            CharOrText(O) + ' ' + CharOrCode(O) + ' ' + CharOrBoolean(O));
        Observer.Observe('Byte against Text Code Boolean',
            ByteOrText(O) + ' ' + ByteOrCode(O) + ' ' + ByteOrBoolean(O));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(O) + ' ' + DurationOrCode(O) + ' ' + DurationOrBoolean(O));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Option Option Option Option Option Option Option Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Enum against Char Byte Duration Text Code Boolean', 'Enum Enum Enum Enum Enum Enum');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code Boolean', 'EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat');
        Observer.Expect('Char against Text Code Boolean', 'Char Char Char');
        Observer.Expect('Byte against Text Code Boolean', 'Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_OptionMember_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
    begin
        Initialize();
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(O::B) + ' ' + OptionOrBigInteger(O::B) + ' ' + OptionOrDecimal(O::B) + ' ' + OptionOrVariant(O::B) + ' ' + OptionOrEnum(O::B) + ' ' + OptionOrEnumCompat(O::B) + ' ' + OptionOrChar(O::B) + ' ' + OptionOrByte(O::B) + ' ' + OptionOrDuration(O::B) + ' ' + OptionOrText(O::B) + ' ' + OptionOrCode(O::B) + ' ' + OptionOrBoolean(O::B));
        Observer.Observe('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrBigInteger(O::B) + ' ' + IntegerOrDecimal(O::B) + ' ' + IntegerOrVariant(O::B) + ' ' + IntegerOrEnum(O::B) + ' ' + IntegerOrEnumCompat(O::B) + ' ' + IntegerOrChar(O::B) + ' ' + IntegerOrByte(O::B) + ' ' + IntegerOrDuration(O::B) + ' ' + IntegerOrText(O::B) + ' ' + IntegerOrCode(O::B) + ' ' + IntegerOrBoolean(O::B));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(O::B) + ' ' + BigIntegerOrVariant(O::B) + ' ' + BigIntegerOrEnum(O::B) + ' ' + BigIntegerOrEnumCompat(O::B) + ' ' + BigIntegerOrChar(O::B) + ' ' + BigIntegerOrByte(O::B) + ' ' + BigIntegerOrDuration(O::B) + ' ' + BigIntegerOrText(O::B) + ' ' + BigIntegerOrCode(O::B) + ' ' + BigIntegerOrBoolean(O::B));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(O::B) + ' ' + DecimalOrEnum(O::B) + ' ' + DecimalOrEnumCompat(O::B) + ' ' + DecimalOrChar(O::B) + ' ' + DecimalOrByte(O::B) + ' ' + DecimalOrDuration(O::B) + ' ' + DecimalOrText(O::B) + ' ' + DecimalOrCode(O::B) + ' ' + DecimalOrBoolean(O::B));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(O::B) + ' ' + VariantOrEnumCompat(O::B) + ' ' + VariantOrChar(O::B) + ' ' + VariantOrByte(O::B) + ' ' + VariantOrDuration(O::B) + ' ' + VariantOrText(O::B) + ' ' + VariantOrCode(O::B) + ' ' + VariantOrBoolean(O::B));
        Observer.Observe('Enum against Char Byte Duration Text Code Boolean',
            EnumOrChar(O::B) + ' ' + EnumOrByte(O::B) + ' ' + EnumOrDuration(O::B) + ' ' + EnumOrText(O::B) + ' ' + EnumOrCode(O::B) + ' ' + EnumOrBoolean(O::B));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code Boolean',
            EnumCompatOrChar(O::B) + ' ' + EnumCompatOrByte(O::B) + ' ' + EnumCompatOrDuration(O::B) + ' ' + EnumCompatOrText(O::B) + ' ' + EnumCompatOrCode(O::B) + ' ' + EnumCompatOrBoolean(O::B));
        Observer.Observe('Char against Text Code Boolean',
            CharOrText(O::B) + ' ' + CharOrCode(O::B) + ' ' + CharOrBoolean(O::B));
        Observer.Observe('Byte against Text Code Boolean',
            ByteOrText(O::B) + ' ' + ByteOrCode(O::B) + ' ' + ByteOrBoolean(O::B));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(O::B) + ' ' + DurationOrCode(O::B) + ' ' + DurationOrBoolean(O::B));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer BigInteger Decimal Variant Option Option Option Option Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Enum against Char Byte Duration Text Code Boolean', 'Enum Enum Enum Enum Enum Enum');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code Boolean', 'EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat');
        Observer.Expect('Char against Text Code Boolean', 'Char Char Char');
        Observer.Expect('Byte against Text Code Boolean', 'Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_IntegerVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Initialize();
        I := 1;
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(I) + ' ' + OptionOrBigInteger(I) + ' ' + OptionOrDecimal(I) + ' ' + OptionOrVariant(I) + ' ' + OptionOrEnum(I) + ' ' + OptionOrEnumCompat(I) + ' ' + OptionOrChar(I) + ' ' + OptionOrByte(I) + ' ' + OptionOrDuration(I) + ' ' + OptionOrText(I) + ' ' + OptionOrCode(I) + ' ' + OptionOrBoolean(I));
        Observer.Observe('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrBigInteger(I) + ' ' + IntegerOrDecimal(I) + ' ' + IntegerOrVariant(I) + ' ' + IntegerOrEnum(I) + ' ' + IntegerOrEnumCompat(I) + ' ' + IntegerOrChar(I) + ' ' + IntegerOrByte(I) + ' ' + IntegerOrDuration(I) + ' ' + IntegerOrText(I) + ' ' + IntegerOrCode(I) + ' ' + IntegerOrBoolean(I));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(I) + ' ' + BigIntegerOrVariant(I) + ' ' + BigIntegerOrEnum(I) + ' ' + BigIntegerOrEnumCompat(I) + ' ' + BigIntegerOrChar(I) + ' ' + BigIntegerOrByte(I) + ' ' + BigIntegerOrDuration(I) + ' ' + BigIntegerOrText(I) + ' ' + BigIntegerOrCode(I) + ' ' + BigIntegerOrBoolean(I));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(I) + ' ' + DecimalOrEnum(I) + ' ' + DecimalOrEnumCompat(I) + ' ' + DecimalOrChar(I) + ' ' + DecimalOrByte(I) + ' ' + DecimalOrDuration(I) + ' ' + DecimalOrText(I) + ' ' + DecimalOrCode(I) + ' ' + DecimalOrBoolean(I));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(I) + ' ' + VariantOrEnumCompat(I) + ' ' + VariantOrChar(I) + ' ' + VariantOrByte(I) + ' ' + VariantOrDuration(I) + ' ' + VariantOrText(I) + ' ' + VariantOrCode(I) + ' ' + VariantOrBoolean(I));
        Observer.Observe('Enum against Char Byte Duration Text Code Boolean',
            EnumOrChar(I) + ' ' + EnumOrByte(I) + ' ' + EnumOrDuration(I) + ' ' + EnumOrText(I) + ' ' + EnumOrCode(I) + ' ' + EnumOrBoolean(I));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code Boolean',
            EnumCompatOrChar(I) + ' ' + EnumCompatOrByte(I) + ' ' + EnumCompatOrDuration(I) + ' ' + EnumCompatOrText(I) + ' ' + EnumCompatOrCode(I) + ' ' + EnumCompatOrBoolean(I));
        Observer.Observe('Char against Text Code Boolean',
            CharOrText(I) + ' ' + CharOrCode(I) + ' ' + CharOrBoolean(I));
        Observer.Observe('Byte against Text Code Boolean',
            ByteOrText(I) + ' ' + ByteOrCode(I) + ' ' + ByteOrBoolean(I));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(I) + ' ' + DurationOrCode(I) + ' ' + DurationOrBoolean(I));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer BigInteger Decimal Variant Option Option Option Option Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Enum against Char Byte Duration Text Code Boolean', 'Enum Enum Enum Enum Enum Enum');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code Boolean', 'EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat');
        Observer.Expect('Char against Text Code Boolean', 'Char Char Char');
        Observer.Expect('Byte against Text Code Boolean', 'Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_IntegerLiteral_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(1) + ' ' + OptionOrBigInteger(1) + ' ' + OptionOrDecimal(1) + ' ' + OptionOrVariant(1) + ' ' + OptionOrEnum(1) + ' ' + OptionOrEnumCompat(1) + ' ' + OptionOrChar(1) + ' ' + OptionOrByte(1) + ' ' + OptionOrDuration(1) + ' ' + OptionOrText(1) + ' ' + OptionOrCode(1) + ' ' + OptionOrBoolean(1));
        Observer.Observe('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrBigInteger(1) + ' ' + IntegerOrDecimal(1) + ' ' + IntegerOrVariant(1) + ' ' + IntegerOrEnum(1) + ' ' + IntegerOrEnumCompat(1) + ' ' + IntegerOrChar(1) + ' ' + IntegerOrByte(1) + ' ' + IntegerOrDuration(1) + ' ' + IntegerOrText(1) + ' ' + IntegerOrCode(1) + ' ' + IntegerOrBoolean(1));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(1) + ' ' + BigIntegerOrVariant(1) + ' ' + BigIntegerOrEnum(1) + ' ' + BigIntegerOrEnumCompat(1) + ' ' + BigIntegerOrChar(1) + ' ' + BigIntegerOrByte(1) + ' ' + BigIntegerOrDuration(1) + ' ' + BigIntegerOrText(1) + ' ' + BigIntegerOrCode(1) + ' ' + BigIntegerOrBoolean(1));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(1) + ' ' + DecimalOrEnum(1) + ' ' + DecimalOrEnumCompat(1) + ' ' + DecimalOrChar(1) + ' ' + DecimalOrByte(1) + ' ' + DecimalOrDuration(1) + ' ' + DecimalOrText(1) + ' ' + DecimalOrCode(1) + ' ' + DecimalOrBoolean(1));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(1) + ' ' + VariantOrEnumCompat(1) + ' ' + VariantOrChar(1) + ' ' + VariantOrByte(1) + ' ' + VariantOrDuration(1) + ' ' + VariantOrText(1) + ' ' + VariantOrCode(1) + ' ' + VariantOrBoolean(1));
        Observer.Observe('Enum against Char Byte Duration Text Code Boolean',
            EnumOrChar(1) + ' ' + EnumOrByte(1) + ' ' + EnumOrDuration(1) + ' ' + EnumOrText(1) + ' ' + EnumOrCode(1) + ' ' + EnumOrBoolean(1));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code Boolean',
            EnumCompatOrChar(1) + ' ' + EnumCompatOrByte(1) + ' ' + EnumCompatOrDuration(1) + ' ' + EnumCompatOrText(1) + ' ' + EnumCompatOrCode(1) + ' ' + EnumCompatOrBoolean(1));
        Observer.Observe('Char against Duration Text Code Boolean',
            CharOrDuration(1) + ' ' + CharOrText(1) + ' ' + CharOrCode(1) + ' ' + CharOrBoolean(1));
        Observer.Observe('Byte against Duration Text Code Boolean',
            ByteOrDuration(1) + ' ' + ByteOrText(1) + ' ' + ByteOrCode(1) + ' ' + ByteOrBoolean(1));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(1) + ' ' + DurationOrCode(1) + ' ' + DurationOrBoolean(1));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer BigInteger Decimal Variant Option Option Char Byte Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger Char Byte BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Char Byte Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Char Byte Variant Variant Variant Variant');
        Observer.Expect('Enum against Char Byte Duration Text Code Boolean', 'Char Byte Enum Enum Enum Enum');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code Boolean', 'Char Byte EnumCompat EnumCompat EnumCompat EnumCompat');
        Observer.Expect('Char against Duration Text Code Boolean', 'Char Char Char Char');
        Observer.Expect('Byte against Duration Text Code Boolean', 'Byte Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_BigIntegerVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        L: BigInteger;
    begin
        Initialize();
        L := 1;
        Observer.Observe('Option against Integer BigInteger Decimal Variant Char Byte Duration Text Code Boolean',
            OptionOrInteger(L) + ' ' + OptionOrBigInteger(L) + ' ' + OptionOrDecimal(L) + ' ' + OptionOrVariant(L) + ' ' + OptionOrChar(L) + ' ' + OptionOrByte(L) + ' ' + OptionOrDuration(L) + ' ' + OptionOrText(L) + ' ' + OptionOrCode(L) + ' ' + OptionOrBoolean(L));
        Observer.Observe('Integer against BigInteger Decimal Variant Text Code Boolean',
            IntegerOrBigInteger(L) + ' ' + IntegerOrDecimal(L) + ' ' + IntegerOrVariant(L) + ' ' + IntegerOrText(L) + ' ' + IntegerOrCode(L) + ' ' + IntegerOrBoolean(L));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(L) + ' ' + BigIntegerOrVariant(L) + ' ' + BigIntegerOrEnum(L) + ' ' + BigIntegerOrEnumCompat(L) + ' ' + BigIntegerOrChar(L) + ' ' + BigIntegerOrByte(L) + ' ' + BigIntegerOrDuration(L) + ' ' + BigIntegerOrText(L) + ' ' + BigIntegerOrCode(L) + ' ' + BigIntegerOrBoolean(L));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(L) + ' ' + DecimalOrEnum(L) + ' ' + DecimalOrEnumCompat(L) + ' ' + DecimalOrChar(L) + ' ' + DecimalOrByte(L) + ' ' + DecimalOrDuration(L) + ' ' + DecimalOrText(L) + ' ' + DecimalOrCode(L) + ' ' + DecimalOrBoolean(L));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(L) + ' ' + VariantOrEnumCompat(L) + ' ' + VariantOrChar(L) + ' ' + VariantOrByte(L) + ' ' + VariantOrDuration(L) + ' ' + VariantOrText(L) + ' ' + VariantOrCode(L) + ' ' + VariantOrBoolean(L));
        Observer.Observe('Char against Text Code Boolean',
            CharOrText(L) + ' ' + CharOrCode(L) + ' ' + CharOrBoolean(L));
        Observer.Observe('Byte against Text Code Boolean',
            ByteOrText(L) + ' ' + ByteOrCode(L) + ' ' + ByteOrBoolean(L));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(L) + ' ' + DurationOrCode(L) + ' ' + DurationOrBoolean(L));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Char Byte Duration Text Code Boolean', 'Option BigInteger Decimal Variant Option Option Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Text Code Boolean', 'BigInteger Decimal Variant Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Char against Text Code Boolean', 'Char Char Char');
        Observer.Expect('Byte against Text Code Boolean', 'Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_DecimalVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
    begin
        Initialize();
        D := 1;
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(D) + ' ' + OptionOrBigInteger(D) + ' ' + OptionOrDecimal(D) + ' ' + OptionOrVariant(D) + ' ' + OptionOrEnum(D) + ' ' + OptionOrEnumCompat(D) + ' ' + OptionOrChar(D) + ' ' + OptionOrByte(D) + ' ' + OptionOrDuration(D) + ' ' + OptionOrText(D) + ' ' + OptionOrCode(D) + ' ' + OptionOrBoolean(D));
        Observer.Observe('Integer against Decimal Variant Enum EnumCompat Text Code Boolean',
            IntegerOrDecimal(D) + ' ' + IntegerOrVariant(D) + ' ' + IntegerOrEnum(D) + ' ' + IntegerOrEnumCompat(D) + ' ' + IntegerOrText(D) + ' ' + IntegerOrCode(D) + ' ' + IntegerOrBoolean(D));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Text Code Boolean',
            BigIntegerOrDecimal(D) + ' ' + BigIntegerOrVariant(D) + ' ' + BigIntegerOrEnum(D) + ' ' + BigIntegerOrEnumCompat(D) + ' ' + BigIntegerOrText(D) + ' ' + BigIntegerOrCode(D) + ' ' + BigIntegerOrBoolean(D));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(D) + ' ' + DecimalOrEnum(D) + ' ' + DecimalOrEnumCompat(D) + ' ' + DecimalOrChar(D) + ' ' + DecimalOrByte(D) + ' ' + DecimalOrDuration(D) + ' ' + DecimalOrText(D) + ' ' + DecimalOrCode(D) + ' ' + DecimalOrBoolean(D));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(D) + ' ' + VariantOrEnumCompat(D) + ' ' + VariantOrChar(D) + ' ' + VariantOrByte(D) + ' ' + VariantOrDuration(D) + ' ' + VariantOrText(D) + ' ' + VariantOrCode(D) + ' ' + VariantOrBoolean(D));
        Observer.Observe('Enum against Char Byte Duration',
            EnumOrChar(D) + ' ' + EnumOrByte(D) + ' ' + EnumOrDuration(D));
        Observer.Observe('EnumCompat against Char Byte Duration',
            EnumCompatOrChar(D) + ' ' + EnumCompatOrByte(D) + ' ' + EnumCompatOrDuration(D));
        Observer.Observe('Char against Text Code Boolean',
            CharOrText(D) + ' ' + CharOrCode(D) + ' ' + CharOrBoolean(D));
        Observer.Observe('Byte against Text Code Boolean',
            ByteOrText(D) + ' ' + ByteOrCode(D) + ' ' + ByteOrBoolean(D));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(D) + ' ' + DurationOrCode(D) + ' ' + DurationOrBoolean(D));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Option Option Decimal Variant Option Option Option Option Option Option Option Option');
        Observer.Expect('Integer against Decimal Variant Enum EnumCompat Text Code Boolean', 'Decimal Variant Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Text Code Boolean', 'Decimal Variant BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Enum against Char Byte Duration', 'Char Byte Duration');
        Observer.Expect('EnumCompat against Char Byte Duration', 'Char Byte Duration');
        Observer.Expect('Char against Text Code Boolean', 'Char Char Char');
        Observer.Expect('Byte against Text Code Boolean', 'Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_CharVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
    begin
        Initialize();
        C := 'A';
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(C) + ' ' + OptionOrBigInteger(C) + ' ' + OptionOrDecimal(C) + ' ' + OptionOrVariant(C) + ' ' + OptionOrEnum(C) + ' ' + OptionOrEnumCompat(C) + ' ' + OptionOrChar(C) + ' ' + OptionOrByte(C) + ' ' + OptionOrDuration(C) + ' ' + OptionOrText(C) + ' ' + OptionOrCode(C) + ' ' + OptionOrBoolean(C));
        Observer.Observe('Integer against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrDecimal(C) + ' ' + IntegerOrVariant(C) + ' ' + IntegerOrEnum(C) + ' ' + IntegerOrEnumCompat(C) + ' ' + IntegerOrChar(C) + ' ' + IntegerOrByte(C) + ' ' + IntegerOrDuration(C) + ' ' + IntegerOrText(C) + ' ' + IntegerOrCode(C) + ' ' + IntegerOrBoolean(C));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(C) + ' ' + BigIntegerOrVariant(C) + ' ' + BigIntegerOrEnum(C) + ' ' + BigIntegerOrEnumCompat(C) + ' ' + BigIntegerOrChar(C) + ' ' + BigIntegerOrByte(C) + ' ' + BigIntegerOrDuration(C) + ' ' + BigIntegerOrText(C) + ' ' + BigIntegerOrCode(C) + ' ' + BigIntegerOrBoolean(C));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(C) + ' ' + DecimalOrEnum(C) + ' ' + DecimalOrEnumCompat(C) + ' ' + DecimalOrChar(C) + ' ' + DecimalOrByte(C) + ' ' + DecimalOrDuration(C) + ' ' + DecimalOrText(C) + ' ' + DecimalOrCode(C) + ' ' + DecimalOrBoolean(C));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(C) + ' ' + VariantOrEnumCompat(C) + ' ' + VariantOrChar(C) + ' ' + VariantOrByte(C) + ' ' + VariantOrDuration(C) + ' ' + VariantOrText(C) + ' ' + VariantOrCode(C) + ' ' + VariantOrBoolean(C));
        Observer.Observe('Enum against Char Byte Duration Text Code',
            EnumOrChar(C) + ' ' + EnumOrByte(C) + ' ' + EnumOrDuration(C) + ' ' + EnumOrText(C) + ' ' + EnumOrCode(C));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code',
            EnumCompatOrChar(C) + ' ' + EnumCompatOrByte(C) + ' ' + EnumCompatOrDuration(C) + ' ' + EnumCompatOrText(C) + ' ' + EnumCompatOrCode(C));
        Observer.Observe('Char against Byte Duration Text Code Boolean',
            CharOrByte(C) + ' ' + CharOrDuration(C) + ' ' + CharOrText(C) + ' ' + CharOrCode(C) + ' ' + CharOrBoolean(C));
        Observer.Observe('Byte against Text Code Boolean',
            ByteOrText(C) + ' ' + ByteOrCode(C) + ' ' + ByteOrBoolean(C));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(C) + ' ' + DurationOrCode(C) + ' ' + DurationOrBoolean(C));
        Observer.Observe('Text against Boolean',
            TextOrBoolean(C));
        Observer.Observe('Code against Boolean',
            CodeOrBoolean(C));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer BigInteger Decimal Variant Option Option Char Option Option Text Code Option');
        Observer.Expect('Integer against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer Char Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger Char BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Char Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Char Variant Variant Text Code Variant');
        Observer.Expect('Enum against Char Byte Duration Text Code', 'Char Byte Duration Text Code');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code', 'Char Byte Duration Text Code');
        Observer.Expect('Char against Byte Duration Text Code Boolean', 'Char Char Char Char Char');
        Observer.Expect('Byte against Text Code Boolean', 'Text Code Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Text Code Duration');
        Observer.Expect('Text against Boolean', 'Text');
        Observer.Expect('Code against Boolean', 'Code');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_ByteVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        Y: Byte;
    begin
        Initialize();
        Y := 1;
        Observer.Observe('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(Y) + ' ' + OptionOrBigInteger(Y) + ' ' + OptionOrDecimal(Y) + ' ' + OptionOrVariant(Y) + ' ' + OptionOrEnum(Y) + ' ' + OptionOrEnumCompat(Y) + ' ' + OptionOrChar(Y) + ' ' + OptionOrByte(Y) + ' ' + OptionOrDuration(Y) + ' ' + OptionOrText(Y) + ' ' + OptionOrCode(Y) + ' ' + OptionOrBoolean(Y));
        Observer.Observe('Integer against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrDecimal(Y) + ' ' + IntegerOrVariant(Y) + ' ' + IntegerOrEnum(Y) + ' ' + IntegerOrEnumCompat(Y) + ' ' + IntegerOrChar(Y) + ' ' + IntegerOrByte(Y) + ' ' + IntegerOrDuration(Y) + ' ' + IntegerOrText(Y) + ' ' + IntegerOrCode(Y) + ' ' + IntegerOrBoolean(Y));
        Observer.Observe('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            BigIntegerOrDecimal(Y) + ' ' + BigIntegerOrVariant(Y) + ' ' + BigIntegerOrEnum(Y) + ' ' + BigIntegerOrEnumCompat(Y) + ' ' + BigIntegerOrChar(Y) + ' ' + BigIntegerOrByte(Y) + ' ' + BigIntegerOrDuration(Y) + ' ' + BigIntegerOrText(Y) + ' ' + BigIntegerOrCode(Y) + ' ' + BigIntegerOrBoolean(Y));
        Observer.Observe('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            DecimalOrVariant(Y) + ' ' + DecimalOrEnum(Y) + ' ' + DecimalOrEnumCompat(Y) + ' ' + DecimalOrChar(Y) + ' ' + DecimalOrByte(Y) + ' ' + DecimalOrDuration(Y) + ' ' + DecimalOrText(Y) + ' ' + DecimalOrCode(Y) + ' ' + DecimalOrBoolean(Y));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(Y) + ' ' + VariantOrEnumCompat(Y) + ' ' + VariantOrChar(Y) + ' ' + VariantOrByte(Y) + ' ' + VariantOrDuration(Y) + ' ' + VariantOrText(Y) + ' ' + VariantOrCode(Y) + ' ' + VariantOrBoolean(Y));
        Observer.Observe('Enum against Char Byte Duration',
            EnumOrChar(Y) + ' ' + EnumOrByte(Y) + ' ' + EnumOrDuration(Y));
        Observer.Observe('EnumCompat against Char Byte Duration',
            EnumCompatOrChar(Y) + ' ' + EnumCompatOrByte(Y) + ' ' + EnumCompatOrDuration(Y));
        Observer.Observe('Char against Byte Duration Text Code Boolean',
            CharOrByte(Y) + ' ' + CharOrDuration(Y) + ' ' + CharOrText(Y) + ' ' + CharOrCode(Y) + ' ' + CharOrBoolean(Y));
        Observer.Observe('Byte against Duration Text Code Boolean',
            ByteOrDuration(Y) + ' ' + ByteOrText(Y) + ' ' + ByteOrCode(Y) + ' ' + ByteOrBoolean(Y));
        Observer.Observe('Duration against Text Code Boolean',
            DurationOrText(Y) + ' ' + DurationOrCode(Y) + ' ' + DurationOrBoolean(Y));
        Observer.Expect('Option against Integer BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer BigInteger Decimal Variant Option Option Char Byte Option Option Option Option');
        Observer.Expect('Integer against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer Integer Byte Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'BigInteger BigInteger BigInteger BigInteger BigInteger Byte BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('Decimal against Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Decimal Decimal Decimal Decimal Byte Decimal Decimal Decimal Decimal');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant Variant Variant Byte Variant Variant Variant Variant');
        Observer.Expect('Enum against Char Byte Duration', 'Char Byte Duration');
        Observer.Expect('EnumCompat against Char Byte Duration', 'Char Byte Duration');
        Observer.Expect('Char against Byte Duration Text Code Boolean', 'Byte Char Char Char Char');
        Observer.Expect('Byte against Duration Text Code Boolean', 'Byte Byte Byte Byte');
        Observer.Expect('Duration against Text Code Boolean', 'Duration Duration Duration');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_EnumVariable_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT BB Enum A";
    begin
        Initialize();
        E := E::One;
        Observer.Observe('Option against Integer Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(E) + ' ' + OptionOrDecimal(E) + ' ' + OptionOrVariant(E) + ' ' + OptionOrEnum(E) + ' ' + OptionOrEnumCompat(E) + ' ' + OptionOrChar(E) + ' ' + OptionOrByte(E) + ' ' + OptionOrDuration(E) + ' ' + OptionOrText(E) + ' ' + OptionOrCode(E) + ' ' + OptionOrBoolean(E));
        Observer.Observe('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrBigInteger(E) + ' ' + IntegerOrDecimal(E) + ' ' + IntegerOrVariant(E) + ' ' + IntegerOrEnum(E) + ' ' + IntegerOrEnumCompat(E) + ' ' + IntegerOrChar(E) + ' ' + IntegerOrByte(E) + ' ' + IntegerOrDuration(E) + ' ' + IntegerOrText(E) + ' ' + IntegerOrCode(E) + ' ' + IntegerOrBoolean(E));
        Observer.Observe('BigInteger against Variant Enum EnumCompat',
            BigIntegerOrVariant(E) + ' ' + BigIntegerOrEnum(E) + ' ' + BigIntegerOrEnumCompat(E));
        Observer.Observe('Decimal against Variant Enum EnumCompat',
            DecimalOrVariant(E) + ' ' + DecimalOrEnum(E) + ' ' + DecimalOrEnumCompat(E));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(E) + ' ' + VariantOrEnumCompat(E) + ' ' + VariantOrChar(E) + ' ' + VariantOrByte(E) + ' ' + VariantOrDuration(E) + ' ' + VariantOrText(E) + ' ' + VariantOrCode(E) + ' ' + VariantOrBoolean(E));
        Observer.Observe('Enum against EnumCompat Char Byte Duration Text Code Boolean',
            EnumOrEnumCompat(E) + ' ' + EnumOrChar(E) + ' ' + EnumOrByte(E) + ' ' + EnumOrDuration(E) + ' ' + EnumOrText(E) + ' ' + EnumOrCode(E) + ' ' + EnumOrBoolean(E));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code Boolean',
            EnumCompatOrChar(E) + ' ' + EnumCompatOrByte(E) + ' ' + EnumCompatOrDuration(E) + ' ' + EnumCompatOrText(E) + ' ' + EnumCompatOrCode(E) + ' ' + EnumCompatOrBoolean(E));
        Observer.Expect('Option against Integer Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Option Variant Enum EnumCompat Option Option Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Enum Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Variant Enum EnumCompat', 'Variant Enum EnumCompat');
        Observer.Expect('Decimal against Variant Enum EnumCompat', 'Variant Enum EnumCompat');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Enum EnumCompat Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Enum against EnumCompat Char Byte Duration Text Code Boolean', 'Enum Enum Enum Enum Enum Enum Enum');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code Boolean', 'EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_EnumWithAssignmentCompatibility_EveryPairOfTypes()
    var
        Observer: Codeunit "Probe Observer";
        EC: Enum "LT BB Enum B";
    begin
        Initialize();
        EC := EC::One;
        Observer.Observe('Option against Integer Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            OptionOrInteger(EC) + ' ' + OptionOrDecimal(EC) + ' ' + OptionOrVariant(EC) + ' ' + OptionOrEnum(EC) + ' ' + OptionOrEnumCompat(EC) + ' ' + OptionOrChar(EC) + ' ' + OptionOrByte(EC) + ' ' + OptionOrDuration(EC) + ' ' + OptionOrText(EC) + ' ' + OptionOrCode(EC) + ' ' + OptionOrBoolean(EC));
        Observer.Observe('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean',
            IntegerOrBigInteger(EC) + ' ' + IntegerOrDecimal(EC) + ' ' + IntegerOrVariant(EC) + ' ' + IntegerOrEnum(EC) + ' ' + IntegerOrEnumCompat(EC) + ' ' + IntegerOrChar(EC) + ' ' + IntegerOrByte(EC) + ' ' + IntegerOrDuration(EC) + ' ' + IntegerOrText(EC) + ' ' + IntegerOrCode(EC) + ' ' + IntegerOrBoolean(EC));
        Observer.Observe('BigInteger against Variant EnumCompat',
            BigIntegerOrVariant(EC) + ' ' + BigIntegerOrEnumCompat(EC));
        Observer.Observe('Decimal against Variant EnumCompat',
            DecimalOrVariant(EC) + ' ' + DecimalOrEnumCompat(EC));
        Observer.Observe('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean',
            VariantOrEnum(EC) + ' ' + VariantOrEnumCompat(EC) + ' ' + VariantOrChar(EC) + ' ' + VariantOrByte(EC) + ' ' + VariantOrDuration(EC) + ' ' + VariantOrText(EC) + ' ' + VariantOrCode(EC) + ' ' + VariantOrBoolean(EC));
        Observer.Observe('Enum against EnumCompat',
            EnumOrEnumCompat(EC));
        Observer.Observe('EnumCompat against Char Byte Duration Text Code Boolean',
            EnumCompatOrChar(EC) + ' ' + EnumCompatOrByte(EC) + ' ' + EnumCompatOrDuration(EC) + ' ' + EnumCompatOrText(EC) + ' ' + EnumCompatOrCode(EC) + ' ' + EnumCompatOrBoolean(EC));
        Observer.Expect('Option against Integer Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Option Variant Option EnumCompat Option Option Option Option Option Option');
        Observer.Expect('Integer against BigInteger Decimal Variant Enum EnumCompat Char Byte Duration Text Code Boolean', 'Integer Integer Integer Integer EnumCompat Integer Integer Integer Integer Integer Integer');
        Observer.Expect('BigInteger against Variant EnumCompat', 'Variant EnumCompat');
        Observer.Expect('Decimal against Variant EnumCompat', 'Variant EnumCompat');
        Observer.Expect('Variant against Enum EnumCompat Char Byte Duration Text Code Boolean', 'Variant EnumCompat Variant Variant Variant Variant Variant Variant');
        Observer.Expect('Enum against EnumCompat', 'EnumCompat');
        Observer.Expect('EnumCompat against Char Byte Duration Text Code Boolean', 'EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat EnumCompat');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_OptionAgainstInteger_EveryOptionArgument()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
        A: array[2] of Option A,B;
        Bare: Option;
        Row: Record "ALT Universal";
    begin
        Initialize();
        Observer.Observe('bare Option variable', OptionOrInteger(Bare));
        Observer.Observe('global', OptionOrInteger(GlobalOption) + ' ' + BareOrInteger(GlobalOption));
        Observer.Observe('array element', OptionOrInteger(A[1]) + ' ' + BareOrInteger(A[1]));
        Observer.Observe('field', OptionOrInteger(Row."Option Field") + ' ' + BareOrInteger(Row."Option Field"));
        Observer.Observe('field member', OptionOrInteger(Row."Option Field"::Active) + ' ' + BareOrInteger(Row."Option Field"::Active));
        Observer.Observe('function result', OptionOrInteger(OptionResult()) + ' ' + BareOrInteger(OptionResult()));
        Observer.Observe('in parentheses', OptionOrInteger((O)) + ' ' + BareOrInteger((O)));
        Observer.Observe('member in parentheses', OptionOrInteger((O::B)) + ' ' + BareOrInteger((O::B)));
        Observer.Observe('ternary', OptionOrInteger((true ? O : GlobalOption)) + ' ' + BareOrInteger((true ? O : GlobalOption)));
        Observer.Observe('by-value parameter', ThroughValue(O));
        Observer.Observe('var parameter', ThroughVar(O));
        Observer.Expect('bare Option variable', 'Integer');
        Observer.Expect('global', 'Integer Integer');
        Observer.Expect('array element', 'Integer Integer');
        Observer.Expect('field', 'Integer Integer');
        Observer.Expect('field member', 'Integer Integer');
        Observer.Expect('function result', 'Integer Integer');
        Observer.Expect('in parentheses', 'Integer Integer');
        Observer.Expect('member in parentheses', 'Integer Integer');
        Observer.Expect('ternary', 'Integer Integer');
        Observer.Expect('by-value parameter', 'Integer');
        Observer.Expect('var parameter', 'Integer');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_OptionAgainstInteger_EveryHolder()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
        N: Integer;
        Host: Codeunit "LANG Overload Order Host";
        I: Interface "LANG Overload Order Both";
        Ext: Interface "LANG Overload Order Wider";
    begin
        Initialize();
        I := Host;
        Observer.Observe('own procedure', IntegerFirst(O) + ' ' + IntegerFirst(O::B) + ' ' + IntegerFirst(N) + ' ' + IntegerFirst(1));
        Observer.Observe('codeunit', Host.Pick(O) + ' ' + Host.Pick(O::B) + ' ' + Host.Pick(N) + ' ' + Host.Pick(1));
        Observer.Observe('interface', I.Pick(O) + ' ' + I.Pick(O::B) + ' ' + I.Pick(N) + ' ' + I.Pick(1));
        Ext := Host;
        Observer.Observe('interface, base with one member', Ext.Pick(O) + ' ' + Ext.Pick(O::B) + ' ' + Ext.Pick(N) + ' ' + Ext.Pick(1));
        Observer.Expect('own procedure', 'Integer Integer Integer Integer');
        Observer.Expect('codeunit', 'Integer Integer Integer Integer');
        Observer.Expect('interface', 'Integer Integer Integer Integer');
        Observer.Expect('interface, base with one member', 'Integer Integer Integer Integer');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_OptionVariable_VarParameters()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
    begin
        Initialize();
        Observer.Observe('var Option against Integer', VarOptionOrInteger(O));
        Observer.Observe('var Option against BigInteger', VarOptionOrBigInteger(O));
        Observer.Observe('var Option against Decimal', VarOptionOrDecimal(O));
        Observer.Observe('var Option against Variant', VarOptionOrVariant(O));
        Observer.Observe('var Option against Enum', VarOptionOrEnum(O));
        Observer.Observe('var Option against EnumCompat', VarOptionOrEnumCompat(O));
        Observer.Observe('var Option against Char', VarOptionOrChar(O));
        Observer.Observe('var Option against Byte', VarOptionOrByte(O));
        Observer.Observe('var Option against Duration', VarOptionOrDuration(O));
        Observer.Observe('var Option against Text', VarOptionOrText(O));
        Observer.Observe('var Option against Code', VarOptionOrCode(O));
        Observer.Observe('var Option against Boolean', VarOptionOrBoolean(O));
        Observer.Observe('Option against var Integer', OptionOrVarInteger(O));
        Observer.Observe('Option against var BigInteger', OptionOrVarBigInteger(O));
        Observer.Observe('Option against var Decimal', OptionOrVarDecimal(O));
        Observer.Observe('Option against var Variant', OptionOrVarVariant(O));
        Observer.Observe('Option against var Char', OptionOrVarChar(O));
        Observer.Observe('Option against var Byte', OptionOrVarByte(O));
        Observer.Observe('Option against var Duration', OptionOrVarDuration(O));
        Observer.Observe('Option against var Text', OptionOrVarText(O));
        Observer.Observe('Option against var Code', OptionOrVarCode(O));
        Observer.Observe('Option against var Boolean', OptionOrVarBoolean(O));
        Observer.Expect('var Option against Integer', 'Integer');
        Observer.Expect('var Option against BigInteger', 'Option');
        Observer.Expect('var Option against Decimal', 'Option');
        Observer.Expect('var Option against Variant', 'Option');
        Observer.Expect('var Option against Enum', 'Option');
        Observer.Expect('var Option against EnumCompat', 'Option');
        Observer.Expect('var Option against Char', 'Option');
        Observer.Expect('var Option against Byte', 'Option');
        Observer.Expect('var Option against Duration', 'Option');
        Observer.Expect('var Option against Text', 'Option');
        Observer.Expect('var Option against Code', 'Option');
        Observer.Expect('var Option against Boolean', 'Option');
        Observer.Expect('Option against var Integer', 'Option');
        Observer.Expect('Option against var BigInteger', 'Option');
        Observer.Expect('Option against var Decimal', 'Option');
        Observer.Expect('Option against var Variant', 'Option');
        Observer.Expect('Option against var Char', 'Option');
        Observer.Expect('Option against var Byte', 'Option');
        Observer.Expect('Option against var Duration', 'Option');
        Observer.Expect('Option against var Text', 'Option');
        Observer.Expect('Option against var Code', 'Option');
        Observer.Expect('Option against var Boolean', 'Option');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_ThreeOverloads()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
        I: Integer;
        D: Decimal;
        Y: Byte;
    begin
        Initialize();
        Observer.Observe('Option Integer BigInteger', OfOptionIntegerBigInteger(O) + ' ' + OfOptionIntegerBigInteger(O::B) + ' ' + OfOptionIntegerBigInteger(I) + ' ' + OfOptionIntegerBigInteger(D));
        Observer.Observe('Option BigInteger Decimal', OfOptionBigIntegerDecimal(O) + ' ' + OfOptionBigIntegerDecimal(O::B) + ' ' + OfOptionBigIntegerDecimal(I) + ' ' + OfOptionBigIntegerDecimal(D) + ' ' + OfOptionBigIntegerDecimal(Y));
        Observer.Observe('Option Decimal Variant', OfOptionDecimalVariant(O) + ' ' + OfOptionDecimalVariant(O::B) + ' ' + OfOptionDecimalVariant(I) + ' ' + OfOptionDecimalVariant(D) + ' ' + OfOptionDecimalVariant(Y));
        Observer.Observe('Option Char Enum', OfOptionCharEnum(O) + ' ' + OfOptionCharEnum(O::B) + ' ' + OfOptionCharEnum(I) + ' ' + OfOptionCharEnum(D) + ' ' + OfOptionCharEnum(Y));
        Observer.Expect('Option Integer BigInteger', 'Integer Integer Integer Option');
        Observer.Expect('Option BigInteger Decimal', 'Option BigInteger BigInteger Decimal BigInteger');
        Observer.Expect('Option Decimal Variant', 'Option Decimal Decimal Decimal Decimal');
        Observer.Expect('Option Char Enum', 'Option Option Option Option Char');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_TwoParameters()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
    begin
        Initialize();
        Observer.Observe('SameSecond', SameSecond(O, 'x'));
        Observer.Observe('BothEarlier', BothEarlier(O, O));
        Observer.Observe('OneEarlierOneEqual', OneEarlierOneEqual(O, O));
        Observer.Observe('MemberAndVariable', MemberAndVariable(O::B, O));
        Observer.Observe('OneDoesNotFit', OneDoesNotFit(O, O));
        Observer.Expect('SameSecond', 'second');
        Observer.Expect('BothEarlier', 'second');
        Observer.Expect('OneEarlierOneEqual', 'second');
        Observer.Expect('MemberAndVariable', 'first');
        Observer.Expect('OneDoesNotFit', 'second');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_AmongOtherTypes()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
        I: Integer;
        L: BigInteger;
        D: Decimal;
        C: Char;
        Y: Byte;
        E: Enum "LT BB Enum A";
    begin
        Initialize();
        Observer.Observe('Option', AmongOtherTypes(O));
        Observer.Observe('option member', AmongOtherTypes(O::B));
        Observer.Observe('Integer', AmongOtherTypes(I));
        Observer.Observe('Integer literal', AmongOtherTypes(1));
        Observer.Observe('BigInteger', AmongOtherTypes(L));
        Observer.Observe('Decimal', AmongOtherTypes(D));
        Observer.Observe('Char', AmongOtherTypes(C));
        Observer.Observe('Byte', AmongOtherTypes(Y));
        Observer.Observe('Enum', AmongOtherTypes(E));
        Observer.Expect('Option', 'Integer');
        Observer.Expect('option member', 'Integer');
        Observer.Expect('Integer', 'Integer');
        Observer.Expect('Integer literal', 'Integer');
        Observer.Expect('BigInteger', 'Option');
        Observer.Expect('Decimal', 'Option');
        Observer.Expect('Char', 'Integer');
        Observer.Expect('Byte', 'Integer');
        Observer.Expect('Enum', 'Integer');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_IntegerLiteral_LimitsOfByteAndChar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('BigInteger against Byte: 0 255 256', BigIntegerOrByte(0) + ' ' + BigIntegerOrByte(255) + ' ' + BigIntegerOrByte(256));
        Observer.Observe('BigInteger against Char: 0 256 32767 32768 65535', BigIntegerOrChar(0) + ' ' + BigIntegerOrChar(256) + ' ' + BigIntegerOrChar(32767) + ' ' + BigIntegerOrChar(32768) + ' ' + BigIntegerOrChar(65535));
        Observer.Observe('Option against Byte: 255 256', OptionOrByte(255) + ' ' + OptionOrByte(256));
        Observer.Observe('Option against Char: 32767 32768', OptionOrChar(32767) + ' ' + OptionOrChar(32768));
        Observer.Expect('BigInteger against Byte: 0 255 256', 'Byte Byte BigInteger');
        Observer.Expect('BigInteger against Char: 0 256 32767 32768 65535', 'Char Char Char BigInteger BigInteger');
        Observer.Expect('Option against Byte: 255 256', 'Byte Option');
        Observer.Expect('Option against Char: 32767 32768', 'Char Option');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_FiveParameters()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B;
        L: BigInteger;
    begin
        Initialize();
        Observer.Observe('Two earlier, three equal', FiveParameters(O, O, 'x', O, L));
        Observer.Observe('With an option member', FiveParameters(O, O, 'x', O::B, L));
        Observer.Expect('Two earlier, three equal', 'second');
        Observer.Expect('With an option member', 'second');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_RestrictedOverload_EveryCaller()
    var
        Observer: Codeunit "Probe Observer";
        Host: Codeunit "LANG Overload Order Host";
        Row: Record "LANG Overload Order Row";
        Pag: Page "LANG Overload Order Page";
        O: Option A,B;
        I: Integer;
    begin
        Initialize();
        Observer.Observe('codeunit, local: from outside', Host.WithLocal(O) + ' ' + Host.WithLocal(O::B) + ' ' + Host.WithLocal(I));
        Observer.Observe('codeunit, local: bare, this, variable', Host.Inside('local'));
        Observer.Observe('codeunit, internal: from outside', Host.WithInternal(O) + ' ' + Host.WithInternal(O::B) + ' ' + Host.WithInternal(I));
        Observer.Observe('codeunit, internal: bare, this, variable', Host.Inside('internal'));
        Observer.Observe('table, local: from outside', Row.WithLocal(O) + ' ' + Row.WithLocal(O::B) + ' ' + Row.WithLocal(I));
        Observer.Observe('page, local: from outside', Pag.WithLocal(O) + ' ' + Pag.WithLocal(O::B) + ' ' + Pag.WithLocal(I));
        Observer.Observe('table, local: bare, this, Rec, variable', Row.Inside('local'));
        Observer.Observe('table, local: extension, bare, Rec, variable', Row.InsideExtension('local'));
        Observer.Observe('table, protected: from outside', Row.WithProtected(O) + ' ' + Row.WithProtected(O::B) + ' ' + Row.WithProtected(I));
        Observer.Observe('page, protected: from outside', Pag.WithProtected(O) + ' ' + Pag.WithProtected(O::B) + ' ' + Pag.WithProtected(I));
        Observer.Observe('table, protected: bare, this, Rec, variable', Row.Inside('protected'));
        Observer.Observe('table, protected: extension, bare, Rec, variable', Row.InsideExtension('protected'));
        Observer.Observe('table, internal: from outside', Row.WithInternal(O) + ' ' + Row.WithInternal(O::B) + ' ' + Row.WithInternal(I));
        Observer.Observe('page, internal: from outside', Pag.WithInternal(O) + ' ' + Pag.WithInternal(O::B) + ' ' + Pag.WithInternal(I));
        Observer.Observe('table, internal: bare, this, Rec, variable', Row.Inside('internal'));
        Observer.Observe('table, internal: extension, bare, Rec, variable', Row.InsideExtension('internal'));
        Observer.Expect('codeunit, local: from outside', 'public public public');
        Observer.Expect('codeunit, local: bare, this, variable', 'local local local local local local public public public');
        Observer.Expect('codeunit, internal: from outside', 'internal internal internal');
        Observer.Expect('codeunit, internal: bare, this, variable', 'internal internal internal internal internal internal internal internal internal');
        Observer.Expect('table, local: from outside', 'public public public');
        Observer.Expect('page, local: from outside', 'public public public');
        Observer.Expect('table, local: bare, this, Rec, variable', 'local local local local local local public public public public public public');
        Observer.Expect('table, local: extension, bare, Rec, variable', 'public public public public public public public public public');
        Observer.Expect('table, protected: from outside', 'public public public');
        Observer.Expect('page, protected: from outside', 'public public public');
        Observer.Expect('table, protected: bare, this, Rec, variable', 'protected protected protected protected protected protected protected protected protected protected protected protected');
        Observer.Expect('table, protected: extension, bare, Rec, variable', 'protected protected protected protected protected protected protected protected protected');
        Observer.Expect('table, internal: from outside', 'internal internal internal');
        Observer.Expect('page, internal: from outside', 'internal internal internal');
        Observer.Expect('table, internal: bare, this, Rec, variable', 'internal internal internal internal internal internal internal internal internal internal internal internal');
        Observer.Expect('table, internal: extension, bare, Rec, variable', 'internal internal internal internal internal internal internal internal internal');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_EnumThatImplementsAnInterface()
    var
        Observer: Codeunit "Probe Observer";
        K: Enum "LANG Overload Order Kind";
    begin
        Initialize();
        Observer.Observe('Interface against Integer', InterfaceOrInteger(K) + ' ' + InterfaceOrInteger(K::B));
        Observer.Observe('Interface against OwnEnum', InterfaceOrOwnEnum(K) + ' ' + InterfaceOrOwnEnum(K::B));
        Observer.Observe('Interface against OtherEnum', InterfaceOrOtherEnum(K) + ' ' + InterfaceOrOtherEnum(K::B));
        Observer.Observe('Interface against Variant', InterfaceOrVariant(K) + ' ' + InterfaceOrVariant(K::B));
        Observer.Observe('Interface against Option', InterfaceOrOption(K) + ' ' + InterfaceOrOption(K::B));
        Observer.Observe('Interface against Decimal', InterfaceOrDecimal(K) + ' ' + InterfaceOrDecimal(K::B));
        Observer.Observe('Interface against Text', InterfaceOrText(K) + ' ' + InterfaceOrText(K::B));
        Observer.Observe('Interface it does not implement against Variant', VariantOrBase(K) + ' ' + VariantOrBase(K::B));
        Observer.Expect('Interface against Integer', 'Integer Integer');
        Observer.Expect('Interface against OwnEnum', 'Kind Kind');
        Observer.Expect('Interface against OtherEnum', 'EnumCompat EnumCompat');
        Observer.Expect('Interface against Variant', 'Interface Interface');
        Observer.Expect('Interface against Option', 'Interface Interface');
        Observer.Expect('Interface against Decimal', 'Interface Interface');
        Observer.Expect('Interface against Text', 'Interface Interface');
        Observer.Expect('Interface it does not implement against Variant', 'Variant Variant');
        Observer.Verify();
    end;

    local procedure InterfaceOrInteger(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure InterfaceOrOwnEnum(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrOwnEnum(P: Enum "LANG Overload Order Kind"): Text
    begin
        exit('Kind');
    end;

    local procedure InterfaceOrOtherEnum(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrOtherEnum(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure InterfaceOrVariant(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure InterfaceOrOption(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrOption(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure InterfaceOrDecimal(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure InterfaceOrText(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure InterfaceOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure VariantOrBase(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrBase(P: Interface "LANG Overload Order Base"): Text
    begin
        exit('Interface');
    end;

    local procedure FiveParameters(P1: Option C,D; P2: Option C,D; P3: Text; P4: Option C,D; P5: Decimal): Text
    begin
        exit('first');
    end;

    local procedure FiveParameters(P1: Integer; P2: Option C,D; P3: Text; P4: Integer; P5: Decimal): Text
    begin
        exit('second');
    end;

    local procedure OptionOrInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure OptionOrBigInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrBigInteger(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure OptionOrDecimal(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure OptionOrVariant(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure OptionOrEnum(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure OptionOrEnumCompat(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure OptionOrChar(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure OptionOrByte(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure OptionOrDuration(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure OptionOrText(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure OptionOrCode(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure OptionOrBoolean(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure IntegerOrBigInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrBigInteger(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure IntegerOrDecimal(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure IntegerOrVariant(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure IntegerOrEnum(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure IntegerOrEnumCompat(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure IntegerOrChar(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure IntegerOrByte(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure IntegerOrDuration(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure IntegerOrText(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure IntegerOrCode(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure IntegerOrBoolean(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure BigIntegerOrDecimal(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure BigIntegerOrVariant(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure BigIntegerOrEnum(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure BigIntegerOrEnumCompat(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure BigIntegerOrChar(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure BigIntegerOrByte(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure BigIntegerOrDuration(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure BigIntegerOrText(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure BigIntegerOrCode(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure BigIntegerOrBoolean(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure DecimalOrVariant(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure DecimalOrEnum(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure DecimalOrEnumCompat(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure DecimalOrChar(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure DecimalOrByte(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure DecimalOrDuration(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure DecimalOrText(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure DecimalOrCode(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure DecimalOrBoolean(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure VariantOrEnum(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure VariantOrEnumCompat(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure VariantOrChar(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure VariantOrByte(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure VariantOrDuration(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure VariantOrText(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure VariantOrCode(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure VariantOrBoolean(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VariantOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure EnumOrEnumCompat(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumOrChar(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure EnumOrByte(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure EnumOrDuration(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure EnumOrText(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure EnumOrCode(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure EnumOrBoolean(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure EnumCompatOrChar(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumCompatOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure EnumCompatOrByte(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumCompatOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure EnumCompatOrDuration(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumCompatOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure EnumCompatOrText(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumCompatOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure EnumCompatOrCode(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumCompatOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure EnumCompatOrBoolean(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure EnumCompatOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure CharOrByte(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure CharOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure CharOrDuration(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure CharOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure CharOrText(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure CharOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure CharOrCode(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure CharOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure CharOrBoolean(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure CharOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure ByteOrDuration(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure ByteOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure ByteOrText(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure ByteOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure ByteOrCode(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure ByteOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure ByteOrBoolean(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure ByteOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure DurationOrText(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure DurationOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure DurationOrCode(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure DurationOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure DurationOrBoolean(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure DurationOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure TextOrCode(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure TextOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure TextOrBoolean(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure TextOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure CodeOrBoolean(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure CodeOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure BareOrInteger(P: Option): Text
    begin
        exit('Option');
    end;

    local procedure BareOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerFirst(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure IntegerFirst(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrInteger(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure VarOptionOrBigInteger(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrBigInteger(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure VarOptionOrDecimal(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure VarOptionOrVariant(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure VarOptionOrEnum(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure VarOptionOrEnumCompat(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrEnumCompat(P: Enum "LT BB Enum B"): Text
    begin
        exit('EnumCompat');
    end;

    local procedure VarOptionOrChar(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure VarOptionOrByte(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure VarOptionOrDuration(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure VarOptionOrText(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrText(P: Text): Text
    begin
        exit('Text');
    end;

    local procedure VarOptionOrCode(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrCode(P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure VarOptionOrBoolean(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure VarOptionOrBoolean(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure OptionOrVarInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarInteger(var P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure OptionOrVarBigInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarBigInteger(var P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure OptionOrVarDecimal(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarDecimal(var P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure OptionOrVarVariant(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarVariant(var P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure OptionOrVarChar(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarChar(var P: Char): Text
    begin
        exit('Char');
    end;

    local procedure OptionOrVarByte(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarByte(var P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure OptionOrVarDuration(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarDuration(var P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure OptionOrVarText(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarText(var P: Text): Text
    begin
        exit('Text');
    end;

    local procedure OptionOrVarCode(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarCode(var P: Code[20]): Text
    begin
        exit('Code');
    end;

    local procedure OptionOrVarBoolean(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OptionOrVarBoolean(var P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure OfOptionIntegerBigInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OfOptionIntegerBigInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure OfOptionIntegerBigInteger(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure OfOptionBigIntegerDecimal(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OfOptionBigIntegerDecimal(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure OfOptionBigIntegerDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure OfOptionDecimalVariant(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OfOptionDecimalVariant(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure OfOptionDecimalVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure OfOptionCharEnum(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure OfOptionCharEnum(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure OfOptionCharEnum(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure SameSecond(P: Option C,D; Q: Text): Text
    begin
        exit('first');
    end;

    local procedure SameSecond(P: Integer; Q: Text): Text
    begin
        exit('second');
    end;

    local procedure BothEarlier(P: Option C,D; Q: Decimal): Text
    begin
        exit('first');
    end;

    local procedure BothEarlier(P: Integer; Q: BigInteger): Text
    begin
        exit('second');
    end;

    local procedure OneEarlierOneEqual(P: Decimal; Q: Char): Text
    begin
        exit('first');
    end;

    local procedure OneEarlierOneEqual(P: BigInteger; Q: Byte): Text
    begin
        exit('second');
    end;

    local procedure MemberAndVariable(P: Decimal; Q: Option C,D): Text
    begin
        exit('first');
    end;

    local procedure MemberAndVariable(P: Option C,D; Q: BigInteger): Text
    begin
        exit('second');
    end;

    local procedure OneDoesNotFit(P: Integer; Q: Boolean): Text
    begin
        exit('first');
    end;

    local procedure OneDoesNotFit(P: Option C,D; Q: Integer): Text
    begin
        exit('second');
    end;

    local procedure AmongOtherTypes(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure AmongOtherTypes(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure AmongOtherTypes(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    local procedure AmongOtherTypes(P: Date): Text
    begin
        exit('Date');
    end;

    local procedure AmongOtherTypes(P: Time): Text
    begin
        exit('Time');
    end;

    local procedure AmongOtherTypes(P: DateTime): Text
    begin
        exit('DateTime');
    end;

    local procedure AmongOtherTypes(P: DateFormula): Text
    begin
        exit('DateFormula');
    end;

    local procedure AmongOtherTypes(P: Guid): Text
    begin
        exit('Guid');
    end;

    local procedure AmongOtherTypes(P: Record "ALT Universal"): Text
    begin
        exit('Record');
    end;

    local procedure AmongOtherTypes(P: RecordId): Text
    begin
        exit('RecordId');
    end;

    local procedure AmongOtherTypes(P: RecordRef): Text
    begin
        exit('RecordRef');
    end;

    local procedure AmongOtherTypes(P: FieldRef): Text
    begin
        exit('FieldRef');
    end;

    local procedure AmongOtherTypes(P: Codeunit "LANG Overload Order Host"): Text
    begin
        exit('Codeunit');
    end;

    local procedure AmongOtherTypes(P: Interface "LANG Overload Order Both"): Text
    begin
        exit('Interface');
    end;

    local procedure AmongOtherTypes(P: List of [Integer]): Text
    begin
        exit('List');
    end;

    local procedure AmongOtherTypes(P: Dictionary of [Integer, Integer]): Text
    begin
        exit('Dictionary');
    end;

    local procedure AmongOtherTypes(P: array[2] of Integer): Text
    begin
        exit('array');
    end;

    local procedure AmongOtherTypes(P: JsonToken): Text
    begin
        exit('JsonToken');
    end;

    local procedure AmongOtherTypes(P: XmlNode): Text
    begin
        exit('XmlNode');
    end;

    local procedure AmongOtherTypes(P: InStream): Text
    begin
        exit('InStream');
    end;

    local procedure AmongOtherTypes(P: ErrorInfo): Text
    begin
        exit('ErrorInfo');
    end;

    local procedure AmongOtherTypes(P: ObjectType): Text
    begin
        exit('ObjectType');
    end;

    local procedure OptionResult(): Option A,B
    begin
        exit(1);
    end;

    local procedure ThroughValue(P: Option A,B): Text
    begin
        exit(OptionOrInteger(P));
    end;

    local procedure ThroughVar(var P: Option A,B): Text
    begin
        exit(OptionOrInteger(P));
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;
}
