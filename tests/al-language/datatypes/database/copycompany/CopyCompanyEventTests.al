// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); CopyCompanyEventObjects.al (static Company subscribers 92184 that log to the in-memory log 92183 while armed)
// Probe: which Company table events Database.CopyCompany raises, in which order relative to the copied rows, and what a subscriber sees
//   (al-runtime-rs: the Y22 CopyCompany cases stopped running when corpus codeunit 73603 added a static Company OnBeforeInsertEvent subscriber).
//   Each test arms the log, runs one statement and observes the entries. The control is a plain Company.Insert.
// BC result (measured on BC 27.5, 28.5 and 29.0 in a standalone app first, the same on all three):
//   - Database.CopyCompany raises OnBeforeInsertEvent, then OnAfterInsertEvent of the Company table, both with RunTrigger = true, the same
//     with and without an open write transaction. No modify, delete or rename event, and no insert event of the copied per-company rows.
//   - OnBeforeInsertEvent: Rec.Name is the destination name, Display Name and Business Profile Id are empty, Evaluation Company is the
//     source's, Id is null; the destination company does not exist yet. OnAfterInsertEvent: Id is set, the company exists and already holds
//     the copied rows. After the copy the destination keeps an empty Display Name.
//   - A Display Name the OnBeforeInsertEvent subscriber sets is stored, for CopyCompany as for a plain Insert.
//   - An error in either subscriber fails the copy; no destination company remains.
//   - Missing source: no event. Existing destination: OnBeforeInsertEvent runs (the destination exists and has its rows), then the
//     "already exists" error; no OnAfterInsertEvent.
//   - Report "Copy Company" (357): the CopyCompany pair, then OnBeforeModifyEvent and OnAfterModifyEvent (RunTrigger false) that set the
//     Display Name to the new company name.
//   - Control: Company.Insert(false) and Insert(true) raise OnBeforeInsertEvent and OnAfterInsertEvent with that RunTrigger.
//   Measured in the standalone app only, not here: with GetDatabaseTableTriggerSetup and GetGlobalTableTriggerMask on for Company,
//   CopyCompany raises OnGlobalInsert, then OnDatabaseInsert, between the two table events; a plain Company.Insert raises only
//   OnDatabaseInsert. The setup is asked once per session at the first Company write and not again after a BindSubscription, so a
//   corpus test cannot switch it on without changing every Company write of the corpus run.
//   One scenario per test codeunit, as in Y22CopyCompany.al: several company creations in one test codeunit lost the test session on the
//   local BC 28.5 leg (each company insert takes about half a minute in the corpus app). In the corpus app the local websocket runner also
//   lost its session ("Transaction was rolled back by the server", on 29.0 "An unexpected error occurred after a database command was
//   cancelled": a SQL command timeout on a loaded machine) after three to five company-creating codeunits in one run; every codeunit here
//   ran clean in a smaller run, with the same values as in the standalone app.
// BC versions: 27 - 29
codeunit 92187 "LT CCE Control Insert False"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    local procedure InsertOne(Name: Text; RunTrigger: Boolean)
    var
        Company: Record Company;
    begin
        Company.Init();
        Company.Name := CopyStr(Name, 1, MaxStrLen(Company.Name));
        Company."Display Name" := 'LT CCE Ctl Display';
        Company."Evaluation Company" := true;
        Company."Business Profile Id" := 'LT CCE Profile';
        Company.Insert(RunTrigger);
    end;

    [Test]
    procedure Control_InsertFalse_BeforeAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE Ctl A');
        Commit();
        Log.Arm(false, '');
        InsertOne('LT CCE Ctl A', false);
        Log.Disarm();
        Observer.Observe('insert false', Log.Take());
        Observer.Observe('company', Helper.Describe('LT CCE Ctl A'));
        Helper.Drop('LT CCE Ctl A');
        Commit();
        Observer.Expect('insert false', '[BeforeInsert:LT CCE Ctl A|disp=LT CCE Ctl Display|eval=Yes|bp=LT CCE Profile|idnull=Yes|rt=No|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE Ctl A|disp=LT CCE Ctl Display|eval=Yes|bp=LT CCE Profile|idnull=No|rt=No|tmp=No|co=+1|exists=Yes|rows=0;]');
        Observer.Expect('company', 'disp=LT CCE Ctl Display|eval=Yes|rows=0');
        Observer.Verify();
    end;
}

