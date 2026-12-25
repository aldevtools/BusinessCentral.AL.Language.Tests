// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages, part pages and their triggers are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): what a part without a row runs when GoToRecord or GoToKey passes rows of a List host.
// Measured on BC 28.5:
// - A forward move (H1 to H3) runs every part at H2 and at H3, one part after the other in page order; at each of these
// -   rows a host OnAfterGetCurrRecord runs first. The move back from H3 to H1 runs them at H1 only.
// - GoToRecord or GoToKey to the current row runs nothing, and Rec keeps what OnNewRecord set.
// Log entries are <part>.<trigger>=<"Item No.">/<Line>/<Cat>/<Kind> of Rec, plus /S when "Show Line" is set.
// BC versions: 27-29

codeunit 71017 "PG NR2 D Log"
{
    SingleInstance = true;

    var
        Buf: Text;

    procedure Reset()
    begin
        Buf := '';
    end;

    // Item No./Line/Cat/Kind of Rec, /S when "Show Line" is set.
    procedure Add(Tag: Text; var Row: Record "PG NR2 Row")
    begin
        AddText(Tag, StrSubstNo('%1/%2/%3/%4', Row."Item No.", Row.Line, Row.Cat, Row.Kind) + Flag(Row));
    end;

    procedure AddText(Tag: Text; Value: Text)
    begin
        // Each entry once, in the order of first appearance since the last Take: how often a trigger reruns is not asserted.
        if StrPos(';' + Buf, ';' + Tag + '=' + Value + ';') = 0 then
            Buf += Tag + '=' + Value + ';';
    end;

    local procedure Flag(var Row: Record "PG NR2 Row"): Text
    begin
        if Row."Show Line" then
            exit('/S');
        exit('');
    end;

    procedure Take() Result: Text
    begin
        Result := Buf;
        Buf := '';
    end;
}

page 71040 "PG NR2 D P1"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ItemNo; Rec."Item No.") { }
                field(LineNo; Rec.Line) { }
                field(Cat; Rec.Cat) { }
                field(Kind; Rec.Kind) { }
                field(ShowLine; Rec."Show Line") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LogCu.Add('p1.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p1.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p1.new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p1.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p1.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p1.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71041 "PG NR2 D P2"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ItemNo; Rec."Item No.") { }
                field(LineNo; Rec.Line) { }
                field(Cat; Rec.Cat) { }
                field(Kind; Rec.Kind) { }
                field(ShowLine; Rec."Show Line") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LogCu.Add('p2.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p2.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p2.new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p2.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p2.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p2.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71042 "PG NR2 D P1 I"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = true;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ItemNo; Rec."Item No.") { }
                field(LineNo; Rec.Line) { }
                field(Cat; Rec.Cat) { }
                field(Kind; Rec.Kind) { }
                field(ShowLine; Rec."Show Line") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LogCu.Add('p1.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p1.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p1.new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p1.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p1.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p1.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71043 "PG NR2 D Plain 1"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D P1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 71044 "PG NR2 D Plain 2"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D P1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
            part(Lines2; "PG NR2 D P2")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                    CurrPage.Lines2.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 71045 "PG NR2 D Plain I"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D P1 I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 71046 "PG NR2 D Curr 1"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D P1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.AddText('host.curr', Rec."No.");
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71047 "PG NR2 D Curr 2"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D P1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
            part(Lines2; "PG NR2 D P2")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                    CurrPage.Lines2.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.AddText('host.curr', Rec."No.");
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71048 "PG NR2 D Curr I"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D P1 I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.AddText('host.curr', Rec."No.");
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71049 "PG NR2 D Set N"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ItemNo; Rec."Item No.") { }
                field(LineNo; Rec.Line) { }
                field(Cat; Rec.Cat) { }
                field(Kind; Rec.Kind) { }
                field(ShowLine; Rec."Show Line") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LogCu.Add('p1.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p1.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p1.new', Rec);
        Rec.Cat := 'NEW';
        Rec.Kind := 7;
        Rec.Line := 99;
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p1.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p1.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p1.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71050 "PG NR2 D Set I"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = true;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ItemNo; Rec."Item No.") { }
                field(LineNo; Rec.Line) { }
                field(Cat; Rec.Cat) { }
                field(Kind; Rec.Kind) { }
                field(ShowLine; Rec."Show Line") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LogCu.Add('p1.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p1.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p1.new', Rec);
        Rec.Cat := 'NEW';
        Rec.Kind := 7;
        Rec.Line := 99;
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p1.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p1.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p1.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 D Log";
}

