// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 56869 "LT AO TestPage Probes OpenNew"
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

    // ---- item 12: OpenNew on pages with OnFindRecord, table empty or not; xRec in OnNewRecord ----

    [Test]
    procedure FindList_OpenNew_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Find List";
    begin
        Clean();
        TP.OpenNew();
        Observer.Observe('log', Log.Take());
        TP.Close();
        Observer.Expect('log', 'new below=Yes x=0/ rec=0;');
        Observer.Verify();
    end;

    [Test]
    procedure FindList_OpenNew_WithRows()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Find List";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, '', '');
        TP.OpenNew();
        Observer.Observe('log', Log.Take());
        TP.Close();
        Observer.Expect('log', 'new below=Yes x=2/r2 rec=0;');
        Observer.Verify();
    end;

    [Test]
    procedure FindCard_OpenNew_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Find Card";
    begin
        Clean();
        TP.OpenNew();
        Observer.Observe('log', Log.Take());
        TP.Close();
        Observer.Expect('log', 'new below=Yes x=0/ rec=0;');
        Observer.Verify();
    end;

    [Test]
    procedure FindCard_OpenNew_WithRows()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Find Card";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, '', '');
        TP.OpenNew();
        Observer.Observe('log', Log.Take());
        TP.Close();
        Observer.Expect('log', 'new below=Yes x=2/r2 rec=0;');
        Observer.Verify();
    end;
}
