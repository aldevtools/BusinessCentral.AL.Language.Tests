// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 84115 and 84118, codeunits 84116 and 84119 (logs), pages 84117 and 84120 -
//   84144, test codeunit 84145 (writer NRP)
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; each log must be a
//   SingleInstance codeunit of its own, so the parts and logs are copies with own ids
// Probe: al-runner issue 10655 (PR 10669, review round 5): whether the part and log of OpenFirstRowWhich.al (68773 with log 68771,
//   Mode API) read on the opens of a host that shows no row as the part and log of NoRowHostCalls.al (67229 with log 67228, OneRow
//   API) do.
// Facts: table 84115, codeunit 84116 and page 84117 are table 68770, codeunit 68771 and page 68773 of OpenFirstRowWhich.al line for
//   line (renamed); table 84118, codeunit 84119 and page 84120 are table 67227, codeunit 67228 and page 67229 of NoRowHostCalls.al
//   line for line (renamed). Both parts are ListParts over a temporary table whose OnOpenPage inserts R1 alpha, R2 bravo, R3 charlie
//   and calls Rec.FindFirst() (the OFR log in mode FirstRow, the NRC log with OneRow off), or inserts R1 only and finds nothing (mode
//   OneRow, OneRow on); OnFindRecord logs F:<Which>=<found>, OnNextRecord N:<steps>=<moved>, OnAfterGetRecord R:<No.>. The OFR log
//   keeps its mode across Clear and is read with Dump; the NRC log's Clear also turns OneRow off and it is read with Take.
//   For each part, four hosts over a temporary table of the part's table, with no row, a field HostNo and the part unlinked: Card,
//   Document, ListPlus, and Card with an empty OnOpenPage (84121 - 84128). 84129 - 84144 are a copy of each host and of its part that
//   only the FirstOpen cell of that pair opens, so it is the first open of both pages in the session.
//   Cells, for each part and host: the first open (FirstOpen); OpenView, Close, OpenView with the log kept (SecondOpen_NoClear); the
//   same with the log of the first open taken as 'pre' (SecondOpen_Clear); a third open after two (ThirdOpen); the first open with
//   one row (OFR mode OneRow, NRC OneRow on), then the second with three rows and FindFirst, the log kept (OneRowThenFirstRow_NoClear).
//   A cell observes 'pre' (the log of the earlier opens), 'open' (the log of the observed open) or 'log' (both opens), and 'current'
//   (the part's No. after the last open, read in a TryFunction: an error is observed with ObserveError).
// Not measured (kept fixed by every cell): the stored-part host (OpenFirstRowWhich.al's part is over a temporary table only); a host
//   that shows a row; a linked part; opens other than OpenView; calls after the open; the OFR log's other modes; part types other
//   than ListPart and hosts other than Card, Document and ListPlus.
// Result (27.5, 28.5, 29.0 alike): the two parts and their logs read the same in every cell. Every open, on each of the four hosts,
//   reads F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0; and the part shows R1: the first open of the session, the second
//   (the same log twice when it is kept, or once after the first open's 'pre'), and the third. The one-row open reads
//   F:=>=Yes;R:R1;N:1=0;N:-1=0;, and the FirstRow open after it, with no Clear, reads the whole view as above and shows R1.
// BC versions: 27, 28, 29

table 84115 "LT NRP OFR Row"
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

