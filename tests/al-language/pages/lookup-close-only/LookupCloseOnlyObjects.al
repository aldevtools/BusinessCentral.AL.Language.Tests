// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-lookuppageid-property
// Scope: in-scope
// Fixtures used: none (this file holds the fixtures of the test codeunit of LookupCloseOnlyTests.al)
// Probe: al-runner issue 10499, the lookup of a TableRelation field from a List page where the lookup handler only calls Close(). Neutral fixtures, prefix LKC: a log codeunit; a setup codeunit (reset, seed, read
//   rows through RecordRef); a related table with its lookup page for each cell (tables "LKC Rel a1".."a12", "b0".."b12", pages "LKC Look <key>"), where the "a" pages and tables carry code that is expected not to
//   run (actions, views, a card, table triggers, field triggers, procedures, hidden controls, subscribers, a table extension) and the "b" pages carry the triggers that are expected to run (one trigger each,
//   a page extension, event subscribers, a FlowField, an extension that adds a field, all triggers with and without Editable = false); a plain host table and List with one relation field per lookup page; a logging host,
//   hosts with an OnLookup trigger on the table field or the page control, with Visible bound to a variable, with the key field as the looked-up field, with a table and page extension and a whole-shape host; a host
//   related to Customer; manual subscribers on the Customer Lookup page, the Customer Card and the Customer table; a codeunit that keeps and restores the customers around a test.
// local object: all objects of this file
// BC versions: 27, 28, 29 by CI

codeunit 63314 "LKC Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure ActionText(CloseAction: Action): Text
    begin
        case CloseAction of
            Action::OK:
                exit('OK');
            Action::Cancel:
                exit('Cancel');
            Action::LookupOK:
                exit('LookupOK');
            Action::LookupCancel:
                exit('LookupCancel');
            Action::Yes:
                exit('Yes');
            Action::No:
                exit('No');
        end;
        exit('other');
    end;
}

table 63315 "LKC Child"
{
    fields
    {
        field(1; Parent; Code[20]) { }
        field(2; Id; Integer) { }
    }
    keys
    {
        key(PK; Parent, Id) { Clustered = true; }
    }
}

table 63316 "LKC Rel a1"
{
    LookupPageId = "LKC Look a1";
    DrillDownPageId = "LKC Look a1";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63317 "LKC Look a1"
{
    PageType = List;
    SourceTable = "LKC Rel a1";
    ApplicationArea = All;
    Caption = 'Look a1';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                Caption = 'Act';
                trigger OnAction()
                begin
                    Log.Add('L:action');
                end;
            }
        }
    }

    var
        Log: Codeunit "LKC Log";
}

table 63318 "LKC Rel a2"
{
    LookupPageId = "LKC Look a2";
    DrillDownPageId = "LKC Look a2";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63319 "LKC Look a2"
{
    PageType = List;
    SourceTable = "LKC Rel a2";
    ApplicationArea = All;
    Caption = 'Look a2';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                Caption = 'Act';
                trigger OnAction()
                begin
                    Log.Add('L:action');
                end;
            }
        }
        area(Promoted)
        {
            actionref(Act_Promoted; Act) { }
        }
    }

    var
        Log: Codeunit "LKC Log";
}

table 63320 "LKC Rel a3"
{
    LookupPageId = "LKC Look a3";
    DrillDownPageId = "LKC Look a3";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63321 "LKC Look a3"
{
    PageType = List;
    SourceTable = "LKC Rel a3";
    ApplicationArea = All;
    Caption = 'Look a3';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(Open)
            {
                ApplicationArea = All;
                Caption = 'Open';
                RunObject = page "LKC Target a3";
                RunPageLink = "No." = field("No.");
            }
        }
    }
}

