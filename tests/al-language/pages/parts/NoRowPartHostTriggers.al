// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (PG NRP *)
// local object: the part, its SubPageLink and SourceTableView forms and the triggers that read Rec are under test; the SingleInstance log is owned by
//   test codeunit 56206 only.
// Probe (al-runner issue 10025): as NoRowPartListTemp.al, with the Card host reading the part's Rec in its own OnOpenPage, OnAfterGetRecord and
//   OnAfterGetCurrRecord (logged as hOOP, hAGR, hAGCR).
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


codeunit 56207 "PG NRP Host Trig Log"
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

page 56208 "PG NRP P g7LT V0 N"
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
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Host Trig Log";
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

page 56209 "PG NRP H HT L1 V0"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56210 "PG NRP H HT L2 V0"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56211 "PG NRP H HT L4 V0"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56212 "PG NRP H HT L7 V0"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56213 "PG NRP P g7LT V1 N"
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
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('OOP=' + Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('AGR=' + Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('AGCR=' + Snap());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PG NRP Host Trig Log";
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

page 56214 "PG NRP H HT L1 V1"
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
            part(P; "PG NRP P g7LT V1 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56215 "PG NRP H HT L2 V1"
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
            part(P; "PG NRP P g7LT V1 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56216 "PG NRP H HT L4 V1"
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
            part(P; "PG NRP P g7LT V1 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56217 "PG NRP H HT L7 V1"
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
            part(P; "PG NRP P g7LT V1 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56218 "PG NRP H HT L1 V2"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56219 "PG NRP H HT L2 V2"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56220 "PG NRP H HT L4 V2"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

page 56221 "PG NRP H HT L7 V2"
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
            part(P; "PG NRP P g7LT V0 N")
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
                    Log: Codeunit "PG NRP Host Trig Log";
                begin
                    Log.Add('host=' + CurrPage.P.Page.SnapWithFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hOOP=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGR=' + CurrPage.P.Page.Snap());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG NRP Host Trig Log";
    begin
        Log.Add('hAGCR=' + CurrPage.P.Page.Snap());
    end;
}

codeunit 56206 "PG NRP Host Trig Tests"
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
    local procedure Try56209(var Host: TestPage "PG NRP H HT L1 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56210(var Host: TestPage "PG NRP H HT L2 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56211(var Host: TestPage "PG NRP H HT L4 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56212(var Host: TestPage "PG NRP H HT L7 V0"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56214(var Host: TestPage "PG NRP H HT L1 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56215(var Host: TestPage "PG NRP H HT L2 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56216(var Host: TestPage "PG NRP H HT L4 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56217(var Host: TestPage "PG NRP H HT L7 V1"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56218(var Host: TestPage "PG NRP H HT L1 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56219(var Host: TestPage "PG NRP H HT L2 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56220(var Host: TestPage "PG NRP H HT L4 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [TryFunction]
    local procedure Try56221(var Host: TestPage "PG NRP H HT L7 V2"; var Value: Text)
    begin
        Value := Host.P.ItemCtl.Value();
    end;

    [Test]
    procedure Rec_HT_L1_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L1 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56209(Host, ItemValue) then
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
        if Try56209(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L2_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L2 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56210(Host, ItemValue) then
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
        if Try56210(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L4_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L4 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56211(Host, ItemValue) then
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
        if Try56211(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L7_V0_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L7 V0";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56212(Host, ItemValue) then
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
        if Try56212(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=/0/No//0;hAGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L1_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L1 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56214(Host, ItemValue) then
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
        if Try56214(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L2_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L2 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56215(Host, ItemValue) then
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
        if Try56215(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L4_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L4 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56216(Host, ItemValue) then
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
        if Try56216(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L7_V1_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L7 V1";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56217(Host, ItemValue) then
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
        if Try56217(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/No//0;hAGR=/0/No//0;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=/0/No//0;hAGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L1_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L1 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56218(Host, ItemValue) then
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
        if Try56218(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L2_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L2 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56219(Host, ItemValue) then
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
        if Try56219(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L4_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L4 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56220(Host, ItemValue) then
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
        if Try56220(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit host action', 'hAGR=H1/0/No//0;host=H1/0/No//0 filters=;hAGCR=H1/0/No//0;NEW=H1/0/No//0;AGCR=H1/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=H1/0/No//0;hAGCR=H1/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=H2/0/No//0;host=H2/0/No//0 filters=;hAGCR=H2/0/No//0;NEW=H2/0/No//0;AGCR=H2/0/No//0');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_HT_L7_V2_A()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PG NRP Host Trig Log";
        Host: TestPage "PG NRP H HT L7 V2";
        ItemValue: Text;
    begin
        Seed('A');
        Log.Take();
        Host.OpenView();
        Observer.Observe('view open', Log.Take());
        Host.ReadPart.Invoke();
        Observer.Observe('view host action', Log.Take());
        if Try56221(Host, ItemValue) then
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
        if Try56221(Host, ItemValue) then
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
        Observer.Expect('view open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('view part field', '');
        Observer.Expect('edit open', 'hOOP=/0/No//0;OOP=/0/Yes//0;hAGR=/0/Yes//0;hAGCR=/0/Yes//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Expect('edit part field', '');
        Observer.Expect('goto H2', 'hAGR=/0/No//0;hAGCR=/0/No//0');
        Observer.Expect('goto H2 host action', 'hAGR=/0/No//0;host=/0/No//0 filters=;hAGCR=/0/No//0;NEW=/0/No//0;AGCR=/0/No//0');
        Observer.Verify();
    end;
}
