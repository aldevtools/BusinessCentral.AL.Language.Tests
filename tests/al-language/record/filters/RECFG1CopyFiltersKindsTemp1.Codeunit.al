// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: CopyFilters from source groups -1, 1, 2 and 10 into target groups 0, 1, 2, 10 and -1: a temporary source, target or both
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63115 "REC FG1 CF DbTmpBoth S1"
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

codeunit 63107 "REC FG1 CF DbTmpBoth S1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_DbTmpBoth_SourceGroup1()
    var
        Src: Record "REC FG1 CF DbTmpBoth S1" temporary;
        Dst: Record "REC FG1 CF DbTmpBoth S1" temporary;
        N: Record "REC FG1 CF DbTmpBoth S1";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Flag, true);
        Src.FilterGroup(1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Flag, true);
        Src.FilterGroup(1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Flag, true);
        Src.FilterGroup(1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Flag, true);
        Src.FilterGroup(1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Flag, true);
        Src.FilterGroup(1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_DbTmpBoth_S1', O);
        Observer.Expect('TCP_DbTmpBoth_S1', ' t0: fg=1 dst=1[Tag: 1..2] src=1[Tag: 1..2] n=1[Tag: 1..2]; t1: fg=1 dst=1[Tag: 1..2, Flag: Yes] src=1[Tag: 1..2, Flag: Yes] n=1[Tag: 1..2, Flag: Yes]; t2: fg=1 dst=1[Tag: 1..2] src=1[Tag: 1..2] n=1[Tag: 1..2]; t10: fg=1 dst=1[Tag: 1..2] src=1[Tag: 1..2] n=1[Tag: 1..2]; t-1: fg=1 dst=1[Tag: 1..2] src=1[Tag: 1..2] n=1[Tag: 1..2];');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record "REC FG1 CF DbTmpBoth S1";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Tag); Z.SetRange(Flag); Z.SetRange(Id);
    end;

    local procedure Dump(var R: Record "REC FG1 CF DbTmpBoth S1") Out: Text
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

    local procedure Seed()
    var
        Row: Record "REC FG1 CF DbTmpBoth S1";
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

table 63116 "REC FG1 CF DbTmpBoth S10"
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

