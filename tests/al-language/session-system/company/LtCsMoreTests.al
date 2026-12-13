// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of LtCsObjects.al
// Probe (al-runner issue 9687), second part: the shapes next to LtCsCombinedTests.al. Subscribers that take Rec by value; the Modify, Delete and
//   Rename events of the Company table and of the copied LT CS Row table during the copy; and the routes through a page: the Companies page action
//   Copy and the Copy Company report run with its request page. One copy per test codeunit, with company names no other test uses.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app, same values on all three); the corpus CI matrix checks them again.
// Facts, in plain words:
//   Subscribers that take Rec by value are called like the var ones, in declaration order, with the new company's Name; Rec.Id is empty in the
//   Before event and set in the After event. Setting Display Name on the by-value Rec in the Before event does not reach the new company.
//   Database.CopyCompany itself raises only the Company OnBeforeInsertEvent and OnAfterInsertEvent: no Modify, Delete or Rename event of Company,
//   and no event of the copied LT CS Row table. The Display Name of the source company is not copied (empty in the events and after the copy).
//   The Copy Company report (Report.Execute, Report.RunModal with its request page, and the Companies page action Copy) raises the same two insert
//   events, then the Company OnBeforeModifyEvent and OnAfterModifyEvent with RunTrigger false and Display Name set to the new company name (the
//   report sets it after the copy); it shows one message.
// BC versions: 27 - 29

