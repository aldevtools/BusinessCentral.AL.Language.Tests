// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permission-set-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10493. Writes to the platform table Tenant Permission Set Rel. (2000000253) that relate a set to SUPER or SECURITY, as the
//   related set (Related Role ID) and as the parent (Role ID): Insert (with and without trigger, with the return value used), Modify of a committed
//   row onto them, Rename onto them, in System and Tenant related scope, how the name is matched, tenant sets named SUPER or SECURITY, the insert,
//   modify and rename events around the write, and ordinary tenant-set controls. Read-side relations: permissions/permission-sets and corpus PR 2029.
//   Facts (BC 27.5, 28.5, 29.0 alike):
//   - Insert (with or without trigger, Include or Exclude, System or Tenant related scope, with or without a related App ID, return value used or
//     not) of a row whose Related Role ID is SUPER or SECURITY raises "You cannot assign 'SUPER' or 'SECURITY' permission set to a permission set
//     relation." (code DB:Ok); Rename onto them raises the same text, also with the return value used and with the Base App id as Related App ID.
//     OnBeforeInsert fires once and OnAfterInsert never: the check sits after the before-event and before the write. Both Before and After events
//     fire for the accepted writes. Every failed write leaves the committed state unchanged (the test commits the seed first). Whether the platform
//     writes a row for an instant first is not observable from AL: asserterror and a failed Codeunit.Run both roll back their own writes (control
//     Control_RunInsertThenError), so only the missing After event shows it.
//   - The name match is exact and not case sensitive: SUPER (DATA), SUPERX and SECURITYX are accepted as Related Role ID, super and security are refused.
//     A tenant set with the Role ID SUPER or SECURITY can be created; relating to it (Tenant scope) is still refused, as the parent it is accepted.
//   - Modify onto them is not a refusal of that kind: a changed key field is a missing record (DB:RecordNotFound; with the return value used, Modify
//     returns false and raises nothing), and a System related scope without an App ID raises "The field 'App ID' cannot be empty for permission
//     sets of scope 'System'." (also with the return value used). The ordinary-set controls give the same two answers, so they are the generic ones.
//   - Rename sees the in-memory Related Scope: an ordinary row set to System scope with no App ID raises the App ID text on Rename (control).
//   - SUPER or SECURITY as the parent (Role ID) is accepted by Insert and Rename; Modify of the parent is a missing record.
//   Not measured: a System-scope relation to SUPER (DATA) with the id of the app that owns it (the owner of SUPER (DATA) is not known here); the
//   Base App id as Related App ID is measured for SUPER and SECURITY on Insert, Modify and Rename.
// local object: codeunits 74716 and 74717 run one write in Codeunit.Run, codeunit 74709 counts the write events of the table (SingleInstance, used by this test codeunit only), and the test codeunit holds the write shapes under test; its tenant sets and relation rows use the role id prefix LTPSW and are deleted by every test
// BC versions: 27.5+

// Runs one write of the test codeunit in Codeunit.Run, so a failure is a return value and the test does not use asserterror.
codeunit 74716 "LT TenantRel Insert Run"
{
    TableNo = "Tenant Permission Set Rel.";

    trigger OnRun()
    begin
        Rec.Insert(true);
    end;
}

// Calibration: a valid insert followed by an error, to show what Codeunit.Run keeps of a failed run.
codeunit 74717 "LT TenantRel Insert Then Fail"
{
    TableNo = "Tenant Permission Set Rel.";

    trigger OnRun()
    begin
        Rec.Insert(true);
        Error('after the insert');
    end;
}