codeunit 92188 "LT CCE Control Insert True"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    local procedure InsertOne(Name: Text; RunTrigger: Boolean)
    var
        Company: Record Company;
    begin
        Company.Init();
        Company.Name := CopyStr(Name, 1, MaxStrLen(Company.Name));
        Company."Display Name" := 'LT CCE Ctl Display';
        Company."Evaluation Company" := true;
        Company."Business Profile Id" := 'LT CCE Profile';
        Company.Insert(RunTrigger);
    end;

    [Test]
    procedure Control_InsertTrue_BeforeAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE Ctl B');
        Commit();
        Log.Arm(false, '');
        InsertOne('LT CCE Ctl B', true);
        Log.Disarm();
        Observer.Observe('insert true', Log.Take());
        Helper.Drop('LT CCE Ctl B');
        Commit();
        Observer.Expect('insert true', '[BeforeInsert:LT CCE Ctl B|disp=LT CCE Ctl Display|eval=Yes|bp=LT CCE Profile|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE Ctl B|disp=LT CCE Ctl Display|eval=Yes|bp=LT CCE Profile|idnull=No|rt=Yes|tmp=No|co=+1|exists=Yes|rows=0;]');
        Observer.Verify();
    end;
}

codeunit 92189 "LT CCE Control Sets Display"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    local procedure InsertOne(Name: Text; RunTrigger: Boolean)
    var
        Company: Record Company;
    begin
        Company.Init();
        Company.Name := CopyStr(Name, 1, MaxStrLen(Company.Name));
        Company."Display Name" := 'LT CCE Ctl Display';
        Company."Evaluation Company" := true;
        Company."Business Profile Id" := 'LT CCE Profile';
        Company.Insert(RunTrigger);
    end;

    [Test]
    procedure Control_SubscriberSetsDisplayName_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE Ctl C');
        Commit();
        Log.Arm(true, '');
        InsertOne('LT CCE Ctl C', false);
        Log.Disarm();
        Observer.Observe('insert', Log.Take());
        Observer.Observe('company', Helper.Describe('LT CCE Ctl C'));
        Helper.Drop('LT CCE Ctl C');
        Commit();
        Observer.Expect('insert', '[BeforeInsert:LT CCE Ctl C|disp=LT CCE Ctl Display|eval=Yes|bp=LT CCE Profile|idnull=Yes|rt=No|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE Ctl C|disp=LT CCE Set By Sub|eval=Yes|bp=LT CCE Profile|idnull=No|rt=No|tmp=No|co=+1|exists=Yes|rows=0;]');
        Observer.Expect('company', 'disp=LT CCE Set By Sub|eval=Yes|rows=0');
        Observer.Verify();
    end;
}

codeunit 92190 "LT CCE Copy Committed"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_Committed_BeforeAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE A Src');
        Helper.Drop('LT CCE A Dst');
        Helper.MakeSource('LT CCE A Src');
        Commit();
        Log.Arm(false, '');
        Database.CopyCompany('LT CCE A Src', 'LT CCE A Dst');
        Log.Disarm();
        Observer.Observe('copy', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE A Dst'));
        Observer.Observe('source', Helper.Describe('LT CCE A Src'));
        Helper.Drop('LT CCE A Src');
        Helper.Drop('LT CCE A Dst');
        Commit();
        Observer.Expect('copy', '[BeforeInsert:LT CCE A Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE A Dst|disp=|eval=Yes|bp=|idnull=No|rt=Yes|tmp=No|co=+1|exists=Yes|rows=3;]');
        Observer.Expect('destination', 'disp=|eval=Yes|rows=3');
        Observer.Expect('source', 'disp=LT CCE Source Display|eval=Yes|rows=3');
        Observer.Verify();
    end;
}

