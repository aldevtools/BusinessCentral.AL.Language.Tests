// local object: the test reads the rows BC derives from these profiles, profile extensions and page customizations themselves
// Fixtures of TestAllProfilePageMetadata.al. Every profile except PMD ENABLED is disabled, so none of the others is a
// role center candidate.

page 86413 "PMD Role Center"
{
    PageType = RoleCenter;
    ApplicationArea = All;
    UsageCategory = None;
}

page 86414 "PMD Card A"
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

page 86415 "PMD Card B"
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

page 86416 "PMD Card C"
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

page 86417 "PMD Card Unlisted"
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

pagecustomization "PMD Cust A" customizes "PMD Card A"
{
    layout
    {
        modify(Remark) { Visible = false; }
    }
}

pagecustomization "PMD Cust B" customizes "PMD Card B"
{
    layout
    {
        modify(Remark) { Visible = false; }
    }
}

pagecustomization "PMD Cust C" customizes "PMD Card C"
{
}

// No profile lists this customization.
pagecustomization "PMD Cust Unlisted" customizes "PMD Card Unlisted"
{
    layout
    {
        modify(Remark) { Visible = false; }
    }
}

pagecustomization "PMD Cust Base Page" customizes "Shipping Agents"
{
    InsertAllowed = false;
}

pagecustomization "PMD Cust Xa Page" customizes "PMD Xa Card"
{
    layout
    {
        modify(Remark) { Visible = false; }
    }
}

profile "PMD NONE"
{
    Caption = 'PMD NONE';
    RoleCenter = "PMD Role Center";
    Enabled = false;
}

profile "PMD ONE"
{
    Caption = 'PMD ONE';
    RoleCenter = "PMD Role Center";
    Enabled = false;
    Customizations = "PMD Cust A";
}

// The customizations stand in another order than the ids of their pages.
profile "PMD TWO"
{
    Caption = 'PMD TWO';
    RoleCenter = "PMD Role Center";
    Enabled = false;
    Customizations = "PMD Cust B", "PMD Cust A";
}

profile "PMD NO CHANGES"
{
    Caption = 'PMD NO CHANGES';
    RoleCenter = "PMD Role Center";
    Enabled = false;
    Customizations = "PMD Cust C";
}

profile "PMD BASE PAGE"
{
    Caption = 'PMD BASE PAGE';
    RoleCenter = "PMD Role Center";
    Enabled = false;
    Customizations = "PMD Cust Base Page";
}

profile "PMD XA PAGE"
{
    Caption = 'PMD XA PAGE';
    RoleCenter = "PMD Role Center";
    Enabled = false;
    Customizations = "PMD Cust Xa Page";
}

// Enabled, unlike the others.
profile "PMD ENABLED"
{
    Caption = 'PMD ENABLED';
    RoleCenter = "PMD Role Center";
    Enabled = true;
    Customizations = "PMD Cust A";
}

profile "PMD EXTENDED"
{
    Caption = 'PMD EXTENDED';
    RoleCenter = "PMD Role Center";
    Enabled = false;
    Customizations = "PMD Cust A";
}

profileextension "PMD Extended Ext" extends "PMD EXTENDED"
{
    Customizations = "PMD Cust B";
}

profile "PMD EXT ONLY"
{
    Caption = 'PMD EXT ONLY';
    RoleCenter = "PMD Role Center";
    Enabled = false;
}

profileextension "PMD Ext Only Ext" extends "PMD EXT ONLY"
{
    Customizations = "PMD Cust A";
}

profileextension "PMD Xa Extended Ext" extends "PMD XA EXTENDED"
{
    Customizations = "PMD Cust A";
}

profileextension "PMD Xa Empty Ext" extends "PMD XA EMPTY"
{
    Customizations = "PMD Cust B";
}
