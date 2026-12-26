// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-datacaptionexpression-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84202 to 84214
// local object: the page shapes, their triggers and the expression are what the tests check.
// Probe (al-runner issues 6924 and 9508): AL code opens a Worksheet that has a DataCaptionExpression, with Page.Run(Id, Rec) and a PageHandler or with
//   Page.RunModal(Id, Rec) and a ModalPageHandler. How often does the expression run before the handler, on which row, and does that depend on (1) the
//   VALUES in the handed record and (2) facts of the page that have nothing to do with the caption? DCGLog.Codeunit.al and DCWLog.Codeunit.al measure
//   only a handed record without values and pages without control, action or row triggers.
// Cells: the scenario in the test name is Page, Rows, Record, Run.
//   Page: Plain (OnOpenPage only), Ctl (OnValidate, OnLookup, an action whose Visible is a page variable), RowTrig (OnAfterGetRecord,
//     OnAfterGetCurrRecord, OnNewRecord), Props (AutoSplitKey, SaveValues), OpenVars (OnOpenPage assigns the global that the expression assigns, sets a
//     filter in filter group 2 and calls CurrPage.Update(false)), Ext (a page extension with OnOpenPage, OnAfterGetCurrRecord, a control and an
//     action), RecProc (the expression is a procedure of the source table), All (Ctl, RowTrig, AutoSplitKey, OpenVars and RecProc together).
//   Rows of the view: NoRow, OneRow, ThreeRows; two SetRange filters. Record: Fresh (filters only), First or Last (a row of the view, as Insert or
//     FindLast leaves it), Outside (a row that the filters exclude). Every page but Props has DelayedInsert and no SaveValues.
//   Close at the end of the scenario: the handler only calls Close() and reads nothing. A modal handler never calls Close(): it returns.
//   End of the name: how often the expression ran before the handler, and on which row (1 to 3, or blank) it ran first.
// Log: O = OnOpenPage, E:<line>;e = start and end of the expression with the Line No. of Rec, R:<line> = OnAfterGetRecord, C:<line> =
//   OnAfterGetCurrRecord, W = OnNewRecord, XO and XC = the triggers of the page extension, H = the handler starts, c = after its Caption() call,
//   r = after its control reads, z = after Close(). 'shown' = what the handler read; 'rec' = the test's record after the open.
// Results on BC 27.5, 28.5 and 29.0, the same values on all three, for the 81 Page.Run cells:
//   Without row triggers (Plain, Ctl, Props, OpenVars, RecProc) the expression runs once for each row of the view, in the order in which
//     the page reads the rows. The values in the handed record decide only that order: a record without values or on the first row reads
//     1, 2, 3. A record on the last row, or outside the filters with a key after the view, reads 3, 2, 1, and the page stands on row 3.
//   A view without rows: twice, on the blank row.
//   Control and action triggers, AutoSplitKey, SaveValues, DelayedInsert, an OnOpenPage that assigns, filters and calls
//     CurrPage.Update(false), and an expression in the table change nothing.
//   With row triggers (RowTrig, All) it runs after each OnAfterGetRecord (when three rows were read, the page then reads the current row twice
//     more and the expression runs after the second of these reads), and once more after OnAfterGetCurrRecord.
//     The page extension of Ext (OnOpenPage, OnAfterGetCurrRecord, a control and an action together) adds one evaluation before its
//     OnAfterGetCurrRecord and one after it. No cell has an extension with one of these four parts alone.
//   The control reads and Close() of the handler run it no more. Page.Run leaves the record of the caller as it was.
// The 18 Page.RunModal cells gave on BC 27.5, 28.5 and 29.0 the same log up to the end of the handler, the same caption, rows and
//   record as the Page.Run cell with the same page, rows and record.
// Not measured: a Trap, a run through a page variable, marks, a temporary record, an expression that raises an error, other page types.
// BC versions: 27.5, 28.5, 29.0

table 84202 "DCV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Template; Code[10]) { }
        field(2; Batch; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(4; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Template, Batch, "Line No.") { Clustered = true; }
    }

    procedure DataCap() Result: Text
    var
        Head: Record "DCV Head";
        Log: Codeunit "DCV Log";
    begin
        Log.Add('E:' + Format("Line No."));
        if Head.Get(Batch) then
            Result := Head.Title;
        Log.Add('e');
    end;
}

