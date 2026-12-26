// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311) and the enum "TP FL Wide Day Refill Code" (89333); own codeunits 57000 to 57002 and the pages and
//   page extensions from 57010
// local object: page extensions apply to every user of a page, so each cell's set of extension facts needs its own part or host
//   page; the triggers, controls and properties of those pages and extensions are what the tests measure. The walker and log are
//   a copy of codeunit 89316's (a SingleInstance codeunit is not shared between test codeunits).
// Probe (al-runner issue 10515): refill of a ListPart with a page extension after its host control's OnValidate calls a procedure
//   of the part that empties its temporary table and asks CurrPage.Update(false). The measured cells (PnF06FindListMoves.al,
//   WD_DayFieldHost_*) have a part extension with OnAfterGetRecord and an added variable field. Each cell here adds one fact to
//   that shape, then all facts together:
//   part extension: OnOpenPage sets a Boolean; OnAfterGetRecord exits unless it; modify() of a base control with Visible = the
//   Boolean; an added variable field with Visible = the Boolean; an added field bound to a Rec field, without and with Visible;
//   host extension: OnAfterGetRecord; OnOpenPage; an added second part (Visible = a Boolean) that OnAfterValidate of the refill
//   control calls, with and without that part's own CurrPage.Update(false); the host run from a codeunit; the part's or the
//   host's own OnOpenPage.
//   Each cell runs a ListPlus host by Page.RunModal(Id, Rec) over days 1 to 60, first read on day 30, sets the refill control,
//   walks Previous 21 times (past the top row held) and Next three times, and closes with OK. Observed: the log at the open
//   (open), the day and values shown and the log after the SetValue (set), each move with its answer, the day and values shown and its log (walk), Visible() of
//   Day, ExtDay and ExtRecDay where the part has them with the log of those reads (visible), and the log of OK and the close (close). Log: U(<code>):<day> the part's procedure, F/N/R<day> the part's OnFindRecord, OnNextRecord
//   and OnAfterGetRecord, XO/XR the part extension's OnOpenPage and OnAfterGetRecord, XV/XC the host extension's
//   OnAfterValidate and OnClosePage, HXO/HXR its OnOpenPage and OnAfterGetRecord, S the added part's procedure, BO/HO the own
//   OnOpenPage of the part and the host. A run of moves over neighbouring days is written once, as N(<steps>)=<moved>:+R+XR{<first>..<last>}.
// Ctl against the measured page (89347 with page extension 89348, host 89349 with 89354): the part has a second field, Day
//   (Rec.Day), which the modify() cells need; the walker is a copy without the error, effect and row-limit switches, and writes
//   a run of moves once; the handler also reads Visible() of the part's controls after the walk, just before OK, and the Day value with
//   each value read; every cell walks the steps of WD_ReadHostPreviousWalkThenNext. Host rows A and B, run on a filter on A,
//   as WD_SeedHostRows and WD_HostRowA do.
// Observe round: every test only records; the values are asserted in a later commit.
// Not measured: other host page types and open routes, a part without OnFindRecord/OnNextRecord, other added control types,
//   Visible and Editable bound to other expressions, subscribers of the pages, the other host and part moves after the refill.
// BC versions: 27.5, 28.5 and 29.0 by CI

