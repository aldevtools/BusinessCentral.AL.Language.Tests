// When a part reads its rows again after the code behind a host control changed several rows of the part's table.
// Each test logs the part's OnAfterGetRecord (r) and OnAfterGetCurrRecord (c) during one SetValue on the host.
// Measured: row writes are followed one by one up to five; six or more, or a ModifyAll or DeleteAll, give one full read.
// A part with a descending or filtered SourceTableView follows the same rule. An action and CurrPage.Update(false) give
// one full read. A validate that ends with an error reads nothing.
// Not measured: other company, Truncate, SubPageView, more than 40 rows, Worksheet and ListPlus hosts, SaveRecord,
// what is read after a validate that ended with an error.
// local object: the parts' triggers log each read, and the tests commit.

table 65710 "LT PRW Head"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Cmd; Code[20])
        {
            trigger OnValidate()
            var
                Ops: Codeunit "LT PRW Ops";
            begin
                Ops.Run("No.", Cmd);
            end;
        }
        field(3; "Cmd Sub"; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65711 "LT PRW Line"
{
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; G; Code[20]) { }
    }
    keys { key(PK; "Head No.", Book) { Clustered = true; } }
}

table 65712 "LT PRW Other"
{
    fields
    {
        field(1; No; Integer) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

codeunit 65993 "LT PRW Log"
{
    SingleInstance = true;

    var
        T: TextBuilder;

    procedure Add(S: Text)
    begin
        T.Append(S + ';');
    end;

    procedure Take() R: Text
    begin
        R := T.ToText();
        T.Clear();
    end;
}

codeunit 65994 "LT PRW Fail One"
{
    trigger OnRun()
    var
        Line: Record "LT PRW Line";
    begin
        Line.Get('H1', 'B02');
        Line.G := 'ROLLED';
        Line.Modify();
        Error('rolled back');
    end;
}

codeunit 65712 "LT PRW Ops"
{
    procedure Run(HeadNo: Code[20]; Cmd: Text)
    var
        Line: Record "LT PRW Line";
        Temp: Record "LT PRW Line" temporary;
        Other: Record "LT PRW Other";
        I: Integer;
    begin
        Line.SetRange("Head No.", HeadNo);
        case Cmd of
            'NONE', 'SUBCMD':
                ;
            'LOOP':
                if Line.FindSet() then
                    repeat
                        Line.G := 'NEW';
                        Line.Modify();
                    until Line.Next() = 0;
            'TWICE':
                begin
                    Change(HeadNo, 'B01', 'TMP');
                    Change(HeadNo, 'B01', 'NEW');
                end;
            'TWICE2':
                begin
                    Change(HeadNo, 'B02', 'TMP');
                    Change(HeadNo, 'B02', 'NEW');
                end;
            'REVERT':
                begin
                    Change(HeadNo, 'B02', 'TMP');
                    Change(HeadNo, 'B02', 'OLD');
                end;
            'M1B':
                Change(HeadNo, 'B02', 'NEW');
            'HIDE3':
                Change(HeadNo, 'B03', 'HIDE');
            'M12':
                begin
                    Change(HeadNo, 'B01', 'NEW');
                    Change(HeadNo, 'B02', 'NEW');
                end;
            'M21':
                begin
                    Change(HeadNo, 'B02', 'NEW');
                    Change(HeadNo, 'B01', 'NEW');
                end;
            'M23':
                begin
                    Change(HeadNo, 'B02', 'NEW');
                    Change(HeadNo, 'B03', 'NEW');
                end;
            'MSAME':
                begin
                    Change(HeadNo, 'B01', 'OLD');
                    Change(HeadNo, 'B02', 'OLD');
                end;
            'MMA':
                begin
                    Change(HeadNo, 'B01', 'TMP');
                    Line.ModifyAll(G, 'NEW');
                end;
            'MAM':
                begin
                    Line.ModifyAll(G, 'NEW');
                    Change(HeadNo, 'B01', 'NEW2');
                end;
            'MAEMPTY':
                begin
                    Line.SetRange(Book, 'ZZZ');
                    Line.ModifyAll(G, 'NEW');
                end;
            'DAINS':
                begin
                    Line.DeleteAll();
                    Add(HeadNo, 'B01');
                    Add(HeadNo, 'B02');
                    Add(HeadNo, 'B03');
                end;
            'DEL1':
                Remove(HeadNo, 'B01');
            'DEL12':
                begin
                    Remove(HeadNo, 'B01');
                    Remove(HeadNo, 'B02');
                end;
            'DEL23':
                begin
                    Remove(HeadNo, 'B02');
                    Remove(HeadNo, 'B03');
                end;
            'T5':
                for I := 1 to 5 do
                    Change(HeadNo, 'B02', 'N' + Format(I));
            'T6':
                for I := 1 to 6 do
                    Change(HeadNo, 'B02', 'N' + Format(I));
            'W5':
                for I := 1 to 5 do
                    Change(HeadNo, BookOf(I), 'NEW');
            'W6':
                for I := 1 to 6 do
                    Change(HeadNo, BookOf(I), 'NEW');
            'I5':
                for I := 1 to 5 do
                    Add(HeadNo, 'C' + BookOf(I));
            'I6':
                for I := 1 to 6 do
                    Add(HeadNo, 'C' + BookOf(I));
            'O30':
                begin
                    Other.DeleteAll();
                    for I := 1 to 30 do begin
                        Other.No := I;
                        Other.Insert();
                    end;
                    Change(HeadNo, 'B01', 'NEW');
                    Change(HeadNo, 'B02', 'NEW');
                end;
            'TMP30':
                begin
                    for I := 1 to 30 do begin
                        Temp."Head No." := HeadNo;
                        Temp.Book := BookOf(I);
                        Temp.Insert();
                    end;
                    Change(HeadNo, 'B01', 'NEW');
                    Change(HeadNo, 'B02', 'NEW');
                end;
            'REF12':
                begin
                    ChangeByRef(HeadNo, 'B01');
                    ChangeByRef(HeadNo, 'B02');
                end;
            'RBM1':
                if not Codeunit.Run(Codeunit::"LT PRW Fail One") then;
            'RB1W5':
                begin
                    if not Codeunit.Run(Codeunit::"LT PRW Fail One") then;
                    for I := 1 to 5 do
                        Change(HeadNo, BookOf(I), 'NEW');
                end;
            else
                Error('unknown command %1', Cmd);
        end;
    end;

    procedure BookOf(I: Integer): Code[10]
    begin
        if I < 10 then
            exit('B0' + Format(I));
        exit('B' + Format(I));
    end;

    procedure Change(HeadNo: Code[20]; Book: Code[10]; G: Code[20])
    var
        Line: Record "LT PRW Line";
    begin
        if not Line.Get(HeadNo, Book) then
            exit;
        Line.G := G;
        Line.Modify();
    end;

    local procedure ChangeByRef(HeadNo: Code[20]; Book: Code[10])
    var
        Line: Record "LT PRW Line";
        Ref: RecordRef;
    begin
        Line.Get(HeadNo, Book);
        Ref.GetTable(Line);
        Ref.Field(3).Value := 'NEW';
        Ref.Modify();
    end;

    local procedure Add(HeadNo: Code[20]; Book: Code[10])
    var
        Line: Record "LT PRW Line";
    begin
        Line."Head No." := HeadNo;
        Line.Book := Book;
        Line.G := 'INS';
        Line.Insert();
    end;

    local procedure Remove(HeadNo: Code[20]; Book: Code[10])
    var
        Line: Record "LT PRW Line";
    begin
        if Line.Get(HeadNo, Book) then
            Line.Delete();
    end;
}

codeunit 65713 "LT PRW Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT PRW Head", 'OnAfterValidateEvent', 'Cmd Sub', false, false)]
    local procedure OnCmdSub(var Rec: Record "LT PRW Head")
    var
        Ops: Codeunit "LT PRW Ops";
    begin
        Ops.Run(Rec."No.", Rec."Cmd Sub");
    end;
}

