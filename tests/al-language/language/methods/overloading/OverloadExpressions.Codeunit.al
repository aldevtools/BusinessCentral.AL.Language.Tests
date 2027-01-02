// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-procedure-overloading
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160), enum "LT BB Enum A" (80853)
// Area: which overload of a procedure a call runs when the argument is an expression: arithmetic with an Option, a Char, a Byte or a
//   Duration, a ternary of two types, an expression of numbers only, an object id, a Decimal or
//   BigInteger literal, and a BigInteger against an enum; and a table whose extension adds overloads.
//   Plain arguments of every type are in OverloadOrder.Codeunit.al.
// Facts:
//   - Option + 1 is an Integer for the choice of the overload, with a BigInteger it is a BigInteger, with a Decimal or / a Decimal;
//   - a Char with a Byte goes to BigInteger or Decimal as a Char does, two of the same kind are an Integer; a Duration with a number
//     gives a Decimal, Duration div and mod Duration a BigInteger;
//   - a ternary has the type of its first branch;
//   - numbers with + - * mod and signs count by their value: up to 255 they go to a Byte, up to 32767 to a Char before a BigInteger, an
//     Option, an enum or a Decimal. An expression with div or a ternary does not;
//   - an object id (Database::"Name") has the order of an Integer variable, a Decimal and a BigInteger literal those of their variables;
//   - a table does not see the overloads its extensions add; an extension sees them unless they are local, a page and a codeunit if
//     they are public or internal. A call in a with statement or on the source table of a page follows the same rules;
//   - from BC 29 a BigInteger goes to an enum before Integer, Char, Byte and Duration, and an enum to a BigInteger before Decimal, Char
//     and Byte. On BC 27 and 28 neither converts.
// Left out: -1 and the like against a Char (AL0369), a Decimal constant against an Option (AL0398), a Char with a Byte against a Char
//   (BC 28.5 publishes the call and cannot compile the C# of it, CS1503), and the pairs the compiler finds ambiguous (AL0196).
// BC versions: 27, 28, 29
// local object: the overloads under test are procedures of a table and of its extension.
table 90278 "LANG Overload Ext Row"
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

    procedure SpreadPublic(P: Option C,D): Text
    begin
        exit('table');
    end;

    procedure SpreadLocal(P: Option C,D): Text
    begin
        exit('table');
    end;

    procedure SpreadProtected(P: Option C,D): Text
    begin
        exit('table');
    end;

    procedure SpreadInternal(P: Option C,D): Text
    begin
        exit('table');
    end;

    procedure OwnPublic(P: Option C,D): Text
    begin
        exit('option');
    end;

    procedure OwnPublic(P: Integer): Text
    begin
        exit('integer');
    end;

    procedure OwnLocal(P: Option C,D): Text
    begin
        exit('option');
    end;

    local procedure OwnLocal(P: Integer): Text
    begin
        exit('integer');
    end;

    procedure OwnProtected(P: Option C,D): Text
    begin
        exit('option');
    end;

    protected procedure OwnProtected(P: Integer): Text
    begin
        exit('integer');
    end;

    procedure OwnInternal(P: Option C,D): Text
    begin
        exit('option');
    end;

    internal procedure OwnInternal(P: Integer): Text
    begin
        exit('integer');
    end;

    procedure FromTable(Which: Text): Text
    var
        Other: Record "LANG Overload Ext Row";
        O: Option A,B;
    begin
        case Which of
            'SpreadPublic':
                exit(SpreadPublic(O) + ' ' + SpreadPublic(O::B) + ' ' + Rec.SpreadPublic(O) + ' ' + Rec.SpreadPublic(O::B) + ' ' + Other.SpreadPublic(O) + ' ' + Other.SpreadPublic(O::B));
            'SpreadLocal':
                exit(SpreadLocal(O) + ' ' + SpreadLocal(O::B) + ' ' + Rec.SpreadLocal(O) + ' ' + Rec.SpreadLocal(O::B) + ' ' + Other.SpreadLocal(O) + ' ' + Other.SpreadLocal(O::B));
            'SpreadProtected':
                exit(SpreadProtected(O) + ' ' + SpreadProtected(O::B) + ' ' + Rec.SpreadProtected(O) + ' ' + Rec.SpreadProtected(O::B) + ' ' + Other.SpreadProtected(O) + ' ' + Other.SpreadProtected(O::B));
            'SpreadInternal':
                exit(SpreadInternal(O) + ' ' + SpreadInternal(O::B) + ' ' + Rec.SpreadInternal(O) + ' ' + Rec.SpreadInternal(O::B) + ' ' + Other.SpreadInternal(O) + ' ' + Other.SpreadInternal(O::B));
        end;
    end;

    procedure FromTableInWith(Which: Text): Text
    var
        Other: Record "LANG Overload Ext Row";
        O: Option A,B;
    begin
        case Which of
            'SpreadPublic':
                with Other do
                    exit(SpreadPublic(O) + ' ' + SpreadPublic(O::B));
            'OwnPublic':
                with Other do
                    exit(OwnPublic(O) + ' ' + OwnPublic(O::B));
            'SpreadLocal':
                with Other do
                    exit(SpreadLocal(O) + ' ' + SpreadLocal(O::B));
            'OwnLocal':
                with Other do
                    exit(OwnLocal(O) + ' ' + OwnLocal(O::B));
            'SpreadProtected':
                with Other do
                    exit(SpreadProtected(O) + ' ' + SpreadProtected(O::B));
            'OwnProtected':
                with Other do
                    exit(OwnProtected(O) + ' ' + OwnProtected(O::B));
            'SpreadInternal':
                with Other do
                    exit(SpreadInternal(O) + ' ' + SpreadInternal(O::B));
            'OwnInternal':
                with Other do
                    exit(OwnInternal(O) + ' ' + OwnInternal(O::B));
        end;
    end;
}

// local object: the extension that adds an overload to each procedure of the table.
tableextension 90278 "LANG Overload Ext First" extends "LANG Overload Ext Row"
{
    procedure SpreadPublic(P: Integer): Text
    begin
        exit('extension');
    end;

    local procedure SpreadLocal(P: Integer): Text
    begin
        exit('extension');
    end;

    protected procedure SpreadProtected(P: Integer): Text
    begin
        exit('extension');
    end;

    internal procedure SpreadInternal(P: Integer): Text
    begin
        exit('extension');
    end;

    procedure FromExtension(Which: Text): Text
    var
        Other: Record "LANG Overload Ext Row";
        O: Option A,B;
    begin
        case Which of
            'SpreadPublic':
                exit(SpreadPublic(O) + ' ' + SpreadPublic(O::B) + ' ' + Other.SpreadPublic(O) + ' ' + Other.SpreadPublic(O::B));
            'SpreadLocal':
                exit(SpreadLocal(O) + ' ' + SpreadLocal(O::B) + ' ' + Other.SpreadLocal(O) + ' ' + Other.SpreadLocal(O::B));
            'SpreadProtected':
                exit(SpreadProtected(O) + ' ' + SpreadProtected(O::B) + ' ' + Other.SpreadProtected(O) + ' ' + Other.SpreadProtected(O::B));
            'SpreadInternal':
                exit(SpreadInternal(O) + ' ' + SpreadInternal(O::B) + ' ' + Other.SpreadInternal(O) + ' ' + Other.SpreadInternal(O::B));
        end;
    end;
}

