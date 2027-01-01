// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own tables 68642 and 68643, codeunits 68601 and 68602, pages 68600 to 68606, page extension 68605, pages 68607 and 68608
// local object: the measured shape is a Card host whose control over a page variable calls, in its OnValidate, a procedure of a
//   ListPart over a temporary table that fills the table again; the part has OnAfterGetRecord and no OnFindRecord,
//   OnNextRecord or OnAfterGetCurrRecord.
// Fact: when the part's procedure fills its one row again inside the host control's OnValidate, BC runs the part's
//   OnAfterGetRecord on the new row before SetValue returns, with no CurrPage.Update as well as with Update(false), so the next
//   read shows the figure that trigger computes. With Update(false) the same holds for three rows and for one row filled as
//   three. A row that is kept and not written is read again with Update(false) and not without CurrPage.Update. With three rows the second
//   row's OnAfterGetRecord runs again when the page closes.
// Result: on BC 27.5, 28.5 and 29.0 (CI), the same values and trigger calls on all three.
// The linked part differs from the plain one in four facts measured as one bundle: SubPageLink, SourceTableView,
// InsertAllowed = false and DeleteAllowed = false.
// Not measured: a ListPart part the fill writes with OnFindRecord, OnNextRecord or OnAfterGetCurrRecord, a stored (not temporary) part, a host over a
//   temporary table, a host that is not a Card, a CardPart the fill writes, a fill from an action or a host field trigger other than a page
//   variable control, a changed key of the current row, the four linked facts one at a time, kept rows with several rows, a further part with 4 to 19 or more than 21 rows, a
//   linked part with several rows, and several rows or no read before the change on the other two Cards.
// The Full cells measure the reported page's shape as one bundle: a card opened by a page variable (SetTableView, SetRecord,
//   Trap, Run; the variable goes out of scope after the open) or by OpenEdit, the linked part with a page extension that adds a field and modifies one, a second
//   part nothing fills, a fill in OnOpenPage, empty OnAfterGetRecord and OnAfterGetCurrRecord and caption, about, data caption, no insert and no delete on the card, one row. There too BC runs the part's OnAfterGetRecord on the new row before
//   SetValue returns: with two Update(false) on both routes; with the page variable also with no Update, after a host action
//   and at a second change. Those three were not measured with OpenEdit.
// A kept row the part only modifies, with no CurrPage.Update, is read again too (one row read before the change; a row not read
//   before it was not measured).
// A row read again and modified unchanged, three Update(false), 0, 2 and 60 rows and changing counts, the control set twice and
//   an action before the change are asserted by the tests below.
// Also asserted: two and twenty-five rows from none, a standing row past the second and past the first read, shrinking while on
//   the second row, any number of CurrPage.Update calls, a second part asked and not written, a gone third row, and a close after a rebuild followed by another change.
// A card part with OnFindRecord and OnAfterGetCurrRecord on the Full card, asked and not written, runs both again after the
//   rebuilt part. It fills and logs only in the two cells that ask it.
// Further parts asked, on a copy of the Full card with three more plain parts: they and the rebuilt part are read in the order the
//   host declares them, whatever order they are asked in; a part with 2, 3 or 20 rows reads every row and then the first, and a
//   part with 21 rows reads 20 and then the first.
// Also asserted: 19, 20 and 21 rows from none, and the close after another set, an action or a refill that follows a rebuild.
// al-runner issue 12354.
// BC versions: 27-29

codeunit 68601 "PAG VR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        NewRowCount: Integer;
        Asks: Integer;
        Saves: Boolean;
        Keeps: Boolean;
        Modifies: Boolean;
        Rewrites: Boolean;
        OtherAsked: Boolean;
        OtherFilled: Boolean;
        InfoAsked: Boolean;
        InfoFilled: Boolean;
        Order: Text;
        TwoRows: Boolean;
        FurtherCount: Integer;

    // The rows of the first build, the rows of a later one, the CurrPage.Update calls of a build, and whether a later build
    // leaves the rows as they are.
    procedure Start(NewRows: Integer; LaterRows: Integer; NewAsks: Integer; NewSaves: Boolean; NewKeeps: Boolean)
    begin
        Entries := '';
        RowCount := NewRows;
        NewRowCount := LaterRows;
        Asks := NewAsks;
        Saves := NewSaves;
        Keeps := NewKeeps;
        Modifies := false;
        Rewrites := false;
        OtherAsked := false;
        OtherFilled := false;
        InfoAsked := false;
        InfoFilled := false;
        Order := '';
        TwoRows := false;
        FurtherCount := 0;
    end;

    // The further parts the control's OnValidate asks, in this order: B is declared before Lines, 1 to 3 after it.
    // Two: part 1 holds two rows.
    procedure AskFurther(NewOrder: Text; Two: Boolean)
    begin
        Order := NewOrder;
        TwoRows := Two;
    end;

    // Part 1 holds this many rows.
    procedure FurtherRows(Count: Integer)
    begin
        FurtherCount := Count;
    end;

    procedure Further(): Text
    begin
        exit(Order);
    end;

    // The open builds one further part with its own number of rows.
    procedure BuildsFurther(Part: Text)
    begin
        RowCount := 1;
        if (Part = '1') and TwoRows then
            RowCount := 2;
        if (Part = '1') and (FurtherCount > 0) then
            RowCount := FurtherCount;
    end;

    procedure Built()
    begin
        RowCount := 1;
    end;

    // The same for the card part.
    procedure AskInfoPart(Filled: Boolean)
    begin
        InfoAsked := true;
        InfoFilled := Filled;
    end;

    procedure AsksInfoPart(): Boolean
    begin
        exit(InfoAsked);
    end;

    procedure FillsInfoPart(): Boolean
    begin
        exit(InfoFilled);
    end;

    // The control's OnValidate asks the second part's update and writes nothing in it; Filled: the open fills that part.
    procedure AskOtherPart(Filled: Boolean)
    begin
        OtherAsked := true;
        OtherFilled := Filled;
    end;

    procedure AsksOtherPart(): Boolean
    begin
        exit(OtherAsked);
    end;

    procedure FillsOtherPart(): Boolean
    begin
        exit(OtherFilled);
    end;

    // A build that leaves the rows as they are (the first build too) reads the row it stands on again and modifies it unchanged.
    procedure RewriteKeptRows()
    begin
        Rewrites := true;
    end;

    procedure RewritesRows(): Boolean
    begin
        exit(Rewrites);
    end;

    // A build that keeps the rows modifies the row it stands on.
    procedure ModifyKeptRows()
    begin
        Modifies := true;
    end;

    procedure ModifiesRows(): Boolean
    begin
        exit(Modifies);
    end;

    procedure StopAsking()
    begin
        Asks := 0;
    end;

    procedure Later()
    begin
        RowCount := NewRowCount;
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    procedure AskCount(): Integer
    begin
        exit(Asks);
    end;

    procedure AskSaves(): Boolean
    begin
        exit(Saves);
    end;

    procedure KeepsRows(): Boolean
    begin
        exit(Keeps);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 68642 "PAG VR Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 68643 "PAG VR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Shown; Boolean) { }
        field(4; Figure; Integer) { }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
    }
}

