// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'V1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'V3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// Three views that change the layout (modify), with SharedLayout absent, false and true, on a page of every PageType other than List and on a page without PageType (the RoleCenter page has no control, so its layouts are empty): AL0537 at each views keyword and AL0577 at the layout of the views without SharedLayout and with true, not with false.
controladdin "MNC PM CA"
{
}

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
            layout
            {
                modify(no) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(no) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(no) { Visible = false; }
            }
        }
    }
}

page 54053 "MNC PM P1"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54054 "MNC PM P2"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54055 "MNC PM P3"
{
    PageType = ConfigurationDialog;
    SourceTable = "MNC PM T";
    Extensible = false;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(No; Rec.No) { }
            }
        }
    }

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54056 "MNC PM P4"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54057 "MNC PM P5"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54058 "MNC PM P6"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54059 "MNC PM P7"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54060 "MNC PM P8"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54061 "MNC PM P9"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54062 "MNC PM P10"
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
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54063 "MNC PM P11"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54064 "MNC PM P12"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54065 "MNC PM P13"
{
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
        }
    }

    views
    {
        view(V1)
        {
            layout
            {
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
            }
        }
    }
}

page 54066 "MNC PM P14"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54067 "MNC PM P15"
{
    PageType = UserControlHost;
    SourceTable = "MNC PM T";

    layout
    {
        area(Content)
        {
            usercontrol(UC; "MNC PM CA") { }
        }
    }

    views
    {
        view(V1)
        {
            layout
            {
                modify(UC) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(UC) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(UC) { Visible = false; }
            }
        }
    }
}

page 54068 "MNC PM P16"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54069 "MNC PM P17"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}

page 54070 "MNC PM P18"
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

    views
    {
        view(V1)
        {
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V2)
        {
            SharedLayout = false;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
        view(V3)
        {
            SharedLayout = true;
            layout
            {
                modify(No) { Visible = false; }
            }
        }
    }
}
