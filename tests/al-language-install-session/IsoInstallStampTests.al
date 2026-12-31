// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Session Identity (96011); LT ISO tables, query and codeunits (IsoInstallStamps.al).
// Probe: al-runner issue 11009. SystemCreatedAt and SystemModifiedAt of rows that several install routines of one app wrote: whether BC
//   sets them when the statement runs, or later, when it writes the insert buffer. BC gives such a row its SystemRowVersion only at
//   that write (UrBlockOrderTests.al), so the time stamps could follow it. Each cell compares the stamp with the time read before the
//   statement and the time read 100 ms after it. Also the order of the stamps over the routines, and the stamps read through a
//   changed row, a temporary copy, a filter, a query and a FlowField.
// Measured on: BC 28.5 as a standalone app with the three "Extension Triggers" subscribers, 2026-12-24. 27.5 and 29.0: the CI run of the pull request.
// Not measured: upgrade sessions.
// BC versions: 27 - 29
codeunit 75437 "LT ISO Install Stamp Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // CLAIM: an insert without a result in install code gets both stamps when it is called.
    [Test]
    procedure InstallStamps_InsertWithoutResult_SetAtTheCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('INSERT', Stamps(Database::"LT ISO Buffered Row", 'INSERT', 1, 3));
        Observer.Observe('INSERT TRUE', Stamps(Database::"LT ISO Buffered Row", 'INSERT TRUE', 1, 3));
        Observer.Observe('RECORDREF', Stamps(Database::"LT ISO Buffered Row", 'RECORDREF', 1, 3));
        Observer.Observe('SUBSCRIBER', Stamps(Database::"LT ISO Buffered Row", 'SUBSCRIBER', 1, 3));
        Observer.Expect('INSERT', '1: created at the call, modified at the call;2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Expect('INSERT TRUE', '1: created at the call, modified at the call;2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Expect('RECORDREF', '1: created at the call, modified at the call;2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Expect('SUBSCRIBER', '1: created at the call, modified at the call;2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Verify();
    end;

    // CLAIM: an insert whose result is used gets both stamps when it is called.
    [Test]
    procedure InstallStamps_InsertWithResult_SetAtTheCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('IF INSERT', Stamps(Database::"LT ISO Checked Row", 'IF INSERT', 2, 3));
        Observer.Observe('IF INSERT TRUE', Stamps(Database::"LT ISO Checked Row", 'IF INSERT TRUE', 2, 3));
        Observer.Observe('IF RECORDREF', Stamps(Database::"LT ISO Checked Row", 'IF RECORDREF', 2, 3));
        Observer.Expect('IF INSERT', '2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Expect('IF INSERT TRUE', '2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Expect('IF RECORDREF', '2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Verify();
    end;

    // CLAIM: rows of DataTransfer.CopyRows get both stamps when it is called.
    [Test]
    procedure InstallStamps_CopyRows_SetAtTheCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('COPYROWS', Stamps(Database::"LT ISO Copied Row", 'COPYROWS', 1, 3));
        Observer.Expect('COPYROWS', '1: created at the call, modified at the call;2: created at the call, modified at the call;3: created at the call, modified at the call;');
        Observer.Verify();
    end;

    // CLAIM: the rows of one DataTransfer.CopyRows call get one SystemCreatedAt and one SystemModifiedAt.
    [Test]
    procedure InstallStamps_CopyRows_RowsOfOneCallShareTheStamps()
    var
        Row: Record "LT ISO Copied Row";
        Observer: Codeunit "Probe Observer";
        Created: DateTime;
        Seen: Text;
    begin
        Row.SetRange(Form, 'ALL');
        if Row.FindSet() then begin
            Created := Row.SystemCreatedAt;
            repeat
                Seen += Format(Row.Routine) + ': ' + Format(Row.SystemCreatedAt = Created) + ' ' + Format(Row.SystemModifiedAt = Created) + ';';
            until Row.Next() = 0;
        end;
        Observer.Observe('COPYALL', Seen);
        Observer.Expect('COPYALL', '1: Yes Yes;2: Yes Yes;3: Yes Yes;');
        Observer.Verify();
    end;

    // CLAIM: the same for rows an OnCompanyOpenCompleted subscriber writes in the install session.
    [Test]
    procedure InstallStamps_CompanyOpen_InsertWithoutResult_SetAtTheCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('INSERT', Stamps(Database::"LT ISO Buffered Row", 'INSERT', 0, 0));
        Observer.Observe('INSERT TRUE', Stamps(Database::"LT ISO Buffered Row", 'INSERT TRUE', 0, 0));
        Observer.Observe('RECORDREF', Stamps(Database::"LT ISO Buffered Row", 'RECORDREF', 0, 0));
        Observer.Observe('SUBSCRIBER', Stamps(Database::"LT ISO Buffered Row", 'SUBSCRIBER', 0, 0));
        Observer.Expect('INSERT', '0: created at the call, modified at the call;');
        Observer.Expect('INSERT TRUE', '0: created at the call, modified at the call;');
        Observer.Expect('RECORDREF', '0: created at the call, modified at the call;');
        Observer.Expect('SUBSCRIBER', '0: created at the call, modified at the call;');
        Observer.Verify();
    end;

    // CLAIM: the same with the result used.
    [Test]
    procedure InstallStamps_CompanyOpen_InsertWithResult_SetAtTheCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('IF INSERT', Stamps(Database::"LT ISO Checked Row", 'IF INSERT', 0, 0));
        Observer.Observe('IF INSERT TRUE', Stamps(Database::"LT ISO Checked Row", 'IF INSERT TRUE', 0, 0));
        Observer.Observe('IF RECORDREF', Stamps(Database::"LT ISO Checked Row", 'IF RECORDREF', 0, 0));
        Observer.Expect('IF INSERT', '0: created at the call, modified at the call;');
        Observer.Expect('IF INSERT TRUE', '0: created at the call, modified at the call;');
        Observer.Expect('IF RECORDREF', '0: created at the call, modified at the call;');
        Observer.Verify();
    end;

    // CLAIM: a change by a later routine sets SystemModifiedAt when it is called, and keeps SystemCreatedAt.
    [Test]
    procedure InstallStamps_ChangeByALaterRoutine_SetAtTheCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Modify', Change('IF INSERT', 2, 'MODIFY'));
        Observer.Observe('if Modify(true)', Change('IF INSERT TRUE', 2, 'IF MODIFY TRUE'));
        Observer.Observe('ModifyAll', Change('IF RECORDREF', 3, 'MODIFYALL'));
        Observer.Expect('Modify', 'created at the call, modified at the call');
        Observer.Expect('if Modify(true)', 'created at the call, modified at the call');
        Observer.Expect('ModifyAll', 'created at the call, modified at the call');
        Observer.Verify();
    end;

    // CLAIM: sorted by SystemCreatedAt, the rows of the install session follow the order the routines ran in.
    [Test]
    procedure InstallStamps_SortedByCreatedAt_FollowTheRunOrder()
    var
        Observer: Codeunit "Probe Observer";
        Identity: Codeunit "LT Session Identity";
        Row: Record "LT ISO Buffered Row";
        Sequence: Text;
    begin
        Row.SetCurrentKey(SystemCreatedAt);
        if Row.FindSet() then
            repeat
                Sequence += Format(Row.Routine) + ' ' + Row.Form + ';';
            until Row.Next() = 0;
        Observer.Observe('sequence', Sequence);
        Observer.Observe('test session logged in after the last row', Identity.TestSessionLoggedInAfter(Row.SystemCreatedAt));
        Observer.Expect('sequence', '0 INSERT;0 INSERT TRUE;0 RECORDREF;0 SUBSCRIBER;1 INSERT;1 INSERT TRUE;1 RECORDREF;1 SUBSCRIBER;2 INSERT;2 INSERT TRUE;2 RECORDREF;2 SUBSCRIBER;3 INSERT;3 INSERT TRUE;3 RECORDREF;3 SUBSCRIBER;');
        Observer.Expect('test session logged in after the last row', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: a temporary copy, a filter, a FlowField, a query and a row the test changed give the stored SystemCreatedAt of an install
    //   row, which is older than the login of the test session.
    [Test]
    procedure InstallStamps_OtherReads_GiveTheStoredValue()
    var
        Observer: Codeunit "Probe Observer";
        Identity: Codeunit "LT Session Identity";
        Row: Record "LT ISO Checked Row";
        TempRow: Record "LT ISO Checked Row" temporary;
        Host: Record "LT ISO Host";
        Created: Query "LT ISO Created";
        Stored: DateTime;
    begin
        Row.Get(3, 'PUBLISH');
        Stored := Row.SystemCreatedAt;
        Observer.Observe('login after', Identity.TestSessionLoggedInAfter(Stored));
        TempRow := Row;
        TempRow.Insert();
        TempRow.Get(3, 'PUBLISH');
        Observer.Observe('temporary copy', Format(TempRow.SystemCreatedAt = Stored));
        Row.SetRange(SystemCreatedAt, Stored);
        Observer.Observe('filter', Format(Row.FindFirst()) + ' ' + Format(Row.Routine) + ' ' + Row.Form);
        Host.Id := 1;
        if Host.Insert() then;
        Host.CalcFields("Last Created");
        Observer.Observe('FlowField', Format(Host."Last Created" = Stored));
        Created.SetRange(Routine, 3);
        Created.SetRange(Form, 'PUBLISH');
        Created.Open();
        Observer.Observe('query', Format(Created.Read()) + ' ' + Format(Created.CreatedAt = Stored));
        Created.Close();
        Row.Reset();
        Row.Get(3, 'PUBLISH');
        Row.Changed := 9;
        Row.Modify();
        Row.Get(3, 'PUBLISH');
        Observer.Observe('changed by the test: created', Format(Row.SystemCreatedAt = Stored));
        Observer.Observe('changed by the test: login before modified', Format(Identity.TestSessionLoggedInAfter(Row.SystemModifiedAt) = 'No'));
        Observer.Expect('login after', 'Yes');
        Observer.Expect('temporary copy', 'Yes');
        Observer.Expect('filter', 'Yes 3 PUBLISH');
        Observer.Expect('FlowField', 'Yes');
        Observer.Expect('query', 'Yes Yes');
        Observer.Expect('changed by the test: created', 'Yes');
        Observer.Expect('changed by the test: login before modified', 'Yes');
        Observer.Verify();
    end;

    local procedure Stamps(TableNo: Integer; Form: Code[20]; FromRoutine: Integer; ToRoutine: Integer) Seen: Text
    var
        Ref: RecordRef;
        Routine: Integer;
    begin
        Ref.Open(TableNo);
        for Routine := FromRoutine to ToRoutine do begin
            Ref.Field(1).SetRange(Routine);
            if Form = 'COPYROWS' then
                Ref.Field(2).SetRange('PUBLISH')
            else
                Ref.Field(2).SetRange(Form);
            Seen += Format(Routine) + ': ';
            if Ref.FindFirst() then
                Seen += 'created ' + Position(Ref.Field(Ref.SystemCreatedAtNo()).Value(), Routine, Form) +
                    ', modified ' + Position(Ref.Field(Ref.SystemModifiedAtNo()).Value(), Routine, Form) + ';'
            else
                Seen += 'no row;';
        end;
    end;

    local procedure Change(Form: Code[20]; Routine: Integer; ChangeForm: Code[20]): Text
    var
        Row: Record "LT ISO Checked Row";
    begin
        if not Row.Get(1, Form) then
            exit('no row');
        exit('created ' + Position(Row.SystemCreatedAt, 1, Form) + ', modified ' + Position(Row.SystemModifiedAt, Routine, ChangeForm));
    end;

    local procedure Position(Stamp: DateTime; Routine: Integer; Form: Code[20]): Text
    var
        Call: Record "LT ISO Call";
    begin
        if not Call.Get(Routine, Form) then
            exit('without a noted call');
        if Stamp < Call."Called At" then
            exit('before the call');
        if Stamp >= Call."Next Statement At" then
            exit('after the next statement');
        exit('at the call');
    end;
}
