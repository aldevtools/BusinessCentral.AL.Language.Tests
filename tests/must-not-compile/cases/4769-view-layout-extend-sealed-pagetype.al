// @expect AL0454 | The Page "MNC PM P0" of type API cannot be extended
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0454 | The Page "MNC PM P0" of type API cannot be extended
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0564 | The object Page 'MNC PM P1' is not extensible
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0564 | The object Page 'MNC PM P2' is not extensible
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0564 | The object Page 'MNC PM P3' is not extensible
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A page extension and a page customization each add three views that change the layout (modify), with SharedLayout absent, false and true, to an API, ConfigurationDialog, PromptDialog and UserControlHost page, whose pages cannot be extended: AL0537 at each views keyword and AL0577 at the layout of the views without SharedLayout and with true, not with false, besides AL0454 at both for API and AL0564 at the extension for the other three (see 4766).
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
}

pageextension 54224 "MNC PM PE0" extends "MNC PM P0"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout
                {
                    modify(no) { Visible = false; }
                }
            }
            view(E2)
            {
                SharedLayout = false;
                layout
                {
                    modify(no) { Visible = false; }
                }
            }
            view(E3)
            {
                SharedLayout = true;
                layout
                {
                    modify(no) { Visible = false; }
                }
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
            view(C1)
            {
                layout
                {
                    modify(no) { Visible = false; }
                }
            }
            view(C2)
            {
                SharedLayout = false;
                layout
                {
                    modify(no) { Visible = false; }
                }
            }
            view(C3)
            {
                SharedLayout = true;
                layout
                {
                    modify(no) { Visible = false; }
                }
            }
        }
    }
}

page 54053 "MNC PM P1"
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
}

pageextension 54225 "MNC PM PE1" extends "MNC PM P1"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(E2)
            {
                SharedLayout = false;
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(E3)
            {
                SharedLayout = true;
                layout
                {
                    modify(No) { Visible = false; }
                }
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
            view(C1)
            {
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(C2)
            {
                SharedLayout = false;
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(C3)
            {
                SharedLayout = true;
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
        }
    }
}

page 54054 "MNC PM P2"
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
}

pageextension 54226 "MNC PM PE2" extends "MNC PM P2"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(E2)
            {
                SharedLayout = false;
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(E3)
            {
                SharedLayout = true;
                layout
                {
                    modify(No) { Visible = false; }
                }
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
            view(C1)
            {
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(C2)
            {
                SharedLayout = false;
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
            view(C3)
            {
                SharedLayout = true;
                layout
                {
                    modify(No) { Visible = false; }
                }
            }
        }
    }
}

page 54055 "MNC PM P3"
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
}

pageextension 54227 "MNC PM PE3" extends "MNC PM P3"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout
                {
                    modify(UC) { Visible = false; }
                }
            }
            view(E2)
            {
                SharedLayout = false;
                layout
                {
                    modify(UC) { Visible = false; }
                }
            }
            view(E3)
            {
                SharedLayout = true;
                layout
                {
                    modify(UC) { Visible = false; }
                }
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
            view(C1)
            {
                layout
                {
                    modify(UC) { Visible = false; }
                }
            }
            view(C2)
            {
                SharedLayout = false;
                layout
                {
                    modify(UC) { Visible = false; }
                }
            }
            view(C3)
            {
                SharedLayout = true;
                layout
                {
                    modify(UC) { Visible = false; }
                }
            }
        }
    }
}
