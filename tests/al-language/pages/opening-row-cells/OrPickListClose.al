// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 78640 (table), 78643 (log), 78644 (try functions), 78645 (subscriber), 78662 (tests), 78680-78683 (pages)
// local object: the pages and reports under test position Rec in their own OnOpenPage; the log codeunits are SingleInstance and used by one test codeunit each
// Probe: al-runner issue 10012 (runner pull request 10212); written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a temporary List page over PG OR Row (rows 1 B, 2 A, 3 A, 4 A, 5 B copied in by SetRows) whose OnOpenPage marks the group A rows, clears the
//   filter and sets MarkedOnly, leaving Rec on the last marked row (row 4); four pages: Pick (no close code), PickQC (OnQueryClosePage logs the
//   close action and Rec), PickCP (OnClosePage logs Rec), PickEv (subscribers of OnQueryClosePageEvent and OnClosePageEvent log Rec). The
//   page is run in lookup mode (LookupMode(true)) or plain, with a modal handler that raises Error('stop') (err), moves with First and raises
//   (firsterr), reads the first field and raises (peekerr), presses OK (ok, peekok after a read, firstok after First) or Cancel (cancel).
//   After the run the test calls the page's own procedure CurrentId, GetRecord and SetSelectionFilter on the Page variable.
// Result (27.5, 28.5, 29.0 alike): the page opens on row 4, the last marked row; First moves to row 2. A handler error leaves RunModal raising the
//   error text; after it the page's close triggers have run (OnQueryClosePage with the close action LookupCancel in lookup mode and OK in plain
//   mode, OnClosePage, and the event subscribers), each on the row the page was on (row 4, or row 2 after First). After a handler error the
//   Page variable holds no row: CurrentId answers 0 and GetRecord gives a blank row (no error, answered true); after a normal close (OK or
//   Cancel) both answer the row the page closed on (4, or 2 after First). SetSelectionFilter leaves no row in every case.
// BC versions: 27, 28, 29

codeunit 78643 "PG OR Pick Log"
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

page 78680 "PG OR Pick"
{
    PageType = List;
    SourceTable = "PG OR Row";
    SourceTableTemporary = true;
    Editable = false;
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
        Rec.SetRange(Grp, 'A');
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
        Rec.SetRange(Grp);
        Rec.MarkedOnly(true);
    end;

    procedure SetRows(var Src: Record "PG OR Row")
    begin
        if Src.FindSet() then
            repeat
                Rec := Src;
                Rec.Insert();
            until Src.Next() = 0;
    end;

    procedure CurrentId(): Integer
    begin
        exit(Rec.Id);
    end;
}

