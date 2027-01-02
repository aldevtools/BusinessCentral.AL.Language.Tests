// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own tables 91424 and 91425, codeunit 91424, pages 91424 and 91425
// local object: the measured shape is a Card host whose control over a page variable fills a temporary ListPart again in its
//   OnValidate, with a log of every OnAfterGetRecord of the part; PartRowAtHostAction.al has the actions with other bodies.
// Fact: when the host's control is set, the client keeps its row of the part and reads the rows from it. Whether it reads its
//   own row once more before that depends on three things only: whether that row is the first, whether the code left Rec on it,
//   and whether the code asked CurrPage.Update(true). How the client came to the row decides nothing, with one exception after
//   Last.
//   Client below the first row: once more, but not when Rec is on the client's row without an Update(true).
//   Client on the first row: once more only when Rec is on another row without an Update(true).
//   Client row gone, one row left: that row is read once, and nothing at the close.
// Result: on BC 28.5 (local, the same cells as a standalone extension), the traces asserted below.
// A cell is named after the row the code leaves Rec on and its CurrPage.Update calls: "-" none, "F" Update(false), "T"
//   Update(true), "FF" and "TT" two of them. A trace holds the set, the row and the figure the test reads then, and after the
//   bar the close.
// The steps before the set that is measured, the part having three rows and the client on row 2: S a set that fills three rows,
//   Q a set that only calls into the part, A an action of the host that only logs, N Next, P Previous, f First, L Last, 1 and 3
//   GoToKey.
// Not measured: two Update calls of different kinds in the set, a part with more rows than the client reads at once, a linked
//   or extended part, several parts.
// al-runner issues 12572 and 13038.
// BC versions: 27-29

codeunit 91424 "PAG HA Grid Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        Updates: Integer;
        Saves: Boolean;
        StandOn: Integer;

    // The next Build of the part: NewRows rows (-1: the rows stay), NewUpdates calls of CurrPage.Update, and the row it leaves Rec
    // on (0: where it is).
    procedure Plan(NewRows: Integer; NewUpdates: Integer; NewSaves: Boolean; NewStandOn: Integer)
    begin
        RowCount := NewRows;
        Updates := NewUpdates;
        Saves := NewSaves;
        StandOn := NewStandOn;
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    procedure UpdateCount(): Integer
    begin
        exit(Updates);
    end;

    procedure UpdateSaves(): Boolean
    begin
        exit(Saves);
    end;

    procedure Stand(): Integer
    begin
        exit(StandOn);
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

table 91424 "PAG HA Grid Head"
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

table 91425 "PAG HA Grid Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Figure; Integer) { }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
    }
}

page 91424 "PAG HA Grid Part"
{
    PageType = ListPart;
    SourceTable = "PAG HA Grid Row";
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
        Log: Codeunit "PAG HA Grid Log";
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
        if Log.Rows() >= 0 then begin
            Rec.DeleteAll();
            for i := 1 to Log.Rows() do begin
                Rec.Init();
                Rec."Head No." := 'H1';
                Rec."Line No." := i;
                Rec.Insert();
            end;
        end;
        if Log.Stand() > 0 then
            if Rec.Get('H1', Log.Stand()) then;
        for i := 1 to Log.UpdateCount() do
            CurrPage.Update(Log.UpdateSaves());
        Log.Add('b');
    end;
}

page 91425 "PAG HA Grid Card"
{
    PageType = Card;
    SourceTable = "PAG HA Grid Head";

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
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            part(Lines; "PAG HA Grid Part") { ApplicationArea = All; }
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
        Log: Codeunit "PAG HA Grid Log";
        Factor: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;
}

