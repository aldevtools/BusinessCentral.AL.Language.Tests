// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
tableextension 83165 "OVM Cell Row Ext" extends "OVM Cell Row"
{
    fields
    {
        modify(ModCap) { OptionCaption = 'One,Two,Three'; }
    }
}
