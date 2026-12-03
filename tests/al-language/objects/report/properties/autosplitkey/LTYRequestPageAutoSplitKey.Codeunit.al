// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), YRequestPage.al (table 75530, reports 75531-75540), RsRequestPageRec.al (reports 88560-88564, 88566)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YRequestPage.al.
// BC versions: 27-29

codeunit 56722 "LT Y Request Page AutoSplitKey"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";
        Seen: Codeunit "LT Y Seen";

    local procedure Seed()
    var
        Line: Record "LT Y Line";
    begin
        Line.DeleteAll();
        Seen.Reset();
        InsertLine('A', 10000, 'first');
        InsertLine('A', 20000, 'second');
        InsertLine('B', 10000, 'other');
        Commit();
    end;

    local procedure InsertLine(DocNo: Code[10]; LineNo: Integer; Descr: Text[30])
    var
        Line: Record "LT Y Line";
    begin
        Line.Init();
        Line.DocNo := DocNo;
        Line.LineNo := LineNo;
        Line.Descr := Descr;
        Line.Insert();
    end;

    local procedure Rows(): Text
    var
        Line: Record "LT Y Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line.DocNo + '/' + Format(Line.LineNo) + '/' + Line.Descr + ';';
            until Line.Next() = 0;
        exit(Result);
    end;

    local procedure ObserveSeen(var Observer: Codeunit "Probe Observer"; Names: Text)
    var
        Name: Text;
    begin
        foreach Name in Names.Split(',') do
            Observer.Observe(Name, Seen.Get(Name));
    end;

    // ---- AutoSplitKey / MultipleNewLines

    [TryFunction]
    local procedure TryNewLines(var RP: TestRequestPage "LT Y RP Split")
    begin
        RP.GoToKey('A', 10000);
        RP.New();
        RP.DocNoCtl.SetValue('A');
        RP.DescrCtl.SetValue('inserted 1');
        Seen.Put('first_key', RP.LineNoCtl.Value());
        RP.New();
        RP.DocNoCtl.SetValue('A');
        RP.DescrCtl.SetValue('inserted 2');
        Seen.Put('second_key', RP.LineNoCtl.Value());
    end;

    [RequestPageHandler]
    procedure SplitHandler(var RP: TestRequestPage "LT Y RP Split")
    begin
        if TryNewLines(RP) then
            Seen.Put('new', 'ok')
        else
            Seen.Put('new', Helper.Failed());
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('SplitHandler')]
    procedure AutoSplitKey_NewLineBetweenLines_GetsSplitKey()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP Split");
        ObserveSeen(Observer, 'new,first_key,second_key');
        Observer.Observe('rows', Rows());
        Observer.Expect('new', 'ok');
        Observer.Expect('first_key', '0');
        Observer.Expect('second_key', '0');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;A/30000/inserted 2;A/40000/inserted 1;B/10000/other;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNewLinesNoSplit(var RP: TestRequestPage "LT Y RP NoSplit")
    begin
        RP.GoToKey('A', 10000);
        RP.New();
        RP.DocNoCtl.SetValue('A');
        RP.DescrCtl.SetValue('inserted 1');
        Seen.Put('first_key', RP.LineNoCtl.Value());
        RP.New();
        RP.DocNoCtl.SetValue('A');
        RP.DescrCtl.SetValue('inserted 2');
        Seen.Put('second_key', RP.LineNoCtl.Value());
    end;

    [RequestPageHandler]
    procedure NoSplitHandler(var RP: TestRequestPage "LT Y RP NoSplit")
    begin
        if TryNewLinesNoSplit(RP) then
            Seen.Put('new', 'ok')
        else
            Seen.Put('new', Helper.Failed());
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NoSplitHandler')]
    procedure AutoSplitKey_NotSet_NewLineHasNoSplitKey()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP NoSplit");
        ObserveSeen(Observer, 'new,first_key,second_key');
        Observer.Observe('rows', Rows());
        Observer.Expect('new', 'ok');
        Observer.Expect('first_key', '0');
        Observer.Expect('second_key', '0');
        Observer.Expect('rows', 'A/0/inserted 2;A/10000/first;A/20000/second;B/10000/other;');
        Observer.Verify();
    end;
}
