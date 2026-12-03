// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 56870 "LT AO TestPage Pro SubPageLink"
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

    // ---- writer SF (al-runtime-rs assumption subpagelink-empty-term-selects-blank): parts with SubPageLink F = const('') and
    //      F = filter('') over rows with blank and non-blank F. (The same terms of a RunPageLink: item 11 above.) ----

    local procedure SfPartIds(var Host: TestPage "LT SF AO Link Host"; UseConst: Boolean): Text
    var
        S: Text;
        More: Boolean;
    begin
        if UseConst then
            More := Host.PartConst.First()
        else
            More := Host.PartFilter.First();
        if not More then
            exit('<none>');
        while More do
            if UseConst then begin
                S += Host.PartConst.Id.Value() + ',';
                More := Host.PartConst.Next();
            end else begin
                S += Host.PartFilter.Id.Value() + ',';
                More := Host.PartFilter.Next();
            end;
        exit(S);
    end;

    local procedure SfSeedLink()
    var
        Hdr: Record "LT AO Hdr";
    begin
        Clean();
        AddRow(1, '', '');
        AddRow(2, 'A', '');
        AddRow(3, 'B', '');
        AddRow(4, '', '');
        Hdr."No." := 'H1';
        Hdr.Insert();
    end;

    [Test]
    procedure SF_SubPageLink_ConstBlank()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT SF AO Link Host";
    begin
        SfSeedLink();
        Host.OpenView();
        Observer.Observe('rows', SfPartIds(Host, true));
        Host.Close();
        Observer.Expect('rows', '1,4,');
        Observer.Verify();
    end;

    [Test]
    procedure SF_SubPageLink_FilterBlank()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT SF AO Link Host";
    begin
        SfSeedLink();
        Host.OpenView();
        Observer.Observe('rows', SfPartIds(Host, false));
        Host.Close();
        Observer.Expect('rows', '1,4,');
        Observer.Verify();
    end;

    [Test]
    procedure SF_SubPageLink_ConstBlank_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT SF AO Link Host";
    begin
        SfSeedLink();
        Host.OpenEdit();
        Observer.Observe('rows', SfPartIds(Host, true));
        Observer.Observe('rows_filter', SfPartIds(Host, false));
        Host.Close();
        Observer.Expect('rows', '1,4,0,');
        Observer.Expect('rows_filter', '1,4,0,');
        Observer.Verify();
    end;
}
