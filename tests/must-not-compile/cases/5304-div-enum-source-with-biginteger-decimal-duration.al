// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Duration' and 'Enum "MNC Src Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Decimal'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Src Enum"' and 'Duration'
// An Enum operand of div stays AL0175 with a BigInteger, a Decimal or a Duration operand whatever the source of the Enum operand is: a table field, a procedure parameter
// (by value and var), a global variable, a procedure call result and an array element, on either side. The variable and literal sources are case 5300.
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

codeunit 50012 "MNC Src Enum div"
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
        V := R.Kind div d;
        V := d div R.Kind;
        V := P div d;
        V := d div P;
        V := VP div d;
        V := d div VP;
        V := G div d;
        V := d div G;
        V := Call() div d;
        V := d div Call();
        V := Arr[2] div d;
        V := d div Arr[2];
        V := R.Kind div b;
        V := b div R.Kind;
        V := P div b;
        V := b div P;
        V := VP div b;
        V := b div VP;
        V := G div b;
        V := b div G;
        V := Call() div b;
        V := b div Call();
        V := Arr[2] div b;
        V := b div Arr[2];
        V := R.Kind div u;
        V := u div R.Kind;
        V := P div u;
        V := u div P;
        V := VP div u;
        V := u div VP;
        V := G div u;
        V := u div G;
        V := Call() div u;
        V := u div Call();
        V := Arr[2] div u;
        V := u div Arr[2];
    end;
}
