// @expect AL0797 | Table 'MNC Moved 5601' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5601' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5601' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5601' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page: the trigger of a field control, of a Pending field control, of an action and OnOpenPage: Database::, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57845 "MNC Moved 5601"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57846 "MNC Host 5601"
{
    
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 57847 "MNC Page 5601"
{
    PageType = Card;
    SourceTable = "MNC Host 5601";

    layout
    {
        area(Content)
        {
            field(X; Rec.X)
            {
                trigger OnValidate()
        var I: Integer; begin I := Database::"MNC Moved 5601"; end;
            }
            field(Id; Rec.Id)
            {
                ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
                trigger OnValidate()
        var I: Integer; begin I := Database::"MNC Moved 5601"; end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(A)
            {
                trigger OnAction()
        var I: Integer; begin I := Database::"MNC Moved 5601"; end;
            }
        }
    }

    trigger OnOpenPage()
        var I: Integer; begin I := Database::"MNC Moved 5601"; end;
}
