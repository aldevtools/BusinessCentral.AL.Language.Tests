// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 68100 and 68101, pages 68100 to 68123, 68125 and 68126, and codeunit 68044
//   (the tests)
// local object: the host pages differ in one thing each (PageType, the part's page type, SubPageLink, a source table, or what
//   OnOpenPage does); the tests measure what each host and open does.
// Probe (al-runner pull request 11844): a part locks itself with CurrPage.Editable(false) in OnOpenPage, and the host's part
//   controls have an Editable property: true, false, Rec.Open (false on an empty Rec, true on the row) or Status = Open or a flag
//   the action Reopen sets (true on an empty Rec, false on the row). EnRow is a control with Enabled = Rec.Open and no Editable.
//   The "LT PFM" hosts have two more part controls: Later (Editable = a flag Reopen flips, false at first) and Toggle (Editable =
//   not that flag); the "LT PFM" hosts without a source table show only these two. Their tests read further opens: host tables
//   with no row, a host that reads its own row with FindFirst, OpenNew, and a host without a source table through Page.Run, a
//   page variable and a lookup.
//   The value: row= the host row; first= Editable() of the part's source field and page variable field, a slash, then their
//   Enabled(); reopen= the same after the action Reopen, or one= and two= after the first and the second; past= what the part's
//   Next() answered, where the test reads it.
//   PartLook_NoSourceNew_True ends in the permission error of BC: a host without a source table cannot insert on OpenNew.
//   Tests: PartLook_<open>_<control>.
// BC versions: 27, 28, 29

table 68100 "LT PFE Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Open; Boolean) { }
        field(3; Status; Option) { OptionMembers = Open,Released; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 68101 "LT PFE Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Head; Code[10]) { }
        field(2; Quantity; Integer) { }
    }
    keys { key(PK; Head) { Clustered = true; } }
}

page 68100 "LT PFE Lines"
{
    PageType = ListPart;
    SourceTable = "LT PFE Line";
    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Quantity; Rec.Quantity) { ApplicationArea = All; }
            field(Free; FreeValue) { ApplicationArea = All; } }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        FreeValue: Integer;
}