codeunit 63108 "REC FG1 CF DbTmpBoth S10"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_DbTmpBoth_SourceGroup10()
    var
        Src: Record "REC FG1 CF DbTmpBoth S10" temporary;
        Dst: Record "REC FG1 CF DbTmpBoth S10" temporary;
        N: Record "REC FG1 CF DbTmpBoth S10";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Flag, true);
        Src.FilterGroup(10); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Flag, true);
        Src.FilterGroup(10); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Flag, true);
        Src.FilterGroup(10); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Flag, true);
        Src.FilterGroup(10); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Flag, true);
        Src.FilterGroup(10); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_DbTmpBoth_S10', O);
        Observer.Expect('TCP_DbTmpBoth_S10', ' t0: fg=10 dst=10[Tag: 1..2] src=10[Tag: 1..2] n=; t1: fg=10 dst=1[Flag: Yes]10[Tag: 1..2] src=1[Flag: Yes]10[Tag: 1..2] n=1[Flag: Yes]; t2: fg=10 dst=10[Tag: 1..2] src=10[Tag: 1..2] n=; t10: fg=10 dst=10[Tag: 1..2] src=10[Tag: 1..2] n=; t-1: fg=10 dst=10[Tag: 1..2] src=10[Tag: 1..2] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record "REC FG1 CF DbTmpBoth S10";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Tag); Z.SetRange(Flag); Z.SetRange(Id);
    end;

    local procedure Dump(var R: Record "REC FG1 CF DbTmpBoth S10") Out: Text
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

    local procedure Seed()
    var
        Row: Record "REC FG1 CF DbTmpBoth S10";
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

table 63117 "REC FG1 CF DbTmpBoth S2"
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

codeunit 63109 "REC FG1 CF DbTmpBoth S2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_DbTmpBoth_SourceGroup2()
    var
        Src: Record "REC FG1 CF DbTmpBoth S2" temporary;
        Dst: Record "REC FG1 CF DbTmpBoth S2" temporary;
        N: Record "REC FG1 CF DbTmpBoth S2";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Flag, true);
        Src.FilterGroup(2); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Flag, true);
        Src.FilterGroup(2); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Flag, true);
        Src.FilterGroup(2); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Flag, true);
        Src.FilterGroup(2); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Flag, true);
        Src.FilterGroup(2); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_DbTmpBoth_S2', O);
        Observer.Expect('TCP_DbTmpBoth_S2', ' t0: fg=2 dst=2[Tag: 1..2] src=2[Tag: 1..2] n=; t1: fg=2 dst=1[Flag: Yes]2[Tag: 1..2] src=1[Flag: Yes]2[Tag: 1..2] n=1[Flag: Yes]; t2: fg=2 dst=2[Tag: 1..2] src=2[Tag: 1..2] n=; t10: fg=2 dst=2[Tag: 1..2] src=2[Tag: 1..2] n=; t-1: fg=2 dst=2[Tag: 1..2] src=2[Tag: 1..2] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record "REC FG1 CF DbTmpBoth S2";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Tag); Z.SetRange(Flag); Z.SetRange(Id);
    end;

    local procedure Dump(var R: Record "REC FG1 CF DbTmpBoth S2") Out: Text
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

    local procedure Seed()
    var
        Row: Record "REC FG1 CF DbTmpBoth S2";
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

table 63118 "REC FG1 CF DbTmpBoth Sm1"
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

codeunit 63110 "REC FG1 CF DbTmpBoth Sm1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_DbTmpBoth_SourceGroupMinus1()
    var
        Src: Record "REC FG1 CF DbTmpBoth Sm1" temporary;
        Dst: Record "REC FG1 CF DbTmpBoth Sm1" temporary;
        N: Record "REC FG1 CF DbTmpBoth Sm1";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();

        Clear(Src); Clear(Dst);
        Dst.FilterGroup(0); Dst.SetRange(Flag, true);
        Src.FilterGroup(-1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t0: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(1); Dst.SetRange(Flag, true);
        Src.FilterGroup(-1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(2); Dst.SetRange(Flag, true);
        Src.FilterGroup(-1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t2: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(10); Dst.SetRange(Flag, true);
        Src.FilterGroup(-1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t10: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Clear(Src); Clear(Dst);
        Dst.FilterGroup(-1); Dst.SetRange(Flag, true);
        Src.FilterGroup(-1); Src.SetRange(Tag, 1, 2);
        Dst.CopyFilters(Src);
        O += ' t-1: fg=' + Format(Dst.FilterGroup()) + ' dst=' + Dump(Dst) + ' src=' + Dump(Src);
        Clear(N); O += ' n=' + Dump(N) + ';';
        Wipe();
        Observer.Observe('TCP_DbTmpBoth_Sm1', O);
        Observer.Expect('TCP_DbTmpBoth_Sm1', ' t0: fg=-1 dst=-1[Tag: 1..2] src=-1[Tag: 1..2] n=; t1: fg=-1 dst=-1[Tag: 1..2]1[Flag: Yes] src=-1[Tag: 1..2]1[Flag: Yes] n=1[Flag: Yes]; t2: fg=-1 dst=-1[Tag: 1..2] src=-1[Tag: 1..2] n=; t10: fg=-1 dst=-1[Tag: 1..2] src=-1[Tag: 1..2] n=; t-1: fg=-1 dst=-1[Tag: 1..2] src=-1[Tag: 1..2] n=;');
        Observer.Verify();
    end;

    local procedure Wipe()
    var
        Z: Record "REC FG1 CF DbTmpBoth Sm1";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Tag); Z.SetRange(Flag); Z.SetRange(Id);
    end;

    local procedure Dump(var R: Record "REC FG1 CF DbTmpBoth Sm1") Out: Text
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

    local procedure Seed()
    var
        Row: Record "REC FG1 CF DbTmpBoth Sm1";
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
