// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); from pages/parts/PartOpenOnGetRowShapes.al the table "LT OPF Stored Day" (71976); own tables 76760
//   and 76761, codeunits 76766 (walker), 76767 (event subscriber) and 76768 (tests), pages 76765 to 76785
// local object: where a part opens when its OnOpenPage leaves Rec on a row other than the first of its view, at the limits of the
//   states PartOpenOnGetRowShapes.al measured.
// Probe (al-runner issue 10534, review of runner PR 10543, round 3): PartOpenOnGetRowShapes.al measured one fact at a time away
//   from the cell of PartOpenReadsTwiceOpenPage.al. This file measures:
//   - the facts together: a Document host with a stored, linked part, flipping the route, the part type and the Update argument
//     (the last cell flips all three);
//   - the rows around the row Rec was left on, with a ListPart that fills days 1 to N and gets day K on a ListPlus host that asks
//     nothing: 1, 2, 10, 19, 20 and 21 rows above it (5 below), and 0, 1, 2, 10, 19, 20 and 21 rows below it (2 above); the same
//     over a secondary key read descending; two of them on a host that asks the part's Update(false);
//   - where Rec was moved and what the part's code does: a subscriber of OnOpenPageEvent that fills and gets day 2 (the part has
//     no OnOpenPage), a host with a second part, an editable part whose asked procedure modifies its row (a table trigger runs)
//     before Update(false), and a part whose OnAfterGetRecord sets a global the page shows;
//   - a Worksheet host, without and with the ask;
//   - the test's calls after the open and before Close: the part's First or Next, and the host's Next on its only row (it
//     answers No), on a host that asks nothing, on a host that asks Update(false), and on a Card host by OpenView whose part logs
//     OnAfterGetCurrRecord.
//   Log as in PartOpenOnGetRowShapes.al: O<n> where the OnOpenPage (or the subscriber) left Rec, U(G) for the part's procedure,
//   M<n> for the table's OnModify (E(<error>) if it raises), P<n> for each OnAfterGetRecord of the part, Q<n> for the second part, C<n> for
//   OnAfterGetCurrRecord. Each test opens the host once and closes it (a warm open), then observes the part's row and the log of
//   the second open, the result of each call after it, and the log of Close.
// Result: asserted. BC 27.5, 28.5 and 29.0 gave the same values (observe round, run 48766124596).
// BC versions: 27-29

// Rows numbered by No. with a secondary key on Seq (Seq = No): a view over Seq read descending puts the higher numbers first.
table 76760 "LT OPL Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// Days with a note; OnModify logs M<day>.
table 76761 "LT OPL Logged Day"
{
    TableType = Temporary;

    fields
    {
        field(1; Day; Date) { }
        field(2; "Day No."; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Day) { Clustered = true; }
    }

    trigger OnModify()
    var
        Walker: Codeunit "LT OPL Walker";
    begin
        Walker.Add('M' + Format(Walker.DayNo(Day)));
    end;
}

// The log (Add, Take), the days (DayNo, DayOf) and the setup a test sets for its parts: Rows (N), Target (K) and AskKind (1 asks
// Update(false), 2 asks Update(true)).
codeunit 76766 "LT OPL Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        Kind: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure DayNo(Day: Date): Integer
    begin
        exit(Day - DMY2Date(1, 1, 2030) + 1);
    end;

    procedure DayOf(No: Integer): Date
    begin
        exit(DMY2Date(1, 1, 2030) + No - 1);
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewKind: Integer)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        Kind := NewKind;
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    procedure Target(): Integer
    begin
        exit(TargetNo);
    end;

    procedure AskKind(): Integer
    begin
        exit(Kind);
    end;

    // The Update the walker's AskKind asks of a part.
    procedure Ask(var Save: Boolean): Boolean
    begin
        Save := Kind = 2;
        exit(Kind <> 0);
    end;
}

// OnOpenPageEvent of part 76774: fills days 1 to 30 and gets day 2 through the event's Rec (the part has no OnOpenPage).
codeunit 76767 "LT OPL Open Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"LT OPL Event Part", 'OnOpenPageEvent', '', false, false)]
    local procedure FillAndGet(var Rec: Record "LT SF Day Row")
    var
        Walker: Codeunit "LT OPL Walker";
        No: Integer;
    begin
        for No := 1 to 30 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;
}

// A ListPart whose OnOpenPage fills days 1 to Rows and gets day Target (the walker's setup).
page 76765 "LT OPL Count Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Walker.Rows() do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(Walker.Target()));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";

    procedure Ask(Who: Text)
    var
        Save: Boolean;
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Ask(Save) then
            CurrPage.Update(Save);
    end;
}

