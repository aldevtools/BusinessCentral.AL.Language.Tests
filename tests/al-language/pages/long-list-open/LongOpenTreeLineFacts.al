// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showastree-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-expand-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); enum "VPF Kind" (LongOpenTreePageFacts.al); own tables 62984 to 62989, table extension 62984,
//   query 62984, pages 62984 and 62985, log codeunit 62990, level codeunit 62991, subscriber codeunit 62992, test codeunit 62993
// local object: the source table, the level behind the indentation, the part and the uncommitted data are what the cell varies
// Area: cell A of LongOpenTreePageFacts.al with further facts of tree list pages over document lines. The row table has table triggers, field
//   triggers, a secondary key, a FlowField, a base field with AccessByPermission, a table extension with a shown column and a subscriber of
//   a table event. Line numbers repeat across documents, so the hidden child rows are not cut by one key field. The level comes from a
//   codeunit variable of the page that reads a query with an inner and a left outer join once. The StyleExpr variable is '' or 'Strong'. No column
//   has an ApplicationArea of its own. The part is a CardPart over another table with Editable = false and a field with OnDrillDown; it gets a
//   computed number, not a field of Rec, and finds no row for a level-0 row. The test runs under TransactionModel AutoRollback and inserts
//   its data without a Commit.
//   Three facts of cell A differ as well: AccessByPermission is on the table field, not on the Price control; StyleVar is '' on every row but
//   row 73 (cell A: 'Strong' or 'Standard' on every row); the columns Note and Place are not there, Seq and "Extra Text" are.
//   103 rows numbered 1 to 103 (Seq) in key order: enum Alpha has rows 1 to 38, Beta 39 to 74, Gamma 75 to 103; rows 73 and 74 have the code D2.
//   Every row is at level 0 except row 74. Steps as cell A: OpenView, the two filters, GoToRecord of row 73, Expand(true), GoToRecord of row
//   74, GoToRecord of row 73, Close. The walk test walks First/Next after the open and after each filter and records which rows show.
// A reading is the log of one step, in order: r<Seq of OnAfterGetRecord>, c<Seq of OnAfterGetCurrRecord>, p<number the part's procedure got>,
//   with runs of consecutive numbers as a..b; then the current row's Seq and what the part shows.
// Measured by corpus CI as of commit c62fbad2a2, the same on BC 27.5, 28.5 and 29.0: at every step BC reads the rows cell A reads; the part
//   gets the computed number instead of the row's, shows nothing where it finds no row, and shows 74 on row 74. First/Next shows every row but
//   the collapsed child: rows 1 to 73 and 75 to 103 after the open, 39 to 73 after the enum filter, row 73 after the code filter.
// BC versions: 27, 28, 29

table 62984 "VTF Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Enum "VPF Kind") { DataClassification = SystemMetadata; }
        field(2; "Doc Code"; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Seq; Integer) { DataClassification = SystemMetadata; }
        field(5; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                TestField(Name);
            end;
        }
        field(6; Qty; Decimal) { DataClassification = SystemMetadata; }
        field(7; Price; Decimal)
        {
            DataClassification = SystemMetadata;
            AccessByPermission = tabledata "VTF Info" = R;
        }
        field(8; Amount; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("VTF Usage".Quantity where(Seq = field(Seq)));
            Editable = false;
        }
        field(9; Unit; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Kind, "Doc Code", "Line No.") { Clustered = true; }
        key(ByName; "Doc Code", Name) { }
    }

    trigger OnInsert()
    begin
        TestField("Doc Code");
    end;

    trigger OnModify()
    begin
        TestField("Doc Code");
    end;

    trigger OnDelete()
    begin
        TestField("Doc Code");
    end;

    trigger OnRename()
    begin
        TestField("Doc Code");
    end;
}

tableextension 62984 "VTF Line Extension" extends "VTF Line"
{
    fields
    {
        field(62984; "Strong Row"; Boolean) { DataClassification = SystemMetadata; }
        field(62985; "Extra Text"; Text[30]) { DataClassification = SystemMetadata; }
    }
}

table 62985 "VTF Structure"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Enum "VPF Kind") { DataClassification = SystemMetadata; }
        field(2; "Doc Code"; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; "Node Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Kind, "Doc Code", "Line No.") { Clustered = true; }
    }
}

table 62986 "VTF Node"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Depth; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 62987 "VTF Node Note"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Node Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Entry No."; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Node Code") { Clustered = true; }
    }
}

table 62988 "VTF Info"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Title; Text[30]) { DataClassification = SystemMetadata; }
        field(3; "Text 1"; Text[30]) { DataClassification = SystemMetadata; }
        field(4; "Text 2"; Text[30]) { DataClassification = SystemMetadata; }
        field(5; Quantity; Decimal) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 62989 "VTF Usage"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Seq; Integer) { DataClassification = SystemMetadata; }
        field(3; Quantity; Decimal) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

