// @from 29
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0926 | The 'fields' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table whose first member is a procedure with an attribute: the three AL0104 at the attribute, AL0926 at fields and keys.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4825.
table 56495 "MNC SO4247 T"
{
    [IntegrationEvent(false, false)]
    procedure OnSomething()
    begin
    end;
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
