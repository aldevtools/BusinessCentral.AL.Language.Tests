// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 56872 "LT AO TestPage Pro FilterGroup"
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

    // ---- item 9: Page.Run on a record with SetRange(F, 'A') in filter group 0 or 2, then a new row ----

    [TryFunction]
    local procedure TryNew(var TP: TestPage "LT AO Row List")
    begin
        TP.New();
    end;

    [TryFunction]
    local procedure TrySetId(var TP: TestPage "LT AO Row List")
    begin
        TP.Id.SetValue(9);
    end;

    [TryFunction]
    local procedure TrySetName(var TP: TestPage "LT AO Row List")
    begin
        TP.Name.SetValue('n');
    end;

    [TryFunction]
    local procedure TryClose(var TP: TestPage "LT AO Row List")
    begin
        TP.Close();
    end;

    local procedure FilteredNewRow(var Observer: Codeunit "Probe Observer"; Group: Integer)
    var
        Row: Record "LT AO Row";
        Stored: Record "LT AO Row";
        TP: TestPage "LT AO Row List";
        Ok: Boolean;
    begin
        Clean();
        AddRow(1, 'A', '');
        AddRow(2, 'B', '');
        Row.FilterGroup(Group);
        Row.SetRange(F, 'A');
        Row.FilterGroup(0);
        TP.Trap();
        Page.Run(Page::"LT AO Row List", Row);
        Observer.Observe('flt', '[' + TP.Filter.GetFilter(F) + ']');
        Observer.Observe('first', Format(TP.First()) + TP.Id.Value());
        Ok := TryNew(TP);
        Observer.Observe('new', Format(Ok));
        if not Ok then
            Observer.ObserveError('new');
        Observer.Observe('newF', '[' + TP.F.Value() + ']');
        Ok := TrySetId(TP);
        Observer.Observe('id', Format(Ok));
        if not Ok then
            Observer.ObserveError('id');
        Observer.Observe('idF', '[' + TP.F.Value() + ']');
        Ok := TrySetName(TP);
        Observer.Observe('nm', Format(Ok));
        if not Ok then
            Observer.ObserveError('nm');
        Ok := TryClose(TP);
        Observer.Observe('cl', Format(Ok));
        if not Ok then
            Observer.ObserveError('cl');
        Observer.Observe('stored', Format(Stored.Get(9)));
        Observer.Observe('F', '[' + Stored.F + ']');
    end;

    [Test]
    procedure FilterGroup0_NewRowField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FilteredNewRow(Observer, 0);
        Observer.Expect('flt', '[A]');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('new', 'Yes');
        Observer.Expect('newF', '[]');
        Observer.Expect('id', 'Yes');
        Observer.Expect('idF', '[]');
        Observer.Expect('nm', 'No');
        Observer.Expect('nm|text', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('nm|code', 'TestValidation');
        Observer.Expect('cl', 'Yes');
        Observer.Expect('stored', 'Yes');
        Observer.Expect('F', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure FilterGroup2_NewRowField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FilteredNewRow(Observer, 2);
        Observer.Expect('flt', '[A]');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('new', 'Yes');
        Observer.Expect('newF', '[]');
        Observer.Expect('id', 'Yes');
        Observer.Expect('idF', '[]');
        Observer.Expect('nm', 'No');
        Observer.Expect('nm|text', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('nm|code', 'TestValidation');
        Observer.Expect('cl', 'Yes');
        Observer.Expect('stored', 'Yes');
        Observer.Expect('F', '[]');
        Observer.Verify();
    end;
}
