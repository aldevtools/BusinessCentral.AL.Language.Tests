// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALT ChangeCompany Lib (codeunit 69972)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: the filter in group 1 when a variable that sets or reads it stands in another company
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63079 "REC FG1 CO FirstOther"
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

codeunit 63076 "REC FG1 CO FirstOther"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_FirstOther()
    var
        A: Record "REC FG1 CO FirstOther";
        B: Record "REC FG1 CO FirstOther";
        M: Record "REC FG1 CO FirstOther";
        N: Record "REC FG1 CO FirstOther";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        B.ChangeCompany(Co2()); B.FilterGroup(1); B.SetRange(Flag, false); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_FirstOther', O);
        Observer.Expect('TCO_FirstOther', 'A: c=3 ids=1,2,5, g0={} g1={Flag: No} B: c=3 ids=11,12,15, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} M: c=3 ids=11,12,15, g0={} g1={Flag: No} B1: c=3 ids=11,12,15, M1: c=3 ids=11,12,15, left={} leftco={}');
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
        Z: Record "REC FG1 CO FirstOther";
        Y: Record "REC FG1 CO FirstOther";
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
        Row: Record "REC FG1 CO FirstOther";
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

    local procedure Ids(var R: Record "REC FG1 CO FirstOther") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO FirstOther") Out: Text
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
        Z: Record "REC FG1 CO FirstOther";
        Y: Record "REC FG1 CO FirstOther";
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
        Row: Record "REC FG1 CO FirstOther";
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

table 63096 "REC FG1 CO FirstOtherThenSess"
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

codeunit 63078 "REC FG1 CO FirstOtherThenSess"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_FirstOtherThenSession()
    var
        A: Record "REC FG1 CO FirstOtherThenSess";
        B: Record "REC FG1 CO FirstOtherThenSess";
        M: Record "REC FG1 CO FirstOtherThenSess";
        N: Record "REC FG1 CO FirstOtherThenSess";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        B.ChangeCompany(Co2()); B.FilterGroup(1); B.SetRange(Flag, false); B.FilterGroup(0); A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_FirstOtherThenSession', O);
        Observer.Expect('TCO_FirstOtherThenSession', 'A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=11,15, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} M: c=2 ids=11,15, g0={} g1={Tag: 1, Flag: No} B1: c=2 ids=11,15, M1: c=2 ids=11,15, left={} leftco={}');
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
        Z: Record "REC FG1 CO FirstOtherThenSess";
        Y: Record "REC FG1 CO FirstOtherThenSess";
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
        Row: Record "REC FG1 CO FirstOtherThenSess";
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

    local procedure Ids(var R: Record "REC FG1 CO FirstOtherThenSess") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO FirstOtherThenSess") Out: Text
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
        Z: Record "REC FG1 CO FirstOtherThenSess";
        Y: Record "REC FG1 CO FirstOtherThenSess";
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
        Row: Record "REC FG1 CO FirstOtherThenSess";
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

table 63097 "REC FG1 CO ReaderNoSet"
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

codeunit 63080 "REC FG1 CO ReaderNoSet"
{
    Subtype = Test;

    [Test]
    procedure Group1_Company_ReaderNoSet()
    var
        A: Record "REC FG1 CO ReaderNoSet";
        B: Record "REC FG1 CO ReaderNoSet";
        M: Record "REC FG1 CO ReaderNoSet";
        N: Record "REC FG1 CO ReaderNoSet";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        MakeCo(); SeedCo2(); M.ChangeCompany(Co2());
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.ChangeCompany(Co2());
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + V(N) + ' M: ' + V(M);
        B.FilterGroup(1); O += ' B1: c=' + Format(B.Count()) + ' ids=' + Ids(B); B.FilterGroup(0);
        M.FilterGroup(1); O += ' M1: c=' + Format(M.Count()) + ' ids=' + Ids(M); M.FilterGroup(0);
        O += Clean() + CleanCo();
        DropCo();
        Observer.Observe('TCO_ReaderNoSet', O);
        Observer.Expect('TCO_ReaderNoSet', 'A: c=3 ids=1,2,5, g0={} g1={Flag: No} B: c=3 ids=11,12,15, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} M: c=3 ids=11,12,15, g0={} g1={Flag: No} B1: c=3 ids=11,12,15, M1: c=3 ids=11,12,15, left={} leftco={}');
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
        Z: Record "REC FG1 CO ReaderNoSet";
        Y: Record "REC FG1 CO ReaderNoSet";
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
        Row: Record "REC FG1 CO ReaderNoSet";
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

    local procedure Ids(var R: Record "REC FG1 CO ReaderNoSet") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CO ReaderNoSet") Out: Text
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
        Z: Record "REC FG1 CO ReaderNoSet";
        Y: Record "REC FG1 CO ReaderNoSet";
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
        Row: Record "REC FG1 CO ReaderNoSet";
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