// local object: another extension of the same table that calls them.
tableextension 90279 "LANG Overload Ext Second" extends "LANG Overload Ext Row"
{
    procedure FromOtherExtension(Which: Text): Text
    var
        Other: Record "LANG Overload Ext Row";
        O: Option A,B;
    begin
        case Which of
            'SpreadPublic':
                exit(SpreadPublic(O) + ' ' + SpreadPublic(O::B) + ' ' + Other.SpreadPublic(O) + ' ' + Other.SpreadPublic(O::B));
            'SpreadLocal':
                exit(SpreadLocal(O) + ' ' + SpreadLocal(O::B) + ' ' + Other.SpreadLocal(O) + ' ' + Other.SpreadLocal(O::B));
            'SpreadProtected':
                exit(SpreadProtected(O) + ' ' + SpreadProtected(O::B) + ' ' + Other.SpreadProtected(O) + ' ' + Other.SpreadProtected(O::B));
            'SpreadInternal':
                exit(SpreadInternal(O) + ' ' + SpreadInternal(O::B) + ' ' + Other.SpreadInternal(O) + ' ' + Other.SpreadInternal(O::B));
        end;
    end;
}

// local object: a page calls the procedures of its source table by their bare name.
page 90278 "LANG Overload Ext Page"
{
    SourceTable = "LANG Overload Ext Row";

    procedure FromPage(Which: Text): Text
    var
        O: Option A,B;
    begin
        case Which of
            'SpreadPublic':
                exit(SpreadPublic(O) + ' ' + SpreadPublic(O::B) + ' ' + Rec.SpreadPublic(O) + ' ' + Rec.SpreadPublic(O::B));
            'OwnPublic':
                exit(OwnPublic(O) + ' ' + OwnPublic(O::B) + ' ' + Rec.OwnPublic(O) + ' ' + Rec.OwnPublic(O::B));
            'SpreadLocal':
                exit(SpreadLocal(O) + ' ' + SpreadLocal(O::B) + ' ' + Rec.SpreadLocal(O) + ' ' + Rec.SpreadLocal(O::B));
            'OwnLocal':
                exit(OwnLocal(O) + ' ' + OwnLocal(O::B) + ' ' + Rec.OwnLocal(O) + ' ' + Rec.OwnLocal(O::B));
            'SpreadProtected':
                exit(SpreadProtected(O) + ' ' + SpreadProtected(O::B) + ' ' + Rec.SpreadProtected(O) + ' ' + Rec.SpreadProtected(O::B));
            'OwnProtected':
                exit(OwnProtected(O) + ' ' + OwnProtected(O::B) + ' ' + Rec.OwnProtected(O) + ' ' + Rec.OwnProtected(O::B));
            'SpreadInternal':
                exit(SpreadInternal(O) + ' ' + SpreadInternal(O::B) + ' ' + Rec.SpreadInternal(O) + ' ' + Rec.SpreadInternal(O::B));
            'OwnInternal':
                exit(OwnInternal(O) + ' ' + OwnInternal(O::B) + ' ' + Rec.OwnInternal(O) + ' ' + Rec.OwnInternal(O::B));
        end;
    end;
}