// Counts the insert, modify and rename events of the table. SingleInstance: the counts survive the rollback of a failed write.
codeunit 74709 "LT TenantRel Event Log"
{
    SingleInstance = true;

    var
        BeforeInsert: Integer;
        AfterInsert: Integer;
        BeforeModify: Integer;
        AfterModify: Integer;
        BeforeRename: Integer;
        AfterRename: Integer;

    procedure Reset()
    begin
        BeforeInsert := 0;
        AfterInsert := 0;
        BeforeModify := 0;
        AfterModify := 0;
        BeforeRename := 0;
        AfterRename := 0;
    end;

    procedure Text(): Text
    begin
        exit(StrSubstNo('insert %1/%2, modify %3/%4, rename %5/%6', BeforeInsert, AfterInsert, BeforeModify, AfterModify, BeforeRename, AfterRename));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tenant Permission Set Rel.", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record "Tenant Permission Set Rel."; RunTrigger: Boolean)
    begin
        BeforeInsert += 1;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tenant Permission Set Rel.", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsert(var Rec: Record "Tenant Permission Set Rel."; RunTrigger: Boolean)
    begin
        AfterInsert += 1;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tenant Permission Set Rel.", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModify(var Rec: Record "Tenant Permission Set Rel."; var xRec: Record "Tenant Permission Set Rel."; RunTrigger: Boolean)
    begin
        BeforeModify += 1;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tenant Permission Set Rel.", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModify(var Rec: Record "Tenant Permission Set Rel."; var xRec: Record "Tenant Permission Set Rel."; RunTrigger: Boolean)
    begin
        AfterModify += 1;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tenant Permission Set Rel.", 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRename(var Rec: Record "Tenant Permission Set Rel."; var xRec: Record "Tenant Permission Set Rel."; RunTrigger: Boolean)
    begin
        BeforeRename += 1;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tenant Permission Set Rel.", 'OnAfterRenameEvent', '', false, false)]
    local procedure OnAfterRename(var Rec: Record "Tenant Permission Set Rel."; var xRec: Record "Tenant Permission Set Rel."; RunTrigger: Boolean)
    begin
        AfterRename += 1;
    end;
}