table 84203 "DCV Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Title; Text[50]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 84204 "DCV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        ShownValues: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Show(Values: Text)
    begin
        ShownValues := Values;
    end;

    procedure Shown(): Text
    begin
        exit(ShownValues);
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

page 84205 "DCV WS Plain"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV Plain';
    DataCaptionExpression = Cap();
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G) { ApplicationArea = All; }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];

    local procedure Cap() Result: Text
    var
        Head: Record "DCV Head";
    begin
        Log.Add('E:' + Format(Rec."Line No."));
        if Head.Get(Rec.Batch) then
            Result := Head.Title;
        G := 'cap-ran';
        Log.Add('e');
    end;
}

page 84206 "DCV WS Ctl"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV Ctl';
    DataCaptionExpression = Cap();
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Log.Add('L');
                        exit(false);
                    end;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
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
                Visible = not InLookup;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        InLookup := CurrPage.LookupMode();
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];
        InLookup: Boolean;

    local procedure Cap() Result: Text
    var
        Head: Record "DCV Head";
    begin
        Log.Add('E:' + Format(Rec."Line No."));
        if Head.Get(Rec.Batch) then
            Result := Head.Title;
        G := 'cap-ran';
        Log.Add('e');
    end;
}

page 84207 "DCV WS RowTrig"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV RowTrig';
    DataCaptionExpression = Cap();
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G) { ApplicationArea = All; }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W');
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];

    local procedure Cap() Result: Text
    var
        Head: Record "DCV Head";
    begin
        Log.Add('E:' + Format(Rec."Line No."));
        if Head.Get(Rec.Batch) then
            Result := Head.Title;
        G := 'cap-ran';
        Log.Add('e');
    end;
}

page 84208 "DCV WS Props"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV Props';
    DataCaptionExpression = Cap();
    AutoSplitKey = true;
    SaveValues = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G) { ApplicationArea = All; }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];

    local procedure Cap() Result: Text
    var
        Head: Record "DCV Head";
    begin
        Log.Add('E:' + Format(Rec."Line No."));
        if Head.Get(Rec.Batch) then
            Result := Head.Title;
        Log.Add('e');
    end;
}

page 84209 "DCV WS OpenVars"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV OpenVars';
    DataCaptionExpression = Cap();
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G) { ApplicationArea = All; }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        G := 'cap-ran';
        Rec.FilterGroup(2);
        Rec.SetRange(Template, 'T');
        Rec.FilterGroup(0);
        CurrPage.Update(false);
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];

    local procedure Cap() Result: Text
    var
        Head: Record "DCV Head";
    begin
        Log.Add('E:' + Format(Rec."Line No."));
        if Head.Get(Rec.Batch) then
            Result := Head.Title;
        G := 'cap-ran';
        Log.Add('e');
    end;
}

page 84210 "DCV WS Ext"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV Ext';
    DataCaptionExpression = Cap();
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G) { ApplicationArea = All; }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];

    local procedure Cap() Result: Text
    var
        Head: Record "DCV Head";
    begin
        Log.Add('E:' + Format(Rec."Line No."));
        if Head.Get(Rec.Batch) then
            Result := Head.Title;
        G := 'cap-ran';
        Log.Add('e');
    end;
}

page 84211 "DCV WS RecProc"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV RecProc';
    DataCaptionExpression = Rec.DataCap();
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G) { ApplicationArea = All; }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];
}

page 84212 "DCV WS All"
{
    PageType = Worksheet;
    SourceTable = "DCV Row";
    Caption = 'DCV All';
    DataCaptionExpression = Rec.DataCap();
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(GlobalCtl; G)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Log.Add('L');
                        exit(false);
                    end;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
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
                Visible = not InLookup;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        G := 'cap-ran';
        Rec.FilterGroup(2);
        Rec.SetRange(Template, 'T');
        Rec.FilterGroup(0);
        InLookup := CurrPage.LookupMode();
        CurrPage.Update(false);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W');
    end;

    var
        Log: Codeunit "DCV Log";
        G: Text[30];
        InLookup: Boolean;
}

