// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages, part pages and their triggers are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): New() on a part of a host that is read-only or does not allow inserts.
// Measured on BC 28.5:
// - Part in a FactBoxes area: New() raises nothing and no row is created.
// - Part in the content area of an editable host: New() and SetValue create the row, also with InsertAllowed = false on the host.
// - Part in the content area of a host that is not editable: New() raises DB:ClientInsertDenied.
// -   Exception: a Worksheet host opened with OpenView creates the row.
// Log entries are <part>.<trigger>=<"Item No.">/<Line>/<Cat>/<Kind> of Rec, plus /S when "Show Line" is set.
// BC versions: 27-29

codeunit 71028 "PG NR2 F Log"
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

page 71090 "PG NR2 F Bare"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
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
        LogCu: Codeunit "PG NR2 F Log";
}

page 71091 "PG NR2 F Card Plain"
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
            part(Lines; "PG NR2 F Bare")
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

page 71092 "PG NR2 F Card NoInsert"
{
    PageType = Card;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71093 "PG NR2 F Card CodeRO"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71094 "PG NR2 F Card Plain FactBox"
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71095 "PG NR2 F Card ReadOnly FactBox"
{
    PageType = Card;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71096 "PG NR2 F Card NoInsert FactBox"
{
    PageType = Card;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71097 "PG NR2 F Card CodeRO FactBox"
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71098 "PG NR2 F Doc Plain"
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
            part(Lines; "PG NR2 F Bare")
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

page 71099 "PG NR2 F Doc ReadOnly"
{
    PageType = Document;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71100 "PG NR2 F Doc NoInsert"
{
    PageType = Document;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71101 "PG NR2 F Doc CodeRO"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71102 "PG NR2 F LP Plain"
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
            part(Lines; "PG NR2 F Bare")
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

page 71103 "PG NR2 F LP ReadOnly"
{
    PageType = ListPlus;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71104 "PG NR2 F LP NoInsert"
{
    PageType = ListPlus;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71105 "PG NR2 F LP CodeRO"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71106 "PG NR2 F List Plain"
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
            part(Lines; "PG NR2 F Bare")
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

page 71107 "PG NR2 F List ReadOnly"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71108 "PG NR2 F List NoInsert"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71109 "PG NR2 F List CodeRO"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71110 "PG NR2 F List Plain Content"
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
            part(Lines; "PG NR2 F Bare")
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

page 71111 "PG NR2 F List ReadOnly Content"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71112 "PG NR2 F List NoInsert Content"
{
    PageType = List;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71113 "PG NR2 F List CodeRO Content"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71114 "PG NR2 F Wks Plain"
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
            part(Lines; "PG NR2 F Bare")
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

page 71115 "PG NR2 F Wks ReadOnly"
{
    PageType = Worksheet;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71116 "PG NR2 F Wks NoInsert"
{
    PageType = Worksheet;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71117 "PG NR2 F Wks CodeRO"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71118 "PG NR2 F Wks Plain Content"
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
            part(Lines; "PG NR2 F Bare")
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

page 71119 "PG NR2 F Wks ReadOnly Content"
{
    PageType = Worksheet;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71120 "PG NR2 F Wks NoInsert Content"
{
    PageType = Worksheet;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
            part(Lines; "PG NR2 F Bare")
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

page 71121 "PG NR2 F Wks CodeRO Content"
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
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71122 "PG NR2 F Doc Plain FactBox"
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71123 "PG NR2 F Doc ReadOnly FactBox"
{
    PageType = Document;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71124 "PG NR2 F Doc NoInsert FactBox"
{
    PageType = Document;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71125 "PG NR2 F Doc CodeRO FactBox"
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 71126 "PG NR2 F LP Plain FactBox"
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71127 "PG NR2 F LP ReadOnly FactBox"
{
    PageType = ListPlus;
    SourceTable = "PG NR2 Head";
    Editable = false;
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71128 "PG NR2 F LP NoInsert FactBox"
{
    PageType = ListPlus;
    SourceTable = "PG NR2 Head";
    InsertAllowed = false;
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

page 71129 "PG NR2 F LP CodeRO FactBox"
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
        }
        area(FactBoxes)
        {
            part(Lines; "PG NR2 F Bare")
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

codeunit 71029 "PG NR2 F Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG NR2 F Log";

    [Test]
    procedure New_Card_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain";
    begin
        Initialize('none');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain";
    begin
        Initialize('h1');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card NoInsert";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card CodeRO";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = , Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_CodeRO_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card CodeRO";
    begin
        Initialize('h1');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = , Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain FactBox";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain FactBox";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card Plain FactBox";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card ReadOnly FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card NoInsert FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Card_PartFactBox_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Card CodeRO FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain";
    begin
        Initialize('none');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain";
    begin
        Initialize('h1');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc ReadOnly";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_ReadOnly_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc ReadOnly";
    begin
        Initialize('h1');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc NoInsert";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc CodeRO";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = , Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain";
    begin
        Initialize('none');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain";
    begin
        Initialize('h1');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP ReadOnly";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP NoInsert";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP CodeRO";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = , Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List ReadOnly";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List NoInsert";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List CodeRO";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain Content";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain Content";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain Content";
    begin
        Initialize('none');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List Plain Content";
    begin
        Initialize('h1');
        Commit();
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List ReadOnly Content";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List NoInsert Content";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_List_PartContent_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F List CodeRO Content";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = , Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks ReadOnly";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks NoInsert";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks CodeRO";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain Content";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain Content";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain Content";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks Plain Content";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks ReadOnly Content";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = PG NR2 F Bare, Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks NoInsert Content";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('rowsnext', 'H1/0/C/0;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/0/C/0;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Worksheet_PartContent_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Wks CodeRO Content";
    begin
        Initialize('none');
        Commit();
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        asserterror Host.Lines.New();
        Observer.ObserveError('step1');
        Observer.Observe('step1|log', Log.Take());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('step1|text', 'New method failed because Insert is not allowed. Page = , Id = 71090.');
        Observer.Expect('step1|code', 'DB:ClientInsertDenied');
        Observer.Expect('step1|log', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain FactBox";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain FactBox";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc Plain FactBox";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc ReadOnly FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc NoInsert FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_Document_PartFactBox_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F Doc CodeRO FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_Plain_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_Plain_OpenEdit_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain FactBox";
    begin
        Initialize('h1');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_Plain_OpenView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain FactBox";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_Plain_OpenView_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP Plain FactBox";
    begin
        Initialize('h1');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.rec=H1/1/R/1;p.curr=H1/1/R/1;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', 'H1/1/R/1;');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', 'H1/1/R/1;');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'H1/1/R/1;');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_ReadOnly_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP ReadOnly FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_NoInsert_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP NoInsert FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure New_ListPlus_PartFactBox_CodeRO_OpenEdit_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 F LP CodeRO FactBox";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
        Host.Lines.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('ctl', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('editable', Format(Host.Lines.Cat.Editable()));
        Host.Lines.Cat.SetValue('C');
        Observer.Observe('set', Log.Take());
        Observer.Observe('ctlset', StrSubstNo('%1/%2/%3/%4', Host.Lines.ItemNo.Value(), Host.Lines.LineNo.Value(), Host.Lines.Cat.Value(), Host.Lines.Kind.Value()));
        Observer.Observe('rowsset', Rows());
        Host.Lines.Next();
        Observer.Observe('next', Log.Take());
        Observer.Observe('rowsnext', Rows());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('opened', 'p.open=/0//0;p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('new', 'p.new=H1/0//0;p.curr=H1/0//0;');
        Observer.Expect('ctl', 'H1/0//0');
        Observer.Expect('editable', 'No');
        Observer.Expect('set', '');
        Observer.Expect('ctlset', 'H1/0/C/0');
        Observer.Expect('rowsset', '');
        Observer.Expect('next', '');
        Observer.Expect('rowsnext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '');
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
