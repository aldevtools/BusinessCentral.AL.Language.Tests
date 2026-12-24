// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showastree-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-expand-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); own enum 59415, tables 59415 and 59416, pages 59415, 59417 to 59420 and 59425 to 59428, log codeunit 59421,
//   test codeunit 59422
// local object: the page properties and triggers of the tree list, its part and the data are what the cells vary
// Area: a long tree indented by a page variable (LongOpenTreeVariable.al) on a page with more of what real list pages have. A table with a three-field
//   key (enum, code, integer), 103 rows numbered 1 to 103 in key order. Every row is at level 0 except row 74. Filtering the enum leaves rows 39
//   to 74 (the only level-1 row last), then filtering the code leaves rows 73 and 74.
//   Steps: OpenView, the two filters, GoToRecord of row 73, Expand(true), GoToRecord of row 74, GoToRecord of row 73, Close.
//   Cell A: sorting(primary key) in SourceTableView, Editable/InsertAllowed/ModifyAllowed/DeleteAllowed false, ten columns with a StyleExpr
//   variable and AccessByPermission, OnAfterGetCurrRecord calling a procedure of a part without SubPageLink (SetRange, CurrPage.Update(false)).
//   Cell B: cell A with row 2 at level 1 as well, inside the first 20 rows.
//   Cell C: the data of A on a plain tree page with a part linked by SubPageLink, as LongOpenTreeVariable.al has it.
//   Cell D1: the plain page plus only OnAfterGetCurrRecord and the unlinked part. Cell D2: the plain page plus only the four ...Allowed
//   properties and the SourceTableView.
//   Cells E1 to E4, open and enum filter only: D1 plus one more fact of A each. E1: the four ...Allowed properties and the SourceTableView
//   (D1 and D2 together). E2: StyleExpr on Name. E3: AccessByPermission on Name. E4: the six more columns, plain.
// A reading is the log of one step, in order: r<ids of OnAfterGetRecord>, c<ids of OnAfterGetCurrRecord>, p<ids the part's procedure got>,
//   with runs of consecutive ids as a..b; then the current row and the row the part shows. One test per step, each running the steps before it.
// Measured by corpus CI, the same on BC 27.5, 28.5 and 29.0: the readings of A, B, C, D1, D2 and the walk, those that differed from the guess as of commit f42f12c85.
//   One exception: of CellA2_Walk_RowReads the run printed only the first 290 characters, so the test asserts that prefix; the rest of the
//   reading is not measured. The other three readings of the walk are whole.
// Guesses, the next CI run decides (marked "// guess"):
//   - E1 to E4: each reads as D1 does.
//   - CellA2_Walk_RowReads_From291 and _From581: the rest of that reading, continued in the pattern of the measured part (each step reads the
//     row it leaves and the next; rows 73 to 75 in one run, as row 74 is a hidden child).
// What differs between the cells at the open:
//   - C and D2 (no OnAfterGetCurrRecord): r1..20,r1.
//   - D1 (OnAfterGetCurrRecord and the unlinked part): r1..20,r1,r1,c1,p1.
//   - A and B: as D1, then r20..103. Only they read on after the first 20 rows, at the open and (r58..74) after the enum filter.
//   A level-1 row inside the first 20 rows (B) changes nothing on this page.
// Not separated: D1 and D2 each alone do not read on, and A has all of this that both lack: StyleExpr on a column, AccessByPermission on a
//   column, six more columns, and the combination of D1 and D2 on one page. E1 to E4 ask which of these makes BC read on.
// BC versions: 27, 28, 29

enum 59415 "VPF Kind"
{
    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
}

table 59415 "VPF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Enum "VPF Kind") { DataClassification = SystemMetadata; }
        field(2; "Doc Code"; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Level; Integer) { DataClassification = SystemMetadata; }
        field(5; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(6; Qty; Decimal) { DataClassification = SystemMetadata; }
        field(7; Price; Decimal) { DataClassification = SystemMetadata; }
        field(8; Amount; Decimal) { DataClassification = SystemMetadata; }
        field(9; Note; Text[30]) { DataClassification = SystemMetadata; }
        field(10; Unit; Code[10]) { DataClassification = SystemMetadata; }
        field(11; Place; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Kind, "Doc Code", "Line No.") { Clustered = true; }
    }
}

