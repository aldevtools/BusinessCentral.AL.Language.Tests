// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 78640 (table), 78641 (log), 78650-78654 (reports), 78660 (tests)
// local object: the pages and reports under test position Rec in their own OnOpenPage; the log codeunits are SingleInstance and used by one test codeunit each
// Probe: al-runner issue 10012 (runner pull request 10212); written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a report whose request page has a SourceTable (Rec of table PG OR Row: Id 1 B, 2 A, 3 A, 4 A, 5 B; Descr d<Id>) and whose OnOpenPage leaves
//   Rec on a row the stored table does not hold as it is: Changed (Get(3), then Descr changed without Modify), NoRow (Id 99, nothing stored under
//   it), NoRowLow (Id 0), Stored (Get(3), no change), Filtered (SetRange(Grp, 'A'), Get(4)). The handler does one of: ok (OK only), peek (read the
//   fields, then OK), first / last (read the fields, move, read them again, OK), cancel. OnPreReport logs Rec; the table rows are logged after the run.
// Result (27.5, 28.5, 29.0 alike): the request page opens in every shape and runs no code of its own besides OnOpenPage. It shows a stored row, never
//   the unsaved one: Changed shows row 3 with Descr d3 (the unsaved value is gone, OnPreReport reads 3/d3); NoRow (Id 99, above every row) shows
//   row 5, NoRowLow (Id 0) shows row 1. First moves to row 1 and Last to row 5 from every start row (Filtered: First row 2, Last row 4 inside
//   the filter, start row 4). OnPreReport reads the row the handler left on. No table row is inserted or changed in any shape, with OK, with a
//   move, or after Cancel (Cancel: OnPreReport does not run).
// BC versions: 27, 28, 29

table 78640 "PG OR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Descr; Text[50]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp, Id) { }
    }
}

codeunit 78641 "PG OR Req Log"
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

report 78650 "PG OR Req Changed"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get(3);
            Rec.Descr := 'unsaved';
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR Req Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Descr);
    end;
}

report 78651 "PG OR Req NoRow"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Id := 99;
            Rec.Descr := 'nostored';
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR Req Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Descr);
    end;
}

report 78652 "PG OR Req Stored"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get(3);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR Req Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Descr);
    end;
}

report 78653 "PG OR Req NoRowLow"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Id := 0;
            Rec.Descr := 'nostored';
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR Req Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Descr);
    end;
}

report 78654 "PG OR Req Filtered"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.SetRange(Grp, 'A');
            Rec.Get(4);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR Req Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Descr);
    end;
}