query 62984 "VTF Levels"
{
    QueryType = Normal;

    elements
    {
        dataitem(Structure; "VTF Structure")
        {
            column(Kind; Kind) { }
            column(DocCode; "Doc Code") { }
            column(LineNo; "Line No.") { }

            dataitem(Node; "VTF Node")
            {
                DataItemLink = "Code" = Structure."Node Code";
                SqlJoinType = InnerJoin;

                column(Depth; Depth) { }

                dataitem(Note; "VTF Node Note")
                {
                    DataItemLink = "Node Code" = Node."Code";
                    SqlJoinType = LeftOuterJoin;

                    column(EntryNo; "Entry No.") { }
                }
            }
        }
    }
}

page 62985 "VTF Info Part"
{
    PageType = CardPart;
    SourceTable = "VTF Info";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(Title; Rec.Title)
            {
                trigger OnDrillDown()
                begin
                    Page.Run(Page::"VTF Line Tree");
                end;
            }
            field("Entry No."; Rec."Entry No.") { }
            field("Text 1"; Rec."Text 1") { }
            field("Text 2"; Rec."Text 2") { }
            field(Quantity; Rec.Quantity) { }
        }
    }

    var
        Log: Codeunit "VTF Log";

    procedure SetEntry(EntryNo: Integer)
    begin
        Log.Add('p', EntryNo);
        Rec.SetRange("Entry No.", EntryNo);
        CurrPage.Update(false);
    end;
}

page 62984 "VTF Line Tree"
{
    PageType = List;
    Caption = 'Lines';
    SourceTable = "VTF Line";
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

                field(Kind; Rec.Kind) { }
                field("Doc Code"; Rec."Doc Code") { }
                field("Line No."; Rec."Line No.") { }
                field(Seq; Rec.Seq) { }
                field(Name; Rec.Name) { StyleExpr = StyleVar; }
                field(Qty; Rec.Qty) { }
                field(Price; Rec.Price) { }
                field(Amount; Rec.Amount) { }
                field("Extra Text"; Rec."Extra Text") { }
                field(Unit; Rec.Unit) { }
            }
        }
        area(FactBoxes)
        {
            part(Info; "VTF Info Part") { }
        }
    }

    var
        Levels: Codeunit "VTF Level Mgt";
        Log: Codeunit "VTF Log";
        IndentVar: Integer;
        StyleVar: Text;

    trigger OnAfterGetRecord()
    begin
        IndentVar := Levels.Depth(Rec);
        if Rec."Strong Row" then
            StyleVar := 'Strong'
        else
            StyleVar := '';
        Log.Add('r', Rec.Seq);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec.Seq);
        CurrPage.Info.Page.SetEntry(Levels.EntryNo(Rec));
    end;
}

codeunit 62991 "VTF Level Mgt"
{
    var
        Depths: Dictionary of [Text, Integer];
        Entries: Dictionary of [Text, Integer];
        Loaded: Boolean;

    procedure Depth(var Line: Record "VTF Line") Result: Integer
    begin
        Load();
        if Depths.Get(KeyOf(Line.Kind, Line."Doc Code", Line."Line No."), Result) then;
    end;

    procedure EntryNo(var Line: Record "VTF Line") Result: Integer
    begin
        Load();
        if Entries.Get(KeyOf(Line.Kind, Line."Doc Code", Line."Line No."), Result) then;
    end;

    local procedure Load()
    var
        Levels: Query "VTF Levels";
    begin
        if Loaded then
            exit;
        Levels.Open();
        while Levels.Read() do begin
            Depths.Set(KeyOf(Levels.Kind, Levels.DocCode, Levels.LineNo), Levels.Depth);
            Entries.Set(KeyOf(Levels.Kind, Levels.DocCode, Levels.LineNo), Levels.EntryNo);
        end;
        Levels.Close();
        Loaded := true;
    end;

    local procedure KeyOf(Kind: Enum "VPF Kind"; DocCode: Code[20]; LineNo: Integer): Text
    begin
        exit(Format(Kind.AsInteger()) + '|' + DocCode + '|' + Format(LineNo, 0, 9));
    end;
}

codeunit 62992 "VTF Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"VTF Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertLine(var Rec: Record "VTF Line")
    begin
    end;
}

codeunit 62990 "VTF Log"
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

    // The entries in order, runs of one kind with consecutive numbers as <kind>a..b. Clears the log.
    procedure Take() Result: Text
    var
        Index: Integer;
        Kind: Text;
        First: Integer;
        Last: Integer;
    begin
        for Index := 1 to Ids.Count() do
            if (Kinds.Get(Index) = Kind) and (Ids.Get(Index) = Last + 1) then
                Last := Ids.Get(Index)
            else begin
                Append(Result, Kind, First, Last);
                Kind := Kinds.Get(Index);
                First := Ids.Get(Index);
                Last := First;
            end;
        Append(Result, Kind, First, Last);
        Clear(Kinds);
        Clear(Ids);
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

