// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-getfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 62210 to 62240 (TP PF Row, TP PF Owner, TP PF P0 to TP PF P16, TP PF PT, TP PF Card,
//   TP PF Owner Card, TP PF Spec, TP PF Subs, TP PF Tests and four page extensions)
// Probe: from al-runner issue 10498 and the review of its pull request. The issue's page is a List with Editable = false, a SourceTableView that only
//   sorts, an OnOpenPage that raises an integration event and calls Rec.Find / Rec.FindFirst over a filtered Rec, field triggers, actions,
//   systemparts, a data caption, Visible expressions and page extensions. A Card action calls a table procedure that filters a record of the list's table
//   and runs the list with it; the test reads TestPage.Filter.GetFilter on the trapped list. Companion of HandedFilterSources.al: this file changes
//   ONE fact of the page at a time and reads the same cells on each page.
// Area: a table of Id, Flag, Shown (Boolean), Opt (Option), OptC (Option with captions Alpha and Beta), Tag (Code) and Txt (Text), and twenty List pages
//   over it (the *_Reads tests): P0 baseline (Editable = false, no triggers), P1 SourceTableView sorting only, P2 SourceTableView where() on another
//   field, P3 where() on the same Boolean field, P4 OnOpenPage Find / FindFirst, P5 OnOpenPage raising an event (the subscriber does nothing, sets a
//   filter on another field, sets a filter on the same field), P6 field triggers OnDrillDown / OnValidate, P7 actions with OnAction, P8 systemparts
//   Links and Notes, P9 DataCaptionExpression and DataCaptionFields, P10 controls that are not Rec fields, P11 the controls of Flag and Opt hidden by a
//   Visible variable that stays false, P12 OnAfterGetRecord, P12C OnAfterGetCurrRecord, P13 page extension adding a Rec field, P14 page extension with OnOpenPage, P14R page
//   extension with OnAfterGetRecord, P15 editable List, PT temporary source table, P16 all of P1, P4, P5, P6, P7, P8, P9 and P13 together with the control of Opt hidden
//   by a Visible variable that stays false (the shape of Item Ledger Entries). Every page is read in the same cells: the record handed to Page.Run with Flag = true, Flag = false, Opt = Order
//   (each with Tag = B2..D4), and a page opened with no record, then TestPage.Filter.SetFilter(Shown, 'Yes'), the same again and
//   SetFilter(Flag, 'Yes'). P0 and PT also read Flag <> true and the range false..true. Each cell reads Flag, Shown, Opt, OptC and Tag through
//   TestPage.Filter.GetFilter and the rows the TestPage walks. Also: the Owner Card route to P0 and P16, RunModal of a page variable after SetTableView,
//   Page.RunModal with a record, TestPage.OpenNew on a List and on a Card, where a Card lands when an action filters its own row away, and the forms
//   of an Option filter (SetRange, SetFilter with %1, the name, the index, the caption, a range, <>).
// Facts (BC 29.0 measured locally, 27.5 and 28.5 by the corpus CI):
//   1. On every one of these pages a filter from the handed record reads through TestPage.Filter.GetFilter as the stored number on a Boolean or
//      Option field (Flag = true reads 1, Flag = false reads 0, Opt = Order reads 1; on P0 and PT also Flag <> true reads <>1 and false..true
//      reads 0..1) and as Rec.GetFilter reads it on a Code field (B2..D4). Nothing of the page changes that: not the SourceTableView (sorting, a where() on another field or
//      on the same field), not an OnOpenPage that reads Rec, finds or raises an event with or without a subscriber, not field triggers, actions,
//      systemparts, a data caption, controls that are not Rec fields, a Visible variable that stays false, OnAfterGetRecord or OnAfterGetCurrRecord, not a page
//      extension with a field or with a trigger, not an editable page, not a temporary source table. The page's own where() limits the rows only: on P3
//      (where Flag = const(true)) the handed Flag = false still reads 0 and the page walks no rows (cell ff).
//   2. A filter on the same field that the OnOpenPage subscriber sets wins over the handed one (Flag = false handed, Flag = true set by the subscriber
//      reads 1 and shows the rows of true); a filter on another field is added (Shown reads 1 next to the handed Flag).
//   3. With no handed record, TestPage.Filter.SetFilter(Shown, 'Yes') reads Yes (the Boolean word of the session language), the same call again
//      reads 1, and SetFilter(Flag, 'Yes') afterwards reads Yes for Flag while Shown stays 1; on P3 (where Flag = true) the page opens with Flag
//      reading 1; on P5 and P16 with the subscriber that sets Shown the page opens with Shown reading 1 and SetFilter(Shown, 'Yes') reads 1.
//   4. The Card route (Card action, table procedure, Page.Run(Page::X, Rec)) reads as the static Page.Run on P0 and on P16.
//   5. RunModal of a page variable after SetTableView and Page.RunModal with a record read as the handed record does.
//   6. TestPage.OpenNew on a List opens with no filter and all rows; SetFilter(Flag, 'Yes') reads Yes and the same call again reads 1. On a
//      Card, OpenNew shows a new row (Id 0) and the first SetFilter moves it to the first row that matches.
//   7. After an action that sets Rec.SetRange(Flag, true) on a Card positioned on a row with Flag = false, the Card shows the next row that matches
//      (row 1 and row 2 land on 2, row 3 and row 4 land on 4); the call order of FindFirst and CurrPage.Update(false) in the action changes
//      nothing. SetRange(Id, 9) over every row closes the Card: the TestPage is not open afterwards.
//   8. Option forms: SetRange, SetFilter with %1, the name, the index and the caption (Beta) all read 1 on the handed record; a range reads 0..1 and
//      <> reads <>0. A TestPage SetFilter on a field with no filter yet with the caption or the index applies and reads the caption (Beta), the same call again
//      reads 1; Alpha|Beta reads Alpha|Beta, <>Alpha reads <>0 and Alpha..Beta reads 0..1; the member name (Second) is not applied and raises no error.
//   9. A page with SourceTableTemporary = true (PT), run with a database record, walks the database rows of the handed view, not its own empty
//      temporary table: Flag = true with Tag B2..D4 walks rows 2 and 4, Opt = Order rows 2 and 3, Flag <> true rows 1 and 3, and a handed record with no
//      filter at all walks rows 1 to 4 (PT_Reads_HandedNoFilter), so it is the handed record, not a filter, that makes the page walk the database rows.
//      Opened with no record, the same page walks no rows.
//   Not measured: the filter of a page extension that comes from another app (the extension here is of the same app).
// local object: the pages, the extensions and the Spec codeunit are the shape the test checks (a page with a trigger, an event, a subscriber that
//   sets a filter under the test's control).
// Observation form: every test ends in Verify(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)