codeunit 57000 "PAG XH Walker"
{
    // SingleInstance: the part, the extensions and the test share the log. The position stays in the part's own variable.
    // Rows on every day 1 to 60 (day 1 = 2030-01-01), the first read on day 30.
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Squeeze(Entries);
        Entries := '';
        exit(Result);
    end;

    // Writes a run of moves of one kind over neighbouring days once: a move N(<steps>)=<moved>:<day> with the reads of that day
    // after it (R<day> and XR) is one group; groups of the same kind on days one apart become <kind>{<first>..<last>};
    local procedure Squeeze(Raw: Text) Result: Text
    var
        Parts: List of [Text];
        Entry: Text;
        Kind: Text;
        GroupKind: Text;
        First: Integer;
        Last: Integer;
        Day: Integer;
        At: Integer;
        i: Integer;
    begin
        Parts := Raw.Split(';');
        i := 1;
        while i <= Parts.Count() do begin
            Entry := Parts.Get(i);
            i += 1;
            if (CopyStr(Entry, 1, 2) = 'N(') and (StrPos(Entry, ':') > 0) then begin
                At := StrPos(Entry, ':');
                Kind := CopyStr(Entry, 1, At);
                Evaluate(Day, CopyStr(Entry, At + 1));
                while (i <= Parts.Count()) and IsReadOf(Parts, i, Day) do begin
                    if Parts.Get(i) = 'XR' then
                        Kind += '+XR'
                    else
                        Kind += '+R';
                    i += 1;
                end;
                if (Kind = GroupKind) and (Abs(Day - Last) = 1) then
                    Last := Day
                else begin
                    Result += Group(GroupKind, First, Last);
                    GroupKind := Kind;
                    First := Day;
                    Last := Day;
                end;
            end else begin
                Result += Group(GroupKind, First, Last);
                GroupKind := '';
                if Entry <> '' then
                    Result += Entry + ';';
            end;
        end;
        Result += Group(GroupKind, First, Last);
    end;

    local procedure IsReadOf(var Parts: List of [Text]; i: Integer; Day: Integer): Boolean
    begin
        exit((Parts.Get(i) = 'XR') or (Parts.Get(i) = 'R' + Format(Day)));
    end;

    local procedure Group(Kind: Text; First: Integer; Last: Integer): Text
    begin
        if Kind = '' then
            exit('');
        exit(Kind + '{' + Format(First) + '..' + Format(Last) + '};');
    end;

    procedure DayNo(Day: Date): Integer
    begin
        if Day = 0D then
            exit(0);
        exit(Day - 20291231D);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := 20300130D;
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (Pos >= 20300101D) and (Pos <= 20300301D);
                    '>':
                        if Pos < 20300301D then begin
                            Pos := Pos + 1;
                            Found := true;
                        end;
                    '<':
                        if Pos > 20300101D then begin
                            Pos := Pos - 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            Pos := 20300101D;
                            Found := true;
                        end;
                    '+':
                        begin
                            Pos := 20300301D;
                            Found := true;
                        end;
                end;
        if Found then begin
            Fill(Row, Pos);
            Add('F(' + Which + ')=Y:' + Format(DayNo(Pos)));
        end else
            Add('F(' + Which + ')=N:' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        Target: Date;
        Result: Integer;
    begin
        if Row.Day <> Pos then
            Pos := Row.Day;
        Target := Pos + Steps;
        if Target < 20300101D then
            Target := 20300101D;
        if Target > 20300301D then
            Target := 20300301D;
        Result := Target - Pos;
        if Result <> 0 then begin
            Pos := Target;
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(DayNo(Pos)));
        exit(Result);
    end;

    procedure Read(var Row: Record "LT SF Day Row" temporary; var Pos: Date)
    begin
        Pos := Row.Day;
        Add('R' + Format(DayNo(Row.Day)));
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
}

page 57009 "PAG XH Side Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;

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

    procedure Touch(Ask: Boolean)
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Day := 20300101D;
        Rec."Day No." := 1;
        Rec.Insert();
        Walker.Add('S');
        if Ask then
            CurrPage.Update(false);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// NoExt: no part page extension.
page 57010 "PAG XH Part NoExt"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Ctl: the measured part extension: an added variable field and OnAfterGetRecord.
page 57011 "PAG XH Part Ctl"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57011 "PAG XH Part Ctl Ext" extends "PAG XH Part Ctl"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
}

