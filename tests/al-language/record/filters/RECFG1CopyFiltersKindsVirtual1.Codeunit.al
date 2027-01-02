// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: no own object; the platform tables are wiped in group 1 after every step
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: CopyFilters from source groups -1, 1, 2 and 10 into target groups 0, 1, 2, 10 and -1: the Integer, Date and AllObj tables
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

codeunit 63119 "REC FG1 CF AllObj S1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_AllObj_SourceGroup1()
    var
        Src: Record AllObj;
        Dst: Record AllObj;
        N: Record AllObj;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_AllObj_S1', O);
        Observer.Expect('TCP_AllObj_S1', ' t0: fg=1 dst=1[Object ID: 1..9] src=1[Object ID: 1..9] n=1[Object ID: 1..9]; t1: fg=1 dst=1[Object Type: Table, Object ID: 1..9] src=1[Object Type: Table, Object ID: 1..9] n=1[Object Type: Table, Object ID: 1..9]; t2: fg=1 dst=1[Object ID: 1..9] src=1[Object ID: 1..9] n=1[Object ID: 1..9]; t10: fg=1 dst=1[Object ID: 1..9] src=1[Object ID: 1..9] n=1[Object ID: 1..9]; t-1: fg=1 dst=1[Object ID: 1..9] src=1[Object ID: 1..9] n=1[Object ID: 1..9];');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record AllObj;
    begin
        Z.FilterGroup(1);
        Z.SetRange("Object ID"); Z.SetRange("Object Type");
    end;

    local procedure Dump(var R: Record AllObj) Out: Text
    var
        Group: Integer;
        G: Integer;
        I: Integer;
    begin
        Group := R.FilterGroup();
        for I := 1 to 5 do begin
            case I of
                1:
                    G := -1;
                2:
                    G := 0;
                3:
                    G := 1;
                4:
                    G := 2;
                5:
                    G := 10;
            end;
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Out += Format(G) + '[' + R.GetFilters() + ']';
        end;
        R.FilterGroup(Group);
    end;
}

codeunit 63120 "REC FG1 CF AllObj S10"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_AllObj_SourceGroup10()
    var
        Src: Record AllObj;
        Dst: Record AllObj;
        N: Record AllObj;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(10); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(10); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(10); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(10); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(10); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_AllObj_S10', O);
        Observer.Expect('TCP_AllObj_S10', ' t0: fg=10 dst=10[Object ID: 1..9] src=10[Object ID: 1..9] n=; t1: fg=10 dst=1[Object Type: Table]10[Object ID: 1..9] src=1[Object Type: Table]10[Object ID: 1..9] n=1[Object Type: Table]; t2: fg=10 dst=10[Object ID: 1..9] src=10[Object ID: 1..9] n=; t10: fg=10 dst=10[Object ID: 1..9] src=10[Object ID: 1..9] n=; t-1: fg=10 dst=10[Object ID: 1..9] src=10[Object ID: 1..9] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record AllObj;
    begin
        Z.FilterGroup(1);
        Z.SetRange("Object ID"); Z.SetRange("Object Type");
    end;

    local procedure Dump(var R: Record AllObj) Out: Text
    var
        Group: Integer;
        G: Integer;
        I: Integer;
    begin
        Group := R.FilterGroup();
        for I := 1 to 5 do begin
            case I of
                1:
                    G := -1;
                2:
                    G := 0;
                3:
                    G := 1;
                4:
                    G := 2;
                5:
                    G := 10;
            end;
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Out += Format(G) + '[' + R.GetFilters() + ']';
        end;
        R.FilterGroup(Group);
    end;
}

codeunit 63122 "REC FG1 CF AllObj S2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_AllObj_SourceGroup2()
    var
        Src: Record AllObj;
        Dst: Record AllObj;
        N: Record AllObj;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(2); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(2); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(2); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(2); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(2); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_AllObj_S2', O);
        Observer.Expect('TCP_AllObj_S2', ' t0: fg=2 dst=2[Object ID: 1..9] src=2[Object ID: 1..9] n=; t1: fg=2 dst=1[Object Type: Table]2[Object ID: 1..9] src=1[Object Type: Table]2[Object ID: 1..9] n=1[Object Type: Table]; t2: fg=2 dst=2[Object ID: 1..9] src=2[Object ID: 1..9] n=; t10: fg=2 dst=2[Object ID: 1..9] src=2[Object ID: 1..9] n=; t-1: fg=2 dst=2[Object ID: 1..9] src=2[Object ID: 1..9] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record AllObj;
    begin
        Z.FilterGroup(1);
        Z.SetRange("Object ID"); Z.SetRange("Object Type");
    end;

    local procedure Dump(var R: Record AllObj) Out: Text
    var
        Group: Integer;
        G: Integer;
        I: Integer;
    begin
        Group := R.FilterGroup();
        for I := 1 to 5 do begin
            case I of
                1:
                    G := -1;
                2:
                    G := 0;
                3:
                    G := 1;
                4:
                    G := 2;
                5:
                    G := 10;
            end;
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Out += Format(G) + '[' + R.GetFilters() + ']';
        end;
        R.FilterGroup(Group);
    end;
}