table 62210 "TP PF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Shown; Boolean) { }
        field(4; Opt; Option)
        {
            OptionMembers = Quote,"Order";
        }
        field(5; Tag; Code[10]) { }
        field(6; Txt; Text[30]) { }
        field(7; OptC; Option)
        {
            OptionMembers = First,Second;
            OptionCaption = 'Alpha,Beta';
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 62211 "TP PF Owner"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    // The route of the issue: a Card action calls a table procedure, which filters a record of the list's table and runs the list with it.
    procedure OpenRows()
    var
        Row: Record "TP PF Row";
        Spec: Codeunit "TP PF Spec";
    begin
        Spec.Apply(Row, Spec.RouteCell());
        if Spec.RouteTarget() = 'P16' then
            Page.Run(Page::"TP PF P16", Row)
        else
            Page.Run(Page::"TP PF P0", Row);
    end;
}

page 62217 "TP PF P0"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P0';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

page 62218 "TP PF P1"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P1';
    Editable = false;
    SourceTableView = sorting(Id) order(descending);

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

page 62219 "TP PF P2"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P2';
    Editable = false;
    SourceTableView = where(Tag = filter(<>'ZZ'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

page 62220 "TP PF P3"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P3';
    Editable = false;
    SourceTableView = where(Flag = const(true));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

page 62221 "TP PF P4"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P4';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    var

    trigger OnOpenPage()
    begin
        if (Rec.GetFilters() <> '') and not Rec.Find() then
            if Rec.FindFirst() then;
    end;
}

page 62222 "TP PF P5"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P5';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    var

    trigger OnOpenPage()
    begin
        OnAfterOpen(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterOpen(var Row: Record "TP PF Row")
    begin
    end;
}

page 62223 "TP PF P6"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P6';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Error('OnDrillDown is not invoked');
                    end;
                }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Error('OnValidate is not invoked');
                    end;
                }
            }
        }
    }
}

page 62224 "TP PF P7"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P7';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ActFirst is not invoked');
                end;
            }
            action(ActSecond)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ActSecond is not invoked');
                end;
            }
        }
    }
}

page 62225 "TP PF P8"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P8';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            systempart(LinksPart; Links) { ApplicationArea = All; }
            systempart(NotesPart; Notes) { ApplicationArea = All; }
        }
    }
}

page 62226 "TP PF P9"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P9';
    Editable = false;
    DataCaptionFields = Tag;
    DataCaptionExpression = CaptionText;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    var
        CaptionText: Text;
}

page 62227 "TP PF P10"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P10';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
                field(VarCtl; VarText) { ApplicationArea = All; }
                field(ExprCtl; Format(Rec.Id)) { ApplicationArea = All; }
            }
        }
    }

    var
        VarText: Text;
}

page 62228 "TP PF P11"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P11';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; Visible = ShowCtl; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; Visible = ShowCtl; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    var
        ShowCtl: Boolean;
}

page 62229 "TP PF P12"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P12';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    var
        Spec: Codeunit "TP PF Spec";

    trigger OnAfterGetRecord()
    begin
        Spec.Touch();
    end;
}

page 62230 "TP PF P12C"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P12C';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    var
        Spec: Codeunit "TP PF Spec";

    trigger OnAfterGetCurrRecord()
    begin
        Spec.Touch();
    end;
}

page 62231 "TP PF P13"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P13';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 62237 "TP PF P13 Ext" extends "TP PF P13"
{
    layout
    {
        addlast(Rows)
        {
            field(TxtExtCtl; Rec.Txt) { ApplicationArea = All; }
        }
    }
}

page 62232 "TP PF P14"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P14';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 62238 "TP PF P14 Ext" extends "TP PF P14"
{
    trigger OnOpenPage()
    begin
        Spec.Touch();
    end;

    var
        Spec: Codeunit "TP PF Spec";
}

page 62233 "TP PF P14R"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P14R';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 62239 "TP PF P14R Ext" extends "TP PF P14R"
{
    trigger OnAfterGetRecord()
    begin
        Spec.Touch();
    end;

    var
        Spec: Codeunit "TP PF Spec";
}

page 62234 "TP PF P15"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P15';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

page 62235 "TP PF PT"
{
    PageType = List;
    SourceTable = "TP PF Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    Caption = 'TP PF PT';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

page 62236 "TP PF P16"
{
    PageType = List;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF P16';
    Editable = false;
    SourceTableView = sorting(Id) order(descending);
    DataCaptionFields = Tag;
    DataCaptionExpression = CaptionText;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Error('OnDrillDown is not invoked');
                    end;
                }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; Visible = ShowCtl; }
                field(OptCCtl; Rec.OptC) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Error('OnValidate is not invoked');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            systempart(LinksPart; Links) { ApplicationArea = All; }
            systempart(NotesPart; Notes) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ActFirst is not invoked');
                end;
            }
            action(ActSecond)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ActSecond is not invoked');
                end;
            }
        }
    }

    var
        ShowCtl: Boolean;
        CaptionText: Text;

    trigger OnOpenPage()
    begin
        OnAfterOpen(Rec);
        if (Rec.GetFilters() <> '') and not Rec.Find() then
            if Rec.FindFirst() then;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterOpen(var Row: Record "TP PF Row")
    begin
    end;
}

pageextension 62240 "TP PF P16 Ext" extends "TP PF P16"
{
    layout
    {
        addlast(Rows)
        {
            field(TxtExtCtl; Rec.Txt) { ApplicationArea = All; }
        }
    }
}

page 62215 "TP PF Owner Card"
{
    PageType = Card;
    SourceTable = "TP PF Owner";
    ApplicationArea = All;
    Caption = 'TP PF Owner Card';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.OpenRows();
                end;
            }
        }
    }
}

// A Card over the rows: the actions filter Rec and show where the Card lands.
page 62216 "TP PF Card"
{
    PageType = Card;
    SourceTable = "TP PF Row";
    ApplicationArea = All;
    Caption = 'TP PF Card';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FlagTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                end;
            }
            action(FlagTrueFindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    if Rec.FindFirst() then;
                end;
            }
            action(FlagTrueUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    CurrPage.Update(false);
                end;
            }
            action(IdThree)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Id, 3);
                end;
            }
            action(IdNine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Id, 9);
                end;
            }
        }
    }
}

