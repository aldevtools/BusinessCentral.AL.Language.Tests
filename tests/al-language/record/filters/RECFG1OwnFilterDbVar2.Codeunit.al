// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: a Record variable reads and deletes with its own filter while another variable set a filter in group 1
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63052 "REC FG1 OF DbVar None After"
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

codeunit 63045 "REC FG1 OF DbVar None After"
{
    Subtype = Test;

    [Test]
    procedure Group1_OwnFilter_DbVar_NoOwnFilter()
    var
        R: Record "REC FG1 OF DbVar None After";
        S: Record "REC FG1 OF DbVar None After";
        N: Record "REC FG1 OF DbVar None After";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
         S.FilterGroup(1); S.SetRange(Flag, false); S.FilterGroup(0);
        O := 'R: ' + Read(R) + ' N: ' + V(N);
        R.DeleteAll();
        O += ' | del left=' + Left(R) + ' N: ' + Fresh();
        O += Clean();
        Observer.Observe('TRD_DbVar_None_After', O);
        Observer.Expect('TRD_DbVar_None_After', 'R: c=3 e=No first=1 ids=1,2,5, has=No g0={} g1={Flag: No} has1=Yes N: c=3 ids=1,2,5, g0={} g1={Flag: No} | del left=3,4,6, N: c=0 ids= g0={} g1={Flag: No} left={}');
        Observer.Verify();
    end;

    local procedure Read(var R: Record "REC FG1 OF DbVar None After") Out: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        Out := 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' first=';
        if R.FindFirst() then
            Out += Format(R.Id);
        Out += ' ids=' + Ids(R) + ' has=' + Format(R.HasFilter());
        R.FilterGroup(0);
        Out += ' g0={' + R.GetFilters() + '}';
        R.FilterGroup(1);
        Out += ' g1={' + R.GetFilters() + '} has1=' + Format(R.HasFilter());
        R.FilterGroup(Group);
    end;

    local procedure Left(var R: Record "REC FG1 OF DbVar None After") Out: Text
    var
        I: Integer;
    begin
        for I := 1 to 6 do
            if R.Get(I) then
                Out += Format(I) + ',';
    end;

    local procedure Ids(var R: Record "REC FG1 OF DbVar None After") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 OF DbVar None After") Out: Text
    var
        Group: Integer;
    begin
        Out := 'c=' + Format(R.Count()) + ' ids=' + Ids(R);
        Group := R.FilterGroup();
        R.FilterGroup(0);
        Out += ' g0={' + R.GetFilters() + '}';
        R.FilterGroup(1);
        Out += ' g1={' + R.GetFilters() + '}';
        R.FilterGroup(Group);
    end;

    local procedure Fresh(): Text
    var
        Row: Record "REC FG1 OF DbVar None After";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 OF DbVar None After";
        Y: Record "REC FG1 OF DbVar None After";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 OF DbVar None After";
        I: Integer;
    begin
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := 0 + I;
            Row.Tag := TagOf(I);
            Row.Flag := FlagOf(I);
            if Row.Insert() then;
        end;
    end;

    local procedure TagOf(I: Integer): Integer
    begin
        case I of
            1, 3, 5:
                exit(1);
            2, 4:
                exit(2);
        end;
        exit(3);
    end;

    local procedure FlagOf(I: Integer): Boolean
    begin
        exit(I in [3, 4, 6]);
    end;
}
