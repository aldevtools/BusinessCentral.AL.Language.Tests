// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 68642 and 68643, codeunits 68601 and 68602, pages 68520 to 68524
// local object: the measured shape is a Card host whose control over a page variable calls, in its OnValidate, a procedure of a
//   ListPart over a temporary table that fills the table again; the part has OnAfterGetRecord and no OnFindRecord,
//   OnNextRecord or OnAfterGetCurrRecord.
// Probe (al-runner issue 12354), observe round: every test ends in Observer.Finish().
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
page 68520 "PAG VR Plain Part"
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

    procedure Build(HeadNo: Code[10]; NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        if not (Log.KeepsRows() and not Rec.IsEmpty()) then begin
            Rec.DeleteAll();
            for i := 1 to Log.Rows() do begin
                Rec.Init();
                Rec."Head No." := HeadNo;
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

// The same part with a SourceTableView, no insert and no delete, shown through a SubPageLink.
page 68521 "PAG VR Linked Part"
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

    procedure Build(HeadNo: Code[10]; NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        if not (Log.KeepsRows() and not Rec.IsEmpty()) then begin
            Rec.DeleteAll();
            for i := 1 to Log.Rows() do begin
                Rec.Init();
                Rec."Head No." := HeadNo;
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
page 68522 "PAG VR Open Card"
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
                    CurrPage.Lines.Page.Build(Rec."No.", Factor);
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
        CurrPage.Lines.Page.Build(Rec."No.", Factor);
    end;
}

// Fills its part in OnAfterGetCurrRecord and in the control's OnValidate.
page 68523 "PAG VR Current Card"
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
                    CurrPage.Lines.Page.Build(Rec."No.", Factor);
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
        CurrPage.Lines.Page.Build(Rec."No.", Factor);
    end;
}

// As the Current Card, with the linked part.
page 68524 "PAG VR Linked Card"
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
                    CurrPage.Lines.Page.Build(Rec."No.", Factor);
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
        CurrPage.Lines.Page.Build(Rec."No.", Factor);
    end;
}