codeunit 62993 "VTF Tree Line Facts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "VTF Log";

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_1_Open()
    begin
        Check(RunF(1), 'r1..20,r1,r1,c1,p0,r20..103 cur=1 part=');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_2_FilterEnum()
    begin
        Check(RunF(2), 'r39..58,r39,r39,c39,p0,r58..74 cur=39 part=');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_3_FilterCode()
    begin
        Check(RunF(3), 'r73..74,r73,r73,c73,p0 cur=73 part=');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_4_Parent()
    begin
        Check(RunF(4), ' cur=73 part=');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_5_Expand()
    begin
        Check(RunF(5), ' cur=73 part=');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_6_Child()
    begin
        Check(RunF(6), 'r74,r74,c74,p74 cur=74 part=N74');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_7_ParentAgain()
    begin
        Check(RunF(7), 'r73,r73,c73,p0 cur=73 part=');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_8_Close()
    begin
        Check(RunF(8), '');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure CellF_Walk_RowsShown()
    var
        P: TestPage "VTF Line Tree";
        Reading: Text;
    begin
        Initialize();
        P.OpenView();
        Reading := 'open=' + Walk(P);
        P.Filter.SetFilter(Kind, 'Beta');
        Reading += ' enum=' + Walk(P);
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading += ' code=' + Walk(P);
        P.Close();
        Check(Reading, 'open=1..73,75..103 enum=39..73 code=73');
    end;

    local procedure RunF(Last: Integer) Reading: Text
    var
        Row: Record "VTF Line";
        P: TestPage "VTF Line Tree";
    begin
        Initialize();
        P.OpenView();
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 1 then
            exit;
        P.Filter.SetFilter(Kind, 'Beta');
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 2 then
            exit;
        P.Filter.SetFilter("Doc Code", 'D2');
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 3 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 4 then
            exit;
        P.Expand(true);
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 5 then
            exit;
        GoToRow(Row, 74);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 6 then
            exit;
        GoToRow(Row, 73);
        P.GoToRecord(Row);
        Reading := Log.Take() + ' cur=' + P.Seq.Value() + ' part=' + P.Info.Title.Value();
        if Last = 7 then
            exit;
        P.Close();
        Reading := Log.Take();
    end;

    // First and Next to the end; the Seq of the rows stood on, as runs.
    local procedure Walk(var P: TestPage "VTF Line Tree") Result: Text
    var
        Id: Integer;
        First: Integer;
        Last: Integer;
    begin
        if P.First() then
            repeat
                Id := P.Seq.AsInteger();
                if (First <> 0) and (Id <> Last + 1) then begin
                    Result += RunText(First, Last) + ',';
                    First := 0;
                end;
                if First = 0 then
                    First := Id;
                Last := Id;
            until not P.Next();
        if First <> 0 then
            Result += RunText(First, Last);
    end;

    local procedure RunText(First: Integer; Last: Integer): Text
    begin
        if First = Last then
            exit(Format(First, 0, 9));
        exit(Format(First, 0, 9) + '..' + Format(Last, 0, 9));
    end;

    // No Commit: the test's transaction is rolled back.
    local procedure Initialize()
    var
        Row: Record "VTF Line";
        Structure: Record "VTF Structure";
        Node: Record "VTF Node";
        Note: Record "VTF Node Note";
        Info: Record "VTF Info";
        Usage: Record "VTF Usage";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Structure.DeleteAll();
        Node.DeleteAll();
        Note.DeleteAll();
        Info.DeleteAll();
        Usage.DeleteAll();
        Node."Code" := 'PARENT';
        Node.Depth := 0;
        Node.Insert();
        Node."Code" := 'CHILD';
        Node.Depth := 1;
        Node.Insert();
        Note."Node Code" := 'CHILD';
        Note."Entry No." := 74;
        Note.Insert();
        Info."Entry No." := 74;
        Info.Title := 'N74';
        Info.Insert();
        Usage."Entry No." := 1;
        Usage.Seq := 73;
        Usage.Quantity := 2;
        Usage.Insert();
        for i := 1 to 103 do begin
            GoToRow(Row, i);
            Row.Seq := i;
            Row.Name := 'N' + Format(i, 0, 9);
            Row."Strong Row" := i = 73;
            Row.Insert();
            Structure.Kind := Row.Kind;
            Structure."Doc Code" := Row."Doc Code";
            Structure."Line No." := Row."Line No.";
            Structure."Node Code" := 'PARENT';
            if i = 74 then
                Structure."Node Code" := 'CHILD';
            Structure.Insert();
        end;
        Log.Take();
    end;

    // The key of row Seq. Line numbers count from 1 in every (enum, code) document.
    local procedure GoToRow(var Row: Record "VTF Line"; Seq: Integer)
    begin
        Row.Init();
        Row."Doc Code" := 'D1';
        case true of
            Seq <= 38:
                begin
                    Row.Kind := Row.Kind::Alpha;
                    Row."Line No." := Seq;
                end;
            Seq <= 72:
                begin
                    Row.Kind := Row.Kind::Beta;
                    Row."Line No." := Seq - 38;
                end;
            Seq <= 74:
                begin
                    Row.Kind := Row.Kind::Beta;
                    Row."Doc Code" := 'D2';
                    Row."Line No." := Seq - 72;
                end;
            else begin
                Row.Kind := Row.Kind::Gamma;
                Row."Line No." := Seq - 74;
            end;
        end;
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('reading', Actual);
        Observer.Expect('reading', Expected);
        Observer.Verify();
    end;
}
