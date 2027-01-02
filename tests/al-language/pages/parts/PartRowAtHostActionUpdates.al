// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own tables 91426 and 91427, codeunits 91426 and 91427, pages 91426 and 91427
// local object: a Card host with one temporary ListPart whose rows the host's control and its action fill, with a log of every
//   OnAfterGetRecord of the part; PartRowAtHostAction.al has the actions with one Update or none.
// Fact: the client stands below the first row of the part when an action of the host runs. A CurrPage.Update of the host in the
//   action changes nothing in the reads of the part: alone, twice, before or after a fill, after an Update of the part, after a
//   filter on the part, with the client's row removed. Two Updates of the part, one of them Update(true), and a fill of
//   twenty-five rows are read from the client's row as well.
// Result: on BC 28.5 (local, the same cells as a standalone extension), the traces asserted below.
// A trace: R a read of the part's row, A the action starts, B and b the fill starts and ends; after the bar the close.
// al-runner issues 12572 and 13038.
// BC versions: 27-29

codeunit 91426 "PAG HA Update Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        BodyName: Text;
        Updates: Text;
        RowCount: Integer;
        StandOn: Integer;

    // The next fill of the part: its rows, the row it leaves Rec on, and its CurrPage.Update calls (F false, T true).
    procedure Plan(NewRowCount: Integer; NewStandOn: Integer; NewUpdates: Text)
    begin
        RowCount := NewRowCount;
        StandOn := NewStandOn;
        Updates := NewUpdates;
    end;

    procedure PlanBody(NewBody: Text)
    begin
        BodyName := NewBody;
    end;

    procedure Body(): Text
    begin
        exit(BodyName);
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    procedure Stand(): Integer
    begin
        exit(StandOn);
    end;

    procedure UpdateCalls(): Text
    begin
        exit(Updates);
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

table 91426 "PAG HA Update Head"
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

table 91427 "PAG HA Update Row"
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

page 91426 "PAG HA Update Part"
{
    PageType = ListPart;
    SourceTable = "PAG HA Update Row";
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
        Log: Codeunit "PAG HA Update Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Build(NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B');
        Rec.DeleteAll();
        for i := 1 to Log.Rows() do begin
            Rec.Init();
            Rec."Line No." := i;
            Rec.Insert();
        end;
        if Rec.Get(Log.Stand()) then;
        AskUpdates();
        Log.Add('b');
    end;

    procedure AskUpdates()
    var
        i: Integer;
    begin
        for i := 1 to StrLen(Log.UpdateCalls()) do
            CurrPage.Update(Log.UpdateCalls() [i] = 'T');
    end;

    procedure FilterRows()
    begin
        Rec.SetFilter("Line No.", '<=%1', 2);
    end;

    procedure Remove(LineNo: Integer)
    begin
        Rec.Get(LineNo);
        Rec.Delete();
        if Rec.Get(Log.Stand()) then;
    end;
}

