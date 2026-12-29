// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-editable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: Assert; own table 87186, codeunits 87186 and 87187, pages 86550 to 86561
// local object: the page type, the page properties and the code in OnInit and OnOpenPage are what is under test
// Probe (al-runner issue 6924): does a page in lookup mode that shows no row have the built-in OK when its open triggers assign CurrPage.Editable?
//   A page that is no List has OK on no row while its repeater can take a new line. This file asks whether an assignment while the page opens changes that.
// Cells: Page_RunModal_<page shape>_<assignment>[_Preset<value of Page.Editable on the variable>][_Row]_<run form>_<answer>.
//   Run forms: Var = Page variable with LookupMode(true) and RunModal(), Static = Page.RunModal(Id, Rec) with its return value used.
//   The table is empty, except in the _Row cells (one row).
// Results: measured on 27.5, 28.5 and 29.0, the same on all three (except the 11 cells named below).
//   A page with a repeater that can take a new line has OK on no row, unless CurrPage.Editable is false after the open triggers. The last assignment
//   in OnOpenPage decides, with one exception: when Editable is already false before OnOpenPage (OnInit, or Page.Editable(false) on the variable),
//   true in OnOpenPage does not bring OK back. A List, a page with Editable = false and a page with InsertAllowed = false never have OK on no row.
//   Predicted, not measured yet: the 11 cells <Card, Document, ListPlus, NoType>_InitFalseOpenTrue and _OpenTrue_PresetFalse,
//   WorksheetPayment_OpenTrue_PresetFalse, Worksheet_InitFalse_PresetTrue and Worksheet_InitTrue_PresetFalse.
// Not measured: Page.RunModal(0, Rec) and a TableRelation lookup, a static run of a page over a temporary table, an assignment in another trigger,
//   a page extension that assigns it, a page without a repeater (corpus PR 2804 has pages without a repeater and without an assignment).
// Second batch (the "_Cells" tests, the "_Mode" tests and the "_Twice" tests; pages 86569 to 86573), one string per cell:
//   measured on 28.5 only. A lookup run by id, filtered-empty, temporary record behaves like (Id, Rec). ModifyAllowed = false and
//   DeleteAllowed = false change nothing. CurrPage.LookupMode in OnOpenPage, true or false, changes neither OK nor the answer.
//   A false assigned on a page variable stays for its next run.
// Not measured in the second batch: a third run after false then true, LookupMode in OnInit, a page run twice with LookupMode(false)
//   in the first run, RunModal after Run on one variable, LookupMode calls on Document, ListPlus, List and a page without PageType.
// BC versions: 27, 28, 29

table 87186 "PLE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys { key(PK; "Line No.") { Clustered = true; } }
}

codeunit 87186 "PLE Setup"
{
    SingleInstance = true;

    var
        InitCode: Integer;
        OpenCode: Integer;
        LookupModeCode: Integer;

    procedure Set(NewInitCode: Integer; NewOpenCode: Integer)
    begin
        InitCode := NewInitCode;
        OpenCode := NewOpenCode;
        LookupModeCode := 0;
    end;

    // Read by the two "PLE LookupMode" pages: 1 = OnOpenPage calls CurrPage.LookupMode(true) before the assignment,
    // 2 = LookupMode(true) after it, 3 = LookupMode(false) after it.
    procedure SetLookupMode(NewLookupModeCode: Integer)
    begin
        LookupModeCode := NewLookupModeCode;
    end;

    procedure OnOpenLookupMode(): Integer
    begin
        exit(LookupModeCode);
    end;

    // 0 = no assignment, 1 = true, 2 = false, 3 = false then true, 4 = true then false
    procedure OnInitCode(): Integer
    begin
        exit(InitCode);
    end;

    procedure OnOpenCode(): Integer
    begin
        exit(OpenCode);
    end;
}