// Open: Ctl + OnOpenPage of the part extension sets the Boolean.
page 57012 "PAG XH Part Open"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57012 "PAG XH Part Open Ext" extends "PAG XH Part Open"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// Guard: Ctl + OnOpenPage + OnAfterGetRecord exits unless the Boolean.
page 57013 "PAG XH Part Guard"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57013 "PAG XH Part Guard Ext" extends "PAG XH Part Guard"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        if not Flag then
            exit;
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// GuardOff: Ctl + OnAfterGetRecord exits unless the Boolean, never set.
page 57014 "PAG XH Part GuardOff"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57014 "PAG XH Part GuardOff Ext" extends "PAG XH Part GuardOff"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if not Flag then
            exit;
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// ModHide: Ctl + modify(Day) Visible = Boolean, never set.
page 57015 "PAG XH Part ModHide"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57015 "PAG XH Part ModHide Ext" extends "PAG XH Part ModHide"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
        modify(Day)
        {
            Visible = Flag;
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// ModShow: Ctl + modify(Day) Visible = Boolean, set by OnOpenPage.
page 57016 "PAG XH Part ModShow"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57016 "PAG XH Part ModShow Ext" extends "PAG XH Part ModShow"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
        modify(Day)
        {
            Visible = Flag;
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// VarHide: Ctl + added variable field Visible = Boolean, never set.
page 57017 "PAG XH Part VarHide"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57017 "PAG XH Part VarHide Ext" extends "PAG XH Part VarHide"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; Visible = Flag; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// VarShow: Ctl + added variable field Visible = Boolean, set by OnOpenPage.
page 57018 "PAG XH Part VarShow"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57018 "PAG XH Part VarShow Ext" extends "PAG XH Part VarShow"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; Visible = Flag; }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// RecFld: Ctl + an added field bound to a Rec field.
page 57019 "PAG XH Part RecFld"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57019 "PAG XH Part RecFld Ext" extends "PAG XH Part RecFld"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
            field(ExtRecDay; Rec.Day) { ApplicationArea = All; Caption = 'Ext Rec Day'; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
}

// RecShow: Ctl + an added Rec field Visible = Boolean, set by OnOpenPage.
page 57020 "PAG XH Part RecShow"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57020 "PAG XH Part RecShow Ext" extends "PAG XH Part RecShow"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
            field(ExtRecDay; Rec.Day) { ApplicationArea = All; Caption = 'Ext Rec Day'; Visible = Flag; }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// BaseOpenPart: Ctl + the part itself has OnOpenPage.
page 57021 "PAG XH Part BaseOpenPart"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('BO');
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57021 "PAG XH Part BaseOpenPart Ext" extends "PAG XH Part BaseOpenPart"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
}

// All: all part extension facts together.
page 57022 "PAG XH Part All"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57022 "PAG XH Part All Ext" extends "PAG XH Part All"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; Visible = Flag; }
            field(ExtRecDay; Rec.Day) { ApplicationArea = All; Caption = 'Ext Rec Day'; Visible = Flag; }
        }
        modify(Day)
        {
            Visible = Flag;
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        if not Flag then
            exit;
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// Real: all part extension facts, the part and the host with OnOpenPage.
page 57023 "PAG XH Part Real"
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
                field(Day; Rec.Day) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('BO');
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.Add('U(' + HostCode + '):' + Format(Walker.DayNo(Pos)));
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

pageextension 57023 "PAG XH Part Real Ext" extends "PAG XH Part Real"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; Visible = Flag; }
            field(ExtRecDay; Rec.Day) { ApplicationArea = All; Caption = 'Ext Rec Day'; Visible = Flag; }
        }
        modify(Day)
        {
            Visible = Flag;
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
        Walker.Add('XO');
    end;

    trigger OnAfterGetRecord()
    begin
        if not Flag then
            exit;
        ExtDay := Walker.DayNo(Rec.Day);
        Walker.Add('XR');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ExtDay: Decimal;
        Flag: Boolean;
}