codeunit 90278 "LANG Overload Expr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Overload_OptionArithmetic()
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
        O := O::B;
        I := 1;
        L := 1;
        D := 1;
        C := 'A';
        Y := 1;
        Observer.Observe('TypeOf: O + 1, 1 + O, O - 1, O * 2, O div 1, O mod 2', TypeOf(O + 1) + ' ' + TypeOf(1 + O) + ' ' + TypeOf(O - 1) + ' ' + TypeOf(O * 2) + ' ' + TypeOf(O div 1) + ' ' + TypeOf(O mod 2));
        Observer.Observe('TypeOf: O::B + 1, 2 - O::B, O::B * 2, O::B div 1, O::B mod 2', TypeOf(O::B + 1) + ' ' + TypeOf(2 - O::B) + ' ' + TypeOf(O::B * 2) + ' ' + TypeOf(O::B div 1) + ' ' + TypeOf(O::B mod 2));
        Observer.Observe('TypeOf: O + O, O::B + O, O + I, I - O, O + C, Y * O, O + E, (O + 1) * 2', TypeOf(O + O) + ' ' + TypeOf(O::B + O) + ' ' + TypeOf(O + I) + ' ' + TypeOf(I - O) + ' ' + TypeOf(O + C) + ' ' + TypeOf(Y * O) + ' ' + TypeOf(O + E) + ' ' + TypeOf((O + 1) * 2));
        Observer.Observe('TypeOf: O + L, L - O, O * L, L div O, O::B mod L', TypeOf(O + L) + ' ' + TypeOf(L - O) + ' ' + TypeOf(O * L) + ' ' + TypeOf(L div O) + ' ' + TypeOf(O::B mod L));
        Observer.Observe('TypeOf: O + D, D * O, O / 1, O::B / 2, I / O, O div D, D mod O', TypeOf(O + D) + ' ' + TypeOf(D * O) + ' ' + TypeOf(O / 1) + ' ' + TypeOf(O::B / 2) + ' ' + TypeOf(I / O) + ' ' + TypeOf(O div D) + ' ' + TypeOf(D mod O));
        Observer.Observe('OptionOrInteger: O + 1, O::B + 1, O - O', OptionOrInteger(O + 1) + ' ' + OptionOrInteger(O::B + 1) + ' ' + OptionOrInteger(O - O));
        Observer.Observe('OptionOrBigInteger: O + 1, O::B + 1, O * O', OptionOrBigInteger(O + 1) + ' ' + OptionOrBigInteger(O::B + 1) + ' ' + OptionOrBigInteger(O * O));
        Observer.Observe('OptionOrDecimal: O + 1, O::B + 1, O / 1', OptionOrDecimal(O + 1) + ' ' + OptionOrDecimal(O::B + 1) + ' ' + OptionOrDecimal(O / 1));
        Observer.Observe('BigIntegerOrDecimal: O + 1, 1 + O::B', BigIntegerOrDecimal(O + 1) + ' ' + BigIntegerOrDecimal(1 + O::B));
        Observer.Observe('EnumOrOption: O + 1, O::B + 1', EnumOrOption(O + 1) + ' ' + EnumOrOption(O::B + 1));
        Observer.Observe('BigIntegerOrChar: O + 1, O::B + 1', BigIntegerOrChar(O + 1) + ' ' + BigIntegerOrChar(O::B + 1));
        Observer.Observe('BigIntegerOrByte: O + 1, O::B + 1', BigIntegerOrByte(O + 1) + ' ' + BigIntegerOrByte(O::B + 1));
        Observer.Expect('TypeOf: O + 1, 1 + O, O - 1, O * 2, O div 1, O mod 2', 'Integer Integer Integer Integer Integer Integer');
        Observer.Expect('TypeOf: O::B + 1, 2 - O::B, O::B * 2, O::B div 1, O::B mod 2', 'Integer Integer Integer Integer Integer');
        Observer.Expect('TypeOf: O + O, O::B + O, O + I, I - O, O + C, Y * O, O + E, (O + 1) * 2', 'Integer Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('TypeOf: O + L, L - O, O * L, L div O, O::B mod L', 'BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('TypeOf: O + D, D * O, O / 1, O::B / 2, I / O, O div D, D mod O', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('OptionOrInteger: O + 1, O::B + 1, O - O', 'Integer Integer Integer');
        Observer.Expect('OptionOrBigInteger: O + 1, O::B + 1, O * O', 'BigInteger BigInteger BigInteger');
        Observer.Expect('OptionOrDecimal: O + 1, O::B + 1, O / 1', 'Decimal Decimal Decimal');
        Observer.Expect('BigIntegerOrDecimal: O + 1, 1 + O::B', 'BigInteger BigInteger');
        Observer.Expect('EnumOrOption: O + 1, O::B + 1', 'Option Option');
        Observer.Expect('BigIntegerOrChar: O + 1, O::B + 1', 'BigInteger BigInteger');
        Observer.Expect('BigIntegerOrByte: O + 1, O::B + 1', 'BigInteger BigInteger');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_CharByteAndDurationArithmetic()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        Y: Byte;
        I: Integer;
        L: BigInteger;
        U: Duration;
    begin
        Initialize();
        C := 'A';
        Y := 1;
        I := 1;
        L := 1;
        U := 1;
        Observer.Observe('OptionOrBigInteger: C + Y, Y - C, C * Y, (C + Y) + Y', OptionOrBigInteger(C + Y) + ' ' + OptionOrBigInteger(Y - C) + ' ' + OptionOrBigInteger(C * Y) + ' ' + OptionOrBigInteger((C + Y) + Y));
        Observer.Observe('DecimalOrVariant: C + Y, Y mod C', DecimalOrVariant(C + Y) + ' ' + DecimalOrVariant(Y mod C));
        Observer.Observe('DecimalOrChar: C', DecimalOrChar(C));
        Observer.Observe('TypeOf: C + C, Y + Y, C + 1, Y * I, C div C, (C + Y) + 1', TypeOf(C + C) + ' ' + TypeOf(Y + Y) + ' ' + TypeOf(C + 1) + ' ' + TypeOf(Y * I) + ' ' + TypeOf(C div C) + ' ' + TypeOf((C + Y) + 1));
        Observer.Observe('TypeOf: C / Y, U + U, U - U, U + 1, 1 + U, U * 2, I * U, U - L, U / 2, U div 2, U mod 2, I div U', TypeOf(C / Y) + ' ' + TypeOf(U + U) + ' ' + TypeOf(U - U) + ' ' + TypeOf(U + 1) + ' ' + TypeOf(1 + U) + ' ' + TypeOf(U * 2) + ' ' + TypeOf(I * U) + ' ' + TypeOf(U - L) + ' ' + TypeOf(U / 2) + ' ' + TypeOf(U div 2) + ' ' + TypeOf(U mod 2) + ' ' + TypeOf(I div U));
        Observer.Observe('TypeOf: U div U, U mod U, C + L, L * Y', TypeOf(U div U) + ' ' + TypeOf(U mod U) + ' ' + TypeOf(C + L) + ' ' + TypeOf(L * Y));
        Observer.Observe('OptionOrChar: C + 1', OptionOrChar(C + 1));
        Observer.Observe('OptionOrBigInteger: U + U, U + 1, U div U', OptionOrBigInteger(U + U) + ' ' + OptionOrBigInteger(U + 1) + ' ' + OptionOrBigInteger(U div U));
        Observer.Expect('OptionOrBigInteger: C + Y, Y - C, C * Y, (C + Y) + Y', 'BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('DecimalOrVariant: C + Y, Y mod C', 'Decimal Decimal');
        Observer.Expect('DecimalOrChar: C', 'Char');
        Observer.Expect('TypeOf: C + C, Y + Y, C + 1, Y * I, C div C, (C + Y) + 1', 'Integer Integer Integer Integer Integer Integer');
        Observer.Expect('TypeOf: C / Y, U + U, U - U, U + 1, 1 + U, U * 2, I * U, U - L, U / 2, U div 2, U mod 2, I div U', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('TypeOf: U div U, U mod U, C + L, L * Y', 'BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('OptionOrChar: C + 1', 'Option');
        Observer.Expect('OptionOrBigInteger: U + U, U + 1, U div U', 'Option Option BigInteger');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_NumberArithmetic()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        L: BigInteger;
        D: Decimal;
        C: Char;
        Y: Byte;
        E: Enum "LT BB Enum A";
    begin
        Initialize();
        I := 1;
        L := 1;
        D := 1;
        C := 'A';
        Y := 1;
        Observer.Observe('TypeOf: I + I, I - 1, I * C, Y + I, I div 2, I mod I, -I, -(I + 1)', TypeOf(I + I) + ' ' + TypeOf(I - 1) + ' ' + TypeOf(I * C) + ' ' + TypeOf(Y + I) + ' ' + TypeOf(I div 2) + ' ' + TypeOf(I mod I) + ' ' + TypeOf(-I) + ' ' + TypeOf(-(I + 1)));
        Observer.Observe('TypeOf: E + 1, I * E, E - E, C + E, E mod Y', TypeOf(E + 1) + ' ' + TypeOf(I * E) + ' ' + TypeOf(E - E) + ' ' + TypeOf(C + E) + ' ' + TypeOf(E mod Y));
        Observer.Observe('TypeOf: I + L, L - 1, L * L, L div 2, Y + L, L mod C, -L', TypeOf(I + L) + ' ' + TypeOf(L - 1) + ' ' + TypeOf(L * L) + ' ' + TypeOf(L div 2) + ' ' + TypeOf(Y + L) + ' ' + TypeOf(L mod C) + ' ' + TypeOf(-L));
        Observer.Observe('TypeOf: I / 1, L / L, C / 1, E / 1, I + D, D - L, D * D, D div 2, D mod I, Y * D, -D', TypeOf(I / 1) + ' ' + TypeOf(L / L) + ' ' + TypeOf(C / 1) + ' ' + TypeOf(E / 1) + ' ' + TypeOf(I + D) + ' ' + TypeOf(D - L) + ' ' + TypeOf(D * D) + ' ' + TypeOf(D div 2) + ' ' + TypeOf(D mod I) + ' ' + TypeOf(Y * D) + ' ' + TypeOf(-D));
        Observer.Observe('OptionOrInteger: I + I, -I, E + 1', OptionOrInteger(I + I) + ' ' + OptionOrInteger(-I) + ' ' + OptionOrInteger(E + 1));
        Observer.Observe('OptionOrBigInteger: I + I, -I, E + 1, I + L, -L', OptionOrBigInteger(I + I) + ' ' + OptionOrBigInteger(-I) + ' ' + OptionOrBigInteger(E + 1) + ' ' + OptionOrBigInteger(I + L) + ' ' + OptionOrBigInteger(-L));
        Observer.Observe('BigIntegerOrDecimal: I + I, I + L, -L, I + D, I / 1, -D', BigIntegerOrDecimal(I + I) + ' ' + BigIntegerOrDecimal(I + L) + ' ' + BigIntegerOrDecimal(-L) + ' ' + BigIntegerOrDecimal(I + D) + ' ' + BigIntegerOrDecimal(I / 1) + ' ' + BigIntegerOrDecimal(-D));
        Observer.Observe('DecimalOrVariant: I + I, I + L, D + 1, I / 1', DecimalOrVariant(I + I) + ' ' + DecimalOrVariant(I + L) + ' ' + DecimalOrVariant(D + 1) + ' ' + DecimalOrVariant(I / 1));
        Observer.Expect('TypeOf: I + I, I - 1, I * C, Y + I, I div 2, I mod I, -I, -(I + 1)', 'Integer Integer Integer Integer Integer Integer Integer Integer');
        Observer.Expect('TypeOf: E + 1, I * E, E - E, C + E, E mod Y', 'Integer Integer Integer Integer Integer');
        Observer.Expect('TypeOf: I + L, L - 1, L * L, L div 2, Y + L, L mod C, -L', 'BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('TypeOf: I / 1, L / L, C / 1, E / 1, I + D, D - L, D * D, D div 2, D mod I, Y * D, -D', 'Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('OptionOrInteger: I + I, -I, E + 1', 'Integer Integer Integer');
        Observer.Expect('OptionOrBigInteger: I + I, -I, E + 1, I + L, -L', 'BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('BigIntegerOrDecimal: I + I, I + L, -L, I + D, I / 1, -D', 'BigInteger BigInteger BigInteger Decimal Decimal Decimal');
        Observer.Expect('DecimalOrVariant: I + I, I + L, D + 1, I / 1', 'Decimal Decimal Decimal Decimal');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_TernaryOfTwoTypes()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        Y: Byte;
        I: Integer;
        L: BigInteger;
        D: Decimal;
        O: Option A,B;
    begin
        Initialize();
        Observer.Observe('TypeOf: (true ? I : D), (true ? I : C), (true ? O : 1)', TypeOf((true ? I : D)) + ' ' + TypeOf((true ? I : C)) + ' ' + TypeOf((true ? O : 1)));
        Observer.Observe('TypeOf: (true ? D : I)', TypeOf((true ? D : I)));
        Observer.Observe('TypeOf: (true ? C : Y), (true ? C : I)', TypeOf((true ? C : Y)) + ' ' + TypeOf((true ? C : I)));
        Observer.Observe('OptionOrBigInteger: (true ? O : 1), (true ? I : D)', OptionOrBigInteger((true ? O : 1)) + ' ' + OptionOrBigInteger((true ? I : D)));
        Observer.Expect('TypeOf: (true ? I : D), (true ? I : C), (true ? O : 1)', 'Integer Integer Integer');
        Observer.Expect('TypeOf: (true ? D : I)', 'Decimal');
        Observer.Expect('TypeOf: (true ? C : Y), (true ? C : I)', 'Char Char');
        Observer.Expect('OptionOrBigInteger: (true ? O : 1), (true ? I : D)', 'Option BigInteger');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_ConstantExpression_ValueDecides()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('BigIntegerOrByte: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', BigIntegerOrByte(1 + 1) + ' ' + BigIntegerOrByte(254 + 1) + ' ' + BigIntegerOrByte(300 - 100) + ' ' + BigIntegerOrByte(2 * 127) + ' ' + BigIntegerOrByte(511 mod 256) + ' ' + BigIntegerOrByte(-(-1)) + ' ' + BigIntegerOrByte(+1) + ' ' + BigIntegerOrByte((1 + 1) * 2) + ' ' + BigIntegerOrByte(((255))) + ' ' + BigIntegerOrByte(-32767 + 32768));
        Observer.Observe('BigIntegerOrByte: 255 + 1, 2 * 128, 1 - 2, -1', BigIntegerOrByte(255 + 1) + ' ' + BigIntegerOrByte(2 * 128) + ' ' + BigIntegerOrByte(1 - 2) + ' ' + BigIntegerOrByte(-1));
        Observer.Observe('BigIntegerOrByte: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', BigIntegerOrByte(32767 + 1) + ' ' + BigIntegerOrByte(510 div 2) + ' ' + BigIntegerOrByte(512 div 2) + ' ' + BigIntegerOrByte((true ? 1 : 2)) + ' ' + BigIntegerOrByte(2147483647));
        Observer.Observe('OptionOrByte: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', OptionOrByte(1 + 1) + ' ' + OptionOrByte(254 + 1) + ' ' + OptionOrByte(300 - 100) + ' ' + OptionOrByte(2 * 127) + ' ' + OptionOrByte(511 mod 256) + ' ' + OptionOrByte(-(-1)) + ' ' + OptionOrByte(+1) + ' ' + OptionOrByte((1 + 1) * 2) + ' ' + OptionOrByte(((255))) + ' ' + OptionOrByte(-32767 + 32768));
        Observer.Observe('OptionOrByte: 255 + 1, 2 * 128, 1 - 2, -1', OptionOrByte(255 + 1) + ' ' + OptionOrByte(2 * 128) + ' ' + OptionOrByte(1 - 2) + ' ' + OptionOrByte(-1));
        Observer.Observe('OptionOrByte: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', OptionOrByte(32767 + 1) + ' ' + OptionOrByte(510 div 2) + ' ' + OptionOrByte(512 div 2) + ' ' + OptionOrByte((true ? 1 : 2)) + ' ' + OptionOrByte(2147483647));
        Observer.Observe('EnumOrByte: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', EnumOrByte(1 + 1) + ' ' + EnumOrByte(254 + 1) + ' ' + EnumOrByte(300 - 100) + ' ' + EnumOrByte(2 * 127) + ' ' + EnumOrByte(511 mod 256) + ' ' + EnumOrByte(-(-1)) + ' ' + EnumOrByte(+1) + ' ' + EnumOrByte((1 + 1) * 2) + ' ' + EnumOrByte(((255))) + ' ' + EnumOrByte(-32767 + 32768));
        Observer.Observe('EnumOrByte: 255 + 1, 2 * 128, 1 - 2, -1', EnumOrByte(255 + 1) + ' ' + EnumOrByte(2 * 128) + ' ' + EnumOrByte(1 - 2) + ' ' + EnumOrByte(-1));
        Observer.Observe('EnumOrByte: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', EnumOrByte(32767 + 1) + ' ' + EnumOrByte(510 div 2) + ' ' + EnumOrByte(512 div 2) + ' ' + EnumOrByte((true ? 1 : 2)) + ' ' + EnumOrByte(2147483647));
        Observer.Observe('BigIntegerOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', BigIntegerOrChar(1 + 1) + ' ' + BigIntegerOrChar(254 + 1) + ' ' + BigIntegerOrChar(300 - 100) + ' ' + BigIntegerOrChar(2 * 127) + ' ' + BigIntegerOrChar(511 mod 256) + ' ' + BigIntegerOrChar(-(-1)) + ' ' + BigIntegerOrChar(+1) + ' ' + BigIntegerOrChar((1 + 1) * 2) + ' ' + BigIntegerOrChar(((255))) + ' ' + BigIntegerOrChar(-32767 + 32768));
        Observer.Observe('BigIntegerOrChar: 255 + 1, 2 * 128, 32766 + 1', BigIntegerOrChar(255 + 1) + ' ' + BigIntegerOrChar(2 * 128) + ' ' + BigIntegerOrChar(32766 + 1));
        Observer.Observe('BigIntegerOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', BigIntegerOrChar(32767 + 1) + ' ' + BigIntegerOrChar(510 div 2) + ' ' + BigIntegerOrChar(512 div 2) + ' ' + BigIntegerOrChar((true ? 1 : 2)) + ' ' + BigIntegerOrChar(2147483647));
        Observer.Observe('OptionOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', OptionOrChar(1 + 1) + ' ' + OptionOrChar(254 + 1) + ' ' + OptionOrChar(300 - 100) + ' ' + OptionOrChar(2 * 127) + ' ' + OptionOrChar(511 mod 256) + ' ' + OptionOrChar(-(-1)) + ' ' + OptionOrChar(+1) + ' ' + OptionOrChar((1 + 1) * 2) + ' ' + OptionOrChar(((255))) + ' ' + OptionOrChar(-32767 + 32768));
        Observer.Observe('OptionOrChar: 255 + 1, 2 * 128, 32766 + 1', OptionOrChar(255 + 1) + ' ' + OptionOrChar(2 * 128) + ' ' + OptionOrChar(32766 + 1));
        Observer.Observe('OptionOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', OptionOrChar(32767 + 1) + ' ' + OptionOrChar(510 div 2) + ' ' + OptionOrChar(512 div 2) + ' ' + OptionOrChar((true ? 1 : 2)) + ' ' + OptionOrChar(2147483647));
        Observer.Observe('EnumOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', EnumOrChar(1 + 1) + ' ' + EnumOrChar(254 + 1) + ' ' + EnumOrChar(300 - 100) + ' ' + EnumOrChar(2 * 127) + ' ' + EnumOrChar(511 mod 256) + ' ' + EnumOrChar(-(-1)) + ' ' + EnumOrChar(+1) + ' ' + EnumOrChar((1 + 1) * 2) + ' ' + EnumOrChar(((255))) + ' ' + EnumOrChar(-32767 + 32768));
        Observer.Observe('EnumOrChar: 255 + 1, 2 * 128, 32766 + 1', EnumOrChar(255 + 1) + ' ' + EnumOrChar(2 * 128) + ' ' + EnumOrChar(32766 + 1));
        Observer.Observe('EnumOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', EnumOrChar(32767 + 1) + ' ' + EnumOrChar(510 div 2) + ' ' + EnumOrChar(512 div 2) + ' ' + EnumOrChar((true ? 1 : 2)) + ' ' + EnumOrChar(2147483647));
        Observer.Observe('DecimalOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', DecimalOrChar(1 + 1) + ' ' + DecimalOrChar(254 + 1) + ' ' + DecimalOrChar(300 - 100) + ' ' + DecimalOrChar(2 * 127) + ' ' + DecimalOrChar(511 mod 256) + ' ' + DecimalOrChar(-(-1)) + ' ' + DecimalOrChar(+1) + ' ' + DecimalOrChar((1 + 1) * 2) + ' ' + DecimalOrChar(((255))) + ' ' + DecimalOrChar(-32767 + 32768));
        Observer.Observe('DecimalOrChar: 255 + 1, 2 * 128, 32766 + 1', DecimalOrChar(255 + 1) + ' ' + DecimalOrChar(2 * 128) + ' ' + DecimalOrChar(32766 + 1));
        Observer.Observe('DecimalOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', DecimalOrChar(32767 + 1) + ' ' + DecimalOrChar(510 div 2) + ' ' + DecimalOrChar(512 div 2) + ' ' + DecimalOrChar((true ? 1 : 2)) + ' ' + DecimalOrChar(2147483647));
        Observer.Observe('OptionOrInteger: 1 + 1, -1, 510 div 2', OptionOrInteger(1 + 1) + ' ' + OptionOrInteger(-1) + ' ' + OptionOrInteger(510 div 2));
        Observer.Observe('OptionOrBigInteger: 1 + 1, -1, 510 div 2', OptionOrBigInteger(1 + 1) + ' ' + OptionOrBigInteger(-1) + ' ' + OptionOrBigInteger(510 div 2));
        Observer.Observe('EnumOrInteger: 1 + 1, -1, 510 div 2', EnumOrInteger(1 + 1) + ' ' + EnumOrInteger(-1) + ' ' + EnumOrInteger(510 div 2));
        Observer.Observe('CharOrByte: 255 + 1, 2 * 128, 32766 + 1', CharOrByte(255 + 1) + ' ' + CharOrByte(2 * 128) + ' ' + CharOrByte(32766 + 1));
        Observer.Observe('IntegerOrChar: 1 + 1, 255 + 1', IntegerOrChar(1 + 1) + ' ' + IntegerOrChar(255 + 1));
        Observer.Observe('IntegerOrByte: 1 + 1, 255 + 1', IntegerOrByte(1 + 1) + ' ' + IntegerOrByte(255 + 1));
        Observer.Expect('BigIntegerOrByte: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Byte Byte Byte Byte Byte Byte Byte Byte Byte Byte');
        Observer.Expect('BigIntegerOrByte: 255 + 1, 2 * 128, 1 - 2, -1', 'BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('BigIntegerOrByte: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('OptionOrByte: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Byte Byte Byte Byte Byte Byte Byte Byte Byte Byte');
        Observer.Expect('OptionOrByte: 255 + 1, 2 * 128, 1 - 2, -1', 'Option Option Option Option');
        Observer.Expect('OptionOrByte: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'Option Option Option Option Option');
        Observer.Expect('EnumOrByte: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Byte Byte Byte Byte Byte Byte Byte Byte Byte Byte');
        Observer.Expect('EnumOrByte: 255 + 1, 2 * 128, 1 - 2, -1', 'Enum Enum Enum Enum');
        Observer.Expect('EnumOrByte: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'Enum Enum Enum Enum Enum');
        Observer.Expect('BigIntegerOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Char Char Char Char Char Char Char Char Char Char');
        Observer.Expect('BigIntegerOrChar: 255 + 1, 2 * 128, 32766 + 1', 'Char Char Char');
        Observer.Expect('BigIntegerOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'BigInteger BigInteger BigInteger BigInteger BigInteger');
        Observer.Expect('OptionOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Char Char Char Char Char Char Char Char Char Char');
        Observer.Expect('OptionOrChar: 255 + 1, 2 * 128, 32766 + 1', 'Char Char Char');
        Observer.Expect('OptionOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'Option Option Option Option Option');
        Observer.Expect('EnumOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Char Char Char Char Char Char Char Char Char Char');
        Observer.Expect('EnumOrChar: 255 + 1, 2 * 128, 32766 + 1', 'Char Char Char');
        Observer.Expect('EnumOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'Enum Enum Enum Enum Enum');
        Observer.Expect('DecimalOrChar: 1 + 1, 254 + 1, 300 - 100, 2 * 127, 511 mod 256, -(-1), +1, (1 + 1) * 2, ((255)), -32767 + 32768', 'Char Char Char Char Char Char Char Char Char Char');
        Observer.Expect('DecimalOrChar: 255 + 1, 2 * 128, 32766 + 1', 'Char Char Char');
        Observer.Expect('DecimalOrChar: 32767 + 1, 510 div 2, 512 div 2, (true ? 1 : 2), 2147483647', 'Decimal Decimal Decimal Decimal Decimal');
        Observer.Expect('OptionOrInteger: 1 + 1, -1, 510 div 2', 'Integer Integer Integer');
        Observer.Expect('OptionOrBigInteger: 1 + 1, -1, 510 div 2', 'BigInteger BigInteger BigInteger');
        Observer.Expect('EnumOrInteger: 1 + 1, -1, 510 div 2', 'Integer Integer Integer');
        Observer.Expect('CharOrByte: 255 + 1, 2 * 128, 32766 + 1', 'Char Char Char');
        Observer.Expect('IntegerOrChar: 1 + 1, 255 + 1', 'Integer Integer');
        Observer.Expect('IntegerOrByte: 1 + 1, 255 + 1', 'Integer Integer');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_ObjectId()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('OptionOrInteger: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', OptionOrInteger(Database::"ALT Universal") + ' ' + OptionOrInteger(Codeunit::"Probe Observer" + 1));
        Observer.Observe('OptionOrBigInteger: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', OptionOrBigInteger(Database::"ALT Universal") + ' ' + OptionOrBigInteger(Codeunit::"Probe Observer" + 1));
        Observer.Observe('BigIntegerOrDecimal: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', BigIntegerOrDecimal(Database::"ALT Universal") + ' ' + BigIntegerOrDecimal(Codeunit::"Probe Observer" + 1));
        Observer.Observe('DecimalOrVariant: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', DecimalOrVariant(Database::"ALT Universal") + ' ' + DecimalOrVariant(Codeunit::"Probe Observer" + 1));
        Observer.Observe('BigIntegerOrChar: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', BigIntegerOrChar(Database::"ALT Universal") + ' ' + BigIntegerOrChar(Codeunit::"Probe Observer" + 1));
        Observer.Observe('BigIntegerOrByte: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', BigIntegerOrByte(Database::"ALT Universal") + ' ' + BigIntegerOrByte(Codeunit::"Probe Observer" + 1));
        Observer.Observe('EnumOrOption: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', EnumOrOption(Database::"ALT Universal") + ' ' + EnumOrOption(Codeunit::"Probe Observer" + 1));
        Observer.Observe('OptionOrChar: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', OptionOrChar(Database::"ALT Universal") + ' ' + OptionOrChar(Codeunit::"Probe Observer" + 1));
        Observer.Expect('OptionOrInteger: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'Integer Integer');
        Observer.Expect('OptionOrBigInteger: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'BigInteger BigInteger');
        Observer.Expect('BigIntegerOrDecimal: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'BigInteger BigInteger');
        Observer.Expect('DecimalOrVariant: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'Decimal Decimal');
        Observer.Expect('BigIntegerOrChar: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'BigInteger BigInteger');
        Observer.Expect('BigIntegerOrByte: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'BigInteger BigInteger');
        Observer.Expect('EnumOrOption: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'Option Option');
        Observer.Expect('OptionOrChar: Database::"ALT Universal", Codeunit::"Probe Observer" + 1', 'Option Option');
        Observer.Verify();
    end;

    [Test]
    procedure Overload_DecimalAndBigIntegerLiteral()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('TypeOfNumber: 1.5, 1.0, -1.5, 1.5 + 1, 3 * 1.5, 4 / 2, 1L, 1L + 1, -1L', TypeOfNumber(1.5) + ' ' + TypeOfNumber(1.0) + ' ' + TypeOfNumber(-1.5) + ' ' + TypeOfNumber(1.5 + 1) + ' ' + TypeOfNumber(3 * 1.5) + ' ' + TypeOfNumber(4 / 2) + ' ' + TypeOfNumber(1L) + ' ' + TypeOfNumber(1L + 1) + ' ' + TypeOfNumber(-1L));
        Observer.Observe('IntegerOrVariant: 1.5, 4 / 2, 1L', IntegerOrVariant(1.5) + ' ' + IntegerOrVariant(4 / 2) + ' ' + IntegerOrVariant(1L));
        Observer.Observe('OptionOrDecimal: 1.5, 4 / 2, 1L', OptionOrDecimal(1.5) + ' ' + OptionOrDecimal(4 / 2) + ' ' + OptionOrDecimal(1L));
        Observer.Observe('BigIntegerOrDecimal: 1.5, 4 / 2, 1L, 1L + 1', BigIntegerOrDecimal(1.5) + ' ' + BigIntegerOrDecimal(4 / 2) + ' ' + BigIntegerOrDecimal(1L) + ' ' + BigIntegerOrDecimal(1L + 1));
        Observer.Observe('DecimalOrVariant: 1.5, 4 / 2, 1L', DecimalOrVariant(1.5) + ' ' + DecimalOrVariant(4 / 2) + ' ' + DecimalOrVariant(1L));
        Observer.Observe('OptionOrInteger: 1L', OptionOrInteger(1L));
        Observer.Observe('EnumOrDecimal: 1.5, 4 / 2, 1L', EnumOrDecimal(1.5) + ' ' + EnumOrDecimal(4 / 2) + ' ' + EnumOrDecimal(1L));
        Observer.Observe('EnumOrInteger: 1.0, 4 / 2', EnumOrInteger(1.0) + ' ' + EnumOrInteger(4 / 2));
        Observer.Observe('BigIntegerOrChar: 1L', BigIntegerOrChar(1L));
        Observer.Observe('BigIntegerOrByte: 1L', BigIntegerOrByte(1L));
        Observer.Expect('TypeOfNumber: 1.5, 1.0, -1.5, 1.5 + 1, 3 * 1.5, 4 / 2, 1L, 1L + 1, -1L', 'Decimal Decimal Decimal Decimal Decimal Decimal BigInteger BigInteger BigInteger');
        Observer.Expect('IntegerOrVariant: 1.5, 4 / 2, 1L', 'Variant Variant Variant');
        Observer.Expect('OptionOrDecimal: 1.5, 4 / 2, 1L', 'Decimal Decimal Decimal');
        Observer.Expect('BigIntegerOrDecimal: 1.5, 4 / 2, 1L, 1L + 1', 'Decimal Decimal BigInteger BigInteger');
        Observer.Expect('DecimalOrVariant: 1.5, 4 / 2, 1L', 'Decimal Decimal Decimal');
        Observer.Expect('OptionOrInteger: 1L', 'Option');
        Observer.Expect('EnumOrDecimal: 1.5, 4 / 2, 1L', 'Decimal Decimal Decimal');
        Observer.Expect('EnumOrInteger: 1.0, 4 / 2', 'Integer Integer');
        Observer.Expect('BigIntegerOrChar: 1L', 'BigInteger');
        Observer.Expect('BigIntegerOrByte: 1L', 'BigInteger');
        Observer.Verify();
    end;

#if BC29PLUS // the compiler of BC 29 converts a BigInteger to an enum and an enum to a BigInteger, those of BC 27 and 28 do not
    [Test]
    procedure Overload_BigIntegerAgainstEnum()
    var
        Observer: Codeunit "Probe Observer";
        L: BigInteger;
        E: Enum "LT BB Enum A";
    begin
        Initialize();
        Observer.Observe('EnumOrInteger: L, L + 1', EnumOrInteger(L) + ' ' + EnumOrInteger(L + 1));
        Observer.Observe('EnumOrChar: L, L + 1', EnumOrChar(L) + ' ' + EnumOrChar(L + 1));
        Observer.Observe('EnumOrByte: L, L + 1', EnumOrByte(L) + ' ' + EnumOrByte(L + 1));
        Observer.Observe('EnumOrDuration: L, L + 1', EnumOrDuration(L) + ' ' + EnumOrDuration(L + 1));
        Observer.Observe('BigIntegerOrDecimal: E, Enum::"LT BB Enum A"::One', BigIntegerOrDecimal(E) + ' ' + BigIntegerOrDecimal(Enum::"LT BB Enum A"::One));
        Observer.Observe('BigIntegerOrChar: E, Enum::"LT BB Enum A"::One', BigIntegerOrChar(E) + ' ' + BigIntegerOrChar(Enum::"LT BB Enum A"::One));
        Observer.Observe('BigIntegerOrByte: E, Enum::"LT BB Enum A"::One', BigIntegerOrByte(E) + ' ' + BigIntegerOrByte(Enum::"LT BB Enum A"::One));
        Observer.Expect('EnumOrInteger: L, L + 1', 'Enum Enum');
        Observer.Expect('EnumOrChar: L, L + 1', 'Enum Enum');
        Observer.Expect('EnumOrByte: L, L + 1', 'Enum Enum');
        Observer.Expect('EnumOrDuration: L, L + 1', 'Enum Enum');
        Observer.Expect('BigIntegerOrDecimal: E, Enum::"LT BB Enum A"::One', 'BigInteger BigInteger');
        Observer.Expect('BigIntegerOrChar: E, Enum::"LT BB Enum A"::One', 'BigInteger BigInteger');
        Observer.Expect('BigIntegerOrByte: E, Enum::"LT BB Enum A"::One', 'BigInteger BigInteger');
        Observer.Verify();
    end;

#else
    [Test]
    procedure Overload_BigIntegerAgainstEnum()
    var
        Observer: Codeunit "Probe Observer";
        L: BigInteger;
        E: Enum "LT BB Enum A";
    begin
        Initialize();
        Observer.Observe('EnumOrInteger: L, L + 1', EnumOrInteger(L) + ' ' + EnumOrInteger(L + 1));
        Observer.Observe('EnumOrChar: L, L + 1', EnumOrChar(L) + ' ' + EnumOrChar(L + 1));
        Observer.Observe('EnumOrByte: L, L + 1', EnumOrByte(L) + ' ' + EnumOrByte(L + 1));
        Observer.Observe('EnumOrDuration: L, L + 1', EnumOrDuration(L) + ' ' + EnumOrDuration(L + 1));
        Observer.Observe('EnumOrOption: L, L + 1', EnumOrOption(L) + ' ' + EnumOrOption(L + 1));
        Observer.Observe('OptionOrBigInteger: E, Enum::"LT BB Enum A"::One', OptionOrBigInteger(E) + ' ' + OptionOrBigInteger(Enum::"LT BB Enum A"::One));
        Observer.Expect('EnumOrInteger: L, L + 1', 'Integer Integer');
        Observer.Expect('EnumOrChar: L, L + 1', 'Char Char');
        Observer.Expect('EnumOrByte: L, L + 1', 'Byte Byte');
        Observer.Expect('EnumOrDuration: L, L + 1', 'Duration Duration');
        Observer.Expect('EnumOrOption: L, L + 1', 'Option Option');
        Observer.Expect('OptionOrBigInteger: E, Enum::"LT BB Enum A"::One', 'Option Option');
        Observer.Verify();
    end;

#endif
    [Test]
    procedure Overload_TableAndExtension_EveryCaller()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LANG Overload Ext Row";
        Pag: Page "LANG Overload Ext Page";
        O: Option A,B;
    begin
        Initialize();
        Observer.Observe('public in the extension: table, by bare name, Rec, variable', Row.FromTable('SpreadPublic'));
        Observer.Observe('public in the extension: same extension, by bare name, variable', Row.FromExtension('SpreadPublic'));
        Observer.Observe('public in the extension: other extension, by bare name, variable', Row.FromOtherExtension('SpreadPublic'));
        Observer.Observe('public in the extension: codeunit', Row.SpreadPublic(O) + ' ' + Row.SpreadPublic(O::B));
        Observer.Observe('public in the extension: page, by bare name, Rec', Pag.FromPage('SpreadPublic'));
        Observer.Observe('public in the table: page, by bare name, Rec', Pag.FromPage('OwnPublic'));
        Observer.Observe('public in the table: table, in with', Row.FromTableInWith('OwnPublic'));
        Observer.Observe('public in the extension: table, in with', Row.FromTableInWith('SpreadPublic'));
        Observer.Observe('public in the table: codeunit, in with', CodeunitInWith('OwnPublic'));
        Observer.Observe('public in the extension: codeunit, in with', CodeunitInWith('SpreadPublic'));
        Observer.Observe('local in the extension: table, by bare name, Rec, variable', Row.FromTable('SpreadLocal'));
        Observer.Observe('local in the extension: same extension, by bare name, variable', Row.FromExtension('SpreadLocal'));
        Observer.Observe('local in the extension: other extension, by bare name, variable', Row.FromOtherExtension('SpreadLocal'));
        Observer.Observe('local in the extension: codeunit', Row.SpreadLocal(O) + ' ' + Row.SpreadLocal(O::B));
        Observer.Observe('local in the extension: page, by bare name, Rec', Pag.FromPage('SpreadLocal'));
        Observer.Observe('local in the table: page, by bare name, Rec', Pag.FromPage('OwnLocal'));
        Observer.Observe('local in the table: table, in with', Row.FromTableInWith('OwnLocal'));
        Observer.Observe('local in the extension: table, in with', Row.FromTableInWith('SpreadLocal'));
        Observer.Observe('local in the table: codeunit, in with', CodeunitInWith('OwnLocal'));
        Observer.Observe('local in the extension: codeunit, in with', CodeunitInWith('SpreadLocal'));
        Observer.Observe('protected in the extension: table, by bare name, Rec, variable', Row.FromTable('SpreadProtected'));
        Observer.Observe('protected in the extension: same extension, by bare name, variable', Row.FromExtension('SpreadProtected'));
        Observer.Observe('protected in the extension: other extension, by bare name, variable', Row.FromOtherExtension('SpreadProtected'));
        Observer.Observe('protected in the extension: codeunit', Row.SpreadProtected(O) + ' ' + Row.SpreadProtected(O::B));
        Observer.Observe('protected in the extension: page, by bare name, Rec', Pag.FromPage('SpreadProtected'));
        Observer.Observe('protected in the table: page, by bare name, Rec', Pag.FromPage('OwnProtected'));
        Observer.Observe('protected in the table: table, in with', Row.FromTableInWith('OwnProtected'));
        Observer.Observe('protected in the extension: table, in with', Row.FromTableInWith('SpreadProtected'));
        Observer.Observe('protected in the table: codeunit, in with', CodeunitInWith('OwnProtected'));
        Observer.Observe('protected in the extension: codeunit, in with', CodeunitInWith('SpreadProtected'));
        Observer.Observe('internal in the extension: table, by bare name, Rec, variable', Row.FromTable('SpreadInternal'));
        Observer.Observe('internal in the extension: same extension, by bare name, variable', Row.FromExtension('SpreadInternal'));
        Observer.Observe('internal in the extension: other extension, by bare name, variable', Row.FromOtherExtension('SpreadInternal'));
        Observer.Observe('internal in the extension: codeunit', Row.SpreadInternal(O) + ' ' + Row.SpreadInternal(O::B));
        Observer.Observe('internal in the extension: page, by bare name, Rec', Pag.FromPage('SpreadInternal'));
        Observer.Observe('internal in the table: page, by bare name, Rec', Pag.FromPage('OwnInternal'));
        Observer.Observe('internal in the table: table, in with', Row.FromTableInWith('OwnInternal'));
        Observer.Observe('internal in the extension: table, in with', Row.FromTableInWith('SpreadInternal'));
        Observer.Observe('internal in the table: codeunit, in with', CodeunitInWith('OwnInternal'));
        Observer.Observe('internal in the extension: codeunit, in with', CodeunitInWith('SpreadInternal'));
        Observer.Expect('public in the extension: table, by bare name, Rec, variable', 'table table table table table table');
        Observer.Expect('public in the extension: same extension, by bare name, variable', 'extension extension extension extension');
        Observer.Expect('public in the extension: other extension, by bare name, variable', 'extension extension extension extension');
        Observer.Expect('public in the extension: codeunit', 'extension extension');
        Observer.Expect('public in the extension: page, by bare name, Rec', 'extension extension extension extension');
        Observer.Expect('public in the table: page, by bare name, Rec', 'integer integer integer integer');
        Observer.Expect('public in the table: table, in with', 'integer integer');
        Observer.Expect('public in the extension: table, in with', 'table table');
        Observer.Expect('public in the table: codeunit, in with', 'integer integer');
        Observer.Expect('public in the extension: codeunit, in with', 'extension extension');
        Observer.Expect('local in the extension: table, by bare name, Rec, variable', 'table table table table table table');
        Observer.Expect('local in the extension: same extension, by bare name, variable', 'extension extension table table');
        Observer.Expect('local in the extension: other extension, by bare name, variable', 'table table table table');
        Observer.Expect('local in the extension: codeunit', 'table table');
        Observer.Expect('local in the extension: page, by bare name, Rec', 'table table table table');
        Observer.Expect('local in the table: page, by bare name, Rec', 'option option option option');
        Observer.Expect('local in the table: table, in with', 'option option');
        Observer.Expect('local in the extension: table, in with', 'table table');
        Observer.Expect('local in the table: codeunit, in with', 'option option');
        Observer.Expect('local in the extension: codeunit, in with', 'table table');
        Observer.Expect('protected in the extension: table, by bare name, Rec, variable', 'table table table table table table');
        Observer.Expect('protected in the extension: same extension, by bare name, variable', 'extension extension extension extension');
        Observer.Expect('protected in the extension: other extension, by bare name, variable', 'extension extension extension extension');
        Observer.Expect('protected in the extension: codeunit', 'table table');
        Observer.Expect('protected in the extension: page, by bare name, Rec', 'table table table table');
        Observer.Expect('protected in the table: page, by bare name, Rec', 'option option option option');
        Observer.Expect('protected in the table: table, in with', 'integer integer');
        Observer.Expect('protected in the extension: table, in with', 'table table');
        Observer.Expect('protected in the table: codeunit, in with', 'option option');
        Observer.Expect('protected in the extension: codeunit, in with', 'table table');
        Observer.Expect('internal in the extension: table, by bare name, Rec, variable', 'table table table table table table');
        Observer.Expect('internal in the extension: same extension, by bare name, variable', 'extension extension extension extension');
        Observer.Expect('internal in the extension: other extension, by bare name, variable', 'extension extension extension extension');
        Observer.Expect('internal in the extension: codeunit', 'extension extension');
        Observer.Expect('internal in the extension: page, by bare name, Rec', 'extension extension extension extension');
        Observer.Expect('internal in the table: page, by bare name, Rec', 'integer integer integer integer');
        Observer.Expect('internal in the table: table, in with', 'integer integer');
        Observer.Expect('internal in the extension: table, in with', 'table table');
        Observer.Expect('internal in the table: codeunit, in with', 'integer integer');
        Observer.Expect('internal in the extension: codeunit, in with', 'extension extension');
        Observer.Verify();
    end;

    local procedure CodeunitInWith(Which: Text): Text
    var
        Other: Record "LANG Overload Ext Row";
        O: Option A,B;
    begin
        case Which of
            'SpreadPublic':
                with Other do
                    exit(SpreadPublic(O) + ' ' + SpreadPublic(O::B));
            'OwnPublic':
                with Other do
                    exit(OwnPublic(O) + ' ' + OwnPublic(O::B));
            'SpreadLocal':
                with Other do
                    exit(SpreadLocal(O) + ' ' + SpreadLocal(O::B));
            'OwnLocal':
                with Other do
                    exit(OwnLocal(O) + ' ' + OwnLocal(O::B));
            'SpreadProtected':
                with Other do
                    exit(SpreadProtected(O) + ' ' + SpreadProtected(O::B));
            'OwnProtected':
                with Other do
                    exit(OwnProtected(O) + ' ' + OwnProtected(O::B));
            'SpreadInternal':
                with Other do
                    exit(SpreadInternal(O) + ' ' + SpreadInternal(O::B));
            'OwnInternal':
                with Other do
                    exit(OwnInternal(O) + ' ' + OwnInternal(O::B));
        end;
    end;

    local procedure TypeOf(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure TypeOf(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure TypeOf(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure TypeOf(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure TypeOf(P: Char): Text
    begin
        exit('Char');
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

    local procedure BigIntegerOrDecimal(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure BigIntegerOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure EnumOrOption(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrOption(P: Option C,D): Text
    begin
        exit('Option');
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

    local procedure DecimalOrVariant(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrVariant(P: Variant): Text
    begin
        exit('Variant');
    end;

    local procedure DecimalOrChar(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure DecimalOrChar(P: Char): Text
    begin
        exit('Char');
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

    local procedure EnumOrByte(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    local procedure EnumOrChar(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure EnumOrInteger(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure CharOrByte(P: Char): Text
    begin
        exit('Char');
    end;

    local procedure CharOrByte(P: Byte): Text
    begin
        exit('Byte');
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

    local procedure TypeOfNumber(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure TypeOfNumber(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    local procedure TypeOfNumber(P: Decimal): Text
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

    local procedure EnumOrDecimal(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    local procedure EnumOrDuration(P: Enum "LT BB Enum A"): Text
    begin
        exit('Enum');
    end;

    local procedure EnumOrDuration(P: Duration): Text
    begin
        exit('Duration');
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;
}
