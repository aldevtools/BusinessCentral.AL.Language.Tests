// The receiver of Record.ModifyAll (BC 30) is a function result and the second pair names a field through a variable.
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

codeunit 50001 "MNC ModifyAll Pairs Call Recv"
{
    procedure GetRow(): Record "MNC ModifyAll Pairs Recv"
    begin
    end;

    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Recv";
    begin
        GetRow().ModifyAll(A, 1, R.B, 2);
    end;
}
