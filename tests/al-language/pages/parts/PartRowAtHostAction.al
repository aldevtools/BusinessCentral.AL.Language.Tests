// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own tables 91421 and 91422, codeunits 91421 and 91422, pages 91421 to 91423
// local object: the measured shape is a Card host whose control over a page variable fills a temporary ListPart again in its
//   OnValidate, and whose actions, one per cell, each have another body; the part has OnAfterGetRecord only.
// Fact: when a host action runs after that rebuild, the client reads the part again from the row the test stands on and back
//   up to the first row, for an empty body as for the others. An action that fills the part again keeps the client on its row,
//   wherever the part's procedure leaves Rec, as long as the row is still there.
// Result: on BC 28.5 (local, the same shapes as a standalone extension), the values and trigger calls asserted below.
// Every trace holds, step by step, the log of the part: open, the row the test moves to, set (SetValue of the host control),
//   moved, act (the action), the row and figure read after it, and close.
// The tests named *_Set, Set_* and SetTwice set the host control a second time: set (with the open), act (an action, or
//   none in the NoAction ones), between (a further step on the page), again (the second set, the row and figure read after
//   it) and close. BC reads the part again from the row the test stands on, as far as that row is still there.
// Not measured: an action with no rebuild before it, a host with OnAfterGetRecord or OnAfterGetCurrRecord, a modal or trapped
//   host, an unsaved edit of the host, a linked or extended part, several parts, RunObject, an extension trigger on the action,
//   and a part view with a filter or another key.
// al-runner issue 12572.
// BC versions: 27-29

codeunit 91421 "PAG HA Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        Updates: Integer;
        Saves: Boolean;
        StandOn: Integer;

    // The next Build of the part: NewRows rows (-1: the rows stay, -2: one row more), NewUpdates calls of CurrPage.Update, and the
    // row it leaves Rec on (0: where it is).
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

codeunit 91422 "PAG HA Work"
{
    var
        Total: Integer;

    procedure DoNothing()
    begin
    end;

    procedure Count(Number: Integer)
    begin
        Total += Number;
    end;

    procedure ReadHeads()
    var
        Head: Record "PAG HA Head";
    begin
        if Head.FindSet() then
            repeat
                Total += StrLen(Head."No.");
            until Head.Next() = 0;
    end;

    procedure WriteHead()
    var
        Head: Record "PAG HA Head";
    begin
        Head."No." := 'H2';
        Head.Insert();
    end;

    procedure ModifyHead()
    var
        Head: Record "PAG HA Head";
    begin
        Head.Get('H1');
        Head.Name := 'changed';
        Head.Modify();
    end;

    procedure DeleteHead()
    var
        Head: Record "PAG HA Head";
    begin
        Head.Get('H1');
        Head.Delete();
    end;

    procedure Save()
    begin
        Commit();
    end;

    procedure Fail()
    begin
        Error('failed');
    end;
}

table 91421 "PAG HA Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 91422 "PAG HA Row"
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

page 91421 "PAG HA Part"
{
    PageType = ListPart;
    SourceTable = "PAG HA Row";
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
        Log: Codeunit "PAG HA Log";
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
            for i := 1 to Log.Rows() do
                InsertRow(i);
        end;
        if Log.Rows() = -2 then
            InsertRow(Rec.Count() + 1);
        if Log.Stand() > 0 then
            if Rec.Get('H1', Log.Stand()) then;
        // -1: the part is filtered to rows two and up. -2: the part is sorted the other way round.
        if Log.Stand() = -1 then begin
            Rec.SetFilter("Line No.", '>=2');
            if Rec.FindFirst() then;
        end;
        if Log.Stand() = -2 then begin
            Rec.Ascending(false);
            if Rec.FindFirst() then;
        end;
        for i := 1 to Log.UpdateCount() do
            CurrPage.Update(Log.UpdateSaves());
        Log.Add('b');
    end;

    // No OnValidate of the host calls this one.
    procedure BuildOther(NewFactor: Integer)
    begin
        Build(NewFactor);
    end;

    local procedure InsertRow(LineNo: Integer)
    begin
        Rec.Init();
        Rec."Head No." := 'H1';
        Rec."Line No." := LineNo;
        Rec.Insert();
    end;
}

page 91423 "PAG HA Other"
{
    PageType = Card;
    SourceTable = "PAG HA Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }
}