// A ListPlus host that asks nothing of its part.
page 76766 "LT OPL Count Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Count Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host whose OnAfterGetRecord calls the part's procedure.
page 76767 "LT OPL Count Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Count Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPart over Seq descending whose OnOpenPage fills rows 1 to Rows (Seq = No.) and gets row Target.
page 76768 "LT OPL Desc Part"
{
    PageType = ListPart;
    SourceTable = "LT OPL Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        Rec.SetCurrentKey(Seq);
        Rec.Ascending(false);
        for No := 1 to Walker.Rows() do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Seq := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.Target());
        Walker.Add('O' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPL Walker";
}

page 76769 "LT OPL Desc Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Desc Part") { ApplicationArea = All; }
        }
    }
}

// A ListPart over the stored days of its host's row; OnOpenPage gets day 2 of row A.
page 76770 "LT OPL Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT OPF Stored Day";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Get('A', Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";

    procedure Ask(Who: Text)
    var
        Save: Boolean;
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Ask(Save) then
            CurrPage.Update(Save);
    end;
}

// Part 76770 as a CardPart.
page 76771 "LT OPL Stored Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPF Stored Day";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("Day No."; Rec."Day No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Get('A', Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";

    procedure Ask(Who: Text)
    var
        Save: Boolean;
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Ask(Save) then
            CurrPage.Update(Save);
    end;
}

// A Document host linked to part 76770 by Code, whose OnAfterGetRecord calls the part's procedure.
page 76772 "LT OPL Stored Doc Host"
{
    PageType = Document;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Stored Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Host 76772 with the CardPart 76771.
page 76773 "LT OPL Stored Card Doc Host"
{
    PageType = Document;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Stored Card Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPart without OnOpenPage: the subscriber 76767 fills it and gets day 2.
page 76774 "LT OPL Event Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";
}

page 76775 "LT OPL Event Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Event Part") { ApplicationArea = All; }
        }
    }
}

// A second ListPart whose OnOpenPage fills days 1 to 5 and finds the first; it logs Q<day>.
page 76776 "LT OPL Second Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 5 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('Q' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";
}

// Host 76767 with the second part 76776 after the first.
page 76777 "LT OPL Two Part Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Count Part") { ApplicationArea = All; }
            part(Other; "LT OPL Second Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// An editable ListPart over table 76761: OnOpenPage fills days 1 to 30 and gets day 2; its procedure modifies the row (the
// table's OnModify runs) before it asks Update(false).
page 76778 "LT OPL Edit Part"
{
    PageType = ListPart;
    SourceTable = "LT OPL Logged Day";
    SourceTableTemporary = true;
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 30 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.Note := 'Asked';
        if not TryModify() then begin
            Walker.Add('E(' + GetLastErrorText() + ')');
            ClearLastError();
        end;
        CurrPage.Update(false);
    end;

    // Modify(true) of the row the part stands on; false when it raises (the procedure logs E(<error>) and goes on).
    [TryFunction]
    local procedure TryModify()
    begin
        Rec.Modify(true);
    end;
}

page 76779 "LT OPL Edit Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Edit Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Part 76765 fixed to days 1 to 30 and day 2, whose OnAfterGetRecord sets the global ShownNo the page shows.
page 76780 "LT OPL Global Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
                field(Shown; ShownNo) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 30 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        ShownNo := Walker.DayNo(Rec.Day);
        Walker.Add('P' + Format(ShownNo));
    end;

    var
        Walker: Codeunit "LT OPL Walker";
        ShownNo: Integer;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

page 76781 "LT OPL Global Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Global Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A Worksheet host that asks nothing of part 76765.
page 76782 "LT OPL Sheet Host"
{
    PageType = Worksheet;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT OPL Count Part") { ApplicationArea = All; }
        }
    }
}

// Host 76782 whose OnAfterGetRecord calls the part's procedure.
page 76783 "LT OPL Sheet Ask Host"
{
    PageType = Worksheet;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT OPL Count Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPart whose OnOpenPage fills days 1 and 2 and gets day 2; it logs OnAfterGetCurrRecord as C<day>.
page 76784 "LT OPL Current Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 2 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Walker.Add('C' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPL Walker";
}

// A Card host that asks nothing of part 76784; the tests open it by OpenView.
page 76785 "LT OPL Current Card Host"
{
    PageType = Card;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPL Current Part") { ApplicationArea = All; }
        }
    }
}

