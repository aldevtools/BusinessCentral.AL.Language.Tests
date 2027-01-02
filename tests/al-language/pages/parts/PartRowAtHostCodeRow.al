// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own tables 91428 and 91429, codeunits 91428 and 91429, pages 91428 and 91429
// local object: a Card host with one temporary ListPart whose code, run by the host's control, fills the part, moves Rec,
//   filters or orders it and asks CurrPage.Update, with a log of every OnAfterGetRecord of the part.
// Fact: which row a part is read from when the host's control is set. It depends on the row Rec stands on when the OnValidate
//   ends, on the Updates the part asked and where Rec stood then, and on the view the code left on Rec.
// Result: on BC 28.5 (local, the same cells as a standalone extension), the traces asserted below.
// A trace: the line number of each read of the part's row; after the bar the row and Figure the test reads, then the close.
// al-runner issues 12572 and 13038.
// BC versions: 27-29

codeunit 91428 "PAG HA Code Row Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Script: Text;

    procedure Plan(NewScript: Text)
    begin
        Script := NewScript;
    end;

    procedure Steps(): Text
    begin
        exit(Script);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 91428 "PAG HA Code Row Head"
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

table 91429 "PAG HA Code Row Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Figure; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

page 91428 "PAG HA Code Row Part"
{
    PageType = ListPart;
    SourceTable = "PAG HA Code Row Line";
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
        Log: Codeunit "PAG HA Code Row Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add(Format(Rec."Line No."));
    end;

    // B fills 3 rows, O one and X 25; 1, 2, 3 and L move Rec; u asks CurrPage.Update(false), U CurrPage.Update(); f sets a filter
    // that keeps three rows, g one that keeps two, G the first in filter group 2; r drops it; d turns the order, k sets another
    // key; m marks the row and shows marked rows only.
    procedure RunScript(NewFactor: Integer)
    var
        Script: Text;
        i: Integer;
    begin
        Factor := NewFactor;
        Script := Log.Steps();
        for i := 1 to StrLen(Script) do
            case Script[i] of
                'B':
                    Fill(3);
                'O':
                    Fill(1);
                'X':
                    Fill(25);
                '1':
                    Rec.Get(1);
                '2':
                    Rec.Get(2);
                '3':
                    Rec.Get(3);
                'L':
                    Rec.FindLast();
                'u':
                    CurrPage.Update(false);
                'U':
                    CurrPage.Update();
                'f':
                    Rec.SetFilter("Line No.", '<=%1', 3);
                'g':
                    Rec.SetFilter("Line No.", '<=%1', 2);
                'r':
                    Rec.SetRange("Line No.");
                'd':
                    Rec.Ascending(false);
                'k':
                    Rec.SetCurrentKey(Figure);
                'G':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetFilter("Line No.", '<=%1', 3);
                        Rec.FilterGroup(0);
                    end;
                'm':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
            end;
    end;

    local procedure Fill(RowCount: Integer)
    var
        i: Integer;
    begin
        Rec.DeleteAll();
        for i := 1 to RowCount do begin
            Rec.Init();
            Rec."Line No." := i;
            Rec.Insert();
        end;
    end;
}

