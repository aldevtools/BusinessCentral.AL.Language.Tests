// @from 29
// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with fields, a procedure, then keys: AL0926 at keys; no AL0104, fields comes first.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4828.
table 56498 "MNC SO4250 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    procedure P()
    begin
    end;
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
