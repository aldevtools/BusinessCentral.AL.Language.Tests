// Moved stub of cross-app fixture A's table 95846 (MvXaNsTable.al) in the same namespace, with a field 3 "Stub Note" the live
// table lacks. An app on this fixture only: a Record variable with the namespace-qualified name compiles and binds this stub (case
// 4133, 4134); the plain name under `using` and Database:: in both spellings give AL0797 (cases 4131, 4132 and 5579). Al-runner PR 10276.
// local object: the Moved stub itself is under test.
namespace ALLanguage.MovedProbe;

table 95846 "LT MV XA Ns Row"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; "Stub Note"; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
