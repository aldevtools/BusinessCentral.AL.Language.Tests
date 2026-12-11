// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 68833, codeunit 68834 (log), pages 68835 - 68848, 68595 and 68596, page
//   extension 68847, test codeunit 68849 (writer OFC)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord, a part procedure the host calls and a
//   page extension's OnOpenPage are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 10481 (PR 10506, review round 3) and issue 10657 (PR 10671): variations of OpenFirstRowWhich.al.
// Facts: the pages are those of OpenFirstRowWhich.al with own ids. OnFindRecord logs F:<Which>=<found>, followed by @<flag> when the
//   log's flag is set, and returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns Rec.Next(Steps); OnAfterGetRecord
//   logs R:<No.>. Every cell opens and closes its page once first, then clears the log (and the flag) and opens it again with OpenView.
//   A cell observes 'open' (the log of the open) and 'current' (the row the page or its part shows after the open).
//   Non-sharing Copy: on the List over the normal table (68836; the test inserts R1, R2, R3), OnOpenPage calls Buffer.FindFirst()
//   (CopyNoShare) or Buffer.Get('R2') (CopyNoShareSecond) on a second record variable of the same table and then Rec.Copy(Buffer,
//   false), with no read on Rec; the control calls Rec.FindFirst() (FirstRow). On the List over a temporary table (68835), OnOpenPage
//   inserts R1, R2, R3 into Rec and then does the same from a temporary Buffer that holds R1, R2, R3 of its own.
//   A second part that writes shared state: a Card host over a temporary table (one row H) with the part `Lines` (68837, OnOpenPage
//   inserts R1, R2, R3 and calls Rec.FindFirst()) and a second unlinked temporary part `LinesB` after it, whose OnOpenPage inserts
//   B1: plain (68844, host 68845), also writing the log's SingleInstance flag 'B' in its own OnOpenPage (68846, host 68848 "Flag"),
//   or plain with a page extension (68847) whose OnOpenPage writes the flag (68843, host 68842 "Ext"). 'flag' is the flag after the open.
//   More later parts (al-runner PR 10506, review round 4): the host with `Lines` and two (68595) or three (68596) plain second
//   parts after it, each a control of page 68844.
//   A host that moves the part: Card hosts with one row H whose OnAfterGetRecord calls a procedure of `Lines` that logs
//   P:<No.>=<found> of Rec.Get(<No.>): R1 (68839), R2 (68840), R3 (68841); with the part's rows R1, R2, R3 or, in mode FourRows,
//   R1, R2, R3, R4 (Rec.FindFirst() after the inserts in both). Controls: the plain host (68838) with three and four rows.
// Result (27.5, 28.5, 29.0 alike): the first OnFindRecord of every open gets '=>'. Rec.Copy(Buffer, false) with Buffer on R1 reads as
//   Rec.FindFirst() does, on the List over the normal table and on the temporary List (F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;
//   R:R1;N:-1=0;, R1 shown); with Buffer on R2 the reads start at R2 (F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;, R2
//   shown). A second part whose base OnOpenPage or page extension's OnOpenPage writes the flag runs before the first part's first
//   OnFindRecord (F:=>=Yes@B), and the first part reads as with the plain second part. The host's Get onto R2 or R3 runs before the
//   part's first read, one OnAfterGetRecord of the part with R1 follows (P:R2=Yes;R:R1; and P:R3=Yes;R:R1;), then the reads start
//   with '=>' at R1 as on the plain host, over three and four rows; a Get onto R1 runs no OnAfterGetRecord of its own
//   (P:R1=Yes;F:=>=Yes;...). The part shows R1 in every host cell. With two or three plain later parts the first part reads as
//   with one (F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;, R1 shown).
// BC versions: 27, 28, 29

table 68833 "LT OFC Row"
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

