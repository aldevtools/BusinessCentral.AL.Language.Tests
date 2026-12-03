// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 56873 "LT AO TestPage Pro RunPageLink"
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

    // ---- item 11: RunPageLink F = const('') and F = filter('') ----

    local procedure RunLinked(var Observer: Codeunit "Probe Observer"; UseConst: Boolean)
    var
        Card: TestPage "LT AO Text Card";
        TP: TestPage "LT AO Row List";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, 'A', '');
        AddRow(3, 'B', '');
        Card.OpenView();
        TP.Trap();
        if UseConst then
            Card.RunConst.Invoke()
        else
            Card.RunFilter.Invoke();
        Observer.Observe('rows', ListIds(TP));
        Observer.Observe('flt', '[' + TP.Filter.GetFilter(F) + ']');
        TP.Close();
        Card.Close();
    end;

    [Test]
    procedure RunPageLink_ConstBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunLinked(Observer, true);
        Observer.Expect('rows', '1,0,');
        Observer.Expect('flt', '['''']');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageLink_FilterBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunLinked(Observer, false);
        Observer.Expect('rows', '1,0,');
        Observer.Expect('flt', '['''']');
        Observer.Verify();
    end;
}
