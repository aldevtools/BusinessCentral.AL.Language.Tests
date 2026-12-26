// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showastree-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-expand-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); enum "VPF Kind" (LongOpenTreePageFacts.al); own tables 90678 to 90681, pages 90678 to 90687,
//   log codeunit 90678, test codeunit 90679. The pages with a counterpart in LongOpenTreePageFacts.al or LongOpenTreeVariable.al are copies of it
//   with one thing changed, over own tables, so that no reading depends on those files.
// local object: the page property, the data and the order of the calls are what the cells vary
// Area: what a long tree indented by a page variable reads at a filter after First, Next or Expand(true); a StyleExpr that is Boolean, or on a
//   control outside the repeater; GoToRecord of a hidden row; the same pages indented by a table field; an edit that is not yet saved at
//   Expand(true) on a tree over a table field.
//   The 103 rows are those of LongOpenTreePageFacts.al: key (enum, code, integer); rows 1 to 38 Alpha, 39 to 74 Beta, 75 to 103 Gamma; rows 73
//   and 74 have the code D2; row 74 is at level 1, and in the cells that expand row 1 also row 2. The linked tree has 61 rows of
//   LongOpenTreeVariable.al's kind: every fifth row at level 0, the four after it at level 1. The edited tree has rows G/1, G/2, H/1, H/2.
// A reading holds every step of one test, separated by |: r<rows of OnAfterGetRecord>, c<rows of OnAfterGetCurrRecord>, p<rows the part's
//   procedure got>, with consecutive rows as a..b; the current row; what the part shows. pMod and tMod are the page's and the table's modify
//   triggers with what they see: the name, the old name, Rec.Count() and Rec.GetFilters(). A difference raises the whole reading.
// Every expected value is a guess; the corpus CI run of this file is the measurement. The reason of each guess stands above its test.
// BC versions: 27, 28, 29

table 90678 "TEG Row"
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

table 90679 "TEG Info"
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

table 90680 "TEG Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Group Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Level; Integer) { DataClassification = SystemMetadata; }
        field(4; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
    }
}

table 90681 "TEG Edit"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Group Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Level; Integer) { DataClassification = SystemMetadata; }
        field(4; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
    }

    // What the trigger sees: the row, the row before, and how many rows Rec's own filters leave.
    trigger OnModify()
    var
        Log: Codeunit "TEG Log";
    begin
        Log.Note('tMod(' + Name + ' x=' + xRec.Name + ' count=' + Format(Rec.Count()) + ' filters=' + Rec.GetFilters() + ')');
    end;
}

page 90678 "TEG Info Part"
{
    PageType = CardPart;
    SourceTable = "TEG Info";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Title; Rec.Title) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "TEG Log";

    procedure SetRow(LineNo: Integer)
    begin
        Log.Add('p', LineNo);
        Rec.SetRange("No.", LineNo);
        CurrPage.Update(false);
    end;
}

