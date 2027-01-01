// @from 29
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0926 | The 'fields' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table whose fields section comes right after its protected var section (al-runner issue 10466): the three AL0104 of the missing fields section at the var section, then AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4987.
table 58880 "MNC SO4986 X"
{
    protected var
        X: Integer;

    fields
    {
        field(1; Id; Integer) { }
    }
}