table 59416 "VPF Info"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Title; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 59415 "VPF Info Part"
{
    PageType = CardPart;
    SourceTable = "VPF Info";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Title; Rec.Title) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "VPF Log";

    procedure SetRow(LineNo: Integer)
    begin
        Log.Add('p', LineNo);
        Rec.SetRange("No.", LineNo);
        CurrPage.Update(false);
    end;
}

page 59417 "VPF Tree Page Facts"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Kind, "Doc Code", "Line No.");
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; StyleExpr = StyleVar; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Price; Rec.Price) { ApplicationArea = All; AccessByPermission = tabledata "VPF Info" = R; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Unit; Rec.Unit) { ApplicationArea = All; }
                field(Place; Rec.Place) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        StyleVar: Text;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        if Rec.Level = 0 then
            StyleVar := 'Strong'
        else
            StyleVar := 'Standard';
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 59418 "VPF Tree Plain"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("Line No.");
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Line No.");
    end;
}

page 59419 "VPF Tree Current Row"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 59420 "VPF Tree Read Only"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Kind, "Doc Code", "Line No.");
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("Line No.");
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Line No.");
    end;
}

page 59425 "VPF Tree E1 Read Only"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Kind, "Doc Code", "Line No.");
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 59426 "VPF Tree E2 Style"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; StyleExpr = StyleVar; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        StyleVar: Text;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        if Rec.Level = 0 then
            StyleVar := 'Strong'
        else
            StyleVar := 'Standard';
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 59427 "VPF Tree E3 Access"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; AccessByPermission = tabledata "VPF Info" = R; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 59428 "VPF Tree E4 Columns"
{
    PageType = List;
    SourceTable = "VPF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = IndentVar;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Price; Rec.Price) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Unit; Rec.Unit) { ApplicationArea = All; }
                field(Place; Rec.Place) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VPF Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VPF Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

codeunit 59421 "VPF Log"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Ids: List of [Integer];

    procedure Add(Kind: Text; Id: Integer)
    begin
        Kinds.Add(Kind);
        Ids.Add(Id);
    end;

    // The entries in order, runs of one kind with consecutive ids as <kind>a..b. Clears the log.
    procedure Take() Result: Text
    begin
        Result := Runs('');
        Clear(Kinds);
        Clear(Ids);
    end;

    // The same for one kind only, the log stays.
    procedure Only(Kind: Text): Text
    begin
        exit(Runs(Kind));
    end;

    local procedure Runs(Wanted: Text) Result: Text
    var
        Index: Integer;
        Kind: Text;
        First: Integer;
        Last: Integer;
    begin
        for Index := 1 to Ids.Count() do
            if (Wanted = '') or (Kinds.Get(Index) = Wanted) then
                if (Kinds.Get(Index) = Kind) and (Ids.Get(Index) = Last + 1) then
                    Last := Ids.Get(Index)
                else begin
                    Append(Result, Kind, First, Last);
                    Kind := Kinds.Get(Index);
                    First := Ids.Get(Index);
                    Last := First;
                end;
        Append(Result, Kind, First, Last);
    end;

    local procedure Append(var Result: Text; Kind: Text; First: Integer; Last: Integer)
    begin
        if Kind = '' then
            exit;
        if Result <> '' then
            Result += ',';
        Result += Kind + Format(First, 0, 9);
        if Last <> First then
            Result += '..' + Format(Last, 0, 9);
    end;
}

