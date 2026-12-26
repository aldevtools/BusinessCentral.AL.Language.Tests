// Live tables of cross-app fixture A for the run time of Moved tables (tests/al-language/datatypes/record/insert/MvMovedRuntime*.al).
// Their Moved stubs: 56933, 56934 and 56935 in fixture B (MvXbRuntimeStubs.al); "LT MVR Twin" in fixture N (MvXnRuntimeTwinStub.al),
// an app that does not depend on A.
// local object: the Moved state of a table's declarations is under test.

table 56933 "LT MVR XA Row"
{
    Caption = 'Live caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
