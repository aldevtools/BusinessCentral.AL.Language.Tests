// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: install code writes what it reads; each place has its own table
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: install code sets a filter in group 1 by a table trigger, a FieldRef, and a try function that stops
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 64000 "REC FG1 IN TT Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 64001 "REC FG1 IN FR Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 64002 "REC FG1 IN TRY Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 64003 "REC FG1 IN Trig"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    var
        S: Record "REC FG1 IN TT Rows";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

codeunit 64000 "REC FG1 IN Act TT"
{
    procedure RunIt()
    var
        S, N, M : Record "REC FG1 IN TT Rows";
        W: Codeunit "REC FG1 IN Writer";
        Trig: Record "REC FG1 IN Trig";
        I: Integer;
        O: Text;
    begin
        for I := 1 to 6 do begin
            S.Id := I;
            S.Tag := I mod 2;
            S.Flag := I > 2;
            if S.Insert() then;
        end;
        Trig.Id := 1;
        if Trig.Insert(true) then;
        N.FilterGroup(1);
        O := 'in install: second c=' + Format(M.Count()) + ' N g1c=' + Format(N.Count()) + ' g1={' + N.GetFilters() + '}';
        N.FilterGroup(0);
        W.Put('TT-1SECOND', O);
    end;
}

codeunit 64001 "REC FG1 IN Act FR"
{
    procedure RunIt()
    var
        S, N, M : Record "REC FG1 IN FR Rows";
        W: Codeunit "REC FG1 IN Writer";
        R: RecordRef;
        F: FieldRef;
        I: Integer;
        O: Text;
    begin
        for I := 1 to 6 do begin
            S.Id := I;
            S.Tag := I mod 2;
            S.Flag := I > 2;
            if S.Insert() then;
        end;
        R.Open(Database::"REC FG1 IN FR Rows");
        R.FilterGroup(1);
        F := R.Field(3);
        F.SetRange(false);
        R.FilterGroup(0);
        R.Close();
        N.FilterGroup(1);
        O := 'in install: second c=' + Format(M.Count()) + ' N g1c=' + Format(N.Count()) + ' g1={' + N.GetFilters() + '}';
        N.FilterGroup(0);
        W.Put('FR-1SECOND', O);
    end;
}

codeunit 64003 "REC FG1 IN Act TRY"
{
    procedure RunIt()
    var
        S, N, M : Record "REC FG1 IN TRY Rows";
        W: Codeunit "REC FG1 IN Writer";
        I: Integer;
        O: Text;
    begin
        for I := 1 to 6 do begin
            S.Id := I;
            S.Tag := I mod 2;
            S.Flag := I > 2;
            if S.Insert() then;
        end;
        if not SetThenStop() then;
        N.FilterGroup(1);
        O := 'in install: second c=' + Format(M.Count()) + ' N g1c=' + Format(N.Count()) + ' g1={' + N.GetFilters() + '}';
        N.FilterGroup(0);
        W.Put('TRY-1SECOND', O);
    end;

    [TryFunction]
    local procedure SetThenStop()
    var
        S: Record "REC FG1 IN TRY Rows";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
        Error('stop');
    end;
}

codeunit 64004 "REC FG1 IN Test TT"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_TableTrigger()
    var
        Res: Record "REC FG1 IN Result";
        N: Record "REC FG1 IN TT Rows";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        if Res.Get('TT-1SECOND') then
            O := Res.Value;
        O += ' | test: c=' + Format(N.Count());
        N.FilterGroup(1);
        O += ' g1c=' + Format(N.Count()) + ' g1={' + N.GetFilters() + '}';
        N.FilterGroup(0);
        Observer.Observe('TIN_Test_TT', O);
        Observer.Expect('TIN_Test_TT', 'in install: second c=2 N g1c=2 g1={Flag: No} | test: c=6 g1c=6 g1={}');
        Observer.Verify();
    end;
}

codeunit 64005 "REC FG1 IN Test FR"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_FieldRef()
    var
        Res: Record "REC FG1 IN Result";
        N: Record "REC FG1 IN FR Rows";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        if Res.Get('FR-1SECOND') then
            O := Res.Value;
        O += ' | test: c=' + Format(N.Count());
        N.FilterGroup(1);
        O += ' g1c=' + Format(N.Count()) + ' g1={' + N.GetFilters() + '}';
        N.FilterGroup(0);
        Observer.Observe('TIN_Test_FR', O);
        Observer.Expect('TIN_Test_FR', 'in install: second c=2 N g1c=2 g1={Flag: No} | test: c=6 g1c=6 g1={}');
        Observer.Verify();
    end;
}

codeunit 64006 "REC FG1 IN Test TRY"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_SetterStops()
    var
        Res: Record "REC FG1 IN Result";
        N: Record "REC FG1 IN TRY Rows";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        if Res.Get('TRY-1SECOND') then
            O := Res.Value;
        O += ' | test: c=' + Format(N.Count());
        N.FilterGroup(1);
        O += ' g1c=' + Format(N.Count()) + ' g1={' + N.GetFilters() + '}';
        N.FilterGroup(0);
        Observer.Observe('TIN_Test_TRY', O);
        Observer.Expect('TIN_Test_TRY', 'in install: second c=2 N g1c=2 g1={Flag: No} | test: c=6 g1c=6 g1={}');
        Observer.Verify();
    end;
}
