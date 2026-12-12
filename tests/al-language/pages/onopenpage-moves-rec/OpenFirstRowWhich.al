// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 68770, codeunit 68771 (log), pages 68772 - 68774 and 68776 - 68786, test codeunit 68775
//   (writer OFR)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 10481: the Which the first OnFindRecord of an open gets when OnOpenPage left Rec on the first row of the view.
// Facts: a List page over a temporary table (no host, no extension). Its OnOpenPage inserts R1, R2, R3 (Insert leaves Rec on R3) and then,
//   by the mode of the log codeunit: FirstRow calls Rec.FindFirst() (Rec on R1), SecondRow calls Rec.Get('R2'), NoFind does nothing (Rec
//   stays on R3), GetFirst calls Rec.Get('R1') (Rec on R1 without a find), Filtered calls Rec.SetRange("No.", 'R2', 'R3') and
//   Rec.FindFirst() (Rec on R2, the first row of the view). OnFindRecord logs F:<Which>=<found> and returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns
//   Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. Opened with OpenView, OpenEdit, Page.Run behind TestPage.Trap and Page.RunModal under a
//   ModalPageHandler. The control in a host: the same page as a ListPart in a plain Card over a temporary table (one row H), left on R1.
//   Over a normal table: page 68776 is the same List without SourceTableTemporary; the test inserts R1, R2, R3 and its OnOpenPage calls
//   Rec.FindFirst().
//   Every cell opens and closes the page once first: the reads of an open that is not the first one of the page in the session start with
//   a find (pages/list-order/AiListOrderTests.al, OpenOnRow_SetPositionInOnOpenPage_LastRow_OpenLog). The two NoWarmOpen cells do not:
//   each opens a copy of the List (68777 with FindFirst, 68778 with Get('R2')) that no other test opens, so its open is the first one of
//   that page in the session whatever the order of the tests.
//   Other sources of Rec on the first row (al-runner PR 10506, review round 1): OnOpenPage inserts R1 only and finds nothing (OneRow),
//   inserts R1 only and calls Rec.FindFirst() (OneRowFirst), or inserts R3, R2, R1 in that order and finds nothing, so Insert leaves Rec
//   on R1 (Reverse); on the List with OpenView.
//   Other hosts of the ListPart (FindFirst), each a plain Card over a temporary table with the part, opened with OpenView: 68779 inserts
//   no host row; 68780 inserts H and has an empty OnAfterGetRecord; 68781 inserts H and its OnAfterGetRecord calls the part's
//   MoveToSecond (logs P:R2=<found> of Rec.Get('R2')); 68782 inserts H and its OnAfterGetRecord calls the part's UpdateNoSave (logs
//   P:Update, then CurrPage.Update(false)). The log shows the reads before and after the part procedure.
//   More sources (al-runner PR 10506, review round 2), on the List after R1, R2, R3 are inserted: Rec.Find('-') (FindMinus),
//   Rec.FindSet() (FindSetFirst), Rec.FindLast() and Rec.Next(-1) twice (LastBack), Rec.GetBySystemId of R1's SystemId kept at its
//   Insert (BySystemId); R3, R2, R1 inserted and Rec.Find('=') (ReverseFindEq); and Rec.Copy(Buffer, true) after Buffer.FindFirst(),
//   where Buffer is a temporary record holding R1, R2, R3 and Rec is not read (CopyShared). Over the normal table, page 68783 moves
//   Rec in OnInit by Rec.FindFirst() (logs I:<No.>); its OnOpenPage logs O and, in mode FirstRow only, calls Rec.FindFirst() again.
//   Other host controls: 68784 inserts H and has a field whose source expression asks the part's UpdateNoSave; 68785 inserts H and
//   has a second part, 68786 "LT OFR Part B" (unlinked, temporary, one row its OnOpenPage inserts, no log).
//   A cell observes 'open' (the log of the open) and 'current' (the row the page shows after the open).
//   Calls after the open (corpus PR 2151, al-runner issue 10682): on host 68779 with no row, the part's or the host's filter, key or
//   sort, each followed by the part's First, and First alone; see the comment above OfrHostNoRow_OpenView_ThenSetFilterRange.
// Result (27.5, 28.5, 29.0 alike): the first OnFindRecord of the open gets '=>' on every route and in the part, also with Rec left on
//   the first row: F:=>=Yes, then the rows from R1 down and back up to R1, which the page shows. The same when Rec reached R1 by
//   Get('R1') instead of a find, and over the normal table. With Rec left on R2 the reads start at R2, and with Rec on R3 (no find) at R3;
//   in the view filtered to R2..R3, Rec on its first row R2 reads R2, R3 and back up to R2. Each page then shows the row Rec was left on.
//   The first open of a page in the session (the NoWarmOpen cells) reads the same as a later one: '=>' with Rec on R1 and on R2.
//   The other sources of Rec on the first row get '=>' too: one row with no find or with FindFirst (F:=>=Yes;R:R1;N:1=0;N:-1=0;), and
//   R3, R2, R1 inserted in that order with no find (the FindFirst log). So do the other hosts of the part, each showing R1: with no
//   host row and with an empty OnAfterGetRecord the part reads as in the plain host. When the host's OnAfterGetRecord moves the part's
//   Rec to R2, it runs before the part's first find (P:R2=Yes), one OnAfterGetRecord of the part with R1 follows, then the reads start
//   with '=>' at R1 as in the plain host. When it asks the part's CurrPage.Update(false) (P:Update, before any read of the part), the
//   part reads the whole view twice, each time from '=>' at R1.
//   The sources of review round 2 get '=>' as well, each with the FindFirst log and R1 shown: Find('-'), FindSet(), FindLast() and
//   Next(-1) twice, GetBySystemId, Find('=') after the reverse insert, and Rec.Copy(Buffer, true) with no read on Rec. Over the normal
//   table, Rec moved to R1 in OnInit gives I:R1;O; and then the same log, whether OnOpenPage leaves Rec or finds again. A host field
//   whose source expression asks the part's CurrPage.Update(false) reads as the host's OnAfterGetRecord does (P:Update, then the whole
//   view twice from '=>'); a second unlinked part leaves the first part's log as in the plain host.
//   The calls after the open on host 68779 (the open reads as in the plain host, R1 shown): the part's Filter.SetFilter("No.",
//   'R2..R3') reads again from F:-=Yes at R2 (R:R2;N:1=1;R:R3;N:1=0;) and shows R2; SetFilter("No.", 'R2') gives F:-=Yes;R:R2;N:1=0;
//   and R2; SetCurrentKey("No.") reads the whole view again from F:-=Yes at R1 and shows R1; Ascending(false) reads it from R3 down
//   (F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;) and shows R3. The host's Filter.SetFilter("No.", 'H') reads nothing in the part,
//   which stays on R1. Every call returns without an error, and the part's First after it, or alone, returns Yes, reads nothing and
//   leaves the row shown.
// BC versions: 27, 28, 29

