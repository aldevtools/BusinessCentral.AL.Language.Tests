// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (PG NRP *)
// local object: the part, its SubPageLink and SourceTableView forms and the triggers that read Rec are under test; the SingleInstance log is owned by
//   test codeunit 56117 only.
// Probe (al-runner issue 10025): as NoRowPartListTemp.al, for a CardPart (a temporary one with no row, and one over the stored table with data state A = no
//   row, B = rows of host H2 only) instead of a ListPart. The part control is read through TestPage field ItemCtl.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (identical on all three); every literal asserted below is what they produced.
// Facts (the Card or List host stands on row H1 unless 'goto'; Rec of the part is read in the part's own triggers, by a host action through
//   CurrPage.Part.Page, and the part control by TestPage field read; the part shows no row unless a data state says so):
//   - a link term on a PRIMARY KEY field of the part table with ONE value (field(), const(), filter() of one value) puts that value on Rec of the part
//     ("Item No." = H1); `Line = field(Num)` puts Line = 10. The value is on Rec when OnNewRecord and OnAfterGetCurrRecord run and in a host action, in
//     OpenView and OpenEdit, for a ListPart and a CardPart, temporary or stored, with or without InsertAllowed, with any UpdatePropagation.
//   - NO non-key field is ever set from a link or a view: "Show Line" stays false for `"Show Line" = const(true)`, Cat stays blank for `Cat = const('X')`
//     or `Cat = field(Alt)`, Kind stays 0 for a view on Kind = 5.
//   - a link with only non-key terms, or a range on the key field (filter('H1|H2')), puts nothing on Rec (Item No. blank).
//   - a SourceTableView on the key field with one value (`"Item No." = const('H1')`) puts H1 on Rec even when the link has no key term; a SourceTableView
//     with a range on the key field (`filter('H1|H2')`) leaves Item No. blank even when the link has a single value.
//   - a SourceTableView or SubPageView on a non-key field does not change which fields get a value. A SubPageView on "Show Line" shows Rec."Show Line" =
//     true in the part's OnOpenPage only; OnNewRecord and later reads see false.
//   - Rec.GetFilters of the part is blank in every cell. A row of another host, or a row the link or the view hides, is not shown and does not change what
//     Rec holds; a row of this host that the link and the view allow is shown (AGR) and Rec is that row.
//   - TestPage field read of the part control: blank on a part without the new-row line; on a ListPart with InsertAllowed = true opened with OpenEdit the
//     new-row line shows the link value (H1). GoToKey of the host to H2 moves the value to H2.
// BC versions: 27-29


codeunit 56118 "PG NRP Card Part Log"
{
    SingleInstance = true;

    var
        Buf: Text;

    procedure Add(Entry: Text)
    begin
        if Buf <> '' then
            Buf += ';';
        Buf += Entry;
    end;

    // The entries in the order of their first appearance (a part may run a trigger more often than once; how often is not asserted).
    procedure Take() Result: Text
    var
        Seen: List of [Text];
        Entry: Text;
    begin
        foreach Entry in Buf.Split(';') do
            if (Entry <> '') and not Seen.Contains(Entry) then begin
                Seen.Add(Entry);
                if Result <> '' then
                    Result += ';';
                Result += Entry;
            end;
        Buf := '';
    end;
}

