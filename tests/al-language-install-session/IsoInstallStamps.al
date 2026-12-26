// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures for IsoInstallStampTests.al (al-runner issue 11009): three install routines of this app write rows, and note the time just
//   before and 100 ms after each statement, before anything reads the rows.
// No Subtype = Install codeunit (check-install-triggers.py): the routines are three "Extension Triggers" subscribers, each in its own
//   codeunit, so they run in the order of the codeunit ids. The writes without a result (Insert(), Modify()) are the subject of the probe.
//   They cannot raise: StartOnce() writes a START row with `if Insert()`, and a routine that finds its START row writes nothing.
// BC versions: 27 - 29

table 79280 "LT ISO Buffered Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Routine; Integer) { }
        field(2; Form; Code[20]) { }
        field(3; Changed; Integer) { }
    }

    // Form before Routine: the primary key order differs from the order the routines write the rows in.
    keys { key(PK; Form, Routine) { Clustered = true; } key(Created; SystemCreatedAt) { } }
}

table 79281 "LT ISO Checked Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Routine; Integer) { }
        field(2; Form; Code[20]) { }
        field(3; Changed; Integer) { }
    }

    keys { key(PK; Routine, Form) { Clustered = true; } key(Created; SystemCreatedAt) { } }
}

table 79282 "LT ISO Copied Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Routine; Integer) { }
        field(2; Form; Code[20]) { }
        field(3; Changed; Integer) { }
    }

    keys { key(PK; Routine, Form) { Clustered = true; } key(Created; SystemCreatedAt) { } }
}

table 79283 "LT ISO Call"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Routine; Integer) { }
        field(2; Form; Code[20]) { }
        field(3; "Called At"; DateTime) { }
        field(4; "Next Statement At"; DateTime) { }
    }

    keys { key(PK; Routine, Form) { Clustered = true; } }
}

table 79284 "LT ISO Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Last Created"; DateTime) { FieldClass = FlowField; CalcFormula = max("LT ISO Checked Row".SystemCreatedAt); }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

query 79275 "LT ISO Created"
{
    elements
    {
        dataitem(Row; "LT ISO Checked Row")
        {
            column(Routine; Routine) { }
            column(Form; Form) { }
            column(CreatedAt; SystemCreatedAt) { }
        }
    }
}

