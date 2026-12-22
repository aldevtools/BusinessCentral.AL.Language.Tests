// @expect AL0797 | Table 'MNC Moved 5525' is moved. Reason: Moved to another app.. Tag: 1.0.
// A conditional TableRelation names a Moved table in one branch only; the other branch names a table that is not moved
// (al-runner issue 10956). 5553 has the same layout with a filter() condition on an Integer field; this case has a const()
// condition on an Option field, so AL0797 is pinned for both condition kinds, which a reader of TableRelation parses apart.
table 55527 "MNC Moved 5525"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 55528 "MNC Other 5525"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 55529 "MNC Source 5525"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; ToEither; Code[20])
        {
            TableRelation = if (Kind = const(A)) "MNC Moved 5525"
            else "MNC Other 5525";
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
