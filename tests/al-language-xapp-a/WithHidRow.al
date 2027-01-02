// A table whose app grants no access to its internal procedures, called by test codeunit 94657.
// local object: the access of its own procedures is under test
table 94695 "XA WithHid Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }

    procedure SamePublic(): Integer
    begin
        exit(Input);
    end;

    protected procedure SameProtected(): Integer
    begin
        exit(Input);
    end;

    internal procedure SameInternal(): Integer
    begin
        exit(Input);
    end;

    internal procedure Count(): Integer
    begin
        exit(900);
    end;

    local procedure Same(): Integer
    begin
        exit(Input);
    end;
}