codeunit 76768 "LT OPL Limit Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // Host row A; the stored days 1 to 30 of row A; the parts' setup; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer; AskKind: Integer)
    var
        HostRow: Record "LT SF Day Host";
        Stored: Record "LT OPF Stored Day";
        Walker: Codeunit "LT OPL Walker";
        No: Integer;
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Stored.DeleteAll();
        for No := 1 to 30 do begin
            Stored.Init();
            Stored.Code := 'A';
            Stored.Day := Walker.DayOf(No);
            Stored."Day No." := No;
            Stored.Insert();
        end;
        Walker.Setup(Rows, Target, AskKind);
        Walker.Take();
    end;

    // The rows other files use stay as they were: no host row, no stored day.
    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
        Stored: Record "LT OPF Stored Day";
    begin
        HostRow.DeleteAll();
        Stored.DeleteAll();
    end;

    // The log of OnAfterGetRecord (Prefix P for the part, Q for the second part) from row FromNo to row ToNo, either way.
    local procedure Reads(Prefix: Text; FromNo: Integer; ToNo: Integer) Log: Text
    var
        No: Integer;
    begin
        if FromNo <= ToNo then
            for No := FromNo to ToNo do
                Log += Prefix + Format(No) + ';'
        else
            for No := FromNo downto ToNo do
                Log += Prefix + Format(No) + ';';
    end;

    // The stored, linked Document cell by OpenView.
    [Test]
    procedure OpenView_Document_StoredListPart_UpdateFalse()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Stored Doc Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The stored, linked Document cell with a CardPart.
    [Test]
    procedure OpenEdit_Document_StoredCardPart_UpdateFalse()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Stored Card Doc Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);P2;P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The stored, linked Document cell asking Update(true).
    [Test]
    procedure OpenEdit_Document_StoredListPart_UpdateTrue()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Stored Doc Host";
    begin
        Initialize(30, 2, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // All three flips together: OpenView, a CardPart, Update(true).
    [Test]
    procedure OpenView_Document_StoredCardPart_UpdateTrue()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Stored Card Doc Host";
    begin
        Initialize(30, 2, 2);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);P2;P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 1 rows above day 2, 5 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above1_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(7, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 7) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 5 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(8, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 8) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 10 rows above day 11, 5 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above10_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(16, 11, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '11|O11;' + Reads('P', 11, 16) + Reads('P', 11, 1));
        Observer.Expect('close', 'P11;');
        Observer.Verify();
    end;

    // 19 rows above day 20, 5 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above19_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(25, 20, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '20|O20;' + Reads('P', 20, 25) + Reads('P', 20, 1));
        Observer.Expect('close', 'P20;');
        Observer.Verify();
    end;

    // 20 rows above day 21, 5 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above20_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(26, 21, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '21|O21;' + Reads('P', 21, 26) + Reads('P', 21, 1));
        Observer.Expect('close', 'P21;');
        Observer.Verify();
    end;

    // 21 rows above day 22, 5 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above21_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(27, 22, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '22|O22;' + Reads('P', 22, 27) + Reads('P', 22, 2));
        Observer.Expect('close', 'P22;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 0 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below0()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(3, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 1 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below1()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(4, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;P3;' + Reads('P', 4, 1));
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 2 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below2()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(5, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;P3;P4;P5;P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 10 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below10()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(13, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 13) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 19 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below19()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(22, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 20 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below20()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(23, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 21 below; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_Above2_Below21()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
    begin
        Initialize(24, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Over Seq descending: 1 rows above row 6, 5 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above1_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(7, 6, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '6|O6;P6;' + Reads('P', 6, 1) + 'P6;P7;');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 6, 5 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(8, 6, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '6|O6;P6;' + Reads('P', 6, 1) + 'P6;P7;P8;');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Over Seq descending: 10 rows above row 6, 5 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above10_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(16, 6, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '6|O6;P6;' + Reads('P', 6, 1) + Reads('P', 6, 16));
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Over Seq descending: 19 rows above row 6, 5 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above19_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(25, 6, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '6|O6;P6;' + Reads('P', 6, 1) + Reads('P', 6, 25));
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Over Seq descending: 20 rows above row 6, 5 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above20_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(26, 6, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '6|O6;P6;' + Reads('P', 6, 1) + Reads('P', 6, 26));
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Over Seq descending: 21 rows above row 6, 5 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above21_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(27, 6, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '6|O6;P6;' + Reads('P', 6, 1) + Reads('P', 6, 26));
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 1, 0 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below0()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(3, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;P1;P1;P2;P3;');
        Observer.Expect('close', 'P1;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 2, 1 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below1()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(4, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;P2;' + Reads('P', 1, 4));
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 3, 2 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below2()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(5, 3, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;P3;P3;P2;P1;P3;P4;P5;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 11, 10 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below10()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(13, 11, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '11|O11;P11;' + Reads('P', 11, 1) + 'P11;P12;P13;');
        Observer.Expect('close', 'P11;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 20, 19 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below19()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(22, 20, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '20|O20;P20;' + Reads('P', 20, 1) + 'P20;P21;P22;');
        Observer.Expect('close', 'P20;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 21, 20 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below20()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(23, 21, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '21|O21;P21;' + Reads('P', 21, 2) + 'P21;P22;P23;');
        Observer.Expect('close', 'P21;');
        Observer.Verify();
    end;

    // Over Seq descending: 2 rows above row 22, 21 below.
    [Test]
    procedure OpenEdit_ListPlus_Desc_Above2_Below21()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Desc Host";
    begin
        Initialize(24, 22, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '22|O22;P22;' + Reads('P', 22, 3) + 'P22;P23;P24;');
        Observer.Expect('close', 'P22;');
        Observer.Verify();
    end;

    // 21 rows above day 22, 5 below; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPlus_UpdateFalse_Above21_Below5()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Ask Host";
    begin
        Initialize(27, 22, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '22|O22;U(G);' + Reads('P', 22, 27) + Reads('P', 22, 2) + 'P22;' + Reads('P', 22, 27) + Reads('P', 22, 2));
        Observer.Expect('close', 'P22;');
        Observer.Verify();
    end;

    // 2 rows above day 3, 21 below; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPlus_UpdateFalse_Above2_Below21()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Ask Host";
    begin
        Initialize(24, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // A subscriber of OnOpenPageEvent fills the part and gets day 2; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_SubscriberGetDay2()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Event Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A host with a second part; the host asks the first part Update(false).
    [Test]
    procedure OpenEdit_ListPlus_TwoParts_UpdateFalse()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Two Part Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '/' + Host.Other."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/1|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 1, 5) + 'Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // An editable part whose procedure modifies day 2 (OnModify runs) before Update(false).
    [Test]
    procedure OpenEdit_ListPlus_EditablePart_ModifyThenUpdateFalse()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Edit Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);M2;' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A part whose OnAfterGetRecord sets the global it shows; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPlus_GlobalShown_UpdateFalse()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Global Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '/' + Host.Lines.Shown.Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A Worksheet host that asks nothing; the part fills days 1 to 3 and gets day 2.
    [Test]
    procedure OpenEdit_Worksheet_NoAsk_Rows3GetDay2()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Sheet Host";
    begin
        Initialize(3, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;P3;P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A Worksheet host that asks Update(false).
    [Test]
    procedure OpenEdit_Worksheet_UpdateFalse_GetDay2()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Sheet Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The part's First, then Close; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
        Result: Text;
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryFirstCountHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's Next, then Close; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
        Result: Text;
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryNextCountHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // The host's Next on its only row (No), then Close; nothing asks.
    [Test]
    procedure OpenEdit_ListPlus_NoAsk_HostNextNo_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Host";
        Result: Text;
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryHostnextCountHost(Host, Result) then
            Observer.Observe('hostnext', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('hostnext error');
            Observer.Observe('hostnext', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'No|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The part's Next, then Close; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPlus_UpdateFalse_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryNextCountAskHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // The host's Next on its only row (No), then Close; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPlus_UpdateFalse_HostNextNo_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Count Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryHostnextCountAskHost(Host, Result) then
            Observer.Observe('hostnext', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('hostnext error');
            Observer.Observe('hostnext', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'No|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The part's First, then Close; a Card host by OpenView, the part logs OnAfterGetCurrRecord.
    [Test]
    procedure OpenView_Card_CurrRecord_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Current Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryFirstCurrentCardHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;P1;P2;P2;C2;');
        Observer.Expect('first', 'Yes|1|P1;P1;C1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host's Next on its only row (No), then Close; the same Card host.
    [Test]
    procedure OpenView_Card_CurrRecord_HostNextNo_ThenClose()
    var
        Walker: Codeunit "LT OPL Walker";
        Host: TestPage "LT OPL Current Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        if TryHostnextCurrentCardHost(Host, Result) then
            Observer.Observe('hostnext', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('hostnext error');
            Observer.Observe('hostnext', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;P1;P2;P2;C2;');
        Observer.Expect('hostnext', 'No|2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstCountHost(var Host: TestPage "LT OPL Count Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."Day No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextCountHost(var Host: TestPage "LT OPL Count Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."Day No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryHostnextCountHost(var Host: TestPage "LT OPL Count Host"; var Result: Text)
    begin
        Result := Format(Host.Next()) + '|' + Host.Lines."Day No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextCountAskHost(var Host: TestPage "LT OPL Count Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."Day No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryHostnextCountAskHost(var Host: TestPage "LT OPL Count Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Next()) + '|' + Host.Lines."Day No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstCurrentCardHost(var Host: TestPage "LT OPL Current Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."Day No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryHostnextCurrentCardHost(var Host: TestPage "LT OPL Current Card Host"; var Result: Text)
    begin
        Result := Format(Host.Next()) + '|' + Host.Lines."Day No.".Value();
    end;
}
