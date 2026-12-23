// The second pair of Record.ModifyAll (BC 30) names a field of a record of another table.
// @from 30
// @appjson {"runtime": "30.0"}
// @depends
// @expect AL0166 | Argument 3: must be a member (field, property, or variable), not an expression or constant.
table 50000 "MNC ModifyAll Pairs Own"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
    }
}

table 50001 "MNC ModifyAll Pairs Foreign"
{
    fields
    {
        field(1; PK; Integer) { }
        field(9; C; Integer) { }
    }
}

codeunit 50002 "MNC ModifyAll Pairs Call For"
{
    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Own";
        Other: Record "MNC ModifyAll Pairs Foreign";
    begin
        R.ModifyAll(R.A, 1, Other.C, 2);
    end;
}
