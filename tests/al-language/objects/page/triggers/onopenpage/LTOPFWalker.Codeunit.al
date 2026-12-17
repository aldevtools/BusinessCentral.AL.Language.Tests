// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own tables 71976 and 71909, pages 71977 to 71983, 71985 to 71987, 71990, 71991, 71910 to 71920,
//   71992 and 71993, page extension 71984, codeunit 71989 (a copy of the walker of pages/parts/PartOpenReadsTwiceOpenPage.al), test
//   codeunit 71988
// local object: where a part opens when its OnOpenPage leaves Rec on a row other than the first of its view.
// Probe (al-runner issue 10534, review of runner PR 10543): PartOpenReadsTwiceOpenPage.al measured one shape: the plain ListPart
//   69913, whose OnOpenPage fills days 1 to 30 and ends with Get on day 2, on the ListPlus host 69918 by OpenEdit, whose
//   OnAfterGetRecord calls the part's procedure that asks CurrPage.Update(false). This file measures the shapes one fact away:
//   - the same host and part by OpenView, and by OpenEdit with two host rows;
//   - the part's procedure asking Update(true); a ListPlus host that asks nothing; a Card host that asks Update(false);
//   - a CardPart, a ListPart whose OnOpenPage comes from a page extension, and a ListPart over a stored table linked to its host
//     by SubPageLink (OnOpenPage: Get('A', day 2)), each on a ListPlus host that asks the part's Update(false) by OpenEdit;
//   - Rec where the part's OnOpenPage leaves it, each on a ListPlus host that asks nothing, by OpenEdit: on the blank primary key
//     (row 0 of rows -2 to 2), on day 7 of a view it filtered to days 5 to 30, on day 2 as the last row it inserted (no Get), and on row 0, the blank
//     primary key Rec had before, as the last row it inserted (no Get) of rows -2 to 2;
//   - a part that logs OnAfterGetCurrRecord: two days on a Card host that asks nothing, by OpenView, and 30 days on the ListPlus
//     host that asks Update(false);
//   - the linked stored part on a Document host that asks the part's Update(false).
//   Log as in PartOpenReadsTwiceOpenPage.al: O<day> where the part's OnOpenPage left Rec, U(G) for the part's procedure, P<day> for
//   each OnAfterGetRecord of the part, C<day> for its OnAfterGetCurrRecord where it logs that (the Integer part logs its row
//   number). Each test opens the host once and closes it (a warm open: on BC 27.5 the first open of a host in the session ran
//   the part's OnOpenPage twice), then observes the part's row and the log of the second open, then the log of Close.
// BC versions: 27-29

table 71976 "LT OPF Stored Day"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Day; Date) { }
        field(3; "Day No."; Integer) { }
    }

    keys
    {
        key(PK; Code, Day) { Clustered = true; }
    }
}

// A copy of the walker codeunit 69924 of PartOpenReadsTwiceOpenPage.al (Add, Take, DayNo, DayOf): a SingleInstance codeunit serves
// one test codeunit, so this file has its own.
codeunit 71989 "LT OPF Walker"
{
    SingleInstance = true;

    var
        Entries: Text;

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
}

// A copy of PartOpenReadsTwiceOpenPage.al page 69913 "PAG OP Plain Get Part" (the cell OpenEdit_ListPlus_PlainPartGetDay2), on
// this file's walker.
page 71990 "LT OPF Plain Get Part"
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
        Walker: Codeunit "LT OPF Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

// A copy of PartOpenReadsTwiceOpenPage.al page 69918 "PAG OP Plain Get Host", with this file's part.
page 71991 "LT OPF Plain Get Host"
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
            part(Lines; "LT OPF Plain Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Part 71990 with its procedure asking Update(true).
page 71977 "LT OPF True Part"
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
        Walker: Codeunit "LT OPF Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(true);
    end;
}

