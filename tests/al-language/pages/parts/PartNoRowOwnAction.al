// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages, part pages and their triggers are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): which triggers run when an action of a part without a row is invoked.
// Log entries are <part>.<trigger>=<"Item No.">/<Line>/<Cat>/<Kind> of Rec, plus /S when "Show Line" is set.
// BC versions: 27-29

codeunit 71006 "PG NR2 B Log"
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

page 71018 "PG NR2 B P N"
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
        LogCu: Codeunit "PG NR2 B Log";
}

page 71019 "PG NR2 B Card N"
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
            part(Lines; "PG NR2 B P N")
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

page 71020 "PG NR2 B P I"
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
        LogCu: Codeunit "PG NR2 B Log";
}

page 71021 "PG NR2 B Card I"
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
            part(Lines; "PG NR2 B P I")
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

page 71022 "PG NR2 B Doc N"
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
            part(Lines; "PG NR2 B P N")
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

page 71023 "PG NR2 B Doc I"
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
            part(Lines; "PG NR2 B P I")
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

page 71024 "PG NR2 B LP N"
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
            part(Lines; "PG NR2 B P N")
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

page 71025 "PG NR2 B LP I"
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
            part(Lines; "PG NR2 B P I")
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

page 71026 "PG NR2 B List N"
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
            part(Lines; "PG NR2 B P N")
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

page 71027 "PG NR2 B List I"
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
            part(Lines; "PG NR2 B P I")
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

page 71028 "PG NR2 B Wks N"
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
            part(Lines; "PG NR2 B P N")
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

page 71029 "PG NR2 B Wks I"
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
            part(Lines; "PG NR2 B P I")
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

page 71030 "PG NR2 B CardPart"
{
    PageType = CardPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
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
        LogCu: Codeunit "PG NR2 B Log";
}

page 71031 "PG NR2 B Card CP"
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
            part(Lines; "PG NR2 B CardPart")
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

codeunit 71007 "PG NR2 B Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG NR2 B Log";

    [Test]
    procedure OwnAction_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Document_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Doc N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Document_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Doc N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Document_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Doc I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Document_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Doc I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_ListPlus_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B LP N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_ListPlus_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B LP N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_ListPlus_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B LP I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_ListPlus_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B LP I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B List N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B List N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B List I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B List I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Worksheet_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Wks N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Worksheet_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Wks N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Worksheet_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Wks I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Worksheet_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Wks I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_CardCardPart_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card CP";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_CardCardPart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card CP";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_Card_OpenEdit_PartHasRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B Card N";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure OwnAction_List_OpenEdit_PartHasRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 B List N";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act1', Log.Take());
        Host.Lines.PartRead.Invoke();
        Observer.Observe('act2', Log.Take());
        Host.HostRead.Invoke();
        Observer.Observe('read', Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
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
