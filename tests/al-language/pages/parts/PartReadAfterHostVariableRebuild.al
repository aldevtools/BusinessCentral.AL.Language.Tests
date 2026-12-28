// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 68642 and 68643, codeunits 68601 and 68602, pages 68520 to 68524
// local object: the measured shape is a Card host whose control over a page variable calls, in its OnValidate, a procedure of a
//   ListPart over a temporary table that fills the table again; the part has OnAfterGetRecord and no OnFindRecord,
//   OnNextRecord or OnAfterGetCurrRecord.
// Probe (al-runner issue 12354), observe round: every test ends in Observer.Finish().
// The linked part differs from the plain one in four facts measured as one bundle (the shape of the reported page):
// SubPageLink, SourceTableView, InsertAllowed = false and DeleteAllowed = false.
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

    // CLAIM: the rows are kept, only the part variable changes.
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

    // CLAIM: three rows, the test stays on the first.
    [Test]
    procedure OpenCard_FirstRow_ThreeRows()
    begin
        Initialize(3, 3, 1, false, false);
        OpenCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: three rows, the test stands on the second.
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

    // CLAIM: fill in OnAfterGetCurrRecord, no CurrPage.Update.
    [Test]
    procedure CurrentCard_ReadSetRead_NoUpdate()
    begin
        Initialize(1, 1, 0, false, false);
        CurrentCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: fill in OnAfterGetCurrRecord, one Update(false).
    [Test]
    procedure CurrentCard_ReadSetRead_OneUpdate()
    begin
        Initialize(1, 1, 1, false, false);
        CurrentCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: fill in OnAfterGetCurrRecord, two Update(false).
    [Test]
    procedure CurrentCard_ReadSetRead_TwoUpdates()
    begin
        Initialize(1, 1, 2, false, false);
        CurrentCard(true, false);
        Observer.Finish();
    end;

    // CLAIM: linked part, no CurrPage.Update.
    [Test]
    procedure LinkedCard_ReadSetRead_NoUpdate()
    begin
        Initialize(1, 1, 0, false, false);
        LinkedCard(true, false, false);
        Observer.Finish();
    end;

    // CLAIM: linked part, one Update(false).
    [Test]
    procedure LinkedCard_ReadSetRead_OneUpdate()
    begin
        Initialize(1, 1, 1, false, false);
        LinkedCard(true, false, false);
        Observer.Finish();
    end;

    // CLAIM: linked part, two Update(false).
    [Test]
    procedure LinkedCard_ReadSetRead_TwoUpdates()
    begin
        Initialize(1, 1, 2, false, false);
        LinkedCard(true, false, false);
        Observer.Finish();
    end;

    // CLAIM: linked part, TestPage.Trap with Page.Run, two Update(false).
    [Test]
    procedure LinkedCard_Trap_TwoUpdates()
    begin
        Initialize(1, 1, 2, false, false);
        LinkedCard(true, false, true);
        Observer.Finish();
    end;

    local procedure OpenCard(ReadBefore: Boolean; SecondRow: Boolean)
    var
        Card: TestPage "PAG VR Open Card";
    begin
        if not TryOpenOpen(Card) then
            Observer.ObserveError('openError');
        Observer.Observe('open', Log.Take());
        if ReadBefore then begin
            ReadOpen('before', Card, 0);
            if SecondRow then
                ReadOpen('beforeNext', Card, 1);
            Observer.Observe('beforeLog', Log.Take());
        end;
        if not TrySetOpen(Card) then
            Observer.ObserveError('setError');
        Observer.Observe('set', Log.Take());
        // What the part shows with no move first
        ReadOpen('standing', Card, 2);
        Observer.Observe('standingLog', Log.Take());
        ReadOpen('first', Card, 0);
        Observer.Observe('firstLog', Log.Take());
        ReadOpen('next', Card, 1);
        Observer.Observe('nextLog', Log.Take());
        if not TryCloseOpen(Card) then
            Observer.ObserveError('closeError');
        Observer.Observe('close', Log.Take());
    end;

    // Move: 0 First, 1 Next, 2 none.
    local procedure ReadOpen(Name: Text; var Card: TestPage "PAG VR Open Card"; Move: Integer)
    var
        Value: Text;
    begin
        if TryReadOpen(Card, Move, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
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
            Observer.ObserveError('openError');
        Observer.Observe('open', Log.Take());
        if ReadBefore then begin
            ReadCurrent('before', Card, 0);
            if SecondRow then
                ReadCurrent('beforeNext', Card, 1);
            Observer.Observe('beforeLog', Log.Take());
        end;
        if not TrySetCurrent(Card) then
            Observer.ObserveError('setError');
        Observer.Observe('set', Log.Take());
        // What the part shows with no move first
        ReadCurrent('standing', Card, 2);
        Observer.Observe('standingLog', Log.Take());
        ReadCurrent('first', Card, 0);
        Observer.Observe('firstLog', Log.Take());
        ReadCurrent('next', Card, 1);
        Observer.Observe('nextLog', Log.Take());
        if not TryCloseCurrent(Card) then
            Observer.ObserveError('closeError');
        Observer.Observe('close', Log.Take());
    end;

    // Move: 0 First, 1 Next, 2 none.
    local procedure ReadCurrent(Name: Text; var Card: TestPage "PAG VR Current Card"; Move: Integer)
    var
        Value: Text;
    begin
        if TryReadCurrent(Card, Move, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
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
            Observer.ObserveError('openError');
        Observer.Observe('open', Log.Take());
        if ReadBefore then begin
            ReadLinked('before', Card, 0);
            if SecondRow then
                ReadLinked('beforeNext', Card, 1);
            Observer.Observe('beforeLog', Log.Take());
        end;
        if not TrySetLinked(Card) then
            Observer.ObserveError('setError');
        Observer.Observe('set', Log.Take());
        // What the part shows with no move first
        ReadLinked('standing', Card, 2);
        Observer.Observe('standingLog', Log.Take());
        ReadLinked('first', Card, 0);
        Observer.Observe('firstLog', Log.Take());
        ReadLinked('next', Card, 1);
        Observer.Observe('nextLog', Log.Take());
        if not TryCloseLinked(Card) then
            Observer.ObserveError('closeError');
        Observer.Observe('close', Log.Take());
    end;

    // Move: 0 First, 1 Next, 2 none.
    local procedure ReadLinked(Name: Text; var Card: TestPage "PAG VR Linked Card"; Move: Integer)
    var
        Value: Text;
    begin
        if TryReadLinked(Card, Move, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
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
}