page 91427 "PAG HA Update Card"
{
    PageType = Card;
    SourceTable = "PAG HA Update Head";

    layout
    {
        area(Content)
        {
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.Build(Factor);
                end;
            }
            part(Lines; "PAG HA Update Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    case Log.Body() of
                        'HostUpdateTwice':
                            begin
                                CurrPage.Update(false);
                                CurrPage.Update(false);
                            end;
                        'HostUpdateThenRefill':
                            begin
                                CurrPage.Update(false);
                                CurrPage.Lines.Page.Build(7);
                            end;
                        'RefillThenHostUpdate':
                            begin
                                CurrPage.Lines.Page.Build(7);
                                CurrPage.Update(false);
                            end;
                        'FilterThenHostUpdate':
                            begin
                                CurrPage.Lines.Page.FilterRows();
                                CurrPage.Update(false);
                            end;
                        'HostUpdateThenRemove':
                            begin
                                CurrPage.Update(false);
                                CurrPage.Lines.Page.Remove(2);
                            end;
                        'PartUpdateThenHostUpdate':
                            begin
                                CurrPage.Lines.Page.AskUpdates();
                                CurrPage.Update(false);
                            end;
                        'HostUpdateThenError':
                            begin
                                CurrPage.Update(false);
                                Error('stop');
                            end;
                        'Refill':
                            CurrPage.Lines.Page.Build(7);
                        'RemoveFirst':
                            CurrPage.Lines.Page.Remove(1);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG HA Update Log";
        Factor: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;
}

codeunit 91427 "PAG HA Update Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG HA Update Log";
        Assert: Codeunit Assert;

    // CLAIM: two host Updates: the part is read from row two as without one.
    [Test]
    procedure HostUpdateTwice()
    begin
        Act(3, 2, 'HostUpdateTwice', 3, 2, '', 'R2;A;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: a host Update, then a fill that leaves Rec on row two: read from row two.
    [Test]
    procedure HostUpdateThenRefill()
    begin
        Act(3, 2, 'HostUpdateThenRefill', 3, 2, '', 'R2;A;B;b;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: the same with the fill first.
    [Test]
    procedure RefillThenHostUpdate()
    begin
        Act(3, 2, 'RefillThenHostUpdate', 3, 2, '', 'R2;A;B;b;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: the fill leaves Rec on row one: row two is read once more first.
    [Test]
    procedure RefillOnFirstThenHostUpdate()
    begin
        Act(3, 2, 'RefillThenHostUpdate', 3, 1, '', 'R2;A;B;b;R2;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: a filter the code sets on the part is not taken over by the client: row three is read.
    [Test]
    procedure FilterThenHostUpdate()
    begin
        Act(3, 2, 'FilterThenHostUpdate', 3, 2, '', 'R2;A;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: a host Update, then the client's row removed: the client goes to row one.
    [Test]
    procedure HostUpdateThenRemove()
    begin
        Act(3, 2, 'HostUpdateThenRemove', 3, 1, '', 'R2;A;R1;R3;R1;|');
    end;

    // CLAIM: Update(false) of the part, then a host Update: row two is read once more first, as without the host Update.
    [Test]
    procedure PartUpdateThenHostUpdate()
    begin
        Act(3, 2, 'PartUpdateThenHostUpdate', 3, 2, 'F', 'R2;A;R2;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: an action that fails after a host Update gives its own error.
    [Test]
    procedure HostUpdateThenError()
    begin
        asserterror Act(3, 2, 'HostUpdateThenError', 3, 2, '', '');
        Assert.ExpectedError('stop');
    end;

    // CLAIM: row one removed by the action: read from row two, and nothing at the close.
    [Test]
    procedure FirstRowRemoved()
    begin
        Act(3, 2, 'RemoveFirst', 3, 2, '', 'R2;A;R2;R3;R2;|');
    end;

    // CLAIM: twenty-five rows filled again, the client on row three: twenty rows from row three, then back up.
    [Test]
    procedure TwentyFiveRowsFilledAgain()
    begin
        Act(25, 3, 'Refill', 25, 3, '',
            'R3;A;B;b;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R22;R3;R2;R1;|R3;');
    end;

    // CLAIM: twenty-five rows become three, the client on row three: read from row three back up.
    [Test]
    procedure TwentyFiveRowsBecomeThree()
    begin
        Act(25, 3, 'Refill', 3, 3, '', 'R3;A;B;b;R3;R2;R1;|R3;');
    end;

    // CLAIM: two Update(true) of the part: row two is read once more first, as with one.
    [Test]
    procedure UpdateTrueTwice()
    begin
        Act(3, 2, 'Refill', 3, 2, 'TT', 'R2;A;B;b;R2;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: Update(true), then Update(false) of the part: the same.
    [Test]
    procedure UpdateTrueThenFalse()
    begin
        Act(3, 2, 'Refill', 3, 2, 'TF', 'R2;A;B;b;R2;R2;R3;R2;R1;|R2;');
    end;

    // CLAIM: Update(false), then Update(true) of the part: the same.
    [Test]
    procedure UpdateFalseThenTrue()
    begin
        Act(3, 2, 'Refill', 3, 2, 'FT', 'R2;A;B;b;R2;R2;R3;R2;R1;|R2;');
    end;

    // The client goes to row Row of a part of Rows rows and the control is set; then the action runs.
    local procedure Act(Rows: Integer; Row: Integer; Body: Text; NewRows: Integer; NewRow: Integer; Updates: Text; Expected: Text)
    var
        Head: Record "PAG HA Update Head";
        Card: TestPage "PAG HA Update Card";
        Trace: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Commit();
        Log.PlanBody('');
        Log.Plan(Rows, 1, 'F');
        Card.OpenEdit();
        for i := 2 to Row do
            Card.Lines.Next();
        Card.Factor.SetValue(2);
        Log.PlanBody(Body);
        Log.Plan(NewRows, NewRow, Updates);
        if Log.Take() <> '' then;
        Card.Act.Invoke();
        Trace := Log.Take();
        Card.Close();
        Assert.AreEqual(Expected, Trace + '|' + Log.Take(), 'reads of the part');
    end;
}
