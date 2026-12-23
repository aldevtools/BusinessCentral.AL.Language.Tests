// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own pages, one per PageType, in this file
// One page per PageType, each with the same fields, for the CaptionClass tests of a page open
// local object: the page type is what the tests check.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

page 97800 "LT CapPg ListPart"
{
    PageType = ListPart;
    SourceTable = "LT CapPg Line";
    Caption = 'CapPg ListPart';

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
    }
}

page 97801 "LT CapPg CardPart"
{
    PageType = CardPart;
    SourceTable = "LT CapPg Line";
    Caption = 'CapPg CardPart';

    layout
    {
        area(Content)
        {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
        }
    }
}

page 97802 "LT CapPg Card"
{
    PageType = Card;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg Card';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
    }
}

page 97803 "LT CapPg CardP"
{
    PageType = Card;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg CardP';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
            part(Lines; "LT CapPg ListPart") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Fact; "LT CapPg CardPart") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
}

page 97724 "LT CapPg List"
{
    PageType = List;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg List';

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "LT CapPg CardPart") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
}

page 97725 "LT CapPg Document"
{
    PageType = Document;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg Document';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
            part(Lines; "LT CapPg ListPart") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Fact; "LT CapPg CardPart") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
}

page 97726 "LT CapPg Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg Worksheet';

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
    }
}

page 97804 "LT CapPg ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg ListPlus';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
            part(Lines; "LT CapPg ListPart") { ApplicationArea = All; }
        }
    }
}

page 97728 "LT CapPg StdDialog"
{
    PageType = StandardDialog;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg StdDialog';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
    }
}

page 97729 "LT CapPg Navigate"
{
    PageType = NavigatePage;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg Navigate';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
    }
}

page 97730 "LT CapPg Confirm"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT CapPg Row";
    Caption = 'CapPg Confirm';

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(XS; Rec.XS) { ApplicationArea = All; }
                field(XN; Rec.XN) { ApplicationArea = All; }
                field(XT; Rec.XT) { ApplicationArea = All; }
                field(X3; Rec.X3) { ApplicationArea = All; }
                field(XE; Rec.XE) { ApplicationArea = All; }
                field(LS; Rec.LS) { ApplicationArea = All; }
                field(CP; Rec.CP) { ApplicationArea = All; }
            }
        }
    }
}

page 97731 "LT CapPg RoleC"
{
    PageType = RoleCenter;
    Caption = 'CapPg RoleC';

    layout
    {
        area(RoleCenter)
        {
            part(Lines; "LT CapPg ListPart") { ApplicationArea = All; }
            part(Fact; "LT CapPg CardPart") { ApplicationArea = All; }
        }
    }
}