page 91429 "PAG HA Code Row Card"
{
    PageType = Card;
    SourceTable = "PAG HA Code Row Head";

    layout
    {
        area(Content)
        {
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.RunScript(Factor);
                end;
            }
            part(Lines; "PAG HA Code Row Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OneLog)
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
        Log: Codeunit "PAG HA Code Row Log";
        Factor: Integer;

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.RunScript(1);
    end;
}

codeunit 91429 "PAG HA Code Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG HA Code Row Log";
        Assert: Codeunit Assert;

    // CLAIM: a filter that hides rows, with CurrPage.Update, is read with.
    [Test]
    procedure FilterHidesRows_Update()
    begin
        Cell('N', 'Bg2u', '2 1 |2:202|2 ');
        Cell('N', 'B2ug', '2 1 |2:202|2 ');
        Cell('SNA', 'Bg2u', '2 1 |2:202|2 ');
        Cell('N', 'Bg1u', '2 2 1 |2:202|2 ');
        Cell('N', 'Bg2U', '2 2 1 |2:202|2 ');
        Cell('', 'Bg1u', '1 2 1 |1:201|');
        Cell('', 'Bg2u', '1 1 2 1 |1:201|');
    end;

    // CLAIM: a filter that hides rows, without CurrPage.Update, is not read with.
    [Test]
    procedure FilterHidesRows_NoUpdate()
    begin
        Cell('', 'BgL', '1 1 2 3 1 |1:201|');
        Cell('N', 'Bg1', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'Bg2', '2 3 2 1 |2:202|2 ');
        Cell('SNA', 'Bg2', '2 3 2 1 |2:202|2 ');
        Cell('', 'Bg1', '1 2 3 1 |1:201|');
    end;

    // CLAIM: a filter that keeps every row changes nothing.
    [Test]
    procedure FilterKeepsEveryRow()
    begin
        Cell('N', 'Bf2u', '2 3 2 1 |2:202|2 ');
        Cell('SN', 'Bf2u', '2 3 2 1 |2:202|2 ');
        Cell('', 'Bf3', '1 1 2 3 1 |1:201|');
        Cell('', 'Bf3u', '1 1 2 3 1 |1:201|');
        Cell('SNA', 'Bf3u', '2 2 3 2 1 |2:202|2 ');
        Cell('SNA', 'Bf3', '2 2 3 2 1 |2:202|2 ');
        Cell('SNA', 'Bf2u', '2 3 2 1 |2:202|2 ');
        Cell('SNA', 'Bf1u', '2 2 3 2 1 |2:202|2 ');
        Cell('SN', 'Of1', '1 |1:201|');
        Cell('SNA', 'Of1', '1 |1:201|');
    end;

    // CLAIM: the same after a set that moved Rec.
    [Test]
    procedure FilterKeepsEveryRowAfterASet()
    begin
        Cell('NM', 'Bf2u', '2 3 2 1 |2:202|2 ');
        Cell('NM', 'Bf3', '2 2 3 2 1 |2:202|2 ');
        Cell('NM', 'Bf1u', '2 2 3 2 1 |2:202|2 ');
        Cell('NM', 'Of1', '1 |1:201|');
        Cell('NM', 'Bf2', '2 3 2 1 |2:202|2 ');
        Cell('SNAM', 'Bf2u', '2 3 2 1 |2:202|2 ');
        Cell('SNAM', 'Bf3u', '2 2 3 2 1 |2:202|2 ');
        Cell('SNAM', 'Bf1u', '2 2 3 2 1 |2:202|2 ');
        Cell('M', 'Bf3u', '1 1 2 3 1 |1:201|');
        Cell('SM', 'Bf1', '1 2 3 1 |1:201|');
        Cell('SNAS', 'Bf1', '2 2 3 2 1 |2:202|2 ');
    end;

    // CLAIM: a filter the code drops again changes nothing.
    [Test]
    procedure FilterDroppedAgain()
    begin
        Cell('N', 'Bf2ur', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2ufr', '2 3 2 1 |2:202|2 ');
        Cell('N', 'Bfr2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'Bfr2', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2ugr', '2 3 2 1 |2:202|2 ');
        Cell('', 'Bfr3', '1 1 2 3 1 |1:201|');
        Cell('', 'B1ufr', '1 2 3 1 |1:201|');
        Cell('N', 'B2uf', '2 3 2 1 |2:202|2 ');
        Cell('SNA', 'Bfr2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2frU', '2 2 3 2 1 |2:202|2 ');
    end;

    // CLAIM: Rec moved after CurrPage.Update: the row Rec stands on at the end decides.
    [Test]
    procedure MovedAfterTheUpdate()
    begin
        Cell('N', 'B2u3', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B3u2', '2 3 2 1 |2:202|2 ');
        Cell('', 'B1u3', '1 1 2 3 1 |1:201|');
        Cell('', 'B3u1', '1 2 3 1 |1:201|');
        Cell('SNA', 'B2u3', '2 2 3 2 1 |2:202|2 ');
        Cell('SNA', 'B3u2', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2U3', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B23', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u1', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B2U1', '2 2 3 2 1 |2:202|2 ');
        Cell('', 'B1U3', '1 1 2 3 1 |1:201|');
        Cell('', 'B13', '1 1 2 3 1 |1:201|');
        Cell('', 'B1u2', '1 1 2 3 1 |1:201|');
    end;

    // CLAIM: one CurrPage.Update on each of the rows Rec may stand on.
    [Test]
    procedure OneUpdate()
    begin
        Cell('N', 'B3U2', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2U', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B3u', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B1u', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B1u3', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B3u1', '2 2 3 2 1 |2:202|2 ');
    end;

    // CLAIM: Rec away and back after CurrPage.Update.
    [Test]
    procedure MovedTwiceAfterTheUpdate()
    begin
        Cell('N', 'B2u32', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u12', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2U32', '2 3 2 1 |2:202|2 ');
        Cell('', 'B1u31', '1 2 3 1 |1:201|');
        Cell('N', 'B3u23', '2 2 3 2 1 |2:202|2 ');
        Cell('SNA', 'B2u32', '2 3 2 1 |2:202|2 ');
    end;

    // CLAIM: two and three CurrPage.Update calls on different rows.
    [Test]
    procedure SeveralUpdates()
    begin
        Cell('N', 'B1u2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u1u2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u3u', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B3u2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u1u', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B1u3u', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B3u1u', '2 2 3 2 1 |2:202|2 ');
        Cell('', 'B1u3u', '1 1 2 3 1 |1:201|');
        Cell('', 'B3u1u', '1 2 3 1 |1:201|');
        Cell('N', 'B2U3U', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B2u2u', '2 3 2 1 |2:202|2 ');
        Cell('SNA', 'B2u3u', '2 2 3 2 1 |2:202|2 ');
    end;

    // CLAIM: the client never moved and Rec stands on another row; the last cell moves Rec without a fill.
    [Test]
    procedure MovedOffTheClientsFirstRow()
    begin
        Cell('', 'B3', '1 1 2 3 1 |1:201|');
        Cell('', 'B2', '1 1 2 3 1 |1:201|');
        Cell('', 'B3u', '1 1 2 3 1 |1:201|');
        Cell('', 'B3U', '1 2 3 1 |1:201|');
        Cell('S', 'B3', '1 1 2 3 1 |1:201|');
        Cell('S', 'B3u', '1 1 2 3 1 |1:201|');
        Cell('', '3', '|1:101|1 ');
    end;

    // CLAIM: the set after an action on the client's row, with and without CurrPage.Update, and after a set that moved Rec.
    [Test]
    procedure AfterAnActionOrASet()
    begin
        Cell('NM', 'B2u', '2 3 2 1 |2:202|2 ');
        Cell('SNAM', 'B2u', '2 3 2 1 |2:202|2 ');
        Cell('M', 'B3u', '1 1 2 3 1 |1:201|');
        Cell('SNA', 'B2u', '2 3 2 1 |2:202|2 ');
        Cell('SNA', 'B3u', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B2', '2 3 2 1 |2:202|2 ');
        Cell('SNA', 'B2', '2 3 2 1 |2:202|2 ');
        Cell('SNNA', 'B3', '3 2 1 |3:203|3 ');
    end;

    // CLAIM: the part filled up to twenty-five rows.
    [Test]
    procedure FilledUp()
    begin
        Cell('N', 'X2u', '2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 21 22 23 24 25 |2:202|2 ');
        Cell('', 'XL', '1 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 20 21 22 23 24 25 |1:201|1 ');
        Cell('SNA', 'XL', '2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 21 22 23 24 25 |2:202|2 ');
        Cell('SNA', 'X2u', '2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 21 22 23 24 25 |2:202|2 ');
        Cell('SNAM', 'X3u', '2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 21 22 23 24 25 |2:202|2 ');
    end;

    // CLAIM: another order.
    [Test]
    procedure OtherOrder()
    begin
        Cell('N', 'Bd2u', '2 1 2 3 |2:202|2 ');
        Cell('N', 'Bd1', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'Bk3u', '2 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 |3:203|');
        Cell('N', 'Bk3', '2 2 3 2 1 |2:202|2 ');
        Cell('', 'Bk3u', '1 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 |3:203|');
    end;

    // CLAIM: a filter in filter group 2 and marked rows.
    [Test]
    procedure FilterGroupAndMarks()
    begin
        Cell('N', 'BG2u', '2 3 2 1 |2:202|2 ');
        Cell('N', 'BG3', '2 2 3 2 1 |2:202|2 ');
        Cell('N', 'B2mu', '2 |2:202|');
        Cell('N', 'B3m', '3 |3:203|');
        Cell('', 'BG3u', '1 1 2 3 1 |1:201|');
    end;

    // Steps before the set: N one row down, A the action, S a set that leaves Rec on row one, M a set that moves Rec to row three.
    local procedure Cell(Steps: Text; SetScript: Text; Expected: Text)
    var
        Head: Record "PAG HA Code Row Head";
        Card: TestPage "PAG HA Code Row Card";
        Trace: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.Plan('B1');
        Card.OpenEdit();
        for i := 1 to StrLen(Steps) do
            case Steps[i] of
                'N':
                    Card.Lines.Next();
                'A':
                    Card.OneLog.Invoke();
                'S':
                    begin
                        Log.Plan('B1u');
                        Card.Factor.SetValue(3);
                    end;
                'M':
                    begin
                        Log.Plan('B3');
                        Card.Factor.SetValue(4);
                    end;
            end;
        if Log.Take() <> '' then;
        Log.Plan(SetScript);
        Card.Factor.SetValue(2);
        Trace := Log.Take() + '|' + Card.Lines."Line No.".Value() + ':' + Card.Lines.Figure.Value() + '|';
        Card.Close();
        Trace += Log.Take();
        Assert.AreEqual(Expected, Trace, 'steps [' + Steps + '] set [' + SetScript + ']');
    end;
}
