// Probe (AL Runner issue 10802). Codeunit 74826 "LT KEO Removed Order" reads these objects. The extension that declares the
// Removed key has the higher object id and the file that comes first by path, so object order and path order differ.
table 74820 "LT KEO RO LiveRem"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

table 74822 "LT KEO RO TwoRem"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

table 74824 "LT KEO RO DisRem"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}
