// @expect AL0537 | Declaring views is only supported on pages of type List.
// A PromptDialog page declares a view: AL0537 at the views keyword (only a List page takes views).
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
    PageType = PromptDialog;
    SourceTable = "MNC PM T";
    Extensible = false;
    SourceTableTemporary = true;

    layout
    {
        area(Prompt)
        {
            field(No; Rec.No) { }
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