codeunit 84116 "LT NRP OFR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        FirstRowId: Guid;
        Mode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    procedure SetMode(NewMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared)
    begin
        Mode := NewMode;
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure FindsInOpen(): Boolean
    begin
        exit(Mode = Mode::FirstRow);
    end;

    procedure Fill(var Row: Record "LT NRP OFR Row")
    var
        Buffer: Record "LT NRP OFR Row" temporary;
    begin
        if Mode = Mode::CopyShared then begin
            Insert(Buffer, 'R1', 'alpha');
            Insert(Buffer, 'R2', 'bravo');
            Insert(Buffer, 'R3', 'charlie');
            Buffer.FindFirst();
            Row.Copy(Buffer, true);
            exit;
        end;
        case Mode of
            Mode::OneRow, Mode::OneRowFirst:
                Insert(Row, 'R1', 'alpha');
            Mode::Reverse, Mode::ReverseFindEq:
                begin
                    Insert(Row, 'R3', 'charlie');
                    Insert(Row, 'R2', 'bravo');
                    Insert(Row, 'R1', 'alpha');
                end;
            else begin
                Insert(Row, 'R1', 'alpha');
                Insert(Row, 'R2', 'bravo');
                Insert(Row, 'R3', 'charlie');
            end;
        end;
        Position(Row);
    end;

    procedure Position(var Row: Record "LT NRP OFR Row")
    begin
        case Mode of
            Mode::FirstRow, Mode::OneRowFirst:
                Row.FindFirst();
            Mode::SecondRow:
                Row.Get('R2');
            Mode::GetFirst:
                Row.Get('R1');
            Mode::Filtered:
                begin
                    Row.SetRange("No.", 'R2', 'R3');
                    Row.FindFirst();
                end;
            Mode::FindMinus:
                Row.Find('-');
            Mode::FindSetFirst:
                Row.FindSet();
            Mode::LastBack:
                begin
                    Row.FindLast();
                    Row.Next(-1);
                    Row.Next(-1);
                end;
            Mode::BySystemId:
                Row.GetBySystemId(FirstRowId);
            Mode::ReverseFindEq:
                Row.Find('=');
        end;
    end;

    procedure InsertRows(var Row: Record "LT NRP OFR Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NRP OFR Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
        if No = 'R1' then
            FirstRowId := Row.SystemId;
    end;

    procedure Find(var Row: Record "LT NRP OFR Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NRP OFR Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// OpenFirstRowWhich.al's part 68773, line for line.
page 84117 "LT NRP OFR Part"
{
    PageType = ListPart;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

table 84118 "LT NRP NRC Row"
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

codeunit 84119 "LT NRP NRC Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        OneRow: Boolean;

    procedure Clear()
    begin
        Entries := '';
        OneRow := false;
    end;

    procedure SetOneRow(NewOneRow: Boolean)
    begin
        OneRow := NewOneRow;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;

    // The self-filled part's OnOpenPage: R1, R2, R3 and FindFirst, or R1 only and no find.
    procedure Fill(var Row: Record "LT NRP NRC Row")
    begin
        if OneRow then begin
            Insert(Row, 'R1', 'alpha');
            exit;
        end;
        InsertRows(Row);
        Row.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT NRP NRC Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure Insert(var Row: Record "LT NRP NRC Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NRP NRC Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NRP NRC Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// NoRowHostCalls.al's part 67229, line for line.
page 84120 "LT NRP NRC Part"
{
    PageType = ListPart;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A Card host with no row and no trigger, with the OFR part.
page 84121 "LT NRP OFR Card"
{
    PageType = Card;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with no row and no trigger, with the OFR part.
page 84122 "LT NRP OFR Doc"
{
    PageType = Document;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host with no row and no trigger, with the OFR part.
page 84123 "LT NRP OFR ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row whose only trigger is an empty OnOpenPage, with the OFR part.
page 84124 "LT NRP OFR CardOpen"
{
    PageType = Card;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A Card host with no row and no trigger, with the NRC part.
page 84125 "LT NRP NRC Card"
{
    PageType = Card;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC Part") { ApplicationArea = All; }
        }
    }
}

// A Document host with no row and no trigger, with the NRC part.
page 84126 "LT NRP NRC Doc"
{
    PageType = Document;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host with no row and no trigger, with the NRC part.
page 84127 "LT NRP NRC ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row whose only trigger is an empty OnOpenPage, with the NRC part.
page 84128 "LT NRP NRC CardOpen"
{
    PageType = Card;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A copy of the OFR part that only OFR_Card_FirstOpen opens.
page 84129 "LT NRP OFR CP Card"
{
    PageType = ListPart;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

// A copy of a Card host with no row and no trigger, with the copy of the OFR part, that only OFR_Card_FirstOpen opens.
page 84130 "LT NRP OFR CH Card"
{
    PageType = Card;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR CP Card") { ApplicationArea = All; }
        }
    }
}

// A copy of the OFR part that only OFR_Doc_FirstOpen opens.
page 84131 "LT NRP OFR CP Doc"
{
    PageType = ListPart;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

// A copy of a Document host with no row and no trigger, with the copy of the OFR part, that only OFR_Doc_FirstOpen opens.
page 84132 "LT NRP OFR CH Doc"
{
    PageType = Document;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR CP Doc") { ApplicationArea = All; }
        }
    }
}

// A copy of the OFR part that only OFR_ListPlus_FirstOpen opens.
page 84133 "LT NRP OFR CP ListPlus"
{
    PageType = ListPart;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

// A copy of a ListPlus host with no row and no trigger, with the copy of the OFR part, that only OFR_ListPlus_FirstOpen opens.
page 84134 "LT NRP OFR CH ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR CP ListPlus") { ApplicationArea = All; }
        }
    }
}

// A copy of the OFR part that only OFR_CardOpen_FirstOpen opens.
page 84135 "LT NRP OFR CP CardOpen"
{
    PageType = ListPart;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT NRP OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

// A copy of a Card host with no row whose only trigger is an empty OnOpenPage, with the copy of the OFR part, that only OFR_CardOpen_FirstOpen opens.
page 84136 "LT NRP OFR CH CardOpen"
{
    PageType = Card;
    SourceTable = "LT NRP OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP OFR CP CardOpen") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A copy of the NRC part that only NRC_Card_FirstOpen opens.
page 84137 "LT NRP NRC CP Card"
{
    PageType = ListPart;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of a Card host with no row and no trigger, with the copy of the NRC part, that only NRC_Card_FirstOpen opens.
page 84138 "LT NRP NRC CH Card"
{
    PageType = Card;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC CP Card") { ApplicationArea = All; }
        }
    }
}

// A copy of the NRC part that only NRC_Doc_FirstOpen opens.
page 84139 "LT NRP NRC CP Doc"
{
    PageType = ListPart;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of a Document host with no row and no trigger, with the copy of the NRC part, that only NRC_Doc_FirstOpen opens.
page 84140 "LT NRP NRC CH Doc"
{
    PageType = Document;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC CP Doc") { ApplicationArea = All; }
        }
    }
}

// A copy of the NRC part that only NRC_ListPlus_FirstOpen opens.
page 84141 "LT NRP NRC CP ListPlus"
{
    PageType = ListPart;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of a ListPlus host with no row and no trigger, with the copy of the NRC part, that only NRC_ListPlus_FirstOpen opens.
page 84142 "LT NRP NRC CH ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC CP ListPlus") { ApplicationArea = All; }
        }
    }
}