codeunit 62212 "TP PF Spec"
{
    SingleInstance = true;

    var
        Mode: Text;
        Touched: Integer;
        Route: Text;
        Target: Text;

    procedure Reset()
    begin
        Clear(Mode);
        Clear(Touched);
        Clear(Route);
        Clear(Target);
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure SetRoute(NewTarget: Text; NewRoute: Text)
    begin
        Target := NewTarget;
        Route := NewRoute;
    end;

    procedure RouteCell(): Text
    begin
        exit(Route);
    end;

    procedure RouteTarget(): Text
    begin
        exit(Target);
    end;

    procedure Touch()
    begin
        Touched += 1;
    end;

    // What a subscriber of the page event does to the page's record.
    procedure Subscribe(var Row: Record "TP PF Row")
    begin
        case Mode of
            'other':
                Row.SetRange(Shown, true);
            'same':
                Row.SetRange(Flag, true);
        end;
    end;

    // The filters a cell hands to a page, on a record of the table.
    procedure Apply(var Row: Record "TP PF Row"; Cell: Text)
    begin
        case Cell of
            'ft':
                begin
                    Row.SetRange(Flag, true);
                    Row.SetRange(Tag, 'B2', 'D4');
                end;
            'ff':
                begin
                    Row.SetRange(Flag, false);
                    Row.SetRange(Tag, 'B2', 'D4');
                end;
            'opt':
                begin
                    Row.SetRange(Opt, Row.Opt::"Order");
                    Row.SetRange(Tag, 'B2', 'D4');
                end;
            'fn':
                Row.SetFilter(Flag, '<>%1', true);
            'fr':
                Row.SetRange(Flag, false, true);
            'o1':
                Row.SetFilter(Opt, '%1', Row.Opt::"Order");
            'o2':
                Row.SetFilter(Opt, 'Order');
            'o3':
                Row.SetFilter(Opt, '1');
            'c1':
                Row.SetRange(OptC, Row.OptC::Second);
            'c2':
                Row.SetFilter(OptC, '%1', Row.OptC::Second);
            'c3':
                Row.SetFilter(OptC, 'Beta');
            'c4':
                Row.SetFilter(OptC, 'Second');
            'c5':
                Row.SetRange(OptC, Row.OptC::First, Row.OptC::Second);
            'c6':
                Row.SetFilter(OptC, '<>%1', Row.OptC::First);
        end;
    end;
}

codeunit 62213 "TP PF Subs"
{
    var
        Spec: Codeunit "TP PF Spec";

    [EventSubscriber(ObjectType::Page, Page::"TP PF P5", 'OnAfterOpen', '', false, false)]
    local procedure OnOpenP5(var Row: Record "TP PF Row")
    begin
        Spec.Subscribe(Row);
    end;

    [EventSubscriber(ObjectType::Page, Page::"TP PF P16", 'OnAfterOpen', '', false, false)]
    local procedure OnOpenP16(var Row: Record "TP PF Row")
    begin
        Spec.Subscribe(Row);
    end;
}

