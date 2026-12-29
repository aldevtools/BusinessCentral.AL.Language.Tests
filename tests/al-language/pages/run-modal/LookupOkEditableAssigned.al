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

    procedure Set(NewInitCode: Integer; NewOpenCode: Integer)
    begin
        InitCode := NewInitCode;
        OpenCode := NewOpenCode;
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
}