// Bound around the copy: one log line per call of an Insert, Modify, Delete or Rename event of Company and LT CS Row.
codeunit 80284 "LT CS Change Subs"
{
    EventSubscriberInstance = Manual;

    var
        Lines: Text;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;

    local procedure AddCompany(What: Text; Rec: Record Company; RunTrigger: Boolean)
    begin
        Lines += 'company ' + What + ' rec=' + Rec.Name + ' dn=' + Rec."Display Name" + ' rt=' + Format(RunTrigger) + ';';
    end;

    local procedure AddRow(What: Text; Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Lines += 'row ' + What + ' no=' + Format(Rec.No) + ' rt=' + Format(RunTrigger) + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBeforeInsert(var Rec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('before insert', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfterInsert(var Rec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('after insert', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeModifyEvent', '', false, false)]
    local procedure CompanyBeforeModify(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('before modify', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterModifyEvent', '', false, false)]
    local procedure CompanyAfterModify(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('after modify', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure CompanyBeforeDelete(var Rec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('before delete', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterDeleteEvent', '', false, false)]
    local procedure CompanyAfterDelete(var Rec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('after delete', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeRenameEvent', '', false, false)]
    local procedure CompanyBeforeRename(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('before rename', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterRenameEvent', '', false, false)]
    local procedure CompanyAfterRename(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    begin
        AddCompany('after rename', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBeforeInsert(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('before insert', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfterInsert(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('after insert', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure RowBeforeModify(var Rec: Record "LT CS Row"; var xRec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('before modify', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure RowAfterModify(var Rec: Record "LT CS Row"; var xRec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('after modify', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure RowBeforeDelete(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('before delete', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure RowAfterDelete(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('after delete', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RowBeforeRename(var Rec: Record "LT CS Row"; var xRec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('before rename', Rec, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure RowAfterRename(var Rec: Record "LT CS Row"; var xRec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        AddRow('after rename', Rec, RunTrigger);
    end;
}

// Bound around the copy: Company insert subscribers that take Rec by value (no var), with and without RunTrigger. The Before one with RunTrigger
// sets Display Name on its copy of Rec.
codeunit 80285 "LT CS ByValue Subs"
{
    EventSubscriberInstance = Manual;

    var
        Lines: Text;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;

    local procedure Add(What: Text; Rec: Record Company)
    begin
        Lines += What + ' rec=' + Rec.Name + ' id=' + Format(IsNullGuid(Rec.Id)) + ' dn=' + Rec."Display Name" + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeByValue(Rec: Record Company)
    begin
        Add('before byvalue', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeByValueRunTrigger(Rec: Record Company; RunTrigger: Boolean)
    begin
        Add('before byvalue rt=' + Format(RunTrigger), Rec);
        Rec."Display Name" := 'LT CS set by value';
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeByVar(var Rec: Record Company)
    begin
        Add('before byvar', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterByValue(Rec: Record Company)
    begin
        Add('after byvalue', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterByValueRunTrigger(Rec: Record Company; RunTrigger: Boolean)
    begin
        Add('after byvalue rt=' + Format(RunTrigger), Rec);
    end;
}

codeunit 80286 "LT CS More Steps"
{
    var
        Helper: Codeunit "LT CS Helper";

    procedure Prepare(Source: Text; Destination: Text)
    begin
        Helper.DropCompany(Source);
        Helper.DropCompany(Destination);
        Helper.MakeSource(Source);
        Commit();
    end;

    procedure Finish(Source: Text; Destination: Text)
    begin
        Helper.DropCompany(Source);
        Helper.DropCompany(Destination);
        Commit();
    end;

    // One observation per logged call, so the order of the calls is the order of the observations.
    procedure ObserveLines(var Observer: Codeunit "Probe Observer"; Name: Text; Lines: Text)
    var
        Line: Text;
        Index: Integer;
    begin
        foreach Line in Lines.Split(';') do
            if Line <> '' then begin
                Index += 1;
                Observer.Observe(Name + ' ' + Format(Index), Line);
            end;
        Observer.Observe(Name + ' count', Format(Index));
    end;

    procedure Copy(var Observer: Codeunit "Probe Observer"; Source: Text; Destination: Text)
    begin
        if Helper.CopyIt(Source, Destination) then
            Observer.Observe('copy', 'no error')
        else
            Observer.ObserveError('copy');
    end;

    procedure Describe(var Observer: Codeunit "Probe Observer"; Destination: Text)
    var
        Company: Record Company;
    begin
        Observer.Observe('destination exists', Format(Company.Get(Destination)));
        if Company.Get(Destination) then
            Observer.Observe('destination display name', Company."Display Name");
        Observer.Observe('destination rows', Format(Helper.RowsOf(Destination)));
    end;
}

// Subscribers that take Rec by value.
codeunit 80287 "LT CS More ByValue"
{
    Subtype = Test;

    [Test]
    procedure CopyCompany_ByValueSubscribers()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS More Steps";
        Subs: Codeunit "LT CS ByValue Subs";
    begin
        Steps.Prepare('LT CS F Src', 'LT CS F Dst');
        BindSubscription(Subs);
        Steps.Copy(Observer, 'LT CS F Src', 'LT CS F Dst');
        UnbindSubscription(Subs);
        Steps.ObserveLines(Observer, 'copy log', Subs.Take());
        Steps.Describe(Observer, 'LT CS F Dst');
        Steps.Finish('LT CS F Src', 'LT CS F Dst');
        Observer.Expect('copy', 'no error');
        Observer.Expect('copy log 1', 'before byvalue rec=LT CS F Dst id=Yes dn=');
        Observer.Expect('copy log 2', 'before byvalue rt=Yes rec=LT CS F Dst id=Yes dn=');
        Observer.Expect('copy log 3', 'before byvar rec=LT CS F Dst id=Yes dn=');
        Observer.Expect('copy log 4', 'after byvalue rec=LT CS F Dst id=No dn=');
        Observer.Expect('copy log 5', 'after byvalue rt=Yes rec=LT CS F Dst id=No dn=');
        Observer.Expect('copy log count', '5');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;
}

// The Modify, Delete and Rename events during a direct copy.
codeunit 80288 "LT CS More Changes Direct"
{
    Subtype = Test;

    [Test]
    procedure CopyCompany_ChangeEvents_Direct()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS More Steps";
        Subs: Codeunit "LT CS Change Subs";
    begin
        Steps.Prepare('LT CS G Src', 'LT CS G Dst');
        BindSubscription(Subs);
        Steps.Copy(Observer, 'LT CS G Src', 'LT CS G Dst');
        UnbindSubscription(Subs);
        Steps.ObserveLines(Observer, 'copy log', Subs.Take());
        Steps.Describe(Observer, 'LT CS G Dst');
        Steps.Finish('LT CS G Src', 'LT CS G Dst');
        Observer.Expect('copy', 'no error');
        Observer.Expect('copy log 1', 'company before insert rec=LT CS G Dst dn= rt=Yes');
        Observer.Expect('copy log 2', 'company after insert rec=LT CS G Dst dn= rt=Yes');
        Observer.Expect('copy log count', '2');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;
}

// The same events through the Copy Company report (Report.Execute, no request page).
codeunit 80289 "LT CS More Changes Report"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('MessageHandler')]
    procedure CopyCompany_ChangeEvents_Report()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS More Steps";
        Subs: Codeunit "LT CS Change Subs";
        Parameters: Text;
    begin
        Steps.Prepare('LT CS H Src', 'LT CS H Dst');
        BindSubscription(Subs);
        Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="Copy Company" id="357"><Options><Field name="NewCompanyName">' +
            'LT CS H Dst</Field></Options><DataItems><DataItem name="Company">VERSION(1) SORTING(Field1) WHERE(Field1=1(' + 'LT CS H Src' +
            '))</DataItem></DataItems></ReportParameters>';
        Report.Execute(Report::"Copy Company", Parameters);
        UnbindSubscription(Subs);
        Steps.ObserveLines(Observer, 'copy log', Subs.Take());
        Steps.Describe(Observer, 'LT CS H Dst');
        Steps.Finish('LT CS H Src', 'LT CS H Dst');
        Observer.Expect('copy log 1', 'company before insert rec=LT CS H Dst dn= rt=Yes');
        Observer.Expect('copy log 2', 'company after insert rec=LT CS H Dst dn= rt=Yes');
        Observer.Expect('copy log 3', 'company before modify rec=LT CS H Dst dn=LT CS H Dst rt=No');
        Observer.Expect('copy log 4', 'company after modify rec=LT CS H Dst dn=LT CS H Dst rt=No');
        Observer.Expect('copy log count', '4');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS H Dst');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
    end;
}

// The Companies page, action Copy: the Copy Company report with its request page.
codeunit 80290 "LT CS More Companies Page"
{
    Subtype = Test;

    var
        Messages: Integer;

    [Test]
    [HandlerFunctions('CopyRequestPageHandler,MessageHandler')]
    procedure CopyCompany_ThroughCompaniesPageAction()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS More Steps";
        Subs: Codeunit "LT CS Change Subs";
        Companies: TestPage Companies;
    begin
        Steps.Prepare('LT CS I Src', 'LT CS I Dst');
        BindSubscription(Subs);
        Companies.OpenView();
        Observer.Observe('found source', Format(Companies.GoToKey('LT CS I Src')));
        Companies.CopyCompany.Invoke();
        Companies.Close();
        UnbindSubscription(Subs);
        Observer.Observe('messages', Format(Messages));
        Steps.ObserveLines(Observer, 'copy log', Subs.Take());
        Steps.Describe(Observer, 'LT CS I Dst');
        Steps.Finish('LT CS I Src', 'LT CS I Dst');
        Observer.Expect('found source', 'Yes');
        Observer.Expect('messages', '1');
        Observer.Expect('copy log 1', 'company before insert rec=LT CS I Dst dn= rt=Yes');
        Observer.Expect('copy log 2', 'company after insert rec=LT CS I Dst dn= rt=Yes');
        Observer.Expect('copy log 3', 'company before modify rec=LT CS I Dst dn=LT CS I Dst rt=No');
        Observer.Expect('copy log 4', 'company after modify rec=LT CS I Dst dn=LT CS I Dst rt=No');
        Observer.Expect('copy log count', '4');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS I Dst');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CopyRequestPageHandler(var CopyCompany: TestRequestPage "Copy Company")
    begin
        CopyCompany."New Company Name".SetValue('LT CS I Dst');
        CopyCompany."Confirm Copy Warning".SetValue(true);
        CopyCompany.OK().Invoke();
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Messages += 1;
    end;
}

// The Copy Company report through Report.RunModal with its request page, from code.
codeunit 80291 "LT CS More Report RunModal"
{
    Subtype = Test;

    var
        Messages: Integer;

    [Test]
    [HandlerFunctions('CopyRequestPageHandler,MessageHandler')]
    procedure CopyCompany_ThroughReportRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS More Steps";
        Subs: Codeunit "LT CS Change Subs";
        Company: Record Company;
    begin
        Steps.Prepare('LT CS J Src', 'LT CS J Dst');
        BindSubscription(Subs);
        Company.SetRange(Name, 'LT CS J Src');
        Report.RunModal(Report::"Copy Company", true, false, Company);
        UnbindSubscription(Subs);
        Observer.Observe('messages', Format(Messages));
        Steps.ObserveLines(Observer, 'copy log', Subs.Take());
        Steps.Describe(Observer, 'LT CS J Dst');
        Steps.Finish('LT CS J Src', 'LT CS J Dst');
        Observer.Expect('messages', '1');
        Observer.Expect('copy log 1', 'company before insert rec=LT CS J Dst dn= rt=Yes');
        Observer.Expect('copy log 2', 'company after insert rec=LT CS J Dst dn= rt=Yes');
        Observer.Expect('copy log 3', 'company before modify rec=LT CS J Dst dn=LT CS J Dst rt=No');
        Observer.Expect('copy log 4', 'company after modify rec=LT CS J Dst dn=LT CS J Dst rt=No');
        Observer.Expect('copy log count', '4');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS J Dst');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CopyRequestPageHandler(var CopyCompany: TestRequestPage "Copy Company")
    begin
        CopyCompany."New Company Name".SetValue('LT CS J Dst');
        CopyCompany."Confirm Copy Warning".SetValue(true);
        CopyCompany.OK().Invoke();
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Messages += 1;
    end;
}