page 68101 "LT PFE Line Card"
{
    PageType = CardPart;
    SourceTable = "LT PFE Line";
    layout
    {
        area(Content)
        {
            field(Quantity; Rec.Quantity) { ApplicationArea = All; }
            field(Free; FreeValue) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        FreeValue: Integer;
}

page 68102 "LT PFE CLP"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68103 "LT PFE CCP"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68104 "LT PFE CUL"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68105 "LT PFE CSL"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Shown) { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; Editable = false; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; Editable = Forced; }
            part(EdEnLater; "LT PFE Lines") { ApplicationArea = All; Enabled = Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68106 "LT PFE CLM"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68107 "LT PFE CMV"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Next();
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68108 "LT PFE DLP"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68109 "LT PFE DCP"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68110 "LT PFE DUL"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68111 "LT PFE DSL"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Shown) { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; Editable = false; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; Editable = Forced; }
            part(EdEnLater; "LT PFE Lines") { ApplicationArea = All; Enabled = Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68112 "LT PFE DLM"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68113 "LT PFE DMV"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdEnRow; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Enabled = Rec.Open; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Next();
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68114 "LT PFM CLP"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68115 "LT PFM CCP"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68116 "LT PFM CUL"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68117 "LT PFM CSL"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Shown) { ApplicationArea = All; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68118 "LT PFM CLM"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68119 "LT PFM CFF"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Rec.FindFirst() then;
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68120 "LT PFM DLP"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68121 "LT PFM DCP"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Line Card") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68122 "LT PFM DUL"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68123 "LT PFM DSL"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Shown) { ApplicationArea = All; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68125 "LT PFM DLM"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

page 68126 "LT PFM DFF"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PFE Head";

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(EdTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = true; }
            part(EdFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = false; }
            part(EdRowTrue; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Rec.Open; }
            part(EdRowFalse; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = (Rec.Status = Rec.Status::Open) or Forced; }
            part(EdLater; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = Forced; }
            part(EdToggle; "LT PFE Lines") { ApplicationArea = All; SubPageLink = Head = field("No."); Editable = not Forced; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Reopen)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Forced := not Forced;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Rec.FindFirst() then;
    end;

    var
        Forced: Boolean;
        Shown: Code[10];
}

codeunit 68044 "LT PFO First Look"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Reads: Text;
        Ctl: Text;

    local procedure Initialize(Lines: Integer; NewCtl: Text)
    var
        Head: Record "LT PFE Head";
        Line: Record "LT PFE Line";
        I: Integer;
    begin
        Head.DeleteAll(false);
        Line.DeleteAll(false);
        for I := 1 to 3 do begin
            Head."No." := 'H' + Format(I);
            Head.Open := true;
            Head.Status := Head.Status::Released;
            Head.Insert(false);
            if I <= Lines then begin
                Line.Head := Head."No.";
                Line.Quantity := I;
                Line.Insert(false);
            end;
        end;
        Reads := '';
        Ctl := NewCtl;
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure PartC(var Host: TestPage "LT PFE CLP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseC(var Host: TestPage "LT PFE CLP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartC(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartC(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'EnRow':
                Reads += ' past=' + YN(Host.EdEnRow.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalC(var Host: TestPage "LT PFE CLP")
    begin
        UseC(Host);
    end;

    local procedure PartCCP(var Host: TestPage "LT PFE CCP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseCCP(var Host: TestPage "LT PFE CCP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCCP(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartCCP(Host);
    end;

    [ModalPageHandler]
    procedure ModalCCP(var Host: TestPage "LT PFE CCP")
    begin
        UseCCP(Host);
    end;

    local procedure PartDCP(var Host: TestPage "LT PFE DCP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseDCP(var Host: TestPage "LT PFE DCP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartDCP(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartDCP(Host);
    end;

    [ModalPageHandler]
    procedure ModalDCP(var Host: TestPage "LT PFE DCP")
    begin
        UseDCP(Host);
    end;

    local procedure PartCLM(var Host: TestPage "LT PFE CLM")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseCLM(var Host: TestPage "LT PFE CLM")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCLM(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartCLM(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'EnRow':
                Reads += ' past=' + YN(Host.EdEnRow.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCLM(var Host: TestPage "LT PFE CLM")
    begin
        UseCLM(Host);
    end;

    local procedure PartCMV(var Host: TestPage "LT PFE CMV")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseCMV(var Host: TestPage "LT PFE CMV")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCMV(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartCMV(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'EnRow':
                Reads += ' past=' + YN(Host.EdEnRow.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCMV(var Host: TestPage "LT PFE CMV")
    begin
        UseCMV(Host);
    end;

    local procedure PartCUL(var Host: TestPage "LT PFE CUL")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseCUL(var Host: TestPage "LT PFE CUL")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCUL(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartCUL(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'EnRow':
                Reads += ' past=' + YN(Host.EdEnRow.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCUL(var Host: TestPage "LT PFE CUL")
    begin
        UseCUL(Host);
    end;

    local procedure PartDUL(var Host: TestPage "LT PFE DUL")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseDUL(var Host: TestPage "LT PFE DUL")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartDUL(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartDUL(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'EnRow':
                Reads += ' past=' + YN(Host.EdEnRow.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalDUL(var Host: TestPage "LT PFE DUL")
    begin
        UseDUL(Host);
    end;

    local procedure PartCSL(var Host: TestPage "LT PFE CSL")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'EnLater':
                Reads += YN(Host.EdEnLater.Quantity.Editable()) + YN(Host.EdEnLater.Free.Editable()) + '/' + YN(Host.EdEnLater.Quantity.Enabled()) + YN(Host.EdEnLater.Free.Enabled());
        end;
    end;

    local procedure UseCSL(var Host: TestPage "LT PFE CSL")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCSL(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartCSL(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'EnLater':
                Reads += ' past=' + YN(Host.EdEnLater.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCSL(var Host: TestPage "LT PFE CSL")
    begin
        UseCSL(Host);
    end;

    local procedure PartDSL(var Host: TestPage "LT PFE DSL")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'EnLater':
                Reads += YN(Host.EdEnLater.Quantity.Editable()) + YN(Host.EdEnLater.Free.Editable()) + '/' + YN(Host.EdEnLater.Quantity.Enabled()) + YN(Host.EdEnLater.Free.Enabled());
        end;
    end;

    local procedure UseDSL(var Host: TestPage "LT PFE DSL")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartDSL(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartDSL(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'EnLater':
                Reads += ' past=' + YN(Host.EdEnLater.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalDSL(var Host: TestPage "LT PFE DSL")
    begin
        UseDSL(Host);
    end;

    local procedure PartD(var Host: TestPage "LT PFE DLP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'EnRow':
                Reads += YN(Host.EdEnRow.Quantity.Editable()) + YN(Host.EdEnRow.Free.Editable()) + '/' + YN(Host.EdEnRow.Quantity.Enabled()) + YN(Host.EdEnRow.Free.Enabled());
        end;
    end;

    local procedure UseD(var Host: TestPage "LT PFE DLP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartD(Host);
        Host.Reopen.Invoke();
        Reads += ' reopen=';
        PartD(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'EnRow':
                Reads += ' past=' + YN(Host.EdEnRow.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalD(var Host: TestPage "LT PFE DLP")
    begin
        UseD(Host);
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_RunModal_RowFalse()
    begin
        Initialize(3, 'RowFalse');
        Page.RunModal(Page::"LT PFE CLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCCP')]
    procedure PartLook_CardPartRunModal_RowFalse()
    begin
        Initialize(3, 'RowFalse');
        Page.RunModal(Page::"LT PFE CCP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDCP')]
    procedure PartLook_CardPartRunModal_RowFalse_Doc()
    begin
        Initialize(3, 'RowFalse');
        Page.RunModal(Page::"LT PFE DCP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCCP')]
    procedure PartLook_CardPartRunModalRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(3, 'RowTrue');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFE CCP", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCCP')]
    procedure PartLook_CardPartLookup_True()
    begin
        Initialize(3, 'True');
        if Page.RunModal(Page::"LT PFE CCP") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCCP')]
    procedure PartLook_CardPartLookupRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(3, 'RowTrue');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFE CCP", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCCP')]
    procedure PartLook_CardPartVarLookup_True()
    var
        HostPage: Page "LT PFE CCP";
    begin
        Initialize(3, 'True');
        HostPage.LookupMode(true);
        if HostPage.RunModal() = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_NoPartRowRunModal_RowFalse()
    begin
        Initialize(0, 'RowFalse');
        Page.RunModal(Page::"LT PFE CLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_NoPartRowRunModalRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(0, 'RowTrue');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFE CLP", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_SetTableView_RowFalse()
    var
        Head: Record "LT PFE Head";
        HostPage: Page "LT PFE CLP";
    begin
        Initialize(3, 'RowFalse');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_SetTableViewRec_RowTrue()
    var
        Head: Record "LT PFE Head";
        HostPage: Page "LT PFE CLP";
    begin
        Initialize(3, 'RowTrue');
        Head.SetRange("No.", 'H2', 'H3');
        HostPage.SetTableView(Head);
        Head.Get('H2');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H2 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCLM')]
    procedure PartLook_CodeLookup_RowFalse()
    var
        HostPage: Page "LT PFE CLM";
    begin
        Initialize(3, 'RowFalse');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCLM')]
    procedure PartLook_CodeLookupRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(3, 'RowTrue');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFE CLM", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCMV')]
    procedure PartLook_Moved_RowFalse()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(3, 'RowFalse');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFE CMV", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCUL')]
    procedure PartLook_Unlinked_True()
    begin
        Initialize(1, 'True');
        Page.RunModal(Page::"LT PFE CUL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCUL')]
    procedure PartLook_Unlinked_RowTrue()
    begin
        Initialize(1, 'RowTrue');
        Page.RunModal(Page::"LT PFE CUL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCUL')]
    procedure PartLook_Unlinked_RowFalse()
    begin
        Initialize(1, 'RowFalse');
        Page.RunModal(Page::"LT PFE CUL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDUL')]
    procedure PartLook_Unlinked_RowFalse_Doc()
    begin
        Initialize(1, 'RowFalse');
        Page.RunModal(Page::"LT PFE DUL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCUL')]
    procedure PartLook_UnlinkedRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(1, 'RowTrue');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFE CUL", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCUL')]
    procedure PartLook_UnlinkedLookup_True()
    begin
        Initialize(1, 'True');
        if Page.RunModal(Page::"LT PFE CUL") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_UnlinkedOpenEdit_RowFalse()
    var
        Host: TestPage "LT PFE CUL";
    begin
        Initialize(1, 'RowFalse');
        Host.OpenEdit();
        UseCUL(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSL')]
    procedure PartLook_NoSource_True()
    begin
        Initialize(1, 'True');
        Page.RunModal(Page::"LT PFE CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSL')]
    procedure PartLook_NoSource_False()
    begin
        Initialize(1, 'False');
        Page.RunModal(Page::"LT PFE CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSL')]
    procedure PartLook_NoSource_Later()
    begin
        Initialize(1, 'Later');
        Page.RunModal(Page::"LT PFE CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSL')]
    procedure PartLook_NoSource_EnLater()
    begin
        Initialize(1, 'EnLater');
        Page.RunModal(Page::"LT PFE CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/NN reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDSL')]
    procedure PartLook_NoSource_True_Doc()
    begin
        Initialize(1, 'True');
        Page.RunModal(Page::"LT PFE DSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSL')]
    procedure PartLook_NoSourceLookup_True()
    begin
        Initialize(1, 'True');
        if Page.RunModal(Page::"LT PFE CSL") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_NoSourceNew_True()
    var
        Host: TestPage "LT PFE CSL";
    begin
        Initialize(1, 'True');
        asserterror begin
            Host.OpenNew();
            UseCSL(Host);
            Host.Close();
        end;
        Observer.Observe('error', CopyStr(GetLastErrorText(), 1, StrPos(GetLastErrorText(), ' Insert:') + 7));
        Observer.Expect('error', 'Sorry, the current permissions prevented the action. (Page 68105 LT PFE CSL Insert:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_Lookup_True()
    begin
        Initialize(3, 'True');
        if Page.RunModal(Page::"LT PFE CLP") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalD')]
    procedure PartLook_Lookup_True_Doc()
    begin
        Initialize(3, 'True');
        if Page.RunModal(Page::"LT PFE DLP") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalC')]
    procedure PartLook_LookupRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(3, 'RowTrue');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFE CLP", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalD')]
    procedure PartLook_LookupRec_RowTrue_Doc()
    var
        Head: Record "LT PFE Head";
    begin
        Initialize(3, 'RowTrue');
        Head.Get('H1');
        if Page.RunModal(Page::"LT PFE DLP", Head) = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_True()
    var
        Host: TestPage "LT PFE CLP";
    begin
        Initialize(3, 'True');
        Host.OpenNew();
        UseC(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/YY reopen=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_RowTrue()
    var
        Host: TestPage "LT PFE CLP";
    begin
        Initialize(3, 'RowTrue');
        Host.OpenNew();
        UseC(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_EnRow()
    var
        Host: TestPage "LT PFE CLP";
    begin
        Initialize(3, 'EnRow');
        Host.OpenNew();
        UseC(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/NN reopen=YY/NN past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_True_Doc()
    var
        Host: TestPage "LT PFE DLP";
    begin
        Initialize(3, 'True');
        Host.OpenNew();
        UseD(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/YY reopen=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_RowTrue_Doc()
    var
        Host: TestPage "LT PFE DLP";
    begin
        Initialize(3, 'RowTrue');
        Host.OpenNew();
        UseD(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_NewCardPart_True()
    var
        Host: TestPage "LT PFE CCP";
    begin
        Initialize(3, 'True');
        Host.OpenNew();
        UseCCP(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NY/YY reopen=NY/YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_NewCardPart_RowTrue()
    var
        Host: TestPage "LT PFE CCP";
    begin
        Initialize(3, 'RowTrue');
        Host.OpenNew();
        UseCCP(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY reopen=NN/YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_NewUnlinked_True()
    var
        Host: TestPage "LT PFE CUL";
    begin
        Initialize(1, 'True');
        Host.OpenNew();
        UseCUL(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/YY reopen=YY/YY past=Y');
        Observer.Verify();
    end;

    local procedure InitializeM(Lines: Integer; NewCtl: Text)
    var
        Head: Record "LT PFE Head";
        Line: Record "LT PFE Line";
        I: Integer;
    begin
        Head.DeleteAll(false);
        Line.DeleteAll(false);
        if Lines = 0 then begin
            Line.Head := 'H1';
            Line.Insert(false);
        end;
        for I := 1 to Lines do begin
            Head."No." := 'H' + Format(I);
            Head.Open := true;
            Head.Status := Head.Status::Released;
            Head.Insert(false);
            if I <= Lines then begin
                Line.Head := Head."No.";
                Line.Quantity := I;
                Line.Insert(false);
            end;
        end;
        Reads := '';
        Ctl := NewCtl;
    end;

    local procedure PartCM(var Host: TestPage "LT PFM CLP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'Toggle':
                Reads += YN(Host.EdToggle.Quantity.Editable()) + YN(Host.EdToggle.Free.Editable()) + '/' + YN(Host.EdToggle.Quantity.Enabled()) + YN(Host.EdToggle.Free.Enabled());
        end;
    end;

    local procedure UseCM(var Host: TestPage "LT PFM CLP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCM(Host);
        Host.Reopen.Invoke();
        Reads += ' one=';
        PartCM(Host);
        Host.Reopen.Invoke();
        Reads += ' two=';
        PartCM(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'Toggle':
                Reads += ' past=' + YN(Host.EdToggle.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCM(var Host: TestPage "LT PFM CLP")
    begin
        UseCM(Host);
    end;

    [PageHandler]
    procedure HandleCM(var Host: TestPage "LT PFM CLP")
    begin
        UseCM(Host);
    end;

    local procedure PartDM(var Host: TestPage "LT PFM DLP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'Toggle':
                Reads += YN(Host.EdToggle.Quantity.Editable()) + YN(Host.EdToggle.Free.Editable()) + '/' + YN(Host.EdToggle.Quantity.Enabled()) + YN(Host.EdToggle.Free.Enabled());
        end;
    end;

    local procedure UseDM(var Host: TestPage "LT PFM DLP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartDM(Host);
        Host.Reopen.Invoke();
        Reads += ' one=';
        PartDM(Host);
        Host.Reopen.Invoke();
        Reads += ' two=';
        PartDM(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'Toggle':
                Reads += ' past=' + YN(Host.EdToggle.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalDM(var Host: TestPage "LT PFM DLP")
    begin
        UseDM(Host);
    end;

    [PageHandler]
    procedure HandleDM(var Host: TestPage "LT PFM DLP")
    begin
        UseDM(Host);
    end;

    local procedure PartCCPM(var Host: TestPage "LT PFM CCP")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'Toggle':
                Reads += YN(Host.EdToggle.Quantity.Editable()) + YN(Host.EdToggle.Free.Editable()) + '/' + YN(Host.EdToggle.Quantity.Enabled()) + YN(Host.EdToggle.Free.Enabled());
        end;
    end;

    local procedure UseCCPM(var Host: TestPage "LT PFM CCP")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCCPM(Host);
        Host.Reopen.Invoke();
        Reads += ' one=';
        PartCCPM(Host);
        Host.Reopen.Invoke();
        Reads += ' two=';
        PartCCPM(Host);
    end;

    [ModalPageHandler]
    procedure ModalCCPM(var Host: TestPage "LT PFM CCP")
    begin
        UseCCPM(Host);
    end;

    [PageHandler]
    procedure HandleCCPM(var Host: TestPage "LT PFM CCP")
    begin
        UseCCPM(Host);
    end;

    local procedure PartCULM(var Host: TestPage "LT PFM CUL")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'Toggle':
                Reads += YN(Host.EdToggle.Quantity.Editable()) + YN(Host.EdToggle.Free.Editable()) + '/' + YN(Host.EdToggle.Quantity.Enabled()) + YN(Host.EdToggle.Free.Enabled());
        end;
    end;

    local procedure UseCULM(var Host: TestPage "LT PFM CUL")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCULM(Host);
        Host.Reopen.Invoke();
        Reads += ' one=';
        PartCULM(Host);
        Host.Reopen.Invoke();
        Reads += ' two=';
        PartCULM(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'Toggle':
                Reads += ' past=' + YN(Host.EdToggle.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCULM(var Host: TestPage "LT PFM CUL")
    begin
        UseCULM(Host);
    end;

    [PageHandler]
    procedure HandleCULM(var Host: TestPage "LT PFM CUL")
    begin
        UseCULM(Host);
    end;

    local procedure PartCFFM(var Host: TestPage "LT PFM CFF")
    begin
        case Ctl of
            'True':
                Reads += YN(Host.EdTrue.Quantity.Editable()) + YN(Host.EdTrue.Free.Editable()) + '/' + YN(Host.EdTrue.Quantity.Enabled()) + YN(Host.EdTrue.Free.Enabled());
            'False':
                Reads += YN(Host.EdFalse.Quantity.Editable()) + YN(Host.EdFalse.Free.Editable()) + '/' + YN(Host.EdFalse.Quantity.Enabled()) + YN(Host.EdFalse.Free.Enabled());
            'RowTrue':
                Reads += YN(Host.EdRowTrue.Quantity.Editable()) + YN(Host.EdRowTrue.Free.Editable()) + '/' + YN(Host.EdRowTrue.Quantity.Enabled()) + YN(Host.EdRowTrue.Free.Enabled());
            'RowFalse':
                Reads += YN(Host.EdRowFalse.Quantity.Editable()) + YN(Host.EdRowFalse.Free.Editable()) + '/' + YN(Host.EdRowFalse.Quantity.Enabled()) + YN(Host.EdRowFalse.Free.Enabled());
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'Toggle':
                Reads += YN(Host.EdToggle.Quantity.Editable()) + YN(Host.EdToggle.Free.Editable()) + '/' + YN(Host.EdToggle.Quantity.Enabled()) + YN(Host.EdToggle.Free.Enabled());
        end;
    end;

    local procedure UseCFFM(var Host: TestPage "LT PFM CFF")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCFFM(Host);
        Host.Reopen.Invoke();
        Reads += ' one=';
        PartCFFM(Host);
        Host.Reopen.Invoke();
        Reads += ' two=';
        PartCFFM(Host);
        case Ctl of
            'True':
                Reads += ' past=' + YN(Host.EdTrue.Next());
            'False':
                Reads += ' past=' + YN(Host.EdFalse.Next());
            'RowTrue':
                Reads += ' past=' + YN(Host.EdRowTrue.Next());
            'RowFalse':
                Reads += ' past=' + YN(Host.EdRowFalse.Next());
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'Toggle':
                Reads += ' past=' + YN(Host.EdToggle.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCFFM(var Host: TestPage "LT PFM CFF")
    begin
        UseCFFM(Host);
    end;

    [PageHandler]
    procedure HandleCFFM(var Host: TestPage "LT PFM CFF")
    begin
        UseCFFM(Host);
    end;

    local procedure PartCSLM(var Host: TestPage "LT PFM CSL")
    begin
        case Ctl of
            'Later':
                Reads += YN(Host.EdLater.Quantity.Editable()) + YN(Host.EdLater.Free.Editable()) + '/' + YN(Host.EdLater.Quantity.Enabled()) + YN(Host.EdLater.Free.Enabled());
            'Toggle':
                Reads += YN(Host.EdToggle.Quantity.Editable()) + YN(Host.EdToggle.Free.Editable()) + '/' + YN(Host.EdToggle.Quantity.Enabled()) + YN(Host.EdToggle.Free.Enabled());
        end;
    end;

    local procedure UseCSLM(var Host: TestPage "LT PFM CSL")
    begin
        Reads += 'row=' + Host.No.Value() + ' first=';
        PartCSLM(Host);
        Host.Reopen.Invoke();
        Reads += ' one=';
        PartCSLM(Host);
        Host.Reopen.Invoke();
        Reads += ' two=';
        PartCSLM(Host);
        case Ctl of
            'Later':
                Reads += ' past=' + YN(Host.EdLater.Next());
            'Toggle':
                Reads += ' past=' + YN(Host.EdToggle.Next());
        end;
    end;

    [ModalPageHandler]
    procedure ModalCSLM(var Host: TestPage "LT PFM CSL")
    begin
        UseCSLM(Host);
    end;

    [PageHandler]
    procedure HandleCSLM(var Host: TestPage "LT PFM CSL")
    begin
        UseCSLM(Host);
    end;

    [Test]
    [HandlerFunctions('ModalCM')]
    procedure PartLook_RunModal_Later()
    begin
        InitializeM(3, 'Later');
        Page.RunModal(Page::"LT PFM CLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCM')]
    procedure PartLook_RunModal_Toggle()
    begin
        InitializeM(3, 'Toggle');
        Page.RunModal(Page::"LT PFM CLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY one=NN/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCM')]
    procedure PartLook_NoHostRow_Later()
    begin
        InitializeM(0, 'Later');
        Page.RunModal(Page::"LT PFM CLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCM')]
    procedure PartLook_NoHostRow_Toggle()
    begin
        InitializeM(0, 'Toggle');
        Page.RunModal(Page::"LT PFM CLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=NN/YY two=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDM')]
    procedure PartLook_NoHostRow_Later_Doc()
    begin
        InitializeM(0, 'Later');
        Page.RunModal(Page::"LT PFM DLP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_NoHostRowOpenEdit_Later()
    var
        Host: TestPage "LT PFM CLP";
    begin
        InitializeM(0, 'Later');
        Host.OpenEdit();
        UseCM(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_NoHostRowOpenEdit_Toggle()
    var
        Host: TestPage "LT PFM CLP";
    begin
        InitializeM(0, 'Toggle');
        Host.OpenEdit();
        UseCM(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=NN/YY two=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCCPM')]
    procedure PartLook_NoHostRowCardPart_Later()
    begin
        InitializeM(0, 'Later');
        Page.RunModal(Page::"LT PFM CCP");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=NY/YY two=NN/YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCULM')]
    procedure PartLook_NoHostRowUnlinked_Later()
    begin
        InitializeM(0, 'Later');
        Page.RunModal(Page::"LT PFM CUL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCM')]
    procedure PartLook_NoHostRowLookup_True()
    begin
        InitializeM(0, 'True');
        if Page.RunModal(Page::"LT PFM CLP") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/YY one=YY/YY two=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCFFM')]
    procedure PartLook_FindFirst_RowTrue()
    begin
        InitializeM(3, 'RowTrue');
        Page.RunModal(Page::"LT PFM CFF");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY one=YY/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCFFM')]
    procedure PartLook_FindFirst_RowFalse()
    begin
        InitializeM(3, 'RowFalse');
        Page.RunModal(Page::"LT PFM CFF");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_FindFirstOpenEdit_RowTrue()
    var
        Host: TestPage "LT PFM CFF";
    begin
        InitializeM(3, 'RowTrue');
        Host.OpenEdit();
        UseCFFM(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY one=YY/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCFFM')]
    procedure PartLook_FindFirstRec_RowTrue()
    var
        Head: Record "LT PFE Head";
    begin
        InitializeM(3, 'RowTrue');
        Head.Get('H1');
        Page.RunModal(Page::"LT PFM CFF", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row=H1 first=YY/YY one=YY/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_Later()
    var
        Host: TestPage "LT PFM CLP";
    begin
        InitializeM(3, 'Later');
        Host.OpenNew();
        UseCM(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=N');
        Observer.Verify();
    end;

    [Test]
    procedure PartLook_New_Toggle()
    var
        Host: TestPage "LT PFM CLP";
    begin
        InitializeM(3, 'Toggle');
        Host.OpenNew();
        UseCM(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=YY/YY one=NN/YY two=YY/YY past=N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSLM')]
    procedure PartLook_NoSource_Toggle()
    begin
        InitializeM(3, 'Toggle');
        Page.RunModal(Page::"LT PFM CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=NN/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCSLM')]
    procedure PartLook_NoSourceRun_Later()
    begin
        InitializeM(3, 'Later');
        Page.Run(Page::"LT PFM CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCSLM')]
    procedure PartLook_NoSourceRun_Toggle()
    begin
        InitializeM(3, 'Toggle');
        Page.Run(Page::"LT PFM CSL");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=NN/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSLM')]
    procedure PartLook_NoSourceVariable_Later()
    var
        HostPage: Page "LT PFM CSL";
    begin
        InitializeM(3, 'Later');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSLM')]
    procedure PartLook_NoSourceVariable_Toggle()
    var
        HostPage: Page "LT PFM CSL";
    begin
        InitializeM(3, 'Toggle');
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=NN/YY two=YY/YY past=Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCSLM')]
    procedure PartLook_NoSourceLookup_Later()
    begin
        InitializeM(3, 'Later');
        if Page.RunModal(Page::"LT PFM CSL") = Action::LookupOK then;
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', 'row= first=NN/YY one=YY/YY two=NN/YY past=Y');
        Observer.Verify();
    end;
}
