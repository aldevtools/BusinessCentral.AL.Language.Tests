// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311) and the enum "TP FL Wide Day Refill Code" (89333); own codeunits 69218 to 69220, page 67677 and
//   the pages and page extensions from 67678 to 67720
// local object: page extensions apply to every user of a page, so each cell's set of extension facts needs its own part or host
//   page; the triggers, controls and properties of those pages and extensions are what the tests measure. The walker and log are
//   a copy of codeunit 89316's (a SingleInstance codeunit is not shared between test codeunits), and codeunit 69219 opens
//   the host of the cells run from a codeunit.
// Probe (al-runner issue 10515): refill of a ListPart with a page extension after its host control's OnValidate calls a procedure
//   of the part that empties its temporary table and asks CurrPage.Update(false). The measured cells (PnF06FindListMoves.al,
//   WD_DayFieldHost_*) have a part extension with OnAfterGetRecord and an added variable field. Each cell here adds one fact to
//   that shape, then all facts together:
//   part extension: OnOpenPage sets a Boolean; OnAfterGetRecord exits unless it; modify() of a base control with Visible =
//   the Boolean; an added variable field with Visible = the Boolean; an added field bound to a Rec field (ExtRecDay),
//   without Visible and with Visible true only (never hidden); host extension: OnAfterGetRecord; OnOpenPage; an added second
//   part (Visible = a Boolean), uncalled, or called by OnAfterValidate of the refill control without or with that part's own
//   CurrPage.Update(false), also hidden with it; the host run from a codeunit; the part's or the host's own OnOpenPage.
//   Each cell runs a ListPlus host by Page.RunModal(Id, Rec) over days 1 to 60, first read on day 30, sets the refill
//   control, walks Previous 21 times (past the top row held) and Next three times, and closes with OK. Asserted: the log at
//   the open (open), the day and values shown and the log after the SetValue (set), each move with its answer, the day and
//   values shown and its log (walk), Visible() of Day, ExtDay and ExtRecDay where the part has them with the log of those
//   reads (visible), and the log of OK and the close (close). Log: U(<code>):<day> the part's procedure, F/N/R<day> the
//   part's OnFindRecord, OnNextRecord and OnAfterGetRecord, XO/XR the part extension's OnOpenPage and OnAfterGetRecord,
//   XV/XC the host extension's OnAfterValidate and OnClosePage, HXO/HXR its OnOpenPage and OnAfterGetRecord, S the added
//   part's procedure, BO/HO the own OnOpenPage of the part and the host. A run of moves over neighbouring days is written
//   once, as N(<steps>)=<moved>:+R+XR{<first>..<last>}.
// Ctl against the measured page (89347 with page extension 89348, host 89349 with 89354): the part has a second field, Day
//   (Rec.Day), which the modify() cells need; the walker is a copy without the error, effect and row-limit switches, and
//   writes a run of moves once; the handler also reads Visible() of the part's controls after the walk, just before OK, and
//   the Day value with each value read; every cell walks the steps of WD_ReadHostPreviousWalkThenNext. Host rows A and B,
//   run on a filter on A, as WD_SeedHostRows and WD_HostRowA do.
// Asserted, the same on BC 27.5, 28.5 and 29.0: in every cell the part refills after the SetValue as the measured cell does.
//   At the open the part asks OnFindRecord('=><') and reads its window once (no second read). The SetValue logs the
//   procedure (day 10, the day its last read left), XV, the added part's S where it is called, the read of the row it stands
//   on, OnFindRecord('=>'), the window from that row (on to day 49, day 30 again, back to day 10). 20 Previous move in the
//   rows read and ask nothing; Previous on day 10 reads on to day 1, answers No and stays; three Next move in the rows read;
//   OK reads day 13. The extension facts change only what logs and what is shown: the OnOpenPage logs come before the first
//   read (host, host extension, part, part extension), the host extension's OnAfterGetRecord after the host's own call of
//   the part; a part extension whose guard is never set logs no XR and leaves its field at 0.00; a control hidden by its
//   Boolean answers Visible() = No. The values of hidden controls are not read. The cells whose added part asks
//   CurrPage.Update(false) (SideUpd and SideHid like SideCall, AllUpd like AllCall) assert the same values as those where it
//   asks nothing: they show that the call does not change the refill of Lines, and they cannot show that it ran.
// Not measured: other host page types and open routes, a part without OnFindRecord/OnNextRecord, other added control types,
//   Visible and Editable bound to other expressions, subscribers of the pages, the other host and part moves after the refill.
// BC versions: 27.5, 28.5 and 29.0 by CI

