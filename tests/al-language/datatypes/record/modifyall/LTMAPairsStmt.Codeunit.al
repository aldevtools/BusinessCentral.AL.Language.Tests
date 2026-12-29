// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
// Scope: in-scope
// Fixtures used: none.
// Probe (al-runner issue 10437): Record.ModifyAll with two field and value pairs, written in one statement (no Modify
// subscriber, no Modify trigger runs) against row by row (BC 30).
// NO CI LEG OF THIS REPOSITORY RUNS BC 30. Everything is behind #if BC30PLUS, so no leg compiles or runs this file today.
// The expected values are what a local container, BC 30.0.60403.0, showed (2026-12-23).
// BC versions: 30

#if BC30PLUS
table 96054 "LT MA Stmt Plain"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Txt"; Text[10]) { }
        field(3; "Int"; Integer) { }
        field(4; "Dat"; Date) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(U; "Txt") { Unique = true; }
    }
}

table 96055 "LT MA Stmt Trigger"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Txt"; Text[10]) { }
        field(3; "Int"; Integer) { }
        field(4; "Dat"; Date) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(U; "Txt") { Unique = true; }
    }

    trigger OnModify()
    begin
    end;
}

codeunit 96059 "LT MA Stmt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure O1_OneStatementShowsTheCallersRecord()
    var
        Row: Record "LT MA Stmt Plain";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Row."Txt" := 'x' + Format(I);
            Row."Int" := I;
            Row.Insert();
        end;
        Commit();
        asserterror Row.ModifyAll("Txt", 'dup', "Int", 77);
        Expect('There is already a record in table LT MA Stmt Plain that has the same values in a unique index for the following fields: Txt=''x2''');
    end;

    [Test]
    procedure O2_OneStatementWithAClearedRecord()
    var
        Row: Record "LT MA Stmt Plain";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Row."Txt" := 'x' + Format(I);
            Row."Int" := I;
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        asserterror Row.ModifyAll("Txt", 'dup', "Int", 77, true);
        Expect('There is already a record in table LT MA Stmt Plain that has the same values in a unique index for the following fields: Txt=''''');
    end;

    [Test]
    procedure O3_TriggerNotRunShowsTheCallersRecord()
    var
        Row: Record "LT MA Stmt Trigger";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Row."Txt" := 'x' + Format(I);
            Row."Int" := I;
            Row.Insert();
        end;
        Commit();
        asserterror Row.ModifyAll("Txt", 'dup', "Int", 77);
        Expect('There is already a record in table LT MA Stmt Trigger that has the same values in a unique index for the following fields: Txt=''x2''');
    end;

    [Test]
    procedure O4_RowByRowShowsTheRowsNewValue()
    var
        Row: Record "LT MA Stmt Trigger";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Row."Txt" := 'x' + Format(I);
            Row."Int" := I;
            Row.Insert();
        end;
        Commit();
        asserterror Row.ModifyAll("Txt", 'dup', "Int", 77, true);
        Expect('There is already a record in table LT MA Stmt Trigger that has the same values in a unique index for the following fields: Txt=''dup''');
    end;

    [Test]
    procedure O5_OldDateWithNoRowTriggerNotRun()
    var
        Row: Record "LT MA Stmt Trigger";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Row."Txt" := 'x' + Format(I);
            Row."Int" := I;
            Row.Insert();
        end;
        Commit();
        Row.SetRange("No.", 99);
        asserterror Row.ModifyAll("Int", 50, "Dat", 17530101D);
        Expect('Cannot write the value 01/01/1753 to the field Dat in the table LT MA Stmt Trigger because the value is either too long or the content is invalid.');
    end;

    [Test]
    procedure O6_OldDateWithNoRowRowByRow()
    var
        Row: Record "LT MA Stmt Trigger";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := I;
            Row."Txt" := 'x' + Format(I);
            Row."Int" := I;
            Row.Insert();
        end;
        Commit();
        Row.SetRange("No.", 99);
        Row.ModifyAll("Int", 50, "Dat", 17530101D, true);
    end;

    local procedure Expect(Expected: Text)
    begin
        if GetLastErrorText() <> Expected then
            Error('Expected <%1>, got <%2>.', Expected, GetLastErrorText());
    end;
}
#endif
