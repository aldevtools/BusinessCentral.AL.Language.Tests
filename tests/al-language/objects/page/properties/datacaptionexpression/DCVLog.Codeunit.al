// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-datacaptionexpression-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84202 to 84214
// Probe (al-runner issues 6924 and 9508): AL code opens a Worksheet that has a DataCaptionExpression, with Page.Run(Id, Rec) and a PageHandler or with
//   Page.RunModal(Id, Rec) and a ModalPageHandler. How often does the expression run before the handler, on which row, and does that depend on (1) the
//   VALUES in the handed record and (2) facts of the page that have nothing to do with the caption? DCGLog.Codeunit.al and DCWLog.Codeunit.al measure
//   only a handed record without values and pages without control, action or row triggers.
// Cells: the test name is Page_Rows_Record_Run.
//   Page: Plain (OnOpenPage only), Ctl (OnValidate, OnLookup, an action whose Visible is a page variable), RowTrig (OnAfterGetRecord,
//     OnAfterGetCurrRecord, OnNewRecord), Props (AutoSplitKey, SaveValues), OpenVars (OnOpenPage assigns the global that the expression assigns, sets a
//     filter in filter group 2 and calls CurrPage.Update(false)), Ext (a page extension with OnOpenPage, OnAfterGetCurrRecord, a control and an
//     action), RecProc (the expression is a procedure of the source table), All (Ctl, RowTrig, AutoSplitKey, OpenVars and RecProc together).
//   Rows of the view: NoRow, OneRow, ThreeRows; two SetRange filters. Record: Fresh (filters only), First or Last (a row of the view, as Insert or
//     FindLast leaves it), Outside (a row that the filters exclude). Every page but Props has DelayedInsert and no SaveValues.
//   Close at the end of the name: the handler only calls Close() and reads nothing.
// Log: O = OnOpenPage, E:<line>;e = start and end of the expression with the Line No. of Rec, R:<line> = OnAfterGetRecord, C:<line> =
//   OnAfterGetCurrRecord, W = OnNewRecord, XO and XC = the triggers of the page extension, H = the handler starts, c = after its Caption() call,
//   r = after its control reads, z = after Close(). 'shown' = what the handler read; 'rec' = the test's record after the open.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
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
    procedure Plain_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_NoRow_Fresh_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_NoRow_Outside_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ClosePlain')]
    procedure Plain_NoRow_Outside_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a row that the filters exclude, over no row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_OneRow_Fresh_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_OneRow_Last_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ClosePlain')]
    procedure Plain_OneRow_Last_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with the last row of the view, over one row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_OneRow_Outside_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_ThreeRows_Fresh_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_ThreeRows_First_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_ThreeRows_Last_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ClosePlain')]
    procedure Plain_ThreeRows_Last_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with the last row of the view, over three rows; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadPlain')]
    procedure Plain_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with OnOpenPage only with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadPlain')]
    procedure Plain_ThreeRows_Outside_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with OnOpenPage only with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.RunModal(Page::"DCV WS Plain", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadCtl')]
    procedure Ctl_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with control and action triggers with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Ctl", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRowTrig')]
    procedure RowTrig_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with row triggers with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS RowTrig", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadProps')]
    procedure Props_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with AutoSplitKey and SaveValues with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Props", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadOpenVars')]
    procedure OpenVars_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose OnOpenPage assigns the same global, filters and calls CurrPage.Update(false) with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS OpenVars", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadExt')]
    procedure Ext_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with a page extension with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS Ext", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CloseRecProc')]
    procedure RecProc_NoRow_Outside_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a row that the filters exclude, over no row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CloseRecProc')]
    procedure RecProc_OneRow_Last_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with the last row of the view, over one row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CloseRecProc')]
    procedure RecProc_ThreeRows_Last_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with the last row of the view, over three rows; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadRecProc')]
    procedure RecProc_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page whose expression is a procedure of the source table with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS RecProc", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_NoRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_NoRow_Fresh_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with a record variable with filters only, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_NoRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_NoRow_Outside_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with a row that the filters exclude, over no row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CloseAll')]
    procedure All_NoRow_Outside_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a row that the filters exclude, over no row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B0', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_OneRow_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_OneRow_Fresh_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with a record variable with filters only, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_OneRow_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_OneRow_Last_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with the last row of the view, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CloseAll')]
    procedure All_OneRow_Last_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with the last row of the view, over one row; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_OneRow_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_OneRow_Outside_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with a row that the filters exclude, over one row.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B1', 'Outside', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_ThreeRows_Fresh_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_ThreeRows_Fresh_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with a record variable with filters only, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Fresh', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_ThreeRows_First_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_ThreeRows_First_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with the first row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'First', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_ThreeRows_Last_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_ThreeRows_Last_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with the last row of the view, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('CloseAll')]
    procedure All_ThreeRows_Last_Run_Close()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with the last row of the view, over three rows; the handler only closes the page.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Last', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ReadAll')]
    procedure All_ThreeRows_Outside_Run()
    // CLAIM: how often the caption expression runs and on which row when Page.Run opens a page with all these facts together with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.Run(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('MReadAll')]
    procedure All_ThreeRows_Outside_RunModal()
    // CLAIM: how often the caption expression runs and on which row when Page.RunModal opens a page with all these facts together with a row that the filters exclude, over three rows.
    var
        Row: Record "DCV Row";
    begin
        Prepare('B3', 'Outside', Row);
        Page.RunModal(Page::"DCV WS All", Row);
        Facts(Row);
        Observer.Finish();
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
        P.Close();
        Log.Add('z');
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
        P.Close();
        Log.Add('z');
    end;

    [PageHandler]
    procedure CloseAll(var P: TestPage "DCV WS All")
    begin
        Log.Add('H');
        P.Close();
        Log.Add('z');
    end;
}