codeunit 69218 "PAG XH Walker"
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

page 67677 "PAG XH Side Part"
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
page 67678 "PAG XH Part NoExt"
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
page 67679 "PAG XH Part Ctl"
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

pageextension 67679 "PAG XH Part Ctl Ext" extends "PAG XH Part Ctl"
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
page 67680 "PAG XH Part Open"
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

pageextension 67680 "PAG XH Part Open Ext" extends "PAG XH Part Open"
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
page 67681 "PAG XH Part Guard"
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

pageextension 67681 "PAG XH Part Guard Ext" extends "PAG XH Part Guard"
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
page 67682 "PAG XH Part GuardOff"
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

pageextension 67682 "PAG XH Part GuardOff Ext" extends "PAG XH Part GuardOff"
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
page 67683 "PAG XH Part ModHide"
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

pageextension 67683 "PAG XH Part ModHide Ext" extends "PAG XH Part ModHide"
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
page 67684 "PAG XH Part ModShow"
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

pageextension 67684 "PAG XH Part ModShow Ext" extends "PAG XH Part ModShow"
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
page 67685 "PAG XH Part VarHide"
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

pageextension 67685 "PAG XH Part VarHide Ext" extends "PAG XH Part VarHide"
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
page 67686 "PAG XH Part VarShow"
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

pageextension 67686 "PAG XH Part VarShow Ext" extends "PAG XH Part VarShow"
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
page 67687 "PAG XH Part RecFld"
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

pageextension 67687 "PAG XH Part RecFld Ext" extends "PAG XH Part RecFld"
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
page 67688 "PAG XH Part RecShow"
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

pageextension 67688 "PAG XH Part RecShow Ext" extends "PAG XH Part RecShow"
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
page 67689 "PAG XH Part BaseOpenPart"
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

pageextension 67689 "PAG XH Part BaseOpenPart Ext" extends "PAG XH Part BaseOpenPart"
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
page 67690 "PAG XH Part All"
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

pageextension 67690 "PAG XH Part All Ext" extends "PAG XH Part All"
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
page 67691 "PAG XH Part Real"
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

pageextension 67691 "PAG XH Part Real Ext" extends "PAG XH Part Real"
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
page 67698 "PAG XH Host NoExt"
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

pageextension 67698 "PAG XH Host NoExt Ext" extends "PAG XH Host NoExt"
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
page 67699 "PAG XH Host Ctl"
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

pageextension 67699 "PAG XH Host Ctl Ext" extends "PAG XH Host Ctl"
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
page 67700 "PAG XH Host Open"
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

pageextension 67700 "PAG XH Host Open Ext" extends "PAG XH Host Open"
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
page 67701 "PAG XH Host Guard"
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

pageextension 67701 "PAG XH Host Guard Ext" extends "PAG XH Host Guard"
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
page 67702 "PAG XH Host GuardOff"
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

pageextension 67702 "PAG XH Host GuardOff Ext" extends "PAG XH Host GuardOff"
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
page 67703 "PAG XH Host ModHide"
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

pageextension 67703 "PAG XH Host ModHide Ext" extends "PAG XH Host ModHide"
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
page 67704 "PAG XH Host ModShow"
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

pageextension 67704 "PAG XH Host ModShow Ext" extends "PAG XH Host ModShow"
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
page 67705 "PAG XH Host VarHide"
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

pageextension 67705 "PAG XH Host VarHide Ext" extends "PAG XH Host VarHide"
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
page 67706 "PAG XH Host VarShow"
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

pageextension 67706 "PAG XH Host VarShow Ext" extends "PAG XH Host VarShow"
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
page 67707 "PAG XH Host RecFld"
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

pageextension 67707 "PAG XH Host RecFld Ext" extends "PAG XH Host RecFld"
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
page 67708 "PAG XH Host RecShow"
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

pageextension 67708 "PAG XH Host RecShow Ext" extends "PAG XH Host RecShow"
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
page 67709 "PAG XH Host BaseOpenPart"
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

pageextension 67709 "PAG XH Host BaseOpenPart Ext" extends "PAG XH Host BaseOpenPart"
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
page 67710 "PAG XH Host All"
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

pageextension 67710 "PAG XH Host All Ext" extends "PAG XH Host All"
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
page 67711 "PAG XH Host Real"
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