// The plain part: temporary, no property but PageType and the source.
page 68600 "PAG VR Plain Part"
{
    PageType = ListPart;
    SourceTable = "PAG VR Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Figure; Rec.Figure) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add('R' + Format(Rec."Line No.") + '=' + Format(Rec.Figure));
    end;

    procedure Ask()
    begin
        Log.Add('k');
        CurrPage.Update(false);
    end;

    procedure Build(NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        if not (Log.KeepsRows() and not Rec.IsEmpty()) then begin
            Rec.DeleteAll();
            for i := 1 to Log.Rows() do begin
                Rec.Init();
                Rec."Head No." := 'H1';
                Rec."Line No." := i;
                Rec.Shown := true;
                Rec.Insert();
            end;
            if Rec.FindFirst() then;
        end else
            if Log.ModifiesRows() then begin
                // The row holds the Figure the trigger computed, so this writes a changed value.
                Rec.Modify();
                Log.Add('m');
            end;
        if Log.KeepsRows() and Log.RewritesRows() then
            if Rec.Find() then begin
                Rec.Modify();
                Log.Add('u');
            end;
        for i := 1 to Log.AskCount() do
            CurrPage.Update(Log.AskSaves());
        Log.Add('b');
    end;
}

// The same part with a SourceTableView, no insert and no delete, shown through a SubPageLink.
page 68601 "PAG VR Linked Part"
{
    PageType = ListPart;
    SourceTable = "PAG VR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Shown = const(true));
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Figure; Rec.Figure) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add('R' + Format(Rec."Line No.") + '=' + Format(Rec.Figure));
    end;

    procedure Build(NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        if not (Log.KeepsRows() and not Rec.IsEmpty()) then begin
            Rec.DeleteAll();
            for i := 1 to Log.Rows() do begin
                Rec.Init();
                Rec."Head No." := 'H1';
                Rec."Line No." := i;
                Rec.Shown := true;
                Rec.Insert();
            end;
            if Rec.FindFirst() then;
        end;
        for i := 1 to Log.AskCount() do
            CurrPage.Update(Log.AskSaves());
        Log.Add('b');
    end;
}

// Fills its part at the open and in the control's OnValidate.
page 68602 "PAG VR Open Card"
{
    PageType = Card;
    SourceTable = "PAG VR Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            field(Other; Other)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('o');
                end;
            }
            part(Lines; "PAG VR Plain Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
            action(Refill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('F');
                    Log.StopAsking();
                    CurrPage.Lines.Page.Build(7);
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;
        Other: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;
}

// Fills its part in OnAfterGetCurrRecord and in the control's OnValidate.
page 68603 "PAG VR Current Card"
{
    PageType = Card;
    SourceTable = "PAG VR Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            part(Lines; "PAG VR Plain Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC');
        CurrPage.Lines.Page.Build(Factor);
    end;
}

// As the Current Card, with the linked part.
page 68604 "PAG VR Linked Card"
{
    PageType = Card;
    SourceTable = "PAG VR Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            part(Lines; "PAG VR Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No."), Shown = const(true);
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC');
        CurrPage.Lines.Page.Build(Factor);
    end;
}

// The linked part again, for a page extension that adds a field to it and modifies one.
page 68605 "PAG VR Ext Part"
{
    PageType = ListPart;
    SourceTable = "PAG VR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Shown = const(true));
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Figure; Rec.Figure) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add('R' + Format(Rec."Line No.") + '=' + Format(Rec.Figure));
    end;

    procedure Build(NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        if not (Log.KeepsRows() and not Rec.IsEmpty()) then begin
            Rec.DeleteAll();
            for i := 1 to Log.Rows() do begin
                Rec.Init();
                Rec."Head No." := 'H1';
                Rec."Line No." := i;
                Rec.Shown := true;
                Rec.Insert();
            end;
            if Rec.FindFirst() then;
        end;
        for i := 1 to Log.AskCount() do
            CurrPage.Update(Log.AskSaves());
        Log.Add('b');
    end;
}

pageextension 68605 "PAG VR Ext Part Ext" extends "PAG VR Ext Part"
{
    layout
    {
        addlast(Rows)
        {
            field(Note; Note) { ApplicationArea = All; }
        }
        modify(Figure)
        {
            Visible = true;

            trigger OnAfterValidate()
            begin
            end;
        }
    }

    var
        Note: Text;
}

// A card part with OnFindRecord and OnAfterGetCurrRecord, logging only in the cells that ask it.
page 68607 "PAG VR Info Part"
{
    PageType = CardPart;
    SourceTable = "PAG VR Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(Figure; Rec.Figure) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PAG VR Log";

    trigger OnFindRecord(Which: Text): Boolean
    begin
        if Log.AsksInfoPart() then
            Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Log.AsksInfoPart() then
            Log.Add('C' + Format(Rec."Line No."));
    end;

    procedure Fill()
    begin
        Rec."Head No." := 'H1';
        Rec."Line No." := 1;
        Rec.Figure := 5;
        Rec.Insert();
    end;

    procedure Ask()
    begin
        Log.Add('i');
        CurrPage.Update(false);
    end;
}

// The linked part with its extension, a second part nothing fills, the card part, and an action that does nothing.
page 68606 "PAG VR Full Card"
{
    PageType = Card;
    // The reported page's other page properties.
    Extensible = true;
    Caption = 'PAG VR Full Card';
    AboutTitle = 'About';
    AboutText = 'About';
    DataCaptionExpression = Rec."No.";
    InsertAllowed = false;
    DeleteAllowed = false;
    SourceTable = "PAG VR Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    if Log.AsksOtherPart() then
                        CurrPage.Other.Page.Ask();
                    if Log.AsksInfoPart() then
                        CurrPage.Info.Page.Ask();
                    Log.Add('/v');
                end;
            }
            part(Lines; "PAG VR Ext Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No."), Shown = const(true);
            }
            part(Other; "PAG VR Plain Part") { ApplicationArea = All; }
            part(Info; "PAG VR Info Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    // Declared and empty: the reported page has both.
    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
        if Log.FillsOtherPart() then
            CurrPage.Other.Page.Build(7);
        if Log.FillsInfoPart() then
            CurrPage.Info.Page.Fill();
    end;
}

// The Full card with three more parts, one declared before Lines. Only the further-part cells open it.
page 68608 "PAG VR Many Card"
{
    PageType = Card;
    // The reported page's other page properties.
    Extensible = true;
    Caption = 'PAG VR Many Card';
    AboutTitle = 'About';
    AboutText = 'About';
    DataCaptionExpression = Rec."No.";
    InsertAllowed = false;
    DeleteAllowed = false;
    SourceTable = "PAG VR Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    if Log.AsksOtherPart() then
                        CurrPage.Other.Page.Ask();
                    if Log.AsksInfoPart() then
                        CurrPage.Info.Page.Ask();
                    AskFurther();
                    Log.Add('/v');
                end;
            }
            part(Before; "PAG VR Plain Part") { ApplicationArea = All; }
            part(Lines; "PAG VR Ext Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No."), Shown = const(true);
            }
            part(Other; "PAG VR Plain Part") { ApplicationArea = All; }
            part(Info; "PAG VR Info Part") { ApplicationArea = All; }
            part(Other2; "PAG VR Plain Part") { ApplicationArea = All; }
            part(Other3; "PAG VR Plain Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG VR Log";
        Factor: Integer;

    // Declared and empty: the reported page has both.
    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
        if Log.FillsOtherPart() then
            CurrPage.Other.Page.Build(7);
        if Log.FillsInfoPart() then
            CurrPage.Info.Page.Fill();
        BuildFurther();
    end;

    local procedure AskFurther()
    var
        i: Integer;
    begin
        for i := 1 to StrLen(Log.Further()) do
            case CopyStr(Log.Further(), i, 1) of
                'B':
                    CurrPage.Before.Page.Ask();
                '1':
                    CurrPage.Other.Page.Ask();
                '2':
                    CurrPage.Other2.Page.Ask();
                '3':
                    CurrPage.Other3.Page.Ask();
            end;
    end;

    // Each further part a cell asks is filled at the open.
    local procedure BuildFurther()
    var
        Order: Text;
    begin
        Order := Log.Further();
        if StrPos(Order, 'B') > 0 then begin
            Log.BuildsFurther('B');
            CurrPage.Before.Page.Build(6);
        end;
        if StrPos(Order, '1') > 0 then begin
            Log.BuildsFurther('1');
            CurrPage.Other.Page.Build(7);
        end;
        if StrPos(Order, '2') > 0 then begin
            Log.BuildsFurther('2');
            CurrPage.Other2.Page.Build(8);
        end;
        if StrPos(Order, '3') > 0 then begin
            Log.BuildsFurther('3');
            CurrPage.Other3.Page.Build(9);
        end;
        Log.Built();
    end;
}

