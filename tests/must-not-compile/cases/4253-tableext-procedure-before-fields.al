// @from 29
// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose procedure comes before its fields: AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4831.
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
