// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// A page customization adds a view to a page of each type other than List and Card whose pages can be extended and to a page without PageType, and one with an empty addlast customizes a Card page: AL0537 at each customization's views keyword.
table 54026 "MNC PM T"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; Amount; Decimal) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

page 54052 "MNC PM P0"
{
    PageType = CardPart;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC0" customizes "MNC PM P0"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54053 "MNC PM P1"
{
    PageType = ConfirmationDialog;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC1" customizes "MNC PM P1"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54054 "MNC PM P2"
{
    PageType = Document;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC2" customizes "MNC PM P2"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54055 "MNC PM P3"
{
    PageType = HeadlinePart;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC3" customizes "MNC PM P3"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54056 "MNC PM P4"
{
    PageType = ListPart;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC4" customizes "MNC PM P4"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54057 "MNC PM P5"
{
    PageType = ListPlus;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC5" customizes "MNC PM P5"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54058 "MNC PM P6"
{
    PageType = NavigatePage;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC6" customizes "MNC PM P6"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54059 "MNC PM P7"
{
    PageType = ReportPreview;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC7" customizes "MNC PM P7"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54060 "MNC PM P8"
{
    PageType = ReportProcessingOnly;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC8" customizes "MNC PM P8"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54061 "MNC PM P9"
{
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
        }
    }
}

pagecustomization "MNC PM PC9" customizes "MNC PM P9"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54062 "MNC PM P10"
{
    PageType = StandardDialog;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC10" customizes "MNC PM P10"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54063 "MNC PM P11"
{
    PageType = Worksheet;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC11" customizes "MNC PM P11"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54064 "MNC PM P12"
{
    PageType = XmlPort;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC12" customizes "MNC PM P12"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54065 "MNC PM P13"
{
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC13" customizes "MNC PM P13"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Caption = 'x';
            }
        }
    }
}

page 54066 "MNC PM P14"
{
    PageType = Card;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec.No) { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}

pagecustomization "MNC PM PC14" customizes "MNC PM P14"
{
    views
    {
        addlast
        {
        }
    }
}
