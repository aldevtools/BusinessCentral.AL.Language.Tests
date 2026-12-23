// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: a second variable changes the set in group 1, read at once and by the next test of the codeunit
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63102 "REC FG1 CS AddOtherRemove"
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

codeunit 63088 "REC FG1 CS AddOtherRemove"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS AddOtherRemove";

    [Test]
    procedure Group1_ChangedSet_AddOtherRemoveFirst_Act()
    var
        B: Record "REC FG1 CS AddOtherRemove";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Flag, false); B.SetRange(Tag); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_AddOtherRemoveFirst_Act', O);
        Observer.Expect('T1_AddOtherRemoveFirst_Act', 'A: c=3 ids=1,2,5, g0={} g1={Flag: No} B: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_AddOtherRemoveFirst_NextTest()
    var
        N: Record "REC FG1 CS AddOtherRemove";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_AddOtherRemoveFirst_SameUnit', O);
        Observer.Expect('T2_AddOtherRemoveFirst_SameUnit', 'N: c=3 ids=1,2,5, g0={} g1={Flag: No} e=No first=1 N1: c=3 ids=1,2,5, has=Yes A: c=3 ids=1,2,5, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS AddOtherRemove") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS AddOtherRemove") Out: Text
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
        Row: Record "REC FG1 CS AddOtherRemove";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS AddOtherRemove";
        Y: Record "REC FG1 CS AddOtherRemove";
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
        Row: Record "REC FG1 CS AddOtherRemove";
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

table 63103 "REC FG1 CS AddRemove"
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

codeunit 63090 "REC FG1 CS AddRemove"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS AddRemove";

    [Test]
    procedure Group1_ChangedSet_AddRemove_Act()
    var
        B: Record "REC FG1 CS AddRemove";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Flag, false); B.SetRange(Flag); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_AddRemove_Act', O);
        Observer.Expect('T1_AddRemove_Act', 'A: c=3 ids=1,3,5, g0={} g1={Tag: 1} B: c=3 ids=1,3,5, g0={} g1={Tag: 1} N: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_AddRemove_NextTest()
    var
        N: Record "REC FG1 CS AddRemove";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_AddRemove_SameUnit', O);
        Observer.Expect('T2_AddRemove_SameUnit', 'N: c=3 ids=1,3,5, g0={} g1={Tag: 1} e=No first=1 N1: c=3 ids=1,3,5, has=Yes A: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS AddRemove") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS AddRemove") Out: Text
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
        Row: Record "REC FG1 CS AddRemove";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS AddRemove";
        Y: Record "REC FG1 CS AddRemove";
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
        Row: Record "REC FG1 CS AddRemove";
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

table 63104 "REC FG1 CS Control"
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

codeunit 63092 "REC FG1 CS Control"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS Control";

    [Test]
    procedure Group1_ChangedSet_Control_Act()
    var
        B: Record "REC FG1 CS Control";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_Control_Act', O);
        Observer.Expect('T1_Control_Act', 'A: c=3 ids=1,3,5, g0={} g1={Tag: 1} B: c=3 ids=1,3,5, g0={} g1={Tag: 1} N: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_Control_NextTest()
    var
        N: Record "REC FG1 CS Control";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_Control_SameUnit', O);
        Observer.Expect('T2_Control_SameUnit', 'N: c=3 ids=1,3,5, g0={} g1={Tag: 1} e=No first=1 N1: c=3 ids=1,3,5, has=Yes A: c=3 ids=1,3,5, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS Control") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS Control") Out: Text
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
        Row: Record "REC FG1 CS Control";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS Control";
        Y: Record "REC FG1 CS Control";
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
        Row: Record "REC FG1 CS Control";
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

table 63105 "REC FG1 CS FilterValue"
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

codeunit 63094 "REC FG1 CS FilterValue"
{
    Subtype = Test;

    var
        A: Record "REC FG1 CS FilterValue";

    [Test]
    procedure Group1_ChangedSet_FilterValue_Act()
    var
        B: Record "REC FG1 CS FilterValue";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); B.FilterGroup(1); B.SetFilter(Tag, '2|3'); B.FilterGroup(0);
        O := 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh();
        Observer.Observe('T1_FilterValue_Act', O);
        Observer.Expect('T1_FilterValue_Act', 'A: c=3 ids=2,4,6, g0={} g1={Tag: 2|3} B: c=3 ids=2,4,6, g0={} g1={Tag: 2|3} N: c=3 ids=2,4,6, g0={} g1={Tag: 2|3}');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ChangedSet_FilterValue_NextTest()
    var
        N: Record "REC FG1 CS FilterValue";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        O := 'N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first='; if N.FindFirst() then O += Format(N.Id);
        N.FilterGroup(1); O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N) + ' has=' + Format(N.HasFilter()); N.FilterGroup(0);
        O += ' A: ' + V(A);
        Clean();
        Observer.Observe('T2_FilterValue_SameUnit', O);
        Observer.Expect('T2_FilterValue_SameUnit', 'N: c=3 ids=2,4,6, g0={} g1={Tag: 2|3} e=No first=2 N1: c=3 ids=2,4,6, has=Yes A: c=3 ids=2,4,6, g0={} g1={Tag: 2|3}');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "REC FG1 CS FilterValue") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 CS FilterValue") Out: Text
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
        Row: Record "REC FG1 CS FilterValue";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 CS FilterValue";
        Y: Record "REC FG1 CS FilterValue";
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
        Row: Record "REC FG1 CS FilterValue";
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
