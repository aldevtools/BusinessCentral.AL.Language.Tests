// A literal where the second pair of Record.ModifyAll (BC 30) names a field.
// @from 30
// @appjson {"runtime": "30.0"}
// @depends
// @expect AL0166 | Argument 3: must be a member (field, property, or variable), not an expression or constant.
table 50000 "MNC ModifyAll Pairs Lit"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
}

codeunit 50001 "MNC ModifyAll Pairs Call Lit"
{
    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Lit";
        V: Integer;
    begin
        R.ModifyAll(A, 1, 2, 3);
    end;
}