table 63322 "LKC Rel a4"
{
    LookupPageId = "LKC Look a4";
    DrillDownPageId = "LKC Look a4";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63323 "LKC Look a4"
{
    PageType = List;
    SourceTable = "LKC Rel a4";
    ApplicationArea = All;
    Caption = 'Look a4';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    views
    {
        view(Starting)
        {
            Caption = 'Starting';
            Filters = where("No." = filter('C*'));
        }
    }
}

table 63324 "LKC Rel a5"
{
    LookupPageId = "LKC Look a5";
    DrillDownPageId = "LKC Look a5";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63325 "LKC Look a5"
{
    PageType = List;
    SourceTable = "LKC Rel a5";
    ApplicationArea = All;
    Caption = 'Look a5';
    UsageCategory = None;
    Editable = false;
    CardPageId = "LKC Card a5";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63326 "LKC Rel a6"
{
    LookupPageId = "LKC Look a6";
    DrillDownPageId = "LKC Look a6";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInsert()
    begin
        Log.Add('R:insert');
    end;

    trigger OnModify()
    begin
        Log.Add('R:modify');
    end;

    trigger OnDelete()
    begin
        Log.Add('R:delete');
    end;

    trigger OnRename()
    begin
        Log.Add('R:rename');
    end;
}

page 63327 "LKC Look a6"
{
    PageType = List;
    SourceTable = "LKC Rel a6";
    ApplicationArea = All;
    Caption = 'Look a6';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63328 "LKC Rel a7"
{
    LookupPageId = "LKC Look a7";
    DrillDownPageId = "LKC Look a7";

    fields
    {
        field(1; "No."; Code[20])
        {
            trigger OnValidate()
            begin
                Log.Add('R:no validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('R:no lookup');
            end;
        }
        field(2; Name; Text[50])
        {
            trigger OnValidate()
            begin
                Log.Add('R:name validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('R:name lookup');
            end;
        }
        field(3; Blocked; Boolean)
        {
            trigger OnValidate()
            begin
                Log.Add('R:blocked validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('R:blocked lookup');
            end;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63329 "LKC Look a7"
{
    PageType = List;
    SourceTable = "LKC Rel a7";
    ApplicationArea = All;
    Caption = 'Look a7';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63330 "LKC Rel a8"
{
    LookupPageId = "LKC Look a8";
    DrillDownPageId = "LKC Look a8";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    procedure Check()
    begin
        Log.Add('R:check');
    end;

    procedure Describe(): Text
    begin
        Log.Add('R:describe');
        exit(Name);
    end;

    local procedure Touch()
    begin
        Log.Add('R:touch');
    end;
}

page 63331 "LKC Look a8"
{
    PageType = List;
    SourceTable = "LKC Rel a8";
    ApplicationArea = All;
    Caption = 'Look a8';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63332 "LKC Rel a9"
{
    LookupPageId = "LKC Look a9";
    DrillDownPageId = "LKC Look a9";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(4; Hidden; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63333 "LKC Look a9"
{
    PageType = List;
    SourceTable = "LKC Rel a9";
    ApplicationArea = All;
    Caption = 'Look a9';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
                field(Hidden; Rec.Hidden)
                {
                    Visible = false;
                    trigger OnValidate()
                    begin
                        Log.Add('L:hidden validate');
                    end;

                    trigger OnDrillDown()
                    begin
                        Log.Add('L:hidden drilldown');
                    end;
                }
                field(HiddenNo; Rec."No.") { Visible = false; }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";
}

table 63334 "LKC Rel a10"
{
    LookupPageId = "LKC Look a10";
    DrillDownPageId = "LKC Look a10";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63335 "LKC Look a10"
{
    PageType = List;
    SourceTable = "LKC Rel a10";
    ApplicationArea = All;
    Caption = 'Look a10';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63336 "LKC Rel a11"
{
    LookupPageId = "LKC Look a11";
    DrillDownPageId = "LKC Look a11";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63337 "LKC Look a11"
{
    PageType = List;
    SourceTable = "LKC Rel a11";
    ApplicationArea = All;
    Caption = 'Look a11';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63338 "LKC Rel a12"
{
    LookupPageId = "LKC Look a12";
    DrillDownPageId = "LKC Look a12";

    fields
    {
        field(1; "No."; Code[20])
        {
            trigger OnValidate()
            begin
                Log.Add('R:no validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('R:no lookup');
            end;
        }
        field(2; Name; Text[50])
        {
            trigger OnValidate()
            begin
                Log.Add('R:name validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('R:name lookup');
            end;
        }
        field(3; Blocked; Boolean)
        {
            trigger OnValidate()
            begin
                Log.Add('R:blocked validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('R:blocked lookup');
            end;
        }
        field(4; Hidden; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInsert()
    begin
        Log.Add('R:insert');
    end;

    trigger OnModify()
    begin
        Log.Add('R:modify');
    end;

    trigger OnDelete()
    begin
        Log.Add('R:delete');
    end;

    trigger OnRename()
    begin
        Log.Add('R:rename');
    end;

    procedure Check()
    begin
        Log.Add('R:check');
    end;

    procedure Describe(): Text
    begin
        Log.Add('R:describe');
        exit(Name);
    end;

    local procedure Touch()
    begin
        Log.Add('R:touch');
    end;
}

page 63339 "LKC Look a12"
{
    PageType = List;
    SourceTable = "LKC Rel a12";
    ApplicationArea = All;
    Caption = 'Look a12';
    UsageCategory = None;
    Editable = false;
    CardPageId = "LKC Card a12";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
                field(Hidden; Rec.Hidden)
                {
                    Visible = false;
                    trigger OnValidate()
                    begin
                        Log.Add('L:hidden validate');
                    end;

                    trigger OnDrillDown()
                    begin
                        Log.Add('L:hidden drilldown');
                    end;
                }
                field(HiddenNo; Rec."No.") { Visible = false; }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(OpenOne)
            {
                ApplicationArea = All;
                Caption = 'OpenOne';
                RunObject = page "LKC Target a12";
                RunPageLink = "No." = field("No.");
            }
            action(OpenTwo)
            {
                ApplicationArea = All;
                Caption = 'OpenTwo';
                RunObject = page "LKC Target a12";
                RunPageLink = "No." = field("No.");
            }
        }
        area(Processing)
        {
            action(ActOne)
            {
                ApplicationArea = All;
                Caption = 'ActOne';
                trigger OnAction()
                begin
                    Log.Add('L:ActOne');
                end;
            }
            action(ActTwo)
            {
                ApplicationArea = All;
                Caption = 'ActTwo';
                trigger OnAction()
                begin
                    Log.Add('L:ActTwo');
                end;
            }
            action(ActThree)
            {
                ApplicationArea = All;
                Caption = 'ActThree';
                trigger OnAction()
                begin
                    Log.Add('L:ActThree');
                end;
            }
        }
        area(Promoted)
        {
            actionref(ActOne_Promoted; ActOne) { }
            actionref(ActTwo_Promoted; ActTwo) { }
        }
    }

    views
    {
        view(Starting)
        {
            Caption = 'Starting';
            Filters = where("No." = filter('C*'));
        }
    }

    var
        Log: Codeunit "LKC Log";
}

table 63340 "LKC Rel b0"
{
    LookupPageId = "LKC Look b0";
    DrillDownPageId = "LKC Look b0";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63341 "LKC Look b0"
{
    PageType = List;
    SourceTable = "LKC Rel b0";
    ApplicationArea = All;
    Caption = 'Look b0';
    UsageCategory = None;
    Editable = false;
    CardPageId = "LKC Card b0";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63342 "LKC Rel b1"
{
    LookupPageId = "LKC Look b1";
    DrillDownPageId = "LKC Look b1";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63343 "LKC Look b1"
{
    PageType = List;
    SourceTable = "LKC Rel b1";
    ApplicationArea = All;
    Caption = 'Look b1';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInit()
    begin
        Log.Add('L:init');
    end;
}

table 63344 "LKC Rel b2"
{
    LookupPageId = "LKC Look b2";
    DrillDownPageId = "LKC Look b2";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63345 "LKC Look b2"
{
    PageType = List;
    SourceTable = "LKC Rel b2";
    ApplicationArea = All;
    Caption = 'Look b2';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('L:open');
    end;
}

table 63346 "LKC Rel b3"
{
    LookupPageId = "LKC Look b3";
    DrillDownPageId = "LKC Look b3";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63347 "LKC Look b3"
{
    PageType = List;
    SourceTable = "LKC Rel b3";
    ApplicationArea = All;
    Caption = 'Look b3';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L:getrec ' + Rec."No." + '');
    end;
}

table 63348 "LKC Rel b4"
{
    LookupPageId = "LKC Look b4";
    DrillDownPageId = "LKC Look b4";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63349 "LKC Look b4"
{
    PageType = List;
    SourceTable = "LKC Rel b4";
    ApplicationArea = All;
    Caption = 'Look b4';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L:getcurr');
    end;
}

table 63350 "LKC Rel b5"
{
    LookupPageId = "LKC Look b5";
    DrillDownPageId = "LKC Look b5";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63351 "LKC Look b5"
{
    PageType = List;
    SourceTable = "LKC Rel b5";
    ApplicationArea = All;
    Caption = 'Look b5';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('L:query ' + Log.ActionText(CloseAction));
        exit(true);
    end;
}

table 63352 "LKC Rel b6"
{
    LookupPageId = "LKC Look b6";
    DrillDownPageId = "LKC Look b6";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63353 "LKC Look b6"
{
    PageType = List;
    SourceTable = "LKC Rel b6";
    ApplicationArea = All;
    Caption = 'Look b6';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnClosePage()
    begin
        Log.Add('L:close');
    end;
}

table 63354 "LKC Rel b7"
{
    LookupPageId = "LKC Look b7";
    DrillDownPageId = "LKC Look b7";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63355 "LKC Look b7"
{
    PageType = List;
    SourceTable = "LKC Rel b7";
    ApplicationArea = All;
    Caption = 'Look b7';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63356 "LKC Rel b8"
{
    LookupPageId = "LKC Look b8";
    DrillDownPageId = "LKC Look b8";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63357 "LKC Look b8"
{
    PageType = List;
    SourceTable = "LKC Rel b8";
    ApplicationArea = All;
    Caption = 'Look b8';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63358 "LKC Rel b9"
{
    LookupPageId = "LKC Look b9";
    DrillDownPageId = "LKC Look b9";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(5; "Child Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LKC Child" where(Parent = field("No.")));
            Editable = false;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63359 "LKC Look b9"
{
    PageType = List;
    SourceTable = "LKC Rel b9";
    ApplicationArea = All;
    Caption = 'Look b9';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
                field("Child Count"; Rec."Child Count") { }
            }
        }
    }
}

table 63360 "LKC Rel b10"
{
    LookupPageId = "LKC Look b10";
    DrillDownPageId = "LKC Look b10";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63361 "LKC Look b10"
{
    PageType = List;
    SourceTable = "LKC Rel b10";
    ApplicationArea = All;
    Caption = 'Look b10';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 63362 "LKC Rel b11"
{
    LookupPageId = "LKC Look b11";
    DrillDownPageId = "LKC Look b11";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63363 "LKC Look b11"
{
    PageType = List;
    SourceTable = "LKC Rel b11";
    ApplicationArea = All;
    Caption = 'Look b11';
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInit()
    begin
        Log.Add('L:init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('L:open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('L:getrec ' + Rec."No." + '');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L:getcurr');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('L:query ' + Log.ActionText(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('L:close');
    end;
}

table 63364 "LKC Rel b12"
{
    LookupPageId = "LKC Look b12";
    DrillDownPageId = "LKC Look b12";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63365 "LKC Look b12"
{
    PageType = List;
    SourceTable = "LKC Rel b12";
    ApplicationArea = All;
    Caption = 'Look b12';
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInit()
    begin
        Log.Add('L:init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('L:open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('L:getrec ' + Rec."No." + '');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L:getcurr');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('L:query ' + Log.ActionText(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('L:close');
    end;
}

page 63366 "LKC Target a3"
{
    PageType = Card;
    SourceTable = "LKC Rel a3";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                trigger OnAssistEdit()
                begin
                    Log.Add('K:assist');
                end;
            }
            field(Name; Rec.Name) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CardAct)
            {
                ApplicationArea = All;
                Caption = 'Card action';
                trigger OnAction()
                begin
                    Log.Add('K:action');
                end;
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('K:open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('K:getrec');
    end;
}

page 63367 "LKC Target a12"
{
    PageType = Card;
    SourceTable = "LKC Rel a12";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                trigger OnAssistEdit()
                begin
                    Log.Add('K:assist');
                end;
            }
            field(Name; Rec.Name) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CardAct)
            {
                ApplicationArea = All;
                Caption = 'Card action';
                trigger OnAction()
                begin
                    Log.Add('K:action');
                end;
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('K:open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('K:getrec');
    end;
}

page 63368 "LKC Card a5"
{
    PageType = Card;
    SourceTable = "LKC Rel a5";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                trigger OnAssistEdit()
                begin
                    Log.Add('K:assist');
                end;
            }
            field(Name; Rec.Name) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CardAct)
            {
                ApplicationArea = All;
                Caption = 'Card action';
                trigger OnAction()
                begin
                    Log.Add('K:action');
                end;
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('K:open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('K:getrec');
    end;
}

page 63369 "LKC Card a12"
{
    PageType = Card;
    SourceTable = "LKC Rel a12";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                trigger OnAssistEdit()
                begin
                    Log.Add('K:assist');
                end;
            }
            field(Name; Rec.Name) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CardAct)
            {
                ApplicationArea = All;
                Caption = 'Card action';
                trigger OnAction()
                begin
                    Log.Add('K:action');
                end;
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('K:open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('K:getrec');
    end;
}

page 63370 "LKC Card b0"
{
    PageType = Card;
    SourceTable = "LKC Rel b0";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
            }
            field(Name; Rec.Name) { }
        }
    }
}

codeunit 63371 "LKC Subs a10"
{
    var
        Log: Codeunit "LKC Log";

    [EventSubscriber(ObjectType::Table, Database::"LKC Rel a10", 'OnAfterInsertEvent', '', false, false)]
    local procedure Sub_insert(var Rec: Record "LKC Rel a10"; RunTrigger: Boolean)
    begin
        Log.Add('S:insert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LKC Rel a10", 'OnAfterModifyEvent', '', false, false)]
    local procedure Sub_modify(var Rec: Record "LKC Rel a10"; var xRec: Record "LKC Rel a10"; RunTrigger: Boolean)
    begin
        Log.Add('S:modify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LKC Rel a10", 'OnAfterDeleteEvent', '', false, false)]
    local procedure Sub_delete(var Rec: Record "LKC Rel a10"; RunTrigger: Boolean)
    begin
        Log.Add('S:delete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LKC Rel a10", 'OnAfterRenameEvent', '', false, false)]
    local procedure Sub_rename(var Rec: Record "LKC Rel a10"; var xRec: Record "LKC Rel a10"; RunTrigger: Boolean)
    begin
        Log.Add('S:rename');
    end;
}

codeunit 63372 "LKC Subs b8"
{
    var
        Log: Codeunit "LKC Log";

    [EventSubscriber(ObjectType::Page, Page::"LKC Look b8", 'OnOpenPageEvent', '', false, false)]
    local procedure Sub_open(var Rec: Record "LKC Rel b8")
    begin
        Log.Add('S:open');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LKC Look b8", 'OnClosePageEvent', '', false, false)]
    local procedure Sub_close(var Rec: Record "LKC Rel b8")
    begin
        Log.Add('S:close');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LKC Look b8", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub_getrec(var Rec: Record "LKC Rel b8")
    begin
        Log.Add('S:getrec');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LKC Look b8", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub_getcurr(var Rec: Record "LKC Rel b8")
    begin
        Log.Add('S:getcurr');
    end;
}

tableextension 63374 "LKC Rel a11 Ext" extends "LKC Rel a11"
{
    fields
    {
        field(63373; "Ext Note"; Text[30])
        {
            trigger OnValidate()
            begin
                Log.Add('E:note validate');
            end;
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInsert()
    begin
        Log.Add('E:insert');
    end;

    trigger OnModify()
    begin
        Log.Add('E:modify');
    end;

    trigger OnDelete()
    begin
        Log.Add('E:delete');
    end;

    trigger OnRename()
    begin
        Log.Add('E:rename');
    end;
}

pageextension 63375 "LKC Look b7 Ext" extends "LKC Look b7"
{
    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('X:open');
    end;

    trigger OnClosePage()
    begin
        Log.Add('X:close');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('X:getrec');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('X:getcurr');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('X:query ' + Log.ActionText(CloseAction));
        exit(true);
    end;
}

pageextension 63376 "LKC Look b10 Ext" extends "LKC Look b10"
{
    layout
    {
        addlast(Group)
        {
            field("Name Again"; Rec.Name) { ApplicationArea = All; }
        }
    }
}

codeunit 63377 "LKC Setup"
{
    procedure Reset()
    var
        Log: Codeunit "LKC Log";
    begin
        DelAll(Database::"LKC Rel a1");
        DelAll(Database::"LKC Rel a2");
        DelAll(Database::"LKC Rel a3");
        DelAll(Database::"LKC Rel a4");
        DelAll(Database::"LKC Rel a5");
        DelAll(Database::"LKC Rel a6");
        DelAll(Database::"LKC Rel a7");
        DelAll(Database::"LKC Rel a8");
        DelAll(Database::"LKC Rel a9");
        DelAll(Database::"LKC Rel a10");
        DelAll(Database::"LKC Rel a11");
        DelAll(Database::"LKC Rel a12");
        DelAll(Database::"LKC Rel b0");
        DelAll(Database::"LKC Rel b1");
        DelAll(Database::"LKC Rel b2");
        DelAll(Database::"LKC Rel b3");
        DelAll(Database::"LKC Rel b4");
        DelAll(Database::"LKC Rel b5");
        DelAll(Database::"LKC Rel b6");
        DelAll(Database::"LKC Rel b7");
        DelAll(Database::"LKC Rel b8");
        DelAll(Database::"LKC Rel b9");
        DelAll(Database::"LKC Rel b10");
        DelAll(Database::"LKC Rel b11");
        DelAll(Database::"LKC Rel b12");
        DelAll(Database::"LKC Child");
        DelAll(Database::"LKC Host");
        DelAll(Database::"LKC HostW");
        DelAll(Database::"LKC HostL");
        DelAll(Database::"LKC HostK");
        DelAll(Database::"LKC HostX");
        DelAll(Database::"LKC HostC");
        Log.Clear();
    end;

    local procedure DelAll(TableId: Integer)
    var
        R: RecordRef;
    begin
        R.Open(TableId);
        R.DeleteAll(false);
    end;

    procedure SeedRel(TableId: Integer; Rows: Integer)
    var
        R: RecordRef;
        i: Integer;
    begin
        R.Open(TableId);
        for i := 1 to Rows do begin
            R.Init();
            R.Field(1).Value := 'C' + Format(i);
            R.Field(2).Value := 'Name ' + Format(i);
            R.Insert(false);
        end;
    end;

    procedure SeedChild(Rows: Integer)
    var
        Child: Record "LKC Child";
        i: Integer;
    begin
        for i := 1 to Rows do begin
            Child.Init();
            Child.Parent := 'C' + Format(i);
            Child.Id := 1;
            Child.Insert(false);
        end;
    end;

    procedure SeedHost(TableId: Integer; KeyValue: Text; FieldNo: Integer; Value: Text)
    var
        R: RecordRef;
    begin
        R.Open(TableId);
        R.Init();
        R.Field(1).Value := KeyValue;
        if FieldNo > 0 then
            R.Field(FieldNo).Value := Value;
        R.Insert(false);
    end;

    procedure RowsText(TableId: Integer; FieldNo: Integer): Text
    var
        R: RecordRef;
        Result: Text;
    begin
        R.Open(TableId);
        if not R.FindSet() then
            exit('none');
        repeat
            Result += Format(R.Field(1).Value);
            if FieldNo > 0 then
                Result += '=' + Format(R.Field(FieldNo).Value);
            Result += ',';
        until R.Next() = 0;
        exit(Result);
    end;

    procedure RelCount(TableId: Integer): Integer
    var
        R: RecordRef;
    begin
        R.Open(TableId);
        exit(R.Count());
    end;
}

table 63378 "LKC Host"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[50]) { }
        field(10; R_a1; Code[20]) { TableRelation = "LKC Rel a1"."No."; }
        field(11; R_a2; Code[20]) { TableRelation = "LKC Rel a2"."No."; }
        field(12; R_a3; Code[20]) { TableRelation = "LKC Rel a3"."No."; }
        field(13; R_a4; Code[20]) { TableRelation = "LKC Rel a4"."No."; }
        field(14; R_a5; Code[20]) { TableRelation = "LKC Rel a5"."No."; }
        field(15; R_a6; Code[20]) { TableRelation = "LKC Rel a6"."No."; }
        field(16; R_a7; Code[20]) { TableRelation = "LKC Rel a7"."No."; }
        field(17; R_a8; Code[20]) { TableRelation = "LKC Rel a8"."No."; }
        field(18; R_a9; Code[20]) { TableRelation = "LKC Rel a9"."No."; }
        field(19; R_a10; Code[20]) { TableRelation = "LKC Rel a10"."No."; }
        field(20; R_a11; Code[20]) { TableRelation = "LKC Rel a11"."No."; }
        field(21; R_a12; Code[20]) { TableRelation = "LKC Rel a12"."No."; }
        field(22; R_b0; Code[20]) { TableRelation = "LKC Rel b0"."No."; }
        field(23; R_b1; Code[20]) { TableRelation = "LKC Rel b1"."No."; }
        field(24; R_b2; Code[20]) { TableRelation = "LKC Rel b2"."No."; }
        field(25; R_b3; Code[20]) { TableRelation = "LKC Rel b3"."No."; }
        field(26; R_b4; Code[20]) { TableRelation = "LKC Rel b4"."No."; }
        field(27; R_b5; Code[20]) { TableRelation = "LKC Rel b5"."No."; }
        field(28; R_b6; Code[20]) { TableRelation = "LKC Rel b6"."No."; }
        field(29; R_b7; Code[20]) { TableRelation = "LKC Rel b7"."No."; }
        field(30; R_b8; Code[20]) { TableRelation = "LKC Rel b8"."No."; }
        field(31; R_b9; Code[20]) { TableRelation = "LKC Rel b9"."No."; }
        field(32; R_b10; Code[20]) { TableRelation = "LKC Rel b10"."No."; }
        field(33; R_b11; Code[20]) { TableRelation = "LKC Rel b11"."No."; }
        field(34; R_b12; Code[20]) { TableRelation = "LKC Rel b12"."No."; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 63379 "LKC Host List"
{
    PageType = List;
    SourceTable = "LKC Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Note; Rec.Note) { }
                field(R_a1; Rec.R_a1) { }
                field(R_a2; Rec.R_a2) { }
                field(R_a3; Rec.R_a3) { }
                field(R_a4; Rec.R_a4) { }
                field(R_a5; Rec.R_a5) { }
                field(R_a6; Rec.R_a6) { }
                field(R_a7; Rec.R_a7) { }
                field(R_a8; Rec.R_a8) { }
                field(R_a9; Rec.R_a9) { }
                field(R_a10; Rec.R_a10) { }
                field(R_a11; Rec.R_a11) { }
                field(R_a12; Rec.R_a12) { }
                field(R_b0; Rec.R_b0) { }
                field(R_b1; Rec.R_b1) { }
                field(R_b2; Rec.R_b2) { }
                field(R_b3; Rec.R_b3) { }
                field(R_b4; Rec.R_b4) { }
                field(R_b5; Rec.R_b5) { }
                field(R_b6; Rec.R_b6) { }
                field(R_b7; Rec.R_b7) { }
                field(R_b8; Rec.R_b8) { }
                field(R_b9; Rec.R_b9) { }
                field(R_b10; Rec.R_b10) { }
                field(R_b11; Rec.R_b11) { }
                field(R_b12; Rec.R_b12) { }
            }
        }
    }
}

table 63380 "LKC HostL"
{
    fields
    {
        field(1; "No."; Code[20])
        {
            trigger OnValidate()
            begin
                Log.Add('H:no validate');
            end;
        }
        field(2; Ref; Code[20])
        {
            TableRelation = "LKC Rel b0"."No.";
            trigger OnValidate()
            begin
                Log.Add('H:ref validate');
            end;
        }
        field(3; Ref2; Code[20])
        {
            TableRelation = "LKC Rel b0"."No.";
            trigger OnValidate()
            begin
                Log.Add('H:ref2 validate');
            end;

            trigger OnLookup()
            begin
                Log.Add('H:ref2 lookup');
            end;
        }
        field(4; Note; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInsert()
    begin
        Log.Add('H:t insert');
    end;

    trigger OnModify()
    begin
        Log.Add('H:t modify');
    end;

    trigger OnDelete()
    begin
        Log.Add('H:t delete');
    end;

    trigger OnRename()
    begin
        Log.Add('H:t rename');
    end;
}

page 63381 "LKC HostL List"
{
    PageType = List;
    SourceTable = "LKC HostL";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref)
                {
                trigger OnValidate()
                begin
                    Log.Add('H:pc ref validate');
                end;
                }
                field(Ref2; Rec.Ref2) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('H:p open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('H:p new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('H:p insert');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('H:p modify');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        Log.Add('H:p delete');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('H:p getrec');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H:p getcurr');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H:p query ' + Log.ActionText(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H:p close');
    end;
}

page 63382 "LKC HostL Lk"
{
    PageType = List;
    SourceTable = "LKC HostL";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref)
                {
                trigger OnLookup(var Text: Text): Boolean
                begin
                    Log.Add('H:pc ref lookup');
                    exit(false);
                end;
                }
                field(Ref2; Rec.Ref2) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";
}

page 63383 "LKC HostL VisF"
{
    PageType = List;
    SourceTable = "LKC HostL";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref)
                {
                    Visible = ShowRef;
                }
                field(Ref2; Rec.Ref2) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    var
        ShowRef: Boolean;
}

page 63384 "LKC HostL VisT"
{
    PageType = List;
    SourceTable = "LKC HostL";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref)
                {
                    Visible = ShowRef;
                }
                field(Ref2; Rec.Ref2) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    var
        ShowRef: Boolean;

    trigger OnOpenPage()
    begin
        ShowRef := true;
    end;
}

table 63385 "LKC HostK"
{
    fields
    {
        field(1; "Code"; Code[20]) { TableRelation = "LKC Rel b0"."No."; }
        field(2; Note; Text[50]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 63386 "LKC HostK List"
{
    PageType = List;
    SourceTable = "LKC HostK";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code") { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

table 63387 "LKC HostX"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Ref; Code[20]) { TableRelation = "LKC Rel b0"."No."; }
        field(3; Note; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 63388 "LKC HostX List"
{
    PageType = List;
    SourceTable = "LKC HostX";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

tableextension 63390 "LKC HostX Ext" extends "LKC HostX"
{
    fields
    {
        field(63389; ExtRef; Code[20])
        {
            TableRelation = "LKC Rel b0"."No.";
            trigger OnValidate()
            begin
                Log.Add('X:ext validate');
            end;
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInsert()
    begin
        Log.Add('X:t insert');
    end;

    trigger OnModify()
    begin
        Log.Add('X:t modify');
    end;
}

pageextension 63391 "LKC HostX List Ext" extends "LKC HostX List"
{
    layout
    {
        addlast(Group)
        {
            field(ExtRef; Rec.ExtRef) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnOpenPage()
    begin
        Log.Add('X:p open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('X:p new');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('X:p getrec');
    end;
}

table 63392 "LKC HostW"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Ref; Code[20])
        {
            TableRelation = "LKC Rel a12"."No.";
            trigger OnValidate()
            begin
                Log.Add('W:ref validate');
            end;
        }
        field(3; Note; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    trigger OnInsert()
    begin
        Log.Add('W:t insert');
    end;

    trigger OnModify()
    begin
        Log.Add('W:t modify');
    end;

    procedure Describe(): Text
    begin
        Log.Add('W:describe');
        exit(Note);
    end;
}

page 63393 "LKC HostW List"
{
    PageType = List;
    SourceTable = "LKC HostW";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { Visible = ShowRef; }
                field(Note; Rec.Note) { }
            }
        }
    }

    var
        Log: Codeunit "LKC Log";
        ShowRef: Boolean;

    trigger OnOpenPage()
    begin
        Log.Add('W:p open');
        ShowRef := true;
    end;
}

table 63394 "LKC HostC"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Ref; Code[20]) { TableRelation = Customer."No."; }
        field(3; Note; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 63395 "LKC HostC List"
{
    PageType = List;
    SourceTable = "LKC HostC";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

codeunit 63396 "LKC Cust Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LKC Log";

    [EventSubscriber(ObjectType::Page, Page::"Customer Lookup", 'OnOpenPageEvent', '', false, false)]
    local procedure LkOpen(var Rec: Record Customer)
    begin
        Log.Add('S:lk open');
    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Lookup", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure LkGetRec(var Rec: Record Customer)
    begin
        Log.Add('S:lk getrec');
    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Lookup", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure LkGetCurr(var Rec: Record Customer)
    begin
        Log.Add('S:lk getcurr');
    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Lookup", 'OnClosePageEvent', '', false, false)]
    local procedure LkClose(var Rec: Record Customer)
    begin
        Log.Add('S:lk close');
    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Card", 'OnOpenPageEvent', '', false, false)]
    local procedure CardOpen(var Rec: Record Customer)
    begin
        Log.Add('S:card open');
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterInsertEvent', '', false, false)]
    local procedure CustInsert(var Rec: Record Customer; RunTrigger: Boolean)
    begin
        Log.Add('S:cust insert');
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterModifyEvent', '', false, false)]
    local procedure CustModify(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    begin
        Log.Add('S:cust modify');
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterDeleteEvent', '', false, false)]
    local procedure CustDelete(var Rec: Record Customer; RunTrigger: Boolean)
    begin
        Log.Add('S:cust delete');
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterRenameEvent', '', false, false)]
    local procedure CustRename(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    begin
        Log.Add('S:cust rename');
    end;
}

codeunit 63397 "LKC Cust Keep"
{
    SingleInstance = true;

    var
        Saved: Record Customer temporary;
        IsSaved: Boolean;

    procedure Take()
    var
        Customer: Record Customer;
    begin
        if not IsSaved then begin
            Saved.Reset();
            Saved.DeleteAll();
            if Customer.FindSet() then
                repeat
                    Saved := Customer;
                    Saved.Insert(false);
                until Customer.Next() = 0;
            IsSaved := true;
        end;
        Customer.Reset();
        Customer.DeleteAll(false);
    end;

    procedure Give()
    var
        Customer: Record Customer;
    begin
        if not IsSaved then
            exit;
        Customer.DeleteAll(false);
        Saved.Reset();
        if Saved.FindSet() then
            repeat
                Customer := Saved;
                Customer.Insert(false);
            until Saved.Next() = 0;
        Saved.DeleteAll();
        IsSaved := false;
    end;
}

table 64648 "LKC HostK2"
{
    fields
    {
        field(1; K1; Code[20]) { TableRelation = "LKC Rel b0"."No."; }
        field(2; K2; Code[20]) { TableRelation = "LKC Rel b11"."No."; }
        field(3; Note; Text[50]) { }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
    }
}

page 64649 "LKC HostK2 List"
{
    PageType = List;
    SourceTable = "LKC HostK2";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(K1; Rec.K1) { }
                field(K2; Rec.K2) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

table 64650 "LKC HostF"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Ref; Code[20]) { TableRelation = "LKC Rel b0"."No."; }
        field(3; FlowA; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LKC Rel b0".Name where("No." = field("No.")));
            Editable = false;
        }
        field(4; FlowB; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LKC Rel b11".Name where("No." = field("No.")));
            Editable = false;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 64651 "LKC HostF List"
{
    PageType = List;
    SourceTable = "LKC HostF";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(FlowA; Rec.FlowA) { }
                field(FlowB; Rec.FlowB) { }
            }
        }
    }
}

table 64652 "LKC HostV"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Ref; Code[20]) { TableRelation = "LKC Rel b0"."No."; }
        field(3; Note; Text[50])
        {
            trigger OnValidate()
            begin
                Touch();
            end;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    local procedure Touch()
    begin
        Log.Add('V:note validate');
    end;
}

page 64653 "LKC HostV List"
{
    PageType = List;
    SourceTable = "LKC HostV";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

table 64654 "LKC HostAll"
{
    fields
    {
        field(1; K1; Code[20]) { TableRelation = "LKC Rel a12"."No."; }
        field(2; K2; Code[20]) { TableRelation = Customer."No."; }
        field(3; Note; Text[50])
        {
            trigger OnValidate()
            begin
                Touch();
            end;
        }
        field(4; FlowA; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LKC Rel a12".Name where("No." = field(K1)));
            Editable = false;
        }
        field(5; FlowB; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Customer.Name where("No." = field(K2)));
            Editable = false;
        }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
    }

    var
        Log: Codeunit "LKC Log";

    local procedure Touch()
    begin
        Log.Add('A:note validate');
    end;
}

page 64655 "LKC HostAll List"
{
    PageType = List;
    SourceTable = "LKC HostAll";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(K1; Rec.K1) { }
                field(K2; Rec.K2) { }
                field(Note; Rec.Note) { }
                field(FlowA; Rec.FlowA) { }
                field(FlowB; Rec.FlowB) { }
            }
        }
    }
}