codeunit 92191 "LT CCE Copy Write Transaction"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_InWriteTransaction_BeforeAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Shared: Record "LT CCE Shared";
    begin
        Helper.Drop('LT CCE B Src');
        Helper.Drop('LT CCE B Dst');
        Shared.DeleteAll();
        Helper.MakeSource('LT CCE B Src');
        Commit();
        Shared.No := 2;
        Shared.Insert();
        Log.Arm(false, '');
        Database.CopyCompany('LT CCE B Src', 'LT CCE B Dst');
        Log.Disarm();
        Observer.Observe('copy', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE B Dst'));
        asserterror Error('LT CCE roll back');
        Observer.Observe('after rollback', Helper.Describe('LT CCE B Dst') + '|shared ' + Format(Shared.Count()));
        Helper.Drop('LT CCE B Src');
        Helper.Drop('LT CCE B Dst');
        Shared.DeleteAll();
        Commit();
        Observer.Expect('copy', '[BeforeInsert:LT CCE B Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE B Dst|disp=|eval=Yes|bp=|idnull=No|rt=Yes|tmp=No|co=+1|exists=Yes|rows=3;]');
        Observer.Expect('destination', 'disp=|eval=Yes|rows=3');
        Observer.Expect('after rollback', 'no company|shared 0');
        Observer.Verify();
    end;
}

codeunit 92192 "LT CCE Copy Sets Display"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_SubscriberSetsDisplayName_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE C Src');
        Helper.Drop('LT CCE C Dst');
        Helper.MakeSource('LT CCE C Src');
        Commit();
        Log.Arm(true, '');
        Database.CopyCompany('LT CCE C Src', 'LT CCE C Dst');
        Log.Disarm();
        Observer.Observe('copy', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE C Dst'));
        Observer.Observe('source', Helper.Describe('LT CCE C Src'));
        Helper.Drop('LT CCE C Src');
        Helper.Drop('LT CCE C Dst');
        Commit();
        Observer.Expect('copy', '[BeforeInsert:LT CCE C Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE C Dst|disp=LT CCE Set By Sub|eval=Yes|bp=|idnull=No|rt=Yes|tmp=No|co=+1|exists=Yes|rows=3;]');
        Observer.Expect('destination', 'disp=LT CCE Set By Sub|eval=Yes|rows=3');
        Observer.Expect('source', 'disp=LT CCE Source Display|eval=Yes|rows=3');
        Observer.Verify();
    end;
}

codeunit 92193 "LT CCE Copy Error Before"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_ErrorInBeforeInsert_NoCompany()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT CCE Copy Runner";
    begin
        Helper.Drop('LT CCE D Src');
        Helper.Drop('LT CCE D Dst');
        Helper.MakeSource('LT CCE D Src');
        Commit();
        Log.Arm(false, 'before');
        Runner.Setup('LT CCE D Src', 'LT CCE D Dst');
        Observer.Observe('run', Format(Runner.Run()));
        Log.Disarm();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('copy', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE D Dst'));
        Helper.Drop('LT CCE D Src');
        Helper.Drop('LT CCE D Dst');
        Commit();
        Observer.Expect('run', 'No');
        Observer.Expect('error', 'LT CCE subscriber error in before');
        Observer.Expect('copy', '[BeforeInsert:LT CCE D Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;]');
        Observer.Expect('destination', 'no company');
        Observer.Verify();
    end;
}

codeunit 92194 "LT CCE Copy Error After"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_ErrorInAfterInsert_NoCompany()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT CCE Copy Runner";
    begin
        Helper.Drop('LT CCE E Src');
        Helper.Drop('LT CCE E Dst');
        Helper.MakeSource('LT CCE E Src');
        Commit();
        Log.Arm(false, 'after');
        Runner.Setup('LT CCE E Src', 'LT CCE E Dst');
        Observer.Observe('run', Format(Runner.Run()));
        Log.Disarm();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('copy', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE E Dst'));
        Helper.Drop('LT CCE E Src');
        Helper.Drop('LT CCE E Dst');
        Commit();
        Observer.Expect('run', 'No');
        Observer.Expect('error', 'LT CCE subscriber error in after');
        Observer.Expect('copy', '[BeforeInsert:LT CCE E Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE E Dst|disp=|eval=Yes|bp=|idnull=No|rt=Yes|tmp=No|co=+1|exists=Yes|rows=3;]');
        Observer.Expect('destination', 'no company');
        Observer.Verify();
    end;
}

