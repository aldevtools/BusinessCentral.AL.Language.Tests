// The dependency table of test codeunit 73828 (KeyRefActiveDisabledKeyDep.al): the keys of a table that another app than the
// test codeunit declares. Shared fixture: do not change it, add a new one.
table 60992 "LT KDS Dep Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Off; Integer) { }
        field(3; OffSum; Integer) { }
        field(4; OffUni; Integer) { }
        field(5; OffPend; Integer) { }
        field(6; Live; Integer) { }
        field(7; Amt; Decimal) { }
    }

    keys
    {
        key(PK; Id) { }
        key(DOff; Off) { Enabled = false; }
        key(DOffSum; OffSum) { Enabled = false; SumIndexFields = Amt; }
        key(DOffUni; OffUni) { Enabled = false; Unique = true; }
        key(DOffPend; OffPend) { Enabled = false; ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
        key(DLive; Live) { }
    }
}
