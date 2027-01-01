// Fixtures of the CloseReadsCell tests (al-runner issue 11726).
// singleinstance-shared-on-purpose: every test takes the log empty before it records, so no codeunit reads what another left.

table 75065 "CRN Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CRN List G";

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[50]) { }
        field(3; "Host No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 75066 "CRN Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Row No."; Code[10]) { TableRelation = "CRN Row"; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 75415 "CRN Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];

    procedure Add(Entry: Text)
    begin
        Entries.Add(Entry);
    end;

    // More than 12 entries: the count, the first three and the last three.
    procedure Take() Taken: Text
    var
        i: Integer;
    begin
        for i := 1 to Entries.Count() do
            if (Entries.Count() <= 12) or (i <= 3) or (i > Entries.Count() - 3) then
                Taken += Entries.Get(i) + ' ';
        Taken := Taken.TrimEnd(' ');
        if Entries.Count() > 12 then
            Taken := Format(Entries.Count()) + ': ' + Taken;
        Clear(Entries);
    end;
}