codeunit 62214 "TP PF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Spec: Codeunit "TP PF Spec";
        HandlerResult: Text;

    local procedure Initialize()
    var
        Row: Record "TP PF Row";
        Owner: Record "TP PF Owner";
    begin
        Row.DeleteAll();
        Owner.DeleteAll();
        Spec.Reset();
        ClearLastError();
        AddRow(1, false, false, Row.Opt::Quote, 'A1', 'Alpha one');
        AddRow(2, true, false, Row.Opt::"Order", 'B2', 'Beta two');
        AddRow(3, false, true, Row.Opt::"Order", 'C3', 'Gamma');
        AddRow(4, true, true, Row.Opt::Quote, 'D4', 'Delta');
        Owner.Id := 1;
        Owner.Insert();
    end;

    local procedure AddRow(NewId: Integer; NewFlag: Boolean; NewShown: Boolean; NewOpt: Option; NewTag: Code[10]; NewTxt: Text[30])
    var
        Row: Record "TP PF Row";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Flag := NewFlag;
        Row.Shown := NewShown;
        Row.Opt := NewOpt;
        Row.OptC := NewOpt;
        Row.Tag := NewTag;
        Row.Txt := NewTxt;
        Row.Insert();
    end;

    // The Boolean words are the session language's; the observations say <yes> and <no> for Format(true) and Format(false), as whole words only.
    local procedure Note(var Observer: Codeunit "Probe Observer"; ObservedName: Text; Value: Text)
    begin
        Observer.Observe(ObservedName, ReplaceWord(ReplaceWord(Value, Format(true), '<yes>'), Format(false), '<no>'));
    end;

    local procedure ReplaceWord(Value: Text; Word: Text; Placeholder: Text): Text
    var
        Result: Text;
        Start: Integer;
        Pos: Integer;
        AfterWord: Integer;
    begin
        Start := 1;
        while Start <= StrLen(Value) do begin
            Pos := Value.IndexOf(Word, Start);
            if Pos = 0 then
                exit(Result + CopyStr(Value, Start));
            AfterWord := Pos + StrLen(Word);
            Result += CopyStr(Value, Start, Pos - Start);
            if NoLetterAt(Value, Pos - 1) and NoLetterAt(Value, AfterWord) then
                Result += Placeholder
            else
                Result += Word;
            Start := AfterWord;
        end;
        exit(Result);
    end;

    local procedure NoLetterAt(Value: Text; Index: Integer): Boolean
    var
        Character: Text;
    begin
        if (Index < 1) or (Index > StrLen(Value)) then
            exit(true);
        Character := CopyStr(Value, Index, 1);
        exit(Character.ToUpper() = Character.ToLower());
    end;


    local procedure ReadsP0(var P: TestPage "TP PF P0"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP0(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P0";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P0", Row);
        Result := ReadsP0(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP0(): Text
    var
        P: TestPage "TP PF P0";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P0");
        Result := 'open ' + ReadsP0(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP0(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP0(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP0(P);
        P.Close();
        exit(Result);
    end;

    // P: baseline: List, Editable=false, no triggers
    [Test]
    procedure P0_Reads()
    // CLAIM: on the baseline List (Editable = false, no triggers) a handed filter reads as the stored number (Flag 1 or 0, Opt 1, Flag <> true reads <>1, false..true reads 0..1) and as written on Tag, the page walks the filter's rows, and with no record SetFilter(Shown, 'Yes') reads the word first and 1 on the second call (header facts 1 and 3).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP0('ft'));
        Note(Observer, 'ff', RunP0('ff'));
        Note(Observer, 'opt', RunP0('opt'));
        Note(Observer, 'fn', RunP0('fn'));
        Note(Observer, 'fr', RunP0('fr'));
        Note(Observer, 'fresh', FreshP0());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fn', 'flag=<>1 shown= opt= optc= tag= rows=1,3,');
        Observer.Expect('fr', 'flag=0..1 shown= opt= optc= tag= rows=1,2,3,4,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP1(var P: TestPage "TP PF P1"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP1(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P1";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P1", Row);
        Result := ReadsP1(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP1(): Text
    var
        P: TestPage "TP PF P1";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P1");
        Result := 'open ' + ReadsP1(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP1(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP1(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP1(P);
        P.Close();
        exit(Result);
    end;

    // P: SourceTableView sorting only
    [Test]
    procedure P1_Reads()
    // CLAIM: a SourceTableView that only sorts changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP1('ft'));
        Note(Observer, 'ff', RunP1('ff'));
        Note(Observer, 'opt', RunP1('opt'));
        Note(Observer, 'fresh', FreshP1());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=4,2,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=3,2,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=4,3,2,1, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=4,3, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=4,3, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP2(var P: TestPage "TP PF P2"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP2(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P2";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P2", Row);
        Result := ReadsP2(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP2(): Text
    var
        P: TestPage "TP PF P2";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P2");
        Result := 'open ' + ReadsP2(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP2(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP2(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP2(P);
        P.Close();
        exit(Result);
    end;

    // P: SourceTableView where() on another field
    [Test]
    procedure P2_Reads()
    // CLAIM: a SourceTableView where() on another field changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP2('ft'));
        Note(Observer, 'ff', RunP2('ff'));
        Note(Observer, 'opt', RunP2('opt'));
        Note(Observer, 'fresh', FreshP2());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag=<>ZZ rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag=<>ZZ rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag=<>ZZ rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag=<>ZZ rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP3(var P: TestPage "TP PF P3"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP3(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P3";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P3", Row);
        Result := ReadsP3(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP3(): Text
    var
        P: TestPage "TP PF P3";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P3");
        Result := 'open ' + ReadsP3(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP3(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP3(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP3(P);
        P.Close();
        exit(Result);
    end;

    // P: SourceTableView where() on the same Boolean field
    [Test]
    procedure P3_Reads()
    // CLAIM: a SourceTableView where(Flag = const(true)) on the same field limits only the rows: a handed Flag = true reads 1, a handed Flag = false still reads 0 and the page walks no rows (cell ff), and a page opened with no record reads Flag 1 (header facts 1 and 3).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP3('ft'));
        Note(Observer, 'ff', RunP3('ff'));
        Note(Observer, 'opt', RunP3('opt'));
        Note(Observer, 'fresh', FreshP3());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=none');
        Observer.Expect('opt', 'flag=1 shown= opt=1 optc= tag=B2..D4 rows=2,');
        Observer.Expect('fresh', 'open flag=1 shown= opt= optc= tag= rows=2,4, | fresh Shown <yes> flag=1 shown=<yes> opt= optc= tag= rows=4, | again Shown <yes> flag=1 shown=1 opt= optc= tag= rows=4, | fresh Flag <yes> flag=1 shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP4(var P: TestPage "TP PF P4"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP4(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P4";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P4", Row);
        Result := ReadsP4(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP4(): Text
    var
        P: TestPage "TP PF P4";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P4");
        Result := 'open ' + ReadsP4(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP4(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP4(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP4(P);
        P.Close();
        exit(Result);
    end;

    // P: OnOpenPage Find / FindFirst over Rec
    [Test]
    procedure P4_Reads()
    // CLAIM: an OnOpenPage that calls Rec.Find / Rec.FindFirst over Rec changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP4('ft'));
        Note(Observer, 'ff', RunP4('ff'));
        Note(Observer, 'opt', RunP4('opt'));
        Note(Observer, 'fresh', FreshP4());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP5(var P: TestPage "TP PF P5"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP5(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P5";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P5", Row);
        Result := ReadsP5(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP5(): Text
    var
        P: TestPage "TP PF P5";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P5");
        Result := 'open ' + ReadsP5(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP5(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP5(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP5(P);
        P.Close();
        exit(Result);
    end;

    // P: OnOpenPage raises an integration event
    [Test]
    procedure P5_Reads_Subscriber_Noop()
    // CLAIM: an OnOpenPage that raises an integration event whose subscriber does nothing leaves the handed filters as on the baseline page (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP5('ft'));
        Note(Observer, 'ff', RunP5('ff'));
        Note(Observer, 'opt', RunP5('opt'));
        Note(Observer, 'fresh', FreshP5());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    // P: OnOpenPage raises an integration event
    [Test]
    procedure P5_Reads_Subscriber_other()
    // CLAIM: a subscriber of the OnOpenPage event that sets a filter on another field adds it: Shown reads 1 next to the handed Flag, and the handed filters read as before (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('other');
        Note(Observer, 'ft', RunP5('ft'));
        Note(Observer, 'ff', RunP5('ff'));
        Note(Observer, 'opt', RunP5('opt'));
        Note(Observer, 'fresh', FreshP5());
        Observer.Expect('ft', 'flag=1 shown=1 opt= optc= tag=B2..D4 rows=4,');
        Observer.Expect('ff', 'flag=0 shown=1 opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown=1 opt=1 optc= tag=B2..D4 rows=3,');
        Observer.Expect('fresh', 'open flag= shown=1 opt= optc= tag= rows=3,4, | fresh Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    // P: OnOpenPage raises an integration event
    [Test]
    procedure P5_Reads_Subscriber_same()
    // CLAIM: a subscriber of the OnOpenPage event that sets Flag = true wins over a handed Flag = false: Flag reads 1 and the page shows the rows of true (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('same');
        Note(Observer, 'ft', RunP5('ft'));
        Note(Observer, 'ff', RunP5('ff'));
        Note(Observer, 'opt', RunP5('opt'));
        Note(Observer, 'fresh', FreshP5());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('opt', 'flag=1 shown= opt=1 optc= tag=B2..D4 rows=2,');
        Observer.Expect('fresh', 'open flag=1 shown= opt= optc= tag= rows=2,4, | fresh Shown <yes> flag=1 shown=<yes> opt= optc= tag= rows=4, | again Shown <yes> flag=1 shown=1 opt= optc= tag= rows=4, | fresh Flag <yes> flag=1 shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP6(var P: TestPage "TP PF P6"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP6(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P6";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P6", Row);
        Result := ReadsP6(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP6(): Text
    var
        P: TestPage "TP PF P6";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P6");
        Result := 'open ' + ReadsP6(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP6(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP6(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP6(P);
        P.Close();
        exit(Result);
    end;

    // P: field triggers OnDrillDown / OnValidate
    [Test]
    procedure P6_Reads()
    // CLAIM: field triggers OnDrillDown / OnValidate change nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP6('ft'));
        Note(Observer, 'ff', RunP6('ff'));
        Note(Observer, 'opt', RunP6('opt'));
        Note(Observer, 'fresh', FreshP6());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP7(var P: TestPage "TP PF P7"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP7(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P7";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P7", Row);
        Result := ReadsP7(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP7(): Text
    var
        P: TestPage "TP PF P7";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P7");
        Result := 'open ' + ReadsP7(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP7(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP7(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP7(P);
        P.Close();
        exit(Result);
    end;

    // P: actions with OnAction
    [Test]
    procedure P7_Reads()
    // CLAIM: actions with OnAction change nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP7('ft'));
        Note(Observer, 'ff', RunP7('ff'));
        Note(Observer, 'opt', RunP7('opt'));
        Note(Observer, 'fresh', FreshP7());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP8(var P: TestPage "TP PF P8"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP8(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P8";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P8", Row);
        Result := ReadsP8(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP8(): Text
    var
        P: TestPage "TP PF P8";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P8");
        Result := 'open ' + ReadsP8(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP8(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP8(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP8(P);
        P.Close();
        exit(Result);
    end;

    // P: systemparts Links and Notes
    [Test]
    procedure P8_Reads()
    // CLAIM: the systemparts Links and Notes change nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP8('ft'));
        Note(Observer, 'ff', RunP8('ff'));
        Note(Observer, 'opt', RunP8('opt'));
        Note(Observer, 'fresh', FreshP8());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP9(var P: TestPage "TP PF P9"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP9(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P9";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P9", Row);
        Result := ReadsP9(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP9(): Text
    var
        P: TestPage "TP PF P9";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P9");
        Result := 'open ' + ReadsP9(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP9(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP9(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP9(P);
        P.Close();
        exit(Result);
    end;

    // P: DataCaptionExpression and DataCaptionFields
    [Test]
    procedure P9_Reads()
    // CLAIM: DataCaptionExpression and DataCaptionFields change nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP9('ft'));
        Note(Observer, 'ff', RunP9('ff'));
        Note(Observer, 'opt', RunP9('opt'));
        Note(Observer, 'fresh', FreshP9());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP10(var P: TestPage "TP PF P10"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP10(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P10";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P10", Row);
        Result := ReadsP10(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP10(): Text
    var
        P: TestPage "TP PF P10";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P10");
        Result := 'open ' + ReadsP10(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP10(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP10(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP10(P);
        P.Close();
        exit(Result);
    end;

    // P: controls that are not Rec fields
    [Test]
    procedure P10_Reads()
    // CLAIM: controls that are not Rec fields change nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP10('ft'));
        Note(Observer, 'ff', RunP10('ff'));
        Note(Observer, 'opt', RunP10('opt'));
        Note(Observer, 'fresh', FreshP10());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP11(var P: TestPage "TP PF P11"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP11(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P11";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P11", Row);
        Result := ReadsP11(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP11(): Text
    var
        P: TestPage "TP PF P11";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P11");
        Result := 'open ' + ReadsP11(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP11(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP11(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP11(P);
        P.Close();
        exit(Result);
    end;

    // P: Visible = variable on field controls
    [Test]
    procedure P11_Reads()
    // CLAIM: hiding the controls of Flag and Opt with a Visible variable that stays false changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP11('ft'));
        Note(Observer, 'ff', RunP11('ff'));
        Note(Observer, 'opt', RunP11('opt'));
        Note(Observer, 'fresh', FreshP11());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP12(var P: TestPage "TP PF P12"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP12(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P12";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P12", Row);
        Result := ReadsP12(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP12(): Text
    var
        P: TestPage "TP PF P12";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P12");
        Result := 'open ' + ReadsP12(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP12(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP12(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP12(P);
        P.Close();
        exit(Result);
    end;

    // P: OnAfterGetRecord
    [Test]
    procedure P12_Reads()
    // CLAIM: an OnAfterGetRecord trigger changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP12('ft'));
        Note(Observer, 'ff', RunP12('ff'));
        Note(Observer, 'opt', RunP12('opt'));
        Note(Observer, 'fresh', FreshP12());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP12C(var P: TestPage "TP PF P12C"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP12C(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P12C";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P12C", Row);
        Result := ReadsP12C(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP12C(): Text
    var
        P: TestPage "TP PF P12C";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P12C");
        Result := 'open ' + ReadsP12C(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP12C(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP12C(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP12C(P);
        P.Close();
        exit(Result);
    end;

    // P: OnAfterGetCurrRecord
    [Test]
    procedure P12C_Reads()
    // CLAIM: an OnAfterGetCurrRecord trigger changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP12C('ft'));
        Note(Observer, 'ff', RunP12C('ff'));
        Note(Observer, 'opt', RunP12C('opt'));
        Note(Observer, 'fresh', FreshP12C());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP13(var P: TestPage "TP PF P13"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP13(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P13";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P13", Row);
        Result := ReadsP13(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP13(): Text
    var
        P: TestPage "TP PF P13";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P13");
        Result := 'open ' + ReadsP13(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP13(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP13(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP13(P);
        P.Close();
        exit(Result);
    end;

    // P: page extension adding Rec fields only
    [Test]
    procedure P13_Reads()
    // CLAIM: a page extension that adds a Rec field changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP13('ft'));
        Note(Observer, 'ff', RunP13('ff'));
        Note(Observer, 'opt', RunP13('opt'));
        Note(Observer, 'fresh', FreshP13());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP14(var P: TestPage "TP PF P14"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP14(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P14";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P14", Row);
        Result := ReadsP14(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP14(): Text
    var
        P: TestPage "TP PF P14";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P14");
        Result := 'open ' + ReadsP14(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP14(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP14(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP14(P);
        P.Close();
        exit(Result);
    end;

    // P: page extension with OnOpenPage
    [Test]
    procedure P14_Reads()
    // CLAIM: a page extension with an OnOpenPage trigger changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP14('ft'));
        Note(Observer, 'ff', RunP14('ff'));
        Note(Observer, 'opt', RunP14('opt'));
        Note(Observer, 'fresh', FreshP14());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP14R(var P: TestPage "TP PF P14R"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP14R(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P14R";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P14R", Row);
        Result := ReadsP14R(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP14R(): Text
    var
        P: TestPage "TP PF P14R";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P14R");
        Result := 'open ' + ReadsP14R(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP14R(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP14R(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP14R(P);
        P.Close();
        exit(Result);
    end;

    // P: page extension with OnAfterGetRecord
    [Test]
    procedure P14R_Reads()
    // CLAIM: a page extension with an OnAfterGetRecord trigger changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP14R('ft'));
        Note(Observer, 'ff', RunP14R('ff'));
        Note(Observer, 'opt', RunP14R('opt'));
        Note(Observer, 'fresh', FreshP14R());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure ReadsP15(var P: TestPage "TP PF P15"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP15(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P15";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P15", Row);
        Result := ReadsP15(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP15(): Text
    var
        P: TestPage "TP PF P15";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P15");
        Result := 'open ' + ReadsP15(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP15(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP15(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP15(P);
        P.Close();
        exit(Result);
    end;

    // P: editable List
    [Test]
    procedure P15_Reads()
    // CLAIM: an editable List changes nothing: a handed filter reads through TestPage.Filter.GetFilter as the stored number on Flag and Opt (Flag = true 1, Flag = false 0, Opt = Order 1) and as written on Tag, and the page walks the rows of the filter (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP15('ft'));
        Note(Observer, 'ff', RunP15('ff'));
        Note(Observer, 'opt', RunP15('opt'));
        Note(Observer, 'fresh', FreshP15());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,0,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,0,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,0,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=1,2,3,4,0, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=3,4,0, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=3,4,0, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,0,');
        Observer.Verify();
    end;

    local procedure ReadsPT(var P: TestPage "TP PF PT"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunPT(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF PT";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF PT", Row);
        Result := ReadsPT(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshPT(): Text
    var
        P: TestPage "TP PF PT";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF PT");
        Result := 'open ' + ReadsPT(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsPT(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsPT(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsPT(P);
        P.Close();
        exit(Result);
    end;

    // P: temporary source table, Editable=false
    [Test]
    procedure PT_Reads()
    // CLAIM: a page with a temporary source table (PT), run with a database record that carries a filter, reads the handed filter as on the baseline page and walks the database rows of that filter, not its own empty table; opened with no record it walks no rows (header facts 1 and 9).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunPT('ft'));
        Note(Observer, 'ff', RunPT('ff'));
        Note(Observer, 'opt', RunPT('opt'));
        Note(Observer, 'fn', RunPT('fn'));
        Note(Observer, 'fr', RunPT('fr'));
        Note(Observer, 'fresh', FreshPT());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('fn', 'flag=<>1 shown= opt= optc= tag= rows=1,3,');
        Observer.Expect('fr', 'flag=0..1 shown= opt= optc= tag= rows=1,2,3,4,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=none | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=none | again Shown <yes> flag= shown=1 opt= optc= tag= rows=none | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=none');
        Observer.Verify();
    end;

    local procedure ReadsP16(var P: TestPage "TP PF P16"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' shown=' + P.Filter.GetFilter(Shown) + ' opt=' + P.Filter.GetFilter(Opt) + ' optc=' + P.Filter.GetFilter(OptC) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunP16(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        P: TestPage "TP PF P16";
        Result: Text;
    begin
        Spec.Apply(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP PF P16", Row);
        Result := ReadsP16(P);
        P.Close();
        exit(Result);
    end;

    local procedure FreshP16(): Text
    var
        P: TestPage "TP PF P16";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P16");
        Result := 'open ' + ReadsP16(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | fresh Shown Yes ' + ReadsP16(P);
        P.Filter.SetFilter(Shown, 'Yes');
        Result += ' | again Shown Yes ' + ReadsP16(P);
        P.Filter.SetFilter(Flag, 'Yes');
        Result += ' | fresh Flag Yes ' + ReadsP16(P);
        P.Close();
        exit(Result);
    end;

    // P: mirrors Item Ledger Entries: P1 + P4 + P5 + P6 + P7 + P8 + P9 + P11 + P13
    [Test]
    procedure P16_Reads_Subscriber_Noop()
    // CLAIM: the page that combines the shapes of the issue's list (P16, rows in descending order) reads the handed filters as the baseline page when the OnOpenPage subscriber does nothing (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'ft', RunP16('ft'));
        Note(Observer, 'ff', RunP16('ff'));
        Note(Observer, 'opt', RunP16('opt'));
        Note(Observer, 'fresh', FreshP16());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=4,2,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=3,2,');
        Observer.Expect('fresh', 'open flag= shown= opt= optc= tag= rows=4,3,2,1, | fresh Shown <yes> flag= shown=<yes> opt= optc= tag= rows=4,3, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=4,3, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    // P: mirrors Item Ledger Entries: P1 + P4 + P5 + P6 + P7 + P8 + P9 + P11 + P13
    [Test]
    procedure P16_Reads_Subscriber_other()
    // CLAIM: on P16 a subscriber that sets a filter on another field adds it: Shown reads 1 next to the handed Flag (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('other');
        Note(Observer, 'ft', RunP16('ft'));
        Note(Observer, 'ff', RunP16('ff'));
        Note(Observer, 'opt', RunP16('opt'));
        Note(Observer, 'fresh', FreshP16());
        Observer.Expect('ft', 'flag=1 shown=1 opt= optc= tag=B2..D4 rows=4,');
        Observer.Expect('ff', 'flag=0 shown=1 opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown=1 opt=1 optc= tag=B2..D4 rows=3,');
        Observer.Expect('fresh', 'open flag= shown=1 opt= optc= tag= rows=4,3, | fresh Shown <yes> flag= shown=1 opt= optc= tag= rows=4,3, | again Shown <yes> flag= shown=1 opt= optc= tag= rows=4,3, | fresh Flag <yes> flag=<yes> shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    // P: mirrors Item Ledger Entries: P1 + P4 + P5 + P6 + P7 + P8 + P9 + P11 + P13
    [Test]
    procedure P16_Reads_Subscriber_same()
    // CLAIM: on P16 a subscriber that sets Flag = true wins over a handed Flag = false: Flag reads 1 and the page shows the rows of true (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('same');
        Note(Observer, 'ft', RunP16('ft'));
        Note(Observer, 'ff', RunP16('ff'));
        Note(Observer, 'opt', RunP16('opt'));
        Note(Observer, 'fresh', FreshP16());
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=4,2,');
        Observer.Expect('ff', 'flag=1 shown= opt= optc= tag=B2..D4 rows=4,2,');
        Observer.Expect('opt', 'flag=1 shown= opt=1 optc= tag=B2..D4 rows=2,');
        Observer.Expect('fresh', 'open flag=1 shown= opt= optc= tag= rows=4,2, | fresh Shown <yes> flag=1 shown=<yes> opt= optc= tag= rows=4, | again Shown <yes> flag=1 shown=1 opt= optc= tag= rows=4, | fresh Flag <yes> flag=1 shown=1 opt= optc= tag= rows=4,');
        Observer.Verify();
    end;

    local procedure OwnerRoute(Target: Text; Cell: Text; var P: TestPage "TP PF P0"; var Q: TestPage "TP PF P16"; var C: TestPage "TP PF Owner Card")
    begin
        Spec.SetRoute(Target, Cell);
        if Target = 'P16' then
            Q.Trap()
        else
            P.Trap();
        C.OpenView();
        C.ShowRows.Invoke();
    end;

    local procedure RouteOne(Target: Text; Cell: Text): Text
    var
        P: TestPage "TP PF P0";
        Q: TestPage "TP PF P16";
        C: TestPage "TP PF Owner Card";
        Result: Text;
    begin
        OwnerRoute(Target, Cell, P, Q, C);
        if Target = 'P16' then begin
            Result := ReadsP16(Q);
            Q.Close();
        end else begin
            Result := ReadsP0(P);
            P.Close();
        end;
        C.Close();
        exit(Result);
    end;

    [Test]
    procedure OwnerCardAction_TableProcedure_RunsList()
    // CLAIM: a Card action that calls a table procedure, which runs the list with a filtered record, reads on P0 and on P16 as the static Page.Run does (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'P0 ft', RouteOne('P0', 'ft'));
        Note(Observer, 'P0 ff', RouteOne('P0', 'ff'));
        Note(Observer, 'P0 opt', RouteOne('P0', 'opt'));
        Note(Observer, 'P16 ft', RouteOne('P16', 'ft'));
        Note(Observer, 'P16 ff', RouteOne('P16', 'ff'));
        Note(Observer, 'P16 opt', RouteOne('P16', 'opt'));
        Observer.Expect('P0 ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('P0 ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('P0 opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Expect('P16 ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=4,2,');
        Observer.Expect('P16 ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('P16 opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=3,2,');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalReadsP0(var P: TestPage "TP PF P0")
    begin
        HandlerResult := ReadsP0(P);
        P.OK().Invoke();
    end;

    local procedure ModalVariable(Cell: Text): Text
    var
        Row: Record "TP PF Row";
        ListPage: Page "TP PF P0";
    begin
        Spec.Apply(Row, Cell);
        ListPage.SetTableView(Row);
        HandlerResult := '';
        ListPage.RunModal();
        exit(HandlerResult);
    end;

    [Test]
    [HandlerFunctions('ModalReadsP0')]
    procedure RunModal_PageVariable_SetTableView()
    // CLAIM: RunModal of a page variable after SetTableView reads the filter of the view as a handed record does (header fact 5).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'ft', ModalVariable('ft'));
        Note(Observer, 'ff', ModalVariable('ff'));
        Note(Observer, 'opt', ModalVariable('opt'));
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Expect('ff', 'flag=0 shown= opt= optc= tag=B2..D4 rows=3,');
        Observer.Expect('opt', 'flag= shown= opt=1 optc= tag=B2..D4 rows=2,3,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalReadsP0')]
    procedure RunModal_Static_Handed()
    // CLAIM: Page.RunModal with a record reads the handed filter as Page.Run does (header fact 5).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP PF Row";
    begin
        Initialize();
        Spec.Apply(Row, 'ft');
        Page.RunModal(Page::"TP PF P0", Row);
        Note(Observer, 'ft', HandlerResult);
        Observer.Expect('ft', 'flag=1 shown= opt= optc= tag=B2..D4 rows=2,4,');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "TP PF P0"; Txt: Text)
    begin
        P.Filter.SetFilter(Flag, Txt);
    end;

    [Test]
    procedure OpenNew_List_FilterSteps()
    // CLAIM: TestPage.OpenNew on a List opens with no filter and all rows; SetFilter(Flag, 'Yes') reads the word and the same call again reads 1 (header fact 6).
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP PF P0";
    begin
        Initialize();
        P.OpenNew();
        Note(Observer, 'open', ReadsP0(P));
        if not TrySet(P, 'Yes') then
            Observer.ObserveError('set 1 error');
        Note(Observer, 'after set Yes', ReadsP0(P));
        if not TrySet(P, 'Yes') then
            Observer.ObserveError('set 2 error');
        Note(Observer, 'after set Yes again', ReadsP0(P));
        P.Close();
        Observer.Expect('open', 'flag= shown= opt= optc= tag= rows=1,2,3,4,');
        Observer.Expect('after set Yes', 'flag=<yes> shown= opt= optc= tag= rows=2,4,');
        Observer.Expect('after set Yes again', 'flag=1 shown= opt= optc= tag= rows=2,4,');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCardReads(var C: TestPage "TP PF Card"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.Filter.GetFilter(Flag) + ' id filter=' + C.Filter.GetFilter(Id);
    end;

    local procedure CardReads(var C: TestPage "TP PF Card"): Text
    var
        Result: Text;
    begin
        if TryCardReads(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCardNext(var C: TestPage "TP PF Card"; var Moved: Boolean)
    begin
        Moved := C.Next();
    end;

    [TryFunction]
    local procedure TryCardClose(var C: TestPage "TP PF Card")
    begin
        C.Close();
    end;

    [Test]
    procedure OpenNew_Card_FilterSteps()
    // CLAIM: TestPage.OpenNew on a Card shows a new row (Id 0), and the first SetFilter(Flag, 'Yes') moves it to the first row that matches (header fact 6).
    var
        Observer: Codeunit "Probe Observer";
        C: TestPage "TP PF Card";
    begin
        Initialize();
        C.OpenNew();
        Note(Observer, 'open', CardReads(C));
        C.Filter.SetFilter(Flag, 'Yes');
        Note(Observer, 'after set Yes', CardReads(C));
        C.Filter.SetFilter(Flag, 'Yes');
        Note(Observer, 'after set Yes again', CardReads(C));
        C.Close();
        Observer.Expect('open', 'id=0 flag= id filter=');
        Observer.Expect('after set Yes', 'id=2 flag=<yes> id filter=');
        Observer.Expect('after set Yes again', 'id=2 flag=1 id filter=');
        Observer.Verify();
    end;

    local procedure CardLands(StartId: Integer; Which: Text): Text
    var
        C: TestPage "TP PF Card";
        Result: Text;
        Moved: Boolean;
    begin
        C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + CardReads(C);
        case Which of
            'FlagTrue':
                C.FlagTrue.Invoke();
            'FlagTrueFindFirst':
                C.FlagTrueFindFirst.Invoke();
            'FlagTrueUpdate':
                C.FlagTrueUpdate.Invoke();
            'IdThree':
                C.IdThree.Invoke();
            'IdNine':
                C.IdNine.Invoke();
        end;
        Result += ' | after ' + CardReads(C);
        if not TryCardNext(C, Moved) then
            Result += ' | next error: ' + GetLastErrorText()
        else
            if Moved then
                Result += ' | next ' + CardReads(C)
            else
                Result += ' | next none';
        if not TryCardClose(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    [Test]
    procedure Card_ActionFiltersItsOwnRowAway()
    // CLAIM: after a Card action sets Rec.SetRange(Flag, true) on a Card positioned on a row with Flag = false, the Card shows the next row that matches (rows 1 and 2 land on 2, rows 3 and 4 on 4), the order of FindFirst and CurrPage.Update(false) changes nothing, and SetRange(Id, 9) over every row closes the Card (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'row 1, FlagTrue', CardLands(1, 'FlagTrue'));
        Note(Observer, 'row 1, FlagTrueFindFirst', CardLands(1, 'FlagTrueFindFirst'));
        Note(Observer, 'row 1, FlagTrueUpdate', CardLands(1, 'FlagTrueUpdate'));
        Note(Observer, 'row 2, FlagTrue', CardLands(2, 'FlagTrue'));
        Note(Observer, 'row 3, FlagTrue', CardLands(3, 'FlagTrue'));
        Note(Observer, 'row 4, FlagTrue', CardLands(4, 'FlagTrue'));
        Note(Observer, 'row 1, IdThree', CardLands(1, 'IdThree'));
        Note(Observer, 'row 4, IdThree', CardLands(4, 'IdThree'));
        Note(Observer, 'row 2, IdNine', CardLands(2, 'IdNine'));
        Observer.Expect('row 1, FlagTrue', 'start id=1 flag= id filter= | after id=2 flag=1 id filter= | next id=4 flag=1 id filter=');
        Observer.Expect('row 1, FlagTrueFindFirst', 'start id=1 flag= id filter= | after id=2 flag=1 id filter= | next id=4 flag=1 id filter=');
        Observer.Expect('row 1, FlagTrueUpdate', 'start id=1 flag= id filter= | after id=2 flag=1 id filter= | next id=4 flag=1 id filter=');
        Observer.Expect('row 2, FlagTrue', 'start id=2 flag= id filter= | after id=2 flag=1 id filter= | next id=4 flag=1 id filter=');
        Observer.Expect('row 3, FlagTrue', 'start id=3 flag= id filter= | after id=4 flag=1 id filter= | next none');
        Observer.Expect('row 4, FlagTrue', 'start id=4 flag= id filter= | after id=4 flag=1 id filter= | next none');
        Observer.Expect('row 1, IdThree', 'start id=1 flag= id filter= | after id=3 flag= id filter=3 | next none');
        Observer.Expect('row 4, IdThree', 'start id=4 flag= id filter= | after id=3 flag= id filter=3 | next none');
        Observer.Expect('row 2, IdNine', 'start id=2 flag= id filter= | after error: The TestPage is not open. | next error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure OptionForms_Handed()
    // CLAIM: on a handed Option filter, SetRange, SetFilter with %1, the member name, the index and the caption (Beta) all read 1, a range reads 0..1 and <> reads <>0 (header fact 8).
    var
        Observer: Codeunit "Probe Observer";
        Cells: Text;
        Cell: Text;
    begin
        Initialize();
        Cells := 'o1,o2,o3,c1,c2,c3,c4,c5,c6';
        foreach Cell in Cells.Split(',') do
            Note(Observer, Cell, RunP0(Cell));
        Observer.Expect('o1', 'flag= shown= opt=1 optc= tag= rows=2,3,');
        Observer.Expect('o2', 'flag= shown= opt=1 optc= tag= rows=2,3,');
        Observer.Expect('o3', 'flag= shown= opt=1 optc= tag= rows=2,3,');
        Observer.Expect('c1', 'flag= shown= opt= optc=1 tag= rows=2,3,');
        Observer.Expect('c2', 'flag= shown= opt= optc=1 tag= rows=2,3,');
        Observer.Expect('c3', 'flag= shown= opt= optc=1 tag= rows=2,3,');
        Observer.Expect('c4', 'flag= shown= opt= optc=1 tag= rows=2,3,');
        Observer.Expect('c5', 'flag= shown= opt= optc=0..1 tag= rows=1,2,3,4,');
        Observer.Expect('c6', 'flag= shown= opt= optc=<>0 tag= rows=2,3,');
        Observer.Verify();
    end;

    local procedure CapsSet(Txt: Text): Text
    var
        P: TestPage "TP PF P0";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP PF P0");
        P.Filter.SetFilter(OptC, Txt);
        Result := ReadsP0(P);
        P.Filter.SetFilter(OptC, Txt);
        Result += ' | again ' + ReadsP0(P);
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure OptionForms_TestPageSetFilter()
    // CLAIM: TestPage.Filter.SetFilter on an Option field with no filter yet applies the caption or the index and reads the caption (Beta) at once and 1 on the second call, Alpha|Beta, <>Alpha and Alpha..Beta read as in the header, and the member name (Second) is not applied and raises no error (header fact 8).
    var
        Observer: Codeunit "Probe Observer";
        Texts: Text;
        Txt: Text;
    begin
        Initialize();
        Texts := 'Beta,Second,1,Alpha|Beta,<>Alpha,Alpha..Beta';
        foreach Txt in Texts.Split(',') do
            Note(Observer, Txt, CapsSet(Txt));
        Observer.Expect('Beta', 'flag= shown= opt= optc=Beta tag= rows=2,3, | again flag= shown= opt= optc=1 tag= rows=2,3,');
        Observer.Expect('Second', 'flag= shown= opt= optc= tag= rows=1,2,3,4, | again flag= shown= opt= optc= tag= rows=1,2,3,4,');
        Observer.Expect('1', 'flag= shown= opt= optc=Beta tag= rows=2,3, | again flag= shown= opt= optc=1 tag= rows=2,3,');
        Observer.Expect('Alpha|Beta', 'flag= shown= opt= optc=Alpha|Beta tag= rows=1,2,3,4, | again flag= shown= opt= optc=Alpha|Beta tag= rows=1,2,3,4,');
        Observer.Expect('<>Alpha', 'flag= shown= opt= optc=<>0 tag= rows=2,3, | again flag= shown= opt= optc=<>0 tag= rows=2,3,');
        Observer.Expect('Alpha..Beta', 'flag= shown= opt= optc=0..1 tag= rows=1,2,3,4, | again flag= shown= opt= optc=0..1 tag= rows=1,2,3,4,');
        Observer.Verify();
    end;

    // PT (temporary source table) run with a database record that carries no filter at all.
    [Test]
    procedure PT_Reads_HandedNoFilter()
    // CLAIM: PT run with a database record that carries no filter walks rows 1 to 4, so it is the handed record, not a filter, that makes the page walk the database rows (header fact 9).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Spec.SetMode('');
        Note(Observer, 'empty', RunPT(''));
        Observer.Expect('empty', 'flag= shown= opt= optc= tag= rows=1,2,3,4,');
        Observer.Verify();
    end;
}
