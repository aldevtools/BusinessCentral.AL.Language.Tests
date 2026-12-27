// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALT ChangeCompany Lib (codeunit 69972)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: the filter in group 1 when a variable that sets or reads it stands in another company
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63098 "REC FG1 CO SecondOtherField"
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

codeunit 63082 "REC FG1 CO SecondOtherField"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_SecondOtherField()
    var
        A: Record "REC FG1 CO SecondOtherField";
        B: Record "REC FG1 CO SecondOtherField";
        M: Record "REC FG1 CO SecondOtherField";
        N: Record "REC FG1 CO SecondOtherField";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.ChangeCompany(Co2()); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_SecondOtherField', O);
        Observer.Expect('TCO_SecondOtherField', 'A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=11,15, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} M: c=2 ids=11,15, g0={} g1={Tag: 1, Flag: No} B1: c=2 ids=11,15, M1: c=2 ids=11,15, left={} leftco={}');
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
        Z: Record "REC FG1 CO SecondOtherField";
        Y: Record "REC FG1 CO SecondOtherField";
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
        Row: Record "REC FG1 CO SecondOtherField";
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

    local procedure Ids(var R: Record "REC FG1 CO SecondOtherField") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO SecondOtherField") Out: Text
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
        Z: Record "REC FG1 CO SecondOtherField";
        Y: Record "REC FG1 CO SecondOtherField";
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
        Row: Record "REC FG1 CO SecondOtherField";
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

table 63099 "REC FG1 CO SecondSameField"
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

codeunit 63084 "REC FG1 CO SecondSameField"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_SecondOtherSameField()
    var
        A: Record "REC FG1 CO SecondSameField";
        B: Record "REC FG1 CO SecondSameField";
        M: Record "REC FG1 CO SecondSameField";
        N: Record "REC FG1 CO SecondSameField";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.ChangeCompany(Co2()); B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_SecondOtherSameField', O);
        Observer.Expect('TCO_SecondOtherSameField', 'A: c=3 ids=3,4,6, g0={} g1={Flag: Yes} B: c=3 ids=13,14,16, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} M: c=3 ids=13,14,16, g0={} g1={Flag: Yes} B1: c=3 ids=13,14,16, M1: c=3 ids=13,14,16, left={} leftco={}');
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
        Z: Record "REC FG1 CO SecondSameField";
        Y: Record "REC FG1 CO SecondSameField";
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
        Row: Record "REC FG1 CO SecondSameField";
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

    local procedure Ids(var R: Record "REC FG1 CO SecondSameField") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO SecondSameField") Out: Text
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
        Z: Record "REC FG1 CO SecondSameField";
        Y: Record "REC FG1 CO SecondSameField";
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
        Row: Record "REC FG1 CO SecondSameField";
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

table 63100 "REC FG1 CO SecondTakeBack"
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

codeunit 63086 "REC FG1 CO SecondTakeBack"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_SecondOtherTakeBack()
    var
        A: Record "REC FG1 CO SecondTakeBack";
        B: Record "REC FG1 CO SecondTakeBack";
        M: Record "REC FG1 CO SecondTakeBack";
        N: Record "REC FG1 CO SecondTakeBack";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.ChangeCompany(Co2()); B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_SecondOtherTakeBack', O);
        Observer.Expect('TCO_SecondOtherTakeBack', 'A: c=6 ids=1,2,3,4,5,6, g0={} g1={} B: c=6 ids=11,12,13,14,15,16, g0={} g1={} N: c=6 ids=1,2,3,4,5,6, g0={} g1={} M: c=6 ids=11,12,13,14,15,16, g0={} g1={} B1: c=6 ids=11,12,13,14,15,16, M1: c=6 ids=11,12,13,14,15,16, left={} leftco={}');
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
        Z: Record "REC FG1 CO SecondTakeBack";
        Y: Record "REC FG1 CO SecondTakeBack";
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
        Row: Record "REC FG1 CO SecondTakeBack";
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

    local procedure Ids(var R: Record "REC FG1 CO SecondTakeBack") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO SecondTakeBack") Out: Text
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
        Z: Record "REC FG1 CO SecondTakeBack";
        Y: Record "REC FG1 CO SecondTakeBack";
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
        Row: Record "REC FG1 CO SecondTakeBack";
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
