// The second pair of Record.ModifyAll (BC 30) names a field only the enclosing table has, not the receiver.
// @from 30
// @appjson {"runtime": "30.0"}
// @depends
// @expect AL0166 | Argument 3: must be a member (field, property, or variable), not an expression or constant.
table 50000 "MNC ModifyAll Pairs Recv"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
}

table 50001 "MNC ModifyAll Pairs Outer"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; "Only Outer"; Integer) { }
    }

    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Recv";
    begin
        R.ModifyAll(A, 1, "Only Outer", 2);
    end;
}
