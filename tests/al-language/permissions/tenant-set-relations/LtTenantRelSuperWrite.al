// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permission-set-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10493. Writes to the platform table Tenant Permission Set Rel. (2000000253) that relate a set to SUPER or SECURITY, as the
//   related set (Related Role ID) and as the parent (Role ID): Insert (with and without trigger), Modify of a read row onto them, Rename onto them,
//   in System and Tenant related scope, and ordinary tenant-set controls. Read-side relations: permissions/permission-sets and corpus PR 2029.
//   Facts (BC 27.5, 28.5, 29.0 alike): Insert (with or without trigger, Include or Exclude, System or Tenant related scope, with or without a
//   related App ID) of a row whose Related Role ID is SUPER or SECURITY raises "You cannot assign 'SUPER' or 'SECURITY' permission set to a permission
//   set relation." and stores no row; Rename onto them raises the same text. Modify onto them is not a refusal of that kind: a changed key field is
//   a missing record (DB:RecordNotFound), and a System related scope without an App ID raises "The field 'App ID' cannot be empty for permission
//   sets of scope 'System'.". SUPER or SECURITY as the parent (Role ID) is accepted by Insert and Rename. Controls: ordinary tenant sets succeed.
// local object: the test codeunit holds the write shapes under test; its tenant sets and relation rows use the role id prefix LTPSW and are deleted by every test
// BC versions: 27.5+

