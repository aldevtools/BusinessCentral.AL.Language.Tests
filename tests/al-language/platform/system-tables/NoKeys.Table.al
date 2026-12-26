// Probe (AL Runner issue 10802). Codeunit 73826 "LT RKR Removed Key Rows" reads these objects.
table 73833 "LT RKR NK Live Gone"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 73833 "LT RKR NK Live Gone Ext" extends "LT RKR NK Live Gone"
{
    fields
    {
        field(73833; ELive; Integer) { }
        field(73834; EGone; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
        key(EGoneKey; EGone) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
    }
}

table 73834 "LT RKR NK Gone"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 73834 "LT RKR NK Gone Ext" extends "LT RKR NK Gone"
{
    fields
    {
        field(73835; EGone; Integer) { }
    }
    keys
    {
        key(EGoneKey; EGone) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
    }
}
