// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key, Integer primary key), Probe Observer (69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); every literal asserted below is what those tiers produced, all three gave identical values.
// Facts: a Decimal with more than 20 decimals used as a primary key field (Pk) and as a unique secondary key field (Uq).
//   Stored row values S have 20, 21 or 28 decimals, both signs; neighbour rows lo and hi lie one unit of the 20th decimal below and above. Lookup values L have 20, 21 or 28 decimals.
//   Values are shown as head+tail: head is the value cut at 10 decimals, tail the rest in units of 1e-20 (the AL Decimal keeps 18 significant digits, and Format shows 18 decimals).
//   - A key value is stored cut to 20 decimals toward zero, not rounded; S20, S21 and S28 store the same row (insert of a longer new value too).
//   - Get, Modify, Delete, Rename, Insert and every filter that needs more than "=" use the cut value for any L.
//   - Pk: SetRange or SetFilter with "=" and L21 or L28 has Count 1, but FindFirst, FindLast and FindSet find nothing; Uq finds the row. Uq Find("=") with the Id filled
//     does not find the row for L21 and L28 either; Pk Find("=") does. Find(">=") and Find("<=") skip an equal row for every precision;
//     this is not Decimal-specific: RcAGetFind.al Find_SearchStrings_Neighbours pins it for an Integer key (geExact: Find(">=") on key 40 gives 50), Control.al has it at 2 decimals.
//   - The duplicate-key errors of Insert, Rename and Modify show the value rounded at 18 decimals.
// Version differences: none.
// BC versions: 27, 28, 29
// local object: the probe needs its own tables with a Decimal primary key and a unique Decimal key.


table 76114 "DKC Pk"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 76115 "DKC Uq"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }
}