page 91422 "PAG HA Card"
{
    PageType = Card;
    SourceTable = "PAG HA Head";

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
            part(Lines; "PAG HA Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(EmptyBody)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(OneLog)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
            action(DoesNothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Work.DoNothing();
                end;
            }
            action(Counts)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.Count(3);
                end;
            }
            action(ReadsTable)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.ReadHeads();
                end;
            }
            action(WritesTable)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.WriteHead();
                end;
            }
            action(Fails)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.Fail();
                end;
            }
            action(ShowsMessage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Message('shown');
                end;
            }
            action(SetsVariable)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Other := 5;
                end;
            }
            action(UpdatesHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.Update(false);
                end;
            }
            action(Refill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill5)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(5, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill2)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(2, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill1)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(1, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill0)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(0, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3Update)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 1, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3UpdateSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 1, true, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill5Update)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(5, 1, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3OnTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, 2);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3OnLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, 0);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(KeepsRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(-1, 0, false, 0);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(KeepsRowsOnFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(-1, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(KeepsRowsUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(-1, 1, false, 0);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(AddsRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(-2, 0, false, 0);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(RefillTwice)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                    CurrPage.Lines.Page.Build(8);
                end;
            }
            action(RefillVariable)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, 1);
                    CurrPage.Lines.Page.Build(Factor + 5);
                end;
            }
            action(AsksConfirm)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    if Confirm('sure') then
                        Log.Add('y');
                end;
            }
            action(RunsModal)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Page.RunModal(Page::"PAG HA Other");
                    Log.Add('a');
                end;
            }
            action(RunsPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Page.Run(Page::"PAG HA Other");
                    Log.Add('a');
                end;
            }
            action(Commits)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.Save();
                end;
            }
            action(ModifiesHead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.ModifyHead();
                end;
            }
            action(DeletesHead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.DeleteHead();
                end;
            }
            action(MovesHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Work.WriteHead();
                    if Rec.FindLast() then;
                end;
            }
            action(UpdatesHostSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.Update(true);
                end;
            }
            action(SavesHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.SaveRecord();
                end;
            }
            action(ClosesHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.Close();
                end;
            }
            action(Refill3UpdateTwice)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 2, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3OnTwoUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 1, false, 2);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3OnTwoUpdateSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 1, true, 2);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill3OnLastUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 1, false, 3);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill1Update)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(1, 1, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(Refill25)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(25, 0, false, 1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(RefillFiltered)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, -1);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(RefillDescending)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, -2);
                    CurrPage.Lines.Page.Build(7);
                end;
            }
            action(RefillOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Plan(3, 0, false, 1);
                    CurrPage.Lines.Page.BuildOther(7);
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG HA Log";
        Work: Codeunit "PAG HA Work";
        Factor: Integer;
        Other: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;
}