codeunit 59422 "VPF Tree Page Facts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "VPF Log";

    [Test]
    procedure CellA_1_Open()
    begin
        Check(RunA(1), 'r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1');
    end;

    [Test]
    procedure CellA_2_FilterEnum()
    begin
        Check(RunA(2), 'r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    [Test]
    procedure CellA_3_FilterCode()
    begin
        Check(RunA(3), 'r73..74,r73,r73,c73,p73 cur=73 part=N73');
    end;

    [Test]
    procedure CellA_4_Parent()
    begin
        Check(RunA(4), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellA_5_Expand()
    begin
        Check(RunA(5), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellA_6_Child()
    begin
        Check(RunA(6), 'r74,r74,c74,p74 cur=74 part=N74');
    end;

    [Test]
    procedure CellA_7_ParentAgain()
    begin
        Check(RunA(7), 'r73,r73,c73,p73 cur=73 part=N73');
    end;

    [Test]
    procedure CellA_8_Close()
    begin
        Check(RunA(8), '');
    end;

    [Test]
    procedure CellB_1_Open()
    begin
        Check(RunB(1), 'r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1');
    end;

    [Test]
    procedure CellB_2_FilterEnum()
    begin
        Check(RunB(2), 'r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    [Test]
    procedure CellB_3_FilterCode()
    begin
        Check(RunB(3), 'r73..74,r73,r73,c73,p73 cur=73 part=N73');
    end;

    [Test]
    procedure CellB_4_Parent()
    begin
        Check(RunB(4), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellB_5_Expand()
    begin
        Check(RunB(5), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellB_6_Child()
    begin
        Check(RunB(6), 'r74,r74,c74,p74 cur=74 part=N74');
    end;

    [Test]
    procedure CellB_7_ParentAgain()
    begin
        Check(RunB(7), 'r73,r73,c73,p73 cur=73 part=N73');
    end;

    [Test]
    procedure CellB_8_Close()
    begin
        Check(RunB(8), '');
    end;

    [Test]
    procedure CellC_1_Open()
    begin
        Check(RunC(1), 'r1..20,r1 cur=1 part=N1');
    end;

    [Test]
    procedure CellC_2_FilterEnum()
    begin
        Check(RunC(2), 'r39..58 cur=39 part=N39');
    end;

    [Test]
    procedure CellC_3_FilterCode()
    begin
        Check(RunC(3), 'r73..74 cur=73 part=N73');
    end;

    [Test]
    procedure CellC_4_Parent()
    begin
        Check(RunC(4), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellC_5_Expand()
    begin
        Check(RunC(5), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellC_6_Child()
    begin
        Check(RunC(6), ' cur=74 part=N74');
    end;

    [Test]
    procedure CellC_7_ParentAgain()
    begin
        Check(RunC(7), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellC_8_Close()
    begin
        Check(RunC(8), 'r73');
    end;

    [Test]
    procedure CellD1_1_Open()
    begin
        Check(RunD1(1), 'r1..20,r1,r1,c1,p1 cur=1 part=N1');
    end;

    [Test]
    procedure CellD1_2_FilterEnum()
    begin
        Check(RunD1(2), 'r39..58,r39,r39,c39,p39 cur=39 part=N39');
    end;

    [Test]
    procedure CellD1_3_FilterCode()
    begin
        Check(RunD1(3), 'r73..74,r73,r73,c73,p73 cur=73 part=N73');
    end;

    [Test]
    procedure CellD1_4_Parent()
    begin
        Check(RunD1(4), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellD1_5_Expand()
    begin
        Check(RunD1(5), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellD1_6_Child()
    begin
        Check(RunD1(6), 'r74,r74,c74,p74 cur=74 part=N74');
    end;

    [Test]
    procedure CellD1_7_ParentAgain()
    begin
        Check(RunD1(7), 'r73,r73,c73,p73 cur=73 part=N73');
    end;

    [Test]
    procedure CellD1_8_Close()
    begin
        Check(RunD1(8), '');
    end;

    [Test]
    procedure CellD2_1_Open()
    begin
        Check(RunD2(1), 'r1..20,r1 cur=1 part=N1');
    end;

    [Test]
    procedure CellD2_2_FilterEnum()
    begin
        Check(RunD2(2), 'r39..58 cur=39 part=N39');
    end;

    [Test]
    procedure CellD2_3_FilterCode()
    begin
        Check(RunD2(3), 'r73..74 cur=73 part=N73');
    end;

    [Test]
    procedure CellD2_4_Parent()
    begin
        Check(RunD2(4), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellD2_5_Expand()
    begin
        Check(RunD2(5), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellD2_6_Child()
    begin
        Check(RunD2(6), ' cur=74 part=N74');
    end;

    [Test]
    procedure CellD2_7_ParentAgain()
    begin
        Check(RunD2(7), ' cur=73 part=N73');
    end;

    [Test]
    procedure CellD2_8_Close()
    begin
        Check(RunD2(8), 'r73');
    end;

    local procedure RunA(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree Page Facts";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunB(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree Page Facts";
    begin
        Initialize(true);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunC(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree Plain";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunD1(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree Current Row";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunD2(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree Read Only";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunE1(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree E1 Read Only";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunE2(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree E2 Style";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunE3(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree E3 Access";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    local procedure RunE4(Last: Integer) Reading: Text
    var
        Row: Record "VPF Row";
        P: TestPage "VPF Tree E4 Columns";
    begin
        Initialize(false);
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    [Test]
    procedure CellA2_Walk_Shown()
    var
        Shown: Text;
    begin
        Shown := WalkA();
        Check(Shown, '1..73,75..103');
    end;

    [Test]
    procedure CellA2_Walk_RowReads()
    var
        Shown: Text;
    begin
        Shown := WalkA();
        Check(CopyStr(Log.Only('r'), 1, 290), 'r2,r2..3,r3..4,r4..5,r5..6,r6..7,r7..8,r8..9,r9..10,r10..11,r11..12,r12..13,r13..14,r14..15,r15..16,r16..17,r17..18,r18..19,r19..20,r20..21,r21..22,r22..23,r23..24,r24..25,r25..26,r26..27,r27..28,r28..29,r29..30,r30..31,r31..32,r32..33,r33..34,r34..35,r35..36,r36..37,r37..38,r38..39,r39..4');
    end;

    [Test]
    procedure CellA2_Walk_CurrentRowReads()
    var
        Shown: Text;
    begin
        Shown := WalkA();
        Check(Log.Only('c'), 'c2..73,c75..103');
    end;

    [Test]
    procedure CellA2_Walk_PartCalls()
    var
        Shown: Text;
    begin
        Shown := WalkA();
        Check(Log.Only('p'), 'p2..73,p75..103');
    end;

    [Test]
    procedure CellE1_1_Open()
    begin
        Check(RunE1(1), 'r1..20,r1,r1,c1,p1 cur=1 part=N1'); // guess
    end;

    [Test]
    procedure CellE1_2_FilterEnum()
    begin
        Check(RunE1(2), 'r39..58,r39,r39,c39,p39 cur=39 part=N39'); // guess
    end;

    [Test]
    procedure CellE2_1_Open()
    begin
        Check(RunE2(1), 'r1..20,r1,r1,c1,p1 cur=1 part=N1'); // guess
    end;

    [Test]
    procedure CellE2_2_FilterEnum()
    begin
        Check(RunE2(2), 'r39..58,r39,r39,c39,p39 cur=39 part=N39'); // guess
    end;

    [Test]
    procedure CellE3_1_Open()
    begin
        Check(RunE3(1), 'r1..20,r1,r1,c1,p1 cur=1 part=N1'); // guess
    end;

    [Test]
    procedure CellE3_2_FilterEnum()
    begin
        Check(RunE3(2), 'r39..58,r39,r39,c39,p39 cur=39 part=N39'); // guess
    end;

    [Test]
    procedure CellE4_1_Open()
    begin
        Check(RunE4(1), 'r1..20,r1,r1,c1,p1 cur=1 part=N1'); // guess
    end;

    [Test]
    procedure CellE4_2_FilterEnum()
    begin
        Check(RunE4(2), 'r39..58,r39,r39,c39,p39 cur=39 part=N39'); // guess
    end;

    [Test]
    procedure CellA2_Walk_RowReads_From291()
    var
        Shown: Text;
    begin
        Shown := WalkA();
        Check(CopyStr(Log.Only('r'), 291, 290), '0,r40..41,r41..42,r42..43,r43..44,r44..45,r45..46,r46..47,r47..48,r48..49,r49..50,r50..51,r51..52,r52..53,r53..54,r54..55,r55..56,r56..57,r57..58,r58..59,r59..60,r60..61,r61..62,r62..63,r63..64,r64..65,r65..66,r66..67,r67..68,r68..69,r69..70,r70..71,r71..72,r72..73,r73..75,r75..76,r76..77,'); // guess
    end;

    [Test]
    procedure CellA2_Walk_RowReads_From581()
    var
        Shown: Text;
    begin
        Shown := WalkA();
        Check(CopyStr(Log.Only('r'), 581), 'r77..78,r78..79,r79..80,r80..81,r81..82,r82..83,r83..84,r84..85,r85..86,r86..87,r87..88,r88..89,r89..90,r90..91,r91..92,r92..93,r93..94,r94..95,r95..96,r96..97,r97..98,r98..99,r99..100,r100..101,r101..102,r102..103'); // guess
    end;

    // Open the page of cell A, forget what the open read, then First and Next to the end. Returns the rows the walk stands on, as runs.
    local procedure WalkA(): Text
    var
        P: TestPage "VPF Tree Page Facts";
        Stood: List of [Integer];
        Id: Integer;
        First: Integer;
        Last: Integer;
        Result: Text;
    begin
        Initialize(false);
        P.OpenView();
        Log.Take();
        if P.First() then
            repeat
                Stood.Add(P."Line No.".AsInteger());
            until not P.Next();
        foreach Id in Stood do begin
            if (First <> 0) and (Id <> Last + 1) then begin
                Result += RunText(First, Last) + ',';
                First := 0;
            end;
            if First = 0 then
                First := Id;
            Last := Id;
        end;
        if First <> 0 then
            Result += RunText(First, Last);
        exit(Result);
    end;

    local procedure RunText(First: Integer; Last: Integer): Text
    begin
        if First = Last then
            exit(Format(First, 0, 9));
        exit(Format(First, 0, 9) + '..' + Format(Last, 0, 9));
    end;

    local procedure Initialize(AlsoRow2: Boolean)
    var
        Row: Record "VPF Row";
        Info: Record "VPF Info";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Info.DeleteAll();
        for i := 1 to 103 do begin
            GoToRow(Row, i);
            Row.Level := 0;
            if (i = 74) or (AlsoRow2 and (i = 2)) then
                Row.Level := 1;
            Row.Name := 'N' + Format(i, 0, 9);
            Row.Insert();
            Info."No." := i;
            Info.Title := Row.Name;
            Info.Insert();
        end;
        Log.Take();
    end;

    // The key of the row numbered LineNo: rows 1 to 38 are Alpha, 39 to 74 Beta, 75 to 103 Gamma; rows 73 and 74 have the code D2.
    local procedure GoToRow(var Row: Record "VPF Row"; LineNo: Integer)
    begin
        Row.Init();
        case true of
            LineNo <= 38:
                Row.Kind := Row.Kind::Alpha;
            LineNo <= 74:
                Row.Kind := Row.Kind::Beta;
            else
                Row.Kind := Row.Kind::Gamma;
        end;
        if LineNo in [73, 74] then
            Row."Doc Code" := 'D2'
        else
            Row."Doc Code" := 'D1';
        Row."Line No." := LineNo;
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('reading', Actual);
        Observer.Expect('reading', Expected);
        Observer.Verify();
    end;
}
