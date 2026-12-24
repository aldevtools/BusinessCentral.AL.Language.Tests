// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showastree-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-expand-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); own table 59410, log codeunit 59411, pages 59412 and 59413, test codeunit 59414
// local object: the row count against the client's window of rows, the tree repeater indented by a page variable, the row trigger and
//   the part are what is under test
// Area: a List with ShowAsTree = true, TreeInitialState = CollapseAll and IndentationColumn = a page variable that OnAfterGetRecord
//   sets, over 49, 50, 51, 53, 60, 61 and 200 rows, with a CardPart linked by SubPageLink. Steps: OpenView, Filter.SetFilter on each of the two
//   key fields, GoToRecord of the last parent that has a child, GoToRecord of its first child while the parent is collapsed,
//   GoToRecord of the parent, Expand(true), GoToRecord of the child, GoToRecord of the parent. One further test opens 70 rows in two
//   groups and filters to each group.
// Rows: entry 1, 6, 11, ... at indentation 0, the four after each at indentation 1. A reads value is the "Entry No." of every
//   OnAfterGetRecord of one step as runs, with the number of reads in front ("62: 1..20,1,20..60"). A rows value is, per step,
//   <result of GoToRecord>/<current "Entry No.">/<Name shown by the part>.
// Leans on pinned tests: GoToRecord of a row under a collapsed parent answers false without an error (LTY28CollapsedTreeTests.Codeunit.al,
//   Indent field; LTY72TreeDefaultState.Codeunit.al, page variable, 6 rows), and Expand(true) keeps the row
//   (LTY72TreeDefaultState.Codeunit.al).
// Measured by the corpus CI on BC 27.5, 28.5 and 29.0, the same values on all three:
//   - over a view of 49, 50, 51, 60 or 200 rows, OpenView and each SetFilter (which keeps every row) read the rows 1..20, row 1 again, then 20 to the last one;
//   - over 70 rows in two groups OpenView reads 1..20, 1, 20..60, 1001..1010; a filter to the group of 10 rows then reads those 10 once,
//     and a filter to the group of 60 reads 1..20, 1, 20..60;
//   - GoToRecord (of a row the tree shows, of a row under a collapsed parent, of a child after Expand) and Expand(true) read no row;
//   - a GoToRecord that answers false leaves the page on the parent it stood on. On 51 and on 53 rows the part then shows row 51, which is the
//     next row the tree shows after that parent and also the last one (rows 52 and 53 are hidden children). On 49, 50, 60 and 200 rows the
//     tree shows no row after that parent, and the part shows the parent. These readings do not tell "the next shown row" from "the last one".
// Not measured, a guess the next CI run decides: Rows61_Rows. The tree shows rows 51, 56 and 61 after parent 46; the part is read as showing
//   the last of them, 61.
// BC versions: 27, 28, 29

table 59410 "VTL Row"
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

codeunit 59411 "VTL Log"
{
    SingleInstance = true;

    var
        Ids: List of [Integer];

    procedure Add(Id: Integer)
    begin
        Ids.Add(Id);
    end;

    // The reads as runs of consecutive ids, with the number of reads in front.
    procedure Take() Result: Text
    var
        Id: Integer;
        First: Integer;
        Previous: Integer;
        Index: Integer;
    begin
        Result := Format(Ids.Count()) + ': ';
        for Index := 1 to Ids.Count() do begin
            Id := Ids.Get(Index);
            if Index = 1 then
                First := Id
            else
                if Id <> Previous + 1 then begin
                    Result += RunText(First, Previous) + ',';
                    First := Id;
                end;
            Previous := Id;
        end;
        if Ids.Count() > 0 then
            Result += RunText(First, Previous);
        Clear(Ids);
    end;

    local procedure RunText(First: Integer; Last: Integer): Text
    begin
        if First = Last then
            exit(Format(First, 0, 9));
        exit(Format(First, 0, 9) + '..' + Format(Last, 0, 9));
    end;
}

