// local object: the test needs a field whose OnValidate sets the language
table 72036 "HTTP Mock Status Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Language; Integer)
        {
            trigger OnValidate()
            begin
                GlobalLanguage(Language);
            end;
        }
    }

    keys
    {
        key(PK; "Entry No.") { }
    }
}