page 71978 "LT OPF True Host"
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
            part(Lines; "LT OPF True Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Host 71991 without its OnAfterGetRecord: nothing asks the part's Update (the part's Ask is never called).
page 71979 "LT OPF Quiet Host"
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
            part(Lines; "LT OPF Plain Get Part") { ApplicationArea = All; }
        }
    }
}

// Host 71991 as a Card.
page 71980 "LT OPF Card Host"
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
            part(Lines; "LT OPF Plain Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Part 71990 as a CardPart.
page 71981 "LT OPF Card Part"
{
    PageType = CardPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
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
        Walker: Codeunit "LT OPF Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

page 71982 "LT OPF Card Part Host"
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
            part(Lines; "LT OPF Card Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Part 71990 without an OnOpenPage of its own; page extension 71984 adds the same OnOpenPage.
page 71983 "LT OPF Ext Part"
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
        Walker: Codeunit "LT OPF Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

pageextension 71984 "LT OPF Ext Part Open" extends "LT OPF Ext Part"
{
    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 30 do begin
            Rec.Init();
            Rec.Day := ExtWalker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(ExtWalker.DayOf(2));
        ExtWalker.Add('O' + Format(ExtWalker.DayNo(Rec.Day)));
    end;

    var
        ExtWalker: Codeunit "LT OPF Walker";
}

page 71985 "LT OPF Ext Host"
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
            part(Lines; "LT OPF Ext Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPart over the stored table 71976, linked to its host by Code; its OnOpenPage gets row A, day 2 (the test stores days 1
// to 30 of host row A).
page 71986 "LT OPF Stored Part"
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
        Walker: Codeunit "LT OPF Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

page 71987 "LT OPF Stored Host"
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
            part(Lines; "LT OPF Stored Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A temporary table keyed by an Integer, for a row on the blank primary key (0) that is not the first of the view.
table 71909 "LT OPF Number Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// A ListPart whose OnOpenPage fills rows -2 to 2 and gets row 0, the blank primary key, the third row of its view.
page 71910 "LT OPF Blank Get Part"
{
    PageType = ListPart;
    SourceTable = "LT OPF Number Row";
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
        for No := -2 to 2 do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        Rec.Get(0);
        Walker.Add('O' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPF Walker";
}

// A ListPlus host that asks nothing of its part (as 71979).
page 71911 "LT OPF Blank Get Host"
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
            part(Lines; "LT OPF Blank Get Part") { ApplicationArea = All; }
        }
    }
}

// Part 71990 whose OnOpenPage filters its view to days 5 to 30 before it gets day 7: the first row of the view is day 5.
page 71912 "LT OPF Range Get Part"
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
        for No := 1 to 30 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.SetRange(Day, Walker.DayOf(5), Walker.DayOf(30));
        Rec.Get(Walker.DayOf(7));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPF Walker";
}

page 71913 "LT OPF Range Get Host"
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
            part(Lines; "LT OPF Range Get Part") { ApplicationArea = All; }
        }
    }
}

// Part 71990 whose OnOpenPage inserts days 3 to 30, then days 1 and 2, and reads no row: Rec stays on day 2, the last row it inserted.
page 71914 "LT OPF Insert Part"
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
        for No := 3 to 30 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        for No := 1 to 2 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPF Walker";
}

page 71915 "LT OPF Insert Host"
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
            part(Lines; "LT OPF Insert Part") { ApplicationArea = All; }
        }
    }
}

// A ListPart whose OnOpenPage fills days 1 and 2 and gets day 2; it logs OnAfterGetCurrRecord as C<day> too.
page 71916 "LT OPF Two Day Part"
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
        Walker: Codeunit "LT OPF Walker";
}

// A Card host that asks nothing of its part; the test opens it by OpenView.
page 71917 "LT OPF Two Day Card Host"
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
            part(Lines; "LT OPF Two Day Part") { ApplicationArea = All; }
        }
    }
}

