// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

table 80098 "FPH B IntKey"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Number; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Number) { Clustered = true; }
    }
}

table 80099 "FPH B CodeId"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