codeunit 74715 "LT TenantRel Super Write"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Insert_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SUPER', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SUPER', 1, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror InsApp('LTPSW A', BaseApp(), 'SUPER', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_NoTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SUPER', 0, 0, false);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_Exclude()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SUPER', 0, 1, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSuper_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW B');
        Ins('SUPER', 'LTPSW B', 1, 0, true);
        Observer.Observe('row exists', Has('SUPER', 'LTPSW B'));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSuper_SystemSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        InsApp('SUPER', BaseApp(), 'D365 BASIC', 0, 0, true);
        Observer.Observe('row exists', Format(Count('SUPER') > 0));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 0;
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SUPER');
        Observer.ObserveError('rename');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 1;
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''SUPER''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 1;
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SUPER');
        Observer.ObserveError('rename');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_ParentSuper()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Role ID" := 'SUPER';
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SUPER', 'LTPSW B'));
        Clean();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''SUPER'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''LTPSW B''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ParentSuper()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel.Rename(Null(), 'SUPER', Null(), 'LTPSW B');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SUPER', 'LTPSW B'));
        Clean();
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SECURITY', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SECURITY', 1, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror InsApp('LTPSW A', BaseApp(), 'SECURITY', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_NoTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SECURITY', 0, 0, false);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_Exclude()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        asserterror Ins('LTPSW A', 'SECURITY', 0, 1, true);
        Observer.ObserveError('insert');
        Observer.Observe('row exists', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSecurity_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW B');
        Ins('SECURITY', 'LTPSW B', 1, 0, true);
        Observer.Observe('row exists', Has('SECURITY', 'LTPSW B'));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSecurity_SystemSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        InsApp('SECURITY', BaseApp(), 'D365 BASIC', 0, 0, true);
        Observer.Observe('row exists', Format(Count('SECURITY') > 0));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 0;
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SECURITY');
        Observer.ObserveError('rename');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 1;
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''SECURITY''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 1;
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SECURITY');
        Observer.ObserveError('rename');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_ParentSecurity()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Role ID" := 'SECURITY';
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SECURITY', 'LTPSW B'));
        Clean();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''SECURITY'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''LTPSW B''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ParentSecurity()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel.Rename(Null(), 'SECURITY', Null(), 'LTPSW B');
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SECURITY', 'LTPSW B'));
        Clean();
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Observer.Observe('row exists', Has('LTPSW A', 'LTPSW B'));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_SystemSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        InsApp('LTPSW A', BaseApp(), 'D365 BASIC', 0, 0, true);
        Observer.Observe('rows of parent', Format(Count('LTPSW A')));
        Observer.Observe('related role of first', First('LTPSW A'));
        Clean();
        Observer.Expect('rows of parent', '1');
        Observer.Expect('related role of first', 'D365 BASIC/System/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_SystemSet_NullApp()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        asserterror Ins('LTPSW A', 'D365 BASIC', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('rows of parent', Format(Count('LTPSW A')));
        Clean();
        Observer.Expect('insert|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('rows of parent', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_NoParentSetRow()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Observer.Observe('row exists', Has('LTPSW A', 'LTPSW B'));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_NoRelatedSetRow()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Observer.Observe('row exists', Has('LTPSW A', 'LTPSW B'));
        Clean();
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Modify_Type()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel.Type := 1;
        Rel.Modify();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Observer.Observe('type', Format(Rel.Type));
        Clean();
        Observer.Expect('type', 'Exclude');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Rename_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        NewSet('LTPSW C');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel.Rename(Null(), 'LTPSW A', Null(), 'LTPSW C');
        Observer.Observe('old row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'LTPSW C'));
        Clean();
        Observer.Expect('old row', 'No');
        Observer.Expect('new row', 'Yes');
        Observer.Verify();
    end;

    local procedure Null(): Guid
    var
        NullGuid: Guid;
    begin
        exit(NullGuid);
    end;

    local procedure Count(RoleId: Code[20]): Integer
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Rel.SetRange("Role ID", RoleId);
        exit(Rel.Count());
    end;

    local procedure First(RoleId: Code[20]): Text
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Rel.SetRange("Role ID", RoleId);
        if Rel.FindFirst() then
            exit(Rel."Related Role ID" + '/' + Format(Rel."Related Scope") + '/' + Format(Rel."Related App ID" = BaseApp()));
        exit('none');
    end;

    local procedure BaseApp(): Guid
    var
        Id: Guid;
    begin
        Evaluate(Id, '{437dbf0e-84ff-417a-965d-ed2bb9650972}');
        exit(Id);
    end;

    local procedure Clean()
    var
        TenantSet: Record "Tenant Permission Set";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Rel.SetFilter("Role ID", 'LTPSW*');
        Rel.DeleteAll();
        Rel.Reset();
        Rel.SetFilter("Related Role ID", 'LTPSW*');
        Rel.DeleteAll();
        Rel.Reset();
        Rel.SetFilter("Role ID", 'SUPER|SECURITY');
        Rel.SetRange("Related Role ID", 'D365 BASIC');
        Rel.DeleteAll();
        TenantSet.SetFilter("Role ID", 'LTPSW*');
        TenantSet.DeleteAll();
    end;

    local procedure NewSet(RoleId: Code[20])
    var
        TenantSet: Record "Tenant Permission Set";
    begin
        TenantSet."App ID" := Null();
        TenantSet."Role ID" := RoleId;
        TenantSet.Name := RoleId;
        TenantSet.Insert();
    end;

    // RelatedScope 0 is System, 1 is Tenant; RelType 0 is Include, 1 is Exclude.
    local procedure Ins(RoleId: Code[20]; RelatedRole: Code[20]; RelatedScope: Integer; RelType: Integer; RunTrigger: Boolean)
    begin
        InsApp(RoleId, Null(), RelatedRole, RelatedScope, RelType, RunTrigger);
    end;

    local procedure InsApp(RoleId: Code[20]; RelatedApp: Guid; RelatedRole: Code[20]; RelatedScope: Integer; RelType: Integer; RunTrigger: Boolean)
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Rel."App ID" := Null();
        Rel."Role ID" := RoleId;
        Rel."Related App ID" := RelatedApp;
        Rel."Related Role ID" := RelatedRole;
        Rel."Related Scope" := RelatedScope;
        Rel.Type := RelType;
        Rel.Insert(RunTrigger);
    end;

    local procedure Has(RoleId: Code[20]; RelatedRole: Code[20]): Text
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        exit(Format(Rel.Get(Null(), RoleId, Null(), RelatedRole)));
    end;
}
