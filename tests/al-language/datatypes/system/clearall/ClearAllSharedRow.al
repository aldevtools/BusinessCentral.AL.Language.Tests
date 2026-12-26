// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures: the table of the four ClearAllShared files (ListInt, ListText, DictInt, DictText) of this folder; local object 84476
// Probe: al-runner issue 10622; see ClearAllSharedListInt.al for the facts.

// local object: the row of the temporary record the stores hold
table 84476 "CSL Row"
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