pageextension 67711 "PAG XH Host Real Ext" extends "PAG XH Host Real"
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
page 67712 "PAG XH Host BaseOpenHost"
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

pageextension 67712 "PAG XH Host BaseOpenHost Ext" extends "PAG XH Host BaseOpenHost"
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
page 67713 "PAG XH Host HostRead"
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

pageextension 67713 "PAG XH Host HostRead Ext" extends "PAG XH Host HostRead"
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
page 67714 "PAG XH Host HostOpen"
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

pageextension 67714 "PAG XH Host HostOpen Ext" extends "PAG XH Host HostOpen"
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
page 67715 "PAG XH Host SideIdle"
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

pageextension 67715 "PAG XH Host SideIdle Ext" extends "PAG XH Host SideIdle"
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

// Host SideCall: OnAfterValidate calls the shown added part, which asks nothing. Its one-fact control is SideIdle.
page 67716 "PAG XH Host SideCall"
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

pageextension 67716 "PAG XH Host SideCall Ext" extends "PAG XH Host SideCall"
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

// Host SideUpd: OnAfterValidate calls the shown added part, which asks CurrPage.Update(false). Its one-fact control is SideCall.
page 67717 "PAG XH Host SideUpd"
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

pageextension 67717 "PAG XH Host SideUpd Ext" extends "PAG XH Host SideUpd"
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

// Host SideHid: OnAfterValidate calls the hidden added part, which asks CurrPage.Update(false). Its one-fact control is SideUpd.
page 67718 "PAG XH Host SideHid"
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

pageextension 67718 "PAG XH Host SideHid Ext" extends "PAG XH Host SideHid"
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

// Host AllCall: all extension facts, the added part asks nothing.
page 67719 "PAG XH Host AllCall"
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

pageextension 67719 "PAG XH Host AllCall Ext" extends "PAG XH Host AllCall"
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

// Host AllUpd: all extension facts, the added part asks CurrPage.Update(false).
page 67720 "PAG XH Host AllUpd"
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

pageextension 67720 "PAG XH Host AllUpd Ext" extends "PAG XH Host AllUpd"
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
codeunit 69219 "PAG XH Opener"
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

