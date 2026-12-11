// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own table 71976, pages 71977 to 71983, 71985 to 71987, 71990 and 71991, page extension 71984,
//   codeunit 71989 (a copy of the walker of pages/parts/PartOpenReadsTwiceOpenPage.al), test codeunit 71988
// local object: where a part opens when its OnOpenPage leaves Rec on a row other than the first of its view.
// Probe (al-runner issue 10534, review of runner PR 10543): PartOpenReadsTwiceOpenPage.al measured one shape: the plain ListPart
//   69913, whose OnOpenPage fills days 1 to 30 and ends with Get on day 2, on the ListPlus host 69918 by OpenEdit, whose
//   OnAfterGetRecord calls the part's procedure that asks CurrPage.Update(false). This file measures the shapes one fact away:
//   - the same host and part by OpenView, and by OpenEdit with two host rows;
//   - the part's procedure asking Update(true); a ListPlus host that asks nothing; a Card host that asks Update(false);
//   - a CardPart, a ListPart whose OnOpenPage comes from a page extension, and a ListPart over a stored table linked to its host
//     by SubPageLink (OnOpenPage: Get('A', day 2)), each on a ListPlus host that asks the part's Update(false) by OpenEdit.
//   Log as in PartOpenReadsTwiceOpenPage.al: O<day> where the part's OnOpenPage left Rec, U(G) for the part's procedure, P<day> for
//   each OnAfterGetRecord of the part. Each test opens the host once and closes it (a warm open: on BC 27.5 the first open of a
//   host in the session ran the part's OnOpenPage twice), then observes the part's row and the log of the second open, then the
//   log of Close.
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

// Host 71991 without its OnAfterGetRecord: nothing asks the part's Update.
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
