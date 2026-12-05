// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose procedure comes before its fields: AL0926 at fields.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56503 "MNC SO4253 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 56504 "MNC SO4253 TE" extends "MNC SO4253 T"
{
    procedure P()
    begin
    end;
    fields
    {
        field(54261; Extra; Integer) { }
    }
}
