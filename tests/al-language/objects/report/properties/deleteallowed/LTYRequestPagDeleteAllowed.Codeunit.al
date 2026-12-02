// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), YRequestPage.al (table 75530, reports 75531-75540), RsRequestPageRec.al (reports 88560-88564, 88566)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YRequestPage.al.
// BC versions: 27-29

codeunit 56720 "LT Y Request Pag DeleteAllowed"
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

    // ---- DeleteAllowed / ModifyAllowed

    [TryFunction]
    local procedure TryModifyLocked(var RP: TestRequestPage "LT Y RP Locked")
    begin
        RP.DescrCtl.SetValue('changed');
    end;

    [TryFunction]
    local procedure TryNewLocked(var RP: TestRequestPage "LT Y RP Locked")
    begin
        RP.New();
    end;

    [RequestPageHandler]
    procedure LockedHandler(var RP: TestRequestPage "LT Y RP Locked")
    begin
        Seen.Put('caption', RP.Caption());
        Seen.Put('docno', RP.DocNoCtl.Value());
        Seen.Put('editable', Format(RP.DescrCtl.Editable()));
        if TryModifyLocked(RP) then
            Seen.Put('modify', 'ok ' + RP.DescrCtl.Value())
        else
            Seen.Put('modify', Helper.Failed());
        if TryNewLocked(RP) then
            Seen.Put('new', 'ok')
        else
            Seen.Put('new', Helper.Failed());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('LockedHandler')]
    procedure DeleteAllowedModifyAllowed_False_Refuse()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP Locked");
        ObserveSeen(Observer, 'caption,docno,editable,modify,new');
        Observer.Observe('rows', Rows());
        Observer.Expect('caption', 'LT Y RP Locked');
        Observer.Expect('docno', 'A');
        Observer.Expect('editable', 'No');
        Observer.Expect('modify', 'ok changed');
        Observer.Expect('new', 'error:New method failed because Insert is not allowed. Page = LT Y RP Locked, Id = 0.|DB:ClientInsertDenied');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;B/10000/other;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryModifyOpen(var RP: TestRequestPage "LT Y RP Open")
    begin
        RP.DescrCtl.SetValue('changed');
    end;

    [TryFunction]
    local procedure TryNewOpen(var RP: TestRequestPage "LT Y RP Open")
    begin
        RP.New();
    end;

    [RequestPageHandler]
    procedure OpenHandler(var RP: TestRequestPage "LT Y RP Open")
    begin
        Seen.Put('caption', RP.Caption());
        Seen.Put('docno', RP.DocNoCtl.Value());
        Seen.Put('editable', Format(RP.DescrCtl.Editable()));
        if TryModifyOpen(RP) then
            Seen.Put('modify', 'ok ' + RP.DescrCtl.Value())
        else
            Seen.Put('modify', Helper.Failed());
        if TryNewOpen(RP) then
            Seen.Put('new', 'ok')
        else
            Seen.Put('new', Helper.Failed());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('OpenHandler')]
    procedure DeleteAllowedModifyAllowed_True_Succeed()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT Y RP Open");
        ObserveSeen(Observer, 'caption,docno,editable,modify,new');
        Observer.Observe('rows', Rows());
        Observer.Expect('caption', 'LT Y RP Open');
        Observer.Expect('docno', 'A');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('modify', 'ok changed');
        Observer.Expect('new', 'ok');
        Observer.Expect('rows', 'A/10000/first;A/20000/second;B/10000/other;');
        Observer.Verify();
    end;
}
