// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages, part pages and their triggers are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): what PopulateAllFields puts on Rec of a part without a row.
// Log entries are <part>.<trigger>=<"Item No.">/<Line>/<Cat>/<Kind> of Rec, plus /S when "Show Line" is set.
// BC versions: 27-29

codeunit 71019 "PG NR2 E Log"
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

page 71054 "PG NR2 E P N"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    PopulateAllFields = true;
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
        LogCu: Codeunit "PG NR2 E Log";
}

page 71055 "PG NR2 E P I"
{
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    InsertAllowed = true;
    DeleteAllowed = false;
    PopulateAllFields = true;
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
        LogCu: Codeunit "PG NR2 E Log";
}

page 71056 "PG NR2 E Card L1 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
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

page 71057 "PG NR2 E Card L1 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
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

page 71058 "PG NR2 E List L1 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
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

page 71059 "PG NR2 E List L1 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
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

page 71060 "PG NR2 E Card L2 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = const(5), Kind = field(Num);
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

page 71061 "PG NR2 E Card L2 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = const(5), Kind = field(Num);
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

page 71062 "PG NR2 E List L2 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = const(5), Kind = field(Num);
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

page 71063 "PG NR2 E List L2 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = const(5), Kind = field(Num);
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

page 71064 "PG NR2 E Card L3 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt), Kind = const(6);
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

page 71065 "PG NR2 E Card L3 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt), Kind = const(6);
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

page 71066 "PG NR2 E List L3 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt), Kind = const(6);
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

page 71067 "PG NR2 E List L3 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt), Kind = const(6);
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

page 71068 "PG NR2 E Card L4 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = filter('3|4'), Cat = filter('A|B');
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

page 71069 "PG NR2 E Card L4 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = filter('3|4'), Cat = filter('A|B');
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

page 71070 "PG NR2 E List L4 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = filter('3|4'), Cat = filter('A|B');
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

page 71071 "PG NR2 E List L4 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = filter('3|4'), Cat = filter('A|B');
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

page 71072 "PG NR2 E Card V1 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Cat = const('VX'), Kind = const(8));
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

page 71073 "PG NR2 E Card V1 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Cat = const('VX'), Kind = const(8));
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

page 71074 "PG NR2 E List V1 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Cat = const('VX'), Kind = const(8));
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

page 71075 "PG NR2 E List V1 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Cat = const('VX'), Kind = const(8));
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

page 71076 "PG NR2 E Card V2 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Line = const(3), "Show Line" = const(true));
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

page 71077 "PG NR2 E Card V2 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Line = const(3), "Show Line" = const(true));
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

page 71078 "PG NR2 E List V2 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Line = const(3), "Show Line" = const(true));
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

page 71079 "PG NR2 E List V2 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where(Line = const(3), "Show Line" = const(true));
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

page 71080 "PG NR2 E Card V3 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageView = where("Item No." = const('H1'), Cat = const('VX'));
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

page 71081 "PG NR2 E Card V3 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageView = where("Item No." = const('H1'), Cat = const('VX'));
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

page 71082 "PG NR2 E List V3 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageView = where("Item No." = const('H1'), Cat = const('VX'));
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

page 71083 "PG NR2 E List V3 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageView = where("Item No." = const('H1'), Cat = const('VX'));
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

page 71084 "PG NR2 E Card V4 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
                SubPageView = where(Cat = const('VX'));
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

page 71085 "PG NR2 E Card V4 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
                SubPageView = where(Cat = const('VX'));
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

page 71088 "PG NR2 E List V4 N"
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
            part(Lines; "PG NR2 E P N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
                SubPageView = where(Cat = const('VX'));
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

page 71089 "PG NR2 E List V4 I"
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
            part(Lines; "PG NR2 E P I")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('LX');
                SubPageView = where(Cat = const('VX'));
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

codeunit 71027 "PG NR2 E Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG NR2 E Log";

    [Test]
    procedure LinkNonKeyConst_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L1 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L1 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L1 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L1 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L1 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L1 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L1 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkNonKeyConst_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L1 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L2 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L2 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L2 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L2 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L2 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L2 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L2 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkKeyAndNonKey_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L2 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L3 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L3 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L3 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L3 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L3 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L3 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L3 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkOnlyNonKey_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L3 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L4 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L4 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L4 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card L4 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L4 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L4 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L4 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure LinkRanges_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List L4 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V1 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V1 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V1 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V1 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V1 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V1 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V1 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewNonKey_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V1 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V2 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V2 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V2 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V2 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V2 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V2 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V2 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewKeyAndNonKey_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V2 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V3 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V3 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V3 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V3 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V3 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V3 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V3 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewOnlyNoLink_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V3 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_Card_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V4 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_Card_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V4 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_Card_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V4 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_Card_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E Card V4 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_List_OpenEdit_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V4 N";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_List_OpenView_InsertNo()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V4 N";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_List_OpenEdit_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V4 I";
    begin
        Initialize('none');
        Host.OpenEdit();
        Observer.Observe('opened', Log.Take());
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
    procedure ViewAgainstLink_List_OpenView_InsertYes()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG NR2 E List V4 I";
    begin
        Initialize('none');
        Host.OpenView();
        Observer.Observe('opened', Log.Take());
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