// A copy of the NRC part that only NRC_CardOpen_FirstOpen opens.
page 84143 "LT NRP NRC CP CardOpen"
{
    PageType = ListPart;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRP NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of a Card host with no row whose only trigger is an empty OnOpenPage, with the copy of the NRC part, that only NRC_CardOpen_FirstOpen opens.
page 84144 "LT NRP NRC CH CardOpen"
{
    PageType = Card;
    SourceTable = "LT NRP NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRP NRC CP CardOpen") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

codeunit 84145 "LT NRP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        OfrLog: Codeunit "LT NRP OFR Log";
        NrcLog: Codeunit "LT NRP NRC Log";
        OfrMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    local procedure Initialize()
    begin
        OfrLog.Clear();
        OfrLog.SetMode(OfrMode::FirstRow);
        NrcLog.Clear();
        Clear(Observer);
    end;

    local procedure TakeOfr() Taken: Text
    begin
        Taken := OfrLog.Dump();
        OfrLog.Clear();
    end;

    [TryFunction]
    local procedure TryCurrent84121(var H: TestPage "LT NRP OFR Card"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84121(Name: Text; var H: TestPage "LT NRP OFR Card")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84121(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84122(var H: TestPage "LT NRP OFR Doc"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84122(Name: Text; var H: TestPage "LT NRP OFR Doc")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84122(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84123(var H: TestPage "LT NRP OFR ListPlus"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84123(Name: Text; var H: TestPage "LT NRP OFR ListPlus")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84123(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84124(var H: TestPage "LT NRP OFR CardOpen"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84124(Name: Text; var H: TestPage "LT NRP OFR CardOpen")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84124(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84125(var H: TestPage "LT NRP NRC Card"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84125(Name: Text; var H: TestPage "LT NRP NRC Card")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84125(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84126(var H: TestPage "LT NRP NRC Doc"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84126(Name: Text; var H: TestPage "LT NRP NRC Doc")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84126(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84127(var H: TestPage "LT NRP NRC ListPlus"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84127(Name: Text; var H: TestPage "LT NRP NRC ListPlus")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84127(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84128(var H: TestPage "LT NRP NRC CardOpen"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84128(Name: Text; var H: TestPage "LT NRP NRC CardOpen")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84128(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84130(var H: TestPage "LT NRP OFR CH Card"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84130(Name: Text; var H: TestPage "LT NRP OFR CH Card")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84130(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84132(var H: TestPage "LT NRP OFR CH Doc"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84132(Name: Text; var H: TestPage "LT NRP OFR CH Doc")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84132(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84134(var H: TestPage "LT NRP OFR CH ListPlus"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84134(Name: Text; var H: TestPage "LT NRP OFR CH ListPlus")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84134(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84136(var H: TestPage "LT NRP OFR CH CardOpen"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84136(Name: Text; var H: TestPage "LT NRP OFR CH CardOpen")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84136(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84138(var H: TestPage "LT NRP NRC CH Card"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84138(Name: Text; var H: TestPage "LT NRP NRC CH Card")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84138(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84140(var H: TestPage "LT NRP NRC CH Doc"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84140(Name: Text; var H: TestPage "LT NRP NRC CH Doc")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84140(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84142(var H: TestPage "LT NRP NRC CH ListPlus"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84142(Name: Text; var H: TestPage "LT NRP NRC CH ListPlus")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84142(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryCurrent84144(var H: TestPage "LT NRP NRC CH CardOpen"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveCurrent84144(Name: Text; var H: TestPage "LT NRP NRC CH CardOpen")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryCurrent84144(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure OFR_Card_FirstOpen()
    var
        H: TestPage "LT NRP OFR CH Card";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84130('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Card_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP OFR Card";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84121('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Card_SecondOpen_Clear()
    var
        H: TestPage "LT NRP OFR Card";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84121('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Card_ThirdOpen()
    var
        H: TestPage "LT NRP OFR Card";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84121('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Card_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP OFR Card";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::OneRow);
        H.OpenView();
        H.Close();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84121('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Doc_FirstOpen()
    var
        H: TestPage "LT NRP OFR CH Doc";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84132('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Doc_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP OFR Doc";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84122('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Doc_SecondOpen_Clear()
    var
        H: TestPage "LT NRP OFR Doc";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84122('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Doc_ThirdOpen()
    var
        H: TestPage "LT NRP OFR Doc";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84122('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_Doc_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP OFR Doc";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::OneRow);
        H.OpenView();
        H.Close();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84122('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_ListPlus_FirstOpen()
    var
        H: TestPage "LT NRP OFR CH ListPlus";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84134('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_ListPlus_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP OFR ListPlus";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84123('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_ListPlus_SecondOpen_Clear()
    var
        H: TestPage "LT NRP OFR ListPlus";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84123('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_ListPlus_ThirdOpen()
    var
        H: TestPage "LT NRP OFR ListPlus";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84123('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_ListPlus_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP OFR ListPlus";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::OneRow);
        H.OpenView();
        H.Close();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84123('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardOpen_FirstOpen()
    var
        H: TestPage "LT NRP OFR CH CardOpen";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84136('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardOpen_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP OFR CardOpen";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84124('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardOpen_SecondOpen_Clear()
    var
        H: TestPage "LT NRP OFR CardOpen";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84124('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardOpen_ThirdOpen()
    var
        H: TestPage "LT NRP OFR CardOpen";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', TakeOfr());
        H.OpenView();
        Observer.Observe('open', TakeOfr());
        ObserveCurrent84124('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OFR_CardOpen_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP OFR CardOpen";
    begin
        Initialize();
        OfrLog.SetMode(OfrMode::OneRow);
        H.OpenView();
        H.Close();
        OfrLog.SetMode(OfrMode::FirstRow);
        H.OpenView();
        Observer.Observe('log', TakeOfr());
        ObserveCurrent84124('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Card_FirstOpen()
    var
        H: TestPage "LT NRP NRC CH Card";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84138('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Card_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP NRC Card";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84125('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Card_SecondOpen_Clear()
    var
        H: TestPage "LT NRP NRC Card";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84125('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Card_ThirdOpen()
    var
        H: TestPage "LT NRP NRC Card";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84125('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Card_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP NRC Card";
    begin
        Initialize();
        NrcLog.SetOneRow(true);
        H.OpenView();
        H.Close();
        NrcLog.SetOneRow(false);
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84125('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Doc_FirstOpen()
    var
        H: TestPage "LT NRP NRC CH Doc";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84140('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Doc_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP NRC Doc";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84126('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Doc_SecondOpen_Clear()
    var
        H: TestPage "LT NRP NRC Doc";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84126('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Doc_ThirdOpen()
    var
        H: TestPage "LT NRP NRC Doc";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84126('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_Doc_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP NRC Doc";
    begin
        Initialize();
        NrcLog.SetOneRow(true);
        H.OpenView();
        H.Close();
        NrcLog.SetOneRow(false);
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84126('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_ListPlus_FirstOpen()
    var
        H: TestPage "LT NRP NRC CH ListPlus";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84142('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_ListPlus_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP NRC ListPlus";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84127('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_ListPlus_SecondOpen_Clear()
    var
        H: TestPage "LT NRP NRC ListPlus";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84127('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_ListPlus_ThirdOpen()
    var
        H: TestPage "LT NRP NRC ListPlus";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84127('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_ListPlus_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP NRC ListPlus";
    begin
        Initialize();
        NrcLog.SetOneRow(true);
        H.OpenView();
        H.Close();
        NrcLog.SetOneRow(false);
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84127('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardOpen_FirstOpen()
    var
        H: TestPage "LT NRP NRC CH CardOpen";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84144('current', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardOpen_SecondOpen_NoClear()
    var
        H: TestPage "LT NRP NRC CardOpen";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84128('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardOpen_SecondOpen_Clear()
    var
        H: TestPage "LT NRP NRC CardOpen";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84128('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardOpen_ThirdOpen()
    var
        H: TestPage "LT NRP NRC CardOpen";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', NrcLog.Take());
        H.OpenView();
        Observer.Observe('open', NrcLog.Take());
        ObserveCurrent84128('current', H);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure NRC_CardOpen_OneRowThenFirstRow_NoClear()
    var
        H: TestPage "LT NRP NRC CardOpen";
    begin
        Initialize();
        NrcLog.SetOneRow(true);
        H.OpenView();
        H.Close();
        NrcLog.SetOneRow(false);
        H.OpenView();
        Observer.Observe('log', NrcLog.Take());
        ObserveCurrent84128('current', H);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;
}
