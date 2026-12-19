// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 80524 (table), 80525 (log), 80526-80527 (pages), 80528 (tests)
// local object: the pages and reports under test position Rec in their own OnOpenPage; the log codeunit is SingleInstance and used by one test codeunit
// Probe: al-runner issue 10012 (runner pull request 10212, round 8 cells); written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a List page over PG OR8 Row (Id 1 B, 2 A, 3 A, 4 A, 5 B; Descr d<Id>) whose OnOpenPage reads the stored row 3 (Rec.Get(3)) and then changes
//   a non-key value without saving it (Rec.Descr := 'unsaved'), so Rec has a stored key and a value the table does not hold. Db: the database
//   table; Temp: a temporary source whose OnOpenPage first inserts the five rows. Each is run by RunModal with a modal handler that does one of:
//   none (OK at once), peek (read the shown row, then OK), first / last (read, move with First or Last, read again, OK), firstgoto / lastgoto
//   (the same, then GoToKey(3) and read the row again), firstcancel / lastcancel (the move, then Cancel). Db also reads the stored row 3 in the
//   handler (stored0, stored1) after the open and after the move; the table rows are logged after the run.
// Result (27.5, 28.5, 29.0 alike): the modal List opens on the stored row 3 with its stored value and never shows the unsaved one: Db and Temp both
//   show row 3 with Descr d3 (not 'unsaved'). Db reads the stored row 3 as d3 in the handler after the open and after the move. First answers true and
//   lands on row 1 (d1), Last on row 5 (d5); GoToKey(3) after the move shows row 3 with d3 again. OK closes with LookupOK, Cancel with LookupCancel
//   (also after a move). No table row is inserted or changed, in any step, with OK or with Cancel.
// BC versions: 27, 28, 29

codeunit 80525 "PG OR8 Modal Log"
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

page 80526 "PG OR8 List Db"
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
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Get(3);
        Rec.Descr := 'unsaved';
    end;
}

page 80527 "PG OR8 List Temp"
{
    PageType = List;
    SourceTable = "PG OR8 Row";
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
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Add(1, 'B');
        Add(2, 'A');
        Add(3, 'A');
        Add(4, 'A');
        Add(5, 'B');
        Rec.Get(3);
        Rec.Descr := 'unsaved';
    end;

    local procedure Add(NewId: Integer; NewGrp: Code[10])
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.Grp := NewGrp;
        Rec.Descr := 'd' + Format(NewId);
        Rec.Insert();
    end;
}

codeunit 80528 "PG OR8 Modal List Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG OR8 Modal Log";

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('descr1', 'd1');
        Log.Expect('stored1', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('descr1', 'd5');
        Log.Expect('stored1', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_Firstgoto()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstgoto');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('descr1', 'd1');
        Log.Expect('stored1', 'd3');
        Log.Expect('goto', 'Yes');
        Log.Expect('id2', '3');
        Log.Expect('descr2', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_Lastgoto()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('lastgoto');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('descr1', 'd5');
        Log.Expect('stored1', 'd3');
        Log.Expect('goto', 'Yes');
        Log.Expect('id2', '3');
        Log.Expect('descr2', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_Firstcancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstcancel');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('descr1', 'd1');
        Log.Expect('stored1', 'd3');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HDb')]
    procedure ListDb_Modal_Lastcancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('lastcancel');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Db")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('stored0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('descr1', 'd5');
        Log.Expect('stored1', 'd3');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_None()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('none');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('descr1', 'd1');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('descr1', 'd5');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_Firstgoto()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstgoto');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('descr1', 'd1');
        Log.Expect('goto', 'Yes');
        Log.Expect('id2', '3');
        Log.Expect('descr2', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_Lastgoto()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('lastgoto');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('descr1', 'd5');
        Log.Expect('goto', 'Yes');
        Log.Expect('id2', '3');
        Log.Expect('descr2', 'd3');
        Log.Expect('action', 'LookupOK');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_Firstcancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstcancel');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '1');
        Log.Expect('descr1', 'd1');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HTemp')]
    procedure ListTemp_Modal_Lastcancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('lastcancel');
        Log.Add('action', Format(Page.RunModal(Page::"PG OR8 List Temp")));
        Log.AddRows('rows');
        Log.Expect('id0', '3');
        Log.Expect('descr0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '5');
        Log.Expect('descr1', 'd5');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [ModalPageHandler]
    procedure HDb(var P: TestPage "PG OR8 List Db")
    var
        M: Text;
    begin
        M := Log.Mode();
        if M <> 'none' then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('descr0', P.DescrCtl.Value);
            Stored('stored0');
        end;
        if M in ['first', 'firstgoto', 'firstcancel'] then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('descr1', P.DescrCtl.Value);
            Stored('stored1');
        end;
        if M in ['last', 'lastgoto', 'lastcancel'] then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('descr1', P.DescrCtl.Value);
            Stored('stored1');
        end;
        if M in ['firstgoto', 'lastgoto'] then begin
            Log.Add('goto', Format(P.GoToKey(3)));
            Log.Add('id2', P.IdCtl.Value);
            Log.Add('descr2', P.DescrCtl.Value);
        end;
        if M in ['firstcancel', 'lastcancel'] then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;

    local procedure Stored(Name: Text)
    var
        Row: Record "PG OR8 Row";
    begin
        Row.Get(3);
        Log.Add(Name, Row.Descr);
    end;

    [ModalPageHandler]
    procedure HTemp(var P: TestPage "PG OR8 List Temp")
    var
        M: Text;
    begin
        M := Log.Mode();
        if M <> 'none' then begin
            Log.Add('id0', P.IdCtl.Value);
            Log.Add('descr0', P.DescrCtl.Value);
        end;
        if M in ['first', 'firstgoto', 'firstcancel'] then begin
            Log.Add('first', Format(P.First()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('descr1', P.DescrCtl.Value);
        end;
        if M in ['last', 'lastgoto', 'lastcancel'] then begin
            Log.Add('last', Format(P.Last()));
            Log.Add('id1', P.IdCtl.Value);
            Log.Add('descr1', P.DescrCtl.Value);
        end;
        if M in ['firstgoto', 'lastgoto'] then begin
            Log.Add('goto', Format(P.GoToKey(3)));
            Log.Add('id2', P.IdCtl.Value);
            Log.Add('descr2', P.DescrCtl.Value);
        end;
        if M in ['firstcancel', 'lastcancel'] then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;

}
