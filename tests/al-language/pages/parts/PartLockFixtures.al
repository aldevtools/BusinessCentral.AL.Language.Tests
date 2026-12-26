// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: table 68004 "LT PLN Head" (used by PartLockAfterChanges.al and PartLockTableProperty.al)
// Probe (al-runner pull request 11844): the host table of the pages that are opened for view. "Line Count" is a
//   FlowField that such a page holds as a hidden field.
// BC versions: 27, 28, 29

table 68004 "LT PLN Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'No.'; }
        field(2; Open; Boolean) { Caption = 'Open'; }
        field(3; "Line Count"; Integer)
        {
            Caption = 'Line Count';
            FieldClass = FlowField;
            CalcFormula = count("LT PEM Line");
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