codeunit 79275 "LT ISO Work"
{
    procedure StartOnce(Routine: Integer): Boolean
    var
        Call: Record "LT ISO Call";
    begin
        Call.Routine := Routine;
        Call.Form := 'START';
        Call."Called At" := CurrentDateTime();
        Call."Next Statement At" := Call."Called At";
        exit(Call.Insert());
    end;

    procedure Note(Routine: Integer; Form: Code[20]; CalledAt: DateTime)
    var
        Call: Record "LT ISO Call";
    begin
        Sleep(100);
        Call.Routine := Routine;
        Call.Form := Form;
        Call."Called At" := CalledAt;
        Call."Next Statement At" := CurrentDateTime();
        if Call.Insert() then;
    end;

    procedure RunRoutine(Routine: Integer)
    begin
        if not StartOnce(Routine) then
            exit;
        WriteBuffered(Routine);
        WriteChecked(Routine);
        CopyRow(Routine);
        CopyAllRows(Routine);
        ChangeRows(Routine);
        Sleep(100);
    end;

    procedure WriteBuffered(Routine: Integer)
    var
        Row: Record "LT ISO Buffered Row";
        Ref: RecordRef;
        CalledAt: DateTime;
    begin
        Row.Routine := Routine;
        Row.Form := 'INSERT';
        CalledAt := CurrentDateTime();
        Row.Insert();
        Note(Routine, Row.Form, CalledAt);

        Row.Form := 'INSERT TRUE';
        CalledAt := CurrentDateTime();
        Row.Insert(true);
        Note(Routine, Row.Form, CalledAt);

        Row.Form := 'RECORDREF';
        Ref.GetTable(Row);
        CalledAt := CurrentDateTime();
        Ref.Insert();
        Note(Routine, Row.Form, CalledAt);
    end;

    procedure WriteChecked(Routine: Integer)
    var
        Row: Record "LT ISO Checked Row";
        Ref: RecordRef;
        CalledAt: DateTime;
    begin
        Row.Routine := Routine;
        Row.Form := 'IF INSERT';
        CalledAt := CurrentDateTime();
        if Row.Insert() then
            Note(Routine, Row.Form, CalledAt);

        Row.Form := 'IF INSERT TRUE';
        CalledAt := CurrentDateTime();
        if Row.Insert(true) then
            Note(Routine, Row.Form, CalledAt);

        Row.Form := 'IF RECORDREF';
        Ref.GetTable(Row);
        CalledAt := CurrentDateTime();
        if Ref.Insert() then
            Note(Routine, Row.Form, CalledAt);

        Row.Form := 'PUBLISH';
        if Row.Insert() then;
    end;

    local procedure CopyRow(Routine: Integer)
    var
        Source: Record "LT ISO Checked Row";
        Target: Record "LT ISO Copied Row";
        Transfer: DataTransfer;
        CalledAt: DateTime;
    begin
        Transfer.SetTables(Database::"LT ISO Checked Row", Database::"LT ISO Copied Row");
        Transfer.AddFieldValue(Source.FieldNo(Routine), Target.FieldNo(Routine));
        Transfer.AddFieldValue(Source.FieldNo(Form), Target.FieldNo(Form));
        Transfer.AddSourceFilter(Source.FieldNo(Routine), '=%1', Routine);
        Transfer.AddSourceFilter(Source.FieldNo(Form), '=%1', 'PUBLISH');
        CalledAt := CurrentDateTime();
        Transfer.CopyRows();
        Note(Routine, 'COPYROWS', CalledAt);
    end;

    // The last routine copies the rows of all three in one call, under a constant Form.
    local procedure CopyAllRows(Routine: Integer)
    var
        Source: Record "LT ISO Checked Row";
        Target: Record "LT ISO Copied Row";
        Transfer: DataTransfer;
        CalledAt: DateTime;
    begin
        if Routine <> 3 then
            exit;
        Transfer.SetTables(Database::"LT ISO Checked Row", Database::"LT ISO Copied Row");
        Transfer.AddFieldValue(Source.FieldNo(Routine), Target.FieldNo(Routine));
        Transfer.AddConstantValue('ALL', Target.FieldNo(Form));
        Transfer.AddSourceFilter(Source.FieldNo(Routine), '%1..%2', 1, 3);
        Transfer.AddSourceFilter(Source.FieldNo(Form), '=%1', 'PUBLISH');
        CalledAt := CurrentDateTime();
        Transfer.CopyRows();
        Note(Routine, 'COPYALL', CalledAt);
    end;

    // The later routines change rows of the first one.
    local procedure ChangeRows(Routine: Integer)
    var
        Row: Record "LT ISO Checked Row";
        CalledAt: DateTime;
    begin
        if Routine = 2 then begin
            if Row.Get(1, 'IF INSERT') then begin
                Row.Changed := Routine;
                CalledAt := CurrentDateTime();
                Row.Modify();
                Note(Routine, 'MODIFY', CalledAt);
            end;
            if Row.Get(1, 'IF INSERT TRUE') then begin
                Row.Changed := Routine;
                CalledAt := CurrentDateTime();
                if Row.Modify(true) then
                    Note(Routine, 'IF MODIFY TRUE', CalledAt);
            end;
        end;
        if Routine = 3 then begin
            Row.SetRange(Routine, 1);
            Row.SetRange(Form, 'IF RECORDREF');
            CalledAt := CurrentDateTime();
            Row.ModifyAll(Changed, Routine);
            Note(Routine, 'MODIFYALL', CalledAt);
        end;
    end;
}

codeunit 79276 "LT ISO Install First"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Work: Codeunit "LT ISO Work";
    begin
        Work.RunRoutine(1);
    end;
}

codeunit 79277 "LT ISO Install Second"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Work: Codeunit "LT ISO Work";
    begin
        Work.RunRoutine(2);
    end;
}

codeunit 79278 "LT ISO Install Third"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Work: Codeunit "LT ISO Work";
    begin
        Work.RunRoutine(3);
    end;
}

codeunit 79279 "LT ISO Subs"
{
    // The row of routine 0: written while this app's install session opens the company, before its install code. In another session
    // the context differs, or the START row is there.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure WriteAtCompanyOpen()
    var
        Work: Codeunit "LT ISO Work";
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        if not Work.StartOnce(0) then
            exit;
        Work.WriteBuffered(0);
        Work.WriteChecked(0);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT ISO Checked Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure WriteFromTheInsertEvent(var Rec: Record "LT ISO Checked Row")
    var
        Row: Record "LT ISO Buffered Row";
        Work: Codeunit "LT ISO Work";
        CalledAt: DateTime;
    begin
        if Rec.IsTemporary() or (Rec.Form <> 'PUBLISH') then
            exit;
        Row.Routine := Rec.Routine;
        Row.Form := 'SUBSCRIBER';
        CalledAt := CurrentDateTime();
        Row.Insert();
        Work.Note(Row.Routine, Row.Form, CalledAt);
    end;
}