pageextension 84213 "DCV WS Ext Ext" extends "DCV WS Ext"
{
    layout
    {
        addlast(Lines)
        {
            field(ExtCtl; ExtText)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    ExtLog.Add('XV');
                end;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(ExtAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('XA');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ExtLog.Add('XO');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('XC');
    end;

    var
        ExtLog: Codeunit "DCV Log";
        ExtText: Text[30];
}

codeunit 84214 "DCV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "DCV Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainNoRowFreshRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with OnOpenPage only, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainNoRowFreshRunModal_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.RunModal opens a page with OnOpenPage only, handed a record variable with filters only, over no row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainNoRowOutsideRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with OnOpenPage only, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainNoRowOutsideRunModal_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.RunModal opens a page with OnOpenPage only, handed a row that the filters exclude, over no row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ClosePlain')]
    procedure Page_DataCaptionExpression_PlainNoRowOutsideRunClose_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with OnOpenPage only, handed a row that the filters exclude, over no row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainOneRowFreshRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with OnOpenPage only, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainOneRowFreshRunModal_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.RunModal opens a page with OnOpenPage only, handed a record variable with filters only, over one row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainOneRowLastRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with OnOpenPage only, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainOneRowLastRunModal_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.RunModal opens a page with OnOpenPage only, handed the last row of the view, over one row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ClosePlain')]
    procedure Page_DataCaptionExpression_PlainOneRowLastRunClose_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with OnOpenPage only, handed the last row of the view, over one row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainOneRowOutsideRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with OnOpenPage only, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainOneRowOutsideRunModal_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.RunModal opens a page with OnOpenPage only, handed a row that the filters exclude, over one row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page with OnOpenPage only, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsFreshRunModal_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.RunModal opens a page with OnOpenPage only, handed a record variable with filters only, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsFirstRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page with OnOpenPage only, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsFirstRunModal_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.RunModal opens a page with OnOpenPage only, handed the first row of the view, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsLastRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with OnOpenPage only, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsLastRunModal_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.RunModal opens a page with OnOpenPage only, handed the last row of the view, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ClosePlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsLastRunClose_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with OnOpenPage only, handed the last row of the view, over three rows; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsOutsideRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with OnOpenPage only, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Page_DataCaptionExpression_PlainThreeRowsOutsideRunModal_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.RunModal opens a page with OnOpenPage only, handed a row that the filters exclude, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV Plain - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlNoRowFreshRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with control and action triggers, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlNoRowOutsideRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with control and action triggers, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlOneRowFreshRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with control and action triggers, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlOneRowLastRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with control and action triggers, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlOneRowOutsideRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with control and action triggers, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlThreeRowsFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page with control and action triggers, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlThreeRowsFirstRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page with control and action triggers, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlThreeRowsLastRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with control and action triggers, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Page_DataCaptionExpression_CtlThreeRowsOutsideRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with control and action triggers, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ctl - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigNoRowFreshRun_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with row triggers, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigNoRowOutsideRun_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with row triggers, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigOneRowFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with row triggers, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigOneRowLastRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with row triggers, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigOneRowOutsideRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with row triggers, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigThreeRowsFreshRun_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.Run opens a page with row triggers, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:20000;E:20000;e;R:30000;E:30000;e;R:10000;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigThreeRowsFirstRun_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.Run opens a page with row triggers, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:20000;E:20000;e;R:30000;E:30000;e;R:10000;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigThreeRowsLastRun_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with row triggers, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure Page_DataCaptionExpression_RowTrigThreeRowsOutsideRun_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with row triggers, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RowTrig - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsNoRowFreshRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B0 g= line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsNoRowOutsideRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B0 g= line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsOneRowFreshRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsOneRowLastRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsOneRowOutsideRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsThreeRowsFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsThreeRowsFirstRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsThreeRowsLastRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Page_DataCaptionExpression_PropsThreeRowsOutsideRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page with AutoSplitKey and SaveValues, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Props - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsNoRowFreshRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsNoRowOutsideRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsOneRowFreshRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsOneRowLastRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsOneRowOutsideRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsThreeRowsFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsThreeRowsFirstRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsThreeRowsLastRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure Page_DataCaptionExpression_OpenVarsThreeRowsOutsideRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false), handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV OpenVars - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtNoRowFreshRun_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with a page extension, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:0;e;XC;E:0;e;E:0;e;XC;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtNoRowOutsideRun_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with a page extension, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:0;e;XC;E:0;e;E:0;e;XC;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtOneRowFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with a page extension, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:10000;e;E:10000;e;XC;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtOneRowLastRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with a page extension, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:10000;e;E:10000;e;XC;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtOneRowOutsideRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with a page extension, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:10000;e;E:10000;e;XC;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtThreeRowsFreshRun_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.Run opens a page with a page extension, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:10000;e;E:20000;e;E:30000;e;E:10000;e;XC;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtThreeRowsFirstRun_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.Run opens a page with a page extension, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:10000;e;E:20000;e;E:30000;e;E:10000;e;XC;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtThreeRowsLastRun_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with a page extension, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:30000;e;E:20000;e;E:10000;e;E:30000;e;XC;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Page_DataCaptionExpression_ExtThreeRowsOutsideRun_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with a page extension, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Expect('log', 'O;XO;E:30000;e;E:20000;e;E:10000;e;E:30000;e;XC;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV Ext - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcNoRowFreshRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B0 g= line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcNoRowOutsideRun_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B0 g= line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseRecProc')]
    procedure Page_DataCaptionExpression_RecProcNoRowOutsideRunClose_Runs2FromBlankRow()
    // CLAIM: the caption expression runs 2 times before the handler, on the blank row, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a row that the filters exclude, over no row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:0;e;E:0;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcOneRowFreshRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcOneRowLastRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseRecProc')]
    procedure Page_DataCaptionExpression_RecProcOneRowLastRunClose_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed the last row of the view, over one row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcOneRowOutsideRun_Runs1FromRow1()
    // CLAIM: the caption expression runs 1 time before the handler, on row 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B1 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcThreeRowsFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcThreeRowsFirstRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 2, 3, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:10000;e;E:20000;e;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B3 g= line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcThreeRowsLastRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseRecProc')]
    procedure Page_DataCaptionExpression_RecProcThreeRowsLastRunClose_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed the last row of the view, over three rows; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure Page_DataCaptionExpression_RecProcThreeRowsOutsideRun_Runs3FromRow3()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 3, 2, 1, and not again, when Page.Run opens a page whose expression is a procedure of the source table, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Expect('log', 'O;E:30000;e;E:20000;e;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV RecProc - Title B3 g= line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllNoRowFreshRun_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with all these facts together, handed a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllNoRowFreshRunModal_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.RunModal opens a page with all these facts together, handed a record variable with filters only, over no row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', '/0/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllNoRowOutsideRun_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with all these facts together, handed a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllNoRowOutsideRunModal_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.RunModal opens a page with all these facts together, handed a row that the filters exclude, over no row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B0 g=cap-ran line=0 name=');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseAll')]
    procedure Page_DataCaptionExpression_AllNoRowOutsideRunClose_Runs4FromBlankRow()
    // CLAIM: the caption expression runs 4 times before the handler, on the blank row, and not again, when Page.Run opens a page with all these facts together, handed a row that the filters exclude, over no row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;W;E:0;e;C:0;E:0;e;W;E:0;e;C:0;E:0;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllOneRowFreshRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with all these facts together, handed a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllOneRowFreshRunModal_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.RunModal opens a page with all these facts together, handed a record variable with filters only, over one row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllOneRowLastRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with all these facts together, handed the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllOneRowLastRunModal_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.RunModal opens a page with all these facts together, handed the last row of the view, over one row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseAll')]
    procedure Page_DataCaptionExpression_AllOneRowLastRunClose_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with all these facts together, handed the last row of the view, over one row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B1/10000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllOneRowOutsideRun_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.Run opens a page with all these facts together, handed a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllOneRowOutsideRunModal_Runs3FromRow1()
    // CLAIM: the caption expression runs 3 times before the handler, on rows 1, 1, 1, and not again, when Page.RunModal opens a page with all these facts together, handed a row that the filters exclude, over one row; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B1 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B1');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsFreshRun_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.Run opens a page with all these facts together, handed a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:20000;E:20000;e;R:30000;E:30000;e;R:10000;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsFreshRunModal_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.RunModal opens a page with all these facts together, handed a record variable with filters only, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:20000;E:20000;e;R:30000;E:30000;e;R:10000;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', '/0/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsFirstRun_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.Run opens a page with all these facts together, handed the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:20000;E:20000;e;R:30000;E:30000;e;R:10000;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsFirstRunModal_Runs5FromRow1()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 1, 2, 3, 1, 1, and not again, when Page.RunModal opens a page with all these facts together, handed the first row of the view, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:10000;E:10000;e;R:20000;E:20000;e;R:30000;E:30000;e;R:10000;R:10000;E:10000;e;C:10000;E:10000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=10000 name=Name 1');
        Observer.Expect('rec', 'B3/10000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsLastRun_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with all these facts together, handed the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsLastRunModal_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.RunModal opens a page with all these facts together, handed the last row of the view, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsLastRunClose_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with all these facts together, handed the last row of the view, over three rows; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;z;');
        Observer.Expect('shown', '');
        Observer.Expect('rec', 'B3/30000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsOutsideRun_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.Run opens a page with all these facts together, handed a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;c;r;z;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure Page_DataCaptionExpression_AllThreeRowsOutsideRunModal_Runs5FromRow3()
    // CLAIM: the caption expression runs 5 times before the handler, on rows 3, 2, 1, 3, 3, and not again, when Page.RunModal opens a page with all these facts together, handed a row that the filters exclude, over three rows; the handler returns without Close().
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Expect('log', 'O;R:30000;E:30000;e;R:20000;E:20000;e;R:10000;E:10000;e;R:30000;R:30000;E:30000;e;C:30000;E:30000;e;H;c;r;');
        Observer.Expect('shown', 'cap=DCV All - Title B3 g=cap-ran line=30000 name=Name 3');
        Observer.Expect('rec', 'B9/90000/Template: T, Batch: B3');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    local procedure Prepare(Batch: Code[10]; Kind: Text; var Row: Record "DCV Row")
    var
        Head: Record "DCV Head";
    begin
        Clear(Observer);
        Row.DeleteAll();
        Head.DeleteAll();
        AddHead('B0');
        AddHead('B1');
        AddHead('B3');
        AddHead('B9');
        AddRow('B1', 10000);
        AddRow('B3', 10000);
        AddRow('B3', 20000);
        AddRow('B3', 30000);
        AddRow('B9', 90000);
        Clear(Row);
        if Kind = 'Outside' then
            Row.Get('T', 'B9', 90000);
        Row.SetRange(Template, 'T');
        Row.SetRange(Batch, Batch);
        case Kind of
            'First':
                Row.FindFirst();
            'Last':
                Row.FindLast();
        end;
        Log.Show('');
        if Log.Take() <> '' then;
    end;

    local procedure AddHead(HeadCode: Code[10])
    var
        Head: Record "DCV Head";
    begin
        Head.Init();
        Head."Code" := HeadCode;
        Head.Title := 'Title ' + HeadCode;
        Head.Insert();
    end;

    local procedure AddRow(Batch: Code[10]; LineNo: Integer)
    var
        Row: Record "DCV Row";
    begin
        Row.Init();
        Row.Template := 'T';
        Row.Batch := Batch;
        Row."Line No." := LineNo;
        Row.Name := 'Name ' + Format(LineNo / 10000);
        Row.Insert();
    end;

    local procedure Facts(var Row: Record "DCV Row")
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('shown', Log.Shown());
        Observer.Observe('rec', Row.Batch + '/' + Format(Row."Line No.") + '/' + Row.GetFilters());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [PageHandler]
    procedure ReadPlain(var P: TestPage "DCV WS Plain")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [ModalPageHandler]
    procedure MReadPlain(var P: TestPage "DCV WS Plain")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
    end;

    [PageHandler]
    procedure ClosePlain(var P: TestPage "DCV WS Plain")
    begin
        Log.Add('H');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadCtl(var P: TestPage "DCV WS Ctl")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadRowTrig(var P: TestPage "DCV WS RowTrig")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadProps(var P: TestPage "DCV WS Props")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadOpenVars(var P: TestPage "DCV WS OpenVars")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadExt(var P: TestPage "DCV WS Ext")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadRecProc(var P: TestPage "DCV WS RecProc")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure CloseRecProc(var P: TestPage "DCV WS RecProc")
    begin
        Log.Add('H');
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure ReadAll(var P: TestPage "DCV WS All")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
        P.Close();
        Log.Add('z');
    end;

    [ModalPageHandler]
    procedure MReadAll(var P: TestPage "DCV WS All")
    var
        Shown: Text;
    begin
        Log.Add('H');
        Shown := 'cap=' + P.Caption();
        Log.Add('c');
        Shown += ' g=' + P.GlobalCtl.Value() + ' line=' + P.LineCtl.Value() + ' name=' + P.NameCtl.Value();
        Log.Show(Shown);
        Log.Add('r');
    end;

    [PageHandler]
    procedure CloseAll(var P: TestPage "DCV WS All")
    begin
        Log.Add('H');
        P.Close();
        Log.Add('z');
    end;
}
