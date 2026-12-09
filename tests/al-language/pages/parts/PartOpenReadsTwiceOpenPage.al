// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69924 (the walker and log of pages/parts/PartOpenReadsTwiceShapes.al, copied) and
//   page 69925 (that file's find part), pages 69910 to 69919 and 69923, codeunit 69921 (a once-flag for the host's own
//   Update), test codeunit 69922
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
//   OnAfterGetRecord runs and HU when it asks its own Update. Each test opens the host once and closes it (a warm open), then
//   observes the part's row and the log of the second open, then the log of Close.
// BC versions: 27-29

// The walker and log of PartOpenReadsTwiceShapes.al, a copy of this file's own (a SingleInstance codeunit serves one test codeunit).
codeunit 69924 "PAG OP Walker"
{
    // SingleInstance: the parts and the test share the log and the settings a test makes. The position stays in the part's
    // own variable.
    SingleInstance = true;

    var
        Entries: Text;
        Updates: Integer;
        Saves: Boolean;
        KeepRows: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    // The part's procedure calls CurrPage.Update(NewSaves) NewUpdates times and empties its rows unless NewKeepRows.
    procedure SetAsk(NewUpdates: Integer; NewSaves: Boolean; NewKeepRows: Boolean)
    begin
        Updates := NewUpdates;
        Saves := NewSaves;
        KeepRows := NewKeepRows;
    end;

    procedure AskedUpdates(): Integer
    begin
        exit(Updates);
    end;

    procedure AskedSaves(): Boolean
    begin
        exit(Saves);
    end;

    procedure KeepsRows(): Boolean
    begin
        exit(KeepRows);
    end;

    procedure DayNo(Day: Date): Integer
    begin
        exit(Day - DMY2Date(1, 1, 2030) + 1);
    end;

    procedure DayOf(No: Integer): Date
    begin
        exit(DMY2Date(1, 1, 2030) + No - 1);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        No: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := DayOf(30);
        No := DayNo(Pos);
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (No >= 1) and (No <= 60);
                    '>':
                        if No < 60 then begin
                            No += 1;
                            Found := true;
                        end;
                    '<':
                        if No > 1 then begin
                            No -= 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            No := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            No := 60;
                            Found := true;
                        end;
                end;
        if Found then begin
            Pos := DayOf(No);
            Fill(Row, Pos);
        end;
        Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        No: Integer;
        Target: Integer;
    begin
        Pos := Row.Day;
        No := DayNo(Pos);
        Target := No + Steps;
        if Target < 1 then
            Target := 1;
        if Target > 60 then
            Target := 60;
        if Target <> No then begin
            Pos := DayOf(Target);
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Target - No) + ':' + Format(DayNo(Pos)));
        exit(Target - No);
    end;

    local procedure Fill(var Row: Record "LT SF Day Row" temporary; Day: Date)
    begin
        if not Row.Get(Day) then begin
            Row.Init();
            Row.Day := Day;
            Row."Day No." := DayNo(Day);
            Row.Insert();
        end;
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}

// PartOpenReadsTwiceShapes.al's find part on this file's walker.
page 69925 "PAG OP Find Part"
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
        Walker: Codeunit "PAG OP Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    var
        i: Integer;
    begin
        Walker.Add('U(' + Who + ')');
        if not Walker.KeepsRows() then
            Rec.DeleteAll();
        for i := 1 to Walker.AskedUpdates() do
            CurrPage.Update(Walker.AskedSaves());
    end;
}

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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";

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
            part(Lines; "PAG OP Find Part") { ApplicationArea = All; }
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
        Walker: Codeunit "PAG OP Walker";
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
            part(Lines; "PAG OP Find Part") { ApplicationArea = All; }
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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetAsk(1, false, false);
        Walker.Take();
        Once.Reset();
    end;

    // After the warm open: an empty log and the once-flag reset.
    local procedure Warm()
    var
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
    begin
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenView();
        Host.Close();
        Warm();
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenView();
        Host.Close();
        Warm();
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Plain Get Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