page 90679 "TEG E2 Style"
{
    PageType = List;
    SourceTable = "TEG Row";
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
            part(Info; "TEG Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        StyleVar: Text;
        Log: Codeunit "TEG Log";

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

page 90680 "TEG E2 Boolean"
{
    PageType = List;
    SourceTable = "TEG Row";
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
                field(Name; Rec.Name) { ApplicationArea = All; Style = Strong; StyleExpr = IsStrong; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TEG Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        IsStrong: Boolean;
        Log: Codeunit "TEG Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        IsStrong := Rec.Level = 0;
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 90681 "TEG E2 Outside"
{
    PageType = List;
    SourceTable = "TEG Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Top; Rec.Name) { ApplicationArea = All; StyleExpr = StyleVar; }
            }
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
            part(Info; "TEG Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        StyleVar: Text;
        Log: Codeunit "TEG Log";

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

page 90682 "TEG Facts"
{
    PageType = List;
    SourceTable = "TEG Row";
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
                field(Price; Rec.Price) { ApplicationArea = All; AccessByPermission = tabledata "TEG Info" = R; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Unit; Rec.Unit) { ApplicationArea = All; }
                field(Place; Rec.Place) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TEG Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        IndentVar: Integer;
        StyleVar: Text;
        Log: Codeunit "TEG Log";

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

page 90683 "TEG E2 Field"
{
    PageType = List;
    SourceTable = "TEG Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Level;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; StyleExpr = StyleVar; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TEG Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        StyleVar: Text;
        Log: Codeunit "TEG Log";

    trigger OnAfterGetRecord()
    begin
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

page 90684 "TEG D1 Field"
{
    PageType = List;
    SourceTable = "TEG Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Level;
                TreeInitialState = CollapseAll;

                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field("Doc Code"; Rec."Doc Code") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TEG Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Log: Codeunit "TEG Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
        CurrPage.Info.Page.SetRow(Rec."Line No.");
    end;
}

page 90685 "TEG Item Part"
{
    PageType = CardPart;
    SourceTable = "TEG Item";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 90686 "TEG Linked Tree"
{
    PageType = List;
    SourceTable = "TEG Item";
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

                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Facts; "TEG Item Part")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "TEG Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add('r', Rec."Entry No.");
    end;
}

page 90687 "TEG Edit Tree"
{
    PageType = List;
    SourceTable = "TEG Edit";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Level;
                TreeInitialState = CollapseAll;

                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "TEG Log";

    trigger OnAfterGetRecord()
    begin
        // By name: the entry numbers repeat in the two groups.
        Log.Note('r' + Rec.Name);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Note('pMod(' + Rec.Name + ' count=' + Format(Rec.Count()) + ' filters=' + Rec.GetFilters() + ')');
        exit(true);
    end;
}

codeunit 90678 "TEG Log"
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

    // An entry of its own, written as it is given.
    procedure Note(Text: Text)
    begin
        Kinds.Add(Text);
        Ids.Add(0);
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
        Result += Kind;
        if First <> 0 then
            Result += Format(First, 0, 9);
        if Last <> First then
            Result += '..' + Format(Last, 0, 9);
    end;
}

codeunit 90679 "TEG Tree Review Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TEG Log";

    // Guess: a walk over rows already read reads nothing again, and the filter reads on as it does without the walk.
    [Test]
    procedure Style_FirstNext_ThenFilter()
    var
        P: TestPage "TEG E2 Style";
        Reading: Text;
    begin
        Initialize(103, false);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | first=' + Format(P.First()) + ' next=' + Format(P.Next());
        Reading += ' walk=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1 | first=Yes next=Yes walk=c2,p2 cur=2 part=N2 | enum=r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    // Guess: a level-1 row inside the first 20 rows changes nothing, as measured on the page of cell A.
    [Test]
    procedure Style_Filter_Row2Child()
    var
        P: TestPage "TEG E2 Style";
        Reading: Text;
    begin
        Initialize(103, true);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    // Guess: Expand(true) reads nothing, and the filter reads on as it does without it.
    [Test]
    procedure Style_Expand_ThenFilter()
    var
        P: TestPage "TEG E2 Style";
        Reading: Text;
    begin
        Initialize(103, true);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Expand(true);
        Reading += ' | expand=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1 | expand= cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    // Guess: a linked tree reads to the last row at each filter.
    [Test]
    procedure Linked_Filter()
    var
        P: TestPage "TEG Linked Tree";
        Reading: Text;
    begin
        InitializeItems(61);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Entry No.".Value() + ' part=' + P.Facts.Name.Value();
        P.Filter.SetFilter("Entry No.", '1..45');
        Reading += ' | filter=' + Log.Take() + ' cur=' + P."Entry No.".Value() + ' part=' + P.Facts.Name.Value();
        Check(Reading, 'open=r1..20,r1,r20..61 cur=1 part=N1 | filter=r1..20,r1,r20..45 cur=1 part=N1');
    end;

    // Guess: a linked tree reads to the last row at each filter, also after Expand(true).
    [Test]
    procedure Linked_Expand_ThenFilter()
    var
        P: TestPage "TEG Linked Tree";
        Reading: Text;
    begin
        InitializeItems(61);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Entry No.".Value() + ' part=' + P.Facts.Name.Value();
        P.Expand(true);
        Reading += ' | expand=' + Log.Take() + ' cur=' + P."Entry No.".Value() + ' part=' + P.Facts.Name.Value();
        P.Filter.SetFilter("Entry No.", '1..45');
        Reading += ' | filter=' + Log.Take() + ' cur=' + P."Entry No.".Value() + ' part=' + P.Facts.Name.Value();
        Check(Reading, 'open=r1..20,r1,r20..61 cur=1 part=N1 | expand= cur=1 part=N1 | filter=r1..20,r1,r20..45 cur=1 part=N1');
    end;

    // Guess: the property makes BC read on, whatever the type of the variable.
    [Test]
    procedure BooleanStyle()
    var
        P: TestPage "TEG E2 Boolean";
        Reading: Text;
    begin
        Initialize(103, false);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    // Guess: a control outside the repeater is not a column, so only the first rows are read.
    [Test]
    procedure StyleOutsideRepeater()
    var
        P: TestPage "TEG E2 Outside";
        Reading: Text;
    begin
        Initialize(103, false);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1 cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39 cur=39 part=N39');
    end;

    // Guess: a GoToRecord that finds no row reads nothing and leaves the parent and its part.
    [Test]
    procedure Facts_GoToHiddenRow()
    var
        P: TestPage "TEG Facts";
        Row: Record "TEG Row";
        Found: Boolean;
        Reading: Text;
    begin
        Initialize(103, false);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading += ' | code=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        GoToRow(Row, 73);
        Found := P.GoToRecord(Row);
        Reading += ' | parent=' + Format(Found) + ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        GoToRow(Row, 74);
        Found := P.GoToRecord(Row);
        Reading += ' | hidden=' + Format(Found) + ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Expand(true);
        Reading += ' | expand=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        GoToRow(Row, 74);
        Found := P.GoToRecord(Row);
        Reading += ' | child=' + Format(Found) + ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39 | code=r73..74,r73,r73,c73,p73 cur=73 part=N73 | parent=Yes  cur=73 part=N73 | hidden=No  cur=73 part=N73 | expand= cur=73 part=N73 | child=Yes r74,r74,c74,p74 cur=74 part=N74');
    end;

    // Guess: the same page as E2 but for the indentation source, so it reads on too.
    [Test]
    procedure FieldStyle_103Rows()
    var
        P: TestPage "TEG E2 Field";
        Reading: Text;
    begin
        Initialize(103, false);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | expanded=' + Format(P.IsExpanded());
        Reading += ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..103 cur=1 part=N1 | expanded=No  cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39,r58..74 cur=39 part=N39');
    end;

    // Guess: the same page as E2 but for the indentation source, so it reads on too.
    [Test]
    procedure FieldStyle_45Rows_ExpandCalls()
    var
        P: TestPage "TEG E2 Field";
        Reading: Text;
    begin
        Initialize(45, true);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | expanded=' + Format(P.IsExpanded());
        Reading += ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Expand(false);
        Reading += ' | collapse=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | previous=' + Format(P.Previous());
        Reading += ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1,r20..45 cur=1 part=N1 | expanded=No  cur=1 part=N1 | collapse= cur=1 part=N1 | previous=No  cur=1 part=N1');
    end;

    // Guess: without a StyleExpr only the first rows are read, as with a variable.
    [Test]
    procedure FieldPlain_103Rows()
    var
        P: TestPage "TEG D1 Field";
        Reading: Text;
    begin
        Initialize(103, false);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | expanded=' + Format(P.IsExpanded());
        Reading += ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' | enum=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1 cur=1 part=N1 | expanded=No  cur=1 part=N1 | enum=r39..58,r39,r39,c39,p39 cur=39 part=N39');
    end;

    // Guess: without a StyleExpr only the first rows are read, as with a variable.
    [Test]
    procedure FieldPlain_45Rows_ExpandCalls()
    var
        P: TestPage "TEG D1 Field";
        Reading: Text;
    begin
        Initialize(45, true);
        P.OpenView();
        Reading += 'open=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | expanded=' + Format(P.IsExpanded());
        Reading += ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        P.Expand(false);
        Reading += ' | collapse=' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Reading += ' | previous=' + Format(P.Previous());
        Reading += ' ' + Log.Take() + ' cur=' + P."Line No.".Value() + ' part=' + P.Info.Title.Value();
        Check(Reading, 'open=r1..20,r1,r1,c1,p1 cur=1 part=N1 | expanded=No  cur=1 part=N1 | collapse= cur=1 part=N1 | previous=No  cur=1 part=N1');
    end;

    // Guess: Expand(true) does not save, and Next saves the row with the whole table in sight of the triggers.
    [Test]
    procedure Edit_Expand_Next()
    var
        P: TestPage "TEG Edit Tree";
        Moved: Boolean;
        Reading: Text;
    begin
        InitializeEdit();
        P.OpenEdit();
        P.First();
        Reading := 'open=' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | edit=' + Outcome(TrySetName(P, 'z'));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | expand=' + Outcome(TryExpand(P));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | next=' + Outcome(TryNext(P, Moved)) + '/' + Format(Moved);
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | close=' + Outcome(TryClose(P));
        Reading += ' ' + Log.Take() + ' | rows=' + Rows();
        Check(Reading, 'open=rG1,rG2,rH1,rH2,rG1 cur=G1 | edit=ok  cur=z | expand=ok  cur=z | next=ok/Yes pMod(z count=4 filters=),tMod(z x=G1 count=4 filters=) cur=G2 | close=ok  | rows=G/1:z,G/2:G2,H/1:H1,H/2:H2');
    end;

    // Guess: the order of Expand(true) and the edit changes nothing.
    [Test]
    procedure Expand_Edit_Next()
    var
        P: TestPage "TEG Edit Tree";
        Moved: Boolean;
        Reading: Text;
    begin
        InitializeEdit();
        P.OpenEdit();
        P.First();
        Reading := 'open=' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | expand=' + Outcome(TryExpand(P));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | edit=' + Outcome(TrySetName(P, 'z'));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | next=' + Outcome(TryNext(P, Moved)) + '/' + Format(Moved);
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | close=' + Outcome(TryClose(P));
        Reading += ' ' + Log.Take() + ' | rows=' + Rows();
        Check(Reading, 'open=rG1,rG2,rH1,rH2,rG1 cur=G1 | expand=ok  cur=G1 | edit=ok  cur=z | next=ok/Yes pMod(z count=4 filters=),tMod(z x=G1 count=4 filters=) cur=G2 | close=ok  | rows=G/1:z,G/2:G2,H/1:H1,H/2:H2');
    end;

    // Guess: Close saves the edit.
    [Test]
    procedure Edit_Expand_Close()
    var
        P: TestPage "TEG Edit Tree";
        Moved: Boolean;
        Reading: Text;
    begin
        InitializeEdit();
        P.OpenEdit();
        P.First();
        Reading := 'open=' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | edit=' + Outcome(TrySetName(P, 'z'));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | expand=' + Outcome(TryExpand(P));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | close=' + Outcome(TryClose(P));
        Reading += ' ' + Log.Take() + ' | rows=' + Rows();
        Check(Reading, 'open=rG1,rG2,rH1,rH2,rG1 cur=G1 | edit=ok  cur=z | expand=ok  cur=z | close=ok pMod(z count=4 filters=),tMod(z x=G1 count=4 filters=) | rows=G/1:z,G/2:G2,H/1:H1,H/2:H2');
    end;

    // Guess: without Expand(true) Next leaves the collapsed parent for the next one, and saves.
    [Test]
    procedure Edit_Next()
    var
        P: TestPage "TEG Edit Tree";
        Moved: Boolean;
        Reading: Text;
    begin
        InitializeEdit();
        P.OpenEdit();
        P.First();
        Reading := 'open=' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | edit=' + Outcome(TrySetName(P, 'z'));
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | next=' + Outcome(TryNext(P, Moved)) + '/' + Format(Moved);
        Reading += ' ' + Log.Take() + ' cur=' + P.Name.Value();
        Reading += ' | close=' + Outcome(TryClose(P));
        Reading += ' ' + Log.Take() + ' | rows=' + Rows();
        Check(Reading, 'open=rG1,rG2,rH1,rH2,rG1 cur=G1 | edit=ok  cur=z | next=ok/Yes pMod(z count=4 filters=),tMod(z x=G1 count=4 filters=) cur=H1 | close=ok  | rows=G/1:z,G/2:G2,H/1:H1,H/2:H2');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('reading', Actual);
        Observer.Expect('reading', Expected);
        // Verify() shows only a part of a long value, so a difference raises the whole reading.
        if Actual <> Expected then
            Error('reading=[%1]', Actual);
        Observer.Verify();
    end;

    local procedure Initialize(Count: Integer; AlsoRow2: Boolean)
    var
        Row: Record "TEG Row";
        Info: Record "TEG Info";
        i: Integer;
    begin
        // A test that fails before Verify() leaves its observations behind.
        Observer.Discard();
        Row.DeleteAll();
        Info.DeleteAll();
        for i := 1 to Count do begin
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

    local procedure GoToRow(var Row: Record "TEG Row"; LineNo: Integer)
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

    local procedure InitializeItems(Count: Integer)
    var
        Item: Record "TEG Item";
        i: Integer;
    begin
        Observer.Discard();
        Item.DeleteAll();
        for i := 1 to Count do begin
            Item.Init();
            Item."Group Code" := 'G';
            Item."Entry No." := i;
            if i mod 5 = 1 then
                Item.Level := 0
            else
                Item.Level := 1;
            Item.Name := 'N' + Format(i, 0, 9);
            Item.Insert();
        end;
        Log.Take();
    end;

    local procedure InitializeEdit()
    begin
        Observer.Discard();
        DeleteEdit();
        AddEdit('G', 1, 0, 'G1');
        AddEdit('G', 2, 1, 'G2');
        AddEdit('H', 1, 0, 'H1');
        AddEdit('H', 2, 1, 'H2');
        Log.Take();
    end;

    local procedure DeleteEdit()
    var
        Edit: Record "TEG Edit";
    begin
        Edit.DeleteAll();
    end;

    local procedure AddEdit(GroupCode: Code[10]; Entry: Integer; Level: Integer; Name: Text[30])
    var
        Edit: Record "TEG Edit";
    begin
        Edit."Group Code" := GroupCode;
        Edit."Entry No." := Entry;
        Edit.Level := Level;
        Edit.Name := Name;
        Edit.Insert();
    end;

    local procedure Rows() Result: Text
    var
        Edit: Record "TEG Edit";
    begin
        if Edit.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Edit."Group Code" + '/' + Format(Edit."Entry No.") + ':' + Edit.Name;
            until Edit.Next() = 0;
    end;

    local procedure Outcome(Ok: Boolean): Text
    var
        Code: Text;
    begin
        if Ok then
            exit('ok');
        Code := GetLastErrorCode();
        ClearLastError();
        exit(Code);
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "TEG Edit Tree"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryExpand(var P: TestPage "TEG Edit Tree")
    begin
        P.Expand(true);
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "TEG Edit Tree"; var Moved: Boolean)
    begin
        Moved := P.Next();
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "TEG Edit Tree")
    begin
        P.Close();
    end;
}
