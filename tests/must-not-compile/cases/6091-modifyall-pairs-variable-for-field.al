// A variable where the second pair of Record.ModifyAll (BC 30) names a field.
// @from 30
// @appjson {"runtime": "30.0"}
// @depends
// @expect AL0166 | Argument 3: must be a member (field, property, or variable), not an expression or constant.
table 50000 "MNC ModifyAll Pairs Var"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
}

codeunit 50001 "MNC ModifyAll Pairs Call Var"
{
    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Var";
        V: Integer;
    begin
        R.ModifyAll(A, 1, V, 2);
    end;
}
