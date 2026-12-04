// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (PG NRP *)
// local object: the part, its SubPageLink and SourceTableView forms and the triggers that read Rec are under test; the SingleInstance log is owned by
//   test codeunit 56094 only.
// Probe (al-runner issue 10025): as NoRowPartListTemp.al, but the ListPart's source table is the stored table (not temporary), with three data states:
//   A = no row at all, B = rows of host H2 only (H2 has a row with Show Line = true, Cat = X, Kind = 5 and one with false), C = one row of host H1 that
//   the link or the view hides (Show Line = false, Cat = N, Kind = 0). The host is on row H1.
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


codeunit 56095 "PG NRP List Table Log"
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

page 56096 "PG NRP P g2LR V0 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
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
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Table Log";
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

page 56097 "PG NRP H LR L1 V0"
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
            part(P; "PG NRP P g2LR V0 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56098 "PG NRP H LR L2 V0"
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
            part(P; "PG NRP P g2LR V0 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56099 "PG NRP H LR L3 V0"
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
            part(P; "PG NRP P g2LR V0 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56100 "PG NRP H LR L4 V0"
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
            part(P; "PG NRP P g2LR V0 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56101 "PG NRP H LR L7 V0"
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
            part(P; "PG NRP P g2LR V0 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56102 "PG NRP H LR L11 V0"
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
            part(P; "PG NRP P g2LR V0 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56103 "PG NRP P g2LR V1 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableView = where("Show Line" = const(true));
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
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Table Log";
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

page 56104 "PG NRP H LR L1 V1"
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
            part(P; "PG NRP P g2LR V1 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56105 "PG NRP H LR L2 V1"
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
            part(P; "PG NRP P g2LR V1 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56106 "PG NRP H LR L3 V1"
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
            part(P; "PG NRP P g2LR V1 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56107 "PG NRP H LR L4 V1"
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
            part(P; "PG NRP P g2LR V1 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56108 "PG NRP H LR L7 V1"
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
            part(P; "PG NRP P g2LR V1 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56109 "PG NRP H LR L11 V1"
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
            part(P; "PG NRP P g2LR V1 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56110 "PG NRP P g2LR V3 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableView = where(Cat = const('X'));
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
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Table Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Table Log";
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

page 56111 "PG NRP H LR L1 V3"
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
            part(P; "PG NRP P g2LR V3 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56112 "PG NRP H LR L2 V3"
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
            part(P; "PG NRP P g2LR V3 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56113 "PG NRP H LR L3 V3"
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
            part(P; "PG NRP P g2LR V3 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56114 "PG NRP H LR L4 V3"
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
            part(P; "PG NRP P g2LR V3 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56115 "PG NRP H LR L7 V3"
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
            part(P; "PG NRP P g2LR V3 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56116 "PG NRP H LR L11 V3"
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
            part(P; "PG NRP P g2LR V3 N")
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
                    Log: Codeunit "PG NRP List Table Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

codeunit 56094 "PG NRP List Table Tests"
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
    local procedure Try56097(var Host: TestPage "PG NRP H LR L1 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56098(var Host: TestPage "PG NRP H LR L2 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56099(var Host: TestPage "PG NRP H LR L3 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56100(var Host: TestPage "PG NRP H LR L4 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56101(var Host: TestPage "PG NRP H LR L7 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56102(var Host: TestPage "PG NRP H LR L11 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56104(var Host: TestPage "PG NRP H LR L1 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56105(var Host: TestPage "PG NRP H LR L2 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56106(var Host: TestPage "PG NRP H LR L3 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56107(var Host: TestPage "PG NRP H LR L4 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56108(var Host: TestPage "PG NRP H LR L7 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56109(var Host: TestPage "PG NRP H LR L11 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56111(var Host: TestPage "PG NRP H LR L1 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56112(var Host: TestPage "PG NRP H LR L2 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56113(var Host: TestPage "PG NRP H LR L3 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56114(var Host: TestPage "PG NRP H LR L4 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56115(var Host: TestPage "PG NRP H LR L7 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56116(var Host: TestPage "PG NRP H LR L11 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [Test]
    procedure Rec_LR_L1_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56097(Host, ItemValue) then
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
        if Try56097(Host, ItemValue) then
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
    procedure Rec_LR_L1_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56097(Host, ItemValue) then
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
        if Try56097(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'AGR=H2/10/Yes/X/5;AGR=H2/20/No/N/0;AGCR=H2/10/Yes/X/5');
        Observer.Expect('goto H2 host action', 'host=H2/10/Yes/X/5 filters=;AGR=H2/10/Yes/X/5;AGR=H2/20/No/N/0;AGCR=H2/10/Yes/X/5');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LR_L1_V0_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V0";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56097(Host, ItemValue) then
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
        if Try56097(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('view host action', 'host=H1/10/No/N/0 filters=;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('view part field', 'H1');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('edit host action', 'host=H1/10/No/N/0 filters=;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('edit part field', 'H1');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LR_L2_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56098(Host, ItemValue) then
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
        if Try56098(Host, ItemValue) then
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
    procedure Rec_LR_L2_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56098(Host, ItemValue) then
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
        if Try56098(Host, ItemValue) then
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
    procedure Rec_LR_L2_V0_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V0";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56098(Host, ItemValue) then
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
        if Try56098(Host, ItemValue) then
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
    procedure Rec_LR_L3_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56099(Host, ItemValue) then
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
        if Try56099(Host, ItemValue) then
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
    procedure Rec_LR_L3_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56099(Host, ItemValue) then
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
        if Try56099(Host, ItemValue) then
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
    procedure Rec_LR_L3_V0_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V0";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56099(Host, ItemValue) then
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
        if Try56099(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('view host action', 'host=H1/10/No/N/0 filters=;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('view part field', 'H1');
        Observer.Expect('edit open', 'OOP=/0/No//0;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('edit host action', 'host=H1/10/No/N/0 filters=;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Expect('edit part field', 'H1');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/10/No/N/0 filters=;AGR=H1/10/No/N/0;AGCR=H1/10/No/N/0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LR_L4_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56100(Host, ItemValue) then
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
        if Try56100(Host, ItemValue) then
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
    procedure Rec_LR_L4_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56100(Host, ItemValue) then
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
        if Try56100(Host, ItemValue) then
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
    procedure Rec_LR_L4_V0_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V0";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56100(Host, ItemValue) then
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
        if Try56100(Host, ItemValue) then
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
    procedure Rec_LR_L7_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56101(Host, ItemValue) then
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
        if Try56101(Host, ItemValue) then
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
    procedure Rec_LR_L7_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56101(Host, ItemValue) then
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
        if Try56101(Host, ItemValue) then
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
    procedure Rec_LR_L7_V0_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V0";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56101(Host, ItemValue) then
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
        if Try56101(Host, ItemValue) then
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
    procedure Rec_LR_L11_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56102(Host, ItemValue) then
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
        if Try56102(Host, ItemValue) then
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
    procedure Rec_LR_L11_V0_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V0";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56102(Host, ItemValue) then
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
        if Try56102(Host, ItemValue) then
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
    procedure Rec_LR_L11_V0_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V0";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56102(Host, ItemValue) then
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
        if Try56102(Host, ItemValue) then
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
    procedure Rec_LR_L1_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56104(Host, ItemValue) then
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
        if Try56104(Host, ItemValue) then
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
    procedure Rec_LR_L1_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56104(Host, ItemValue) then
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
        if Try56104(Host, ItemValue) then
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
    procedure Rec_LR_L1_V1_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V1";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56104(Host, ItemValue) then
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
        if Try56104(Host, ItemValue) then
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
    procedure Rec_LR_L2_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56105(Host, ItemValue) then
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
        if Try56105(Host, ItemValue) then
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
    procedure Rec_LR_L2_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56105(Host, ItemValue) then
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
        if Try56105(Host, ItemValue) then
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
    procedure Rec_LR_L2_V1_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V1";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56105(Host, ItemValue) then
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
        if Try56105(Host, ItemValue) then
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
    procedure Rec_LR_L3_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56106(Host, ItemValue) then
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
        if Try56106(Host, ItemValue) then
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
    procedure Rec_LR_L3_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56106(Host, ItemValue) then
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
        if Try56106(Host, ItemValue) then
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
    procedure Rec_LR_L3_V1_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V1";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56106(Host, ItemValue) then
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
        if Try56106(Host, ItemValue) then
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
    procedure Rec_LR_L4_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56107(Host, ItemValue) then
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
        if Try56107(Host, ItemValue) then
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
    procedure Rec_LR_L4_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56107(Host, ItemValue) then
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
        if Try56107(Host, ItemValue) then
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
    procedure Rec_LR_L4_V1_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V1";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56107(Host, ItemValue) then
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
        if Try56107(Host, ItemValue) then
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
    procedure Rec_LR_L7_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56108(Host, ItemValue) then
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
        if Try56108(Host, ItemValue) then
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
    procedure Rec_LR_L7_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56108(Host, ItemValue) then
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
        if Try56108(Host, ItemValue) then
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
    procedure Rec_LR_L7_V1_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V1";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56108(Host, ItemValue) then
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
        if Try56108(Host, ItemValue) then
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
    procedure Rec_LR_L11_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56109(Host, ItemValue) then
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
        if Try56109(Host, ItemValue) then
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
    procedure Rec_LR_L11_V1_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V1";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56109(Host, ItemValue) then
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
        if Try56109(Host, ItemValue) then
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
    procedure Rec_LR_L11_V1_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V1";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56109(Host, ItemValue) then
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
        if Try56109(Host, ItemValue) then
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
    procedure Rec_LR_L1_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56111(Host, ItemValue) then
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
        if Try56111(Host, ItemValue) then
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
    procedure Rec_LR_L1_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56111(Host, ItemValue) then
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
        if Try56111(Host, ItemValue) then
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
    procedure Rec_LR_L1_V3_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L1 V3";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56111(Host, ItemValue) then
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
        if Try56111(Host, ItemValue) then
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
    procedure Rec_LR_L2_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56112(Host, ItemValue) then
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
        if Try56112(Host, ItemValue) then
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
    procedure Rec_LR_L2_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56112(Host, ItemValue) then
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
        if Try56112(Host, ItemValue) then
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
    procedure Rec_LR_L2_V3_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L2 V3";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56112(Host, ItemValue) then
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
        if Try56112(Host, ItemValue) then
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
    procedure Rec_LR_L3_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56113(Host, ItemValue) then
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
        if Try56113(Host, ItemValue) then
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
    procedure Rec_LR_L3_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56113(Host, ItemValue) then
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
        if Try56113(Host, ItemValue) then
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
    procedure Rec_LR_L3_V3_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L3 V3";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56113(Host, ItemValue) then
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
        if Try56113(Host, ItemValue) then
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
    procedure Rec_LR_L4_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56114(Host, ItemValue) then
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
        if Try56114(Host, ItemValue) then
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
    procedure Rec_LR_L4_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56114(Host, ItemValue) then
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
        if Try56114(Host, ItemValue) then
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
    procedure Rec_LR_L4_V3_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L4 V3";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56114(Host, ItemValue) then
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
        if Try56114(Host, ItemValue) then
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
    procedure Rec_LR_L7_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56115(Host, ItemValue) then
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
        if Try56115(Host, ItemValue) then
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
    procedure Rec_LR_L7_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56115(Host, ItemValue) then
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
        if Try56115(Host, ItemValue) then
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
    procedure Rec_LR_L7_V3_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L7 V3";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56115(Host, ItemValue) then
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
        if Try56115(Host, ItemValue) then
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
    procedure Rec_LR_L11_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56116(Host, ItemValue) then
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
        if Try56116(Host, ItemValue) then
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
    procedure Rec_LR_L11_V3_B()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V3";
        ItemValue: Text;
    begin
        Seed('B');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56116(Host, ItemValue) then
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
        if Try56116(Host, ItemValue) then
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
    procedure Rec_LR_L11_V3_C()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Table Log";
        Host: TestPage "PG NRP H LR L11 V3";
        ItemValue: Text;
    begin
        Seed('C');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56116(Host, ItemValue) then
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
        if Try56116(Host, ItemValue) then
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
}