codeunit 78660 "PG OR Request Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG OR Req Log";

    [Test]
    [HandlerFunctions('HChanged')]
    procedure Req_Changed_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR Req Changed", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '3/d3');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HChanged')]
    procedure Req_Changed_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR Req Changed", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '3');
        Log.Expect('rp.descr0', 'd3');
        Log.Expect('pre', '3/d3');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HChanged')]
    procedure Req_Changed_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR Req Changed", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '3');
        Log.Expect('rp.descr0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('rp.id1', '1');
        Log.Expect('rp.descr1', 'd1');
        Log.Expect('pre', '1/d1');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HChanged')]
    procedure Req_Changed_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR Req Changed", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '3');
        Log.Expect('rp.descr0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('rp.id1', '5');
        Log.Expect('rp.descr1', 'd5');
        Log.Expect('pre', '5/d5');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HChanged')]
    procedure Req_Changed_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR Req Changed", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRow')]
    procedure Req_NoRow_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR Req NoRow", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '5/d5');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRow')]
    procedure Req_NoRow_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR Req NoRow", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '5');
        Log.Expect('rp.descr0', 'd5');
        Log.Expect('pre', '5/d5');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRow')]
    procedure Req_NoRow_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR Req NoRow", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '5');
        Log.Expect('rp.descr0', 'd5');
        Log.Expect('first', 'Yes');
        Log.Expect('rp.id1', '1');
        Log.Expect('rp.descr1', 'd1');
        Log.Expect('pre', '1/d1');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRow')]
    procedure Req_NoRow_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR Req NoRow", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '5');
        Log.Expect('rp.descr0', 'd5');
        Log.Expect('last', 'Yes');
        Log.Expect('rp.id1', '5');
        Log.Expect('rp.descr1', 'd5');
        Log.Expect('pre', '5/d5');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRow')]
    procedure Req_NoRow_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR Req NoRow", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HStored')]
    procedure Req_Stored_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR Req Stored", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '3/d3');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HStored')]
    procedure Req_Stored_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR Req Stored", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '3');
        Log.Expect('rp.descr0', 'd3');
        Log.Expect('pre', '3/d3');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HStored')]
    procedure Req_Stored_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR Req Stored", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '3');
        Log.Expect('rp.descr0', 'd3');
        Log.Expect('first', 'Yes');
        Log.Expect('rp.id1', '1');
        Log.Expect('rp.descr1', 'd1');
        Log.Expect('pre', '1/d1');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HStored')]
    procedure Req_Stored_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR Req Stored", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '3');
        Log.Expect('rp.descr0', 'd3');
        Log.Expect('last', 'Yes');
        Log.Expect('rp.id1', '5');
        Log.Expect('rp.descr1', 'd5');
        Log.Expect('pre', '5/d5');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HStored')]
    procedure Req_Stored_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR Req Stored", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRowLow')]
    procedure Req_NoRowLow_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR Req NoRowLow", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '1/d1');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRowLow')]
    procedure Req_NoRowLow_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR Req NoRowLow", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '1');
        Log.Expect('rp.descr0', 'd1');
        Log.Expect('pre', '1/d1');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRowLow')]
    procedure Req_NoRowLow_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR Req NoRowLow", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '1');
        Log.Expect('rp.descr0', 'd1');
        Log.Expect('first', 'Yes');
        Log.Expect('rp.id1', '1');
        Log.Expect('rp.descr1', 'd1');
        Log.Expect('pre', '1/d1');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRowLow')]
    procedure Req_NoRowLow_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR Req NoRowLow", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '1');
        Log.Expect('rp.descr0', 'd1');
        Log.Expect('last', 'Yes');
        Log.Expect('rp.id1', '5');
        Log.Expect('rp.descr1', 'd5');
        Log.Expect('pre', '5/d5');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HNoRowLow')]
    procedure Req_NoRowLow_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR Req NoRowLow", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HFiltered')]
    procedure Req_Filtered_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR Req Filtered", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '4/d4');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HFiltered')]
    procedure Req_Filtered_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR Req Filtered", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '4');
        Log.Expect('rp.descr0', 'd4');
        Log.Expect('pre', '4/d4');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HFiltered')]
    procedure Req_Filtered_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR Req Filtered", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '4');
        Log.Expect('rp.descr0', 'd4');
        Log.Expect('first', 'Yes');
        Log.Expect('rp.id1', '2');
        Log.Expect('rp.descr1', 'd2');
        Log.Expect('pre', '2/d2');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HFiltered')]
    procedure Req_Filtered_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR Req Filtered", true, false);
        Log.AddRows('rows');
        Log.Expect('rp.id0', '4');
        Log.Expect('rp.descr0', 'd4');
        Log.Expect('last', 'Yes');
        Log.Expect('rp.id1', '4');
        Log.Expect('rp.descr1', 'd4');
        Log.Expect('pre', '4/d4');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HFiltered')]
    procedure Req_Filtered_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR Req Filtered", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ;');
        Log.Verify();
    end;

    [RequestPageHandler]
    procedure HChanged(var RP: TestRequestPage "PG OR Req Changed")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('rp.id0', RP.IdCtl.Value);
            Log.Add('rp.descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HNoRow(var RP: TestRequestPage "PG OR Req NoRow")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('rp.id0', RP.IdCtl.Value);
            Log.Add('rp.descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HStored(var RP: TestRequestPage "PG OR Req Stored")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('rp.id0', RP.IdCtl.Value);
            Log.Add('rp.descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HNoRowLow(var RP: TestRequestPage "PG OR Req NoRowLow")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('rp.id0', RP.IdCtl.Value);
            Log.Add('rp.descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HFiltered(var RP: TestRequestPage "PG OR Req Filtered")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('rp.id0', RP.IdCtl.Value);
            Log.Add('rp.descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('rp.id1', RP.IdCtl.Value);
            Log.Add('rp.descr1', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;
}