page 59412 "VTL Facts"
{
    PageType = CardPart;
    SourceTable = "VTL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 59413 "VTL Tree"
{
    PageType = List;
    SourceTable = "VTL Row";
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
            part(Facts; "VTL Facts")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    var
        IndentVar: Integer;
        Log: Codeunit "VTL Log";

    trigger OnAfterGetRecord()
    begin
        IndentVar := Rec.Level;
        Log.Add(Rec."Entry No.");
    end;
}

codeunit 59414 "VTL Tree Variable Long"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "VTL Log";
        OpenReads: Text;
        StepReads: Text;
        Shown: Text;

    local procedure Initialize()
    var
        Row: Record "VTL Row";
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        OpenReads := '';
        StepReads := '';
        Shown := '';
    end;

    local procedure Seed(GroupCode: Code[10]; FirstEntry: Integer; Count: Integer)
    var
        Row: Record "VTL Row";
        i: Integer;
    begin
        for i := 1 to Count do begin
            Row.Init();
            Row."Group Code" := GroupCode;
            Row."Entry No." := FirstEntry + i - 1;
            if i mod 5 = 1 then
                Row.Level := 0
            else
                Row.Level := 1;
            Row.Name := 'N' + Format(Row."Entry No.", 0, 9);
            Row.Insert();
        end;
    end;

    local procedure Step(var P: TestPage "VTL Tree"; Name: Text; GroupCode: Code[10]; Entry: Integer)
    var
        Row: Record "VTL Row";
        Found: Boolean;
    begin
        Row.Get(GroupCode, Entry);
        Found := P.GoToRecord(Row);
        Shown += Name + '=' + Format(Found) + '/' + P."Entry No.".Value() + '/' + P.Facts.Name.Value() + ' ';
        StepReads += Name + '[' + Log.Take() + ']';
    end;

    // Parent and child, with the child asked for before and after the parent is expanded.
    local procedure Walk(var P: TestPage "VTL Tree"; GroupCode: Code[10]; Parent: Integer)
    begin
        Step(P, 'parent', GroupCode, Parent);
        Step(P, 'hidden', GroupCode, Parent + 1);
        Step(P, 'again', GroupCode, Parent);
        P.Expand(true);
        StepReads += 'expand[' + Log.Take() + ']';
        Step(P, 'child', GroupCode, Parent + 1);
        Step(P, 'back', GroupCode, Parent);
    end;

    local procedure Run(Count: Integer; Parent: Integer)
    var
        P: TestPage "VTL Tree";
    begin
        Initialize();
        Seed('G', 1, Count);
        P.OpenView();
        OpenReads := 'open[' + Log.Take() + ']';
        Shown := 'open=' + P."Entry No.".Value() + ' ';
        P.Filter.SetFilter("Group Code", 'G');
        OpenReads += 'group[' + Log.Take() + ']';
        P.Filter.SetFilter("Entry No.", '1..' + Format(Count, 0, 9));
        OpenReads += 'entry[' + Log.Take() + ']';
        Shown += 'filtered=' + P."Entry No.".Value() + ' ';
        Walk(P, 'G', Parent);
        P.Close();
    end;

    local procedure Check(Name: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
        Observer.Verify();
    end;

    [Test]
    procedure Rows49_Rows()
    begin
        Run(49, 46);
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/46/N46 hidden=No/46/N46 again=Yes/46/N46 child=Yes/47/N47 back=Yes/46/N46 ');
    end;

    [Test]
    procedure Rows49_OpenAndFilterReads()
    begin
        Run(49, 46);
        Check('reads', OpenReads, 'open[51: 1..20,1,20..49]group[51: 1..20,1,20..49]entry[51: 1..20,1,20..49]');
    end;

    [Test]
    procedure Rows49_GoToAndExpandReads()
    begin
        Run(49, 46);
        Check('reads', StepReads, 'parent[0: ]hidden[0: ]again[0: ]expand[0: ]child[0: ]back[0: ]');
    end;

    [Test]
    procedure Rows50_Rows()
    begin
        Run(50, 46);
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/46/N46 hidden=No/46/N46 again=Yes/46/N46 child=Yes/47/N47 back=Yes/46/N46 ');
    end;

    [Test]
    procedure Rows50_OpenAndFilterReads()
    begin
        Run(50, 46);
        Check('reads', OpenReads, 'open[52: 1..20,1,20..50]group[52: 1..20,1,20..50]entry[52: 1..20,1,20..50]');
    end;

    [Test]
    procedure Rows50_GoToAndExpandReads()
    begin
        Run(50, 46);
        Check('reads', StepReads, 'parent[0: ]hidden[0: ]again[0: ]expand[0: ]child[0: ]back[0: ]');
    end;

    [Test]
    procedure Rows51_Rows()
    begin
        Run(51, 46);
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/46/N46 hidden=No/46/N51 again=Yes/46/N46 child=Yes/47/N47 back=Yes/46/N46 ');
    end;

    [Test]
    procedure Rows51_OpenAndFilterReads()
    begin
        Run(51, 46);
        Check('reads', OpenReads, 'open[53: 1..20,1,20..51]group[53: 1..20,1,20..51]entry[53: 1..20,1,20..51]');
    end;

    [Test]
    procedure Rows51_GoToAndExpandReads()
    begin
        Run(51, 46);
        Check('reads', StepReads, 'parent[0: ]hidden[0: ]again[0: ]expand[0: ]child[0: ]back[0: ]');
    end;

    [Test]
    procedure Rows53_Rows()
    begin
        Run(53, 46);
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/46/N46 hidden=No/46/N51 again=Yes/46/N46 child=Yes/47/N47 back=Yes/46/N46 ');
    end;

    [Test]
    procedure Rows61_Rows()
    begin
        Run(61, 46);
        // guess: the part shows the last row the tree shows (61), not the next one (51)
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/46/N46 hidden=No/46/N61 again=Yes/46/N46 child=Yes/47/N47 back=Yes/46/N46 ');
    end;

    [Test]
    procedure Rows60_Rows()
    begin
        Run(60, 56);
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/56/N56 hidden=No/56/N56 again=Yes/56/N56 child=Yes/57/N57 back=Yes/56/N56 ');
    end;

    [Test]
    procedure Rows60_OpenAndFilterReads()
    begin
        Run(60, 56);
        Check('reads', OpenReads, 'open[62: 1..20,1,20..60]group[62: 1..20,1,20..60]entry[62: 1..20,1,20..60]');
    end;

    [Test]
    procedure Rows60_GoToAndExpandReads()
    begin
        Run(60, 56);
        Check('reads', StepReads, 'parent[0: ]hidden[0: ]again[0: ]expand[0: ]child[0: ]back[0: ]');
    end;

    [Test]
    procedure Rows200_Rows()
    begin
        Run(200, 196);
        Check('rows', Shown, 'open=1 filtered=1 parent=Yes/196/N196 hidden=No/196/N196 again=Yes/196/N196 child=Yes/197/N197 back=Yes/196/N196 ');
    end;

    [Test]
    procedure Rows200_OpenAndFilterReads()
    begin
        Run(200, 196);
        Check('reads', OpenReads, 'open[202: 1..20,1,20..200]group[202: 1..20,1,20..200]entry[202: 1..20,1,20..200]');
    end;

    [Test]
    procedure Rows200_GoToAndExpandReads()
    begin
        Run(200, 196);
        Check('reads', StepReads, 'parent[0: ]hidden[0: ]again[0: ]expand[0: ]child[0: ]back[0: ]');
    end;

    local procedure RunTwoGroups()
    var
        P: TestPage "VTL Tree";
    begin
        Initialize();
        Seed('G', 1, 60);
        Seed('H', 1001, 10);
        P.OpenView();
        OpenReads := 'open[' + Log.Take() + ']';
        Shown := 'open=' + P."Entry No.".Value() + ' ';
        P.Filter.SetFilter("Group Code", 'H');
        OpenReads += 'H[' + Log.Take() + ']';
        Shown += 'H=' + P."Entry No.".Value() + ' ';
        Step(P, 'last', 'H', 1006);
        P.Filter.SetFilter("Group Code", 'G');
        OpenReads += 'G[' + Log.Take() + ']';
        Shown += 'G=' + P."Entry No.".Value() + ' ';
        Step(P, 'parent', 'G', 56);
        P.Expand(true);
        StepReads += 'expand[' + Log.Take() + ']';
        Step(P, 'child', 'G', 57);
        P.Close();
    end;

    [Test]
    procedure TwoGroups_FilterShorterThenLonger_Rows()
    begin
        RunTwoGroups();
        Check('rows', Shown, 'open=1 H=1001 last=Yes/1006/N1006 G=1 parent=Yes/56/N56 child=Yes/57/N57 ');
    end;

    [Test]
    procedure TwoGroups_FilterShorterThenLonger_Reads()
    begin
        RunTwoGroups();
        Check('reads', OpenReads, 'open[72: 1..20,1,20..60,1001..1010]H[10: 1001..1010]G[62: 1..20,1,20..60]');
    end;
}
