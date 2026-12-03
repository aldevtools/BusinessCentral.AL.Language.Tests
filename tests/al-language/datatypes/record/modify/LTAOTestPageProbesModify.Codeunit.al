// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 56871 "LT AO TestPage Probes Modify"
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

    // ---- item 1: page background task worker does Commit, Codeunit.Run unguarded or Modify ----

    local procedure BgRun(var Observer: Codeunit "Probe Observer"; Op: Text[30])
    var
        Row: Record "LT AO Row";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Bg Card";
    begin
        Clean();
        AddRow(1, '', Op);
        AddRow(2, '', '');
        TP.OpenView();
        Observer.Observe('log', Log.Take());
        TP.Close();
        Observer.Observe('rows', Format(Row.Count()));
        Row.Get(1);
        Observer.Observe('r1', Row.Name);
        Row.Get(2);
        Observer.Observe('r2', Row.Name);
        Observer.Observe('wtx', Format(Database.IsInWriteTransaction()));
    end;

    [Test]
    procedure Bg_ModifyShownRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BgRun(Observer, 'modify');
        Observer.Expect('log', 'error code=DB:ReadOnlySession text=Sorry, the current permissions prevented the action. (TableData 79502 LT AO Row Modify: AL Language Coverage Tests);');
        Observer.Expect('rows', '2');
        Observer.Expect('r1', 'r1');
        Observer.Expect('r2', 'r2');
        Observer.Expect('wtx', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Bg_ModifyOtherRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BgRun(Observer, 'modifypend');
        Observer.Expect('log', 'error code=DB:ReadOnlySession text=Sorry, the current permissions prevented the action. (TableData 79502 LT AO Row Modify: AL Language Coverage Tests);');
        Observer.Expect('rows', '2');
        Observer.Expect('r1', 'r1');
        Observer.Expect('r2', 'r2');
        Observer.Expect('wtx', 'Yes');
        Observer.Verify();
    end;
}
