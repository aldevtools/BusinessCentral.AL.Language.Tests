// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (PG NRP *)
// local object: the part, its SubPageLink and SourceTableView forms and the triggers that read Rec are under test; the SingleInstance log is owned by
//   test codeunit 56002 only.
// Probe (al-runner issue 10025): what Rec holds in a ListPart that shows NO row (a temporary part table, never filled; InsertAllowed = false), read by
//   the part's own triggers (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord, OnNewRecord), by a host action through CurrPage.Part.Page (the part's Rec
//   with its filters) and by a TestPage field read of the part, in OpenView and OpenEdit of a Card host on row H1. Cells: 12 SubPageLink forms (key field,
//   key const / filter, non-key const / field / filter, second key field) against 7 view forms (none, SourceTableView on a Boolean, Text, Integer, on a key
//   field with a range / one value, SubPageView on the part control).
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


codeunit 56003 "PG NRP List Temp Log"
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

page 56004 "PG NRP P g1LT V0 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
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
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Temp Log";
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

page 56005 "PG NRP H LT L1 V0"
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
            part(P; "PG NRP P g1LT V0 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56006 "PG NRP H LT L2 V0"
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
            part(P; "PG NRP P g1LT V0 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56007 "PG NRP H LT L3 V0"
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
            part(P; "PG NRP P g1LT V0 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56008 "PG NRP H LT L4 V0"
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
            part(P; "PG NRP P g1LT V0 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56009 "PG NRP H LT L5 V0"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56010 "PG NRP H LT L6 V0"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56011 "PG NRP H LT L7 V0"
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
            part(P; "PG NRP P g1LT V0 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56012 "PG NRP H LT L8 V0"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56013 "PG NRP H LT L9 V0"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56014 "PG NRP H LT L10 V0"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56015 "PG NRP H LT L11 V0"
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
            part(P; "PG NRP P g1LT V0 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56016 "PG NRP H LT L12 V0"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56017 "PG NRP P g1LT V1 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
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
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Temp Log";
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

page 56018 "PG NRP H LT L1 V1"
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
            part(P; "PG NRP P g1LT V1 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56019 "PG NRP H LT L2 V1"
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
            part(P; "PG NRP P g1LT V1 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56020 "PG NRP H LT L3 V1"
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
            part(P; "PG NRP P g1LT V1 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56021 "PG NRP H LT L4 V1"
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
            part(P; "PG NRP P g1LT V1 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56022 "PG NRP H LT L5 V1"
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
            part(P; "PG NRP P g1LT V1 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56023 "PG NRP H LT L6 V1"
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
            part(P; "PG NRP P g1LT V1 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56024 "PG NRP H LT L7 V1"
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
            part(P; "PG NRP P g1LT V1 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56025 "PG NRP H LT L8 V1"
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
            part(P; "PG NRP P g1LT V1 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56026 "PG NRP H LT L9 V1"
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
            part(P; "PG NRP P g1LT V1 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56027 "PG NRP H LT L10 V1"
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
            part(P; "PG NRP P g1LT V1 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56028 "PG NRP H LT L11 V1"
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
            part(P; "PG NRP P g1LT V1 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56029 "PG NRP H LT L12 V1"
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
            part(P; "PG NRP P g1LT V1 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56030 "PG NRP H LT L1 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56031 "PG NRP H LT L2 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56032 "PG NRP H LT L3 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = const('H1');
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56033 "PG NRP H LT L4 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = field(Alt);
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56034 "PG NRP H LT L5 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56035 "PG NRP H LT L6 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56036 "PG NRP H LT L7 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Show Line" = const(true);
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56037 "PG NRP H LT L8 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56038 "PG NRP H LT L9 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56039 "PG NRP H LT L10 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56040 "PG NRP H LT L11 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = const('X');
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56041 "PG NRP H LT L12 V2"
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
            part(P; "PG NRP P g1LT V0 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
                SubPageView = where("Show Line" = const(true));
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56042 "PG NRP P g1LT V3 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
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
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Temp Log";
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

page 56043 "PG NRP H LT L1 V3"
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
            part(P; "PG NRP P g1LT V3 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56044 "PG NRP H LT L2 V3"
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
            part(P; "PG NRP P g1LT V3 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56045 "PG NRP H LT L3 V3"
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
            part(P; "PG NRP P g1LT V3 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56046 "PG NRP H LT L4 V3"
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
            part(P; "PG NRP P g1LT V3 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56047 "PG NRP H LT L5 V3"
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
            part(P; "PG NRP P g1LT V3 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56048 "PG NRP H LT L6 V3"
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
            part(P; "PG NRP P g1LT V3 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56049 "PG NRP H LT L7 V3"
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
            part(P; "PG NRP P g1LT V3 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56050 "PG NRP H LT L8 V3"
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
            part(P; "PG NRP P g1LT V3 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56051 "PG NRP H LT L9 V3"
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
            part(P; "PG NRP P g1LT V3 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56052 "PG NRP H LT L10 V3"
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
            part(P; "PG NRP P g1LT V3 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56053 "PG NRP H LT L11 V3"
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
            part(P; "PG NRP P g1LT V3 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56054 "PG NRP H LT L12 V3"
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
            part(P; "PG NRP P g1LT V3 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56055 "PG NRP P g1LT V4 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
    SourceTableView = where("Item No." = filter('H1|H2'));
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
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Temp Log";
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

page 56056 "PG NRP H LT L1 V4"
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
            part(P; "PG NRP P g1LT V4 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56057 "PG NRP H LT L2 V4"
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
            part(P; "PG NRP P g1LT V4 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56058 "PG NRP H LT L3 V4"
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
            part(P; "PG NRP P g1LT V4 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56059 "PG NRP H LT L4 V4"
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
            part(P; "PG NRP P g1LT V4 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56060 "PG NRP H LT L5 V4"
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
            part(P; "PG NRP P g1LT V4 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56061 "PG NRP H LT L6 V4"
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
            part(P; "PG NRP P g1LT V4 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56062 "PG NRP H LT L7 V4"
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
            part(P; "PG NRP P g1LT V4 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56063 "PG NRP H LT L8 V4"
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
            part(P; "PG NRP P g1LT V4 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56064 "PG NRP H LT L9 V4"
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
            part(P; "PG NRP P g1LT V4 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56065 "PG NRP H LT L10 V4"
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
            part(P; "PG NRP P g1LT V4 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56066 "PG NRP H LT L11 V4"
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
            part(P; "PG NRP P g1LT V4 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56067 "PG NRP H LT L12 V4"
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
            part(P; "PG NRP P g1LT V4 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56068 "PG NRP P g1LT V5 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
    SourceTableView = where("Item No." = const('H1'));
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
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Temp Log";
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

page 56069 "PG NRP H LT L1 V5"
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
            part(P; "PG NRP P g1LT V5 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56070 "PG NRP H LT L2 V5"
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
            part(P; "PG NRP P g1LT V5 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56071 "PG NRP H LT L3 V5"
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
            part(P; "PG NRP P g1LT V5 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56072 "PG NRP H LT L4 V5"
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
            part(P; "PG NRP P g1LT V5 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56073 "PG NRP H LT L5 V5"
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
            part(P; "PG NRP P g1LT V5 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56074 "PG NRP H LT L6 V5"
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
            part(P; "PG NRP P g1LT V5 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56075 "PG NRP H LT L7 V5"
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
            part(P; "PG NRP P g1LT V5 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56076 "PG NRP H LT L8 V5"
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
            part(P; "PG NRP P g1LT V5 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56077 "PG NRP H LT L9 V5"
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
            part(P; "PG NRP P g1LT V5 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56078 "PG NRP H LT L10 V5"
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
            part(P; "PG NRP P g1LT V5 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56079 "PG NRP H LT L11 V5"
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
            part(P; "PG NRP P g1LT V5 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56080 "PG NRP H LT L12 V5"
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
            part(P; "PG NRP P g1LT V5 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56081 "PG NRP P g1LT V6 N"
{
    PageType = ListPart;
    SourceTable = "PG NRP Row";
    SourceTableTemporary = true;
    SourceTableView = where(Kind = const(5));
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
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP List Temp Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP List Temp Log";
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

page 56082 "PG NRP H LT L1 V6"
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
            part(P; "PG NRP P g1LT V6 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56083 "PG NRP H LT L2 V6"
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
            part(P; "PG NRP P g1LT V6 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56084 "PG NRP H LT L3 V6"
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
            part(P; "PG NRP P g1LT V6 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56085 "PG NRP H LT L4 V6"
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
            part(P; "PG NRP P g1LT V6 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56086 "PG NRP H LT L5 V6"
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
            part(P; "PG NRP P g1LT V6 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56087 "PG NRP H LT L6 V6"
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
            part(P; "PG NRP P g1LT V6 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = filter('H1|H2');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56088 "PG NRP H LT L7 V6"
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
            part(P; "PG NRP P g1LT V6 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56089 "PG NRP H LT L8 V6"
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
            part(P; "PG NRP P g1LT V6 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = field(Num);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56090 "PG NRP H LT L9 V6"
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
            part(P; "PG NRP P g1LT V6 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Cat = const('X');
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56091 "PG NRP H LT L10 V6"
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
            part(P; "PG NRP P g1LT V6 N")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = filter(true);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56092 "PG NRP H LT L11 V6"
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
            part(P; "PG NRP P g1LT V6 N")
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

page 56093 "PG NRP H LT L12 V6"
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
            part(P; "PG NRP P g1LT V6 N")
            {
                ApplicationArea = All;
                SubPageLink = Cat = field(Alt);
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
                    Log: Codeunit "PG NRP List Temp Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }
}

codeunit 56002 "PG NRP List Temp Tests"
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
    local procedure Try56005(var Host: TestPage "PG NRP H LT L1 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56006(var Host: TestPage "PG NRP H LT L2 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56007(var Host: TestPage "PG NRP H LT L3 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56008(var Host: TestPage "PG NRP H LT L4 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56009(var Host: TestPage "PG NRP H LT L5 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56010(var Host: TestPage "PG NRP H LT L6 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56011(var Host: TestPage "PG NRP H LT L7 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56012(var Host: TestPage "PG NRP H LT L8 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56013(var Host: TestPage "PG NRP H LT L9 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56014(var Host: TestPage "PG NRP H LT L10 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56015(var Host: TestPage "PG NRP H LT L11 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56016(var Host: TestPage "PG NRP H LT L12 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56018(var Host: TestPage "PG NRP H LT L1 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56019(var Host: TestPage "PG NRP H LT L2 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56020(var Host: TestPage "PG NRP H LT L3 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56021(var Host: TestPage "PG NRP H LT L4 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56022(var Host: TestPage "PG NRP H LT L5 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56023(var Host: TestPage "PG NRP H LT L6 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56024(var Host: TestPage "PG NRP H LT L7 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56025(var Host: TestPage "PG NRP H LT L8 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56026(var Host: TestPage "PG NRP H LT L9 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56027(var Host: TestPage "PG NRP H LT L10 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56028(var Host: TestPage "PG NRP H LT L11 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56029(var Host: TestPage "PG NRP H LT L12 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56030(var Host: TestPage "PG NRP H LT L1 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56031(var Host: TestPage "PG NRP H LT L2 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56032(var Host: TestPage "PG NRP H LT L3 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56033(var Host: TestPage "PG NRP H LT L4 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56034(var Host: TestPage "PG NRP H LT L5 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56035(var Host: TestPage "PG NRP H LT L6 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56036(var Host: TestPage "PG NRP H LT L7 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56037(var Host: TestPage "PG NRP H LT L8 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56038(var Host: TestPage "PG NRP H LT L9 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56039(var Host: TestPage "PG NRP H LT L10 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56040(var Host: TestPage "PG NRP H LT L11 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56041(var Host: TestPage "PG NRP H LT L12 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56043(var Host: TestPage "PG NRP H LT L1 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56044(var Host: TestPage "PG NRP H LT L2 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56045(var Host: TestPage "PG NRP H LT L3 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56046(var Host: TestPage "PG NRP H LT L4 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56047(var Host: TestPage "PG NRP H LT L5 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56048(var Host: TestPage "PG NRP H LT L6 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56049(var Host: TestPage "PG NRP H LT L7 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56050(var Host: TestPage "PG NRP H LT L8 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56051(var Host: TestPage "PG NRP H LT L9 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56052(var Host: TestPage "PG NRP H LT L10 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56053(var Host: TestPage "PG NRP H LT L11 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56054(var Host: TestPage "PG NRP H LT L12 V3"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56056(var Host: TestPage "PG NRP H LT L1 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56057(var Host: TestPage "PG NRP H LT L2 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56058(var Host: TestPage "PG NRP H LT L3 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56059(var Host: TestPage "PG NRP H LT L4 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56060(var Host: TestPage "PG NRP H LT L5 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56061(var Host: TestPage "PG NRP H LT L6 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56062(var Host: TestPage "PG NRP H LT L7 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56063(var Host: TestPage "PG NRP H LT L8 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56064(var Host: TestPage "PG NRP H LT L9 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56065(var Host: TestPage "PG NRP H LT L10 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56066(var Host: TestPage "PG NRP H LT L11 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56067(var Host: TestPage "PG NRP H LT L12 V4"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56069(var Host: TestPage "PG NRP H LT L1 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56070(var Host: TestPage "PG NRP H LT L2 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56071(var Host: TestPage "PG NRP H LT L3 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56072(var Host: TestPage "PG NRP H LT L4 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56073(var Host: TestPage "PG NRP H LT L5 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56074(var Host: TestPage "PG NRP H LT L6 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56075(var Host: TestPage "PG NRP H LT L7 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56076(var Host: TestPage "PG NRP H LT L8 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56077(var Host: TestPage "PG NRP H LT L9 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56078(var Host: TestPage "PG NRP H LT L10 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56079(var Host: TestPage "PG NRP H LT L11 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56080(var Host: TestPage "PG NRP H LT L12 V5"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56082(var Host: TestPage "PG NRP H LT L1 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56083(var Host: TestPage "PG NRP H LT L2 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56084(var Host: TestPage "PG NRP H LT L3 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56085(var Host: TestPage "PG NRP H LT L4 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56086(var Host: TestPage "PG NRP H LT L5 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56087(var Host: TestPage "PG NRP H LT L6 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56088(var Host: TestPage "PG NRP H LT L7 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56089(var Host: TestPage "PG NRP H LT L8 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56090(var Host: TestPage "PG NRP H LT L9 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56091(var Host: TestPage "PG NRP H LT L10 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56092(var Host: TestPage "PG NRP H LT L11 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56093(var Host: TestPage "PG NRP H LT L12 V6"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [Test]
    procedure Rec_LT_L1_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56005(Host, ItemValue) then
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
        if Try56005(Host, ItemValue) then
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
    procedure Rec_LT_L2_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56006(Host, ItemValue) then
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
        if Try56006(Host, ItemValue) then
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
    procedure Rec_LT_L3_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56007(Host, ItemValue) then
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
        if Try56007(Host, ItemValue) then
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
    procedure Rec_LT_L4_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56008(Host, ItemValue) then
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
        if Try56008(Host, ItemValue) then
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
    procedure Rec_LT_L5_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56009(Host, ItemValue) then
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
        if Try56009(Host, ItemValue) then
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
    procedure Rec_LT_L6_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56010(Host, ItemValue) then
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
        if Try56010(Host, ItemValue) then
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
    procedure Rec_LT_L7_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56011(Host, ItemValue) then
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
        if Try56011(Host, ItemValue) then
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
    procedure Rec_LT_L8_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56012(Host, ItemValue) then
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
        if Try56012(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/20/No//0 filters=;NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56013(Host, ItemValue) then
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
        if Try56013(Host, ItemValue) then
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
    procedure Rec_LT_L10_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56014(Host, ItemValue) then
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
        if Try56014(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56015(Host, ItemValue) then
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
        if Try56015(Host, ItemValue) then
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
    procedure Rec_LT_L12_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56016(Host, ItemValue) then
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
        if Try56016(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L1_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56018(Host, ItemValue) then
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
        if Try56018(Host, ItemValue) then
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
    procedure Rec_LT_L2_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56019(Host, ItemValue) then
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
        if Try56019(Host, ItemValue) then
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
    procedure Rec_LT_L3_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56020(Host, ItemValue) then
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
        if Try56020(Host, ItemValue) then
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
    procedure Rec_LT_L4_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56021(Host, ItemValue) then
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
        if Try56021(Host, ItemValue) then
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
    procedure Rec_LT_L5_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56022(Host, ItemValue) then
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
        if Try56022(Host, ItemValue) then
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
    procedure Rec_LT_L6_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56023(Host, ItemValue) then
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
        if Try56023(Host, ItemValue) then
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
    procedure Rec_LT_L7_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56024(Host, ItemValue) then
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
        if Try56024(Host, ItemValue) then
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
    procedure Rec_LT_L8_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56025(Host, ItemValue) then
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
        if Try56025(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/20/No//0 filters=;NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56026(Host, ItemValue) then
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
        if Try56026(Host, ItemValue) then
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
    procedure Rec_LT_L10_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56027(Host, ItemValue) then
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
        if Try56027(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56028(Host, ItemValue) then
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
        if Try56028(Host, ItemValue) then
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
    procedure Rec_LT_L12_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56029(Host, ItemValue) then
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
        if Try56029(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L1_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56030(Host, ItemValue) then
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
        if Try56030(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L2_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56031(Host, ItemValue) then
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
        if Try56031(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L3_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56032(Host, ItemValue) then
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
        if Try56032(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L4_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56033(Host, ItemValue) then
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
        if Try56033(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L5_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56034(Host, ItemValue) then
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
        if Try56034(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L6_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56035(Host, ItemValue) then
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
        if Try56035(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L7_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56036(Host, ItemValue) then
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
        if Try56036(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L8_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56037(Host, ItemValue) then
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
        if Try56037(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/20/No//0 filters=;NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56038(Host, ItemValue) then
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
        if Try56038(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L10_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56039(Host, ItemValue) then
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
        if Try56039(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56040(Host, ItemValue) then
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
        if Try56040(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', '');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L12_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56041(Host, ItemValue) then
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
        if Try56041(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L1_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56043(Host, ItemValue) then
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
        if Try56043(Host, ItemValue) then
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
    procedure Rec_LT_L2_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56044(Host, ItemValue) then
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
        if Try56044(Host, ItemValue) then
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
    procedure Rec_LT_L3_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56045(Host, ItemValue) then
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
        if Try56045(Host, ItemValue) then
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
    procedure Rec_LT_L4_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56046(Host, ItemValue) then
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
        if Try56046(Host, ItemValue) then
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
    procedure Rec_LT_L5_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56047(Host, ItemValue) then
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
        if Try56047(Host, ItemValue) then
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
    procedure Rec_LT_L6_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56048(Host, ItemValue) then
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
        if Try56048(Host, ItemValue) then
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
    procedure Rec_LT_L7_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56049(Host, ItemValue) then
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
        if Try56049(Host, ItemValue) then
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
    procedure Rec_LT_L8_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56050(Host, ItemValue) then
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
        if Try56050(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/20/No//0 filters=;NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56051(Host, ItemValue) then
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
        if Try56051(Host, ItemValue) then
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
    procedure Rec_LT_L10_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56052(Host, ItemValue) then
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
        if Try56052(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56053(Host, ItemValue) then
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
        if Try56053(Host, ItemValue) then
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
    procedure Rec_LT_L12_V3_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V3";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56054(Host, ItemValue) then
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
        if Try56054(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L1_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56056(Host, ItemValue) then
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
        if Try56056(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L2_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56057(Host, ItemValue) then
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
        if Try56057(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L3_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56058(Host, ItemValue) then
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
        if Try56058(Host, ItemValue) then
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
    procedure Rec_LT_L4_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56059(Host, ItemValue) then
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
        if Try56059(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L5_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56060(Host, ItemValue) then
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
        if Try56060(Host, ItemValue) then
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
    procedure Rec_LT_L6_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56061(Host, ItemValue) then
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
        if Try56061(Host, ItemValue) then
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
    procedure Rec_LT_L7_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56062(Host, ItemValue) then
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
        if Try56062(Host, ItemValue) then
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
    procedure Rec_LT_L8_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56063(Host, ItemValue) then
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
        if Try56063(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=/10/No//0;AGCR=/10/No//0');
        Observer.Expect('view host action', 'host=/10/No//0 filters=;NEW=/10/No//0;AGCR=/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=/10/No//0;AGCR=/10/No//0');
        Observer.Expect('edit host action', 'host=/10/No//0 filters=;NEW=/10/No//0;AGCR=/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=/20/No//0;AGCR=/20/No//0');
        Observer.Expect('goto H2 host action', 'host=/20/No//0 filters=;NEW=/20/No//0;AGCR=/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56064(Host, ItemValue) then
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
        if Try56064(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L10_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56065(Host, ItemValue) then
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
        if Try56065(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56066(Host, ItemValue) then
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
        if Try56066(Host, ItemValue) then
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
    procedure Rec_LT_L12_V4_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V4";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56067(Host, ItemValue) then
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
        if Try56067(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L1_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56069(Host, ItemValue) then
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
        if Try56069(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L2_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56070(Host, ItemValue) then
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
        if Try56070(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L3_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56071(Host, ItemValue) then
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
        if Try56071(Host, ItemValue) then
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
    procedure Rec_LT_L4_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56072(Host, ItemValue) then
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
        if Try56072(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L5_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56073(Host, ItemValue) then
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
        if Try56073(Host, ItemValue) then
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
    procedure Rec_LT_L6_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56074(Host, ItemValue) then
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
        if Try56074(Host, ItemValue) then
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
    procedure Rec_LT_L7_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56075(Host, ItemValue) then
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
        if Try56075(Host, ItemValue) then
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
    procedure Rec_LT_L8_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56076(Host, ItemValue) then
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
        if Try56076(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=/20/No//0;AGCR=/20/No//0');
        Observer.Expect('goto H2 host action', 'host=/20/No//0 filters=;NEW=/20/No//0;AGCR=/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56077(Host, ItemValue) then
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
        if Try56077(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L10_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56078(Host, ItemValue) then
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
        if Try56078(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56079(Host, ItemValue) then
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
        if Try56079(Host, ItemValue) then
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
    procedure Rec_LT_L12_V5_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V5";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56080(Host, ItemValue) then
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
        if Try56080(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H1/0/No//0 filters=;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L1_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L1 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56082(Host, ItemValue) then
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
        if Try56082(Host, ItemValue) then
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
    procedure Rec_LT_L2_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L2 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56083(Host, ItemValue) then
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
        if Try56083(Host, ItemValue) then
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
    procedure Rec_LT_L3_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L3 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56084(Host, ItemValue) then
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
        if Try56084(Host, ItemValue) then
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
    procedure Rec_LT_L4_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L4 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56085(Host, ItemValue) then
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
        if Try56085(Host, ItemValue) then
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
    procedure Rec_LT_L5_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L5 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56086(Host, ItemValue) then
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
        if Try56086(Host, ItemValue) then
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
    procedure Rec_LT_L6_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L6 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56087(Host, ItemValue) then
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
        if Try56087(Host, ItemValue) then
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
    procedure Rec_LT_L7_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L7 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56088(Host, ItemValue) then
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
        if Try56088(Host, ItemValue) then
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
    procedure Rec_LT_L8_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L8 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56089(Host, ItemValue) then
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
        if Try56089(Host, ItemValue) then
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
        Observer.Expect('view open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'OOP=/0/No//0;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit host action', 'host=H1/10/No//0 filters=;NEW=H1/10/No//0;AGCR=H1/10/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/20/No//0 filters=;NEW=H2/20/No//0;AGCR=H2/20/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L9_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L9 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56090(Host, ItemValue) then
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
        if Try56090(Host, ItemValue) then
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
    procedure Rec_LT_L10_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L10 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56091(Host, ItemValue) then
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
        if Try56091(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=H1/0/No//0;AGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'host=H2/0/No//0 filters=;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_LT_L11_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L11 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56092(Host, ItemValue) then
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
        if Try56092(Host, ItemValue) then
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
    procedure Rec_LT_L12_V6_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP List Temp Log";
        Host: TestPage "PG NRP H LT L12 V6";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56093(Host, ItemValue) then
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
        if Try56093(Host, ItemValue) then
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
        Observer.Expect('goto H2', 'NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'host=/0/No//0 filters=;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;
}
