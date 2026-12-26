// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
// Scope: in-scope
// Fixtures used: none (objects for PropertyReevalTests.al and PropertyReevalSheetTests.al; ids 77780 - 77789)
// Probe: AL Runner issue 10291. Controls whose Visible, Editable or Enabled is bound to an expression over a page global (base page),
//   an extension global (page extension), a field of Rec, or (actions only) a procedure call. A field control may not bind these
//   properties to a procedure call (error AL0322, must-not-compile case 2000), so the procedure source exists only on actions.
//   Each control binds its own source field. The base pages' actions set the page global and Rec.Mode (with Modify), the extensions'
//   actions set the extension global and Rec.Mode; they end with CurrPage.Update(false), CurrPage.Update(true) or no Update.
//   "LT PRV Init" sets the globals in OnOpenPage, so a test can start with the expressions true.
//   Written as a standalone app on local BC 27.5, 28.5 and 29.0 (same CI setup), then translated; every literal is what BC returned.
// BC versions: 27, 28, 29
enum 77780 "LT PRV Mode"
{
    Extensible = false;
    value(0; Alpha) { }
    value(1; Beta) { }
}

table 77780 "LT PRV Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Mode; Enum "LT PRV Mode") { }
        field(11; F1; Text[10]) { }
        field(12; F2; Text[10]) { }
        field(13; F3; Text[10]) { }
        field(14; F4; Text[10]) { }
        field(15; F5; Text[10]) { }
        field(16; F6; Text[10]) { }
        field(17; F7; Text[10]) { }
        field(18; F8; Text[10]) { }
        field(19; F9; Text[10]) { }
        field(20; F10; Text[10]) { }
        field(21; F11; Text[10]) { }
        field(22; F12; Text[10]) { }
        field(23; F13; Text[10]) { }
        field(24; F14; Text[10]) { }
        field(25; F15; Text[10]) { }
        field(26; F16; Text[10]) { }
        field(27; F17; Text[10]) { }
        field(28; F18; Text[10]) { }
        field(29; F19; Text[10]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 77781 "LT PRV Init"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Mode; Enum "LT PRV Mode") { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 77786 "LT PRV Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT PRV Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(HGFV; GText)
                {
                    ApplicationArea = All;
                    Visible = GMode = GMode::Beta;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(WGFV; Rec.F1)
                {
                    ApplicationArea = All;
                    Visible = GMode = GMode::Beta;
                }
                field(WRFV; Rec.F2)
                {
                    ApplicationArea = All;
                    Visible = Rec.Mode = Rec.Mode::Beta;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SSetUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(SSetAlphaUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Alpha;
                    Rec.Mode := Rec.Mode::Alpha;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        Init: Record "LT PRV Init";
    begin
        if Init.Get(1) then
            GMode := Init.Mode;
    end;

    var
        GMode: Enum "LT PRV Mode";
        GText: Text[10];
}

page 77787 "LT PRV Sheet Head"
{
    PageType = Worksheet;
    SourceTable = "LT PRV Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(HRFV; GText)
                {
                    ApplicationArea = All;
                    Visible = Rec.Mode = Rec.Mode::Beta;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    var
        GText: Text[10];
}

page 77782 "LT PRV List"
{
    PageType = List;
    SourceTable = "LT PRV Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(BGFV; Rec.F1)
                {
                    ApplicationArea = All;
                    Visible = GMode = GMode::Beta;
                }
                field(BGFE; Rec.F2)
                {
                    ApplicationArea = All;
                    Editable = GMode = GMode::Beta;
                }
                field(BGFN; Rec.F3)
                {
                    ApplicationArea = All;
                    Enabled = GMode = GMode::Beta;
                }
                field(BRFV; Rec.F4)
                {
                    ApplicationArea = All;
                    Visible = Rec.Mode = Rec.Mode::Beta;
                }
                field(BRFE; Rec.F5)
                {
                    ApplicationArea = All;
                    Editable = Rec.Mode = Rec.Mode::Beta;
                }
                field(BRFN; Rec.F6)
                {
                    ApplicationArea = All;
                    Enabled = Rec.Mode = Rec.Mode::Beta;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(BGAV)
            {
                ApplicationArea = All;
                Visible = GMode = GMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BGAN)
            {
                ApplicationArea = All;
                Enabled = GMode = GMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BRAV)
            {
                ApplicationArea = All;
                Visible = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BRAN)
            {
                ApplicationArea = All;
                Enabled = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BPAV)
            {
                ApplicationArea = All;
                Visible = GIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(BPAN)
            {
                ApplicationArea = All;
                Enabled = GIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(BSetUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(BSetUT)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(true);
                end;
            }
            action(BSetNU)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    
                end;
            }
            action(BSetAlphaUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Alpha;
                    Rec.Mode := Rec.Mode::Alpha;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        Init: Record "LT PRV Init";
    begin
        if Init.Get(1) then
            GMode := Init.Mode;
    end;

    var
        GMode: Enum "LT PRV Mode";

    procedure GIsBeta(): Boolean
    begin
        exit(GMode = GMode::Beta);
    end;
}

page 77783 "LT PRV Card"
{
    PageType = Card;
    SourceTable = "LT PRV Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(Gen)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(BGFV; Rec.F1)
                {
                    ApplicationArea = All;
                    Visible = GMode = GMode::Beta;
                }
                field(BGFE; Rec.F2)
                {
                    ApplicationArea = All;
                    Editable = GMode = GMode::Beta;
                }
                field(BGFN; Rec.F3)
                {
                    ApplicationArea = All;
                    Enabled = GMode = GMode::Beta;
                }
                field(BRFV; Rec.F4)
                {
                    ApplicationArea = All;
                    Visible = Rec.Mode = Rec.Mode::Beta;
                }
                field(BRFE; Rec.F5)
                {
                    ApplicationArea = All;
                    Editable = Rec.Mode = Rec.Mode::Beta;
                }
                field(BRFN; Rec.F6)
                {
                    ApplicationArea = All;
                    Enabled = Rec.Mode = Rec.Mode::Beta;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(BGAV)
            {
                ApplicationArea = All;
                Visible = GMode = GMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BGAN)
            {
                ApplicationArea = All;
                Enabled = GMode = GMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BRAV)
            {
                ApplicationArea = All;
                Visible = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BRAN)
            {
                ApplicationArea = All;
                Enabled = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(BPAV)
            {
                ApplicationArea = All;
                Visible = GIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(BPAN)
            {
                ApplicationArea = All;
                Enabled = GIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(BSetUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(BSetUT)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(true);
                end;
            }
            action(BSetNU)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    
                end;
            }
            action(BSetAlphaUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    GMode := GMode::Alpha;
                    Rec.Mode := Rec.Mode::Alpha;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        Init: Record "LT PRV Init";
    begin
        if Init.Get(1) then
            GMode := Init.Mode;
    end;

    var
        GMode: Enum "LT PRV Mode";

    procedure GIsBeta(): Boolean
    begin
        exit(GMode = GMode::Beta);
    end;
}

pageextension 77784 "LT PRV List Ext" extends "LT PRV List"
{
    layout
    {
        addlast(Rows)
        {
                field(XGFV; Rec.F10)
                {
                    ApplicationArea = All;
                    Visible = EMode = EMode::Beta;
                }
                field(XGFE; Rec.F11)
                {
                    ApplicationArea = All;
                    Editable = EMode = EMode::Beta;
                }
                field(XGFN; Rec.F12)
                {
                    ApplicationArea = All;
                    Enabled = EMode = EMode::Beta;
                }
                field(XRFV; Rec.F13)
                {
                    ApplicationArea = All;
                    Visible = Rec.Mode = Rec.Mode::Beta;
                }
                field(XRFE; Rec.F14)
                {
                    ApplicationArea = All;
                    Editable = Rec.Mode = Rec.Mode::Beta;
                }
                field(XRFN; Rec.F15)
                {
                    ApplicationArea = All;
                    Enabled = Rec.Mode = Rec.Mode::Beta;
                }
                field(XGVE; Rec.F19)
                {
                    ApplicationArea = All;
                    Visible = EMode = EMode::Beta;
                    Editable = EMode = EMode::Beta;
                }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(XGAV)
            {
                ApplicationArea = All;
                Visible = EMode = EMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XGAN)
            {
                ApplicationArea = All;
                Enabled = EMode = EMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XRAV)
            {
                ApplicationArea = All;
                Visible = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XRAN)
            {
                ApplicationArea = All;
                Enabled = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XPAV)
            {
                ApplicationArea = All;
                Visible = EIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(XPAN)
            {
                ApplicationArea = All;
                Enabled = EIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(XSetUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(XSetUT)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(true);
                end;
            }
            action(XSetNU)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    
                end;
            }
            action(XSetAlphaUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Alpha;
                    Rec.Mode := Rec.Mode::Alpha;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        Init: Record "LT PRV Init";
    begin
        if Init.Get(1) then
            EMode := Init.Mode;
    end;

    var
        EMode: Enum "LT PRV Mode";

    procedure EIsBeta(): Boolean
    begin
        exit(EMode = EMode::Beta);
    end;
}

pageextension 77785 "LT PRV Card Ext" extends "LT PRV Card"
{
    layout
    {
        addlast(Gen)
        {
                field(XGFV; Rec.F10)
                {
                    ApplicationArea = All;
                    Visible = EMode = EMode::Beta;
                }
                field(XGFE; Rec.F11)
                {
                    ApplicationArea = All;
                    Editable = EMode = EMode::Beta;
                }
                field(XGFN; Rec.F12)
                {
                    ApplicationArea = All;
                    Enabled = EMode = EMode::Beta;
                }
                field(XRFV; Rec.F13)
                {
                    ApplicationArea = All;
                    Visible = Rec.Mode = Rec.Mode::Beta;
                }
                field(XRFE; Rec.F14)
                {
                    ApplicationArea = All;
                    Editable = Rec.Mode = Rec.Mode::Beta;
                }
                field(XRFN; Rec.F15)
                {
                    ApplicationArea = All;
                    Enabled = Rec.Mode = Rec.Mode::Beta;
                }
                field(XGVE; Rec.F19)
                {
                    ApplicationArea = All;
                    Visible = EMode = EMode::Beta;
                    Editable = EMode = EMode::Beta;
                }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(XGAV)
            {
                ApplicationArea = All;
                Visible = EMode = EMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XGAN)
            {
                ApplicationArea = All;
                Enabled = EMode = EMode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XRAV)
            {
                ApplicationArea = All;
                Visible = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XRAN)
            {
                ApplicationArea = All;
                Enabled = Rec.Mode = Rec.Mode::Beta;
                trigger OnAction()
                begin
                end;
            }
            action(XPAV)
            {
                ApplicationArea = All;
                Visible = EIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(XPAN)
            {
                ApplicationArea = All;
                Enabled = EIsBeta();
                trigger OnAction()
                begin
                end;
            }
            action(XSetUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(XSetUT)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    CurrPage.Update(true);
                end;
            }
            action(XSetNU)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Beta;
                    Rec.Mode := Rec.Mode::Beta;
                    Rec.Modify();
                    
                end;
            }
            action(XSetAlphaUF)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    EMode := EMode::Alpha;
                    Rec.Mode := Rec.Mode::Alpha;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        Init: Record "LT PRV Init";
    begin
        if Init.Get(1) then
            EMode := Init.Mode;
    end;

    var
        EMode: Enum "LT PRV Mode";

    procedure EIsBeta(): Boolean
    begin
        exit(EMode = EMode::Beta);
    end;
}
