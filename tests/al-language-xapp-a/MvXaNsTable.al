// Live table of cross-app fixture A in a namespace; its Moved stub in fixture B (MvXbNsStub.al) has the same namespace, id and
// name and a field 3 "Stub Note" this table lacks. Compile cases: tests/must-not-compile/cases/4130 to 4134 (al-runner PR 10276).
// local object: the owner app of the table is under test.
namespace ALLanguage.MovedProbe;

table 95846 "LT MV XA Ns Row"
{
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
