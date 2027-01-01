// @from 29
// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table whose keys section comes right after its protected var section (al-runner issue 10466): AL0926 at keys.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4991.
table 58884 "MNC SO4990 X"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    protected var
        X: Integer;

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}
