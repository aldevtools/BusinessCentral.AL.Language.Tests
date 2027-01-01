// Record.ModifyAll with several field and value pairs does not compile up to BC 29: only the first argument resolves as a
// field name, so the second field name is read as an identifier of the codeunit.
// @until 29
// @depends
// @expect AL0118 | The name 'B' does not exist in the current context.
table 50000 "MNC ModifyAll Pairs Old"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
}

codeunit 50001 "MNC ModifyAll Pairs Call Old"
{
    procedure ChangeRows()
    var
        R: Record "MNC ModifyAll Pairs Old";
    begin
        R.ModifyAll(A, 1, B, 2);
    end;
}
