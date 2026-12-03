// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 78640 (table), 78642 (log), 78661 (tests), 78670-78678 (pages)
// local object: the pages and reports under test position Rec in their own OnOpenPage; the log codeunits are SingleInstance and used by one test codeunit each
// Probe: al-runner issue 10012 (runner pull request 10212); written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: pages over PG OR Row (Id 1 B, 2 A, 3 A, 4 A, 5 B) whose OnOpenPage leaves Rec on a row nothing stores: Id 99 (or 0 / 1) with Grp A (or C)
//   that no row holds, never inserted. Card and List over the database table with the key (Grp, Id) set by SourceTableView (DbKey) or by
//   SetCurrentKey in OnOpenPage (DbSetKey), a Card in the primary key only (DbPkOnly), a Card with the start row (A, 0) (DbStartLow) and (C, 1)
//   (DbStartHigh), and a temporary Worksheet and a temporary List that insert rows 1 B, 2 A, 3 A, 4 C in OnOpenPage, set the key (Grp, Id)
//   and leave Rec on (A, 99). Each is opened by a TestPage (OpenView for a Card, OpenEdit for the others) and by RunModal with a modal handler.
//   A step does nothing (none), reads the shown fields (peek), or moves with First or Last (after reading), then closes (Close, or Cancel in the
//   handler). The table rows are logged after the close.
// Result (27.5, 28.5, 29.0 alike): every page opens and shows an existing row; the unstored start row is never shown and never written (no
//   insert, no change in any step). In the key (Grp, Id) the page shows the first row at or after the start (A, 99): row 1 B (B, 1);
//   the start (A, 0) shows row 2 A. The start (C, 1), after every row of the key, shows row 1 B on a TestPage open and row 5 B in the modal
//   route. In the primary key alone the start 99 shows row 5, the last row. First then answers true and moves to the first row of the key
//   (row 2 A in (Grp, Id), row 1 in the primary key; from the start (A, 0) it stays on row 2); Last moves to the last row of the key (row 5 B,
//   the temporary pages row 4 C). Same in the modal route, which also answers LookupCancel for Cancel.
// BC versions: 27, 28, 29