codeunit 74715 "LT TenantRel Super Write"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Insert_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SUPER', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SUPER', 1, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror InsApp('LTPSW A', BaseApp(), 'SUPER', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_NoTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SUPER', 0, 0, false);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSuper_Exclude()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SUPER', 0, 1, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSuper_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW B');
        Log.Reset();
        Ins('SUPER', 'LTPSW B', 1, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', Has('SUPER', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSuper_SystemSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Log.Reset();
        InsApp('SUPER', BaseApp(), 'D365 BASIC', 0, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', HasApp('SUPER', BaseApp(), 'D365 BASIC'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InsertResult_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Observer.Observe('insert result', Format(InsRet('LTPSW A', 'SUPER', 0)));
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure InsertResult_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Observer.Observe('insert result', Format(InsRet('LTPSW A', 'SUPER', 1)));
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyResult_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Observer.Observe('modify result', Format(Rel.Modify()));
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''SUPER''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyResult_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 1;
        Log.Reset();
        Observer.Observe('modify result', Format(Rel.Modify()));
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('modify result', 'No');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_ParentSuper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Role ID" := 'SUPER';
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SUPER', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''SUPER'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''LTPSW B''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSuper_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related App ID" := BaseApp();
        Rel."Related Role ID" := 'SUPER';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', HasApp('LTPSW A', BaseApp(), 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{437DBF0E-84FF-417A-965D-ED2BB9650972}'',Related Role ID=''SUPER''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SUPER');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenameResult_RelatedSuper_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Observer.Observe('rename result', Format(Rel.Rename(Null(), 'LTPSW A', Null(), 'SUPER')));
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SUPER');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenameResult_RelatedSuper_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Observer.Observe('rename result', Format(Rel.Rename(Null(), 'LTPSW A', Null(), 'SUPER')));
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSuper_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', BaseApp(), 'SUPER');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', HasApp('LTPSW A', BaseApp(), 'SUPER'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ParentSuper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Log.Reset();
        Rel.Rename(Null(), 'SUPER', Null(), 'LTPSW B');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SUPER', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/1');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SECURITY', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SECURITY', 1, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror InsApp('LTPSW A', BaseApp(), 'SECURITY', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_NoTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SECURITY', 0, 0, false);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedSecurity_Exclude()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'SECURITY', 0, 1, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSecurity_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW B');
        Log.Reset();
        Ins('SECURITY', 'LTPSW B', 1, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', Has('SECURITY', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ParentSecurity_SystemSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Log.Reset();
        InsApp('SECURITY', BaseApp(), 'D365 BASIC', 0, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', HasApp('SECURITY', BaseApp(), 'D365 BASIC'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InsertResult_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Observer.Observe('insert result', Format(InsRet('LTPSW A', 'SECURITY', 0)));
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure InsertResult_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        asserterror Observer.Observe('insert result', Format(InsRet('LTPSW A', 'SECURITY', 1)));
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyResult_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Observer.Observe('modify result', Format(Rel.Modify()));
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''SECURITY''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyResult_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 1;
        Log.Reset();
        Observer.Observe('modify result', Format(Rel.Modify()));
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('modify result', 'No');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_ParentSecurity()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Role ID" := 'SECURITY';
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SECURITY', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''SECURITY'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''LTPSW B''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RelatedSecurity_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related App ID" := BaseApp();
        Rel."Related Role ID" := 'SECURITY';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', HasApp('LTPSW A', BaseApp(), 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{437DBF0E-84FF-417A-965D-ED2BB9650972}'',Related Role ID=''SECURITY''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SECURITY');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenameResult_RelatedSecurity_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Observer.Observe('rename result', Format(Rel.Rename(Null(), 'LTPSW A', Null(), 'SECURITY')));
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'SECURITY');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RenameResult_RelatedSecurity_TenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Observer.Observe('rename result', Format(Rel.Rename(Null(), 'LTPSW A', Null(), 'SECURITY')));
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_RelatedSecurity_SystemScopeBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', BaseApp(), 'SECURITY');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', HasApp('LTPSW A', BaseApp(), 'SECURITY'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ParentSecurity()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Log.Reset();
        Rel.Rename(Null(), 'SECURITY', Null(), 'LTPSW B');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('SECURITY', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/1');
        Observer.Expect('original row', 'No');
        Observer.Expect('new row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedName_SuperData()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'SUPER (DATA)', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedName_SuperX()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'SUPERX', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedName_SecurityX()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'SECURITYX', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedName_SuperLowerCase()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'super', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'No');
        Observer.Expect('run|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('run|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_RelatedName_SecurityLowerCase()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'security', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'No');
        Observer.Expect('run|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('run|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TenantSetNamedSuper_Create()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        Commit();
        Observer.Observe('create result', Format(NewSetRet('SUPER')));
        Observer.Observe('set exists', Format(HasSet('SUPER')));
        Clean();
        Commit();
        Observer.Expect('create result', 'Yes');
        Observer.Expect('set exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TenantSetNamedSuper_RelatedTenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSetRet('SUPER');
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'SUPER', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'No');
        Observer.Expect('run|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('run|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TenantSetNamedSuper_AsParent()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSetRet('SUPER');
        NewSet('LTPSW B');
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'SUPER', Null(), 'LTPSW B', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TenantSetNamedSecurity_Create()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        Commit();
        Observer.Observe('create result', Format(NewSetRet('SECURITY')));
        Observer.Observe('set exists', Format(HasSet('SECURITY')));
        Clean();
        Commit();
        Observer.Expect('create result', 'Yes');
        Observer.Expect('set exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TenantSetNamedSecurity_RelatedTenantScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSetRet('SECURITY');
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'SECURITY', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'No');
        Observer.Expect('run|text', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Expect('run|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TenantSetNamedSecurity_AsParent()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSetRet('SECURITY');
        NewSet('LTPSW B');
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'SECURITY', Null(), 'LTPSW B', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Log.Reset();
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', Has('LTPSW A', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_SystemSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW A');
        Log.Reset();
        InsApp('LTPSW A', BaseApp(), 'D365 BASIC', 0, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('rows of parent', Format(Count('LTPSW A')));
        Observer.Observe('related role of first', First('LTPSW A'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('rows of parent', '1');
        Observer.Expect('related role of first', 'D365 BASIC/System/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_SystemSet_NullApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW A');
        Commit();
        Log.Reset();
        asserterror Ins('LTPSW A', 'D365 BASIC', 0, 0, true);
        Observer.ObserveError('insert');
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('insert|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('insert|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Control_RunInsert_SystemSet_NullApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW A');
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'D365 BASIC', 0);
        Clean();
        Commit();
        Observer.Expect('run result', 'No');
        Observer.Expect('run|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('run|code', 'DB:Ok');
        Observer.Expect('events', 'insert 1/0, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Control_RunInsert_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Commit();
        Log.Reset();
        ObserveRunInsert(Observer, 'LTPSW A', Null(), 'LTPSW B', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_RunInsertThenError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Commit();
        ObserveRunInsertThenError(Observer, 'LTPSW A', 'LTPSW B', 1);
        Clean();
        Commit();
        Observer.Expect('run result', 'No');
        Observer.Expect('run|text', 'after the insert');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('row exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_NoParentSetRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW B');
        Log.Reset();
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', Has('LTPSW A', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
        Observer.Expect('row exists', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Insert_NoRelatedSetRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
    begin
        Clean();
        NewSet('LTPSW A');
        Log.Reset();
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', Has('LTPSW A', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 1/1, modify 0/0, rename 0/0');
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
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel.Type := 1;
        Rel.Modify();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Observer.Observe('type', Format(Rel.Type));
        Clean();
        Commit();
        Observer.Expect('type', 'Exclude');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Modify_OrdinaryKeyChanged()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'LTPSW C';
        Rel."Related Scope" := 1;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'LTPSW C'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The Tenant Permission Set Rel. does not exist. Identification fields and values: App ID=''{00000000-0000-0000-0000-000000000000}'',Role ID=''LTPSW A'',Related App ID=''{00000000-0000-0000-0000-000000000000}'',Related Role ID=''LTPSW C''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Modify_OrdinaryKeyChangedSystemScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'LTPSW C';
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'LTPSW C'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Modify_OrdinaryScopeSystemNullApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Modify();
        Observer.ObserveError('modify');
        Observer.Observe('events', Log.Text());
        Observer.Observe('original row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('stored scope', StoredScope('LTPSW A', 'LTPSW B'));
        Clean();
        Commit();
        Observer.Expect('modify|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('modify|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Expect('original row', 'Yes');
        Observer.Expect('stored scope', 'Tenant');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Modify_ResultOrdinaryKeyChanged()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Role ID" := 'LTPSW C';
        Rel."Related Scope" := 1;
        Log.Reset();
        Observer.Observe('modify result', Format(Rel.Modify()));
        Observer.Observe('events', Log.Text());
        Clean();
        Commit();
        Observer.Expect('modify result', 'No');
        Observer.Expect('events', 'insert 0/0, modify 1/0, rename 0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Rename_TenantSet()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        NewSet('LTPSW C');
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Log.Reset();
        Rel.Rename(Null(), 'LTPSW A', Null(), 'LTPSW C');
        Observer.Observe('events', Log.Text());
        Observer.Observe('old row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'LTPSW C'));
        Clean();
        Commit();
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/1');
        Observer.Expect('old row', 'No');
        Observer.Expect('new row', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Rename_OrdinaryScopeSystemNullApp()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Log.Reset();
        asserterror Rel.Rename(Null(), 'LTPSW A', Null(), 'LTPSW C');
        Observer.ObserveError('rename');
        Observer.Observe('events', Log.Text());
        Observer.Observe('old row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', Has('LTPSW A', 'LTPSW C'));
        Clean();
        Commit();
        Observer.Expect('rename|text', 'The field ''App ID'' cannot be empty for permission sets of scope ''System''.');
        Observer.Expect('rename|code', 'DB:Ok');
        Observer.Expect('events', 'insert 0/0, modify 0/0, rename 1/0');
        Observer.Expect('old row', 'Yes');
        Observer.Expect('new row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Control_Rename_OrdinaryBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Clean();
        Seed();
        Rel.Get(Null(), 'LTPSW A', Null(), 'LTPSW B');
        Rel."Related Scope" := 0;
        Observer.Observe('rename result', Format(Rel.Rename(Null(), 'LTPSW A', BaseApp(), 'D365 BASIC')));
        Observer.Observe('old row', Has('LTPSW A', 'LTPSW B'));
        Observer.Observe('new row', HasApp('LTPSW A', BaseApp(), 'D365 BASIC'));
        Clean();
        Commit();
        Observer.Expect('rename result', 'Yes');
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
        TenantSet.Reset();
        TenantSet.SetRange("App ID", Null());
        TenantSet.SetFilter("Role ID", 'SUPER|SECURITY');
        TenantSet.DeleteAll();
    end;

    local procedure NewSet(RoleId: Code[20])
    begin
        NewSetRet(RoleId);
    end;

    local procedure NewSetRet(RoleId: Code[20]): Boolean
    var
        TenantSet: Record "Tenant Permission Set";
    begin
        TenantSet."App ID" := Null();
        TenantSet."Role ID" := RoleId;
        TenantSet.Name := RoleId;
        exit(TenantSet.Insert());
    end;

    local procedure HasSet(RoleId: Code[20]): Boolean
    var
        TenantSet: Record "Tenant Permission Set";
    begin
        exit(TenantSet.Get(Null(), RoleId));
    end;

    // Two tenant sets and the Include row LTPSW A -> LTPSW B (Tenant related scope), committed.
    local procedure Seed()
    begin
        NewSet('LTPSW A');
        NewSet('LTPSW B');
        Ins('LTPSW A', 'LTPSW B', 1, 0, true);
        Commit();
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

    local procedure InsRet(RoleId: Code[20]; RelatedRole: Code[20]; RelatedScope: Integer): Boolean
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        Rel."App ID" := Null();
        Rel."Role ID" := RoleId;
        Rel."Related App ID" := Null();
        Rel."Related Role ID" := RelatedRole;
        Rel."Related Scope" := RelatedScope;
        exit(Rel.Insert(true));
    end;

    local procedure Has(RoleId: Code[20]; RelatedRole: Code[20]): Text
    begin
        exit(HasApp(RoleId, Null(), RelatedRole));
    end;

    local procedure HasApp(RoleId: Code[20]; RelatedApp: Guid; RelatedRole: Code[20]): Text
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        exit(Format(Rel.Get(Null(), RoleId, RelatedApp, RelatedRole)));
    end;

    local procedure StoredScope(RoleId: Code[20]; RelatedRole: Code[20]): Text
    var
        Rel: Record "Tenant Permission Set Rel.";
    begin
        if Rel.Get(Null(), RoleId, Null(), RelatedRole) then
            exit(Format(Rel."Related Scope"));
        exit('none');
    end;

    // The write runs in Codeunit.Run, so the failure does not stop the test and no asserterror rolls the transaction back.
    local procedure ObserveRunInsert(var Observer: Codeunit "Probe Observer"; RoleId: Code[20]; RelatedApp: Guid; RelatedRole: Code[20]; RelatedScope: Integer)
    var
        Log: Codeunit "LT TenantRel Event Log";
        Rel: Record "Tenant Permission Set Rel.";
        Done: Boolean;
    begin
        Rel."App ID" := Null();
        Rel."Role ID" := RoleId;
        Rel."Related App ID" := RelatedApp;
        Rel."Related Role ID" := RelatedRole;
        Rel."Related Scope" := RelatedScope;
        Log.Reset();
        Done := Codeunit.Run(Codeunit::"LT TenantRel Insert Run", Rel);
        Observer.Observe('run result', Format(Done));
        Observer.ObserveError('run');
        Observer.Observe('events', Log.Text());
        Observer.Observe('row exists', HasApp(RoleId, RelatedApp, RelatedRole));
    end;

    local procedure ObserveRunInsertThenError(var Observer: Codeunit "Probe Observer"; RoleId: Code[20]; RelatedRole: Code[20]; RelatedScope: Integer)
    var
        Rel: Record "Tenant Permission Set Rel.";
        Done: Boolean;
    begin
        Rel."App ID" := Null();
        Rel."Role ID" := RoleId;
        Rel."Related App ID" := Null();
        Rel."Related Role ID" := RelatedRole;
        Rel."Related Scope" := RelatedScope;
        Done := Codeunit.Run(Codeunit::"LT TenantRel Insert Then Fail", Rel);
        Observer.Observe('run result', Format(Done));
        Observer.ObserveError('run');
        Observer.Observe('row exists', HasApp(RoleId, Null(), RelatedRole));
    end;
}
