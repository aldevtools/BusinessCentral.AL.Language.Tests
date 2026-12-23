// The first pair of Record.ModifyAll (BC 30) names a field of another variable of the same table.
// @from 30
// @appjson {"runtime": "30.0"}
// @depends
// @expect AL0166 | Argument 1: must be a member (field, property, or variable), not an expression or constant.
table 50000 "MNC ModifyAll Pairs First"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
}

codeunit 50001 "MNC ModifyAll Pairs Call First"
{
    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs First";
        Other: Record "MNC ModifyAll Pairs First";
    begin
        R.ModifyAll(Other.A, 1, R.B, 2);
    end;
}
