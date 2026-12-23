// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 97050 and codeunit 68834 (log) of OpenFirstRowCopyAndMoves.al; own pages
//   68503 - 68514 and test codeunit 68515 (writer OFCO)
// local object: the pages' own OnOpenPage, OnAfterGetRecord, OnFindRecord and OnNextRecord and a part procedure the host calls
//   are under test; the log must be the SingleInstance codeunit of the sibling file
// Probe: al-runner issue 11293 (PR 11331, review round 1): the host moves of OpenFirstRowCopyAndMoves.al on a first open.
// Facts: each cell has a host and a part page of its own that nothing opened before, and opens the host once. The host's
//   OnAfterGetRecord calls a procedure of `Lines` that logs P:<No.>=<found> of Rec.Get(<No.>) (R1, R2 or R3), over rows R1, R2,
//   R3 or, in mode FourRows, R1 to R4. A cell observes 'open' (the log of that open) and 'current' (the row the part shows).
// Result: not measured yet; the expected values are those of the second open (OpenFirstRowCopyAndMoves.al).
// BC versions: 27, 28, 29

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

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFC Log";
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

    procedure MoveToThird()
    var
        Log: Codeunit "LT OFC Log";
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

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFC Log";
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

    procedure MoveToThird()
    var
        Log: Codeunit "LT OFC Log";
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
        Log: Codeunit "LT OFC Log";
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