page 56119 "PG NRP P g3CT V0"
{
    PageType = CardPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(ItemCtl; Rec."Item No.") { ApplicationArea = All; }
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(ShowCtl; Rec."Show Line") { ApplicationArea = All; }
                field(CatCtl; Rec.Cat) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('NEW=' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit(Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line") + '/' + Rec.Cat + '/' + Format(Rec.Kind));
    end;

    procedure SnapWithFilters(): Text
    begin
        exit(Snap() + ' filters=' + Rec.GetFilters());
    end;
}

page 56120 "PG NRP H CT L1 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V0")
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
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56121 "PG NRP H CT L2 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V0")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56122 "PG NRP H CT L3 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V0")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56123 "PG NRP H CT L4 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V0")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56124 "PG NRP H CT L7 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V0")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56125 "PG NRP H CT L11 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V0")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56126 "PG NRP P g3CT V1"
{
    PageType = CardPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(ItemCtl; Rec."Item No.") { ApplicationArea = All; }
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(ShowCtl; Rec."Show Line") { ApplicationArea = All; }
                field(CatCtl; Rec.Cat) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('NEW=' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit(Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line") + '/' + Rec.Cat + '/' + Format(Rec.Kind));
    end;

    procedure SnapWithFilters(): Text
    begin
        exit(Snap() + ' filters=' + Rec.GetFilters());
    end;
}

page 56127 "PG NRP H CT L1 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V1")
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
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56128 "PG NRP H CT L2 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56129 "PG NRP H CT L3 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56130 "PG NRP H CT L4 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56131 "PG NRP H CT L7 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V1")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56132 "PG NRP H CT L11 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V1")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56133 "PG NRP P g3CT V3"
{
    PageType = CardPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
    SourceTableView = where(Cat = const('X'));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(ItemCtl; Rec."Item No.") { ApplicationArea = All; }
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(ShowCtl; Rec."Show Line") { ApplicationArea = All; }
                field(CatCtl; Rec.Cat) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('NEW=' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit(Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line") + '/' + Rec.Cat + '/' + Format(Rec.Kind));
    end;

    procedure SnapWithFilters(): Text
    begin
        exit(Snap() + ' filters=' + Rec.GetFilters());
    end;
}

page 56134 "PG NRP H CT L1 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V3")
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
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56135 "PG NRP H CT L2 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V3")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56136 "PG NRP H CT L3 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V3")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56137 "PG NRP H CT L4 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V3")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56138 "PG NRP H CT L7 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V3")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56139 "PG NRP H CT L11 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CT V3")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56140 "PG NRP P g3CR V0"
{
    PageType = CardPart;
    SourceTable = "PG NRP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(ItemCtl; Rec."Item No.") { ApplicationArea = All; }
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(ShowCtl; Rec."Show Line") { ApplicationArea = All; }
                field(CatCtl; Rec.Cat) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('NEW=' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit(Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line") + '/' + Rec.Cat + '/' + Format(Rec.Kind));
    end;

    procedure SnapWithFilters(): Text
    begin
        exit(Snap() + ' filters=' + Rec.GetFilters());
    end;
}

page 56141 "PG NRP H CR L1 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V0")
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
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56142 "PG NRP H CR L2 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V0")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56143 "PG NRP H CR L3 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V0")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56144 "PG NRP H CR L4 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V0")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56145 "PG NRP H CR L7 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V0")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56146 "PG NRP H CR L11 V0"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V0")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56147 "PG NRP P g3CR V1"
{
    PageType = CardPart;
    SourceTable = "PG NRP Row";
    SourceTableView = where("Show Line" = const(true));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(ItemCtl; Rec."Item No.") { ApplicationArea = All; }
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(ShowCtl; Rec."Show Line") { ApplicationArea = All; }
                field(CatCtl; Rec.Cat) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('NEW=' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit(Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line") + '/' + Rec.Cat + '/' + Format(Rec.Kind));
    end;

    procedure SnapWithFilters(): Text
    begin
        exit(Snap() + ' filters=' + Rec.GetFilters());
    end;
}

page 56148 "PG NRP H CR L1 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V1")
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
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56149 "PG NRP H CR L2 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56150 "PG NRP H CR L3 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56151 "PG NRP H CR L4 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V1")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56152 "PG NRP H CR L7 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V1")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56153 "PG NRP H CR L11 V1"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V1")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56154 "PG NRP P g3CR V3"
{
    PageType = CardPart;
    SourceTable = "PG NRP Row";
    SourceTableView = where(Cat = const('X'));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(ItemCtl; Rec."Item No.") { ApplicationArea = All; }
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(ShowCtl; Rec."Show Line") { ApplicationArea = All; }
                field(CatCtl; Rec.Cat) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Card Part Log";
    begin
        Log.Add('NEW=' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit(Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line") + '/' + Rec.Cat + '/' + Format(Rec.Kind));
    end;

    procedure SnapWithFilters(): Text
    begin
        exit(Snap() + ' filters=' + Rec.GetFilters());
    end;
}

page 56155 "PG NRP H CR L1 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V3")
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
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56156 "PG NRP H CR L2 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V3")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56157 "PG NRP H CR L3 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V3")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56158 "PG NRP H CR L4 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V3")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56159 "PG NRP H CR L7 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V3")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56160 "PG NRP H CR L11 V3"
{
    PageType = Card;
    SourceTable = "PG NRP Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(P; "PG NRP P g3CR V3")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG NRP Card Part Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

codeunit 56117 "PG NRP Card Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(Which: Text)
    var
        Host: Record "PG NRP Host";
        Row: Record "PG NRP Row";
    begin
        Row.DeleteAll();
        Host.DeleteAll();
        Host."No." := 'H1';
        Host.Alt := 'A1';
        Host.Num := 10;
        Host.Insert();
        Host."No." := 'H2';
        Host.Alt := 'A2';
        Host.Num := 20;
        Host.Insert();
        case Which of
            'B':
                begin
                    Row."Item No." := 'H2';
                    Row.Line := 10;
                    Row."Show Line" := true;
                    Row.Cat := 'X';
                    Row.Kind := 5;
                    Row.Insert();
                    Row.Line := 20;
                    Row."Show Line" := false;
                    Row.Cat := 'N';
                    Row.Kind := 0;
                    Row.Insert();
                end;
            'C':
                begin
                    Row."Item No." := 'H1';
                    Row.Line := 10;
                    Row."Show Line" := false;
                    Row.Cat := 'N';
                    Row.Kind := 0;
                    Row.Insert();
                end;
        end;
    end;

    [TryFunction]
    local procedure Try56120(var Host: TestPage "PG NRP H CT L1 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56121(var Host: TestPage "PG NRP H CT L2 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56122(var Host: TestPage "PG NRP H CT L3 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56123(var Host: TestPage "PG NRP H CT L4 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56124(var Host: TestPage "PG NRP H CT L7 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56125(var Host: TestPage "PG NRP H CT L11 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56127(var Host: TestPage "PG NRP H CT L1 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56128(var Host: TestPage "PG NRP H CT L2 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56129(var Host: TestPage "PG NRP H CT L3 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56130(var Host: TestPage "PG NRP H CT L4 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56131(var Host: TestPage "PG NRP H CT L7 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56132(var Host: TestPage "PG NRP H CT L11 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56134(var Host: TestPage "PG NRP H CT L1 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56135(var Host: TestPage "PG NRP H CT L2 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56136(var Host: TestPage "PG NRP H CT L3 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56137(var Host: TestPage "PG NRP H CT L4 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56138(var Host: TestPage "PG NRP H CT L7 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56139(var Host: TestPage "PG NRP H CT L11 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56141(var Host: TestPage "PG NRP H CR L1 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56142(var Host: TestPage "PG NRP H CR L2 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56143(var Host: TestPage "PG NRP H CR L3 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56144(var Host: TestPage "PG NRP H CR L4 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56145(var Host: TestPage "PG NRP H CR L7 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56146(var Host: TestPage "PG NRP H CR L11 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56148(var Host: TestPage "PG NRP H CR L1 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56149(var Host: TestPage "PG NRP H CR L2 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56150(var Host: TestPage "PG NRP H CR L3 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56151(var Host: TestPage "PG NRP H CR L4 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56152(var Host: TestPage "PG NRP H CR L7 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56153(var Host: TestPage "PG NRP H CR L11 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56155(var Host: TestPage "PG NRP H CR L1 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56156(var Host: TestPage "PG NRP H CR L2 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56157(var Host: TestPage "PG NRP H CR L3 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56158(var Host: TestPage "PG NRP H CR L4 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56159(var Host: TestPage "PG NRP H CR L7 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56160(var Host: TestPage "PG NRP H CR L11 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [Test]
    procedure Rec_CT_L1_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L1 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56120(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56120(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L2_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L2 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56121(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56121(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L3_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L3 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56122(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56122(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L4_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L4 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56123(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56123(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L7_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L7 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56124(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56124(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L11_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L11 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56125(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56125(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L1_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L1 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56127(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56127(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L2_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L2 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56128(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56128(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L3_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L3 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56129(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56129(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L4_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L4 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56130(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56130(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L7_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L7 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56131(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56131(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L11_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L11 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56132(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56132(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L1_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L1 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56134(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56134(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L2_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L2 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56135(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56135(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L3_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L3 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56136(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56136(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L4_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L4 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56137(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56137(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L7_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L7 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56138(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56138(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CT_L11_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CT L11 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56139(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56139(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L1_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L1 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56141(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56141(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L1_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L1 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56141(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56141(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L2_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L2 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56142(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56142(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L2_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L2 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56142(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56142(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L3_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L3 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56143(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56143(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L3_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L3 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56143(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56143(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L4_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L4 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56144(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56144(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L4_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L4 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56144(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56144(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L7_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L7 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56145(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56145(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L7_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L7 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56145(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56145(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view part field', 'H2');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit part field', 'H2');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L11_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L11 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56146(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56146(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L11_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L11 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56146(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56146(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view part field', 'H2');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit part field', 'H2');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L1_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L1 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56148(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56148(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L1_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L1 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56148(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56148(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L2_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L2 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56149(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56149(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L2_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L2 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56149(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56149(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L3_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L3 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56150(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56150(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L3_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L3 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56150(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56150(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L4_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L4 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56151(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56151(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L4_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L4 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56151(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56151(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L7_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L7 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56152(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56152(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L7_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L7 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56152(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56152(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view part field', 'H2');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit part field', 'H2');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L11_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L11 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56153(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56153(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L11_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L11 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56153(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56153(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view part field', 'H2');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit part field', 'H2');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L1_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L1 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56155(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56155(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L1_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L1 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56155(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56155(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L2_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L2 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56156(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56156(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L2_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L2 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56156(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56156(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L3_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L3 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56157(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56157(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L3_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L3 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56157(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56157(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L4_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L4 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56158(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56158(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L4_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L4 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56158(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56158(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L7_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L7 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56159(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56159(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L7_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L7 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56159(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56159(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view part field', 'H2');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit part field', 'H2');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L11_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L11 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56160(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56160(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_CR_L11_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Card Part Log";
        Host: TestPage "PG NRP H CR L11 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56160(Host, ItemValue) then
            Observer.Observe('view part field', ItemValue)
        else
            Observer.Observe('view part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('edit open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('edit host action', Log.Take());
        if Try56160(Host, ItemValue) then
            Observer.Observe('edit part field', ItemValue)
        else
            Observer.Observe('edit part field', 'error: ' + GetLastErrorText());
        Log.Take();
        Host.Close();
        Host.OpenView();
        Log.Take();
        Host.GoToKey('H2');
        Observer.Observe('goto H2', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('goto H2 host action', Log.Take());
        Host.Close();
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('view part field', 'H2');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Expect('edit part field', 'H2');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;
}
