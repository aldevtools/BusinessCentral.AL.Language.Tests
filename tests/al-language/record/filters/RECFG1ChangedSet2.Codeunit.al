// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: a second variable changes the set in group 1, read at once and by the next test of the codeunit
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63106 "REC FG1 CS RemoveAndAgain"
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

codeunit 63096 "REC FG1 CS RemoveAndAgain"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS RemoveAndAgain";

    [Test]
    procedure Group1_ChangedSet_RemoveAndAgain_Act()
    var
        B: Record "REC FG1 CS RemoveAndAgain";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag); B.SetRange(Tag, 1); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_RemoveAndAgain_Act', O);
        Observer.Expect('T1_RemoveAndAgain_Act', 'A: c=3 ids=1,3,5, g0={} g1={Tag: 1} B: c=3 ids=1,3,5, g0={} g1={Tag: 1} N: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_RemoveAndAgain_NextTest()
    var
        N: Record "REC FG1 CS RemoveAndAgain";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_RemoveAndAgain_SameUnit', O);
        Observer.Expect('T2_RemoveAndAgain_SameUnit', 'N: c=3 ids=1,3,5, g0={} g1={Tag: 1} e=No first=1 N1: c=3 ids=1,3,5, has=Yes A: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS RemoveAndAgain") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS RemoveAndAgain") Out: Text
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
        Row: Record "REC FG1 CS RemoveAndAgain";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS RemoveAndAgain";
        Y: Record "REC FG1 CS RemoveAndAgain";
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
        Row: Record "REC FG1 CS RemoveAndAgain";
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

table 63107 "REC FG1 CS Remove"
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

codeunit 63098 "REC FG1 CS Remove"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS Remove";

    [Test]
    procedure Group1_ChangedSet_Remove_Act()
    var
        B: Record "REC FG1 CS Remove";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_Remove_Act', O);
        Observer.Expect('T1_Remove_Act', 'A: c=6 ids=1,2,3,4,5,6, g0={} g1={} B: c=6 ids=1,2,3,4,5,6, g0={} g1={} N: c=6 ids=1,2,3,4,5,6, g0={} g1={}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_Remove_NextTest()
    var
        N: Record "REC FG1 CS Remove";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_Remove_SameUnit', O);
        Observer.Expect('T2_Remove_SameUnit', 'N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, has=No A: c=6 ids=1,2,3,4,5,6, g0={} g1={}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS Remove") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS Remove") Out: Text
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
        Row: Record "REC FG1 CS Remove";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS Remove";
        Y: Record "REC FG1 CS Remove";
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
        Row: Record "REC FG1 CS Remove";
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

table 63108 "REC FG1 CS ValueAndBack"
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

codeunit 63100 "REC FG1 CS ValueAndBack"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS ValueAndBack";

    [Test]
    procedure Group1_ChangedSet_ValueAndBack_Act()
    var
        B: Record "REC FG1 CS ValueAndBack";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 2); B.SetRange(Tag, 1); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_ValueAndBack_Act', O);
        Observer.Expect('T1_ValueAndBack_Act', 'A: c=3 ids=1,3,5, g0={} g1={Tag: 1} B: c=3 ids=1,3,5, g0={} g1={Tag: 1} N: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_ValueAndBack_NextTest()
    var
        N: Record "REC FG1 CS ValueAndBack";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_ValueAndBack_SameUnit', O);
        Observer.Expect('T2_ValueAndBack_SameUnit', 'N: c=3 ids=1,3,5, g0={} g1={Tag: 1} e=No first=1 N1: c=3 ids=1,3,5, has=Yes A: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS ValueAndBack") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS ValueAndBack") Out: Text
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
        Row: Record "REC FG1 CS ValueAndBack";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS ValueAndBack";
        Y: Record "REC FG1 CS ValueAndBack";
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
        Row: Record "REC FG1 CS ValueAndBack";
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

table 63109 "REC FG1 CS Value"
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

codeunit 63101 "REC FG1 CS Value"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS Value";

    [Test]
    procedure Group1_ChangedSet_Value_Act()
    var
        B: Record "REC FG1 CS Value";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 2); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_Value_Act', O);
        Observer.Expect('T1_Value_Act', 'A: c=2 ids=2,4, g0={} g1={Tag: 2} B: c=2 ids=2,4, g0={} g1={Tag: 2} N: c=2 ids=2,4, g0={} g1={Tag: 2}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_Value_NextTest()
    var
        N: Record "REC FG1 CS Value";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_Value_SameUnit', O);
        Observer.Expect('T2_Value_SameUnit', 'N: c=2 ids=2,4, g0={} g1={Tag: 2} e=No first=2 N1: c=2 ids=2,4, has=Yes A: c=2 ids=2,4, g0={} g1={Tag: 2}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS Value") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS Value") Out: Text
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
        Row: Record "REC FG1 CS Value";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS Value";
        Y: Record "REC FG1 CS Value";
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
        Row: Record "REC FG1 CS Value";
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