page 71051 "PG NR2 D Same N"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D Set N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 71052 "PG NR2 D Same I"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(No; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 D Set I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 71053 "PG NR2 D Same Card"
{
    PageType = Card;
    SourceTable = "PG NR2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { }
            }
            part(Lines; "PG NR2 D Set N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostRead)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.ReadRec();
                end;
            }
            action(HostNoop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

codeunit 71018 "PG NR2 D Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG NR2 D Log";

    [Test]
    procedure GoToRecordToH3_NoLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_NoLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_NoLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('move2', 'p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_NoLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;');
        Observer.Expect('read1', 'p1.read=H2/0//0;p1.new=H2/0//0;p1.curr=H2/0//0;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_NoLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_NoLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_NoLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('move2', 'p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_NoLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;');
        Observer.Expect('read1', 'p1.read=H2/0//0;p1.new=H2/0//0;p1.curr=H2/0//0;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_NoLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_NoLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_NoLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('move2', 'p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p2.read=H1/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_NoLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;');
        Observer.Expect('read1', 'p1.read=H2/0//0;p2.read=H2/0//0;p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_NoLines_Plain_InsertYes_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain I";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.new=H2/0//0;p1.curr=H2/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_MidLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_MidLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('move2', 'p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_MidLines_Plain_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;');
        Observer.Expect('read1', 'p1.read=H2/1/R/1;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_MidLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
    begin
        Initialize('mid');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_MidLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('move2', 'p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_MidLines_Plain_OnePart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;');
        Observer.Expect('read1', 'p1.read=H2/1/R/1;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_MidLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_MidLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('move2', 'p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p2.read=H1/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_MidLines_Plain_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;');
        Observer.Expect('read1', 'p1.read=H2/1/R/1;p2.read=H2/1/R/1;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Plain_InsertYes_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Plain I";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_NoLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_NoLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_NoLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('move2', 'host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_NoLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;');
        Observer.Expect('read1', 'p1.read=H2/0//0;host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_NoLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_NoLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_NoLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('move2', 'host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p2.read=H1/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_NoLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;');
        Observer.Expect('read1', 'p1.read=H2/0//0;p2.read=H2/0//0;host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;p2.new=H2/0//0;p2.curr=H2/0//0;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_NoLines_Curr_InsertYes_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr I";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.new=H2/0//0;p1.curr=H2/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_MidLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_MidLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('move2', 'host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_MidLines_Curr_OnePart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 1";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;');
        Observer.Expect('read1', 'p1.read=H2/1/R/1;host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyToH3_MidLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.GoToKey('H3');
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordH3ThenH1_MidLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('move2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;p2.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;p2.new=H3/0//0;p2.curr=H3/0//0;');
        Observer.Expect('move2', 'host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('read2', 'p1.read=H1/0//0;p2.read=H1/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('at', 'H1');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH2_MidLines_Curr_TwoParts_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr 2";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H2');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;p2.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;p2.new=H1/0//0;p2.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;');
        Observer.Expect('read1', 'p1.read=H2/1/R/1;p2.read=H2/1/R/1;host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;p2.rec=H2/1/R/1;p2.rec=H2/2/R/2;p2.curr=H2/1/R/1;');
        Observer.Expect('at', 'H2');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordToH3_MidLines_Curr_InsertYes_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Curr I";
        Head: Record "PG NR2 Head";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Head.Get('H3');
        Host.GoToRecord(Head);
        Observer.Observe('move1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Observer.Observe('at', Host.No.Value());
        Observer.Expect('opened', 'p1.open=/0//0;host.curr=H1;p1.new=H1/0//0;p1.curr=H1/0//0;');
        Observer.Expect('move1', 'host.curr=H2;p1.rec=H2/1/R/1;p1.rec=H2/2/R/2;p1.curr=H2/1/R/1;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('read1', 'p1.read=H3/0//0;host.curr=H3;p1.new=H3/0//0;p1.curr=H3/0//0;');
        Observer.Expect('at', 'H3');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordSameRow_SameN_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same N";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeySameRow_SameN_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordSameRow_SameN_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same N";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeySameRow_SameN_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordSameRow_SameI_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same I";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeySameRow_SameI_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordSameRow_SameCard_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same Card";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeySameRow_SameCard_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same Card";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordSameRow_SameCard_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same Card";
        Head: Record "PG NR2 Head";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Head.Get('H1');
        Host.GoToRecord(Head);
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeySameRow_SameCard_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 D Same Card";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('before', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('same', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('after', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Expect('opened', 'p1.open=/0//0;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('before', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('same', '');
        Observer.Expect('after', 'p1.read=H1/99/NEW/7;p1.new=H1/0//0;p1.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Verify();
    end;

    local procedure Initialize(Data: Text)
    var
        Head: Record "PG NR2 Head";
        Row: Record "PG NR2 Row";
        No: Code[20];
        i: Integer;
    begin
        Head.DeleteAll();
        Row.DeleteAll();
        for i := 1 to 3 do begin
            No := 'H' + Format(i);
            Head.Init();
            Head."No." := No;
            Head.Alt := 'ALT';
            Head.Num := 8;
            Head.Insert();
        end;
        case Data of
            'mid':
                begin
                    InsertRow('H2', 1, 'R', 1);
                    InsertRow('H2', 2, 'R', 2);
                end;
            'h1':
                InsertRow('H1', 1, 'R', 1);
        end;
        Log.Reset();
    end;

    local procedure InsertRow(ItemNo: Code[20]; LineNo: Integer; Cat: Code[10]; Kind: Integer)
    var
        Row: Record "PG NR2 Row";
    begin
        Row.Init();
        Row."Item No." := ItemNo;
        Row.Line := LineNo;
        Row.Cat := Cat;
        Row.Kind := Kind;
        Row.Insert();
    end;

    local procedure Rows(): Text
    var
        Row: Record "PG NR2 Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += StrSubstNo('%1/%2/%3/%4;', Row."Item No.", Row.Line, Row.Cat, Row.Kind);
            until Row.Next() = 0;
        exit(Result);
    end;
}
