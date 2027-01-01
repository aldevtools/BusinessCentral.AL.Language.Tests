// @expect AL0537 | Declaring views is only supported on pages of type List.
// A API page declares a view: AL0537 at the views keyword (only a List page takes views).
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Amount; Decimal) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

page 54028 "MNC PM P"
{
    PageType = API;
    SourceTable = "MNC PM T";
    APIPublisher = 'mnc';
    APIGroup = 'mnc';
    APIVersion = 'v1.0';
    EntityName = 'mncpm';
    EntitySetName = 'mncpms';
    DelayedInsert = true;
    ODataKeyFields = SystemId;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(no; Rec.No) { }
                field(amount; Rec.Amount) { }
            }
        }
    }

    views
    {
        view(V1)
        {
            Filters = where(Amount = filter(> 0));
        }
    }
}
