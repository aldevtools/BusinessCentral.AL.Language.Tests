// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: TiReadEventObjects.al (table 73600)
// Probe: fields for tests/al-language/datatypes/record/data-type/TiReadEventTests.al (FieldRef.CalcField and FieldRef.Relation).
// BC versions: 27 - 29

// local object: one FlowField and one field with a table relation on "LT TI Read Row", for CalcField and FieldRef.Relation
tableextension 73608 "LT TI Read Row Ext" extends "LT TI Read Row"
{
    fields
    {
        field(73608; "LT TI Ref Rows"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TI Read Row" where(Code = field(Code)));
        }
        field(73609; "LT TI Ref Link"; Code[20])
        {
            TableRelation = "LT TI Read Row".Code;
        }
    }
}
