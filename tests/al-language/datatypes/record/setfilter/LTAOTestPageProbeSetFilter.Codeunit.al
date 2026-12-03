// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 56868 "LT AO TestPage Probe SetFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ReqMode: Text;

    local procedure Clean()
    var
        Row: Record "LT AO Row";
        Hdr: Record "LT AO Hdr";
        Line: Record "LT AO Line";
        Dep: Record "LT AO Dep Row";
        Log: Codeunit "LT AO Log";
    begin
        Row.DeleteAll();
        Hdr.DeleteAll();
        Line.DeleteAll();
        Dep.DeleteAll();
        Log.Take();
    end;

    local procedure AddRow(Id: Integer; F: Code[10]; Op: Text[30])
    var
        Row: Record "LT AO Row";
    begin
        Row.Id := Id;
        Row.F := F;
        Row.Name := 'r' + Format(Id);
        Row.Op := Op;
        Row.Insert();
    end;

    local procedure ListIds(var TP: TestPage "LT AO Row List"): Text
    var
        S: Text;
    begin
        if not TP.First() then
            exit('<none>');
        repeat
            S += TP.Id.Value() + ',';
        until not TP.Next();
        exit(S);
    end;

    // ---- item 15: TestFilter SetFilter(F, ' ') and SetFilter(F, '') after a filter; the same on a request page ----

    local procedure ListFilterReset(var Observer: Codeunit "Probe Observer"; Reset: Text)
    var
        TP: TestPage "LT AO Row List";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, 'A', '');
        AddRow(3, 'B', '');
        TP.OpenView();
        TP.Filter.SetFilter(F, 'A');
        Observer.Observe('a', ListIds(TP));
        TP.Filter.SetFilter(F, Reset);
        Observer.Observe('flt', '[' + TP.Filter.GetFilter(F) + ']');
        Observer.Observe('rows', ListIds(TP));
        TP.Close();
    end;

    [Test]
    procedure TestFilter_SetFilterSpace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListFilterReset(Observer, ' ');
        Observer.Expect('a', '2,');
        Observer.Expect('flt', '[]');
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilterEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListFilterReset(Observer, '');
        Observer.Expect('a', '2,');
        Observer.Expect('flt', '[]');
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RptHandler(var RP: TestRequestPage "LT AO Rpt")
    var
        Log: Codeunit "LT AO Log";
    begin
        RP.RowDI.SetFilter(F, 'A');
        RP.RowDI.SetFilter(F, ReqMode);
        Log.Add('rp=[' + RP.RowDI.GetFilter(F) + ']');
        RP.OK().Invoke();
    end;

    local procedure ReqFilterReset(var Observer: Codeunit "Probe Observer"; Reset: Text)
    var
        Log: Codeunit "LT AO Log";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, 'A', '');
        AddRow(3, 'B', '');
        Commit();
        ReqMode := Reset;
        Report.Run(Report::"LT AO Rpt");
        Observer.Observe('log', Log.Take());
    end;

    [Test]
    [HandlerFunctions('RptHandler')]
    procedure RequestPage_SetFilterSpace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ReqFilterReset(Observer, ' ');
        Observer.Expect('log', 'rp=[A];pre filter= count=3;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RptHandler')]
    procedure RequestPage_SetFilterEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ReqFilterReset(Observer, '');
        Observer.Expect('log', 'rp=[];pre filter= count=3;');
        Observer.Verify();
    end;

    // ---- writer SF (assumption testfilter-setfilter-empty-clears, request page): the filter 'A' alone, to compare with item 15 ----

    [RequestPageHandler]
    procedure SfRptHandlerOnlyA(var RP: TestRequestPage "LT AO Rpt")
    var
        Log: Codeunit "LT AO Log";
    begin
        RP.RowDI.SetFilter(F, 'A');
        Log.Add('rp=[' + RP.RowDI.GetFilter(F) + ']');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('SfRptHandlerOnlyA')]
    procedure SF_RequestPage_SetFilterOnly()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, 'A', '');
        AddRow(3, 'B', '');
        Commit();
        Report.Run(Report::"LT AO Rpt");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'rp=[A];pre filter=A count=1;');
        Observer.Verify();
    end;

    // The space form of item 15 with a second space: '  '.
    [Test]
    [HandlerFunctions('RptHandler')]
    procedure SF_RequestPage_SetFilterTwoSpaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ReqFilterReset(Observer, '  ');
        Observer.Expect('log', 'rp=[A];pre filter= count=3;');
        Observer.Verify();
    end;

    [Test]
    procedure SF_TestFilter_SetFilterTwoSpaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListFilterReset(Observer, '  ');
        Observer.Expect('a', '2,');
        Observer.Expect('flt', '[]');
        Observer.Expect('rows', '1,2,3,');
        Observer.Verify();
    end;
}
