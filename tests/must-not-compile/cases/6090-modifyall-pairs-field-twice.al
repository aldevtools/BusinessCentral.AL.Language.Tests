// Record.ModifyAll with several pairs (BC 30) names a field twice.
// @from 30
// @appjson {"runtime": "30.0"}
// @depends
// @expect AL0937 | The field 'A' cannot be specified more than once in a Record.ModifyAll call.
table 50000 "MNC ModifyAll Pairs Tw"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
}

codeunit 50001 "MNC ModifyAll Pairs Call Tw"
{
    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Tw";
        V: Integer;
    begin
        R.ModifyAll(A, 1, A, 2);
    end;
}
