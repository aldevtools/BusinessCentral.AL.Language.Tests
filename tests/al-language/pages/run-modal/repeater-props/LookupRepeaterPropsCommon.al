// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-freezecolumn-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: none. Objects only, no tests.
// Probe (values observed on BC 28.5 on 2026-12-25; not observed on BC 27 or 29). Area: the row table of the repeater property cells in LookupRepeaterProps*.al.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 76392 "PLR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Num; Integer) { InitValue = 0; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}
