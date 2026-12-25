// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages, part pages and their triggers are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): what Rec of a part holds under a test filter that leaves no row.
// Log entries are <part>.<trigger>=<"Item No.">/<Line>/<Cat>/<Kind> of Rec, plus /S when "Show Line" is set.
// BC versions: 27-29

codeunit 71008 "PG NR2 C Log"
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

page 71032 "PG NR2 C P N"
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
                    LogCu.AddText('p.filters', Rec.GetFilters());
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
        LogCu: Codeunit "PG NR2 C Log";
}

page 71033 "PG NR2 C Card N"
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
            part(Lines; "PG NR2 C P N")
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

page 71034 "PG NR2 C P I"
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
                    LogCu.AddText('p.filters', Rec.GetFilters());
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
        LogCu: Codeunit "PG NR2 C Log";
}

page 71035 "PG NR2 C Card I"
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
            part(Lines; "PG NR2 C P I")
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

page 71036 "PG NR2 C Card U"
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
            part(Lines; "PG NR2 C P N")
            {
                ApplicationArea = All;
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

page 71037 "PG NR2 C List N"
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
            part(Lines; "PG NR2 C P N")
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

page 71038 "PG NR2 C List I"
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
            part(Lines; "PG NR2 C P I")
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

page 71039 "PG NR2 C List U"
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
            part(Lines; "PG NR2 C P N")
            {
                ApplicationArea = All;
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

codeunit 71009 "PG NR2 C Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG NR2 C Log";

    [Test]
    procedure KeyLinkedOther_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_Card_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_Card_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_Card_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_Card_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_Card_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C Card U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedSame_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'H1');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineRange_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5..9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLineOr_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5|6');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyKindRange_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '3..8');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeyAndNonKey_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_List_OpenView_RowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List N";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoNonKeys_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Kind, '4');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLinkedOther_List_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure KeyLine_List_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure NonKeyCat_List_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter(Cat, 'X');
        Observer.Observe('set1', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
    end;

    [Test]
    procedure TwoKeys_List_OpenEdit_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 C List U";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.Filter.SetFilter("Item No.", 'Z9');
        Observer.Observe('set1', Log.Take());
        Host.Lines.Filter.SetFilter(Line, '5');
        Observer.Observe('set2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('partact', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read2', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Finish();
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