codeunit 92195 "LT CCE Copy Missing Source"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_MissingSource_NoEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE F Dst');
        Commit();
        Log.Arm(false, '');
        asserterror Database.CopyCompany('LT CCE F No Such', 'LT CCE F Dst');
        Log.Disarm();
        Observer.ObserveError('missing source');
        Observer.Observe('missing source log', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE F Dst'));
        Observer.Expect('missing source|text', 'The Company does not exist. Identification fields and values: Name=''LT CCE F No Such''');
        Observer.Expect('missing source|code', 'DB:RecordNotFound');
        Observer.Expect('missing source log', '[]');
        Observer.Expect('destination', 'no company');
        Observer.Verify();
    end;
}

codeunit 92196 "LT CCE Copy Existing Dest"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";

    [Test]
    procedure CopyCompany_ExistingDestination_BeforeInsertOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Drop('LT CCE G Src');
        Helper.Drop('LT CCE G Dst');
        Helper.MakeSource('LT CCE G Src');
        Helper.MakeSource('LT CCE G Dst');
        Commit();
        Log.Arm(false, '');
        asserterror Database.CopyCompany('LT CCE G Src', 'LT CCE G Dst');
        Log.Disarm();
        Observer.ObserveError('existing destination');
        Observer.Observe('existing destination log', Log.Take());
        Helper.Drop('LT CCE G Src');
        Helper.Drop('LT CCE G Dst');
        Commit();
        Observer.Expect('existing destination|text', 'The record in table Company already exists. Identification fields and values: Name=''LT CCE G Dst''');
        Observer.Expect('existing destination|code', 'DB:RecordExists');
        Observer.Expect('existing destination log', '[BeforeInsert:LT CCE G Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=Yes|rows=3;]');
        Observer.Verify();
    end;
}

codeunit 92197 "LT CCE Copy Report"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT CCE Helper";
        Log: Codeunit "LT CCE Log";
        Messages: Text;

    [Test]
    [HandlerFunctions('MessageHandler')]
    procedure CopyCompany_Report_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        Helper.Drop('LT CCE H Src');
        Helper.Drop('LT CCE H Dst');
        Helper.MakeSource('LT CCE H Src');
        Commit();
        Messages := '';
        Log.Arm(false, '');
        Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="Copy Company" id="357"><Options><Field name="NewCompanyName">LT CCE H Dst</Field></Options><DataItems><DataItem name="Company">VERSION(1) SORTING(Field1) WHERE(Field1=1(LT CCE H Src))</DataItem></DataItems></ReportParameters>';
        Report.Execute(Report::"Copy Company", Parameters);
        Log.Disarm();
        Observer.Observe('report', Log.Take());
        Observer.Observe('destination', Helper.Describe('LT CCE H Dst'));
        Observer.Observe('messages', Messages);
        Helper.Drop('LT CCE H Src');
        Helper.Drop('LT CCE H Dst');
        Commit();
        Observer.Expect('report', '[BeforeInsert:LT CCE H Dst|disp=|eval=Yes|bp=|idnull=Yes|rt=Yes|tmp=No|co=+0|exists=No|rows=-;AfterInsert:LT CCE H Dst|disp=|eval=Yes|bp=|idnull=No|rt=Yes|tmp=No|co=+1|exists=Yes|rows=3;BeforeModify:LT CCE H Dst|disp=LT CCE H Dst|eval=Yes|bp=|idnull=No|rt=No|tmp=No|co=+1|exists=Yes|rows=3;AfterModify:LT CCE H Dst|disp=LT CCE H Dst|eval=Yes|bp=|idnull=No|rt=No|tmp=No|co=+1|exists=Yes|rows=3;]');
        Observer.Expect('destination', 'disp=LT CCE H Dst|eval=Yes|rows=3');
        Observer.Expect('messages', 'Company LT CCE H Src has been copied successfully.;');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Messages += Text + ';';
    end;
}