page 65981 "LT PRW Desc Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Line";
    SourceTableView = sorting("Head No.", Book) order(descending);
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field(G; Rec.G) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('c' + Rec.Book);
    end;
}

page 65983 "LT PRW Desc Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Cmd; Rec.Cmd) { }
            }
            part(Lines; "LT PRW Desc Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

page 65985 "LT PRW Filt Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Line";
    SourceTableView = where(G = filter(<> 'HIDE'));
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field(G; Rec.G) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('c' + Rec.Book);
    end;
}

page 65986 "LT PRW Filt Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Cmd; Rec.Cmd) { }
            }
            part(Lines; "LT PRW Filt Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

page 65987 "LT PRW Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field(G; Rec.G) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('c' + Rec.Book);
    end;
}

page 65988 "LT PRW Card Lines"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Line";
    layout
    {
        area(Content)
        {
            field(Book; Rec.Book) { }
            field(G; Rec.G) { }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('c' + Rec.Book);
    end;
}

page 65989 "LT PRW Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgCmd; PgCmdValue)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRW Ops";
                    begin
                        Ops.Run(Rec."No.", PgCmdValue);
                    end;
                }
                field(UpdCmd; PgCmdValue)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRW Ops";
                    begin
                        Ops.Run(Rec."No.", PgCmdValue);
                        CurrPage.Update(false);
                    end;
                }
                field(FailCmd; PgCmdValue)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRW Ops";
                    begin
                        Ops.Run(Rec."No.", PgCmdValue);
                        Error('refused');
                    end;
                }
            }
            part(Lines; "LT PRW Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ActNone)
            {
                trigger OnAction()
                begin
                end;
            }
            action(ActLoop)
            {
                trigger OnAction()
                var
                    Ops: Codeunit "LT PRW Ops";
                begin
                    Ops.Run(Rec."No.", 'LOOP');
                end;
            }
        }
    }

    var
        PgCmdValue: Text;
}

