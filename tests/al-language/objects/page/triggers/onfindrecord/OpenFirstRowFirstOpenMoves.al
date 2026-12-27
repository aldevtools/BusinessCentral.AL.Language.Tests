// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 97050 "LT FB Row" (LTFBLog.Codeunit.al); own log codeunit 68516 (its 68834, code unchanged), pages
//   68503 - 68514 and test codeunit 68515 (writer OFCO)
// local object: the pages' own OnOpenPage, OnAfterGetRecord, OnFindRecord and OnNextRecord and a part procedure the host calls
//   are under test; the log is a SingleInstance codeunit, which only one test codeunit may use
// Probe: al-runner issue 11293 (PR 11331, review round 1): the host moves of OpenFirstRowCopyAndMoves.al on a first open.
// Facts: each cell has a host and a part page of its own that nothing opened before, and opens the host once. The host's
//   OnAfterGetRecord calls a procedure of `Lines` that logs P:<No.>=<found> of Rec.Get(<No.>) (R1, R2 or R3), over rows R1, R2,
//   R3 or, in mode FourRows, R1 to R4. A cell observes 'open' (the log of that open) and 'current' (the row the part shows).
// Result (27.5, 28.5, 29.0 alike): a first open reads as the second open does (OpenFirstRowCopyAndMoves.al): the first OnFindRecord
//   gets '=>'; a Get onto R2 or R3 is followed by one OnAfterGetRecord of the part with R1, a Get onto R1 by none; the part shows R1.
// BC versions: 27, 28, 29

codeunit 68516 "LT OFCO Log"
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
    procedure Fill(var Row: Record "LT FB Row")
    var
        Buffer: Record "LT FB Row" temporary;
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
    procedure Position(var Row: Record "LT FB Row")
    var
        Buffer: Record "LT FB Row";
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

    local procedure PositionBuffer(var Buffer: Record "LT FB Row")
    begin
        if Mode = Mode::CopyNoShareSecond then
            Buffer.Get('R2')
        else
            Buffer.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT FB Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT FB Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT FB Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        if Flag = '' then
            Add('F:' + Which + '=' + Format(Found))
        else
            Add('F:' + Which + '=' + Format(Found) + '@' + Flag);
    end;

    procedure Next(var Row: Record "LT FB Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

page 68503 "LT OFCO Part First Three"
{
    PageType = ListPart;
    SourceTable = "LT FB Row";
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
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToFirst()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('P:R1=' + Format(Rec.Get('R1')));
    end;
}

page 68504 "LT OFCO Host First Three"
{
    PageType = Card;
    SourceTable = "LT FB Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFCO Part First Three") { ApplicationArea = All; }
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

page 68505 "LT OFCO Part Second Three"
{
    PageType = ListPart;
    SourceTable = "LT FB Row";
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
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;
}

page 68506 "LT OFCO Host Second Three"
{
    PageType = Card;
    SourceTable = "LT FB Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFCO Part Second Three") { ApplicationArea = All; }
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

page 68507 "LT OFCO Part Third Three"
{
    PageType = ListPart;
    SourceTable = "LT FB Row";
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
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToThird()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('P:R3=' + Format(Rec.Get('R3')));
    end;
}

page 68508 "LT OFCO Host Third Three"
{
    PageType = Card;
    SourceTable = "LT FB Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFCO Part Third Three") { ApplicationArea = All; }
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

page 68509 "LT OFCO Part First Four"
{
    PageType = ListPart;
    SourceTable = "LT FB Row";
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
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToFirst()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('P:R1=' + Format(Rec.Get('R1')));
    end;
}

page 68510 "LT OFCO Host First Four"
{
    PageType = Card;
    SourceTable = "LT FB Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFCO Part First Four") { ApplicationArea = All; }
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

page 68511 "LT OFCO Part Second Four"
{
    PageType = ListPart;
    SourceTable = "LT FB Row";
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
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;
}

page 68512 "LT OFCO Host Second Four"
{
    PageType = Card;
    SourceTable = "LT FB Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFCO Part Second Four") { ApplicationArea = All; }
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

page 68513 "LT OFCO Part Third Four"
{
    PageType = ListPart;
    SourceTable = "LT FB Row";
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
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFCO Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToThird()
    var
        Log: Codeunit "LT OFCO Log";
    begin
        Log.Add('P:R3=' + Format(Rec.Get('R3')));
    end;
}

page 68514 "LT OFCO Host Third Four"
{
    PageType = Card;
    SourceTable = "LT FB Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFCO Part Third Four") { ApplicationArea = All; }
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

codeunit 68515 "LT OFCO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFCO Log";
        Mode: Option FirstRow,CopyNoShare,CopyNoShareSecond,FourRows;

    local procedure Initialize()
    var
        Row: Record "LT FB Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        Log.SetMode(Mode::FirstRow);
        Clear(Observer);
    end;

    [Test]
    procedure FirstOpen_HostMovesPartToFirst()
    var
        H: TestPage "LT OFCO Host First Three";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R1=Yes;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_HostMovesPartToSecond()
    var
        H: TestPage "LT OFCO Host Second Three";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R2=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_HostMovesPartToThird()
    var
        H: TestPage "LT OFCO Host Third Three";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R3=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_HostMovesPartToFirst_FourRows()
    var
        H: TestPage "LT OFCO Host First Four";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R1=Yes;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_HostMovesPartToSecond_FourRows()
    var
        H: TestPage "LT OFCO Host Second Four";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R2=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_HostMovesPartToThird_FourRows()
    var
        H: TestPage "LT OFCO Host Third Four";
    begin
        Initialize();
        Log.SetMode(Mode::FourRows);
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R3=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=1;R:R4;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;
}