codeunit 91423 "PAG HA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG HA Log";
        Assert: Codeunit Assert;
        Trace: Text;
        // The steps before the action, for a part of three rows. Stood: the test stands on the row before the host control is
        // set. Moved: it moves there afterwards.
        StoodOnTwoTok: Label '|open=B1;b;R1=101;R2=102;R3=103;R1=101;|2|before=||set=v;B2;b;/v;R2=202;R2=202;R3=203;R2=202;R1=201;||moved=|', Locked = true;
        MovedToTwoTok: Label '|open=B1;b;R1=101;R2=102;R3=103;R1=101;||before=||set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;|2|moved=|', Locked = true;
        OnRowOneTok: Label '|open=B1;b;R1=101;R2=102;R3=103;R1=101;|1|before=||set=v;B2;b;/v;R1=201;R2=202;R3=203;R1=201;||moved=|', Locked = true;
        OnRowThreeTok: Label '|open=B1;b;R1=101;R2=102;R3=103;R1=101;|3|before=||set=v;B2;b;/v;R3=203;R3=203;R2=202;R1=201;||moved=|', Locked = true;
        FiveRowsOnThreeTok: Label '|open=B1;b;R1=101;R2=102;R3=103;R4=104;R5=105;R1=101;|3|before=||set=v;B2;b;/v;R3=203;R3=203;R4=204;R5=205;R3=203;R2=202;R1=201;||moved=|', Locked = true;
        // The control set again, for a part of three rows with the test on row two: the first set (with the open), an action
        // that only logs, and the measured set with the read and the close.
        SetOnTwoTok: Label '|set=B1;b;R1=101;R2=102;R3=103;R1=101;v;B2;b;/v;R2=202;R2=202;R3=203;R2=202;R1=201;|', Locked = true;
        ActOnTwoTok: Label '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|', Locked = true;
        AgainOnTwoTok: Label '|again=v;B3;b;/v;R2=302;R2=302;R3=303;R2=302;R1=301;|2:302|close=R2=302;|', Locked = true;

    // CLAIM: row two of three, action with an empty body: the part is read from row two back to row one; 202.
    [Test]
    procedure Empty_ReadsRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'EmptyBody');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, action with an empty body: read as when the test stood there before; 202.
    [Test]
    procedure MovedToRowTwo_Empty_ReadsRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'EmptyBody');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that only logs: row two read before the body, then the part from row two; 202.
    [Test]
    procedure OneLog_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'OneLog');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that calls an empty procedure of a codeunit: the part is read from row two; 202.
    [Test]
    procedure DoesNothing_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'DoesNothing');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, an action that calls an empty procedure: read the same way; 202.
    [Test]
    procedure MovedToRowTwo_DoesNothing_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'DoesNothing');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that counts in a codeunit: the part is read from row two; 202.
    [Test]
    procedure Counts_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Counts');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that reads a table: the part is read from row two; 202.
    [Test]
    procedure ReadsTable_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'ReadsTable');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, an action that reads a table: read the same way; 202.
    [Test]
    procedure MovedToRowTwo_ReadsTable_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'ReadsTable');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that inserts a record: the part is read from row two; 202.
    [Test]
    procedure WritesTable_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'WritesTable');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that fails: row two is read before the body and nothing after it, at close neither; 202.
    [Test]
    procedure Fails_ReadsRowTwoBefore()
    begin
        Initialize(3);
        Observe(true, 2, 'Fails');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;|2:202|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that shows a message: the part is read from row two after the message; 202.
    [Test]
    [HandlerFunctions('OnMessage')]
    procedure ShowsMessage_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'ShowsMessage');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;M;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that sets a page variable: the part is read from row two; 202.
    [Test]
    procedure SetsVariable_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'SetsVariable');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that calls CurrPage.Update(false) on the host: the part is read once from row two; 202.
    [Test]
    procedure UpdatesHost_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'UpdatesHost');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills three rows again and leaves Rec on row one: the client stays on row two; 702.
    [Test]
    procedure Refill3_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills five rows where three were: the client stays on row two and reads all five; 702.
    [Test]
    procedure Refill5_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill5');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R4=704;R5=705;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, the action fills five rows: the client stays on row two; 702.
    [Test]
    procedure MovedToRowTwo_Refill5_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'Refill5');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R4=704;R5=705;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills two rows where three were: the client stays on row two; 702.
    [Test]
    procedure Refill2_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill2');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, the action fills two rows: the client stays on row two; 702.
    [Test]
    procedure MovedToRowTwo_Refill2_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'Refill2');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills one row, so row two is gone: the client is on row one; 701, nothing at close.
    [Test]
    procedure Refill1_LandsOnRowOne()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill1');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R1=701;|1:701|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, the action fills one row: the client is on row one; 701.
    [Test]
    procedure MovedToRowTwo_Refill1_LandsOnRowOne()
    begin
        Initialize(3);
        Observe(false, 2, 'Refill1');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;B7;b;R1=701;|1:701|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action leaves the part empty: no row is read and the client shows 0 for the line and the figure.
    [Test]
    procedure Refill0_LandsOnNoRow()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill0');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;|0:0|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills three rows with one Update(false) of the part: row two is read once more; 702.
    [Test]
    procedure Refill3Update_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3Update');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, three rows filled with one Update(false): the same reads; 702.
    [Test]
    procedure MovedToRowTwo_Refill3Update_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'Refill3Update');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows filled with one Update(true) of the part: row two is not read the extra time; 702.
    [Test]
    procedure Refill3UpdateSave_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3UpdateSave');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: five rows filled with one Update(false) of the part: row two is read once more, all five rows; 702.
    [Test]
    procedure Refill5Update_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill5Update');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R2=702;R3=703;R4=704;R5=705;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills three rows and leaves Rec on row two: one read of row two less at the start; 702.
    [Test]
    procedure Refill3OnTwo_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3OnTwo');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills three rows and leaves Rec on the last one inserted: the client stays on row two; 702.
    [Test]
    procedure Refill3OnLast_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3OnLast');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the part keeps its rows and does not move Rec: the part is read from row two with the new factor; 702.
    [Test]
    procedure KeepsRows_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'KeepsRows');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the part keeps its rows and leaves Rec on row one: row two is read first, then the part from row two; 702.
    [Test]
    procedure KeepsRowsOnFirst_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'KeepsRowsOnFirst');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the part keeps its rows with one Update(false): row two is read once more; 702.
    [Test]
    procedure KeepsRowsUpdate_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'KeepsRowsUpdate');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two reached after the change, rows kept with one Update(false): the same reads; 702.
    [Test]
    procedure MovedToRowTwo_KeepsRowsUpdate_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(false, 2, 'KeepsRowsUpdate');
        Assert.AreEqual(MovedToTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action adds a fourth row: the client stays on row two and reads the four rows; 702.
    [Test]
    procedure AddsRow_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'AddsRow');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R4=704;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills the part twice: the part is read once, with the second factor; 802.
    [Test]
    procedure RefillTwice_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RefillTwice');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;B8;b;R2=802;R2=802;R3=803;R2=802;R1=801;|2:802|after=||close=R2=802;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills the part with a value computed from a page variable: read as with a literal; 702.
    [Test]
    procedure RefillVariable_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RefillVariable');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills the part through another procedure than OnValidate calls: read the same way; 702.
    [Test]
    procedure RefillOther_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RefillOther');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: on row one, action with an empty body: nothing is read before it, the part is read from row one; 201.
    [Test]
    procedure OnFirstRow_ReadsNothingBefore()
    begin
        Initialize(3);
        Observe(true, 1, 'EmptyBody');
        Assert.AreEqual(OnRowOneTok + '|act=R1=201;R2=202;R3=203;R1=201;|1:201|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: on row one, the action fills five rows: nothing is read before the body, the client stays on row one; 701.
    [Test]
    procedure OnFirstRow_Refill5_StaysOnRowOne()
    begin
        Initialize(3);
        Observe(true, 1, 'Refill5');
        Assert.AreEqual(OnRowOneTok + '|act=B7;b;R1=701;R2=702;R3=703;R4=704;R5=705;R1=701;|1:701|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of three, an action that only logs: the part is read from row three back to row one; 203.
    [Test]
    procedure OnRowThreeOfThree_OneLog_StaysOnRowThree()
    begin
        Initialize(3);
        Observe(true, 3, 'OneLog');
        Assert.AreEqual(OnRowThreeTok + '|act=R3=203;A;R3=203;R2=202;R1=201;|3:203|after=||close=R3=203;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of three, the action fills three rows: the client stays on row three; 703.
    [Test]
    procedure OnRowThreeOfThree_Refill3_StaysOnRowThree()
    begin
        Initialize(3);
        Observe(true, 3, 'Refill3');
        Assert.AreEqual(OnRowThreeTok + '|act=R3=203;B7;b;R3=703;R3=703;R2=702;R1=701;|3:703|after=||close=R3=703;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of three, the action fills two rows, so the row is gone: the client is on row one; 701.
    [Test]
    procedure OnRowThreeOfThree_Refill2_LandsOnRowOne()
    begin
        Initialize(3);
        Observe(true, 3, 'Refill2');
        Assert.AreEqual(OnRowThreeTok + '|act=R3=203;B7;b;R1=701;R2=702;R1=701;|1:701|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of five, an action that only logs: the rows from three down are read, then those above; 203.
    [Test]
    procedure OnRowThreeOfFive_OneLog_StaysOnRowThree()
    begin
        Initialize(5);
        Observe(true, 3, 'OneLog');
        Assert.AreEqual(FiveRowsOnThreeTok + '|act=R3=203;A;R3=203;R4=204;R5=205;R3=203;R2=202;R1=201;|3:203|after=||close=R3=203;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of five, the action fills five rows: the client stays on row three; 703.
    [Test]
    procedure OnRowThreeOfFive_Refill5_StaysOnRowThree()
    begin
        Initialize(5);
        Observe(true, 3, 'Refill5');
        Assert.AreEqual(FiveRowsOnThreeTok + '|act=R3=203;B7;b;R3=703;R3=703;R4=704;R5=705;R3=703;R2=702;R1=701;|3:703|after=||close=R3=703;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row two of twenty-five: twenty rows from row two are read, then row two and row one; 202.
    [Test]
    procedure OnRowTwoOfTwentyFive_OneLog_StaysOnRowTwo()
    var
        Expected: Text;
    begin
        Initialize(25);
        Observe(true, 2, 'OneLog');
        Expected := '|open=B1;b;' + Reads(1, 1, 20) + 'R1=101;|2|before=||set=v;B2;b;/v;R2=202;' + Reads(2, 2, 21) + 'R2=202;R1=201;||moved=|';
        Expected += '|act=R2=202;A;' + Reads(2, 2, 21) + 'R2=202;R1=201;|2:202|after=||close=R2=202;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: row twenty-two of twenty-five: rows twenty-two to twenty-five, then twenty-two down to two, then rows
    // twenty-two, two and one; 222.
    [Test]
    procedure OnRowTwentyTwoOfTwentyFive_OneLog_StaysOnRowTwentyTwo()
    var
        Expected: Text;
    begin
        Initialize(25);
        Observe(true, 22, 'OneLog');
        Expected := '|open=B1;b;' + Reads(1, 1, 20) + 'R1=101;|22|before=' + Reads(1, 19, 25) + '||set=v;B2;b;/v;R22=222;' +
            Reads(2, 22, 25) + Reads(2, 22, 2) + 'R22=222;R2=202;R1=201;||moved=|';
        Expected += '|act=R22=222;A;' + Reads(2, 22, 25) + Reads(2, 22, 2) + 'R22=222;R2=202;R1=201;|22:222|after=||close=R22=222;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that asks for a confirmation: the part is read from row two after the answer; 202.
    [Test]
    [HandlerFunctions('OnConfirm')]
    procedure AsksConfirm_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'AsksConfirm');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;C;y;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that runs a page modally: the part is read from row two after the page closed; 202.
    [Test]
    [HandlerFunctions('OnOtherModal')]
    procedure RunsModal_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RunsModal');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;P;a;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that runs a page with Page.Run: the part is read from row two; 202.
    [Test]
    [HandlerFunctions('OnOther')]
    procedure RunsPage_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RunsPage');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;P;a;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that commits: the part is read from row two; 202.
    [Test]
    procedure Commits_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Commits');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that modifies the host's record: the part is read from row two; 202.
    [Test]
    procedure ModifiesHead_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'ModifiesHead');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that deletes the host's record: row two is read before the body, then the TestPage is not open.
    [Test]
    procedure DeletesHead_ReadsRowTwoBefore()
    begin
        Initialize(3);
        Observe(true, 2, 'DeletesHead');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;|ERROR The TestPage is not open.|after=|ERROR The TestPage is not open.|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that moves the host to another record: the part is read from row two all the same; 202.
    [Test]
    procedure MovesHost_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'MovesHost');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that calls CurrPage.Update(true) on the host: the part is read once from row two; 202.
    [Test]
    procedure UpdatesHostSave_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'UpdatesHostSave');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that calls CurrPage.SaveRecord: the part is read from row two; 202.
    [Test]
    procedure SavesHost_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'SavesHost');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action that closes the host: row two is read before the body, then the TestPage is not open.
    [Test]
    procedure ClosesHost_ReadsRowTwoBefore()
    begin
        Initialize(3);
        Observe(true, 2, 'ClosesHost');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;A;|ERROR The TestPage is not open.|after=|ERROR The TestPage is not open.|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: three rows filled with two Update(false) of the part: the same reads as with one; 702.
    [Test]
    procedure Refill3UpdateTwice_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3UpdateTwice');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Rec left on row two with one Update(false): one read of row two less than with Rec on row one; 702.
    [Test]
    procedure Refill3OnTwoUpdate_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3OnTwoUpdate');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Rec left on row two with one Update(true): the same reads as with Update(false); 702.
    [Test]
    procedure Refill3OnTwoUpdateSave_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3OnTwoUpdateSave');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Rec left on row three with one Update(false): read as with Rec on row one; 702.
    [Test]
    procedure Refill3OnLastUpdate_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3OnLastUpdate');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: one row filled with one Update(false), so row two is gone: row one is read twice; 701.
    [Test]
    procedure Refill1Update_LandsOnRowOne()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill1Update');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R1=701;R1=701;|1:701|after=||close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the action fills twenty-five rows where three were: twenty rows from row two, rows two and one, then
    // row two and rows twenty-one to twenty-five; 702.
    [Test]
    procedure Refill25_StaysOnRowTwo()
    var
        Expected: Text;
    begin
        Initialize(3);
        Observe(true, 2, 'Refill25');
        Expected := StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;' + Reads(7, 2, 21) + 'R2=702;R1=701;R2=702;' + Reads(7, 21, 25);
        Expected += '|2:702|after=||close=R2=702;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: the part filters itself to rows two and up: the client still reads row one; 702.
    [Test]
    procedure RefillFiltered_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RefillFiltered');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the part sorts itself descending: the client still reads in ascending order; 702.
    [Test]
    procedure RefillDescending_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'RefillDescending');
        Assert.AreEqual(StoodOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row twenty of twenty: the part is read from row twenty back to row one; 220.
    [Test]
    procedure OnRowTwentyOfTwenty_OneLog_StaysOnRowTwenty()
    var
        Expected: Text;
    begin
        Initialize(20);
        Observe(true, 20, 'OneLog');
        Expected := '|open=B1;b;' + Reads(1, 1, 20) + 'R1=101;|20|before=||set=v;B2;b;/v;R20=220;' + Reads(2, 20, 1) + '||moved=|';
        Expected += '|act=R20=220;A;' + Reads(2, 20, 1) + '|20:220|after=||close=R20=220;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: row ten of twenty, the action fills twenty-five rows: rows ten to twenty-five, then ten down to one; 710.
    [Test]
    procedure OnRowTenOfTwenty_Refill25_StaysOnRowTen()
    var
        Expected: Text;
    begin
        Initialize(20);
        Observe(true, 10, 'Refill25');
        Expected := '|open=B1;b;' + Reads(1, 1, 20) + 'R1=101;|10|before=||set=v;B2;b;/v;R10=210;' + Reads(2, 10, 20) + Reads(2, 10, 1) + '||moved=|';
        Expected += '|act=R10=210;B7;b;R10=710;' + Reads(7, 10, 25) + Reads(7, 10, 1) + '|10:710|after=||close=R10=710;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of twenty-five: twenty rows from row three are read, then rows three, two and one; 203.
    [Test]
    procedure OnRowThreeOfTwentyFive_OneLog_StaysOnRowThree()
    var
        Expected: Text;
    begin
        Initialize(25);
        Observe(true, 3, 'OneLog');
        Expected := '|open=B1;b;' + Reads(1, 1, 20) + 'R1=101;|3|before=||set=v;B2;b;/v;R3=203;' + Reads(2, 3, 22) + 'R3=203;R2=202;R1=201;||moved=|';
        Expected += '|act=R3=203;A;' + Reads(2, 3, 22) + 'R3=203;R2=202;R1=201;|3:203|after=||close=R3=203;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: row ten of twenty-five: rows ten to twenty-five are read, then ten down to one; 210.
    [Test]
    procedure OnRowTenOfTwentyFive_OneLog_StaysOnRowTen()
    var
        Expected: Text;
    begin
        Initialize(25);
        Observe(true, 10, 'OneLog');
        Expected := '|open=B1;b;' + Reads(1, 1, 20) + 'R1=101;|10|before=||set=v;B2;b;/v;R10=210;' + Reads(2, 10, 25) + Reads(2, 10, 1) + '||moved=|';
        Expected += '|act=R10=210;A;' + Reads(2, 10, 25) + Reads(2, 10, 1) + '|10:210|after=||close=R10=210;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: a second action after the first: the part is read from row two again; 202.
    [Test]
    procedure OneLogTwice_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'OneLogTwice');
        Assert.AreEqual(StoodOnTwoTok + '|first=R2=202;A;R2=202;R3=203;R2=202;R1=201;||act=R2=202;A;R2=202;R3=203;R2=202;R1=201;|2:202|after=||close=R2=202;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: an action after one that filled the part: the part is read from row two with the filled values; 702.
    [Test]
    procedure Refill3ThenOneLog_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'Refill3ThenOneLog');
        Assert.AreEqual(StoodOnTwoTok + '|first=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;||act=R2=702;A;R2=702;R3=703;R2=702;R1=701;|2:702|after=||close=R2=702;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: Next on the part after the action reads nothing and reaches row three; 203.
    [Test]
    procedure OneLogThenNext_ReachesRowThree()
    begin
        Initialize(3);
        Observe(true, 2, 'OneLogThenNext');
        Assert.AreEqual(StoodOnTwoTok + '|first=R2=202;A;R2=202;R3=203;R2=202;R1=201;||act=|3:203|after=||close=R3=203;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the host control set again after the action: the part is filled and read from row two; 302.
    [Test]
    procedure OneLogThenSet_StaysOnRowTwo()
    begin
        Initialize(3);
        Observe(true, 2, 'OneLogThenSet');
        Assert.AreEqual(StoodOnTwoTok + '|first=R2=202;A;R2=202;R3=203;R2=202;R1=201;||act=v;B3;b;/v;R2=302;R2=302;R3=303;R2=302;R1=301;|2:302|after=||close=R2=302;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the control set again after an action that only logs: the part is filled and read from row two; 302.
    [Test]
    procedure Plain_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: a read of the part between the action and the set changes nothing; 302.
    [Test]
    procedure PartRead_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'PartRead', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '202|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: a read of the host between the action and the set changes nothing; 302.
    [Test]
    procedure HostRead_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'HostRead', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + 'H1|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: Next and Previous on the part between the action and the set: the part is read from row two; 302.
    [Test]
    procedure NextPrevious_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'NextPrevious', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: Next on the part between the action and the set: the part is read from row three; 303.
    [Test]
    procedure PartNext_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'Next', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;R3=303;R3=303;R2=302;R1=301;|3:303|close=R3=303;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: First on the part between the action and the set: the part is read from row one; 301.
    [Test]
    procedure PartFirst_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'First', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;R1=301;R2=302;R3=303;R1=301;|1:301|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: a set that fills nothing and asks no update, between the action and the measured set: the part is read from row two; 302.
    [Test]
    procedure QuietSet_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'QuietSet', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=v;B5;b;/v;|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: a set that fills the part, then the measured set: both read from row two; 302.
    [Test]
    procedure SetTwice()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'FullSet', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=v;B5;b;/v;R2=502;R2=502;R3=503;R2=502;R1=501;|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: a second action before the set: the part is read from row two; 302.
    [Test]
    procedure ActionTwice_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', 'Action', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=R2=202;A;R2=202;R3=203;R2=202;R1=201;|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the control set again after an action with an empty body: the part is read from row two; 302.
    [Test]
    procedure EmptyBody_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'EmptyBody', '', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + '|act=R2=202;R2=202;R3=203;R2=202;R1=201;||between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the control set again after an action that filled the part: the part is read from row two; 302.
    [Test]
    procedure Refill_Set()
    begin
        Initialize(3);
        ObserveSet(2, 'Refill3', '', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + '|act=R2=202;B7;b;R2=702;R2=702;R3=703;R2=702;R1=701;||between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action leaves five rows: rows two to five are read, then two and one; 302.
    [Test]
    procedure Set_FiveRows()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 5, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;R2=302;R2=302;R3=303;R4=304;R5=305;R2=302;R1=301;|2:302|close=R2=302;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action leaves two rows: the part stays on row two; 302.
    [Test]
    procedure Set_TwoRows()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 2, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;R2=302;R2=302;R1=301;|2:302|close=R2=302;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action leaves one row: the part lands on row one; 301.
    [Test]
    procedure Set_OneRow()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 1, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;R1=301;|1:301|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action leaves no row: the part reads nothing and shows zero.
    [Test]
    procedure Set_NoRow()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 0, 1, false, 0);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;|0:0|close=|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action leaves twenty-five rows: rows two to twenty-one, then two, one, and two and twenty-one to
    //   twenty-five are read; 302.
    [Test]
    procedure Set_TwentyFiveRows()
    var
        Expected: Text;
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 25, 1, false, 1);
        Expected := SetOnTwoTok + ActOnTwoTok + '|between=|';
        Expected += '|again=v;B3;b;/v;R2=302;' + Reads(3, 2, 21) + 'R2=302;R1=301;R2=302;' + Reads(3, 21, 25) + '|2:302|close=R2=302;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action leaves the rows as they are: the part is read from row two; 302.
    [Test]
    procedure Set_RowsStay()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', -1, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action asks no update: the part is read from row two; 302.
    [Test]
    procedure Set_NoUpdate()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 0, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action asks an update that saves: read the same way; 302.
    [Test]
    procedure Set_UpdateTrue()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 1, true, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action asks two updates: read the same way; 302.
    [Test]
    procedure Set_TwoUpdates()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 2, false, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set after an action asks two updates that save: read the same way; 302.
    [Test]
    procedure Set_TwoUpdatesTrue()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 2, true, 1);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set leaves Rec on row two: row two is read once before the rest; 302.
    [Test]
    procedure Set_RecOnTwo()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 1, false, 2);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=||again=v;B3;b;/v;R2=302;R3=303;R2=302;R1=301;|2:302|close=R2=302;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: the set leaves Rec on row three: the part is read from row two; 302.
    [Test]
    procedure Set_RecOnThree()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 1, false, 3);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: the set leaves Rec on row three and asks no update: the part is read from row two; 302.
    [Test]
    procedure Set_RecOnThree_NoUpdate()
    begin
        Initialize(3);
        ObserveSet(2, 'OneLog', '', 3, 0, false, 3);
        Assert.AreEqual(SetOnTwoTok + ActOnTwoTok + '|between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of twenty-five, set again after an action: the part is read from row three with the new values; 303.
    [Test]
    procedure RowThreeOfTwentyFive_Set()
    var
        Expected: Text;
    begin
        Initialize(25);
        ObserveSet(3, 'OneLog', '', 25, 1, false, 1);
        Expected := '|set=B1;b;' + Reads(1, 1, 20) + 'R1=101;v;B2;b;/v;R3=203;' + Reads(2, 3, 22) + 'R3=203;R2=202;R1=201;|';
        Expected += '|act=R3=203;A;' + Reads(2, 3, 22) + 'R3=203;R2=202;R1=201;||between=|';
        Expected += '|again=v;B3;b;/v;R3=303;' + Reads(3, 3, 22) + 'R3=303;R2=302;R1=301;|3:303|close=R3=303;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: row ten of twenty, set again after an action: rows ten to twenty are read, then ten down to one; 310.
    [Test]
    procedure RowTenOfTwenty_Set()
    var
        Expected: Text;
    begin
        Initialize(20);
        ObserveSet(10, 'OneLog', '', 20, 1, false, 1);
        Expected := '|set=B1;b;' + Reads(1, 1, 20) + 'R1=101;v;B2;b;/v;R10=210;' + Reads(2, 10, 20) + Reads(2, 10, 1) + '|';
        Expected += '|act=R10=210;A;' + Reads(2, 10, 20) + Reads(2, 10, 1) + '||between=|';
        Expected += '|again=v;B3;b;/v;R10=310;' + Reads(3, 10, 20) + Reads(3, 10, 1) + '|10:310|close=R10=310;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // CLAIM: the control set again with no action before: the part is read from row two; 302.
    [Test]
    procedure NoAction_Set()
    begin
        Initialize(3);
        ObserveSet(2, '', '', 3, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + '|act=||between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: no action, the set leaves Rec on row three: the part is read from row two; 302.
    [Test]
    procedure NoAction_Set_RecOnThree()
    begin
        Initialize(3);
        ObserveSet(2, '', '', 3, 1, false, 3);
        Assert.AreEqual(SetOnTwoTok + '|act=||between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: no action, the set asks no update: the part is read from row two; 302.
    [Test]
    procedure NoAction_Set_NoUpdate()
    begin
        Initialize(3);
        ObserveSet(2, '', '', 3, 0, false, 1);
        Assert.AreEqual(SetOnTwoTok + '|act=||between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: no action, the set asks an update that saves: the part is read from row two; 302.
    [Test]
    procedure NoAction_Set_UpdateTrue()
    begin
        Initialize(3);
        ObserveSet(2, '', '', 3, 1, true, 1);
        Assert.AreEqual(SetOnTwoTok + '|act=||between=|' + AgainOnTwoTok, Trace, 'values and trigger calls');
    end;

    // CLAIM: no action, the set leaves five rows: rows two to five are read, then two and one; 302.
    [Test]
    procedure NoAction_Set_FiveRows()
    begin
        Initialize(3);
        ObserveSet(2, '', '', 5, 1, false, 1);
        Assert.AreEqual(SetOnTwoTok + '|act=||between=||again=v;B3;b;/v;R2=302;R2=302;R3=303;R4=304;R5=305;R2=302;R1=301;|2:302|close=R2=302;|', Trace, 'values and trigger calls');
    end;

    // CLAIM: row three of twenty-five, set again with no action: the part is read from row three with the new values; 303.
    [Test]
    procedure NoAction_RowThreeOfTwentyFive_Set()
    var
        Expected: Text;
    begin
        Initialize(25);
        ObserveSet(3, '', '', 25, 1, false, 1);
        Expected := '|set=B1;b;' + Reads(1, 1, 20) + 'R1=101;v;B2;b;/v;R3=203;' + Reads(2, 3, 22) + 'R3=203;R2=202;R1=201;|';
        Expected += '|act=||between=|';
        Expected += '|again=v;B3;b;/v;R3=303;' + Reads(3, 3, 22) + 'R3=303;R2=302;R1=301;|3:303|close=R3=303;|';
        Assert.AreEqual(Expected, Trace, 'values and trigger calls');
    end;

    // Rows: the rows of the part until the action.
    local procedure Initialize(Rows: Integer)
    var
        Head: Record "PAG HA Head";
        Row: Record "PAG HA Row";
    begin
        Row.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Trace := '';
        if Log.Take() <> '' then;
        Log.Plan(Rows, 1, false, 1);
    end;

    // Stood: the part stands on row Row before the change; else it moves there after it.
    local procedure Observe(Stood: Boolean; Row: Integer; Body: Text)
    var
        Card: TestPage "PAG HA Card";
    begin
        Card.OpenEdit();
        Note('open');
        if Stood then
            MoveTo(Card, Row);
        Note('before');
        Card.Factor.SetValue(2);
        Note('set');
        if not Stood then
            MoveTo(Card, Row);
        Note('moved');
        Act(Card, Body);
        Note('act');
        if not TryRead(Card) then
            Trace += 'ERROR ' + GetLastErrorText();
        Note('after');
        if not TryClose(Card) then
            Trace += 'ERROR ' + GetLastErrorText();
        Note('close');
    end;

    // The part stands on row Row when the control is set for the first time. Then the action Body (none: ''), the step Between,
    // and the set that is measured: it leaves NewRows rows, asks Updates updates and leaves Rec on row StandOn.
    local procedure ObserveSet(Row: Integer; Body: Text; Between: Text; NewRows: Integer; Updates: Integer; Saves: Boolean; StandOn: Integer)
    var
        Card: TestPage "PAG HA Card";
        i: Integer;
    begin
        Card.OpenEdit();
        for i := 2 to Row do
            Card.Lines.Next();
        Card.Factor.SetValue(2);
        Note('set');
        Act(Card, Body);
        Note('act');
        StepBetween(Card, Between, Body);
        Note('between');
        Log.Plan(NewRows, Updates, Saves, StandOn);
        Card.Factor.SetValue(3);
        Note('again');
        if not TryRead(Card) then
            Trace += 'ERROR ' + GetLastErrorText();
        if not TryClose(Card) then
            Trace += 'ERROR ' + GetLastErrorText();
        Note('close');
    end;

    local procedure StepBetween(var Card: TestPage "PAG HA Card"; Between: Text; Body: Text)
    begin
        case Between of
            'PartRead':
                Trace += Card.Lines.Figure.Value();
            'HostRead':
                Trace += Card."No.".Value();
            'NextPrevious':
                begin
                    Card.Lines.Next();
                    Card.Lines.Previous();
                end;
            'Next':
                Card.Lines.Next();
            'First':
                Card.Lines.First();
            'QuietSet':
                begin
                    Log.Plan(-1, 0, false, 0);
                    Card.Factor.SetValue(5);
                end;
            'FullSet':
                begin
                    Log.Plan(3, 1, false, 1);
                    Card.Factor.SetValue(5);
                end;
            'Action':
                Act(Card, Body);
        end;
    end;

    // The part's log entries for rows First to Last, up or down, with the given factor.
    local procedure Reads(Factor: Integer; First: Integer; Last: Integer) Result: Text
    var
        LineNo: Integer;
        Step: Integer;
    begin
        Step := 1;
        if Last < First then
            Step := -1;
        LineNo := First;
        while LineNo <> Last + Step do begin
            Result += 'R' + Format(LineNo) + '=' + Format(Factor * 100 + LineNo) + ';';
            LineNo += Step;
        end;
    end;

    [TryFunction]
    local procedure TryRead(var Card: TestPage "PAG HA Card")
    begin
        Trace += Card.Lines."Line No.".Value() + ':' + Card.Lines.Figure.Value();
    end;

    [TryFunction]
    local procedure TryClose(var Card: TestPage "PAG HA Card")
    begin
        Card.Close();
    end;

    local procedure MoveTo(var Card: TestPage "PAG HA Card"; Row: Integer)
    var
        i: Integer;
    begin
        for i := 2 to Row do
            Card.Lines.Next();
        Trace += Card.Lines."Line No.".Value();
    end;

    local procedure Act(var Card: TestPage "PAG HA Card"; Body: Text)
    begin
        case Body of
            'EmptyBody':
                Card.EmptyBody.Invoke();
            'OneLog':
                Card.OneLog.Invoke();
            'DoesNothing':
                Card.DoesNothing.Invoke();
            'Counts':
                Card.Counts.Invoke();
            'ReadsTable':
                Card.ReadsTable.Invoke();
            'WritesTable':
                Card.WritesTable.Invoke();
            'Fails':
                asserterror Card.Fails.Invoke();
            'ShowsMessage':
                Card.ShowsMessage.Invoke();
            'SetsVariable':
                Card.SetsVariable.Invoke();
            'UpdatesHost':
                Card.UpdatesHost.Invoke();
            'Refill3':
                Card.Refill3.Invoke();
            'Refill5':
                Card.Refill5.Invoke();
            'Refill2':
                Card.Refill2.Invoke();
            'Refill1':
                Card.Refill1.Invoke();
            'Refill0':
                Card.Refill0.Invoke();
            'Refill3Update':
                Card.Refill3Update.Invoke();
            'Refill3UpdateSave':
                Card.Refill3UpdateSave.Invoke();
            'Refill5Update':
                Card.Refill5Update.Invoke();
            'Refill3OnTwo':
                Card.Refill3OnTwo.Invoke();
            'Refill3OnLast':
                Card.Refill3OnLast.Invoke();
            'KeepsRows':
                Card.KeepsRows.Invoke();
            'KeepsRowsOnFirst':
                Card.KeepsRowsOnFirst.Invoke();
            'KeepsRowsUpdate':
                Card.KeepsRowsUpdate.Invoke();
            'AddsRow':
                Card.AddsRow.Invoke();
            'RefillTwice':
                Card.RefillTwice.Invoke();
            'RefillVariable':
                Card.RefillVariable.Invoke();
            'RefillOther':
                Card.RefillOther.Invoke();
            'AsksConfirm':
                Card.AsksConfirm.Invoke();
            'RunsModal':
                Card.RunsModal.Invoke();
            'RunsPage':
                Card.RunsPage.Invoke();
            'Commits':
                Card.Commits.Invoke();
            'ModifiesHead':
                Card.ModifiesHead.Invoke();
            'DeletesHead':
                Card.DeletesHead.Invoke();
            'MovesHost':
                Card.MovesHost.Invoke();
            'UpdatesHostSave':
                Card.UpdatesHostSave.Invoke();
            'SavesHost':
                Card.SavesHost.Invoke();
            'ClosesHost':
                Card.ClosesHost.Invoke();
            'Refill3UpdateTwice':
                Card.Refill3UpdateTwice.Invoke();
            'Refill3OnTwoUpdate':
                Card.Refill3OnTwoUpdate.Invoke();
            'Refill3OnTwoUpdateSave':
                Card.Refill3OnTwoUpdateSave.Invoke();
            'Refill3OnLastUpdate':
                Card.Refill3OnLastUpdate.Invoke();
            'Refill1Update':
                Card.Refill1Update.Invoke();
            'Refill25':
                Card.Refill25.Invoke();
            'RefillFiltered':
                Card.RefillFiltered.Invoke();
            'RefillDescending':
                Card.RefillDescending.Invoke();
            'OneLogTwice':
                ActTwice(Card, 'OneLog', 'OneLog');
            'Refill3ThenOneLog':
                ActTwice(Card, 'Refill3', 'OneLog');
            'OneLogThenNext':
                begin
                    Act(Card, 'OneLog');
                    Note('first');
                    Card.Lines.Next();
                end;
            'OneLogThenSet':
                begin
                    Act(Card, 'OneLog');
                    Note('first');
                    Log.Plan(3, 1, false, 1);
                    Card.Factor.SetValue(3);
                end;
        end;
    end;

    local procedure ActTwice(var Card: TestPage "PAG HA Card"; First: Text; Second: Text)
    begin
        Act(Card, First);
        Note('first');
        Act(Card, Second);
    end;

    local procedure Note(Step: Text)
    begin
        Trace += '|' + Step + '=' + Log.Take() + '|';
    end;

    [ConfirmHandler]
    procedure OnConfirm(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('C');
        Reply := true;
    end;

    [ModalPageHandler]
    procedure OnOtherModal(var Other: TestPage "PAG HA Other")
    begin
        Log.Add('P');
    end;

    [PageHandler]
    procedure OnOther(var Other: TestPage "PAG HA Other")
    begin
        Log.Add('P');
    end;

    [MessageHandler]
    procedure OnMessage(Text: Text[1024])
    begin
        Log.Add('M');
    end;
}