codeunit 68602 "PAG VR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG VR Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; LaterRows: Integer; Asks: Integer; Saves: Boolean; Keeps: Boolean)
    var
        Head: Record "PAG VR Head";
    begin
        Clear(Observer);
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.Start(Rows, LaterRows, Asks, Saves, Keeps);
    end;

    // CLAIM: Card, fill at open, rows read before, one Update(false).
    [Test]
    procedure OpenCard_ReadSetRead_OneUpdate()
    begin
        Initialize(1, 1, 1, false, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: Card, fill at open, no read before the change, one Update(false).
    [Test]
    procedure OpenCard_SetRead_OneUpdate()
    begin
        Initialize(1, 1, 1, false, false);
        OpenCard(false, false);
        Observer.Finish();
    end;

    // CLAIM: no CurrPage.Update.
    [Test]
    procedure OpenCard_ReadSetRead_NoUpdate()
    begin
        Initialize(1, 1, 0, false, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: two Update(false).
    [Test]
    procedure OpenCard_ReadSetRead_TwoUpdates()
    begin
        Initialize(1, 1, 2, false, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: one Update(true).
    [Test]
    procedure OpenCard_ReadSetRead_UpdateTrue()
    begin
        Initialize(1, 1, 1, true, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: the rows are kept, only the part's variable changes.
    [Test]
    procedure OpenCard_ReadSetRead_RowsKept()
    begin
        Initialize(1, 1, 1, false, true);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: rows kept and no CurrPage.Update.
    [Test]
    procedure OpenCard_ReadSetRead_RowsKeptNoUpdate()
    begin
        Initialize(1, 1, 0, false, true);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: three rows, the test stands on the second before the change.
    [Test]
    procedure OpenCard_SecondRow_ThreeRows()
    begin
        Initialize(3, 3, 1, false, false);
        OpenCard(true, true);
        Observer.Finish();
    end;

    // CLAIM: one row becomes three.
    [Test]
    procedure OpenCard_ReadSetRead_OneRowToThree()
    begin
        Initialize(1, 3, 1, false, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: one row becomes none.
    [Test]
    procedure OpenCard_ReadSetRead_OneRowToNone()
    begin
        Initialize(1, 0, 1, false, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: fill in OnAfterGetCurrRecord, one Update(false).
    [Test]
    procedure CurrentCard_ReadSetRead_OneUpdate()
    begin
        Initialize(1, 1, 1, false, false);
        CurrentCard();
        Observer.Finish();
    end;

    // CLAIM: linked part, two Update(false).
    [Test]
    procedure LinkedCard_ReadSetRead_TwoUpdates()
    begin
        Initialize(1, 1, 2, false, false);
        LinkedCard(false);
        Observer.Finish();
    end;

    // CLAIM: linked part, one Update(false).
    [Test]
    procedure LinkedCard_ReadSetRead_OneUpdate()
    begin
        Initialize(1, 1, 1, false, false);
        LinkedCard(false);
        Observer.Finish();
    end;

    // CLAIM: linked part, no CurrPage.Update.
    [Test]
    procedure LinkedCard_ReadSetRead_NoUpdate()
    begin
        Initialize(1, 1, 0, false, false);
        LinkedCard(false);
        Observer.Finish();
    end;

    // CLAIM: linked part, TestPage.Trap with Page.Run, two Update(false).
    [Test]
    procedure LinkedCard_Trap_TwoUpdates()
    begin
        Initialize(1, 1, 2, false, false);
        LinkedCard(true);
        Observer.Finish();
    end;

    local procedure OpenCard(ReadBefore: Boolean; SecondRow: Boolean)
    var
        Card: TestPage "PAG VR Open Card";
    begin
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        if ReadBefore then begin
            Observer.Observe('before', ReadOpen(Card));
            if SecondRow then
                Observer.Observe('beforeNext', NextOpen(Card));
            Observer.Observe('beforeLog', Log.Take());
        end;
        Card.Factor.SetValue(2);
        Observer.Observe('set', Log.Take());
        if SecondRow then
            Observer.Observe('standing', StandingOpen(Card));
        Observer.Observe('standingLog', Log.Take());
        Observer.Observe('first', ReadOpen(Card));
        Observer.Observe('firstLog', Log.Take());
        Observer.Observe('next', NextOpen(Card));
        Observer.Observe('nextLog', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
    end;

    local procedure ReadOpen(var Card: TestPage "PAG VR Open Card"): Text
    begin
        if not Card.Lines.First() then
            exit('none');
        exit(Card.Lines.Figure.Value());
    end;

    local procedure NextOpen(var Card: TestPage "PAG VR Open Card"): Text
    begin
        if not Card.Lines.Next() then
            exit('none');
        exit(Card.Lines.Figure.Value());
    end;

    local procedure StandingOpen(var Card: TestPage "PAG VR Open Card"): Text
    begin
        exit(Card.Lines.Figure.Value());
    end;

    local procedure CurrentCard()
    var
        Card: TestPage "PAG VR Current Card";
        Value: Text;
    begin
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Value := 'none';
        if Card.Lines.First() then
            Value := Card.Lines.Figure.Value();
        Observer.Observe('before', Value);
        Observer.Observe('beforeLog', Log.Take());
        Card.Factor.SetValue(2);
        Observer.Observe('set', Log.Take());
        Value := 'none';
        if Card.Lines.First() then
            Value := Card.Lines.Figure.Value();
        Observer.Observe('first', Value);
        Observer.Observe('firstLog', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
    end;

    local procedure LinkedCard(Trapped: Boolean)
    var
        Head: Record "PAG VR Head";
        Card: TestPage "PAG VR Linked Card";
        Value: Text;
    begin
        if Trapped then begin
            Head.Get('H1');
            Card.Trap();
            Page.Run(Page::"PAG VR Linked Card", Head);
        end else
            Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Value := 'none';
        if Card.Lines.First() then
            Value := Card.Lines.Figure.Value();
        Observer.Observe('before', Value);
        Observer.Observe('beforeLog', Log.Take());
        Card.Factor.SetValue(2);
        Observer.Observe('set', Log.Take());
        Value := 'none';
        if Card.Lines.First() then
            Value := Card.Lines.Figure.Value();
        Observer.Observe('first', Value);
        Observer.Observe('firstLog', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
    end;
}