codeunit 69220 "PAG XH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Walker: Codeunit "PAG XH Walker";
        Assert: Codeunit Assert;
        OpenSeen: Text;
        SetSeen: Text;
        WalkSeen: Text;
        VisibleSeen: Text;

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
        OpenSeen := '';
        SetSeen := '';
        WalkSeen := '';
        VisibleSeen := '';
    end;

    [Test]
    [HandlerFunctions('NoExtHandler')]
    procedure NoPartExtension_PartRefillsAndMoves()
    // CELL NoExt: no part page extension.
    // CLAIM: without a part page extension, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host NoExt", HostRow);
        VerifyCell('', '', '', false, 'ND', 'Yes');
    end;

    [Test]
    [HandlerFunctions('CtlHandler')]
    procedure ExtAddedVariableField_PartRefillsAndMoves()
    // CELL Ctl: the measured part extension: an added variable field and OnAfterGetRecord.
    // CLAIM: with a part page extension that adds a variable field and OnAfterGetRecord, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host Ctl", HostRow);
        VerifyCell('', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('OpenHandler')]
    procedure ExtOnOpenPage_PartRefillsAndMoves()
    // CELL Open: Ctl + OnOpenPage of the part extension sets the Boolean.
    // CLAIM: an OnOpenPage of the part page extension that sets a Boolean runs at the open, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host Open", HostRow);
        VerifyCell('XO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('GuardHandler')]
    procedure ExtGuardedRead_PartRefillsAndMoves()
    // CELL Guard: Ctl + OnOpenPage + OnAfterGetRecord exits unless the Boolean.
    // CLAIM: with OnAfterGetRecord of the part page extension guarded by a Boolean that OnOpenPage set, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host Guard", HostRow);
        VerifyCell('XO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('GuardOffHandler')]
    procedure ExtGuardNeverSet_PartRefillsAndFieldStaysZero()
    // CELL GuardOff: Ctl + OnAfterGetRecord exits unless the Boolean, never set.
    // CLAIM: with the guard never set, the part refills and moves all the same, the extension logs no read and its field stays 0.00.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host GuardOff", HostRow);
        VerifyCell('', '', '', false, 'NZD', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('ModHideHandler')]
    procedure ExtModifyHidesBaseControl_PartRefillsAndMoves()
    // CELL ModHide: Ctl + modify(Day) Visible = Boolean, never set.
    // CLAIM: a base control that modify() hides by a Boolean answers Visible() = No, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host ModHide", HostRow);
        VerifyCell('', '', '', true, 'NE', 'No#Yes');
    end;

    [Test]
    [HandlerFunctions('ModShowHandler')]
    procedure ExtModifyShowsBaseControl_PartRefillsAndMoves()
    // CELL ModShow: Ctl + modify(Day) Visible = Boolean, set by OnOpenPage.
    // CLAIM: a base control that modify() shows by a Boolean answers Visible() = Yes, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host ModShow", HostRow);
        VerifyCell('XO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('VarHideHandler')]
    procedure ExtHiddenVariableField_PartRefillsAndMoves()
    // CELL VarHide: Ctl + added variable field Visible = Boolean, never set.
    // CLAIM: an added variable field hidden by a Boolean answers Visible() = No, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host VarHide", HostRow);
        VerifyCell('', '', '', true, 'ND', 'Yes#No');
    end;

    [Test]
    [HandlerFunctions('VarShowHandler')]
    procedure ExtShownVariableField_PartRefillsAndMoves()
    // CELL VarShow: Ctl + added variable field Visible = Boolean, set by OnOpenPage.
    // CLAIM: an added variable field shown by a Boolean answers Visible() = Yes, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host VarShow", HostRow);
        VerifyCell('XO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('RecFldHandler')]
    procedure ExtRecField_PartRefillsAndMoves()
    // CELL RecFld: Ctl + an added field bound to a Rec field.
    // CLAIM: with an added field bound to a Rec field, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host RecFld", HostRow);
        VerifyCell('', '', '', true, 'NEDD', 'Yes#Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('RecShowHandler')]
    procedure ExtShownRecField_PartRefillsAndMoves()
    // CELL RecShow: Ctl + an added Rec field Visible = Boolean, set by OnOpenPage.
    // CLAIM: with an added Rec field shown by a Boolean, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host RecShow", HostRow);
        VerifyCell('XO;', '', '', true, 'NEDD', 'Yes#Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('BaseOpenPartHandler')]
    procedure PartOnOpenPage_PartRefillsAndMoves()
    // CELL BaseOpenPart: Ctl + the part itself has OnOpenPage.
    // CLAIM: an OnOpenPage of the part itself runs at the open, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host BaseOpenPart", HostRow);
        VerifyCell('BO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('AllHandler')]
    procedure AllPartExtensionFacts_PartRefillsAndMoves()
    // CELL All: all part extension facts together.
    // CLAIM: with all part page extension facts together, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host All", HostRow);
        VerifyCell('XO;', '', '', true, 'NEDD', 'Yes#Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('RealHandler')]
    procedure AllFactsAndOwnOnOpenPage_PartRefillsAndMoves()
    // CELL Real: all facts together and base OnOpenPage on part and host.
    // CLAIM: with all the facts together and the OnOpenPage of part and host, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenReal(HostRow);
        VerifyCell('HO;HXO;BO;XO;', 'HXR;', 'S;', true, 'NEDD', 'Yes#Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('BaseOpenHostHandler')]
    procedure HostOnOpenPage_PartRefillsAndMoves()
    // CELL BaseOpenHost: Ctl + the host itself has OnOpenPage.
    // CLAIM: an OnOpenPage of the host itself runs at the open, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host BaseOpenHost", HostRow);
        VerifyCell('HO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('HostReadHandler')]
    procedure HostExtOnAfterGetRecord_PartRefillsAndMoves()
    // CELL HostRead: Ctl + host extension OnAfterGetRecord.
    // CLAIM: OnAfterGetRecord of the host page extension runs after the host's own call of the part at the open, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host HostRead", HostRow);
        VerifyCell('', 'HXR;', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('HostOpenHandler')]
    procedure HostExtOnOpenPage_PartRefillsAndMoves()
    // CELL HostOpen: Ctl + host extension OnOpenPage.
    // CLAIM: an OnOpenPage of the host page extension runs at the open, and the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host HostOpen", HostRow);
        VerifyCell('HXO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('SideIdleHandler')]
    procedure HostExtAddsUncalledPart_PartRefillsAndMoves()
    // CELL SideIdle: Ctl + host extension adds a shown second part nothing calls. Its one-fact control is HostOpen: the host extension has OnOpenPage in both.
    // CLAIM: with a second part added by the host page extension that nothing calls, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideIdle", HostRow);
        VerifyCell('HXO;', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('SideCallHandler')]
    procedure ValidateCallsAddedPart_PartRefillsAndMoves()
    // CELL SideCall: OnAfterValidate calls the shown added part, which asks nothing. Its one-fact control is SideIdle.
    // CLAIM: with OnAfterValidate calling the added part, which asks no Update, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideCall", HostRow);
        VerifyCell('HXO;', '', 'S;', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('SideUpdHandler')]
    procedure AddedPartAsksUpdate_PartRefillsAndMoves()
    // CELL SideUpd: OnAfterValidate calls the shown added part, which asks CurrPage.Update(false). Its one-fact control is SideCall.
    // CLAIM: an added part asking CurrPage.Update(false) from OnAfterValidate does not change the refill: the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideUpd", HostRow);
        VerifyCell('HXO;', '', 'S;', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('SideHidHandler')]
    procedure HiddenAddedPartAsksUpdate_PartRefillsAndMoves()
    // CELL SideHid: OnAfterValidate calls the hidden added part, which asks CurrPage.Update(false). Its one-fact control is SideUpd.
    // CLAIM: a hidden added part asking CurrPage.Update(false) from OnAfterValidate does not change the refill: the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG XH Host SideHid", HostRow);
        VerifyCell('HXO;', '', 'S;', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('CuRouteHandler')]
    procedure HostRunFromCodeunit_PartRefillsAndMoves()
    // CELL CuRoute: Ctl, the host run by Page.RunModal from a codeunit.
    // CLAIM: with the host run by Page.RunModal from a codeunit, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenCuRoute(HostRow);
        VerifyCell('', '', '', true, 'NED', 'Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('AllCallHandler')]
    procedure AllExtensionFacts_PartRefillsAndMoves()
    // CELL AllCall: all extension facts, the added part asks nothing.
    // CLAIM: with all extension facts, the added part asking nothing, the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenAllCall(HostRow);
        VerifyCell('HXO;XO;', 'HXR;', 'S;', true, 'NEDD', 'Yes#Yes#Yes');
    end;

    [Test]
    [HandlerFunctions('AllUpdHandler')]
    procedure AllExtensionFactsAndSecondUpdate_PartRefillsAndMoves()
    // CELL AllUpd: all extension facts, the added part asks CurrPage.Update(false).
    // CLAIM: with all extension facts, the added part asking CurrPage.Update(false), the part refills after the SetValue and moves as the measured cell does.
    var
        HostRow: Record "LT SF Day Host";
        Opener: Codeunit "PAG XH Opener";
    begin
        Initialize();
        HostRow.SetRange(Code, 'A');
        Opener.OpenAllUpd(HostRow);
        VerifyCell('HXO;XO;', 'HXR;', 'S;', true, 'NEDD', 'Yes#Yes#Yes');
    end;

    [ModalPageHandler]
    procedure NoExtHandler(var Host: TestPage "PAG XH Host NoExt")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CtlHandler(var Host: TestPage "PAG XH Host Ctl")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OpenHandler(var Host: TestPage "PAG XH Host Open")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure GuardHandler(var Host: TestPage "PAG XH Host Guard")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure GuardOffHandler(var Host: TestPage "PAG XH Host GuardOff")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModHideHandler(var Host: TestPage "PAG XH Host ModHide")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModShowHandler(var Host: TestPage "PAG XH Host ModShow")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure VarHideHandler(var Host: TestPage "PAG XH Host VarHide")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure VarShowHandler(var Host: TestPage "PAG XH Host VarShow")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RecFldHandler(var Host: TestPage "PAG XH Host RecFld")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RecShowHandler(var Host: TestPage "PAG XH Host RecShow")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BaseOpenPartHandler(var Host: TestPage "PAG XH Host BaseOpenPart")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AllHandler(var Host: TestPage "PAG XH Host All")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RealHandler(var Host: TestPage "PAG XH Host Real")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BaseOpenHostHandler(var Host: TestPage "PAG XH Host BaseOpenHost")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HostReadHandler(var Host: TestPage "PAG XH Host HostRead")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HostOpenHandler(var Host: TestPage "PAG XH Host HostOpen")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideIdleHandler(var Host: TestPage "PAG XH Host SideIdle")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideCallHandler(var Host: TestPage "PAG XH Host SideCall")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideUpdHandler(var Host: TestPage "PAG XH Host SideUpd")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SideHidHandler(var Host: TestPage "PAG XH Host SideHid")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CuRouteHandler(var Host: TestPage "PAG XH Host Ctl")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AllCallHandler(var Host: TestPage "PAG XH Host AllCall")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AllUpdHandler(var Host: TestPage "PAG XH Host AllUpd")
    var
        Walk: Text;
        Moved: Boolean;
        i: Integer;
    begin
        OpenSeen := Walker.Take();
        Host.RefillCode.SetValue('R');
        SetSeen := Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '|' + Walker.Take();
        for i := 1 to 24 do begin
            if i <= 21 then
                Moved := Host.Lines.Previous()
            else
                Moved := Host.Lines.Next();
            Walk += Format(Moved) + ':' + Host.Lines."Day No.".Value() + '#' + Host.Lines.ExtDay.Value() + '#' + Host.Lines.ExtRecDay.Value() + '#' + Host.Lines.Day.Value() + '[' + Walker.Take() + '],';
        end;
        WalkSeen := Walk;
        VisibleSeen := Format(Host.Lines.Day.Visible()) + '#' + Format(Host.Lines.ExtDay.Visible()) + '#' + Format(Host.Lines.ExtRecDay.Visible()) + '|' + Walker.Take();
        Host.OK().Invoke();
    end;

    // The five observations of a cell. OpenPrefix: what the OnOpenPage triggers logged; HostRead: what the host extension's
    // OnAfterGetRecord logged; Side: what the added part's procedure logged; Xr: the part extension's OnAfterGetRecord logs XR
    // after each read; Columns: the values read of one row (N: Day No., E: the extension's day as a Decimal, Z: that field left
    // at zero, D: a date); Visibility: Visible() of Day, ExtDay and ExtRecDay where the part has them.
    local procedure VerifyCell(OpenPrefix: Text; HostRead: Text; Side: Text; Xr: Boolean; Columns: Text; Visibility: Text)
    var
        ExtRead: Text;
    begin
        if Xr then
            ExtRead := 'XR;';
        Assert.AreEqual(OpenPrefix + 'U(A):0;' + HostRead + Window('F(=><)=Y:30;', Xr), OpenSeen, 'open');
        Assert.AreEqual(
            Shown(30, Columns) + '|U(R):10;XV;' + Side + 'R30;' + ExtRead + Window('F(=>)=Y:30;', Xr), SetSeen, 'set');
        Assert.AreEqual(Walked(Xr, Columns), WalkSeen, 'walk');
        Assert.AreEqual(Visibility + '|', VisibleSeen, 'visible');
        Assert.AreEqual('R13;' + ExtRead + 'XC;', Walker.Take(), 'close');
    end;

    // The part's find and read of its window: the row found, 19 rows on, the row found again and 20 rows back.
    local procedure Window(Find: Text; Xr: Boolean): Text
    var
        One: Text;
        Each: Text;
    begin
        Each := '+R';
        if Xr then begin
            One := 'XR;';
            Each := '+R+XR';
        end;
        exit(Find + 'R30;' + One + 'N(1)=1:' + Each + '{31..49};R30;' + One + 'N(-1)=-1:' + Each + '{29..10};');
    end;

    // 20 Previous from day 30 to day 10, the top row held; Previous there reads on to day 1 and answers No; three Next.
    local procedure Walked(Xr: Boolean; Columns: Text) Result: Text
    var
        Each: Text;
        Day: Integer;
    begin
        Each := '+R';
        if Xr then
            Each := '+R+XR';
        for Day := 29 downto 10 do
            Result += 'Yes:' + Shown(Day, Columns) + '[],';
        Result += 'No:' + Shown(10, Columns) + '[N(-1)=-1:' + Each + '{9..1};N(-1)=0:{1..1};],';
        for Day := 11 to 13 do
            Result += 'Yes:' + Shown(Day, Columns) + '[],';
    end;

    local procedure Shown(Day: Integer; Columns: Text) Result: Text
    var
        i: Integer;
    begin
        for i := 1 to StrLen(Columns) do begin
            if i > 1 then
                Result += '#';
            case Columns[i] of
                'N':
                    Result += Format(Day);
                'E':
                    Result += Format(Day) + '.00';
                'Z':
                    Result += '0.00';
                'D':
                    Result += '1/' + Format(Day) + '/2030';
            end;
        end;
    end;
}