codeunit 63123 "REC FG1 CF AllObj Sm1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_AllObj_SourceGroupMinus1()
    var
        Src: Record AllObj;
        Dst: Record AllObj;
        N: Record AllObj;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(-1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(-1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(-1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(-1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Object Type", Dst."Object Type"::Table);
        Src.FilterGroup(-1); Src.SetRange("Object ID", 1, 9);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_AllObj_Sm1', O);
        Observer.Expect('TCP_AllObj_Sm1', ' t0: fg=-1 dst=-1[Object ID: 1..9] src=-1[Object ID: 1..9] n=; t1: fg=-1 dst=-1[Object ID: 1..9]1[Object Type: Table] src=-1[Object ID: 1..9]1[Object Type: Table] n=1[Object Type: Table]; t2: fg=-1 dst=-1[Object ID: 1..9] src=-1[Object ID: 1..9] n=; t10: fg=-1 dst=-1[Object ID: 1..9] src=-1[Object ID: 1..9] n=; t-1: fg=-1 dst=-1[Object ID: 1..9] src=-1[Object ID: 1..9] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record AllObj;
    begin
        Z.FilterGroup(1);
        Z.SetRange("Object ID"); Z.SetRange("Object Type");
    end;

    local procedure Dump(var R: Record AllObj) Out: Text
    var
        Group: Integer;
        G: Integer;
        I: Integer;
    begin
        Group := R.FilterGroup();
        for I := 1 to 5 do begin
            case I of
                1:
                    G := -1;
                2:
                    G := 0;
                3:
                    G := 1;
                4:
                    G := 2;
                5:
                    G := 10;
            end;
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Out += Format(G) + '[' + R.GetFilters() + ']';
        end;
        R.FilterGroup(Group);
    end;
}

codeunit 63124 "REC FG1 CF Date S1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_Date_SourceGroup1()
    var
        Src: Record Date;
        Dst: Record Date;
        N: Record Date;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_Date_S1', O);
        Observer.Expect('TCP_Date_S1', ' t0: fg=1 dst=1[Period Start: 01/01/26..01/03/26] src=1[Period Start: 01/01/26..01/03/26] n=1[Period Start: 01/01/26..01/03/26]; t1: fg=1 dst=1[Period Type: Date, Period Start: 01/01/26..01/03/26] src=1[Period Type: Date, Period Start: 01/01/26..01/03/26] n=1[Period Type: Date, Period Start: 01/01/26..01/03/26]; t2: fg=1 dst=1[Period Start: 01/01/26..01/03/26] src=1[Period Start: 01/01/26..01/03/26] n=1[Period Start: 01/01/26..01/03/26]; t10: fg=1 dst=1[Period Start: 01/01/26..01/03/26] src=1[Period Start: 01/01/26..01/03/26] n=1[Period Start: 01/01/26..01/03/26]; t-1: fg=1 dst=1[Period Start: 01/01/26..01/03/26] src=1[Period Start: 01/01/26..01/03/26] n=1[Period Start: 01/01/26..01/03/26];');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record Date;
    begin
        Z.FilterGroup(1);
        Z.SetRange("Period Start"); Z.SetRange("Period Type");
    end;

    local procedure Dump(var R: Record Date) Out: Text
    var
        Group: Integer;
        G: Integer;
        I: Integer;
    begin
        Group := R.FilterGroup();
        for I := 1 to 5 do begin
            case I of
                1:
                    G := -1;
                2:
                    G := 0;
                3:
                    G := 1;
                4:
                    G := 2;
                5:
                    G := 10;
            end;
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Out += Format(G) + '[' + R.GetFilters() + ']';
        end;
        R.FilterGroup(Group);
    end;
}

codeunit 63125 "REC FG1 CF Date S10"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_Date_SourceGroup10()
    var
        Src: Record Date;
        Dst: Record Date;
        N: Record Date;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(10); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(10); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(10); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(10); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(10); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_Date_S10', O);
        Observer.Expect('TCP_Date_S10', ' t0: fg=10 dst=10[Period Start: 01/01/26..01/03/26] src=10[Period Start: 01/01/26..01/03/26] n=; t1: fg=10 dst=1[Period Type: Date]10[Period Start: 01/01/26..01/03/26] src=1[Period Type: Date]10[Period Start: 01/01/26..01/03/26] n=1[Period Type: Date]; t2: fg=10 dst=10[Period Start: 01/01/26..01/03/26] src=10[Period Start: 01/01/26..01/03/26] n=; t10: fg=10 dst=10[Period Start: 01/01/26..01/03/26] src=10[Period Start: 01/01/26..01/03/26] n=; t-1: fg=10 dst=10[Period Start: 01/01/26..01/03/26] src=10[Period Start: 01/01/26..01/03/26] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record Date;
    begin
        Z.FilterGroup(1);
        Z.SetRange("Period Start"); Z.SetRange("Period Type");
    end;

    local procedure Dump(var R: Record Date) Out: Text
    var
        Group: Integer;
        G: Integer;
        I: Integer;
    begin
        Group := R.FilterGroup();
        for I := 1 to 5 do begin
            case I of
                1:
                    G := -1;
                2:
                    G := 0;
                3:
                    G := 1;
                4:
                    G := 2;
                5:
                    G := 10;
            end;
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Out += Format(G) + '[' + R.GetFilters() + ']';
        end;
        R.FilterGroup(Group);
    end;
}
