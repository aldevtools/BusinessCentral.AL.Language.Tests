// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages, part pages and their triggers are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): what Rec of a part without a row holds after its OnNewRecord set fields.
// Measured on BC 28.5:
// - A part without a row runs OnNewRecord on a blank Rec plus the link key, and what OnNewRecord sets stays on Rec:
// -   non-key fields, an unlinked key field and the linked key field.
// - After any host action, also an empty one, OnNewRecord and OnAfterGetCurrRecord run again. Closing inserts nothing.
// - The TestPage controls of the part read blank, except OpenEdit with InsertAllowed = true on Card, Document and ListPlus.
// Log entries are <part>.<trigger>=<"Item No.">/<Line>/<Cat>/<Kind> of Rec, plus /S when "Show Line" is set.
// BC versions: 27-29

codeunit 71004 "PG NR2 A Log"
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

page 71000 "PG NR2 A S N"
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
                    LogCu.Add('p.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p.new', Rec);
        Rec.Cat := 'NEW';
        Rec.Kind := 7;
        Rec.Line := 99;
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 A Log";
}

page 71001 "PG NR2 A Card S N"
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
            part(Lines; "PG NR2 A S N")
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

page 71002 "PG NR2 A S I"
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
                    LogCu.Add('p.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p.new', Rec);
        Rec.Cat := 'NEW';
        Rec.Kind := 7;
        Rec.Line := 99;
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 A Log";
}

page 71003 "PG NR2 A Card S I"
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
            part(Lines; "PG NR2 A S I")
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

page 71004 "PG NR2 A Doc S N"
{
    PageType = Document;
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
            part(Lines; "PG NR2 A S N")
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

page 71005 "PG NR2 A Doc S I"
{
    PageType = Document;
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
            part(Lines; "PG NR2 A S I")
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

page 71006 "PG NR2 A LP S N"
{
    PageType = ListPlus;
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
            part(Lines; "PG NR2 A S N")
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

page 71007 "PG NR2 A LP S I"
{
    PageType = ListPlus;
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
            part(Lines; "PG NR2 A S I")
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

page 71008 "PG NR2 A List S N"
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
            part(Lines; "PG NR2 A S N")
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

page 71010 "PG NR2 A Wks S N"
{
    PageType = Worksheet;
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
            part(Lines; "PG NR2 A S N")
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

page 71059 "PG NR2 A Wks S I"
{
    PageType = Worksheet;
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
            part(Lines; "PG NR2 A S I")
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

page 71012 "PG NR2 A SA N"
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
                    LogCu.Add('p.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p.new', Rec);
        Rec.Cat := 'NEW';
        Rec.Kind := 7;
        Rec.Line := 99;
        Rec."Item No." := 'SET';
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 A Log";
}

page 71013 "PG NR2 A Card SA N"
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
            part(Lines; "PG NR2 A SA N")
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

page 71014 "PG NR2 A SA I"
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
                    LogCu.Add('p.act', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        LogCu.Add('p.open', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        LogCu.Add('p.new', Rec);
        Rec.Cat := 'NEW';
        Rec.Kind := 7;
        Rec.Line := 99;
        Rec."Item No." := 'SET';
    end;

    trigger OnAfterGetRecord()
    begin
        LogCu.Add('p.rec', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LogCu.Add('p.curr', Rec);
    end;

    procedure ReadRec()
    begin
        LogCu.Add('p.read', Rec);
    end;

    var
        LogCu: Codeunit "PG NR2 A Log";
}

page 71015 "PG NR2 A Card SA I"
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
            part(Lines; "PG NR2 A SA I")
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

page 71016 "PG NR2 A List SA N"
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
            part(Lines; "PG NR2 A SA N")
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

codeunit 71005 "PG NR2 A Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG NR2 A Log";

    [Test]
    procedure SetNonKeyAndLine_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card S N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card S N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card S I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', 'H1/99/NEW/7');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card S I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Document_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Doc S N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Document_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Doc S N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Document_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Doc S I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', 'H1/99/NEW/7');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_ListPlus_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A LP S N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_ListPlus_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A LP S N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_ListPlus_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A LP S I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', 'H1/99/NEW/7');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A List S N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A List S N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Worksheet_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Wks S N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Worksheet_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Wks S N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetNonKeyAndLine_Worksheet_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Wks S I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=H2/99/NEW/7;p.new=H2/0//0;p.curr=H2/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetLinkedKeyToo_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card SA N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read1', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read2', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('partact', 'p.act=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read3', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=SET/99/NEW/7;p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read4', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetLinkedKeyToo_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card SA N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read1', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read2', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('partact', 'p.act=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read3', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=SET/99/NEW/7;p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read4', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetLinkedKeyToo_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card SA I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read1', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read2', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('partact', 'p.act=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read3', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('ctl', 'SET/99/NEW/7');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=SET/99/NEW/7;p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read4', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetMoveOverRows_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card S N";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('readH2', 'p.read=H2/1/R/1;p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H2/1/R/1;H2/2/R/2;');
        Observer.Verify();
    end;

    [Test]
    procedure SetMoveOverRows_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A Card S N";
    begin
        Initialize('mid');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('readH2', 'p.read=H2/1/R/1;p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H2/1/R/1;H2/2/R/2;');
        Observer.Verify();
    end;

    [Test]
    procedure SetLinkedKeyToo_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A List SA N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read1', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read2', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('partact', 'p.act=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read3', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=SET/99/NEW/7;p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read4', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetLinkedKeyToo_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A List SA N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read1', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read2', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('partact', 'p.act=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read3', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('readH2', 'p.read=SET/99/NEW/7;p.new=H2/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('read4', 'p.read=SET/99/NEW/7;p.new=H1/0//0;p.curr=SET/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetMoveOverRows_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A List S N";
    begin
        Initialize('mid');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('readH2', 'p.read=H2/1/R/1;p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H2/1/R/1;H2/2/R/2;');
        Observer.Verify();
    end;

    [Test]
    procedure SetMoveOverRows_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 A List S N";
    begin
        Initialize('mid');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.HostNoop.Invoke();
        Observer.Observe('noop', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read3', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Host.GoToKey('H2');
        Observer.Observe('toH2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('readH2', Log.Take());
        Host.GoToKey('H1');
        Observer.Observe('toH1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read4', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read1', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('noop', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read2', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('partact', 'p.act=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read3', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('ctl', '///');
        Observer.Expect('toH2', 'p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('readH2', 'p.read=H2/1/R/1;p.rec=H2/1/R/1;p.rec=H2/2/R/2;p.curr=H2/1/R/1;');
        Observer.Expect('toH1', 'p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('read4', 'p.read=H1/99/NEW/7;p.new=H1/0//0;p.curr=H1/99/NEW/7;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H2/1/R/1;H2/2/R/2;');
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
