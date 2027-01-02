// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: a RecordRef reads and deletes with its own filter while another variable set a filter in group 1
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63062 "REC FG1 OF DbRef G0 After"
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

codeunit 63054 "REC FG1 OF DbRef G0 After"
{
    Subtype = Test;

    [Test]
    procedure Group1_OwnFilter_DbRef_Group0_SetAfter()
    var
        R: RecordRef;
        S: Record "REC FG1 OF DbRef G0 After";
        N: Record "REC FG1 OF DbRef G0 After";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        R.Open(Database::"REC FG1 OF DbRef G0 After"); S.FilterGroup(1); S.SetRange(Flag, false); S.FilterGroup(0); R.Field(2).SetRange(1);
        O := 'R: ' + ReadRef(R) + ' N: ' + V(N);
        R.DeleteAll();
        O += ' | del left=' + LeftRef(R) + ' N: ' + Fresh();
        O += Clean();
        Observer.Observe('TRD_DbRef_G0_After', O);
        Observer.Expect('TRD_DbRef_G0_After', 'R: c=2 e=No first=1 ids=1,5, has=Yes g0={Tag: 1} g1={Flag: No} has1=Yes N: c=3 ids=1,2,5, g0={} g1={Flag: No} | del left=2, N: c=1 ids=2, g0={} g1={Flag: No} left={}');
        Observer.Verify();
    end;

    local procedure ReadRef(var R: RecordRef) Out: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        Out := 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' first=';
        if R.FindFirst() then
            Out += Format(R.Field(1).Value);
        Out += ' ids=' + RefIds(R) + ' has=' + Format(R.HasFilter);
        R.FilterGroup(0);
        Out += ' g0={' + R.GetFilters + '}';
        R.FilterGroup(1);
        Out += ' g1={' + R.GetFilters + '} has1=' + Format(R.HasFilter);
        R.FilterGroup(Group);
    end;

    local procedure RefIds(var R: RecordRef) Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Field(1).Value) + ',';
            until R.Next() = 0;
    end;

    local procedure LeftRef(var R: RecordRef) Out: Text
    begin
        R.Reset();
        Out := RefIds(R);
    end;

    local procedure Ids(var R: Record "REC FG1 OF DbRef G0 After") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 OF DbRef G0 After") Out: Text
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
        Row: Record "REC FG1 OF DbRef G0 After";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 OF DbRef G0 After";
        Y: Record "REC FG1 OF DbRef G0 After";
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
        Row: Record "REC FG1 OF DbRef G0 After";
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

table 63067 "REC FG1 OF DbRef G0 Before"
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

codeunit 63055 "REC FG1 OF DbRef G0 Before"
{
    Subtype = Test;

    [Test]
    procedure Group1_OwnFilter_DbRef_Group0_SetBefore()
    var
        R: RecordRef;
        S: Record "REC FG1 OF DbRef G0 Before";
        N: Record "REC FG1 OF DbRef G0 Before";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        R.Open(Database::"REC FG1 OF DbRef G0 Before"); R.Field(2).SetRange(1); S.FilterGroup(1); S.SetRange(Flag, false); S.FilterGroup(0);
        O := 'R: ' + ReadRef(R) + ' N: ' + V(N);
        R.DeleteAll();
        O += ' | del left=' + LeftRef(R) + ' N: ' + Fresh();
        O += Clean();
        Observer.Observe('TRD_DbRef_G0_Before', O);
        Observer.Expect('TRD_DbRef_G0_Before', 'R: c=2 e=No first=1 ids=1,5, has=Yes g0={Tag: 1} g1={Flag: No} has1=Yes N: c=3 ids=1,2,5, g0={} g1={Flag: No} | del left=2, N: c=1 ids=2, g0={} g1={Flag: No} left={}');
        Observer.Verify();
    end;

    local procedure ReadRef(var R: RecordRef) Out: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        Out := 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' first=';
        if R.FindFirst() then
            Out += Format(R.Field(1).Value);
        Out += ' ids=' + RefIds(R) + ' has=' + Format(R.HasFilter);
        R.FilterGroup(0);
        Out += ' g0={' + R.GetFilters + '}';
        R.FilterGroup(1);
        Out += ' g1={' + R.GetFilters + '} has1=' + Format(R.HasFilter);
        R.FilterGroup(Group);
    end;

    local procedure RefIds(var R: RecordRef) Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Field(1).Value) + ',';
            until R.Next() = 0;
    end;

    local procedure LeftRef(var R: RecordRef) Out: Text
    begin
        R.Reset();
        Out := RefIds(R);
    end;

    local procedure Ids(var R: Record "REC FG1 OF DbRef G0 Before") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 OF DbRef G0 Before") Out: Text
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
        Row: Record "REC FG1 OF DbRef G0 Before";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 OF DbRef G0 Before";
        Y: Record "REC FG1 OF DbRef G0 Before";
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
        Row: Record "REC FG1 OF DbRef G0 Before";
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