table 68770 "LT OFR Row"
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

codeunit 68771 "LT OFR Log"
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

    procedure Fill(var Row: Record "LT OFR Row")
    var
        Buffer: Record "LT OFR Row" temporary;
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

    procedure Position(var Row: Record "LT OFR Row")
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

    procedure InsertRows(var Row: Record "LT OFR Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT OFR Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
        if No = 'R1' then
            FirstRowId := Row.SystemId;
    end;

    procedure Find(var Row: Record "LT OFR Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT OFR Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

page 68772 "LT OFR List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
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
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

page 68773 "LT OFR Part"
{
    PageType = ListPart;
    SourceTable = "LT OFR Row";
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
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

page 68774 "LT OFR Host"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The List over the normal table: the test inserts the rows; OnOpenPage positions Rec.
page 68776 "LT OFR Real List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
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
        Log: Codeunit "LT OFR Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of "LT OFR List" that only the NoWarmOpen cell of its mode opens.
page 68777 "LT OFR Cold List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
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
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of "LT OFR List" that only the NoWarmOpen cell of its mode opens.
page 68778 "LT OFR Cold List 2"
{
    PageType = List;
    SourceTable = "LT OFR Row";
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
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The host of the part with no row of its own.
page 68779 "LT OFR Host No Row"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }
}

// The host with one row and an empty OnAfterGetRecord.
page 68780 "LT OFR Host Empty AGR"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
    end;
}

// The host whose OnAfterGetRecord moves the part's Rec to R2.
page 68781 "LT OFR Host Move"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.MoveToSecond();
    end;
}

// The host whose OnAfterGetRecord asks the part's CurrPage.Update(false).
page 68782 "LT OFR Host Update"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.UpdateNoSave();
    end;
}

// The List over the normal table that moves Rec in OnInit; its OnOpenPage finds again in mode FirstRow only.
page 68783 "LT OFR Real Init List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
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

    trigger OnInit()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Rec.FindFirst();
        Log.Add('I:' + Rec."No.");
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('O');
        if Log.FindsInOpen() then
            Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The host with a field whose source expression asks the part's CurrPage.Update(false).
page 68784 "LT OFR Host Field Update"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(PartUpdate; AskPartUpdate()) { ApplicationArea = All; Caption = 'Part Update'; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    local procedure AskPartUpdate(): Text
    begin
        CurrPage.Lines.Page.UpdateNoSave();
        exit('U');
    end;
}

// The host with a second, unlinked part.
page 68785 "LT OFR Host Two Parts"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
            part(LinesB; "LT OFR Part B") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The second part of 68785: unlinked, temporary, one row of its own, no log.
