// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: no own object; the platform tables are wiped in group 1 after every step
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: CopyFilters from source groups -1, 1, 2 and 10 into target groups 0, 1, 2, 10 and -1: the Integer, Date and AllObj tables
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

codeunit 63126 "REC FG1 CF Date S2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_Date_SourceGroup2()
    var
        Src: Record Date;
        Dst: Record Date;
        N: Record Date;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(2); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(2); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(2); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(2); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(2); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_Date_S2', O);
        Observer.Expect('TCP_Date_S2', ' t0: fg=2 dst=2[Period Start: 01/01/26..01/03/26] src=2[Period Start: 01/01/26..01/03/26] n=; t1: fg=2 dst=1[Period Type: Date]2[Period Start: 01/01/26..01/03/26] src=1[Period Type: Date]2[Period Start: 01/01/26..01/03/26] n=1[Period Type: Date]; t2: fg=2 dst=2[Period Start: 01/01/26..01/03/26] src=2[Period Start: 01/01/26..01/03/26] n=; t10: fg=2 dst=2[Period Start: 01/01/26..01/03/26] src=2[Period Start: 01/01/26..01/03/26] n=; t-1: fg=2 dst=2[Period Start: 01/01/26..01/03/26] src=2[Period Start: 01/01/26..01/03/26] n=;');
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