page 65990 "LT PRW Card CP"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRW Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Cmd; Rec.Cmd) { }
            }
            part(Lines; "LT PRW Card Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

codeunit 65714 "LT PRW Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PRW Log";
        Full3Tok: Label 'rB01;rB02;rB03;rB01;rB01;cB01;', Locked = true;
        Full20Tok: Label 'rB01;rB02;rB03;rB04;rB05;rB06;rB07;rB08;rB09;rB10;rB11;rB12;rB13;rB14;rB15;rB16;rB17;rB18;rB19;rB20;rB01;rB01;cB01;', Locked = true;
        Full8Tok: Label 'rB01;rB02;rB03;rB04;rB05;rB06;rB07;rB08;rB01;rB01;cB01;', Locked = true;
        LoopTok: Label 'rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;', Locked = true;
        OneTwoTok: Label 'rB01;cB01;rB02;rB02;cB02;', Locked = true;

    [Test]
    procedure LoopOverTwoRows()
    begin
        Check(2, 'LOOP', OneTwoTok, 'B01=NEW');
    end;

    [Test]
    procedure LoopOverThreeRows()
    begin
        Check(3, 'LOOP', LoopTok, 'B01=NEW');
    end;

    [Test]
    procedure TwiceTheStandingRow()
    begin
        Check(3, 'TWICE', 'rB01;cB01;rB01;cB01;', 'B01=NEW');
    end;

    [Test]
    procedure TwiceAnotherRow()
    begin
        Check(3, 'TWICE2', 'rB02;rB02;cB02;rB02;cB02;', 'B01=OLD');
    end;

    [Test]
    procedure ChangedAndChangedBack()
    begin
        Check(3, 'REVERT', 'rB02;rB02;cB02;rB02;cB02;', 'B01=OLD');
    end;

    [Test]
    procedure TwoRowsInKeyOrder()
    begin
        Check(3, 'M12', OneTwoTok, 'B01=NEW');
    end;

    [Test]
    procedure TwoRowsAgainstKeyOrder()
    begin
        Check(3, 'M21', 'rB02;rB02;cB02;rB01;rB01;cB01;', 'B01=NEW');
    end;

    [Test]
    procedure TwoRowsNotTheStandingOne()
    begin
        Check(3, 'M23', 'rB02;rB02;cB02;rB03;rB03;cB03;', 'B01=OLD');
    end;

    [Test]
    procedure TwoRowsUnchanged()
    begin
        Check(3, 'MSAME', '', 'B01=OLD');
    end;

    [Test]
    procedure StandingOnTheSecondRow()
    var
        Card: TestPage "LT PRW Card";
    begin
        Setup(3);
        Card.OpenEdit();
        Card.Lines.First();
        Card.Lines.Next();
        Log.Take();
        Card.Cmd.SetValue('M23');
        Assert.AreEqual('rB02;cB02;rB03;rB03;cB03;', Log.Take(), 'reads');
        Assert.AreEqual('B02=NEW', Card.Lines.Book.Value() + '=' + Card.Lines.G.Value(), 'row');
    end;

    [Test]
    procedure ModifyThenModifyAll()
    begin
        Check(3, 'MMA', Full3Tok, 'B01=NEW');
    end;

    [Test]
    procedure ModifyAllThenModify()
    begin
        Check(3, 'MAM', Full3Tok, 'B01=NEW2');
    end;

    [Test]
    procedure ModifyAllOfNoRow()
    begin
        Check(3, 'MAEMPTY', Full3Tok, 'B01=OLD');
    end;

    [Test]
    procedure DeleteAllThenInsert()
    begin
        Check(3, 'DAINS', Full3Tok, 'B01=INS');
    end;

    [Test]
    procedure FiveWritesOfOneRow()
    begin
        Check(3, 'T5', 'rB02;rB02;cB02;rB02;cB02;rB02;cB02;rB02;cB02;rB02;cB02;', 'B01=OLD');
    end;

    [Test]
    procedure SixWritesOfOneRow()
    begin
        Check(3, 'T6', Full3Tok, 'B01=OLD');
    end;

    [Test]
    procedure FiveRowsWritten()
    begin
        Check(25, 'W5', 'rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;rB04;rB04;cB04;rB05;rB05;cB05;', 'B01=NEW');
    end;

    [Test]
    procedure SixRowsWritten()
    begin
        Check(25, 'W6', Full20Tok, 'B01=NEW');
    end;

    [Test]
    procedure FiveInserts()
    begin
        Check(3, 'I5', 'rCB01;rCB01;cCB01;rCB02;rCB02;cCB02;rCB03;rCB03;cCB03;rCB04;rCB04;cCB04;rCB05;rCB05;cCB05;', 'B01=OLD');
    end;

    [Test]
    procedure SixInserts()
    begin
        Check(3, 'I6', 'rB01;rB02;rB03;rCB01;rCB02;rCB03;rCB04;rCB05;rCB06;rB01;rB01;cB01;', 'B01=OLD');
    end;

    [Test]
    procedure DeleteTheStandingRow()
    begin
        Check(3, 'DEL1', 'rB02;rB02;cB02;', 'B02=OLD');
    end;

    [Test]
    procedure DeleteTheStandingRowAndTheNext()
    begin
        Check(3, 'DEL12', 'rB03;rB03;cB03;', 'B03=OLD');
    end;

    [Test]
    procedure DeleteTwoOtherRows()
    begin
        Check(3, 'DEL23', '', 'B01=OLD');
    end;

    [Test]
    procedure WritesOfAnotherTableDoNotCount()
    begin
        Check(3, 'O30', OneTwoTok, 'B01=NEW');
    end;

    [Test]
    procedure TemporaryWritesDoNotCount()
    begin
        Check(3, 'TMP30', OneTwoTok, 'B01=NEW');
    end;

    [Test]
    procedure RecordRefWrites()
    begin
        Check(3, 'REF12', OneTwoTok, 'B01=NEW');
    end;

    [Test]
    procedure RolledBackWriteIsRead()
    begin
        Check(3, 'RBM1', 'rB02;rB02;cB02;', 'B01=OLD');
    end;

    [Test]
    procedure RolledBackWriteCounts()
    begin
        Check(25, 'RB1W5', Full20Tok, 'B01=NEW');
    end;

    [Test]
    procedure PageFieldValidate()
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 3);
        Card.PgCmd.SetValue('LOOP');
        Verify(Card, LoopTok, 'B01=NEW');
    end;

    [Test]
    procedure EventSubscriber()
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 3);
        Card."Cmd Sub".SetValue('LOOP');
        Verify(Card, LoopTok, 'B01=NEW');
    end;

    [Test]
    procedure ActionWithThreeWritesReadsInFull()
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 3);
        Card.ActLoop.Invoke();
        Verify(Card, Full3Tok, 'B01=NEW');
    end;

    [Test]
    procedure TestWriteBeforeTheSetValue()
    var
        Ops: Codeunit "LT PRW Ops";
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 8);
        Ops.Change('H1', 'B02', 'NEW');
        Card.Cmd.SetValue('NONE');
        Verify(Card, 'rB02;rB02;cB02;', 'B01=OLD');
    end;

    [Test]
    procedure SixTestWritesBeforeTheSetValue()
    var
        Ops: Codeunit "LT PRW Ops";
        Card: TestPage "LT PRW Card";
        I: Integer;
    begin
        Open(Card, 25);
        for I := 1 to 6 do
            Ops.Change('H1', Ops.BookOf(I), 'PRE');
        Card.Cmd.SetValue('NONE');
        Verify(Card, Full20Tok, 'B01=PRE');
    end;

    [Test]
    procedure CardPartReadsItsRowOnly()
    begin
        CheckCardPart(3, 'M12', 'rB01;cB01;', 'B01=NEW');
    end;

    [Test]
    procedure CardPartAfterSixWrites()
    begin
        CheckCardPart(25, 'W6', 'rB01;cB01;', 'B01=NEW');
    end;

    [Test]
    procedure CardPartWriteOfAnotherRow()
    begin
        CheckCardPart(3, 'M1B', '', 'B01=OLD');
    end;

    [Test]
    procedure ActionWithoutWritesReadsInFull()
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 8);
        Card.ActNone.Invoke();
        Verify(Card, Full8Tok, 'B01=OLD');
    end;

    [Test]
    procedure UpdateAfterTwoWritesReadsInFull()
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 8);
        Card.UpdCmd.SetValue('M12');
        Verify(Card, Full8Tok, 'B01=NEW');
    end;

    [Test]
    procedure FailedValidateReadsNothing()
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, 8);
        asserterror Card.FailCmd.SetValue('M12');
        Verify(Card, '', 'B01=OLD');
    end;

    [Test]
    procedure DescendingViewTwoRowsInWriteOrder()
    begin
        CheckDesc('M12', 'rB01;rB01;cB01;rB02;rB02;cB02;', 'B08=OLD');
    end;

    [Test]
    procedure DescendingViewSixWrites()
    begin
        CheckDesc('W6', 'rB08;rB07;rB06;rB05;rB04;rB03;rB02;rB01;rB08;rB08;cB08;', 'B08=OLD');
    end;

    [Test]
    procedure FilteredViewFiveWritesWithAHiddenRow()
    begin
        CheckFilt('W5', 'rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;rB04;rB04;cB04;rB05;rB05;cB05;', 'B01=NEW');
    end;

    [Test]
    procedure FilteredViewSixWrites()
    begin
        CheckFilt('W6', Full8Tok, 'B01=NEW');
    end;

    [Test]
    procedure WriteThatLeavesTheViewFilter()
    begin
        CheckFilt('HIDE3', 'rB03;', 'B01=OLD');
    end;

    local procedure CheckDesc(Cmd: Text; Reads: Text; Row: Text)
    var
        Card: TestPage "LT PRW Desc Card";
    begin
        Setup(8);
        Card.OpenEdit();
        Card.Lines.First();
        Log.Take();
        Card.Cmd.SetValue(Cmd);
        Assert.AreEqual(Reads, Log.Take(), 'reads');
        Assert.AreEqual(Row, Card.Lines.Book.Value() + '=' + Card.Lines.G.Value(), 'row');
    end;

    // Row B02 starts outside the view filter of the part.
    local procedure CheckFilt(Cmd: Text; Reads: Text; Row: Text)
    var
        Ops: Codeunit "LT PRW Ops";
        Card: TestPage "LT PRW Filt Card";
    begin
        Setup(8);
        Ops.Change('H1', 'B02', 'HIDE');
        Commit();
        Card.OpenEdit();
        Card.Lines.First();
        Log.Take();
        Card.Cmd.SetValue(Cmd);
        Assert.AreEqual(Reads, Log.Take(), 'reads');
        Assert.AreEqual(Row, Card.Lines.Book.Value() + '=' + Card.Lines.G.Value(), 'row');
    end;

    local procedure Check(Rows: Integer; Cmd: Text; Reads: Text; Row: Text)
    var
        Card: TestPage "LT PRW Card";
    begin
        Open(Card, Rows);
        Card.Cmd.SetValue(Cmd);
        Verify(Card, Reads, Row);
    end;

    local procedure CheckCardPart(Rows: Integer; Cmd: Text; Reads: Text; Row: Text)
    var
        Card: TestPage "LT PRW Card CP";
    begin
        Setup(Rows);
        Card.OpenEdit();
        Card.Lines.First();
        Log.Take();
        Card.Cmd.SetValue(Cmd);
        Assert.AreEqual(Reads, Log.Take(), 'reads');
        Assert.AreEqual(Row, Card.Lines.Book.Value() + '=' + Card.Lines.G.Value(), 'row');
    end;

    local procedure Open(var Card: TestPage "LT PRW Card"; Rows: Integer)
    begin
        Setup(Rows);
        Card.OpenEdit();
        Card.Lines.First();
        Log.Take();
    end;

    local procedure Verify(var Card: TestPage "LT PRW Card"; Reads: Text; Row: Text)
    begin
        Assert.AreEqual(Reads, Log.Take(), 'reads');
        Assert.AreEqual(Row, Card.Lines.Book.Value() + '=' + Card.Lines.G.Value(), 'row');
    end;

    local procedure Setup(Rows: Integer)
    var
        Head: Record "LT PRW Head";
        Line: Record "LT PRW Line";
        Ops: Codeunit "LT PRW Ops";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        for I := 1 to Rows do begin
            Line."Head No." := 'H1';
            Line.Book := Ops.BookOf(I);
            Line.G := 'OLD';
            Line.Insert();
        end;
        Commit();
    end;
}
