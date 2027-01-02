// local object: the test reads the rows BC derives from these profiles, profile extensions and page customizations themselves
// Fixtures of tests/al-language/profiles/profile-page-metadata/TestAllProfilePageMetadata.al: a profile with a page customization in a dependency app.

page 54075 "PMD Xa Role Center"
{
    PageType = RoleCenter;
    ApplicationArea = All;
    UsageCategory = None;
}

page 54076 "PMD Xa Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Amount; Amount) { ApplicationArea = All; Caption = 'Amount'; }
            field(Remark; Remark) { ApplicationArea = All; Caption = 'Remark'; }
        }
    }

    var
        Amount: Integer;
        Remark: Text;
}

pagecustomization "PMD Xa Cust" customizes "PMD Xa Card"
{
    layout
    {
        modify(Remark) { Visible = false; }
    }
}

profile "PMD XA PLAIN"
{
    Caption = 'PMD XA PLAIN';
    RoleCenter = "PMD Xa Role Center";
    Enabled = false;
    Customizations = "PMD Xa Cust";
}

profile "PMD XA EXTENDED"
{
    Caption = 'PMD XA EXTENDED';
    RoleCenter = "PMD Xa Role Center";
    Enabled = false;
    Customizations = "PMD Xa Cust";
}

profile "PMD XA EMPTY"
{
    Caption = 'PMD XA EMPTY';
    RoleCenter = "PMD Xa Role Center";
    Enabled = false;
}