codeunit 78642 "PG OR Page Log"
{
    SingleInstance = true;

    var
        Observer: Codeunit "Probe Observer";
        ModeText: Text;

    procedure Add(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
    end;

    procedure Err(Name: Text)
    begin
        Observer.Observe(Name, 'ERR[' + GetLastErrorText() + ']');
        ClearLastError();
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
        Row: Record "PG OR Row";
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
        Row: Record "PG OR Row";
        s: Text;
    begin
        if Row.FindSet() then
            repeat
                s += Format(Row.Id) + '/' + Row.Grp + '/' + Row.Descr + ' ';
            until Row.Next() = 0;
        Add(Name, s);
    end;
}

page 78670 "PG OR Card DbKey"
{
    PageType = Card;
    SourceTable = "PG OR Row";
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
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 78671 "PG OR List DbKey"
{
    PageType = List;
    SourceTable = "PG OR Row";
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
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 78672 "PG OR Card DbSetKey"
{
    PageType = Card;
    SourceTable = "PG OR Row";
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
        Rec.SetCurrentKey(Grp, Id);
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 78673 "PG OR List DbSetKey"
{
    PageType = List;
    SourceTable = "PG OR Row";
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
        Rec.SetCurrentKey(Grp, Id);
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

page 78674 "PG OR Ws TempKey"
{
    PageType = Worksheet;
    SourceTable = "PG OR Row";
    SourceTableTemporary = true;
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
                Add(1, 'B');
        Add(2, 'A');
        Add(3, 'A');
        Add(4, 'C');
        Rec.SetCurrentKey(Grp, Id);
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;

    local procedure Add(NewId: Integer; NewGrp: Code[10])
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.Grp := NewGrp;
        Rec.Insert();
    end;}

page 78675 "PG OR List TempKey"
{
    PageType = List;
    SourceTable = "PG OR Row";
    SourceTableTemporary = true;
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
                Add(1, 'B');
        Add(2, 'A');
        Add(3, 'A');
        Add(4, 'C');
        Rec.SetCurrentKey(Grp, Id);
        Rec.Init();
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;

    local procedure Add(NewId: Integer; NewGrp: Code[10])
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.Grp := NewGrp;
        Rec.Insert();
    end;}

page 78676 "PG OR Card DbStartLow"
{
    PageType = Card;
    SourceTable = "PG OR Row";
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
        Rec.SetCurrentKey(Grp, Id);
        Rec.Init();
        Rec.Id := 0;
        Rec.Grp := 'A';
    end;
}

page 78677 "PG OR Card DbStartHigh"
{
    PageType = Card;
    SourceTable = "PG OR Row";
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
        Rec.SetCurrentKey(Grp, Id);
        Rec.Init();
        Rec.Id := 1;
        Rec.Grp := 'C';
    end;
}

page 78678 "PG OR Card DbPkOnly"
{
    PageType = Card;
    SourceTable = "PG OR Row";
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
        Rec.Id := 99;
        Rec.Grp := 'A';
    end;
}

codeunit 78661 "PG OR Page Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG OR Page Log";

    [Test]
    procedure CardDbKey_Open_None()
    var
        P: TestPage "PG OR Card DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenView();
        WalkCardDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbKey')]
    procedure CardDbKey_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbKey")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbKey_Open_Peek()
    var
        P: TestPage "PG OR Card DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbKey')]
    procedure CardDbKey_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbKey_Open_First()
    var
        P: TestPage "PG OR Card DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbKey')]
    procedure CardDbKey_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbKey_Open_Last()
    var
        P: TestPage "PG OR Card DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbKey')]
    procedure CardDbKey_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbKey_Open_None()
    var
        P: TestPage "PG OR List DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenEdit();
        WalkListDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbKey')]
    procedure ListDbKey_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbKey")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbKey_Open_Peek()
    var
        P: TestPage "PG OR List DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbKey')]
    procedure ListDbKey_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbKey_Open_First()
    var
        P: TestPage "PG OR List DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbKey')]
    procedure ListDbKey_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbKey_Open_Last()
    var
        P: TestPage "PG OR List DbKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListDbKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbKey')]
    procedure ListDbKey_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbSetKey_Open_None()
    var
        P: TestPage "PG OR Card DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenView();
        WalkCardDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbSetKey')]
    procedure CardDbSetKey_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbSetKey_Open_Peek()
    var
        P: TestPage "PG OR Card DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbSetKey')]
    procedure CardDbSetKey_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbSetKey_Open_First()
    var
        P: TestPage "PG OR Card DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbSetKey')]
    procedure CardDbSetKey_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbSetKey_Open_Last()
    var
        P: TestPage "PG OR Card DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbSetKey')]
    procedure CardDbSetKey_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbSetKey_Open_None()
    var
        P: TestPage "PG OR List DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenEdit();
        WalkListDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbSetKey')]
    procedure ListDbSetKey_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbSetKey_Open_Peek()
    var
        P: TestPage "PG OR List DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbSetKey')]
    procedure ListDbSetKey_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbSetKey_Open_First()
    var
        P: TestPage "PG OR List DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbSetKey')]
    procedure ListDbSetKey_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListDbSetKey_Open_Last()
    var
        P: TestPage "PG OR List DbSetKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListDbSetKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListDbSetKey')]
    procedure ListDbSetKey_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List DbSetKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure WsTempKey_Open_None()
    var
        P: TestPage "PG OR Ws TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenEdit();
        WalkWsTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HWsTempKey')]
    procedure WsTempKey_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Ws TempKey")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure WsTempKey_Open_Peek()
    var
        P: TestPage "PG OR Ws TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkWsTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HWsTempKey')]
    procedure WsTempKey_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Ws TempKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure WsTempKey_Open_First()
    var
        P: TestPage "PG OR Ws TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkWsTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HWsTempKey')]
    procedure WsTempKey_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Ws TempKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure WsTempKey_Open_Last()
    var
        P: TestPage "PG OR Ws TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkWsTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'C');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HWsTempKey')]
    procedure WsTempKey_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Ws TempKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'C');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListTempKey_Open_None()
    var
        P: TestPage "PG OR List TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenEdit();
        WalkListTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListTempKey')]
    procedure ListTempKey_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List TempKey")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListTempKey_Open_Peek()
    var
        P: TestPage "PG OR List TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenEdit();
        WalkListTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListTempKey')]
    procedure ListTempKey_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List TempKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListTempKey_Open_First()
    var
        P: TestPage "PG OR List TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenEdit();
        WalkListTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListTempKey')]
    procedure ListTempKey_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List TempKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure ListTempKey_Open_Last()
    var
        P: TestPage "PG OR List TempKey";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenEdit();
        WalkListTempKey(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'C');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HListTempKey')]
    procedure ListTempKey_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR List TempKey")));
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'C');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartLow_Open_None()
    var
        P: TestPage "PG OR Card DbStartLow";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenView();
        WalkCardDbStartLow(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartLow')]
    procedure CardDbStartLow_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartLow")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartLow_Open_Peek()
    var
        P: TestPage "PG OR Card DbStartLow";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardDbStartLow(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartLow')]
    procedure CardDbStartLow_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartLow")));
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartLow_Open_First()
    var
        P: TestPage "PG OR Card DbStartLow";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardDbStartLow(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartLow')]
    procedure CardDbStartLow_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartLow")));
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartLow_Open_Last()
    var
        P: TestPage "PG OR Card DbStartLow";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardDbStartLow(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartLow')]
    procedure CardDbStartLow_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartLow")));
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartHigh_Open_None()
    var
        P: TestPage "PG OR Card DbStartHigh";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenView();
        WalkCardDbStartHigh(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartHigh')]
    procedure CardDbStartHigh_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartHigh")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartHigh_Open_Peek()
    var
        P: TestPage "PG OR Card DbStartHigh";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardDbStartHigh(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartHigh')]
    procedure CardDbStartHigh_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartHigh")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartHigh_Open_First()
    var
        P: TestPage "PG OR Card DbStartHigh";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardDbStartHigh(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartHigh')]
    procedure CardDbStartHigh_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartHigh")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbStartHigh_Open_Last()
    var
        P: TestPage "PG OR Card DbStartHigh";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardDbStartHigh(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '1');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbStartHigh')]
    procedure CardDbStartHigh_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbStartHigh")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbPkOnly_Open_None()
    var
        P: TestPage "PG OR Card DbPkOnly";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        P.OpenView();
        WalkCardDbPkOnly(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbPkOnly')]
    procedure CardDbPkOnly_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbPkOnly")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbPkOnly_Open_Peek()
    var
        P: TestPage "PG OR Card DbPkOnly";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        P.OpenView();
        WalkCardDbPkOnly(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbPkOnly')]
    procedure CardDbPkOnly_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbPkOnly")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbPkOnly_Open_First()
    var
        P: TestPage "PG OR Card DbPkOnly";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        P.OpenView();
        WalkCardDbPkOnly(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbPkOnly')]
    procedure CardDbPkOnly_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbPkOnly")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    procedure CardDbPkOnly_Open_Last()
    var
        P: TestPage "PG OR Card DbPkOnly";
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        P.OpenView();
        WalkCardDbPkOnly(P);
        P.Close();
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardDbPkOnly')]
    procedure CardDbPkOnly_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR Card DbPkOnly")));
        Log.AddRows('rows');
        Log.Expect('id0', '5');
        Log.Expect('grp0', 'B');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('grp1', 'B');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [ModalPageHandler]
    procedure HCardDbKey(var P: TestPage "PG OR Card DbKey")
    begin
        WalkCardDbKey(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardDbKey(var P: TestPage "PG OR Card DbKey")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HListDbKey(var P: TestPage "PG OR List DbKey")
    begin
        WalkListDbKey(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListDbKey(var P: TestPage "PG OR List DbKey")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HCardDbSetKey(var P: TestPage "PG OR Card DbSetKey")
    begin
        WalkCardDbSetKey(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardDbSetKey(var P: TestPage "PG OR Card DbSetKey")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HListDbSetKey(var P: TestPage "PG OR List DbSetKey")
    begin
        WalkListDbSetKey(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListDbSetKey(var P: TestPage "PG OR List DbSetKey")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HWsTempKey(var P: TestPage "PG OR Ws TempKey")
    begin
        WalkWsTempKey(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkWsTempKey(var P: TestPage "PG OR Ws TempKey")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HListTempKey(var P: TestPage "PG OR List TempKey")
    begin
        WalkListTempKey(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkListTempKey(var P: TestPage "PG OR List TempKey")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HCardDbStartLow(var P: TestPage "PG OR Card DbStartLow")
    begin
        WalkCardDbStartLow(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardDbStartLow(var P: TestPage "PG OR Card DbStartLow")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HCardDbStartHigh(var P: TestPage "PG OR Card DbStartHigh")
    begin
        WalkCardDbStartHigh(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardDbStartHigh(var P: TestPage "PG OR Card DbStartHigh")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
    procedure HCardDbPkOnly(var P: TestPage "PG OR Card DbPkOnly")
    begin
        WalkCardDbPkOnly(P);
        P.Cancel().Invoke();
    end;

    local procedure WalkCardDbPkOnly(var P: TestPage "PG OR Card DbPkOnly")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('grp0', P.GrpCtl.Value);
        end;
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
