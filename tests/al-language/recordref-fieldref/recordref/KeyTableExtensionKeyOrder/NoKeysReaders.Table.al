// Probe (AL Runner issue 10802). Codeunit 74761 "LT KEO No Keys Readers" reads these objects.
table 74730 "LT KEO NK Get"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74730 "LT KEO NK Get Ext" extends "LT KEO NK Get"
{
    fields
    {
        field(74750; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74731 "LT KEO NK Dup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74731 "LT KEO NK Dup Ext" extends "LT KEO NK Dup"
{
    fields
    {
        field(74751; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74732 "LT KEO NK Order"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74732 "LT KEO NK Order Ext" extends "LT KEO NK Order"
{
    fields
    {
        field(74752; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74733 "LT KEO NK SetKey"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74733 "LT KEO NK SetKey Ext" extends "LT KEO NK SetKey"
{
    fields
    {
        field(74753; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74734 "LT KEO NK KeyNo"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74734 "LT KEO NK KeyNo Ext" extends "LT KEO NK KeyNo"
{
    fields
    {
        field(74754; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74735 "LT KEO NK View"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74735 "LT KEO NK View Ext" extends "LT KEO NK View"
{
    fields
    {
        field(74755; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74736 "LT KEO NK RefKey"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74736 "LT KEO NK RefKey Ext" extends "LT KEO NK RefKey"
{
    fields
    {
        field(74756; ELive; Integer) { }
    }
    keys
    {
        key(ELiveKey; ELive) { }
    }
}

table 74737 "LT KEO NK Sift"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 74737 "LT KEO NK Sift Ext" extends "LT KEO NK Sift"
{
    fields
    {
        field(74757; ELive; Integer) { }
        field(74780; Amount; Decimal) { }
    }
    keys
    {
        key(ELiveKey; ELive) { Enabled = false; SumIndexFields = Amount; }
    }
}