codeunit 68602 "PAG VR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG VR Log";
        Assert: Codeunit Assert;
        Trace: Text;

    local procedure Initialize(Rows: Integer; LaterRows: Integer; Asks: Integer; Saves: Boolean; Keeps: Boolean)
    var
        Head: Record "PAG VR Head";
    begin
        Trace := '';
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.Start(Rows, LaterRows, Asks, Saves, Keeps);
    end;

    // CLAIM: fill at open, rows read before, one Update(false): the new row's OnAfterGetRecord runs before SetValue returns; 201.
    [Test]
    procedure OpenCard_OneUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: fill at open, no read before the change, one Update(false): the new row's OnAfterGetRecord runs in SetValue; 201.
    [Test]
    procedure OpenCard_NoReadBefore_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, false, false);
        OpenCard(false, false);
        Assert.AreEqual('open=B1;b;R1=101;|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: no CurrPage.Update: the rebuilt row is read again all the same; 201.
    [Test]
    procedure OpenCard_NoUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 0, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: two Update(false): one read of the new row; 201.
    [Test]
    procedure OpenCard_TwoUpdates_ReadsTheNewRowOnce()
    begin
        Initialize(1, 1, 2, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: one Update(true): 201.
    [Test]
    procedure OpenCard_UpdateTrue_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, true, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: rows kept, one Update(false): the row is read again; 201.
    [Test]
    procedure OpenCard_KeptRowsWithUpdate_RereadsTheRow()
    begin
        Initialize(1, 1, 1, false, true);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: rows kept, not modified, and no CurrPage.Update: the part's OnAfterGetRecord does not run again; 101.
    [Test]
    procedure OpenCard_KeptRowsNoUpdate_KeepsTheOldFigure()
    begin
        Initialize(1, 1, 0, false, true);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;|standing=101|standingLog=|first=101|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows, the TestPage on the first: rows 1, 2, 3 and then 1 are read; 201; row 2 is read at the close.
    [Test]
    procedure OpenCard_ThreeRows_ReadsAllThenTheFirst()
    begin
        Initialize(3, 3, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows, the TestPage on the second: the part stays on row 2; 202; row 2 is read at the close.
    [Test]
    procedure OpenCard_OnSecondRow_StaysOnIt()
    begin
        Initialize(3, 3, 1, false, false);
        OpenCard(true, true);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|beforeNext=102|beforeLog=|set=v;B2;b;/v;R2=202;R2=202;R3=203;R2=202;R1=201;|standing=202|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: one row becomes three: all are read, the part is on the first; 201; row 2 is read at the close.
    [Test]
    procedure OpenCard_OneRowBecomesThree_ReadsAllThree()
    begin
        Initialize(1, 3, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: one row becomes none: the value is 0 and First finds no row.
    [Test]
    procedure OpenCard_OneRowBecomesNone_ShowsNoRow()
    begin
        Initialize(1, 0, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;|standing=0|standingLog=|first=none|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: fill in OnAfterGetCurrRecord, no CurrPage.Update: 201, the host trigger does not run again.
    [Test]
    procedure CurrentCard_NoUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 0, false, false);
        CurrentCard(true, false);
        Assert.AreEqual('open=HC;B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: fill in OnAfterGetCurrRecord, one Update(false): 201.
    [Test]
    procedure CurrentCard_OneUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, false, false);
        CurrentCard(true, false);
        Assert.AreEqual('open=HC;B1;b;R1=101;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: fill in OnAfterGetCurrRecord, two Update(false): 201.
    [Test]
    procedure CurrentCard_TwoUpdates_RereadsTheNewRow()
    begin
        Initialize(1, 1, 2, false, false);
        CurrentCard(true, false);
        Assert.AreEqual('open=HC;B1;b;R1=101;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: linked part, no CurrPage.Update: 201, Next finds no row.
    [Test]
    procedure LinkedCard_NoUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 0, false, false);
        LinkedCard(true, false, false);
        Assert.AreEqual('open=HC;B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: linked part, one Update(false): 201, Next finds no row.
    [Test]
    procedure LinkedCard_OneUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, false, false);
        LinkedCard(true, false, false);
        Assert.AreEqual('open=HC;B1;b;R1=101;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: linked part, two Update(false): 201, Next finds no row.
    [Test]
    procedure LinkedCard_TwoUpdates_RereadsTheNewRow()
    begin
        Initialize(1, 1, 2, false, false);
        LinkedCard(true, false, false);
        Assert.AreEqual('open=HC;B1;b;R1=101;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: linked part, TestPage.Trap with Page.Run, two Update(false): 201, Next finds no row.
    [Test]
    procedure LinkedCard_Trap_RereadsTheNewRow()
    begin
        Initialize(1, 1, 2, false, false);
        LinkedCard(true, false, true);
        Assert.AreEqual('open=HC;B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: rows kept, the part modifies its row, no CurrPage.Update: the row is read again, 201.
    [Test]
    procedure OpenCard_KeptRowsModified_RereadsTheRow()
    begin
        Initialize(1, 1, 0, false, true);
        Log.ModifyKeptRows();
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;m;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: rows kept, the row read again and modified unchanged, no CurrPage.Update: the row is read again; 201.
    [Test]
    procedure OpenCard_UnchangedModifyNoUpdate_RereadsTheRow()
    begin
        Initialize(1, 1, 0, false, true);
        Log.RewriteKeptRows();
        OpenCard(true, false);
        Assert.AreEqual('open=B1;u;b;R1=101;|before=101|beforeLog=|set=v;B2;u;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three Update(false): 201.
    [Test]
    procedure OpenCard_ThreeUpdates_RereadsTheNewRow()
    begin
        Initialize(1, 1, 3, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: two rows rebuilt as two: rows 1, 2 and then 1 are read; row 2 at the close.
    [Test]
    procedure OpenCard_TwoRows_ReadsBothThenTheFirst()
    begin
        Initialize(2, 2, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: sixty rows: rows 1 to 20 and then 1 are read; row 2 at the close.
    [Test]
    procedure OpenCard_SixtyRows_ReadsTwentyThenTheFirst()
    begin
        Initialize(60, 60, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R4=104;R5=105;R6=106;R7=107;R8=108;R9=109;R10=110;R11=111;R12=112;R13=113;R14=114;R15=115;R16=116;R17=117;R18=118;R19=119;R20=120;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R4=204;R5=205;R6=206;R7=207;R8=208;R9=209;R10=210;R11=211;R12=212;R13=213;R14=214;R15=215;R16=216;R17=217;R18=218;R19=219;R20=220;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: one row becomes two: both are read, the part is on the first; row 2 at the close.
    [Test]
    procedure OpenCard_OneRowBecomesTwo_ReadsBothThenTheFirst()
    begin
        Initialize(1, 2, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows become one: that row is read once; 201; nothing at the close.
    [Test]
    procedure OpenCard_ThreeRowsBecomeOne_ReadsTheOneRow()
    begin
        Initialize(3, 1, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: sixty rows become two: rows 1, 2 and then 1 are read; row 2 at the close.
    [Test]
    procedure OpenCard_SixtyRowsBecomeTwo_ReadsBothThenTheFirst()
    begin
        Initialize(60, 2, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R4=104;R5=105;R6=106;R7=107;R8=108;R9=109;R10=110;R11=111;R12=112;R13=113;R14=114;R15=115;R16=116;R17=117;R18=118;R19=119;R20=120;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: no row becomes one: it is read in SetValue; the value with no move is 0, First gives 201.
    [Test]
    procedure OpenCard_NoRowBecomesOne_ReadsItInSetValue()
    begin
        Initialize(0, 1, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;|before=none|beforeLog=|set=v;B2;b;/v;R1=201;|standing=0|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the control set twice: each change reads the new row; 201 then 301.
    [Test]
    procedure OpenCard_SetTwice_RereadsEachTime()
    begin
        Initialize(1, 1, 1, false, false);
        RepeatedSet(false, true);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|set2=v;B3;b;/v;R1=301;|standing2=301|standing2Log=|second=301|secondLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that only logs, then the change: the action reads the row again, the change reads the new one; 201.
    [Test]
    procedure OpenCard_ActionThenSet_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, false, false);
        RepeatedSet(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|action=A;R1=101;|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    local procedure RepeatedSet(ActionBefore: Boolean; Twice: Boolean)
    var
        Card: TestPage "PAG VR Open Card";
    begin
        if not TryOpenOpen(Card) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        ReadOpen('before', Card, 0);
        Note('beforeLog', Log.Take());
        if ActionBefore then begin
            if not TryNothing(Card) then
                Note('actionError', 'ERROR ' + GetLastErrorText());
            Note('action', Log.Take());
        end;
        if not TrySetOpen(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        ReadOpen('standing', Card, 2);
        Note('standingLog', Log.Take());
        ReadOpen('first', Card, 0);
        Note('firstLog', Log.Take());
        if Twice then begin
            if not TrySetAgain(Card) then
                Note('set2Error', 'ERROR ' + GetLastErrorText());
            Note('set2', Log.Take());
            ReadOpen('standing2', Card, 2);
            Note('standing2Log', Log.Take());
            ReadOpen('second', Card, 0);
            Note('secondLog', Log.Take());
        end;
        if not TryCloseOpen(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    [TryFunction]
    local procedure TryNothing(var Card: TestPage "PAG VR Open Card")
    begin
        Card.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TrySetAgain(var Card: TestPage "PAG VR Open Card")
    begin
        Card.Factor.SetValue(3);
    end;

    // CLAIM: no row becomes two: both are read in SetValue, the value with no move is 0, row 2 is read at the close.
    [Test]
    procedure OpenCard_NoRowBecomesTwo_ReadsBothInSetValue()
    begin
        Initialize(0, 2, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;|before=none|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R1=201;|standing=0|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: no row becomes twenty-five: rows 1 to 20, then 1, then 20 to 25 are read in SetValue.
    [Test]
    procedure OpenCard_NoRowBecomesTwentyFive_ReadsTheLastRowsToo()
    begin
        Initialize(0, 25, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;|before=none|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R4=204;R5=205;R6=206;R7=207;R8=208;R9=209;R10=210;R11=211;R12=212;R13=213;R14=214;R15=215;R16=216;R17=217;R18=218;R19=219;R20=220;R1=201;R20=220;R21=221;R22=222;R23=223;R24=224;R25=225;|standing=0|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the TestPage on the third of three rows: the part stays on it; 203.
    [Test]
    procedure OpenCard_OnThirdRow_StaysOnIt()
    begin
        Initialize(3, 3, 1, false, false);
        RowCard(3);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|to3=103|beforeLog=|set=v;B2;b;/v;R3=203;R3=203;R2=202;R1=201;|standing=203|standingLog=|next=0|nextLog=|first=201|firstLog=|close=R1=201;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the TestPage on row 22 of twenty-five: rows 22 to 25 and then 21 down to 2 are read; 222.
    [Test]
    procedure OpenCard_OnRow22_ReadsFromItBothWays()
    begin
        Initialize(25, 25, 1, false, false);
        RowCard(22);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R4=104;R5=105;R6=106;R7=107;R8=108;R9=109;R10=110;R11=111;R12=112;R13=113;R14=114;R15=115;R16=116;R17=117;R18=118;R19=119;R20=120;R1=101;|before=101|to2=102|to3=103|to4=104|to5=105|to6=106|to7=107|to8=108|to9=109|to10=110|to11=111|to12=112|to13=113|to14=114|to15=115|to16=116|to17=117|to18=118|to19=119|to20=120|to21=121|to22=122|beforeLog=R19=119;R20=120;R21=121;R22=122;R23=123;R24=124;R25=125;|set=v;B2;b;/v;R22=222;R22=222;R23=223;R24=224;R25=225;R22=222;R21=221;R20=220;R19=219;R18=218;R17=217;R16=216;R15=215;R14=214;R13=213;R12=212;R11=211;R10=210;R9=209;R8=208;R7=207;R6=206;R5=205;R4=204;R3=203;R2=202;R22=222;R2=202;R1=201;|standing=222|standingLog=|next=223|nextLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: on the second of three rows, two remain: the part stays on row 2; 202; row 1 is read at the close.
    [Test]
    procedure OpenCard_OnSecondRowThreeBecomeTwo_StaysOnIt()
    begin
        Initialize(3, 2, 1, false, false);
        RowCard(2);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|beforeLog=|set=v;B2;b;/v;R2=202;R2=202;R1=201;|standing=202|standingLog=|next=0|nextLog=|first=201|firstLog=|close=R1=201;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: on the second of three rows, one remains: that row is read; 201; it is read again at the close.
    [Test]
    procedure OpenCard_OnSecondRowThreeBecomeOne_ReadsTheOneRow()
    begin
        Initialize(3, 1, 1, false, false);
        RowCard(2);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|next=0|nextLog=|first=201|firstLog=|close=R1=201;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: on the second of three rows, none remain: no row is read; 0.
    [Test]
    procedure OpenCard_OnSecondRowThreeBecomeNone_ShowsNoRow()
    begin
        Initialize(3, 0, 1, false, false);
        RowCard(2);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|beforeLog=|set=v;B2;b;/v;|standing=0|standingLog=|next=none|nextLog=|first=none|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows rebuilt with no CurrPage.Update: all are read again; 201.
    [Test]
    procedure OpenCard_ThreeRowsNoUpdate_RereadsThem()
    begin
        Initialize(3, 3, 0, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: two Update(true): 201.
    [Test]
    procedure OpenCard_UpdateTrueTwice_RereadsTheNewRow()
    begin
        Initialize(1, 1, 2, true, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: rows kept and not written, one Update(true): the row is read again; 201.
    [Test]
    procedure OpenCard_KeptRowsUpdateTrue_RereadsTheRow()
    begin
        Initialize(1, 1, 1, true, true);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=0|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: a rebuild to three rows, then another control set: nothing more is read, at the close neither.
    [Test]
    procedure OpenCard_RebuildThenOtherSet_ReadsNothingMore()
    begin
        Initialize(1, 3, 1, false, false);
        ThenClose(false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|between=o;|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: a rebuild to three rows, then an action fills the part again with no CurrPage.Update: nothing is read at the close.
    [Test]
    procedure OpenCard_RebuildThenRefill_ReadsNothingAtClose()
    begin
        Initialize(1, 3, 1, false, false);
        ThenClose(true);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|between=F;B7;b;R1=701;R2=702;R3=703;R1=701;|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card with no CurrPage.Update: 201.
    [Test]
    procedure Full_OpenEdit_NoUpdate_RereadsTheNewRow()
    begin
        InitializeFull(0);
        Full(false, false, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card with one Update(false): 201.
    [Test]
    procedure Full_OpenEdit_OneUpdate_RereadsTheNewRow()
    begin
        InitializeFull(1);
        Full(false, false, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card run by a page variable with one Update(false): 201.
    [Test]
    procedure Full_RunVariable_OneUpdate_RereadsTheNewRow()
    begin
        InitializeFull(1);
        Full(true, false, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: linked part, Page.Run, no CurrPage.Update: 201.
    [Test]
    procedure LinkedCard_Trap_NoUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 0, false, false);
        LinkedCard(true, false, true);
        Assert.AreEqual('open=HC;B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: linked part, Page.Run, one Update(false): 201.
    [Test]
    procedure LinkedCard_Trap_OneUpdate_RereadsTheNewRow()
    begin
        Initialize(1, 1, 1, false, false);
        LinkedCard(true, false, true);
        Assert.AreEqual('open=HC;B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=none|nextLog=|close=|', Trace, 'values and trigger calls');
    end;

    // The TestPage on row Row of the part at the change.
    local procedure RowCard(Row: Integer)
    var
        Card: TestPage "PAG VR Open Card";
        i: Integer;
    begin
        if not TryOpenOpen(Card) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        ReadOpen('before', Card, 0);
        for i := 2 to Row do
            ReadOpen('to' + Format(i), Card, 1);
        Note('beforeLog', Log.Take());
        if not TrySetOpen(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        ReadOpen('standing', Card, 2);
        Note('standingLog', Log.Take());
        ReadOpen('next', Card, 1);
        Note('nextLog', Log.Take());
        ReadOpen('first', Card, 0);
        Note('firstLog', Log.Take());
        if not TryCloseOpen(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    // A change, then a step that reads nothing of the part, then the close.
    local procedure ThenClose(Refill: Boolean)
    var
        Card: TestPage "PAG VR Open Card";
    begin
        if not TryOpenOpen(Card) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        ReadOpen('before', Card, 0);
        Note('beforeLog', Log.Take());
        if not TrySetOpen(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        if Refill then begin
            if not TryRefill(Card) then
                Note('betweenError', 'ERROR ' + GetLastErrorText());
        end else
            if not TrySetOther(Card) then
                Note('betweenError', 'ERROR ' + GetLastErrorText());
        Note('between', Log.Take());
        if not TryCloseOpen(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    [TryFunction]
    local procedure TryRefill(var Card: TestPage "PAG VR Open Card")
    begin
        Card.Refill.Invoke();
    end;

    [TryFunction]
    local procedure TrySetOther(var Card: TestPage "PAG VR Open Card")
    begin
        Card.Other.SetValue(5);
    end;

    // CLAIM: the Many card, two further parts asked: the rebuilt part is read, then both in declared order.
    [Test]
    procedure Many_TwoFurtherPartsAsked_ReadsThemInDeclaredOrder()
    begin
        InitializeFull(2);
        Log.AskFurther('12', false);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;B8;b;R1=101;R1=701;R1=801;|before=101|beforeLog=|set=v;B2;b;k;k;/v;R1=201;R1=701;R1=801;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Many card, three further parts asked: all read, in declared order.
    [Test]
    procedure Many_ThreeFurtherPartsAsked_ReadsThemInDeclaredOrder()
    begin
        InitializeFull(2);
        Log.AskFurther('123', false);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;B8;b;B9;b;R1=101;R1=701;R1=801;R1=901;|before=101|beforeLog=|set=v;B2;b;k;k;k;/v;R1=201;R1=701;R1=801;R1=901;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Many card, three further parts asked in reverse order: read in declared order all the same.
    [Test]
    procedure Many_ThreeFurtherPartsAskedBackwards_ReadsThemInDeclaredOrder()
    begin
        InitializeFull(2);
        Log.AskFurther('321', false);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;B8;b;B9;b;R1=101;R1=701;R1=801;R1=901;|before=101|beforeLog=|set=v;B2;b;k;k;k;/v;R1=201;R1=701;R1=801;R1=901;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Many card, a further part declared before the rebuilt one: it is read first.
    [Test]
    procedure Many_FurtherPartDeclaredFirstAsked_IsReadBeforeTheRebuiltPart()
    begin
        InitializeFull(2);
        Log.AskFurther('B', false);
        ManyOther();
        Assert.AreEqual('open=B1;b;B6;b;R1=601;R1=101;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=601;R1=201;|first=201|firstLog=|other=none|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Many card, a further part with two rows asked: both read, then the first.
    [Test]
    procedure Many_TwoRowFurtherPartAsked_ReadsBothRowsThenTheFirst()
    begin
        InitializeFull(2);
        Log.AskFurther('1', true);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;R1=101;R1=701;R2=702;R1=701;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=201;R1=701;R2=702;R1=701;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: 19 rows from none: each read once, then the first.
    [Test]
    procedure OpenCard_NoRowBecomesNineteen_ReadsThemOnce()
    begin
        Initialize(0, 19, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;|before=none|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R4=204;R5=205;R6=206;R7=207;R8=208;R9=209;R10=210;R11=211;R12=212;R13=213;R14=214;R15=215;R16=216;R17=217;R18=218;R19=219;R1=201;|standing=0|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: 20 rows from none: each read once, then the first.
    [Test]
    procedure OpenCard_NoRowBecomesTwenty_ReadsThemOnce()
    begin
        Initialize(0, 20, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;|before=none|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R4=204;R5=205;R6=206;R7=207;R8=208;R9=209;R10=210;R11=211;R12=212;R13=213;R14=214;R15=215;R16=216;R17=217;R18=218;R19=219;R20=220;R1=201;|standing=0|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: 21 rows from none: rows 20 and 21 are read after the first.
    [Test]
    procedure OpenCard_NoRowBecomesTwentyOne_ReadsTheLastRowsToo()
    begin
        Initialize(0, 21, 1, false, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;|before=none|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R4=204;R5=205;R6=206;R7=207;R8=208;R9=209;R10=210;R11=211;R12=212;R13=213;R14=214;R15=215;R16=216;R17=217;R18=218;R19=219;R20=220;R1=201;R20=220;R21=221;|standing=0|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Next in the part after the rebuild, then another control set: the close reads row two.
    [Test]
    procedure OpenCard_NextAfterRebuildThenOtherSet_ReadsRowTwoAtClose()
    begin
        Initialize(1, 3, 1, false, false);
        MoveThenClose(false, 0);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|next=202|nextLog=|between=o;|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Next in the part after the rebuild, then an action: row two is read around the action and at the close.
    [Test]
    procedure OpenCard_NextAfterRebuildThenAction_ReadsRowTwoAtClose()
    begin
        Initialize(1, 3, 1, false, false);
        MoveThenClose(false, 1);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|next=202|nextLog=|between=R2=202;A;R2=202;R3=203;R2=202;R1=201;|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Next in the part after the rebuild, then an action that fills the part again: row two is read around the action and at the close.
    [Test]
    procedure OpenCard_NextAfterRebuildThenRefill_ReadsRowTwoAtClose()
    begin
        Initialize(1, 3, 1, false, false);
        MoveThenClose(false, 2);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|next=202|nextLog=|between=R2=202;F;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: standing on row two before the rebuild, then another control set: the close reads row two.
    [Test]
    procedure OpenCard_OnSecondRowThenOtherSet_ReadsRowTwoAtClose()
    begin
        Initialize(3, 3, 1, false, false);
        MoveThenClose(true, 0);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|beforeLog=|set=v;B2;b;/v;R2=202;R2=202;R3=203;R2=202;R1=201;|between=o;|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: standing on row two before the rebuild, then an action: row two is read around the action and at the close.
    [Test]
    procedure OpenCard_OnSecondRowThenAction_ReadsRowTwoAtClose()
    begin
        Initialize(3, 3, 1, false, false);
        MoveThenClose(true, 1);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|beforeLog=|set=v;B2;b;/v;R2=202;R2=202;R3=203;R2=202;R1=201;|between=R2=202;A;R2=202;R3=203;R2=202;R1=201;|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: standing on row two before the rebuild, then an action that fills the part again: row two is read around the action and at the close.
    [Test]
    procedure OpenCard_OnSecondRowThenRefill_ReadsRowTwoAtClose()
    begin
        Initialize(3, 3, 1, false, false);
        MoveThenClose(true, 2);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|beforeLog=|set=v;B2;b;/v;R2=202;R2=202;R3=203;R2=202;R1=201;|between=R2=202;F;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // Stood: the part stands on row two before the change; else it moves there after it. Between: 0 another control set,
    // 1 an action, 2 an action that fills the part again.
    local procedure MoveThenClose(Stood: Boolean; Between: Integer)
    var
        Card: TestPage "PAG VR Open Card";
    begin
        if not TryOpenOpen(Card) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        ReadOpen('before', Card, 0);
        if Stood then
            ReadOpen('to2', Card, 1);
        Note('beforeLog', Log.Take());
        if not TrySetOpen(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        if not Stood then begin
            ReadOpen('next', Card, 1);
            Note('nextLog', Log.Take());
        end;
        case Between of
            0:
                if not TrySetOther(Card) then
                    Note('betweenError', 'ERROR ' + GetLastErrorText());
            1:
                if not TryNothing(Card) then
                    Note('betweenError', 'ERROR ' + GetLastErrorText());
            2:
                if not TryRefill(Card) then
                    Note('betweenError', 'ERROR ' + GetLastErrorText());
        end;
        Note('between', Log.Take());
        if not TryCloseOpen(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    // CLAIM: the Many card, a further part with 3 rows asked: all three read, then the first.
    [Test]
    procedure Many_ThreeRowFurtherPartAsked_ReadsThreeRowsThenTheFirst()
    begin
        InitializeFull(2);
        Log.AskFurther('1', false);
        Log.FurtherRows(3);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;R1=101;R1=701;R2=702;R3=703;R1=701;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=201;R1=701;R2=702;R3=703;R1=701;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Many card, a further part with 20 rows asked: all twenty read, then the first.
    [Test]
    procedure Many_TwentyRowFurtherPartAsked_ReadsTwentyRowsThenTheFirst()
    begin
        InitializeFull(2);
        Log.AskFurther('1', false);
        Log.FurtherRows(20);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;R1=101;R1=701;R2=702;R3=703;R4=704;R5=705;R6=706;R7=707;R8=708;R9=709;R10=710;R11=711;R12=712;R13=713;R14=714;R15=715;R16=716;R17=717;R18=718;R19=719;R20=720;R1=701;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=201;R1=701;R2=702;R3=703;R4=704;R5=705;R6=706;R7=707;R8=708;R9=709;R10=710;R11=711;R12=712;R13=713;R14=714;R15=715;R16=716;R17=717;R18=718;R19=719;R20=720;R1=701;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Many card, a further part with 21 rows asked: twenty read, then the first; row 21 is not read.
    [Test]
    procedure Many_TwentyOneRowFurtherPartAsked_LeavesTheLastRowUnread()
    begin
        InitializeFull(2);
        Log.AskFurther('1', false);
        Log.FurtherRows(21);
        ManyOther();
        Assert.AreEqual('open=B1;b;B7;b;R1=101;R1=701;R2=702;R3=703;R4=704;R5=705;R6=706;R7=707;R8=708;R9=709;R10=710;R11=711;R12=712;R13=713;R14=714;R15=715;R16=716;R17=717;R18=718;R19=719;R20=720;R1=701;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=201;R1=701;R2=702;R3=703;R4=704;R5=705;R6=706;R7=707;R8=708;R9=709;R10=710;R11=711;R12=712;R13=713;R14=714;R15=715;R16=716;R17=717;R18=718;R19=719;R20=720;R1=701;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card, its empty second part asked to update and not written: only the rebuilt part is read; 201.
    [Test]
    procedure Full_EmptyOtherPartAsked_ReadsOnlyTheRebuiltPart()
    begin
        InitializeFull(2);
        Log.AskOtherPart(false);
        FullOther();
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=201;|first=201|firstLog=|other=none|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card, its filled second part asked to update and not written: the rebuilt row and then the second part''s row are read.
    [Test]
    procedure Full_FilledOtherPartAsked_ReadsBothParts()
    begin
        InitializeFull(2);
        Log.AskOtherPart(true);
        FullOther();
        Assert.AreEqual('open=B1;b;B7;b;R1=101;R1=701;|before=101|beforeLog=|set=v;B2;b;k;/v;R1=201;R1=701;|first=201|firstLog=|other=701|otherLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows, two Update(true): all are read again; 201.
    [Test]
    procedure OpenCard_ThreeRowsUpdateTrueTwice_RereadsThem()
    begin
        Initialize(3, 3, 2, true, false);
        OpenCard(true, false);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|standing=201|standingLog=|first=201|firstLog=|next=202|nextLog=|close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: on the third of three rows, two remain: the part goes to the first; 201; nothing is read at the close.
    [Test]
    procedure OpenCard_OnThirdRowThreeBecomeTwo_GoesToTheFirst()
    begin
        Initialize(3, 2, 1, false, false);
        RowCard(3);
        Assert.AreEqual('open=B1;b;R1=101;R2=102;R3=103;R1=101;|before=101|to2=102|to3=103|beforeLog=|set=v;B2;b;/v;R1=201;R2=202;R1=201;|standing=201|standingLog=|next=202|nextLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card, its empty card part with OnFindRecord and OnAfterGetCurrRecord asked to update; BC reads it again after the rebuilt part.
    [Test]
    procedure Full_EmptyInfoPartAsked_ReadsBothParts()
    begin
        InitializeFull(2);
        Log.AskInfoPart(false);
        Full(false, false, false);
        Assert.AreEqual('open=B1;b;R1=101;F=><;C0;C0;|before=101|beforeLog=|set=v;B2;b;i;/v;R1=201;F=><;C0;C0;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the Full card, its filled card part with OnFindRecord and OnAfterGetCurrRecord asked to update; BC reads it again after the rebuilt part.
    [Test]
    procedure Full_FilledInfoPartAsked_ReadsBothParts()
    begin
        InitializeFull(2);
        Log.AskInfoPart(true);
        Full(false, false, false);
        Assert.AreEqual('open=B1;b;R1=101;F=;C1;|before=101|beforeLog=|set=v;B2;b;i;/v;R1=201;F=;C1;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // The change on the Full card, then what each part shows.
    local procedure FullOther()
    var
        Card: TestPage "PAG VR Full Card";
        Value: Text;
    begin
        if not TryOpen(Card, false) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        Read('before', Card);
        Note('beforeLog', Log.Take());
        if not TrySet(Card, 2) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        Read('first', Card);
        Note('firstLog', Log.Take());
        if TryReadOther(Card, Value) then
            Note('other', Value)
        else
            Note('other', 'ERROR ' + GetLastErrorText());
        Note('otherLog', Log.Take());
        if not TryClose(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    local procedure ManyOther()
    var
        Card: TestPage "PAG VR Many Card";
        Value: Text;
    begin
        if not ManyTryOpen(Card, false) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        ManyRead('before', Card);
        Note('beforeLog', Log.Take());
        if not ManyTrySet(Card, 2) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        ManyRead('first', Card);
        Note('firstLog', Log.Take());
        if ManyTryReadOther(Card, Value) then
            Note('other', Value)
        else
            Note('other', 'ERROR ' + GetLastErrorText());
        Note('otherLog', Log.Take());
        if not ManyTryClose(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    [TryFunction]
    local procedure ManyTryOpen(var Card: TestPage "PAG VR Many Card"; RunVariable: Boolean)
    var
        Head: Record "PAG VR Head";
        CardPage: Page "PAG VR Many Card";
    begin
        if not RunVariable then begin
            Card.OpenEdit();
            exit;
        end;
        Head.SetRange("No.", 'H1');
        Head.FindFirst();
        CardPage.SetTableView(Head);
        CardPage.SetRecord(Head);
        Card.Trap();
        CardPage.Run();
    end;

    local procedure ManyRead(Name: Text; var Card: TestPage "PAG VR Many Card")
    var
        Value: Text;
    begin
        if ManyTryRead(Card, Value) then
            Note(Name, Value)
        else
            Note(Name, 'ERROR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure ManyTrySet(var Card: TestPage "PAG VR Many Card"; Factor: Integer)
    begin
        Card.Factor.SetValue(Factor);
    end;

    [TryFunction]
    local procedure ManyTryReadOther(var Card: TestPage "PAG VR Many Card"; var Value: Text)
    begin
        Value := 'none';
        if Card.Other.First() then
            Value := Card.Other.Figure.Value();
    end;

    [TryFunction]
    local procedure ManyTryClose(var Card: TestPage "PAG VR Many Card")
    begin
        Card.Close();
    end;

    [TryFunction]
    local procedure ManyTryRead(var Card: TestPage "PAG VR Many Card"; var Value: Text)
    begin
        Value := 'none';
        if Card.Lines.First() then
            Value := Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TryReadOther(var Card: TestPage "PAG VR Full Card"; var Value: Text)
    begin
        Value := 'none';
        if Card.Other.First() then
            Value := Card.Other.Figure.Value();
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Trace += Name + '=' + Value + '|';
    end;

    local procedure OpenCard(ReadBefore: Boolean; SecondRow: Boolean)
    var
        Card: TestPage "PAG VR Open Card";
    begin
        if not TryOpenOpen(Card) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        if ReadBefore then begin
            ReadOpen('before', Card, 0);
            if SecondRow then
                ReadOpen('beforeNext', Card, 1);
            Note('beforeLog', Log.Take());
        end;
        if not TrySetOpen(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        // What the part shows with no move first
        ReadOpen('standing', Card, 2);
        Note('standingLog', Log.Take());
        ReadOpen('first', Card, 0);
        Note('firstLog', Log.Take());
        ReadOpen('next', Card, 1);
        Note('nextLog', Log.Take());
        if not TryCloseOpen(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    // Move: 0 First, 1 Next, 2 none.
    local procedure ReadOpen(Name: Text; var Card: TestPage "PAG VR Open Card"; Move: Integer)
    var
        Value: Text;
    begin
        if TryReadOpen(Card, Move, Value) then
            Note(Name, Value)
        else
            Note(Name, 'ERROR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryReadOpen(var Card: TestPage "PAG VR Open Card"; Move: Integer; var Value: Text)
    begin
        Value := 'none';
        case Move of
            0:
                if not Card.Lines.First() then
                    exit;
            1:
                if not Card.Lines.Next() then
                    exit;
        end;
        Value := Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TrySetOpen(var Card: TestPage "PAG VR Open Card")
    begin
        Card.Factor.SetValue(2);
    end;

    [TryFunction]
    local procedure TryCloseOpen(var Card: TestPage "PAG VR Open Card")
    begin
        Card.Close();
    end;

    [TryFunction]
    local procedure TryOpenOpen(var Card: TestPage "PAG VR Open Card")
    begin
        Card.OpenEdit();
    end;

    local procedure CurrentCard(ReadBefore: Boolean; SecondRow: Boolean)
    var
        Card: TestPage "PAG VR Current Card";
    begin
        if not TryOpenCurrent(Card) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        if ReadBefore then begin
            ReadCurrent('before', Card, 0);
            if SecondRow then
                ReadCurrent('beforeNext', Card, 1);
            Note('beforeLog', Log.Take());
        end;
        if not TrySetCurrent(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        // What the part shows with no move first
        ReadCurrent('standing', Card, 2);
        Note('standingLog', Log.Take());
        ReadCurrent('first', Card, 0);
        Note('firstLog', Log.Take());
        ReadCurrent('next', Card, 1);
        Note('nextLog', Log.Take());
        if not TryCloseCurrent(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    // Move: 0 First, 1 Next, 2 none.
    local procedure ReadCurrent(Name: Text; var Card: TestPage "PAG VR Current Card"; Move: Integer)
    var
        Value: Text;
    begin
        if TryReadCurrent(Card, Move, Value) then
            Note(Name, Value)
        else
            Note(Name, 'ERROR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryReadCurrent(var Card: TestPage "PAG VR Current Card"; Move: Integer; var Value: Text)
    begin
        Value := 'none';
        case Move of
            0:
                if not Card.Lines.First() then
                    exit;
            1:
                if not Card.Lines.Next() then
                    exit;
        end;
        Value := Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TrySetCurrent(var Card: TestPage "PAG VR Current Card")
    begin
        Card.Factor.SetValue(2);
    end;

    [TryFunction]
    local procedure TryCloseCurrent(var Card: TestPage "PAG VR Current Card")
    begin
        Card.Close();
    end;

    [TryFunction]
    local procedure TryOpenCurrent(var Card: TestPage "PAG VR Current Card")
    begin
        Card.OpenEdit();
    end;

    local procedure LinkedCard(ReadBefore: Boolean; SecondRow: Boolean; Trapped: Boolean)
    var
        Card: TestPage "PAG VR Linked Card";
    begin
        if not TryOpenLinked(Card, Trapped) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        if ReadBefore then begin
            ReadLinked('before', Card, 0);
            if SecondRow then
                ReadLinked('beforeNext', Card, 1);
            Note('beforeLog', Log.Take());
        end;
        if not TrySetLinked(Card) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        // What the part shows with no move first
        ReadLinked('standing', Card, 2);
        Note('standingLog', Log.Take());
        ReadLinked('first', Card, 0);
        Note('firstLog', Log.Take());
        ReadLinked('next', Card, 1);
        Note('nextLog', Log.Take());
        if not TryCloseLinked(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    // Move: 0 First, 1 Next, 2 none.
    local procedure ReadLinked(Name: Text; var Card: TestPage "PAG VR Linked Card"; Move: Integer)
    var
        Value: Text;
    begin
        if TryReadLinked(Card, Move, Value) then
            Note(Name, Value)
        else
            Note(Name, 'ERROR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryReadLinked(var Card: TestPage "PAG VR Linked Card"; Move: Integer; var Value: Text)
    begin
        Value := 'none';
        case Move of
            0:
                if not Card.Lines.First() then
                    exit;
            1:
                if not Card.Lines.Next() then
                    exit;
        end;
        Value := Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TrySetLinked(var Card: TestPage "PAG VR Linked Card")
    begin
        Card.Factor.SetValue(2);
    end;

    [TryFunction]
    local procedure TryCloseLinked(var Card: TestPage "PAG VR Linked Card")
    begin
        Card.Close();
    end;

    [TryFunction]
    local procedure TryOpenLinked(var Card: TestPage "PAG VR Linked Card"; Trapped: Boolean)
    var
        Head: Record "PAG VR Head";
    begin
        if not Trapped then begin
            Card.OpenEdit();
            exit;
        end;
        Head.Get('H1');
        Card.Trap();
        Page.Run(Page::"PAG VR Linked Card", Head);
    end;
    // The shape of the reported page.

    local procedure InitializeFull(Asks: Integer)
    var
        Head: Record "PAG VR Head";
    begin
        Trace := '';
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.Start(1, 1, Asks, false, false);
    end;

    // CLAIM: extended linked part beside an empty part, OpenEdit, two Update(false): 201.
    [Test]
    procedure Full_OpenEdit_RereadsTheNewRow()
    begin
        InitializeFull(2);
        Full(false, false, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the same, opened by a page variable with SetTableView and SetRecord, trapped: 201.
    [Test]
    procedure Full_RunVariable_RereadsTheNewRow()
    begin
        InitializeFull(2);
        Full(true, false, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the same with no CurrPage.Update: 201.
    [Test]
    procedure Full_RunVariableNoUpdate_RereadsTheNewRow()
    begin
        InitializeFull(0);
        Full(true, false, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: a host action that changes nothing runs before the change (the part's row is read with it): 201.
    [Test]
    procedure Full_ActionBeforeSet_RereadsTheNewRow()
    begin
        InitializeFull(2);
        Full(true, true, false);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|action=A;R1=101;|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the control set twice: 201, then 301.
    [Test]
    procedure Full_SetTwice_RereadsTheNewRowEachTime()
    begin
        InitializeFull(2);
        Full(true, false, true);
        Assert.AreEqual('open=B1;b;R1=101;|before=101|beforeLog=|set=v;B2;b;/v;R1=201;|standing=201|standingLog=|first=201|firstLog=|set2=v;B3;b;/v;R1=301;|second=301|secondLog=|close=|', Trace, 'values and trigger calls');
    end;

    local procedure Full(RunVariable: Boolean; ActionBefore: Boolean; Twice: Boolean)
    var
        Card: TestPage "PAG VR Full Card";
        Value: Text;
    begin
        if not TryOpen(Card, RunVariable) then
            Note('openError', 'ERROR ' + GetLastErrorText());
        Note('open', Log.Take());
        Read('before', Card);
        Note('beforeLog', Log.Take());
        if ActionBefore then begin
            if not TryAction(Card) then
                Note('actionError', 'ERROR ' + GetLastErrorText());
            Note('action', Log.Take());
        end;
        if not TrySet(Card, 2) then
            Note('setError', 'ERROR ' + GetLastErrorText());
        Note('set', Log.Take());
        // What the part shows with no move first
        if TryStanding(Card, Value) then
            Note('standing', Value)
        else
            Note('standing', 'ERROR ' + GetLastErrorText());
        Note('standingLog', Log.Take());
        Read('first', Card);
        Note('firstLog', Log.Take());
        if Twice then begin
            if not TrySet(Card, 3) then
                Note('set2Error', 'ERROR ' + GetLastErrorText());
            Note('set2', Log.Take());
            Read('second', Card);
            Note('secondLog', Log.Take());
        end;
        if not TryClose(Card) then
            Note('closeError', 'ERROR ' + GetLastErrorText());
        Note('close', Log.Take());
    end;

    local procedure Read(Name: Text; var Card: TestPage "PAG VR Full Card")
    var
        Value: Text;
    begin
        if TryRead(Card, Value) then
            Note(Name, Value)
        else
            Note(Name, 'ERROR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryStanding(var Card: TestPage "PAG VR Full Card"; var Value: Text)
    begin
        Value := Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TryRead(var Card: TestPage "PAG VR Full Card"; var Value: Text)
    begin
        Value := 'none';
        if Card.Lines.First() then
            Value := Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TrySet(var Card: TestPage "PAG VR Full Card"; Factor: Integer)
    begin
        Card.Factor.SetValue(Factor);
    end;

    [TryFunction]
    local procedure TryAction(var Card: TestPage "PAG VR Full Card")
    begin
        Card.Nothing.Invoke();
    end;

    [TryFunction]
    local procedure TryClose(var Card: TestPage "PAG VR Full Card")
    begin
        Card.Close();
    end;

    [TryFunction]
    local procedure TryOpen(var Card: TestPage "PAG VR Full Card"; RunVariable: Boolean)
    var
        Head: Record "PAG VR Head";
        CardPage: Page "PAG VR Full Card";
    begin
        if not RunVariable then begin
            Card.OpenEdit();
            exit;
        end;
        Head.SetRange("No.", 'H1');
        Head.FindFirst();
        CardPage.SetTableView(Head);
        CardPage.SetRecord(Head);
        Card.Trap();
        CardPage.Run();
    end;
}
