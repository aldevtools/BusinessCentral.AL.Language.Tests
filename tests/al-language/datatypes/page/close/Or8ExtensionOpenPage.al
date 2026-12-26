// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 80524 (table), 80530 (log), 80540-80547 (pages), 80560-80567 (page extensions), 80536 (tests)
// local object: the pages and reports under test position Rec in their own OnOpenPage; the log codeunit is SingleInstance and used by one test codeunit
// Probe: al-runner issue 10012 (runner pull request 10212, round 8 cells); written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a Card and a List over PG OR8 Row (Id 1 B, 2 A, 3 A, 4 A, 5 B) in the primary key (Pk) or in the key (Grp, Id) set by SourceTableView (Sec),
//   whose start row is set by a page extension: Ext (the base page has no OnOpenPage; the extension's OnOpenPage leaves Rec on Id 99, Grp A, a row
//   nothing stores) and Both (the base OnOpenPage first leaves Rec on a missing start, Id 0 in Pk and (A, 0) in Sec, then the extension's OnOpenPage
//   replaces it by Id 99, Grp A). Each is opened by a TestPage (OpenView for a Card, OpenEdit for a List) and by RunModal with a modal handler;
//   a step reads the shown fields (peek), or moves with First or Last after reading, then closes. The table rows are logged after the close.
// Result (27.5, 28.5, 29.0 alike): the page shows an existing row, never the unstored start row, whether the start is set by the extension alone (Ext)
//   or by the base page first and the extension then (Both): the extension's start decides, the base start is never shown. Pk (start Id 99): row 5;
//   First moves to row 1, Last stays on row 5. Sec (start (A, 99) in the key (Grp, Id)): row 1 B; First moves to row 2 A, Last to row 5 B. The base
//   starts of Both (Id 0, which would show row 1 in Pk, and (A, 0), which would show row 2 in Sec) do not show. Card and List, the TestPage open and
//   the modal route show the same rows. No table row is inserted or changed in any step.
// BC versions: 27, 28, 29

