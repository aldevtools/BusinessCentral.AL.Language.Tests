// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// local object: no shared fixture has a FlowFilter or an extension field of the types Integer, Date and Code.

table 96105 "REC FRef Convert Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Integer Filter"; Integer) { FieldClass = FlowFilter; }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(4; "Code Filter"; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 96105 "REC FRef Convert Row Ext" extends "REC FRef Convert Row"
{
    fields
    {
        field(96105; "Extension Integer"; Integer) { }
        field(96106; "Extension Date"; Date) { }
        field(96107; "Extension Code"; Code[20]) { }
    }
}
