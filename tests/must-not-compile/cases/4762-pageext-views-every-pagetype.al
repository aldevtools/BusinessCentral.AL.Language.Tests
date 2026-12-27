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
// A page extension adds a view to a page of each type other than List and Card whose pages can be extended (4766 holds the four whose pages cannot): AL0537 at each extension's views keyword.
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

pageextension 54224 "MNC PM PE0" extends "MNC PM P0"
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

pageextension 54225 "MNC PM PE1" extends "MNC PM P1"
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

pageextension 54226 "MNC PM PE2" extends "MNC PM P2"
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

pageextension 54227 "MNC PM PE3" extends "MNC PM P3"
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

pageextension 54228 "MNC PM PE4" extends "MNC PM P4"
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

pageextension 54229 "MNC PM PE5" extends "MNC PM P5"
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

pageextension 54230 "MNC PM PE6" extends "MNC PM P6"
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

pageextension 54231 "MNC PM PE7" extends "MNC PM P7"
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

pageextension 54232 "MNC PM PE8" extends "MNC PM P8"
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

pageextension 54233 "MNC PM PE9" extends "MNC PM P9"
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

pageextension 54234 "MNC PM PE10" extends "MNC PM P10"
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

pageextension 54235 "MNC PM PE11" extends "MNC PM P11"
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

pageextension 54236 "MNC PM PE12" extends "MNC PM P12"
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