codeunit 80530 "PG OR8 Ext Log"
{
    SingleInstance = true;

    var
        Observer: Codeunit "Probe Observer";
        ModeText: Text;

    procedure Add(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
    end;

    procedure Expect(Name: Text; Value: Text)
    begin
        Observer.Expect(Name, Value);
    end;

    procedure Verify()
    begin
        Observer.Verify();
    end;

    procedure SetMode(NewMode: Text)
    begin
        ModeText := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(ModeText);
    end;

    procedure Reset()
    begin
        Clear(ModeText);
    end;

    procedure Seed()
    var
        Row: Record "PG OR8 Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Id := i;
            if i in [2, 3, 4] then
                Row.Grp := 'A'
            else
                Row.Grp := 'B';
            Row.Descr := 'd' + Format(i);
            Row.Insert();
        end;
        Commit();
    end;

    procedure AddRows(Name: Text)
    var
        Row: Record "PG OR8 Row";
        s: Text;
    begin
        if Row.FindSet() then
            repeat
                s += Format(Row.Id) + '/' + Row.Grp + '/' + Row.Descr + ' ';
            until Row.Next() = 0;
        Add(Name, s);
    end;
}

page 80540 "PG OR8 Card Pk Ext"
{
    PageType = Card;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 80560 "PG OR8 Card Pk Ext X" extends "PG OR8 Card Pk Ext"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80541 "PG OR8 Card Pk Both"
{
    PageType = Card;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 0;
    end;
}

pageextension 80561 "PG OR8 Card Pk Both X" extends "PG OR8 Card Pk Both"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80542 "PG OR8 Card Sec Ext"
{
    PageType = Card;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Grp, Id);

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 80562 "PG OR8 Card Sec Ext X" extends "PG OR8 Card Sec Ext"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80543 "PG OR8 Card Sec Both"
{
    PageType = Card;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Grp, Id);

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 0;
        Rec.Grp := 'A';
    end;
}

pageextension 80563 "PG OR8 Card Sec Both X" extends "PG OR8 Card Sec Both"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80544 "PG OR8 List Pk Ext"
{
    PageType = List;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 80564 "PG OR8 List Pk Ext X" extends "PG OR8 List Pk Ext"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80545 "PG OR8 List Pk Both"
{
    PageType = List;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 0;
    end;
}

pageextension 80565 "PG OR8 List Pk Both X" extends "PG OR8 List Pk Both"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80546 "PG OR8 List Sec Ext"
{
    PageType = List;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Grp, Id);

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 80566 "PG OR8 List Sec Ext X" extends "PG OR8 List Sec Ext"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 80547 "PG OR8 List Sec Both"
{
    PageType = List;
    SourceTable = "PG OR8 Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting(Grp, Id);

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 0;
        Rec.Grp := 'A';
    end;
}

pageextension 80567 "PG OR8 List Sec Both X" extends "PG OR8 List Sec Both"
{
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

codeunit 80536 "PG OR8 Ext Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG OR8 Ext Log";

    [Test]
    procedure CardPkExt_Open_Peek()
    var
        P: TestPage "PG OR8 Card Pk Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardPkExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardPkExt')]
    procedure CardPkExt_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Pk Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardPkExt_Open_First()
    var
        P: TestPage "PG OR8 Card Pk Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardPkExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardPkExt')]
    procedure CardPkExt_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Pk Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardPkExt_Open_Last()
    var
        P: TestPage "PG OR8 Card Pk Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardPkExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardPkExt')]
    procedure CardPkExt_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Pk Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardPkBoth_Open_Peek()
    var
        P: TestPage "PG OR8 Card Pk Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardPkBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardPkBoth')]
    procedure CardPkBoth_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Pk Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardPkBoth_Open_First()
    var
        P: TestPage "PG OR8 Card Pk Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardPkBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardPkBoth')]
    procedure CardPkBoth_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Pk Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardPkBoth_Open_Last()
    var
        P: TestPage "PG OR8 Card Pk Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardPkBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardPkBoth')]
    procedure CardPkBoth_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Pk Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardSecExt_Open_Peek()
    var
        P: TestPage "PG OR8 Card Sec Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardSecExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardSecExt')]
    procedure CardSecExt_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Sec Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardSecExt_Open_First()
    var
        P: TestPage "PG OR8 Card Sec Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardSecExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardSecExt')]
    procedure CardSecExt_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Sec Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardSecExt_Open_Last()
    var
        P: TestPage "PG OR8 Card Sec Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardSecExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardSecExt')]
    procedure CardSecExt_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Sec Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardSecBoth_Open_Peek()
    var
        P: TestPage "PG OR8 Card Sec Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardSecBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardSecBoth')]
    procedure CardSecBoth_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Sec Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardSecBoth_Open_First()
    var
        P: TestPage "PG OR8 Card Sec Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardSecBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardSecBoth')]
    procedure CardSecBoth_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Sec Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure CardSecBoth_Open_Last()
    var
        P: TestPage "PG OR8 Card Sec Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardSecBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardSecBoth')]
    procedure CardSecBoth_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 Card Sec Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListPkExt_Open_Peek()
    var
        P: TestPage "PG OR8 List Pk Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListPkExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListPkExt')]
    procedure ListPkExt_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Pk Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListPkExt_Open_First()
    var
        P: TestPage "PG OR8 List Pk Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListPkExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListPkExt')]
    procedure ListPkExt_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Pk Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListPkExt_Open_Last()
    var
        P: TestPage "PG OR8 List Pk Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListPkExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListPkExt')]
    procedure ListPkExt_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Pk Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListPkBoth_Open_Peek()
    var
        P: TestPage "PG OR8 List Pk Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListPkBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListPkBoth')]
    procedure ListPkBoth_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Pk Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListPkBoth_Open_First()
    var
        P: TestPage "PG OR8 List Pk Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListPkBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListPkBoth')]
    procedure ListPkBoth_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Pk Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListPkBoth_Open_Last()
    var
        P: TestPage "PG OR8 List Pk Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListPkBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListPkBoth')]
    procedure ListPkBoth_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Pk Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListSecExt_Open_Peek()
    var
        P: TestPage "PG OR8 List Sec Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListSecExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListSecExt')]
    procedure ListSecExt_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Sec Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListSecExt_Open_First()
    var
        P: TestPage "PG OR8 List Sec Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListSecExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListSecExt')]
    procedure ListSecExt_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Sec Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListSecExt_Open_Last()
    var
        P: TestPage "PG OR8 List Sec Ext";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListSecExt(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListSecExt')]
    procedure ListSecExt_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Sec Ext")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListSecBoth_Open_Peek()
    var
        P: TestPage "PG OR8 List Sec Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListSecBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListSecBoth')]
    procedure ListSecBoth_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Sec Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListSecBoth_Open_First()
    var
        P: TestPage "PG OR8 List Sec Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListSecBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListSecBoth')]
    procedure ListSecBoth_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Sec Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    procedure ListSecBoth_Open_Last()
    var
        P: TestPage "PG OR8 List Sec Both";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListSecBoth(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListSecBoth')]
    procedure ListSecBoth_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Sec Both")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [ModalPageHandler]
    procedure HCardPkExt(var P: TestPage "PG OR8 Card Pk Ext")
    begin
        WalkCardPkExt(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardPkExt(var P: TestPage "PG OR8 Card Pk Ext")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HCardPkBoth(var P: TestPage "PG OR8 Card Pk Both")
    begin
        WalkCardPkBoth(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardPkBoth(var P: TestPage "PG OR8 Card Pk Both")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HCardSecExt(var P: TestPage "PG OR8 Card Sec Ext")
    begin
        WalkCardSecExt(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardSecExt(var P: TestPage "PG OR8 Card Sec Ext")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HCardSecBoth(var P: TestPage "PG OR8 Card Sec Both")
    begin
        WalkCardSecBoth(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardSecBoth(var P: TestPage "PG OR8 Card Sec Both")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HListPkExt(var P: TestPage "PG OR8 List Pk Ext")
    begin
        WalkListPkExt(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListPkExt(var P: TestPage "PG OR8 List Pk Ext")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HListPkBoth(var P: TestPage "PG OR8 List Pk Both")
    begin
        WalkListPkBoth(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListPkBoth(var P: TestPage "PG OR8 List Pk Both")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HListSecExt(var P: TestPage "PG OR8 List Sec Ext")
    begin
        WalkListSecExt(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListSecExt(var P: TestPage "PG OR8 List Sec Ext")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

    [ModalPageHandler]
    procedure HListSecBoth(var P: TestPage "PG OR8 List Sec Both")
    begin
        WalkListSecBoth(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListSecBoth(var P: TestPage "PG OR8 List Sec Both")
    begin
        Log.Add('id0', P.IdCtl.Value);
        Log.Add('grp0', P.GrpCtl.Value);
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('grp1', P.GrpCtl.Value);
        end;
    end;

}