// Part 71990 that logs OnAfterGetCurrRecord as C<day> too.
page 71918 "LT OPF Current Part"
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

    trigger OnAfterGetCurrRecord()
    begin
        Walker.Add('C' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "LT OPF Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

// Host 71991 with part 71918.
page 71919 "LT OPF Current Host"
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
            part(Lines; "LT OPF Current Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Host 71987 as a Document.
page 71920 "LT OPF Document Host"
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
            part(Lines; "LT OPF Stored Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Part 71910 whose OnOpenPage inserts rows 1, 2, -2, -1 and 0 and reads no row: Rec ends on row 0, the blank primary key it had
// before the inserts, the last row it inserted and the third row of its view.
page 71992 "LT OPF Zero Kept Part"
{
    PageType = ListPart;
    SourceTable = "LT OPF Number Row";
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
        for No := 1 to 2 do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        for No := -2 to 0 do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        Walker.Add('O' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPF Walker";
}

page 71993 "LT OPF Zero Kept Host"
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
            part(Lines; "LT OPF Zero Kept Part") { ApplicationArea = All; }
        }
    }
}

codeunit 71988 "LT OPF Shape Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // Host rows A (and B with two rows); the stored days 1 to 30 of row A; an empty log.
    local procedure Initialize(HostRows: Integer)
    var
        HostRow: Record "LT SF Day Host";
        Stored: Record "LT OPF Stored Day";
        Walker: Codeunit "LT OPF Walker";
        No: Integer;
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        if HostRows > 1 then begin
            HostRow.Code := 'B';
            HostRow.Insert();
        end;
        Stored.DeleteAll();
        for No := 1 to 30 do begin
            Stored.Init();
            Stored.Code := 'A';
            Stored.Day := Walker.DayOf(No);
            Stored."Day No." := No;
            Stored.Insert();
        end;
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

    // The part's read from day 2 on a page of 20 rows: days 2 to 21, day 2 again, then the row above it, day 1.
    local procedure ReadFromDay2() Log: Text
    var
        No: Integer;
    begin
        for No := 2 to 21 do
            Log += 'P' + Format(No) + ';';
        Log += 'P2;P1;';
    end;

    // The read from day 7 of the view the OnOpenPage filtered to days 5 to 30: days 7 to 26, day 7 again, then the rows above it.
    local procedure ReadFromDay7() Log: Text
    var
        No: Integer;
    begin
        for No := 7 to 26 do
            Log += 'P' + Format(No) + ';';
        Log += 'P7;P6;P5;';
    end;

    [Test]
    procedure OpenView_ListPlus_PlainPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Plain Get Host";
    begin
        Initialize(1);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_TwoHostRows_PlainPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Plain Get Host";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', 'A|2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_UpdateTrue_PlainPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF True Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_NoAsk_PlainPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Quiet Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_PlainPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Card Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_CardPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Card Part Host";
    begin
        Initialize(1);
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

    [Test]
    procedure OpenEdit_ListPlus_ExtensionOnOpenPageGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Ext Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_LinkedStoredPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Stored Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_NoAsk_BlankKeyGetRow0()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Blank Get Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '0|O0;P0;P1;P2;P0;P-1;P-2;');
        Observer.Expect('close', 'P0;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_NoAsk_RangeGetDay7()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Range Get Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '7|O7;' + ReadFromDay7());
        Observer.Expect('close', 'P7;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_NoAsk_InsertLeavesDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Insert Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_NoAsk_TwoDaysGetDay2_CurrRecord()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Two Day Card Host";
    begin
        Initialize(1);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;P1;P2;P2;C2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_GetDay2_CurrRecord()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Current Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;P2;C2;' + ReadFromDay2() + 'P2;P2;C2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Document_LinkedStoredPartGetDay2()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Document Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + ReadFromDay2() + 'P2;' + ReadFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_NoAsk_ZeroKeptInsert()
    var
        Walker: Codeunit "LT OPF Walker";
        Host: TestPage "LT OPF Zero Kept Host";
    begin
        Initialize(1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '0|O0;P0;P1;P2;P0;P-1;P-2;');
        Observer.Expect('close', 'P0;');
        Observer.Verify();
    end;
}