page 68786 "LT OFR Part B"
{
    PageType = ListPart;
    SourceTable = "LT OFR Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

codeunit 68775 "LT OFR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFR Log";
        Mode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal table's are deleted. The log is a
    // SingleInstance codeunit.
    local procedure Initialize()
    var
        Row: Record "LT OFR Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        Log.SetMode(Mode::FirstRow);
        Clear(Observer);
    end;

    local procedure WarmList()
    var
        P: TestPage "LT OFR List";
    begin
        P.OpenView();
        P.Close();
        Log.Clear();
    end;

    local procedure OpenViewObserved(NewMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared)
    var
        P: TestPage "LT OFR List";
    begin
        Log.SetMode(NewMode);
        WarmList();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
    end;

    // The first open of the page in the session, with no warm open before it; the first tests of the codeunit.
    [Test]
    procedure List_OpenView_FirstRow_NoWarmOpen()
    var
        P: TestPage "LT OFR Cold List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_SecondRow_NoWarmOpen()
    var
        P: TestPage "LT OFR Cold List 2";
    begin
        Initialize();
        Log.SetMode(Mode::SecondRow);
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::FirstRow);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_SecondRow()
    begin
        Initialize();
        OpenViewObserved(Mode::SecondRow);
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_NoFind()
    begin
        Initialize();
        OpenViewObserved(Mode::NoFind);
        Observer.Expect('open', 'F:=>=Yes;R:R3;N:1=0;N:-1=-1;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_FirstRow()
    var
        P: TestPage "LT OFR List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        WarmList();
        P.OpenEdit();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_Run_FirstRow()
    var
        P: TestPage "LT OFR List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        WarmList();
        P.Trap();
        Page.Run(Page::"LT OFR List");
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OfrListModal')]
    procedure List_RunModal_FirstRow()
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        WarmList();
        Page.RunModal(Page::"LT OFR List");
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure OfrListModal(var P: TestPage "LT OFR List")
    begin
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
    end;

    [Test]
    procedure Host_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_GetFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::GetFirst);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FilteredFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::Filtered);
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRow()
    var
        Row: Record "LT OFR Row";
        P: TestPage "LT OFR Real List";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_OneRow()
    begin
        Initialize();
        OpenViewObserved(Mode::OneRow);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_OneRowFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::OneRowFirst);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_ReverseInsertFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::Reverse);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostNoRow_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmptyAfterGetRecord_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Empty AGR";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToSecond_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Move";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R2=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindMinusFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::FindMinus);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindSetFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::FindSetFirst);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindLastBackToFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::LastBack);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_GetBySystemIdFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::BySystemId);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_ReverseInsertFindEqFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::ReverseFindEq);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CopySharedBufferFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::CopyShared);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealListInit_OpenView_FirstRow_OnOpenPageKeepsRec()
    var
        Row: Record "LT OFR Row";
        P: TestPage "LT OFR Real Init List";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::NoFind);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'I:R1;O;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealListInit_OpenView_FirstRow_OnOpenPageFindsFirst()
    var
        Row: Record "LT OFR Row";
        P: TestPage "LT OFR Real Init List";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'I:R1;O;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Two Parts";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOfrCurrent(var H: TestPage "LT OFR Host No Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveOfrCurrent(Name: Text; var H: TestPage "LT OFR Host No Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryOfrCurrent(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryOfrFirst(var H: TestPage "LT OFR Host No Row"; var Found: Boolean)
    begin
        Found := H.Lines.First();
    end;

    // The part's First, its log and the row it shows after it.
    local procedure ObserveOfrFirst(Prefix: Text; var H: TestPage "LT OFR Host No Row")
    var
        Found: Boolean;
    begin
        ClearLastError();
        if TryOfrFirst(H, Found) then
            Observer.Observe(Prefix, Format(Found))
        else
            Observer.ObserveError(Prefix);
        Observer.Observe(Prefix + '_log', TakeLog());
        ObserveOfrCurrent(Prefix + '_current', H);
    end;

    local procedure TakeLog() Taken: Text
    begin
        Taken := Log.Dump();
        Log.Clear();
    end;

    [TryFunction]
    local procedure TryOfrSetFilterRange(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    [TryFunction]
    local procedure TryOfrSetFilterOne(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2');
    end;

    [TryFunction]
    local procedure TryOfrSetCurrentKey(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetCurrentKey("No.");
    end;

    [TryFunction]
    local procedure TryOfrDescending(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.Ascending(false);
    end;

    [TryFunction]
    local procedure TryOfrHostFilter(var H: TestPage "LT OFR Host No Row")
    begin
        H.Filter.SetFilter("No.", 'H');
    end;

    // Added by corpus PR 2151 (al-runner issue 10682, PR 10724): the cell HostNoRow_OpenView_PartFirstRow (host 68779 with no row,
    // part 68773, mode FirstRow), then as the first call after the second open: the part's Filter.SetFilter("No.", 'R2..R3'),
    // Filter.SetFilter("No.", 'R2'), Filter.SetCurrentKey("No."), Filter.Ascending(false), or the host's Filter.SetFilter("No.", 'H'),
    // each followed by the part's First; and the part's First alone. Each read of the part and each call runs in a TryFunction (an
    // error is observed with ObserveError). Observed: 'open', 'current', 'call' (ok or its error), 'call_log', 'after', and 'first',
    // 'first_log', 'first_current' for the First. The log is this file's SingleInstance codeunit, so the cells live in this codeunit.

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetFilterRange()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetFilterRange(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetFilterOne()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetFilterOne(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetCurrentKey()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetCurrentKey(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenDescending()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrDescending(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('after', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenHostFilter()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrHostFilter(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenFirst()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R1');
        Observer.Verify();
    end;
}