// Host NoExt: no part page extension.
page 57030 "PAG XH Host NoExt"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part NoExt")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57030 "PAG XH Host NoExt Ext" extends "PAG XH Host NoExt"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host Ctl: the measured part extension: an added variable field and OnAfterGetRecord.
page 57031 "PAG XH Host Ctl"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57031 "PAG XH Host Ctl Ext" extends "PAG XH Host Ctl"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host Open: Ctl + OnOpenPage of the part extension sets the Boolean.
page 57032 "PAG XH Host Open"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Open")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57032 "PAG XH Host Open Ext" extends "PAG XH Host Open"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host Guard: Ctl + OnOpenPage + OnAfterGetRecord exits unless the Boolean.
page 57033 "PAG XH Host Guard"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Guard")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57033 "PAG XH Host Guard Ext" extends "PAG XH Host Guard"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host GuardOff: Ctl + OnAfterGetRecord exits unless the Boolean, never set.
page 57034 "PAG XH Host GuardOff"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part GuardOff")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57034 "PAG XH Host GuardOff Ext" extends "PAG XH Host GuardOff"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host ModHide: Ctl + modify(Day) Visible = Boolean, never set.
page 57035 "PAG XH Host ModHide"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part ModHide")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57035 "PAG XH Host ModHide Ext" extends "PAG XH Host ModHide"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host ModShow: Ctl + modify(Day) Visible = Boolean, set by OnOpenPage.
page 57036 "PAG XH Host ModShow"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part ModShow")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57036 "PAG XH Host ModShow Ext" extends "PAG XH Host ModShow"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host VarHide: Ctl + added variable field Visible = Boolean, never set.
page 57037 "PAG XH Host VarHide"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part VarHide")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57037 "PAG XH Host VarHide Ext" extends "PAG XH Host VarHide"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host VarShow: Ctl + added variable field Visible = Boolean, set by OnOpenPage.
page 57038 "PAG XH Host VarShow"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part VarShow")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57038 "PAG XH Host VarShow Ext" extends "PAG XH Host VarShow"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host RecFld: Ctl + an added field bound to a Rec field.
page 57039 "PAG XH Host RecFld"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part RecFld")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57039 "PAG XH Host RecFld Ext" extends "PAG XH Host RecFld"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host RecShow: Ctl + an added Rec field Visible = Boolean, set by OnOpenPage.
page 57040 "PAG XH Host RecShow"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part RecShow")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57040 "PAG XH Host RecShow Ext" extends "PAG XH Host RecShow"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host BaseOpenPart: Ctl + the part itself has OnOpenPage.
page 57041 "PAG XH Host BaseOpenPart"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part BaseOpenPart")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57041 "PAG XH Host BaseOpenPart Ext" extends "PAG XH Host BaseOpenPart"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host All: all part extension facts together.
page 57042 "PAG XH Host All"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part All")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57042 "PAG XH Host All Ext" extends "PAG XH Host All"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host Real: all facts together and base OnOpenPage on part and host.
page 57043 "PAG XH Host Real"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Real")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('HO');
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
        Walker: Codeunit "PAG XH Walker";
}

pageextension 57043 "PAG XH Host Real Ext" extends "PAG XH Host Real"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
                CurrPage.Side.Page.Touch(true);
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := true;
        Walker.Add('HXO');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('HXR');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Host BaseOpenHost: Ctl + the host itself has OnOpenPage.
page 57044 "PAG XH Host BaseOpenHost"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('HO');
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
        Walker: Codeunit "PAG XH Walker";
}

pageextension 57044 "PAG XH Host BaseOpenHost Ext" extends "PAG XH Host BaseOpenHost"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host HostRead: Ctl + host extension OnAfterGetRecord.
page 57045 "PAG XH Host HostRead"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57045 "PAG XH Host HostRead Ext" extends "PAG XH Host HostRead"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnAfterGetRecord()
    begin
        Walker.Add('HXR');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host HostOpen: Ctl + host extension OnOpenPage.
page 57046 "PAG XH Host HostOpen"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57046 "PAG XH Host HostOpen Ext" extends "PAG XH Host HostOpen"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('HXO');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
}

// Host SideIdle: Ctl + host extension adds a shown second part nothing calls.
page 57047 "PAG XH Host SideIdle"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57047 "PAG XH Host SideIdle Ext" extends "PAG XH Host SideIdle"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := true;
        Walker.Add('HXO');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Host SideCall: Ctl + OnAfterValidate calls the shown added part, which asks nothing.
page 57048 "PAG XH Host SideCall"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57048 "PAG XH Host SideCall Ext" extends "PAG XH Host SideCall"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
                CurrPage.Side.Page.Touch(false);
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := true;
        Walker.Add('HXO');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Host SideUpd: Ctl + OnAfterValidate calls the shown added part, which asks CurrPage.Update(false).
page 57049 "PAG XH Host SideUpd"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57049 "PAG XH Host SideUpd Ext" extends "PAG XH Host SideUpd"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
                CurrPage.Side.Page.Touch(true);
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := true;
        Walker.Add('HXO');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Host SideHid: Ctl + OnAfterValidate calls the hidden added part, which asks CurrPage.Update(false).
