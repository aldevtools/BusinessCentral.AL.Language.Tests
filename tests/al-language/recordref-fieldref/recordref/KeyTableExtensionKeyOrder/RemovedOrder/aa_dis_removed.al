tableextension 74825 "LT KEO RO DisRem Removed" extends "LT KEO RO DisRem"
{
    fields
    {
        field(74825; B; Integer) { }
    }
    keys
    {
        key(BKey; B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
    }
}
