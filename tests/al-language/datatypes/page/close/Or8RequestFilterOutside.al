// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onopenpage
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 80524 (table), 80529 (log), 80532-80534 (reports), 80535 (tests)
// local object: the pages and reports under test position Rec in their own OnOpenPage; the log codeunit is SingleInstance and used by one test codeunit
// Probe: al-runner issue 10012 (runner pull request 10212, round 8 cells); written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a report whose request page has SourceTable PG OR8 Row (Id 1 B, 2 A, 3 A, 4 A, 5 B; Descr d<Id>) and whose OnOpenPage sets the filter
//   Grp = 'A' and leaves Rec on a row outside it: OutLow (Get(1), Grp B, before the rows of the filter), OutHigh (Get(5), Grp B, after them) and
//   OutMissing (Init, Id 99, Grp B, nothing stored under it). The handler does one of: ok (OK only), peek (read the fields, then OK), first / last
//   (read, move, read again, OK), cancel. OnPreReport logs Rec and its Grp filter; the table rows are logged after the run.
// Result (27.5, 28.5, 29.0 alike): the request page opens in the filter Grp = 'A' and shows a row inside it, never the start row outside it. OutLow
//   (start row 1) shows row 2, the first row of the filter; OutHigh (start row 5) and OutMissing (Id 99, Grp B) show row 4, the last row of the filter.
//   First answers true and moves to row 2 (from row 2 it stays), Last to row 4. OnPreReport reads the row the handler left on (peek and OK: the opening
//   row; First: row 2; Last: row 4) and the filter Grp = A. Cancel: OnPreReport does not run. No table row is inserted or changed in any step.
// BC versions: 27, 28, 29

codeunit 80529 "PG OR8 Request Log"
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

report 80532 "PG OR8 Req OutLow"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR8 Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.SetRange(Grp, 'A');
            Rec.Get(1);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR8 Request Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Grp + '/' + Rec.Descr);
        Log.Add('prefilter', Rec.GetFilter(Grp));
    end;
}

report 80533 "PG OR8 Req OutHigh"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR8 Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.SetRange(Grp, 'A');
            Rec.Get(5);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR8 Request Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Grp + '/' + Rec.Descr);
        Log.Add('prefilter', Rec.GetFilter(Grp));
    end;
}

report 80534 "PG OR8 Req OutMissing"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "PG OR8 Row";

        layout
        {
            area(Content)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(GrpCtl; Rec.Grp) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.SetRange(Grp, 'A');
            Rec.Init();
            Rec.Id := 99;
            Rec.Grp := 'B';
            Rec.Descr := 'nostored';
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "PG OR8 Request Log";
    begin
        Log.Add('pre', Format(Rec.Id) + '/' + Rec.Grp + '/' + Rec.Descr);
        Log.Add('prefilter', Rec.GetFilter(Grp));
    end;
}

codeunit 80535 "PG OR8 Request Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG OR8 Request Log";

    [Test]
    [HandlerFunctions('HOutLow')]
    procedure Req_OutLow_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR8 Req OutLow", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '2/A/d2');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutLow')]
    procedure Req_OutLow_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR8 Req OutLow", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd2');
        Log.Expect('pre', '2/A/d2');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutLow')]
    procedure Req_OutLow_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR8 Req OutLow", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd2');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('pre', '2/A/d2');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutLow')]
    procedure Req_OutLow_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR8 Req OutLow", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '2');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd2');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'A');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutLow')]
    procedure Req_OutLow_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR8 Req OutLow", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutHigh')]
    procedure Req_OutHigh_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR8 Req OutHigh", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutHigh')]
    procedure Req_OutHigh_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR8 Req OutHigh", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '4');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd4');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutHigh')]
    procedure Req_OutHigh_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR8 Req OutHigh", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '4');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd4');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('pre', '2/A/d2');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutHigh')]
    procedure Req_OutHigh_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR8 Req OutHigh", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '4');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd4');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'A');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutHigh')]
    procedure Req_OutHigh_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR8 Req OutHigh", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutMissing')]
    procedure Req_OutMissing_Ok()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('ok');
        Report.RunModal(Report::"PG OR8 Req OutMissing", true, false);
        Log.AddRows('rows');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutMissing')]
    procedure Req_OutMissing_Peek()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('peek');
        Report.RunModal(Report::"PG OR8 Req OutMissing", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '4');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd4');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutMissing')]
    procedure Req_OutMissing_First()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('first');
        Report.RunModal(Report::"PG OR8 Req OutMissing", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '4');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd4');
        Log.Expect('first', 'Yes');
        Log.Expect('id1', '2');
        Log.Expect('grp1', 'A');
        Log.Expect('pre', '2/A/d2');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutMissing')]
    procedure Req_OutMissing_Last()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('last');
        Report.RunModal(Report::"PG OR8 Req OutMissing", true, false);
        Log.AddRows('rows');
        Log.Expect('id0', '4');
        Log.Expect('grp0', 'A');
        Log.Expect('descr0', 'd4');
        Log.Expect('last', 'Yes');
        Log.Expect('id1', '4');
        Log.Expect('grp1', 'A');
        Log.Expect('pre', '4/A/d4');
        Log.Expect('prefilter', 'A');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [Test]
    [HandlerFunctions('HOutMissing')]
    procedure Req_OutMissing_Cancel()
    begin
        Log.Reset();
        Log.Seed();
        Log.SetMode('cancel');
        Report.RunModal(Report::"PG OR8 Req OutMissing", true, false);
        Log.AddRows('rows');
        Log.Expect('rows', '1/B/d1 2/A/d2 3/A/d3 4/A/d4 5/B/d5 ');
        Log.Verify();
    end;

    [RequestPageHandler]
    procedure HOutLow(var RP: TestRequestPage "PG OR8 Req OutLow")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', RP.IdCtl.Value);
            Log.Add('grp0', RP.GrpCtl.Value);
            Log.Add('descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('id1', RP.IdCtl.Value);
            Log.Add('grp1', RP.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('id1', RP.IdCtl.Value);
            Log.Add('grp1', RP.GrpCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HOutHigh(var RP: TestRequestPage "PG OR8 Req OutHigh")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', RP.IdCtl.Value);
            Log.Add('grp0', RP.GrpCtl.Value);
            Log.Add('descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('id1', RP.IdCtl.Value);
            Log.Add('grp1', RP.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('id1', RP.IdCtl.Value);
            Log.Add('grp1', RP.GrpCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HOutMissing(var RP: TestRequestPage "PG OR8 Req OutMissing")
    begin
        if Log.Mode() in ['peek', 'first', 'last'] then begin
            Log.Add('id0', RP.IdCtl.Value);
            Log.Add('grp0', RP.GrpCtl.Value);
            Log.Add('descr0', RP.DescrCtl.Value);
        end;
        if Log.Mode() = 'first' then begin
            Log.Add('first', Format(RP.First()));
            Log.Add('id1', RP.IdCtl.Value);
            Log.Add('grp1', RP.GrpCtl.Value);
        end;
        if Log.Mode() = 'last' then begin
            Log.Add('last', Format(RP.Last()));
            Log.Add('id1', RP.IdCtl.Value);
            Log.Add('grp1', RP.GrpCtl.Value);
        end;
        if Log.Mode() = 'cancel' then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

}
