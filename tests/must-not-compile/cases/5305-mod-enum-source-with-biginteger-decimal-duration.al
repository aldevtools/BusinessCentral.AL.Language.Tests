// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// An Enum operand of mod stays AL0175 with a BigInteger, a Decimal or a Duration operand whatever the source of the Enum operand is: a table field, a procedure parameter
// (by value and var), a global variable, a procedure call result and an array element, on either side. The variable and literal sources are case 5301.
enum 50010 "MNC Src Enum"
{
    value(0; A) { }
    value(1; B) { }
}

table 50011 "MNC Src Table"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Enum "MNC Src Enum") { }
    }
}

codeunit 50012 "MNC Src Enum mod"
{
    var
        G: Enum "MNC Src Enum";

    local procedure Call(): Enum "MNC Src Enum"
    begin
    end;

    procedure Cells(P: Enum "MNC Src Enum"; var VP: Enum "MNC Src Enum")
    var
        R: Record "MNC Src Table";
        Arr: array[3] of Enum "MNC Src Enum";
        d: Decimal;
        b: BigInteger;
        u: Duration;
        V: Variant;
    begin
        V := R.Kind mod d;
        V := d mod R.Kind;
        V := P mod d;
        V := d mod P;
        V := VP mod d;
        V := d mod VP;
        V := G mod d;
        V := d mod G;
        V := Call() mod d;
        V := d mod Call();
        V := Arr[2] mod d;
        V := d mod Arr[2];
        V := R.Kind mod b;
        V := b mod R.Kind;
        V := P mod b;
        V := b mod P;
        V := VP mod b;
        V := b mod VP;
        V := G mod b;
        V := b mod G;
        V := Call() mod b;
        V := b mod Call();
        V := Arr[2] mod b;
        V := b mod Arr[2];
        V := R.Kind mod u;
        V := u mod R.Kind;
        V := P mod u;
        V := u mod P;
        V := VP mod u;
        V := u mod VP;
        V := G mod u;
        V := u mod G;
        V := Call() mod u;
        V := u mod Call();
        V := Arr[2] mod u;
        V := u mod Arr[2];
    end;
}