codeunit 68834 "LT OFC Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Flag: Text;
        Mode: Option FirstRow,CopyNoShare,CopyNoShareSecond,FourRows;

    procedure SetMode(NewMode: Option FirstRow,CopyNoShare,CopyNoShareSecond,FourRows)
    begin
        Mode := NewMode;
    end;

    procedure Clear()
    begin
        Entries := '';
        Flag := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure SetFlag(NewFlag: Text)
    begin
        Flag := NewFlag;
    end;

    procedure GetFlag(): Text
    begin
        exit(Flag);
    end;

    // The temporary List and the part: their own rows, then the record is positioned by the mode.
    procedure Fill(var Row: Record "LT OFC Row")
    var
        Buffer: Record "LT OFC Row" temporary;
    begin
        InsertRows(Row);
        case Mode of
            Mode::FourRows:
                begin
                    Insert(Row, 'R4', 'delta');
                    Row.FindFirst();
                end;
            Mode::CopyNoShare, Mode::CopyNoShareSecond:
                begin
                    InsertRows(Buffer);
                    PositionBuffer(Buffer);
                    Row.Copy(Buffer, false);
                end;
            else
                Row.FindFirst();
        end;
    end;

    // The List over the normal table: the test inserted the rows.
    procedure Position(var Row: Record "LT OFC Row")
    var
        Buffer: Record "LT OFC Row";
    begin
        case Mode of
            Mode::CopyNoShare, Mode::CopyNoShareSecond:
                begin
                    PositionBuffer(Buffer);
                    Row.Copy(Buffer, false);
                end;
            else
                Row.FindFirst();
        end;
    end;

    local procedure PositionBuffer(var Buffer: Record "LT OFC Row")
    begin
        if Mode = Mode::CopyNoShareSecond then
            Buffer.Get('R2')
        else
            Buffer.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT OFC Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT OFC Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT OFC Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        if Flag = '' then
            Add('F:' + Which + '=' + Format(Found))
        else
            Add('F:' + Which + '=' + Format(Found) + '@' + Flag);
    end;

    procedure Next(var Row: Record "LT OFC Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

page 68835 "LT OFC List"
{
    PageType = List;
    SourceTable = "LT OFC Row";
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
        Log: Codeunit "LT OFC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The List over the normal table: the test inserts the rows; OnOpenPage positions Rec.
page 68836 "LT OFC Real List"
{
    PageType = List;
    SourceTable = "LT OFC Row";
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
        Log: Codeunit "LT OFC Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

page 68837 "LT OFC Part"
{
    PageType = ListPart;
    SourceTable = "LT OFC Row";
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
        Log: Codeunit "LT OFC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToFirst()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.Add('P:R1=' + Format(Rec.Get('R1')));
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure MoveToThird()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.Add('P:R3=' + Format(Rec.Get('R3')));
    end;
}

// The plain host: one row H and the part.
page 68838 "LT OFC Host"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The host whose OnAfterGetRecord moves the part's Rec to R1.
page 68839 "LT OFC Host Move First"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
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
        CurrPage.Lines.Page.MoveToFirst();
    end;
}

// The host whose OnAfterGetRecord moves the part's Rec to R2.
page 68840 "LT OFC Host Move Second"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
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

// The host whose OnAfterGetRecord moves the part's Rec to R3.
page 68841 "LT OFC Host Move Third"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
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
        CurrPage.Lines.Page.MoveToThird();
    end;
}

// The host with a second part whose page extension writes the flag.
page 68842 "LT OFC Host Two Parts Ext"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
            part(LinesB; "LT OFC Part B Ext Base") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The second part that page extension 68847 extends: unlinked, temporary, one row of its own.
page 68843 "LT OFC Part B Ext Base"
{
    PageType = ListPart;
    SourceTable = "LT OFC Row";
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

// The plain second part: unlinked, temporary, one row of its own, no log.
page 68844 "LT OFC Part B"
{
    PageType = ListPart;
    SourceTable = "LT OFC Row";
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

// The host with the plain second part.
page 68845 "LT OFC Host Two Parts"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
            part(LinesB; "LT OFC Part B") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The second part whose own OnOpenPage also writes the log's flag.
page 68846 "LT OFC Part B Flag"
{
    PageType = ListPart;
    SourceTable = "LT OFC Row";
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
    var
        Log: Codeunit "LT OFC Log";
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
        Log.SetFlag('B');
    end;
}

// Writes the log's flag in the second part's OnOpenPage.
pageextension 68847 "LT OFC Part B Ext" extends "LT OFC Part B Ext Base"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFC Log";
    begin
        Log.SetFlag('B');
    end;
}

// The host with the second part that writes the flag.
page 68848 "LT OFC Host Two Parts Flag"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
            part(LinesB; "LT OFC Part B Flag") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The host with `Lines` and two plain later parts.
page 68595 "LT OFC Host Three Parts"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
            part(LinesB; "LT OFC Part B") { ApplicationArea = All; }
            part(LinesC; "LT OFC Part B") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The host with `Lines` and three plain later parts.
page 68596 "LT OFC Host Four Parts"
{
    PageType = Card;
    SourceTable = "LT OFC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFC Part") { ApplicationArea = All; }
            part(LinesB; "LT OFC Part B") { ApplicationArea = All; }
            part(LinesC; "LT OFC Part B") { ApplicationArea = All; }
            part(LinesD; "LT OFC Part B") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 68849 "LT OFC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFC Log";
        Mode: Option FirstRow,CopyNoShare,CopyNoShareSecond,FourRows;

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal table's are deleted.
    local procedure Initialize()
    var
        Row: Record "LT OFC Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        Log.SetMode(Mode::FirstRow);
        Clear(Observer);
    end;

    // A: a non-sharing Copy on the List over the normal table and on the temporary List.
    [Test]
    procedure RealList_OpenView_CopyNoShareFirstRow()
    var
        H: TestPage "LT OFC Real List";
        Row: Record "LT OFC Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::CopyNoShare);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_CopyNoShareSecondRow()
    var
        H: TestPage "LT OFC Real List";
        Row: Record "LT OFC Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::CopyNoShareSecond);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRow()
    var
        H: TestPage "LT OFC Real List";
        Row: Record "LT OFC Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CopyNoShareFirstRow()
    var
        H: TestPage "LT OFC List";
    begin
        Initialize();
        Log.SetMode(Mode::CopyNoShare);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CopyNoShareSecondRow()
    var
        H: TestPage "LT OFC List";
    begin
        Initialize();
        Log.SetMode(Mode::CopyNoShareSecond);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRow()
    var
        H: TestPage "LT OFC List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // A: a second part that writes shared state before the first part reads.
    [Test]
    procedure HostTwoParts_OpenView_PlainSecondPart()
    var
        H: TestPage "LT OFC Host Two Parts";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_SecondPartWritesFlag()
    var
        H: TestPage "LT OFC Host Two Parts Flag";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@B;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure HostTwoParts_OpenView_SecondPartExtensionWritesFlag()
    var
        H: TestPage "LT OFC Host Two Parts Ext";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('flag', Log.GetFlag());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes@B;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('flag', 'B');
        Observer.Verify();
    end;

    // A: more later parts, each the plain second part.
    [Test]
    procedure HostThreeParts_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFC Host Three Parts";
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
    procedure HostFourParts_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFC Host Four Parts";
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

    // B: the host's OnAfterGetRecord moves the part's Rec with Get, three and four rows; the plain host as control.
    [Test]
    procedure Host_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFC Host";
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
    procedure Host_OpenView_PartFirstRow_FourRows()
    var
        H: TestPage "LT OFC Host";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToFirst_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFC Host Move First";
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
        Observer.Expect('open', 'P:R1=Yes;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToSecond_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFC Host Move Second";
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
    procedure HostMovesPartToThird_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFC Host Move Third";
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
        Observer.Expect('open', 'P:R3=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToFirst_OpenView_PartFirstRow_FourRows()
    var
        H: TestPage "LT OFC Host Move First";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R1=Yes;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToSecond_OpenView_PartFirstRow_FourRows()
    var
        H: TestPage "LT OFC Host Move Second";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R2=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToThird_OpenView_PartFirstRow_FourRows()
    var
        H: TestPage "LT OFC Host Move Third";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R3=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;
}