table 63068 "REC FG1 OF DbRef G1 After"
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

codeunit 63056 "REC FG1 OF DbRef G1 After"
{
    Subtype = Test;

    [Test]
    procedure Group1_OwnFilter_DbRef_Group1_SetAfter()
    var
        R: RecordRef;
        S: Record "REC FG1 OF DbRef G1 After";
        N: Record "REC FG1 OF DbRef G1 After";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        R.Open(Database::"REC FG1 OF DbRef G1 After"); S.FilterGroup(1); S.SetRange(Flag, false); S.FilterGroup(0); R.FilterGroup(1); R.Field(2).SetRange(1); R.FilterGroup(0);
        O := 'R: ' + ReadRef(R) + ' N: ' + V(N);
        R.DeleteAll();
        O += ' | del left=' + LeftRef(R) + ' N: ' + Fresh();
        O += Clean();
        Observer.Observe('TRD_DbRef_G1_After', O);
        Observer.Expect('TRD_DbRef_G1_After', 'R: c=2 e=No first=1 ids=1,5, has=No g0={} g1={Tag: 1, Flag: No} has1=Yes N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} | del left= N: c=0 ids= g0={} g1={Tag: 1, Flag: No} left={}');
        Observer.Verify();
    end;

    local procedure ReadRef(var R: RecordRef) Out: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        Out := 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' first=';
        if R.FindFirst() then
            Out += Format(R.Field(1).Value);
        Out += ' ids=' + RefIds(R) + ' has=' + Format(R.HasFilter);
        R.FilterGroup(0);
        Out += ' g0={' + R.GetFilters + '}';
        R.FilterGroup(1);
        Out += ' g1={' + R.GetFilters + '} has1=' + Format(R.HasFilter);
        R.FilterGroup(Group);
    end;

    local procedure RefIds(var R: RecordRef) Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Field(1).Value) + ',';
            until R.Next() = 0;
    end;

    local procedure LeftRef(var R: RecordRef) Out: Text
    begin
        R.Reset();
        Out := RefIds(R);
    end;

    local procedure Ids(var R: Record "REC FG1 OF DbRef G1 After") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 OF DbRef G1 After") Out: Text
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
        Row: Record "REC FG1 OF DbRef G1 After";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 OF DbRef G1 After";
        Y: Record "REC FG1 OF DbRef G1 After";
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
        Row: Record "REC FG1 OF DbRef G1 After";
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

table 63069 "REC FG1 OF DbRef G1 Before"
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

codeunit 63059 "REC FG1 OF DbRef G1 Before"
{
    Subtype = Test;

    [Test]
    procedure Group1_OwnFilter_DbRef_Group1_SetBefore()
    var
        R: RecordRef;
        S: Record "REC FG1 OF DbRef G1 Before";
        N: Record "REC FG1 OF DbRef G1 Before";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        R.Open(Database::"REC FG1 OF DbRef G1 Before"); R.FilterGroup(1); R.Field(2).SetRange(1); R.FilterGroup(0); S.FilterGroup(1); S.SetRange(Flag, false); S.FilterGroup(0);
        O := 'R: ' + ReadRef(R) + ' N: ' + V(N);
        R.DeleteAll();
        O += ' | del left=' + LeftRef(R) + ' N: ' + Fresh();
        O += Clean();
        Observer.Observe('TRD_DbRef_G1_Before', O);
        Observer.Expect('TRD_DbRef_G1_Before', 'R: c=2 e=No first=1 ids=1,5, has=No g0={} g1={Tag: 1, Flag: No} has1=Yes N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} | del left= N: c=0 ids= g0={} g1={Tag: 1, Flag: No} left={}');
        Observer.Verify();
    end;

    local procedure ReadRef(var R: RecordRef) Out: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        Out := 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' first=';
        if R.FindFirst() then
            Out += Format(R.Field(1).Value);
        Out += ' ids=' + RefIds(R) + ' has=' + Format(R.HasFilter);
        R.FilterGroup(0);
        Out += ' g0={' + R.GetFilters + '}';
        R.FilterGroup(1);
        Out += ' g1={' + R.GetFilters + '} has1=' + Format(R.HasFilter);
        R.FilterGroup(Group);
    end;

    local procedure RefIds(var R: RecordRef) Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Field(1).Value) + ',';
            until R.Next() = 0;
    end;

    local procedure LeftRef(var R: RecordRef) Out: Text
    begin
        R.Reset();
        Out := RefIds(R);
    end;

    local procedure Ids(var R: Record "REC FG1 OF DbRef G1 Before") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 OF DbRef G1 Before") Out: Text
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
        Row: Record "REC FG1 OF DbRef G1 Before";
    begin
        exit(V(Row));
    end;

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 OF DbRef G1 Before";
        Y: Record "REC FG1 OF DbRef G1 Before";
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
        Row: Record "REC FG1 OF DbRef G1 Before";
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
