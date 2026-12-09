// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from pages/parts/PartOpenReadsTwiceShapes.al the codeunit "PAG OR Walker" (69902) and
//   the page "PAG OR Find Part" (69903); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own pages 69910 to 69919 and 69923, codeunit 69921 (a once-flag for the host's own Update), test
//   codeunit 69922
// local object: the part's OnOpenPage (where it leaves Rec) and the host's own CurrPage.Update are what the tests measure.
// Probe (al-runner issue 10489, review of runner PR 10509): PartOpenReadsTwiceShapes.al showed that when the OnAfterGetRecord of
//   a ListPlus or Card host calls a procedure of its ListPart that asks CurrPage.Update, the part reads twice at the open. Its
//   find part has no OnOpenPage, and its host asks no Update of its own. This file measures the shapes next to those:
//   - a find part (OnFindRecord, OnNextRecord) whose OnOpenPage fills days 28 to 32 and ends with FindFirst (Rec on day 28),
//     on a Card host by OpenView and a ListPlus host by OpenEdit; the same part ending with Get on day 29, on a Card host by
//     OpenView; a find part with an empty OnOpenPage on a ListPlus host by OpenEdit;
//   - a plain part (no OnFindRecord) whose OnOpenPage fills days 1 to 30 and ends with Get on day 2, on a ListPlus host;
//   - a ListPlus host whose OnAfterGetRecord asks its own CurrPage.Update(false) after the part's procedure, and one that asks
//     it before (once per test).
//   Log as in PartOpenReadsTwiceShapes.al, plus O<day> where the part's OnOpenPage left Rec, H when the host's
//   OnAfterGetRecord runs and HU when it asks its own Update. Each test observes the part's row and the log of the open, then
//   the log of Close.
// BC versions: 27-29

// Once per test: the host's own CurrPage.Update runs only the first time its OnAfterGetRecord asks, so a host read it causes
// does not ask again.
codeunit 69921 "PAG OP Once"
{
    SingleInstance = true;

    var
        Asked: Boolean;

    procedure Reset()
    begin
        Asked := false;
    end;

    procedure First(): Boolean
    begin
        if Asked then
            exit(false);
        Asked := true;
        exit(true);
    end;
}

// A find part whose OnOpenPage fills days 28 to 32 and ends with FindFirst: Rec on day 28.
page 69910 "PAG OP First Part"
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
        for No := 28 to 32 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.FindFirst();
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OR Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// The same part, its OnOpenPage ending with Get on day 29.
page 69911 "PAG OP Get Part"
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
        for No := 28 to 32 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(29));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OR Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// A find part with an empty OnOpenPage.
page 69912 "PAG OP Empty Part"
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
    begin
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OR Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// A plain part: OnOpenPage fills days 1 to 30 and ends with Get on day 2; no OnFindRecord or OnNextRecord.
page 69913 "PAG OP Plain Get Part"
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
        Walker: Codeunit "PAG OR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

// Card host of the FindFirst part.
page 69914 "PAG OP First Card Host"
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
            part(Lines; "PAG OP First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Card host of the Get part.
page 69915 "PAG OP Get Card Host"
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
            part(Lines; "PAG OP Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// ListPlus host of the FindFirst part.
page 69916 "PAG OP First Host"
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
            part(Lines; "PAG OP First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// ListPlus host of the empty-OnOpenPage part.
page 69917 "PAG OP Empty Host"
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
            part(Lines; "PAG OP Empty Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// ListPlus host of the plain Get part.
page 69918 "PAG OP Plain Get Host"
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
            part(Lines; "PAG OP Plain Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPlus host of PartOpenReadsTwiceShapes.al's find part that asks its own Update after the part's procedure.
page 69919 "PAG OP Own After Host"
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
            part(Lines; "PAG OR Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Walker.Add('H');
        CurrPage.Lines.Page.Ask('G');
        if Once.First() then begin
            Walker.Add('HU');
            CurrPage.Update(false);
        end;
    end;

    var
        Walker: Codeunit "PAG OR Walker";
        Once: Codeunit "PAG OP Once";
}

// The same host asking its own Update before the part's procedure.
page 69923 "PAG OP Own Before Host"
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
            part(Lines; "PAG OR Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Walker.Add('H');
        if Once.First() then begin
            Walker.Add('HU');
            CurrPage.Update(false);
        end;
        CurrPage.Lines.Page.Ask('G');
    end;

    var
        Walker: Codeunit "PAG OR Walker";
        Once: Codeunit "PAG OP Once";
}

codeunit 69922 "PAG OP Open Page Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // One host row A; the walker's settings as PartOpenReadsTwiceShapes.al's Initialize leaves them; the once-flag reset.
    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OR Walker";
        Once: Codeunit "PAG OP Once";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetAsk(1, false, false);
        Walker.Take();
        Once.Reset();
    end;

    // Initialize deletes the host rows too; this keeps the table empty for the other files that use it.
    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP First Card Host";
    begin
        Initialize();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_More5()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP Get Card Host";
    begin
        Initialize();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_More5()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP First Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_More5()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP Empty Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage_More5()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PlainPartGetDay2()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP Plain Get Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PlainPartGetDay2_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PlainPartGetDay2_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PlainPartGetDay2_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PlainPartGetDay2_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PlainPartGetDay2_More5()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP Own After Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_More5()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OP Own Before Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_More5()
    begin
        Observer.More();
    end;
}