page 86550 "PLE Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86551 "PLE List"
{
    PageType = List;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86552 "PLE Card"
{
    PageType = Card;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86553 "PLE Document"
{
    PageType = Document;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86554 "PLE ListPlus"
{
    PageType = ListPlus;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86555 "PLE NoType"
{
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86556 "PLE WorksheetNoEdit"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86557 "PLE CardNoEdit"
{
    PageType = Card;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86558 "PLE WorksheetNoInsert"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86559 "PLE WorksheetNoDelete"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86560 "PLE WorksheetTemp"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86561 "PLE WorksheetPayment"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            3:
                begin
                    CurrPage.Editable := false;
                    CurrPage.Editable := true;
                end;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'NEW';
    end;
}

page 86569 "PLE LookupMode Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        if Setup.OnOpenLookupMode() = 1 then
            CurrPage.LookupMode(true);
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
        if Setup.OnOpenLookupMode() = 2 then
            CurrPage.LookupMode(true);
        if Setup.OnOpenLookupMode() = 3 then
            CurrPage.LookupMode(false);
    end;
}

page 86570 "PLE LookupMode Card"
{
    PageType = Card;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnInitCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        if Setup.OnOpenLookupMode() = 1 then
            CurrPage.LookupMode(true);
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
        if Setup.OnOpenLookupMode() = 2 then
            CurrPage.LookupMode(true);
        if Setup.OnOpenLookupMode() = 3 then
            CurrPage.LookupMode(false);
    end;
}

page 86571 "PLE WorksheetNoModify"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86572 "PLE CardNoModify"
{
    PageType = Card;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

page 86573 "PLE CardNoDelete"
{
    PageType = Card;
    SourceTable = "PLE Row";
    ApplicationArea = All;
    UsageCategory = None;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Codeunit "PLE Setup";
    begin
        case Setup.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
    end;
}

codeunit 87187 "PLE Lookup OK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        OkAnswer: Text;

    local procedure Initialize()
    var
        Row: Record "PLE Row";
        Setup: Codeunit "PLE Setup";
    begin
        Row.DeleteAll();
        Setup.Set(0, 0);
        OkAnswer := 'handler not called';
        Commit();
    end;

    local procedure AddRow()
    var
        Row: Record "PLE Row";
    begin
        Row."Line No." := 10000;
        Row.Name := 'ROW';
        Row.Insert();
        Commit();
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_None_Var_HasOk()
    // CLAIM: a Worksheet, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_None_Static_HasOk()
    // CLAIM: a Worksheet, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrue_Var_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrue_Static_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalse_Static_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitTrue_Var_HasOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitTrue_Static_HasOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitFalse_Static_NoOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalseTrue_Var_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalseTrue_Static_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE Worksheet", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_None_Var_NoOk()
    // CLAIM: a List, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_None_Static_NoOk()
    // CLAIM: a List, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenTrue_Var_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenTrue_Static_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenFalse_Var_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenFalse_Static_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_InitTrue_Var_NoOk()
    // CLAIM: a List, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_InitTrue_Static_NoOk()
    // CLAIM: a List, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_InitFalse_Var_NoOk()
    // CLAIM: a List, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_InitFalse_Static_NoOk()
    // CLAIM: a List, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenFalseTrue_Var_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenFalseTrue_Static_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenTrueFalse_Var_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenTrueFalse_Static_NoOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE List", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_None_Var_HasOk()
    // CLAIM: a Card with a repeater, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_None_Static_HasOk()
    // CLAIM: a Card with a repeater, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenTrue_Var_HasOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenTrue_Static_HasOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenFalse_Var_NoOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenFalse_Static_NoOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_InitTrue_Var_HasOk()
    // CLAIM: a Card with a repeater, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_InitTrue_Static_HasOk()
    // CLAIM: a Card with a repeater, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_InitFalse_Var_NoOk()
    // CLAIM: a Card with a repeater, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_InitFalse_Static_NoOk()
    // CLAIM: a Card with a repeater, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenFalseTrue_Var_HasOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenFalseTrue_Static_HasOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE Card", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_None_Var_HasOk()
    // CLAIM: a Document with a repeater, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_None_Static_HasOk()
    // CLAIM: a Document with a repeater, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenTrue_Var_HasOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenTrue_Static_HasOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenFalse_Var_NoOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenFalse_Static_NoOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_InitTrue_Var_HasOk()
    // CLAIM: a Document with a repeater, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_InitTrue_Static_HasOk()
    // CLAIM: a Document with a repeater, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_InitFalse_Var_NoOk()
    // CLAIM: a Document with a repeater, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_InitFalse_Static_NoOk()
    // CLAIM: a Document with a repeater, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenFalseTrue_Var_HasOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenFalseTrue_Static_HasOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE Document", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_None_Var_HasOk()
    // CLAIM: a ListPlus, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_None_Static_HasOk()
    // CLAIM: a ListPlus, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenTrue_Var_HasOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenTrue_Static_HasOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenFalse_Var_NoOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenFalse_Static_NoOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_InitTrue_Var_HasOk()
    // CLAIM: a ListPlus, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_InitTrue_Static_HasOk()
    // CLAIM: a ListPlus, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_InitFalse_Var_NoOk()
    // CLAIM: a ListPlus, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_InitFalse_Static_NoOk()
    // CLAIM: a ListPlus, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenFalseTrue_Var_HasOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenFalseTrue_Static_HasOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenTrueFalse_Var_NoOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenTrueFalse_Static_NoOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE ListPlus", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_None_Var_HasOk()
    // CLAIM: a page without PageType, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_None_Static_HasOk()
    // CLAIM: a page without PageType, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenTrue_Var_HasOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenTrue_Static_HasOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenFalse_Var_NoOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenFalse_Static_NoOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_InitTrue_Var_HasOk()
    // CLAIM: a page without PageType, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_InitTrue_Static_HasOk()
    // CLAIM: a page without PageType, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_InitFalse_Var_NoOk()
    // CLAIM: a page without PageType, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_InitFalse_Static_NoOk()
    // CLAIM: a page without PageType, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenFalseTrue_Var_HasOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenFalseTrue_Static_HasOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenTrueFalse_Var_NoOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenTrueFalse_Static_NoOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE NoType", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_None_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_None_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenTrue_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenTrue_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenFalse_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenFalse_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_InitTrue_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_InitTrue_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_InitFalse_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_InitFalse_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenFalseTrue_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenFalseTrue_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoEditHandler')]
    procedure Page_RunModal_WorksheetNoEdit_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Worksheet with Editable = false, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE WorksheetNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_None_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_None_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenTrue_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenTrue_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenFalse_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenFalse_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_InitTrue_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_InitTrue_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_InitFalse_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_InitFalse_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenFalseTrue_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenFalseTrue_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE CardNoEdit";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardNoEditHandler')]
    procedure Page_RunModal_CardNoEdit_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Card with a repeater and Editable = false, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE CardNoEdit", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_None_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_None_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenTrue_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenTrue_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenFalse_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenFalse_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_InitTrue_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_InitTrue_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_InitFalse_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_InitFalse_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenFalseTrue_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenFalseTrue_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoInsert";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoInsertHandler')]
    procedure Page_RunModal_WorksheetNoInsert_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Worksheet with InsertAllowed = false, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE WorksheetNoInsert", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_None_Var_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_None_Static_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, no assignment of CurrPage.Editable, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenTrue_Var_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenTrue_Static_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenFalse_Var_NoOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenFalse_Static_NoOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_InitTrue_Var_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_InitTrue_Static_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnInit sets CurrPage.Editable to true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_InitFalse_Var_NoOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_InitFalse_Static_NoOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnInit sets CurrPage.Editable to false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenFalseTrue_Var_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenFalseTrue_Static_HasOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to false, then true, run by Page.RunModal(Id, Rec) over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetNoDelete";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_OpenTrueFalse_Static_NoOk()
    // CLAIM: a Worksheet with DeleteAllowed = false, OnOpenPage sets CurrPage.Editable to true, then false, run by Page.RunModal(Id, Rec) over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Row: Record "PLE Row";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Closed := Page.RunModal(Page::"PLE WorksheetNoDelete", Row);
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_None_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_OpenTrue_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_OpenFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_InitTrue_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_InitFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_OpenFalseTrue_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetTempHandler')]
    procedure Page_RunModal_WorksheetTemp_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetTemp";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_None_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, no assignment of CurrPage.Editable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_OpenTrue_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_OpenFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_InitTrue_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnInit sets CurrPage.Editable to true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_InitFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnInit sets CurrPage.Editable to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_OpenFalseTrue_Var_HasOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnOpenPage sets CurrPage.Editable to false, then true, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 3);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_OpenTrueFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnOpenPage sets CurrPage.Editable to true, then false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 4);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitFalseOpenTrue_Var_NoOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to false, OnOpenPage to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_InitFalseOpenTrue_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnInit sets CurrPage.Editable to false, OnOpenPage to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitTrueOpenFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to true, OnOpenPage to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_InitTrueOpenFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnInit sets CurrPage.Editable to true, OnOpenPage to false, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_None_PresetFalse_Var_NoOk()
    // CLAIM: a Worksheet, no assignment of CurrPage.Editable, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrue_PresetFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalse_PresetFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_None_PresetTrue_Var_HasOk()
    // CLAIM: a Worksheet, no assignment of CurrPage.Editable, Page.Editable(true) on the variable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 0);
        Pg.LookupMode(true);
        Pg.Editable(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrue_PresetTrue_Var_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, Page.Editable(true) on the variable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalse_PresetTrue_Var_NoOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, Page.Editable(true) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Pg.Editable(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenTrue_Row_Var_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_OpenFalse_Row_Var_HasOk()
    // CLAIM: a Worksheet, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenTrue_Row_Var_HasOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Page_RunModal_List_OpenFalse_Row_Var_HasOk()
    // CLAIM: a List, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE List";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenTrue_Row_Var_HasOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenFalse_Row_Var_HasOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenTrue_Row_Var_HasOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenFalse_Row_Var_HasOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenTrue_Row_Var_HasOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenFalse_Row_Var_HasOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenTrue_Row_Var_HasOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to true, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenFalse_Row_Var_HasOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to false, run by a Page variable in lookup mode over one row: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        AddRow();
        Setup.Set(0, 2);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_InitFalseOpenTrue_Var_NoOk()
    // CLAIM: a Card with a repeater, OnInit sets CurrPage.Editable to false, OnOpenPage to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_OpenTrue_PresetFalse_Var_NoOk()
    // CLAIM: a Card with a repeater, OnOpenPage sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Card";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_InitFalseOpenTrue_Var_NoOk()
    // CLAIM: a Document with a repeater, OnInit sets CurrPage.Editable to false, OnOpenPage to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_OpenTrue_PresetFalse_Var_NoOk()
    // CLAIM: a Document with a repeater, OnOpenPage sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Document";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_InitFalseOpenTrue_Var_NoOk()
    // CLAIM: a ListPlus, OnInit sets CurrPage.Editable to false, OnOpenPage to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_OpenTrue_PresetFalse_Var_NoOk()
    // CLAIM: a ListPlus, OnOpenPage sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE ListPlus";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_InitFalseOpenTrue_Var_NoOk()
    // CLAIM: a page without PageType, OnInit sets CurrPage.Editable to false, OnOpenPage to true, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 1);
        Pg.LookupMode(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_OpenTrue_PresetFalse_Var_NoOk()
    // CLAIM: a page without PageType, OnOpenPage sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE NoType";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetPaymentHandler')]
    procedure Page_RunModal_WorksheetPayment_OpenTrue_PresetFalse_Var_NoOk()
    // CLAIM: a Worksheet over a temporary table with AutoSplitKey, DelayedInsert and OnNewRecord, OnOpenPage sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE WorksheetPayment";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(0, 1);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitFalse_PresetTrue_Var_HasOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to false, Page.Editable(true) on the variable, run by a Page variable in lookup mode over an empty table: OK is there and answers LookupOK.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(2, 0);
        Pg.LookupMode(true);
        Pg.Editable(true);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=found;Action=LookupOK', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_InitTrue_PresetFalse_Var_NoOk()
    // CLAIM: a Worksheet, OnInit sets CurrPage.Editable to true, Page.Editable(false) on the variable, run by a Page variable in lookup mode over an empty table: the page has no OK and the run answers LookupCancel.
    var
        Setup: Codeunit "PLE Setup";
        Pg: Page "PLE Worksheet";
        Closed: Action;
    begin
        Initialize();
        Setup.Set(1, 0);
        Pg.LookupMode(true);
        Pg.Editable(false);
        Closed := Pg.RunModal();
        Assert.AreEqual('OK=TestActionNotFound;Action=LookupCancel', 'OK=' + OkAnswer + ';Action=' + Format(Closed), 'OK of the page and the answer of the run');
    end;

    [ModalPageHandler]
    procedure WorksheetHandler(var P: TestPage "PLE Worksheet")
    begin
        if TryWorksheetOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetOk(var P: TestPage "PLE Worksheet")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ListHandler(var P: TestPage "PLE List")
    begin
        if TryListOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryListOk(var P: TestPage "PLE List")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardHandler(var P: TestPage "PLE Card")
    begin
        if TryCardOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryCardOk(var P: TestPage "PLE Card")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure DocumentHandler(var P: TestPage "PLE Document")
    begin
        if TryDocumentOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryDocumentOk(var P: TestPage "PLE Document")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ListPlusHandler(var P: TestPage "PLE ListPlus")
    begin
        if TryListPlusOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryListPlusOk(var P: TestPage "PLE ListPlus")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NoTypeHandler(var P: TestPage "PLE NoType")
    begin
        if TryNoTypeOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryNoTypeOk(var P: TestPage "PLE NoType")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WorksheetNoEditHandler(var P: TestPage "PLE WorksheetNoEdit")
    begin
        if TryWorksheetNoEditOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetNoEditOk(var P: TestPage "PLE WorksheetNoEdit")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardNoEditHandler(var P: TestPage "PLE CardNoEdit")
    begin
        if TryCardNoEditOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryCardNoEditOk(var P: TestPage "PLE CardNoEdit")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WorksheetNoInsertHandler(var P: TestPage "PLE WorksheetNoInsert")
    begin
        if TryWorksheetNoInsertOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetNoInsertOk(var P: TestPage "PLE WorksheetNoInsert")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WorksheetNoDeleteHandler(var P: TestPage "PLE WorksheetNoDelete")
    begin
        if TryWorksheetNoDeleteOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetNoDeleteOk(var P: TestPage "PLE WorksheetNoDelete")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WorksheetTempHandler(var P: TestPage "PLE WorksheetTemp")
    begin
        if TryWorksheetTempOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetTempOk(var P: TestPage "PLE WorksheetTemp")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WorksheetPaymentHandler(var P: TestPage "PLE WorksheetPayment")
    begin
        if TryWorksheetPaymentOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetPaymentOk(var P: TestPage "PLE WorksheetPayment")
    begin
        P.OK().Invoke();
    end;

    // The tests below hold one string per cell: "<OK of the page: f found, n not found>,<answer of the run>".
    // Route: V = page variable with LookupMode(true), W = page variable without it, S0 = Page.RunModal(Id),
    // SR = Page.RunModal(Id, Rec), SF = the same with a filtered-empty Rec over a table with a row,
    // ST = with a temporary Rec, SU = with a temporary Rec while the table has a row.
    // Value: o0 = no assignment, o1 = true, o2 = false, o4 = true then false in OnOpenPage; i2 = false in OnInit.

    local procedure Prepare(Route: Text; InitCode: Integer; OpenCode: Integer; LookupModeCode: Integer)
    var
        Row: Record "PLE Row";
        Setup: Codeunit "PLE Setup";
    begin
        Initialize();
        if (Route = 'SF') or (Route = 'SU') then
            AddRow();
        Setup.Set(InitCode, OpenCode);
        Setup.SetLookupMode(LookupModeCode);
    end;

    local procedure Cell(PageId: Integer; Route: Text; InitCode: Integer; OpenCode: Integer; LookupModeCode: Integer): Text
    var
        Row: Record "PLE Row";
        TempRow: Record "PLE Row" temporary;
        Closed: Action;
    begin
        Prepare(Route, InitCode, OpenCode, LookupModeCode);
        asserterror
        begin
            case Route of
                'V', 'W':
                    Closed := RunVariable(PageId, Route = 'V');
                'S0':
                    Closed := Page.RunModal(PageId);
                'SR':
                    Closed := Page.RunModal(PageId, Row);
                'SF':
                    begin
                        Row.SetRange("Line No.", 1);
                        Closed := Page.RunModal(PageId, Row);
                    end;
                'ST', 'SU':
                    Closed := Page.RunModal(PageId, TempRow);
            end;
            Error('PLE marker');
        end;
        exit(Found() + ',' + Answer(Closed));
    end;

    local procedure Found(): Text
    begin
        case OkAnswer of
            'found':
                exit('f');
            'TestActionNotFound':
                exit('n');
        end;
        exit(OkAnswer);
    end;

    local procedure Answer(Closed: Action): Text
    begin
        if GetLastErrorText() = 'PLE marker' then
            exit(Format(Closed));
        exit('E:' + GetLastErrorCode());
    end;

    local procedure RunVariable(PageId: Integer; Lookup: Boolean): Action
    var
        Worksheet: Page "PLE Worksheet";
        CardPage: Page "PLE Card";
        ModeWorksheet: Page "PLE LookupMode Worksheet";
        ModeCard: Page "PLE LookupMode Card";
        NoModifyWorksheet: Page "PLE WorksheetNoModify";
        NoModifyCard: Page "PLE CardNoModify";
        NoDeleteCard: Page "PLE CardNoDelete";
    begin
        case PageId of
            Page::"PLE Worksheet":
                begin
                    if Lookup then
                        Worksheet.LookupMode(true);
                    exit(Worksheet.RunModal());
                end;
            Page::"PLE Card":
                begin
                    if Lookup then
                        CardPage.LookupMode(true);
                    exit(CardPage.RunModal());
                end;
            Page::"PLE LookupMode Worksheet":
                begin
                    if Lookup then
                        ModeWorksheet.LookupMode(true);
                    exit(ModeWorksheet.RunModal());
                end;
            Page::"PLE LookupMode Card":
                begin
                    if Lookup then
                        ModeCard.LookupMode(true);
                    exit(ModeCard.RunModal());
                end;
            Page::"PLE WorksheetNoModify":
                begin
                    if Lookup then
                        NoModifyWorksheet.LookupMode(true);
                    exit(NoModifyWorksheet.RunModal());
                end;
            Page::"PLE CardNoModify":
                begin
                    if Lookup then
                        NoModifyCard.LookupMode(true);
                    exit(NoModifyCard.RunModal());
                end;
            Page::"PLE CardNoDelete":
                begin
                    if Lookup then
                        NoDeleteCard.LookupMode(true);
                    exit(NoDeleteCard.RunModal());
                end;
        end;
    end;

    local procedure AssertFollowsAssignment(PageId: Integer; Route: Text)
    begin
        Assert.AreEqual('f,LookupOK', Cell(PageId, Route, 0, 0, 0), Route + '.o0');
        Assert.AreEqual('f,LookupOK', Cell(PageId, Route, 0, 1, 0), Route + '.o1');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, Route, 0, 2, 0), Route + '.o2');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, Route, 0, 4, 0), Route + '.o4');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_StaticId_Cells()
    // CLAIM: Page.RunModal(Id) on a Worksheet over no row: OK follows the assignment of CurrPage.Editable.
    begin
        AssertFollowsAssignment(Page::"PLE Worksheet", 'S0');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_StaticFiltered_Cells()
    // CLAIM: Page.RunModal(Id, Rec) with a filtered-empty Rec on a Worksheet: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Worksheet", 'SF');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_StaticTemp_Cells()
    // CLAIM: Page.RunModal(Id, temporary Rec) on a Worksheet over a persisted source table: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Worksheet", 'ST');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_StaticTempRow_Cells()
    // CLAIM: the same while the table has a row.
    begin
        AssertFollowsAssignment(Page::"PLE Worksheet", 'SU');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_StaticId_Cells()
    // CLAIM: Page.RunModal(Id) on a Card over no row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Card", 'S0');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_StaticFiltered_Cells()
    // CLAIM: a Card run with a filtered-empty Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Card", 'SF');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_StaticTemp_Cells()
    // CLAIM: a Card run with a temporary Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Card", 'ST');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_StaticTempRow_Cells()
    // CLAIM: a Card run with a temporary Rec while the table has a row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Card", 'SU');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_StaticId_Cells()
    // CLAIM: Page.RunModal(Id) on a Document over no row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Document", 'S0');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_StaticFiltered_Cells()
    // CLAIM: a Document run with a filtered-empty Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Document", 'SF');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_StaticTemp_Cells()
    // CLAIM: a Document run with a temporary Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Document", 'ST');
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Page_RunModal_Document_StaticTempRow_Cells()
    // CLAIM: a Document run with a temporary Rec while the table has a row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE Document", 'SU');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_StaticId_Cells()
    // CLAIM: Page.RunModal(Id) on a ListPlus over no row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE ListPlus", 'S0');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_StaticFiltered_Cells()
    // CLAIM: a ListPlus run with a filtered-empty Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE ListPlus", 'SF');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_StaticTemp_Cells()
    // CLAIM: a ListPlus run with a temporary Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE ListPlus", 'ST');
    end;

    [Test]
    [HandlerFunctions('ListPlusHandler')]
    procedure Page_RunModal_ListPlus_StaticTempRow_Cells()
    // CLAIM: a ListPlus run with a temporary Rec while the table has a row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE ListPlus", 'SU');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_StaticId_Cells()
    // CLAIM: Page.RunModal(Id) on a page without PageType over no row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE NoType", 'S0');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_StaticFiltered_Cells()
    // CLAIM: a page without PageType run with a filtered-empty Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE NoType", 'SF');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_StaticTemp_Cells()
    // CLAIM: a page without PageType run with a temporary Rec: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE NoType", 'ST');
    end;

    [Test]
    [HandlerFunctions('NoTypeHandler')]
    procedure Page_RunModal_NoType_StaticTempRow_Cells()
    // CLAIM: a page without PageType run with a temporary Rec while the table has a row: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE NoType", 'SU');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoDeleteHandler')]
    procedure Page_RunModal_WorksheetNoDelete_StaticId_Cells()
    // CLAIM: DeleteAllowed = false, Page.RunModal(Id): OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE WorksheetNoDelete", 'S0');
    end;

    [Test]
    [HandlerFunctions('CardNoDeleteHandler')]
    procedure Page_RunModal_CardNoDelete_Var_Cells()
    // CLAIM: a Card with DeleteAllowed = false, page variable in lookup mode: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE CardNoDelete", 'V');
    end;

    [Test]
    [HandlerFunctions('CardNoDeleteHandler')]
    procedure Page_RunModal_CardNoDelete_StaticId_Cells()
    // CLAIM: the same, Page.RunModal(Id).
    begin
        AssertFollowsAssignment(Page::"PLE CardNoDelete", 'S0');
    end;

    [Test]
    [HandlerFunctions('CardNoDeleteHandler')]
    procedure Page_RunModal_CardNoDelete_Static_Cells()
    // CLAIM: the same, Page.RunModal(Id, Rec).
    begin
        AssertFollowsAssignment(Page::"PLE CardNoDelete", 'SR');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoModifyHandler')]
    procedure Page_RunModal_WorksheetNoModify_Var_Cells()
    // CLAIM: ModifyAllowed = false, page variable in lookup mode: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE WorksheetNoModify", 'V');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoModifyHandler')]
    procedure Page_RunModal_WorksheetNoModify_StaticId_Cells()
    // CLAIM: the same, Page.RunModal(Id).
    begin
        AssertFollowsAssignment(Page::"PLE WorksheetNoModify", 'S0');
    end;

    [Test]
    [HandlerFunctions('WorksheetNoModifyHandler')]
    procedure Page_RunModal_WorksheetNoModify_Static_Cells()
    // CLAIM: the same, Page.RunModal(Id, Rec).
    begin
        AssertFollowsAssignment(Page::"PLE WorksheetNoModify", 'SR');
    end;

    [Test]
    [HandlerFunctions('CardNoModifyHandler')]
    procedure Page_RunModal_CardNoModify_Var_Cells()
    // CLAIM: a Card with ModifyAllowed = false, page variable in lookup mode: OK follows the assignment.
    begin
        AssertFollowsAssignment(Page::"PLE CardNoModify", 'V');
    end;

    [Test]
    [HandlerFunctions('CardNoModifyHandler')]
    procedure Page_RunModal_CardNoModify_StaticId_Cells()
    // CLAIM: the same, Page.RunModal(Id).
    begin
        AssertFollowsAssignment(Page::"PLE CardNoModify", 'S0');
    end;

    [Test]
    [HandlerFunctions('CardNoModifyHandler')]
    procedure Page_RunModal_CardNoModify_Static_Cells()
    // CLAIM: the same, Page.RunModal(Id, Rec).
    begin
        AssertFollowsAssignment(Page::"PLE CardNoModify", 'SR');
    end;

    // OnOpenPage calls CurrPage.LookupMode(true) before (Position 1) or after (Position 2) the assignment.
    local procedure AssertModeTrueLookup(PageId: Integer; Position: Integer)
    begin
        Assert.AreEqual('f,LookupOK', Cell(PageId, 'V', 0, 1, Position), 'V.o1');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'V', 0, 2, Position), 'V.o2');
        Assert.AreEqual('f,LookupOK', Cell(PageId, 'S0', 0, 1, Position), 'S0.o1');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'S0', 0, 2, Position), 'S0.o2');
        Assert.AreEqual('f,LookupOK', Cell(PageId, 'SR', 0, 1, Position), 'SR.o1');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'SR', 0, 2, Position), 'SR.o2');
    end;

    local procedure AssertModeTrueNoLookup(PageId: Integer; Position: Integer)
    begin
        Assert.AreEqual('f,OK', Cell(PageId, 'W', 0, 2, Position), 'W.o2');
        Assert.AreEqual('f,OK', Cell(PageId, 'W', 0, 4, Position), 'W.o4');
        Assert.AreEqual('f,OK', Cell(PageId, 'W', 2, 0, Position), 'W.i2');
    end;

    local procedure AssertModeFalseOk(PageId: Integer)
    begin
        Assert.AreEqual('f,LookupOK', Cell(PageId, 'V', 0, 1, 3), 'V.o1');
        Assert.AreEqual('f,LookupOK', Cell(PageId, 'S0', 0, 1, 3), 'S0.o1');
        Assert.AreEqual('f,LookupOK', Cell(PageId, 'SR', 0, 1, 3), 'SR.o1');
    end;

    local procedure AssertModeFalseNoOk(PageId: Integer)
    begin
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'V', 0, 2, 3), 'V.o2');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'V', 0, 4, 3), 'V.o4');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'V', 2, 0, 3), 'V.i2');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'S0', 0, 2, 3), 'S0.o2');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'S0', 0, 4, 3), 'S0.o4');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'S0', 2, 0, 3), 'S0.i2');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'SR', 0, 2, 3), 'SR.o2');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'SR', 0, 4, 3), 'SR.o4');
        Assert.AreEqual('n,LookupCancel', Cell(PageId, 'SR', 2, 0, 3), 'SR.i2');
    end;

    [Test]
    [HandlerFunctions('LookupModeWorksheetHandler')]
    procedure Page_RunModal_Worksheet_ModeBefore_Lookup()
    // CLAIM: LookupMode(true) in OnOpenPage before the assignment changes nothing for a lookup run.
    begin
        AssertModeTrueLookup(Page::"PLE LookupMode Worksheet", 1);
    end;

    [Test]
    [HandlerFunctions('LookupModeWorksheetHandler')]
    procedure Page_RunModal_Worksheet_ModeBefore_NoLookup()
    // CLAIM: a page variable not in lookup mode keeps OK and answers OK when OnOpenPage calls LookupMode(true) first.
    begin
        AssertModeTrueNoLookup(Page::"PLE LookupMode Worksheet", 1);
    end;

    [Test]
    [HandlerFunctions('LookupModeWorksheetHandler')]
    procedure Page_RunModal_Worksheet_ModeAfter_Lookup()
    // CLAIM: LookupMode(true) after the assignment changes nothing for a lookup run.
    begin
        AssertModeTrueLookup(Page::"PLE LookupMode Worksheet", 2);
    end;

    [Test]
    [HandlerFunctions('LookupModeWorksheetHandler')]
    procedure Page_RunModal_Worksheet_ModeAfter_NoLookup()
    // CLAIM: a page variable not in lookup mode keeps OK and answers OK with LookupMode(true) after the assignment.
    begin
        AssertModeTrueNoLookup(Page::"PLE LookupMode Worksheet", 2);
    end;

    [Test]
    [HandlerFunctions('LookupModeWorksheetHandler')]
    procedure Page_RunModal_Worksheet_ModeFalse_Ok()
    // CLAIM: LookupMode(false) in OnOpenPage does not take the lookup answer from a run with OK.
    begin
        AssertModeFalseOk(Page::"PLE LookupMode Worksheet");
    end;

    [Test]
    [HandlerFunctions('LookupModeWorksheetHandler')]
    procedure Page_RunModal_Worksheet_ModeFalse_NoOk()
    // CLAIM: LookupMode(false) in OnOpenPage does not bring OK back to a lookup run without it.
    begin
        AssertModeFalseNoOk(Page::"PLE LookupMode Worksheet");
    end;

    [Test]
    [HandlerFunctions('LookupModeCardHandler')]
    procedure Page_RunModal_Card_ModeBefore_Lookup()
    // CLAIM: Card, LookupMode(true) before the assignment, lookup runs.
    begin
        AssertModeTrueLookup(Page::"PLE LookupMode Card", 1);
    end;

    [Test]
    [HandlerFunctions('LookupModeCardHandler')]
    procedure Page_RunModal_Card_ModeBefore_NoLookup()
    // CLAIM: Card, LookupMode(true) before the assignment, page variable not in lookup mode.
    begin
        AssertModeTrueNoLookup(Page::"PLE LookupMode Card", 1);
    end;

    [Test]
    [HandlerFunctions('LookupModeCardHandler')]
    procedure Page_RunModal_Card_ModeAfter_Lookup()
    // CLAIM: Card, LookupMode(true) after the assignment, lookup runs.
    begin
        AssertModeTrueLookup(Page::"PLE LookupMode Card", 2);
    end;

    [Test]
    [HandlerFunctions('LookupModeCardHandler')]
    procedure Page_RunModal_Card_ModeAfter_NoLookup()
    // CLAIM: Card, LookupMode(true) after the assignment, page variable not in lookup mode.
    begin
        AssertModeTrueNoLookup(Page::"PLE LookupMode Card", 2);
    end;

    [Test]
    [HandlerFunctions('LookupModeCardHandler')]
    procedure Page_RunModal_Card_ModeFalse_Ok()
    // CLAIM: Card, LookupMode(false) in OnOpenPage, runs with OK.
    begin
        AssertModeFalseOk(Page::"PLE LookupMode Card");
    end;

    [Test]
    [HandlerFunctions('LookupModeCardHandler')]
    procedure Page_RunModal_Card_ModeFalse_NoOk()
    // CLAIM: Card, LookupMode(false) in OnOpenPage, lookup runs without OK.
    begin
        AssertModeFalseNoOk(Page::"PLE LookupMode Card");
    end;

    // One page variable run twice. Cell: "<first run>|<second run>"; OpenCode of each run as o<first>o<second>.
    local procedure Twice(PageId: Integer; Lookup: Boolean; First: Integer; Second: Integer): Text
    var
        Setup: Codeunit "PLE Setup";
        Worksheet: Page "PLE Worksheet";
        CardPage: Page "PLE Card";
        Closed: Action;
        Closed2: Action;
        FirstFound: Text;
    begin
        Prepare('V', 0, First, 0);
        asserterror
        begin
            if PageId = Page::"PLE Worksheet" then begin
                if Lookup then
                    Worksheet.LookupMode(true);
                Closed := Worksheet.RunModal();
            end else begin
                if Lookup then
                    CardPage.LookupMode(true);
                Closed := CardPage.RunModal();
            end;
            FirstFound := Found();
            OkAnswer := 'nh';
            Setup.Set(0, Second);
            if PageId = Page::"PLE Worksheet" then
                Closed2 := Worksheet.RunModal()
            else
                Closed2 := CardPage.RunModal();
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            exit('E:' + GetLastErrorCode());
        exit(FirstFound + ',' + Format(Closed) + '|' + Found() + ',' + Format(Closed2));
    end;

    local procedure AssertTwiceOk(PageId: Integer)
    begin
        Assert.AreEqual('f,LookupOK|f,LookupOK', Twice(PageId, true, 1, 1), 'o1o1');
        Assert.AreEqual('f,LookupOK|f,LookupOK', Twice(PageId, true, 0, 1), 'o0o1');
        Assert.AreEqual('f,LookupOK|f,LookupOK', Twice(PageId, true, 1, 0), 'o1o0');
    end;

    local procedure AssertTwiceNoOk(PageId: Integer)
    begin
        Assert.AreEqual('n,LookupCancel|n,LookupCancel', Twice(PageId, true, 2, 0), 'o2o0');
        Assert.AreEqual('n,LookupCancel|n,LookupCancel', Twice(PageId, true, 2, 1), 'o2o1');
        Assert.AreEqual('n,LookupCancel|n,LookupCancel', Twice(PageId, true, 2, 2), 'o2o2');
    end;

    local procedure AssertTwiceOkThenNoOk(PageId: Integer)
    begin
        Assert.AreEqual('f,LookupOK|n,LookupCancel', Twice(PageId, true, 0, 2), 'o0o2');
        Assert.AreEqual('f,LookupOK|n,LookupCancel', Twice(PageId, true, 1, 2), 'o1o2');
    end;

    local procedure AssertTwiceNoLookup(PageId: Integer)
    begin
        Assert.AreEqual('f,OK|f,OK', Twice(PageId, false, 2, 0), 'W.o2o0');
        Assert.AreEqual('f,OK|f,OK', Twice(PageId, false, 2, 2), 'W.o2o2');
        Assert.AreEqual('f,OK|f,OK', Twice(PageId, false, 0, 2), 'W.o0o2');
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_Twice_HasOk()
    // CLAIM: a lookup page variable run twice keeps OK when neither run assigns false.
    begin
        AssertTwiceOk(Page::"PLE Worksheet");
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_Twice_NoOk()
    // CLAIM: a false assigned in the first run stays on the page variable for the second.
    begin
        AssertTwiceNoOk(Page::"PLE Worksheet");
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_Twice_OkThenNoOk()
    // CLAIM: false assigned in the second run takes OK from the second run only.
    begin
        AssertTwiceOkThenNoOk(Page::"PLE Worksheet");
    end;

    [Test]
    [HandlerFunctions('WorksheetHandler')]
    procedure Page_RunModal_Worksheet_Twice_NoLookup()
    // CLAIM: a page variable not in lookup mode has OK in both runs.
    begin
        AssertTwiceNoLookup(Page::"PLE Worksheet");
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_Twice_HasOk()
    // CLAIM: Card, run twice, neither run assigns false.
    begin
        AssertTwiceOk(Page::"PLE Card");
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_Twice_NoOk()
    // CLAIM: Card, a false assigned in the first run stays.
    begin
        AssertTwiceNoOk(Page::"PLE Card");
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_Twice_OkThenNoOk()
    // CLAIM: Card, false assigned in the second run only.
    begin
        AssertTwiceOkThenNoOk(Page::"PLE Card");
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Page_RunModal_Card_Twice_NoLookup()
    // CLAIM: Card, page variable not in lookup mode, both runs have OK.
    begin
        AssertTwiceNoLookup(Page::"PLE Card");
    end;

    [ModalPageHandler]
    procedure LookupModeWorksheetHandler(var P: TestPage "PLE LookupMode Worksheet")
    begin
        if TryLookupModeWorksheetOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryLookupModeWorksheetOk(var P: TestPage "PLE LookupMode Worksheet")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure LookupModeCardHandler(var P: TestPage "PLE LookupMode Card")
    begin
        if TryLookupModeCardOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryLookupModeCardOk(var P: TestPage "PLE LookupMode Card")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WorksheetNoModifyHandler(var P: TestPage "PLE WorksheetNoModify")
    begin
        if TryWorksheetNoModifyOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryWorksheetNoModifyOk(var P: TestPage "PLE WorksheetNoModify")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardNoModifyHandler(var P: TestPage "PLE CardNoModify")
    begin
        if TryCardNoModifyOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryCardNoModifyOk(var P: TestPage "PLE CardNoModify")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardNoDeleteHandler(var P: TestPage "PLE CardNoDelete")
    begin
        if TryCardNoDeleteOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryCardNoDeleteOk(var P: TestPage "PLE CardNoDelete")
    begin
        P.OK().Invoke();
    end;
}