page 78681 "PG OR Pick QC"
{
    PageType = List;
    SourceTable = "PG OR Row";
    SourceTableTemporary = true;
    Editable = false;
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
        Rec.SetRange(Grp, 'A');
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
        Rec.SetRange(Grp);
        Rec.MarkedOnly(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PG OR Pick Log";
    begin
        Log.Add('qc', Format(CloseAction) + '@' + Format(Rec.Id));
        exit(true);
    end;

    procedure SetRows(var Src: Record "PG OR Row")
    begin
        if Src.FindSet() then
            repeat
                Rec := Src;
                Rec.Insert();
            until Src.Next() = 0;
    end;

    procedure CurrentId(): Integer
    begin
        exit(Rec.Id);
    end;
}

page 78682 "PG OR Pick CP"
{
    PageType = List;
    SourceTable = "PG OR Row";
    SourceTableTemporary = true;
    Editable = false;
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
        Rec.SetRange(Grp, 'A');
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
        Rec.SetRange(Grp);
        Rec.MarkedOnly(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PG OR Pick Log";
    begin
        Log.Add('cp', Format(Rec.Id));
    end;

    procedure SetRows(var Src: Record "PG OR Row")
    begin
        if Src.FindSet() then
            repeat
                Rec := Src;
                Rec.Insert();
            until Src.Next() = 0;
    end;

    procedure CurrentId(): Integer
    begin
        exit(Rec.Id);
    end;
}

page 78683 "PG OR Pick Ev"
{
    PageType = List;
    SourceTable = "PG OR Row";
    SourceTableTemporary = true;
    Editable = false;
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
        Rec.SetRange(Grp, 'A');
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
        Rec.SetRange(Grp);
        Rec.MarkedOnly(true);
    end;

    procedure SetRows(var Src: Record "PG OR Row")
    begin
        if Src.FindSet() then
            repeat
                Rec := Src;
                Rec.Insert();
            until Src.Next() = 0;
    end;

    procedure CurrentId(): Integer
    begin
        exit(Rec.Id);
    end;
}

codeunit 78662 "PG OR Pick Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG OR Pick Log";
        Tr: Codeunit "PG OR Try";

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Firsterr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firsterr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Peekerr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekerr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Peekok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Firstok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '2');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '2');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Lookup_Cancel()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Plain_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPick')]
    procedure Pick_Plain_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPick(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPick(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPick(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('action', 'OK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('qc', 'LookupCancel@4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Firsterr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firsterr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('qc', 'LookupCancel@2');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Peekerr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekerr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('qc', 'LookupCancel@4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('qc', 'LookupOK@4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Peekok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('qc', 'LookupOK@4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Firstok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('qc', 'LookupOK@2');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '2');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '2');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Lookup_Cancel()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('qc', 'LookupCancel@4');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Plain_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('qc', 'OK@4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickQC')]
    procedure PickQC_Plain_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick QC";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickQC(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickQC(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickQC(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('qc', 'OK@4');
        Log.Expect('action', 'OK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('cp', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Firsterr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firsterr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('cp', '2');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Peekerr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekerr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('cp', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('cp', '4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Peekok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('cp', '4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Firstok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('cp', '2');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '2');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '2');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Lookup_Cancel()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('cp', '4');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Plain_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('cp', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickCP')]
    procedure PickCP_Plain_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick CP";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickCP(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickCP(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickCP(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('cp', '4');
        Log.Expect('action', 'OK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Firsterr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firsterr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('evqc', '2');
        Log.Expect('evcp', '2');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Peekerr()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekerr');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Peekok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peekok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('id0', '4');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Firstok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('firstok');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('first', 'Yes');
        Log.Expect('evqc', '2');
        Log.Expect('evcp', '2');
        Log.Expect('action', 'LookupOK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '2');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '2');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Lookup_Cancel()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Src.FindSet();
        Pick.SetRows(Src);
        Pick.LookupMode(true);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('action', 'LookupCancel');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Plain_Err()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('err');
        Src.FindSet();
        Pick.SetRows(Src);
        asserterror Pick.RunModal();
        Log.Err('run');
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('run', 'ERR[stop]');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '0');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '0');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HPickEv')]
    procedure PickEv_Plain_Ok()
    var
        Src: Record "PG OR Row";
        Row: Record "PG OR Row" temporary;
        Pick: Page "PG OR Pick Ev";
        Id: Integer;
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Src.FindSet();
        Pick.SetRows(Src);
        Log.Add('action', Format(Pick.RunModal()));
        Clear(Id);
        Log.Add('cur.ok', Format(Tr.CurrentIdPickEv(Pick, Id)));
        Log.Add('cur.id', Format(Id));
        Log.Err('cur');
        Log.Add('get.ok', Format(Tr.GetRecPickEv(Pick, Row)));
        Log.Add('get.id', Format(Row.Id));
        Log.Err('get');
        Clear(Row);
        Row.DeleteAll();
        Log.Add('sel.ok', Format(Tr.SelFilterPickEv(Pick, Row)));
        Log.Add('sel.count', Format(Row.Count()));
        Log.Err('sel');
        Log.Expect('evqc', '4');
        Log.Expect('evcp', '4');
        Log.Expect('action', 'OK');
        Log.Expect('cur.ok', 'Yes');
        Log.Expect('cur.id', '4');
        Log.Expect('cur', 'ERR[]');
        Log.Expect('get.ok', 'Yes');
        Log.Expect('get.id', '4');
        Log.Expect('get', 'ERR[]');
        Log.Expect('sel.ok', 'Yes');
        Log.Expect('sel.count', '0');
        Log.Expect('sel', 'ERR[];');
        Log.Verify();
    end;

    [ModalPageHandler]
    procedure HPick(var P: TestPage "PG OR Pick")
    begin
        if Log.Mode() in ['peekerr', 'peekok'] then
            Log.Add('id0', P.IdCtl.Value);
        if Log.Mode() in ['firsterr', 'firstok'] then
            Log.Add('first', Format(P.First()));
        if Log.Mode() in ['err', 'firsterr', 'peekerr'] then
            Error('stop');
        if Log.Mode() = 'cancel' then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HPickQC(var P: TestPage "PG OR Pick QC")
    begin
        if Log.Mode() in ['peekerr', 'peekok'] then
            Log.Add('id0', P.IdCtl.Value);
        if Log.Mode() in ['firsterr', 'firstok'] then
            Log.Add('first', Format(P.First()));
        if Log.Mode() in ['err', 'firsterr', 'peekerr'] then
            Error('stop');
        if Log.Mode() = 'cancel' then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HPickCP(var P: TestPage "PG OR Pick CP")
    begin
        if Log.Mode() in ['peekerr', 'peekok'] then
            Log.Add('id0', P.IdCtl.Value);
        if Log.Mode() in ['firsterr', 'firstok'] then
            Log.Add('first', Format(P.First()));
        if Log.Mode() in ['err', 'firsterr', 'peekerr'] then
            Error('stop');
        if Log.Mode() = 'cancel' then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HPickEv(var P: TestPage "PG OR Pick Ev")
    begin
        if Log.Mode() in ['peekerr', 'peekok'] then
            Log.Add('id0', P.IdCtl.Value);
        if Log.Mode() in ['firsterr', 'firstok'] then
            Log.Add('first', Format(P.First()));
        if Log.Mode() in ['err', 'firsterr', 'peekerr'] then
            Error('stop');
        if Log.Mode() = 'cancel' then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;
}

codeunit 78644 "PG OR Try"
{

    [TryFunction]
    procedure CurrentIdPick(var Pick: Page "PG OR Pick"; var Id: Integer)
    begin
        Id := Pick.CurrentId();
    end;

    [TryFunction]
    procedure GetRecPick(var Pick: Page "PG OR Pick"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.GetRecord(Row);
    end;

    [TryFunction]
    procedure SelFilterPick(var Pick: Page "PG OR Pick"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.SetSelectionFilter(Row);
    end;

    [TryFunction]
    procedure CurrentIdPickQC(var Pick: Page "PG OR Pick QC"; var Id: Integer)
    begin
        Id := Pick.CurrentId();
    end;

    [TryFunction]
    procedure GetRecPickQC(var Pick: Page "PG OR Pick QC"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.GetRecord(Row);
    end;

    [TryFunction]
    procedure SelFilterPickQC(var Pick: Page "PG OR Pick QC"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.SetSelectionFilter(Row);
    end;

    [TryFunction]
    procedure CurrentIdPickCP(var Pick: Page "PG OR Pick CP"; var Id: Integer)
    begin
        Id := Pick.CurrentId();
    end;

    [TryFunction]
    procedure GetRecPickCP(var Pick: Page "PG OR Pick CP"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.GetRecord(Row);
    end;

    [TryFunction]
    procedure SelFilterPickCP(var Pick: Page "PG OR Pick CP"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.SetSelectionFilter(Row);
    end;

    [TryFunction]
    procedure CurrentIdPickEv(var Pick: Page "PG OR Pick Ev"; var Id: Integer)
    begin
        Id := Pick.CurrentId();
    end;

    [TryFunction]
    procedure GetRecPickEv(var Pick: Page "PG OR Pick Ev"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.GetRecord(Row);
    end;

    [TryFunction]
    procedure SelFilterPickEv(var Pick: Page "PG OR Pick Ev"; var Row: Record "PG OR Row" temporary)
    begin
        Pick.SetSelectionFilter(Row);
    end;
}

codeunit 78645 "PG OR Ev Subs"
{
    EventSubscriberInstance = StaticAutomatic;

    [EventSubscriber(ObjectType::Page, Page::"PG OR Pick Ev", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var Rec: Record "PG OR Row"; var AllowClose: Boolean)
    var
        Log: Codeunit "PG OR Pick Log";
    begin
        Log.Add('evqc', Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG OR Pick Ev", 'OnClosePageEvent', '', false, false)]
    local procedure OnCP(var Rec: Record "PG OR Row")
    var
        Log: Codeunit "PG OR Pick Log";
    begin
        Log.Add('evcp', Format(Rec.Id));
    end;
}