codeunit 91425 "PAG HA Grid Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG HA Grid Log";
        Assert: Codeunit Assert;
        // The client on row 2 of three: its row read once more first, or not.
        TwoAgainTok: Label 'v;B3;b;/v;R2=302;R2=302;R3=303;R2=302;R1=301;2:302|R2=302;', Locked = true;
        TwoTok: Label 'v;B3;b;/v;R2=302;R3=303;R2=302;R1=301;2:302|R2=302;', Locked = true;
        // On row 3.
        ThreeAgainTok: Label 'v;B3;b;/v;R3=303;R3=303;R2=302;R1=301;3:303|R3=303;', Locked = true;
        ThreeTok: Label 'v;B3;b;/v;R3=303;R2=302;R1=301;3:303|R3=303;', Locked = true;
        // On row 1.
        OneAgainTok: Label 'v;B3;b;/v;R1=301;R1=301;R2=302;R3=303;R1=301;1:301|', Locked = true;
        OneTok: Label 'v;B3;b;/v;R1=301;R2=302;R3=303;R1=301;1:301|', Locked = true;
        // On row 2, the set filling five rows; and the set leaving one row.
        FiveAgainTok: Label 'v;B3;b;/v;R2=302;R2=302;R3=303;R4=304;R5=305;R2=302;R1=301;2:302|R2=302;', Locked = true;
        FiveTok: Label 'v;B3;b;/v;R2=302;R3=303;R4=304;R5=305;R2=302;R1=301;2:302|R2=302;', Locked = true;
        OneLeftTok: Label 'v;B3;b;/v;R1=301;1:301|', Locked = true;

    // CLAIM: the first set, the client on row two: read once more unless Rec is on it without Update(true).
    [Test]
    procedure FirstSet()
    begin
        Cells('', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: the first set after First: row one is read once more only when Rec is elsewhere without Update(true).
    [Test]
    procedure FirstSet_ClientOnFirst()
    begin
        Cells('f', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('f', 3, '2F,2FF,3F,3FF', OneAgainTok);
    end;

    // CLAIM: a second set reads as the first one does.
    [Test]
    procedure LaterSet()
    begin
        Cells('S', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('S', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: Next between the sets: the same rule on row three.
    [Test]
    procedure LaterSet_Next()
    begin
        Cells('SN', 3, '1-,1F,1T,1FF,1TT,2-,2F,2T,2FF,2TT,3T,3TT', ThreeAgainTok);
        Cells('SN', 3, '3F,3FF', ThreeTok);
    end;

    // CLAIM: First between the sets: the rule of row one.
    [Test]
    procedure LaterSet_First()
    begin
        Cells('Sf', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('Sf', 3, '2-,2F,2FF,3-,3F,3FF', OneAgainTok);
    end;

    // CLAIM: Last between the sets: with Rec on row three it is never read once more, also not with Update(true).
    [Test]
    procedure LaterSet_Last()
    begin
        Cells('SL', 3, '1-,1F,1T,1FF,1TT,2-,2F,2T,2FF,2TT', ThreeAgainTok);
        Cells('SL', 3, '3-,3F,3T,3FF,3TT', ThreeTok);
    end;

    // CLAIM: Previous between the sets: the rule of row one.
    [Test]
    procedure LaterSet_Previous()
    begin
        Cells('SP', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('SP', 3, '2-,2F,2FF,3-,3F,3FF', OneAgainTok);
    end;

    // CLAIM: GoToKey to row three between the sets: the same rule on row three.
    [Test]
    procedure LaterSet_KeyThree()
    begin
        Cells('S3', 3, '1-,1F,1T,1FF,1TT,2-,2F,2T,2FF,2TT,3T,3TT', ThreeAgainTok);
        Cells('S3', 3, '3-,3F,3FF', ThreeTok);
    end;

    // CLAIM: a set between them that only calls into the part changes nothing.
    [Test]
    procedure LaterSet_Quiet()
    begin
        Cells('SQ', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SQ', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: a third set reads as the second one does.
    [Test]
    procedure LaterSet_Set()
    begin
        Cells('SS', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SS', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: an action of the host between the sets changes nothing.
    [Test]
    procedure Action()
    begin
        Cells('SA', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SA', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: an action, then Next: the same rule on row three.
    [Test]
    procedure Action_Next()
    begin
        Cells('SAN', 3, '1-,1F,1T,1FF,1TT,2-,2F,2T,2FF,2TT,3T,3TT', ThreeAgainTok);
        Cells('SAN', 3, '3F,3FF', ThreeTok);
    end;

    // CLAIM: an action, then First: the rule of row one.
    [Test]
    procedure Action_First()
    begin
        Cells('SAf', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('SAf', 3, '2-,2F,2FF,3-,3F,3FF', OneAgainTok);
    end;

    // CLAIM: an action, then Last: with Rec on row three it is never read once more.
    [Test]
    procedure Action_Last()
    begin
        Cells('SAL', 3, '1-,1F,1T,1FF,1TT,2-,2F,2T,2FF,2TT', ThreeAgainTok);
        Cells('SAL', 3, '3-,3F,3T,3FF,3TT', ThreeTok);
    end;

    // CLAIM: an action, then Previous: the rule of row one.
    [Test]
    procedure Action_Previous()
    begin
        Cells('SAP', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('SAP', 3, '2-,2F,2FF,3-,3F,3FF', OneAgainTok);
    end;

    // CLAIM: an action, then GoToKey to row three: the same rule on row three.
    [Test]
    procedure Action_KeyThree()
    begin
        Cells('SA3', 3, '1-,1F,1T,1FF,1TT,2-,2F,2T,2FF,2TT,3T,3TT', ThreeAgainTok);
        Cells('SA3', 3, '3-,3F,3FF', ThreeTok);
    end;

    // CLAIM: an action, then GoToKey to row one: the rule of row one.
    [Test]
    procedure Action_KeyOne()
    begin
        Cells('SA1', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('SA1', 3, '2-,2F,2FF,3-,3F,3FF', OneAgainTok);
    end;

    // CLAIM: an action, then Next and Previous: back on row two, the same rule.
    [Test]
    procedure Action_NextPrevious()
    begin
        Cells('SANP', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SANP', 3, '2-,2F,2FF', TwoTok);
    end;

    // CLAIM: an action, then a set that only calls into the part: the same rule.
    [Test]
    procedure Action_Quiet()
    begin
        Cells('SAQ', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SAQ', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: an action, then a set: the next set follows the same rule.
    [Test]
    procedure Action_Set()
    begin
        Cells('SAS', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SAS', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: two actions between the sets change nothing.
    [Test]
    procedure Action_Action()
    begin
        Cells('SAA', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SAA', 3, '2F,2FF', TwoTok);
    end;

    // CLAIM: an action while the client is on row one: the rule of row one.
    [Test]
    procedure ActionOnFirst()
    begin
        Cells('SfA', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3T,3TT', OneTok);
        Cells('SfA', 3, '2-,2F,2FF,3-,3F,3FF', OneAgainTok);
    end;

    // CLAIM: an action on row one, then Next: the rule of row two.
    [Test]
    procedure ActionOnFirst_Next()
    begin
        Cells('SfAN', 3, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', TwoAgainTok);
        Cells('SfAN', 3, '2-,2F,2FF', TwoTok);
    end;

    // CLAIM: the set makes five rows of three: the same rule, all five rows read.
    [Test]
    procedure LaterSet_FiveRows()
    begin
        Cells('S', 5, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', FiveAgainTok);
        Cells('S', 5, '2F,2FF', FiveTok);
    end;

    // CLAIM: the same after an action.
    [Test]
    procedure Action_FiveRows()
    begin
        Cells('SA', 5, '1-,1F,1T,1FF,1TT,2T,2TT,3-,3F,3T,3FF,3TT', FiveAgainTok);
        Cells('SA', 5, '2F,2FF', FiveTok);
    end;

    // CLAIM: the set leaves one row, the client's row gone: that row is read once, nothing at the close.
    [Test]
    procedure LaterSet_OneRow()
    begin
        Cells('S', 1, '1-,1F,1T,1FF,1TT', OneLeftTok);
    end;

    // CLAIM: the same after an action.
    [Test]
    procedure Action_OneRow()
    begin
        Cells('SA', 1, '1-,1F,1T,1FF,1TT', OneLeftTok);
    end;

    // CLAIM: the same after an action and Next.
    [Test]
    procedure Action_Next_OneRow()
    begin
        Cells('SAN', 1, '1-,1F,1T,1FF,1TT', OneLeftTok);
    end;

    // CLAIM: the same after Next.
    [Test]
    procedure LaterSet_Next_OneRow()
    begin
        Cells('SN', 1, '1-,1F,1T,1FF,1TT', OneLeftTok);
    end;

    // CLAIM: without an Update, Rec left on the client's row two: the row is not read once more, whatever came before the set.
    [Test]
    procedure NoUpdate_RecOnTheClientRowTwo()
    begin
        Cells('', 3, '2-', TwoTok);
        Cells('S', 3, '2-', TwoTok);
        Cells('SQ', 3, '2-', TwoTok);
        Cells('SS', 3, '2-', TwoTok);
        Cells('SA', 3, '2-', TwoTok);
        Cells('SAQ', 3, '2-', TwoTok);
        Cells('SAS', 3, '2-', TwoTok);
        Cells('SAA', 3, '2-', TwoTok);
        Cells('S', 5, '2-', FiveTok);
        Cells('SA', 5, '2-', FiveTok);
    end;

    // CLAIM: the same on row three, after Next.
    [Test]
    procedure NoUpdate_RecOnTheClientRowThree()
    begin
        Cells('SN', 3, '3-', ThreeTok);
        Cells('SAN', 3, '3-', ThreeTok);
    end;

    // CLAIM: the first set without an Update, the client on row one and Rec elsewhere: row one is read once more.
    [Test]
    procedure NoUpdate_FirstSet_ClientOnFirst()
    begin
        Cells('f', 3, '2-,3-', OneAgainTok);
    end;

    // Every cell of Names gives this trace, each on a card of its own.
    local procedure Cells(Steps: Text; NewRows: Integer; Names: Text; Expected: Text)
    var
        Name: Text;
    begin
        foreach Name in Names.Split(',') do
            Assert.AreEqual(Expected, Observe(Steps, NewRows, Name), Steps + ' ' + Name);
    end;

    local procedure Observe(Steps: Text; NewRows: Integer; Name: Text) Trace: Text
    var
        Head: Record "PAG HA Grid Head";
        Card: TestPage "PAG HA Grid Card";
        UpdateCalls: Text;
        StandOn: Integer;
        i: Integer;
    begin
        Evaluate(StandOn, CopyStr(Name, 1, 1));
        UpdateCalls := DelChr(Name, '=', '123-');
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.Plan(3, 1, false, 1);
        Card.OpenEdit();
        Card.Lines.Next();
        for i := 1 to StrLen(Steps) do
            case Steps[i] of
                'S':
                    Card.Factor.SetValue(2);
                'Q':
                    begin
                        Log.Plan(-1, 0, false, 0);
                        Card.Factor.SetValue(5);
                    end;
                'A':
                    Card.OneLog.Invoke();
                'N':
                    Card.Lines.Next();
                'P':
                    Card.Lines.Previous();
                'f':
                    Card.Lines.First();
                'L':
                    Card.Lines.Last();
                '1':
                    Card.Lines.GoToKey('H1', 1);
                '3':
                    Card.Lines.GoToKey('H1', 3);
            end;
        if Log.Take() <> '' then;
        Log.Plan(NewRows, StrLen(UpdateCalls), UpdateCalls.Contains('T'), StandOn);
        Card.Factor.SetValue(3);
        Trace := Log.Take() + Card.Lines."Line No.".Value() + ':' + Card.Lines.Figure.Value();
        Card.Close();
        Trace += '|' + Log.Take();
    end;
}
