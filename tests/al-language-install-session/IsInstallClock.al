// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert--method
// Scope: in-scope
// Fixtures for IsInstallClockTests.al (al-runner pull request 11291): when BC sets SystemCreatedAt of a row. Every cell makes a row,
// sleeps, and then makes a reference row with a checked insert. The install code is an "Extension Triggers" subscriber
// (check-install-triggers.py allows no new Subtype = Install codeunit).

table 79275 "LT ISC Row"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Code"; Code[50]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 79276 "LT ISC Ref"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Code"; Code[50]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 79277 "LT ISC Trig"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Code"; Code[50]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 79278 "LT ISC Src"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Code"; Code[50]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 79279 "LT ISC Dst"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Code"; Code[50]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 79270 "LT ISC Cells"
{
    procedure Reference(Cell: Code[50])
    var
        Ref: Record "LT ISC Ref";
    begin
        // A checked insert. It raises nothing: the install subscribers call this, and install code must not fail.
        Ref.Code := Cell;
        if Ref.Insert() then;
    end;

    procedure PlainInsert(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'PLAININSERT', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert().
        Sleep(1500);
        Reference(Cell);
    end;

    procedure InsertFalse(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'INSERTFALSE', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(false); // Unguarded on purpose: the measured form is a plain Insert(false).
        Sleep(1500);
        Reference(Cell);
    end;

    procedure InsertTrue(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'INSERTTRUE', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(true); // Unguarded on purpose: the measured form is a plain Insert(true).
        Sleep(1500);
        Reference(Cell);
    end;

    procedure InsertWithSystemId(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'INSERTWITHSYSTEMID', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.SystemId := CreateGuid();
        Row.Insert(true, true); // Unguarded on purpose: the measured form is a plain Insert with a given SystemId.
        Sleep(1500);
        Reference(Cell);
    end;

    procedure InsertInIf(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'INSERTINIF', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        if Row.Insert() then;
        Sleep(1500);
        Reference(Cell);
    end;

    procedure InsertAssigned(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Ok: Boolean;
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'INSERTASSIGNED', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Ok := Row.Insert();
        Sleep(1500);
        Reference(Cell);
    end;

    procedure RecordRefInsert(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Target: RecordRef;
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'RECORDREFINSERT', 1, MaxStrLen(Cell));
        Target.Open(Database::"LT ISC Row");
        Target.Field(1).Value := Cell;
        Target.Insert(); // Unguarded on purpose: the measured form is a plain RecordRef.Insert().
        Sleep(1500);
        Reference(Cell);
    end;

    procedure RecordRefInsertInIf(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Target: RecordRef;
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'RECORDREFINSERTINIF', 1, MaxStrLen(Cell));
        Target.Open(Database::"LT ISC Row");
        Target.Field(1).Value := Cell;
        if Target.Insert() then;
        Sleep(1500);
        Reference(Cell);
    end;

    procedure Loop(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        I: Integer;
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'LOOP', 1, MaxStrLen(Cell));
        for I := 1 to 3 do begin
            Clear(Row);
            Row.Code := CopyStr(Cell + Format(I), 1, MaxStrLen(Row.Code));
            Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert() in a loop.
            Sleep(1500);
        end;
        Reference(Cell);
    end;

    procedure ThenModify(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'THENMODIFY', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert(), then a plain Modify().
        Sleep(1500);
        Row.Qty := 1;
        Row.Modify();
        Sleep(1500);
        Reference(Cell);
    end;

    procedure CodeunitEnds(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'CODEUNITENDS', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Codeunit.Run(Codeunit::"LT ISC Insert And End", Row);
        Sleep(1500);
        Reference(Cell);
    end;

    procedure ThenCommit(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'THENCOMMIT', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert() before Commit().
        Sleep(1500);
        Commit();
        Sleep(1500);
        Reference(Cell);
    end;

    procedure ThenGet(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Other: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'THENGET', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert() before Get().
        Sleep(1500);
        Other.Get(Cell);
        Sleep(1500);
        Reference(Cell);
    end;

    procedure ThenFindSet(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Other: Record "LT ISC Row";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'THENFINDSET', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert() before FindSet().
        Sleep(1500);
        Other.SetRange("Code", Cell);
        if Other.FindSet() then;
        Sleep(1500);
        Reference(Cell);
    end;

    procedure ThenOtherTableWrite(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Trig: Record "LT ISC Src";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'THENOTHERTABLEWRITE', 1, MaxStrLen(Cell));
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert() before another table's write.
        Sleep(1500);
        Trig.Code := CopyStr(Cell + '-X', 1, MaxStrLen(Trig.Code));
        if Trig.Insert(false) then;
        Sleep(1500);
        Reference(Cell);
    end;

    procedure SubscriberPlainTrigger(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Trig: Record "LT ISC Trig";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'SUBSCRIBERPLAINTRIGGER', 1, MaxStrLen(Cell));
        Trig.Code := Cell;
        Trig.Insert(); // Unguarded on purpose: the measured form is a plain Insert() that runs a subscriber.
        Sleep(1500);
        Reference(Cell);
    end;

    procedure SubscriberUsedTrigger(Prefix: Text)
    var
        Row: Record "LT ISC Row";
        Trig: Record "LT ISC Trig";
        Cell: Code[50];
    begin
        Cell := CopyStr(Prefix + 'SUBSCRIBERUSEDTRIGGER', 1, MaxStrLen(Cell));
        Trig.Code := Cell;
        if Trig.Insert() then;
        Sleep(1500);
        Reference(Cell);
    end;
}

codeunit 79271 "LT ISC Insert And End"
{
    TableNo = "LT ISC Row";

    trigger OnRun()
    begin
        Rec.Insert(); // Unguarded on purpose: the measured form is a plain Insert() before the codeunit ends.
        Sleep(1500);
    end;
}

codeunit 79272 "LT ISC Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT ISC Trig", 'OnAfterInsertEvent', '', false, false)]
    local procedure TrigAfterInsert(var Rec: Record "LT ISC Trig")
    var
        Row: Record "LT ISC Row";
    begin
        Row.Code := Rec.Code;
        Row.Insert(); // Unguarded on purpose: the measured form is a plain Insert() inside a subscriber.
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Cells: Codeunit "LT ISC Cells";
        Row: Record "LT ISC Row";
        Done: Record "LT ISC Ref";
        Src: Record "LT ISC Src";
        Dst: Record "LT ISC Dst";
        Transfer: DataTransfer;
    begin
        // The tables are shared by the companies: the first company makes the rows.
        if Done.Get('I-PLAININSERT') then
            exit;
        Cells.PlainInsert('I-');
        Cells.InsertFalse('I-');
        Cells.InsertTrue('I-');
        Cells.InsertWithSystemId('I-');
        Cells.InsertInIf('I-');
        Cells.InsertAssigned('I-');
        Cells.RecordRefInsert('I-');
        Cells.RecordRefInsertInIf('I-');
        Cells.Loop('I-');
        Cells.ThenModify('I-');
        Cells.CodeunitEnds('I-');
        Cells.ThenCommit('I-');
        Cells.ThenGet('I-');
        Cells.ThenFindSet('I-');
        Cells.ThenOtherTableWrite('I-');
        Cells.SubscriberPlainTrigger('I-');
        Cells.SubscriberUsedTrigger('I-');

        Src.Code := 'I-COPYROWS';
        if Src.Insert() then;
        Sleep(1500);
        Transfer.SetTables(Database::"LT ISC Src", Database::"LT ISC Dst");
        Transfer.AddFieldValue(Src.FieldNo("Code"), Dst.FieldNo("Code"));
        Transfer.AddSourceFilter(Src.FieldNo("Code"), '=%1', Src.Code);
        Transfer.CopyRows();
        Sleep(1500);
        Cells.Reference('I-COPYROWS');

        // Last statement of the per-company install code: the per-database install code makes the reference row.
        Row.Code := 'I-TWOPARTS';
        Row.Insert(); // Unguarded on purpose (a plain Insert() is measured); the Done.Get above stops a second run.
        Sleep(1500);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerDatabase', '', false, false)]
    local procedure InstallPerDatabase()
    var
        Cells: Codeunit "LT ISC Cells";
        Done: Record "LT ISC Ref";
    begin
        if Done.Get('I-TWOPARTS') then
            exit;
        Sleep(1500);
        Cells.Reference('I-TWOPARTS');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        InstallSessionRow('OPEN-');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    begin
        InstallSessionRow('LOGIN-');
    end;

    local procedure InstallSessionRow(Prefix: Text)
    var
        Cells: Codeunit "LT ISC Cells";
        Row: Record "LT ISC Row";
        Cell: Code[50];
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        Cell := CopyStr(Prefix + CompanyName(), 1, MaxStrLen(Cell));
        if Row.Get(Cell) then
            exit;
        Row.Code := Cell;
        Row.Insert(); // Unguarded on purpose (a plain Insert() is measured); the Row.Get above stops a second insert.
        Sleep(1500);
        Cells.Reference(Cell);
    end;
}
