// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALT ChangeCompany Lib (codeunit 69972)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: the filter in group 1 when a variable that sets or reads it stands in another company
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63076 "REC FG1 CO ChangeAfterSet"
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

codeunit 63069 "REC FG1 CO ChangeAfterSet"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_ChangeAfterSet()
    var
        A: Record "REC FG1 CO ChangeAfterSet";
        B: Record "REC FG1 CO ChangeAfterSet";
        M: Record "REC FG1 CO ChangeAfterSet";
        N: Record "REC FG1 CO ChangeAfterSet";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); A.ChangeCompany(Co2());
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_ChangeAfterSet', O);
        Observer.Expect('TCO_ChangeAfterSet', 'A: c=3 ids=11,12,15, g0={} g1={Flag: No} B: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} M: c=3 ids=11,12,15, g0={} g1={Flag: No} B1: c=3 ids=1,2,5, M1: c=3 ids=11,12,15, left={} leftco={}');
        Observer.Verify();
    end;

    local procedure Co2(): Text[30]
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    local procedure MakeCo()
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        Lib.DeleteCompany();
        Lib.InsertCompany();
    end;

    local procedure DropCo()
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        Lib.DeleteCompany();
    end;

    local procedure CleanCo(): Text
    var
        Z: Record "REC FG1 CO ChangeAfterSet";
        Y: Record "REC FG1 CO ChangeAfterSet";
    begin
        Z.ChangeCompany(Co2());
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.ChangeCompany(Co2());
        Y.FilterGroup(1);
        exit(' leftco={' + Y.GetFilters() + '}');
    end;

    local procedure SeedCo2()
    var
        Row: Record "REC FG1 CO ChangeAfterSet";
        I: Integer;
    begin
        Row.ChangeCompany(Co2());
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := 10 + I;
            Row.Tag := TagOf(I);
            Row.Flag := FlagOf(I);
            if Row.Insert() then;
        end;
    end;

    local procedure Ids(var R: Record "REC FG1 CO ChangeAfterSet") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO ChangeAfterSet") Out: Text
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CO ChangeAfterSet";
        Y: Record "REC FG1 CO ChangeAfterSet";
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
        Row: Record "REC FG1 CO ChangeAfterSet";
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

table 63077 "REC FG1 CO BackAfterSet"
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

codeunit 63070 "REC FG1 CO BackAfterSet"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_ChangeBackAfterSet()
    var
        A: Record "REC FG1 CO BackAfterSet";
        B: Record "REC FG1 CO BackAfterSet";
        M: Record "REC FG1 CO BackAfterSet";
        N: Record "REC FG1 CO BackAfterSet";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.ChangeCompany(Co2()); A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); A.ChangeCompany(CompanyName());
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_ChangeBackAfterSet', O);
        Observer.Expect('TCO_ChangeBackAfterSet', 'A: c=3 ids=1,2,5, g0={} g1={Flag: No} B: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} M: c=3 ids=11,12,15, g0={} g1={Flag: No} B1: c=3 ids=1,2,5, M1: c=3 ids=11,12,15, left={} leftco={}');
        Observer.Verify();
    end;

    local procedure Co2(): Text[30]
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    local procedure MakeCo()
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        Lib.DeleteCompany();
        Lib.InsertCompany();
    end;

    local procedure DropCo()
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        Lib.DeleteCompany();
    end;

    local procedure CleanCo(): Text
    var
        Z: Record "REC FG1 CO BackAfterSet";
        Y: Record "REC FG1 CO BackAfterSet";
    begin
        Z.ChangeCompany(Co2());
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.ChangeCompany(Co2());
        Y.FilterGroup(1);
        exit(' leftco={' + Y.GetFilters() + '}');
    end;

    local procedure SeedCo2()
    var
        Row: Record "REC FG1 CO BackAfterSet";
        I: Integer;
    begin
        Row.ChangeCompany(Co2());
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := 10 + I;
            Row.Tag := TagOf(I);
            Row.Flag := FlagOf(I);
            if Row.Insert() then;
        end;
    end;

    local procedure Ids(var R: Record "REC FG1 CO BackAfterSet") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO BackAfterSet") Out: Text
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CO BackAfterSet";
        Y: Record "REC FG1 CO BackAfterSet";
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
        Row: Record "REC FG1 CO BackAfterSet";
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

table 63078 "REC FG1 CO BackThenSecond"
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

codeunit 63071 "REC FG1 CO BackThenSecond"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_ChangeBackThenSecond()
    var
        A: Record "REC FG1 CO BackThenSecond";
        B: Record "REC FG1 CO BackThenSecond";
        M: Record "REC FG1 CO BackThenSecond";
        N: Record "REC FG1 CO BackThenSecond";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.ChangeCompany(Co2()); A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); A.ChangeCompany(CompanyName()); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_ChangeBackThenSecond', O);
        Observer.Expect('TCO_ChangeBackThenSecond', 'A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} M: c=2 ids=11,15, g0={} g1={Tag: 1, Flag: No} B1: c=2 ids=1,5, M1: c=2 ids=11,15, left={} leftco={}');
        Observer.Verify();
    end;

    local procedure Co2(): Text[30]
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    local procedure MakeCo()
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        Lib.DeleteCompany();
        Lib.InsertCompany();
    end;

    local procedure DropCo()
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        Lib.DeleteCompany();
    end;

    local procedure CleanCo(): Text
    var
        Z: Record "REC FG1 CO BackThenSecond";
        Y: Record "REC FG1 CO BackThenSecond";
    begin
        Z.ChangeCompany(Co2());
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.ChangeCompany(Co2());
        Y.FilterGroup(1);
        exit(' leftco={' + Y.GetFilters() + '}');
    end;

    local procedure SeedCo2()
    var
        Row: Record "REC FG1 CO BackThenSecond";
        I: Integer;
    begin
        Row.ChangeCompany(Co2());
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := 10 + I;
            Row.Tag := TagOf(I);
            Row.Flag := FlagOf(I);
            if Row.Insert() then;
        end;
    end;

    local procedure Ids(var R: Record "REC FG1 CO BackThenSecond") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO BackThenSecond") Out: Text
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CO BackThenSecond";
        Y: Record "REC FG1 CO BackThenSecond";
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
        Row: Record "REC FG1 CO BackThenSecond";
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