codeunit 63127 "REC FG1 CF Date Sm1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_Date_SourceGroupMinus1()
    var
        Src: Record Date;
        Dst: Record Date;
        N: Record Date;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(-1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(-1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(-1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(-1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange("Period Type", Dst."Period Type"::Date);
        Src.FilterGroup(-1); Src.SetRange("Period Start", 20260101D, 20260103D);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_Date_Sm1', O);
        Observer.Expect('TCP_Date_Sm1', ' t0: fg=-1 dst=-1[Period Start: 01/01/26..01/03/26] src=-1[Period Start: 01/01/26..01/03/26] n=; t1: fg=-1 dst=-1[Period Start: 01/01/26..01/03/26]1[Period Type: Date] src=-1[Period Start: 01/01/26..01/03/26]1[Period Type: Date] n=1[Period Type: Date]; t2: fg=-1 dst=-1[Period Start: 01/01/26..01/03/26] src=-1[Period Start: 01/01/26..01/03/26] n=; t10: fg=-1 dst=-1[Period Start: 01/01/26..01/03/26] src=-1[Period Start: 01/01/26..01/03/26] n=; t-1: fg=-1 dst=-1[Period Start: 01/01/26..01/03/26] src=-1[Period Start: 01/01/26..01/03/26] n=;');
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

codeunit 63128 "REC FG1 CF IntegerTmp S1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_IntegerTmp_SourceGroup1()
    var
        Src: Record Integer;
        Dst: Record Integer temporary;
        N: Record Integer;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Number, 7);
        Src.FilterGroup(1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Number, 7);
        Src.FilterGroup(1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Number, 7);
        Src.FilterGroup(1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Number, 7);
        Src.FilterGroup(1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Number, 7);
        Src.FilterGroup(1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_IntegerTmp_S1', O);
        Observer.Expect('TCP_IntegerTmp_S1', ' t0: fg=1 dst=1[Number: 1..3] src=1[Number: 1..3] n=1[Number: 1..3]; t1: fg=1 dst=1[Number: 1..3] src=1[Number: 1..3] n=1[Number: 1..3]; t2: fg=1 dst=1[Number: 1..3] src=1[Number: 1..3] n=1[Number: 1..3]; t10: fg=1 dst=1[Number: 1..3] src=1[Number: 1..3] n=1[Number: 1..3]; t-1: fg=1 dst=1[Number: 1..3] src=1[Number: 1..3] n=1[Number: 1..3];');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record Integer;
    begin
        Z.FilterGroup(1);
        Z.SetRange(Number);
    end;

    local procedure Dump(var R: Record Integer) Out: Text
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

codeunit 63154 "REC FG1 CF IntegerTmp S10"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_IntegerTmp_SourceGroup10()
    var
        Src: Record Integer;
        Dst: Record Integer temporary;
        N: Record Integer;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Number, 7);
        Src.FilterGroup(10); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Number, 7);
        Src.FilterGroup(10); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Number, 7);
        Src.FilterGroup(10); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Number, 7);
        Src.FilterGroup(10); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Number, 7);
        Src.FilterGroup(10); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_IntegerTmp_S10', O);
        Observer.Expect('TCP_IntegerTmp_S10', ' t0: fg=10 dst=10[Number: 1..3] src=10[Number: 1..3] n=; t1: fg=10 dst=1[Number: 7]10[Number: 1..3] src=1[Number: 7]10[Number: 1..3] n=1[Number: 7]; t2: fg=10 dst=10[Number: 1..3] src=10[Number: 1..3] n=; t10: fg=10 dst=10[Number: 1..3] src=10[Number: 1..3] n=; t-1: fg=10 dst=10[Number: 1..3] src=10[Number: 1..3] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record Integer;
    begin
        Z.FilterGroup(1);
        Z.SetRange(Number);
    end;

    local procedure Dump(var R: Record Integer) Out: Text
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

codeunit 63156 "REC FG1 CF IntegerTmp S2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_IntegerTmp_SourceGroup2()
    var
        Src: Record Integer;
        Dst: Record Integer temporary;
        N: Record Integer;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Number, 7);
        Src.FilterGroup(2); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Number, 7);
        Src.FilterGroup(2); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Number, 7);
        Src.FilterGroup(2); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Number, 7);
        Src.FilterGroup(2); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Number, 7);
        Src.FilterGroup(2); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_IntegerTmp_S2', O);
        Observer.Expect('TCP_IntegerTmp_S2', ' t0: fg=2 dst=2[Number: 1..3] src=2[Number: 1..3] n=; t1: fg=2 dst=1[Number: 7]2[Number: 1..3] src=1[Number: 7]2[Number: 1..3] n=1[Number: 7]; t2: fg=2 dst=2[Number: 1..3] src=2[Number: 1..3] n=; t10: fg=2 dst=2[Number: 1..3] src=2[Number: 1..3] n=; t-1: fg=2 dst=2[Number: 1..3] src=2[Number: 1..3] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record Integer;
    begin
        Z.FilterGroup(1);
        Z.SetRange(Number);
    end;

    local procedure Dump(var R: Record Integer) Out: Text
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

codeunit 63158 "REC FG1 CF IntegerTmp Sm1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_IntegerTmp_SourceGroupMinus1()
    var
        Src: Record Integer;
        Dst: Record Integer temporary;
        N: Record Integer;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Number, 7);
        Src.FilterGroup(-1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Number, 7);
        Src.FilterGroup(-1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Number, 7);
        Src.FilterGroup(-1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Number, 7);
        Src.FilterGroup(-1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Number, 7);
        Src.FilterGroup(-1); Src.SetRange(Number, 1, 3);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_IntegerTmp_Sm1', O);
        Observer.Expect('TCP_IntegerTmp_Sm1', ' t0: fg=-1 dst=-1[Number: 1..3] src=-1[Number: 1..3] n=; t1: fg=-1 dst=-1[Number: 1..3]1[Number: 7] src=-1[Number: 1..3]1[Number: 7] n=1[Number: 7]; t2: fg=-1 dst=-1[Number: 1..3] src=-1[Number: 1..3] n=; t10: fg=-1 dst=-1[Number: 1..3] src=-1[Number: 1..3] n=; t-1: fg=-1 dst=-1[Number: 1..3] src=-1[Number: 1..3] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record Integer;
    begin
        Z.FilterGroup(1);
        Z.SetRange(Number);
    end;

    local procedure Dump(var R: Record Integer) Out: Text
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
