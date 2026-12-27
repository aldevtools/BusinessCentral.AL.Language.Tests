// @from 29
// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table whose keys section comes right after its var section (al-runner issue 10466): AL0926 at keys.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4989.
table 58882 "MNC SO4988 X"
{
    fields
    {
        field(1; Id; Integer) { }
    }

    var
        X: Integer;

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}