page 57050 "PAG XH Host SideHid"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part Ctl")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57050 "PAG XH Host SideHid Ext" extends "PAG XH Host SideHid"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
                CurrPage.Side.Page.Touch(true);
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := false;
        Walker.Add('HXO');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Host AllCall: all part and host facts, the added part asks nothing.
page 57051 "PAG XH Host AllCall"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part All")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57051 "PAG XH Host AllCall Ext" extends "PAG XH Host AllCall"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
                CurrPage.Side.Page.Touch(false);
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := true;
        Walker.Add('HXO');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('HXR');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Host AllUpd: all part and host facts, the added part asks CurrPage.Update(false).
page 57052 "PAG XH Host AllUpd"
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
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "PAG XH Part All")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

pageextension 57052 "PAG XH Host AllUpd Ext" extends "PAG XH Host AllUpd"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XV');
                CurrPage.Side.Page.Touch(true);
            end;
        }
        addlast(Content)
        {
            part(Side; "PAG XH Side Part")
            {
                ApplicationArea = All;
                Visible = ShowSide;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowSide := true;
        Walker.Add('HXO');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('HXR');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
    end;

    var
        Walker: Codeunit "PAG XH Walker";
        ShowSide: Boolean;
}

// Runs a host from a codeunit, not from the test procedure.
codeunit 57001 "PAG XH Opener"
{
    procedure OpenReal(var HostRow: Record "LT SF Day Host")
    begin
        Page.RunModal(Page::"PAG XH Host Real", HostRow);
    end;

    procedure OpenCuRoute(var HostRow: Record "LT SF Day Host")
    begin
        Page.RunModal(Page::"PAG XH Host Ctl", HostRow);
    end;

    procedure OpenAllCall(var HostRow: Record "LT SF Day Host")
    begin
        Page.RunModal(Page::"PAG XH Host AllCall", HostRow);
    end;

    procedure OpenAllUpd(var HostRow: Record "LT SF Day Host")
    begin
        Page.RunModal(Page::"PAG XH Host AllUpd", HostRow);
    end;
}

codeunit 57002 "PAG XH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Walker: Codeunit "PAG XH Walker";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        Walker.Take();
        Observer.Discard();
    end;

    [Test]
    [HandlerFunctions('NoExtHandler')]
    procedure PartRefillExt_NoExt()
    // CELL: no part page extension.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host NoExt", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_NoExt_More1()
    // The rest of a long observation of PartRefillExt_NoExt.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_NoExt_More2()
    // What is left after PartRefillExt_NoExt_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('CtlHandler')]
    procedure PartRefillExt_Ctl()
    // CELL: the measured part extension: an added variable field and OnAfterGetRecord.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host Ctl", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_Ctl_More1()
    // The rest of a long observation of PartRefillExt_Ctl.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_Ctl_More2()
    // What is left after PartRefillExt_Ctl_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('OpenHandler')]
    procedure PartRefillExt_Open()
    // CELL: Ctl + OnOpenPage of the part extension sets the Boolean.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host Open", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_Open_More1()
    // The rest of a long observation of PartRefillExt_Open.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_Open_More2()
    // What is left after PartRefillExt_Open_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('GuardHandler')]
    procedure PartRefillExt_Guard()
    // CELL: Ctl + OnOpenPage + OnAfterGetRecord exits unless the Boolean.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host Guard", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_Guard_More1()
    // The rest of a long observation of PartRefillExt_Guard.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_Guard_More2()
    // What is left after PartRefillExt_Guard_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('GuardOffHandler')]
    procedure PartRefillExt_GuardOff()
    // CELL: Ctl + OnAfterGetRecord exits unless the Boolean, never set.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host GuardOff", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_GuardOff_More1()
    // The rest of a long observation of PartRefillExt_GuardOff.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_GuardOff_More2()
    // What is left after PartRefillExt_GuardOff_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('ModHideHandler')]
    procedure PartRefillExt_ModHide()
    // CELL: Ctl + modify(Day) Visible = Boolean, never set.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host ModHide", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_ModHide_More1()
    // The rest of a long observation of PartRefillExt_ModHide.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_ModHide_More2()
    // What is left after PartRefillExt_ModHide_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('ModShowHandler')]
    procedure PartRefillExt_ModShow()
    // CELL: Ctl + modify(Day) Visible = Boolean, set by OnOpenPage.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host ModShow", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_ModShow_More1()
    // The rest of a long observation of PartRefillExt_ModShow.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_ModShow_More2()
    // What is left after PartRefillExt_ModShow_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('VarHideHandler')]
    procedure PartRefillExt_VarHide()
    // CELL: Ctl + added variable field Visible = Boolean, never set.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host VarHide", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_VarHide_More1()
    // The rest of a long observation of PartRefillExt_VarHide.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_VarHide_More2()
    // What is left after PartRefillExt_VarHide_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('VarShowHandler')]
    procedure PartRefillExt_VarShow()
    // CELL: Ctl + added variable field Visible = Boolean, set by OnOpenPage.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host VarShow", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_VarShow_More1()
    // The rest of a long observation of PartRefillExt_VarShow.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_VarShow_More2()
    // What is left after PartRefillExt_VarShow_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('RecFldHandler')]
    procedure PartRefillExt_RecFld()
    // CELL: Ctl + an added field bound to a Rec field.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host RecFld", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_RecFld_More1()
    // The rest of a long observation of PartRefillExt_RecFld.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_RecFld_More2()
    // What is left after PartRefillExt_RecFld_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('RecShowHandler')]
    procedure PartRefillExt_RecShow()
    // CELL: Ctl + an added Rec field Visible = Boolean, set by OnOpenPage.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host RecShow", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_RecShow_More1()
    // The rest of a long observation of PartRefillExt_RecShow.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_RecShow_More2()
    // What is left after PartRefillExt_RecShow_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('BaseOpenPartHandler')]
    procedure PartRefillExt_BaseOpenPart()
    // CELL: Ctl + the part itself has OnOpenPage.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host BaseOpenPart", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_BaseOpenPart_More1()
    // The rest of a long observation of PartRefillExt_BaseOpenPart.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_BaseOpenPart_More2()
    // What is left after PartRefillExt_BaseOpenPart_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('AllHandler')]
    procedure PartRefillExt_All()
    // CELL: all part extension facts together.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host All", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_All_More1()
    // The rest of a long observation of PartRefillExt_All.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_All_More2()
    // What is left after PartRefillExt_All_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('RealHandler')]
    procedure PartRefillExt_Real()
    // CELL: all facts together and base OnOpenPage on part and host.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenReal(HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_Real_More1()
    // The rest of a long observation of PartRefillExt_Real.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_Real_More2()
    // What is left after PartRefillExt_Real_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('BaseOpenHostHandler')]
    procedure PartRefillExt_BaseOpenHost()
    // CELL: Ctl + the host itself has OnOpenPage.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host BaseOpenHost", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_BaseOpenHost_More1()
    // The rest of a long observation of PartRefillExt_BaseOpenHost.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_BaseOpenHost_More2()
    // What is left after PartRefillExt_BaseOpenHost_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostReadHandler')]
    procedure PartRefillExt_HostRead()
    // CELL: Ctl + host extension OnAfterGetRecord.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host HostRead", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_HostRead_More1()
    // The rest of a long observation of PartRefillExt_HostRead.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_HostRead_More2()
    // What is left after PartRefillExt_HostRead_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostOpenHandler')]
    procedure PartRefillExt_HostOpen()
    // CELL: Ctl + host extension OnOpenPage.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host HostOpen", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_HostOpen_More1()
    // The rest of a long observation of PartRefillExt_HostOpen.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_HostOpen_More2()
    // What is left after PartRefillExt_HostOpen_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('SideIdleHandler')]
    procedure PartRefillExt_SideIdle()
    // CELL: Ctl + host extension adds a shown second part nothing calls.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideIdle", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_SideIdle_More1()
    // The rest of a long observation of PartRefillExt_SideIdle.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_SideIdle_More2()
    // What is left after PartRefillExt_SideIdle_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('SideCallHandler')]
    procedure PartRefillExt_SideCall()
    // CELL: Ctl + OnAfterValidate calls the shown added part, which asks nothing.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideCall", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_SideCall_More1()
    // The rest of a long observation of PartRefillExt_SideCall.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_SideCall_More2()
    // What is left after PartRefillExt_SideCall_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('SideUpdHandler')]
    procedure PartRefillExt_SideUpd()
    // CELL: Ctl + OnAfterValidate calls the shown added part, which asks CurrPage.Update(false).
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideUpd", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_SideUpd_More1()
    // The rest of a long observation of PartRefillExt_SideUpd.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_SideUpd_More2()
    // What is left after PartRefillExt_SideUpd_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('SideHidHandler')]
    procedure PartRefillExt_SideHid()
    // CELL: Ctl + OnAfterValidate calls the hidden added part, which asks CurrPage.Update(false).
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideHid", HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_SideHid_More1()
    // The rest of a long observation of PartRefillExt_SideHid.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_SideHid_More2()
    // What is left after PartRefillExt_SideHid_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('CuRouteHandler')]
    procedure PartRefillExt_CuRoute()
    // CELL: Ctl, the host run by Page.RunModal from a codeunit.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenCuRoute(HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_CuRoute_More1()
    // The rest of a long observation of PartRefillExt_CuRoute.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_CuRoute_More2()
    // What is left after PartRefillExt_CuRoute_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('AllCallHandler')]
    procedure PartRefillExt_AllCall()
    // CELL: all part and host facts, the added part asks nothing.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenAllCall(HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_AllCall_More1()
    // The rest of a long observation of PartRefillExt_AllCall.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_AllCall_More2()
    // What is left after PartRefillExt_AllCall_More1.
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('AllUpdHandler')]
    procedure PartRefillExt_AllUpd()
    // CELL: all part and host facts, the added part asks CurrPage.Update(false).
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenAllUpd(HostRow);
        Observer.Observe('close', Walker.Take());
        Observer.Finish();
    end;

    [Test]
    procedure PartRefillExt_AllUpd_More1()
    // The rest of a long observation of PartRefillExt_AllUpd.
    begin
        Observer.More();
    end;

    [Test]
    procedure PartRefillExt_AllUpd_More2()
    // What is left after PartRefillExt_AllUpd_More1.
    begin
        Observer.More();
    end;

    [ModalPageHandler]
    procedure NoExtHandler(var Host: TestPage "PAG XH Host NoExt")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CtlHandler(var Host: TestPage "PAG XH Host Ctl")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OpenHandler(var Host: TestPage "PAG XH Host Open")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure GuardHandler(var Host: TestPage "PAG XH Host Guard")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure GuardOffHandler(var Host: TestPage "PAG XH Host GuardOff")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModHideHandler(var Host: TestPage "PAG XH Host ModHide")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModShowHandler(var Host: TestPage "PAG XH Host ModShow")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure VarHideHandler(var Host: TestPage "PAG XH Host VarHide")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure VarShowHandler(var Host: TestPage "PAG XH Host VarShow")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RecFldHandler(var Host: TestPage "PAG XH Host RecFld")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RecShowHandler(var Host: TestPage "PAG XH Host RecShow")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BaseOpenPartHandler(var Host: TestPage "PAG XH Host BaseOpenPart")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AllHandler(var Host: TestPage "PAG XH Host All")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RealHandler(var Host: TestPage "PAG XH Host Real")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BaseOpenHostHandler(var Host: TestPage "PAG XH Host BaseOpenHost")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HostReadHandler(var Host: TestPage "PAG XH Host HostRead")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HostOpenHandler(var Host: TestPage "PAG XH Host HostOpen")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideIdleHandler(var Host: TestPage "PAG XH Host SideIdle")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideCallHandler(var Host: TestPage "PAG XH Host SideCall")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideUpdHandler(var Host: TestPage "PAG XH Host SideUpd")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideHidHandler(var Host: TestPage "PAG XH Host SideHid")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CuRouteHandler(var Host: TestPage "PAG XH Host Ctl")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AllCallHandler(var Host: TestPage "PAG XH Host AllCall")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AllUpdHandler(var Host: TestPage "PAG XH Host AllUpd")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('open', Walker.Take());
        Host.RefillCode.SetValue('R');
        Observer.Observe('set', Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take());
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Observer.Observe('visible', Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take());
        Host.OK().Invoke();
    end;
}
