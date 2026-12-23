// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables, tests, subscribers and log codeunits from 63000 on
// Probe: al-runner issue 10646.
// Area: the calls of another Record variable while one set stands in filter group 1: writes with their triggers, a reader that
// stands in group 1, and a second variable that sets or takes back a filter in group 1.
// Each cell has its own table: a filter in group 1 can stay on a table for the session (P145PageRunView.al).
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63000 "REC FG1 LF WBoolInsOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolInsOut";
        Log: Codeunit "REC FG1 LF Log WBoolInsOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63129 "REC FG1 LF Log WBoolInsOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63001 "REC FG1 LF WBoolInsOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolInsOut()
    var
        R: Record "REC FG1 LF WBoolInsOut";
        L: Codeunit "REC FG1 LF Log WBoolInsOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Init(); R.Id := 10; R.Flag := true; O += Format(R.Insert(true)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=I10 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,2:B,3:C,4:D,10:, after=c=2 ids=1,3, g0={} g1={Flag: No} fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolInsOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolInsOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolInsOut") Out: Text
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
        Row: Record "REC FG1 LF WBoolInsOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolInsOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolInsOut";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63005 "REC FG1 LF WBoolInsFalse"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolInsFalse";
        Log: Codeunit "REC FG1 LF Log WBoolInsFalse";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63132 "REC FG1 LF Log WBoolInsFalse"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63002 "REC FG1 LF WBoolInsFalse"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolInsFalse()
    var
        R: Record "REC FG1 LF WBoolInsFalse";
        L: Codeunit "REC FG1 LF Log WBoolInsFalse";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Init(); R.Id := 10; R.Flag := true; O += Format(R.Insert(false)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log= rows=1:A,2:B,3:C,4:D,10:, fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolInsFalse";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolInsFalse") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolInsFalse") Out: Text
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
        Row: Record "REC FG1 LF WBoolInsFalse";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolInsFalse";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolInsFalse";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63006 "REC FG1 LF WBoolModOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolModOut";
        Log: Codeunit "REC FG1 LF Log WBoolModOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63134 "REC FG1 LF Log WBoolModOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63003 "REC FG1 LF WBoolModOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolModOut()
    var
        R: Record "REC FG1 LF WBoolModOut";
        L: Codeunit "REC FG1 LF Log WBoolModOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Get(2); R.Name := 'Z'; O += Format(R.Modify(true)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=M2 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,2:Z,3:C,4:D, after=c=2 ids=1,3, g0={} g1={Flag: No} fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolModOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolModOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolModOut") Out: Text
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
        Row: Record "REC FG1 LF WBoolModOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolModOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolModOut";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63007 "REC FG1 LF WBoolDelOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolDelOut";
        Log: Codeunit "REC FG1 LF Log WBoolDelOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63136 "REC FG1 LF Log WBoolDelOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63004 "REC FG1 LF WBoolDelOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolDelOut()
    var
        R: Record "REC FG1 LF WBoolDelOut";
        L: Codeunit "REC FG1 LF Log WBoolDelOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Get(2); O += Format(R.Delete(true)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=D2 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,3:C,4:D, after=c=2 ids=1,3, g0={} g1={Flag: No} fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolDelOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolDelOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolDelOut") Out: Text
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
        Row: Record "REC FG1 LF WBoolDelOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolDelOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolDelOut";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63008 "REC FG1 LF WBoolRenOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolRenOut";
        Log: Codeunit "REC FG1 LF Log WBoolRenOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63138 "REC FG1 LF Log WBoolRenOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63005 "REC FG1 LF WBoolRenOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolRenOut()
    var
        R: Record "REC FG1 LF WBoolRenOut";
        L: Codeunit "REC FG1 LF Log WBoolRenOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Get(2); O += Format(R.Rename(21)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=R21 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,3:C,4:D,21:B, after=c=2 ids=1,3, g0={} g1={Flag: No} fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolRenOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolRenOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolRenOut") Out: Text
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
        Row: Record "REC FG1 LF WBoolRenOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolRenOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolRenOut";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63009 "REC FG1 LF WBoolDelAll"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolDelAll";
        Log: Codeunit "REC FG1 LF Log WBoolDelAll";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63140 "REC FG1 LF Log WBoolDelAll"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63006 "REC FG1 LF WBoolDelAll"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolDelAll()
    var
        R: Record "REC FG1 LF WBoolDelAll";
        L: Codeunit "REC FG1 LF Log WBoolDelAll";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.DeleteAll(true); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', ' log=D1 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes;D3 fg=0 g0={} g1={Flag: No} c=1 other=1 get2=Yes get4=Yes; rows=2:B,4:D, after=c=0 ids= g0={} g1={Flag: No} fresh=c=0 ids= g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolDelAll";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolDelAll") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolDelAll") Out: Text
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
        Row: Record "REC FG1 LF WBoolDelAll";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolDelAll";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolDelAll";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63010 "REC FG1 LF WBoolModAll"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WBoolModAll";
        Log: Codeunit "REC FG1 LF Log WBoolModAll";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63142 "REC FG1 LF Log WBoolModAll"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63007 "REC FG1 LF WBoolModAll"
{
    Subtype = Test;

    [Test]
    procedure Group1_WBoolModAll()
    var
        R: Record "REC FG1 LF WBoolModAll";
        L: Codeunit "REC FG1 LF Log WBoolModAll";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.ModifyAll(Name, 'Z', true); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', ' log=M1 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes;M3 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:Z,2:B,3:Z,4:D, after=c=2 ids=1,3, g0={} g1={Flag: No} fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WBoolModAll";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WBoolModAll") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WBoolModAll") Out: Text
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
        Row: Record "REC FG1 LF WBoolModAll";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WBoolModAll";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WBoolModAll";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63011 "REC FG1 LF WKeyWInsOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WKeyWInsOut";
        Log: Codeunit "REC FG1 LF Log WKeyWInsOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63144 "REC FG1 LF Log WKeyWInsOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63008 "REC FG1 LF WKeyWInsOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WKeyWInsOut()
    var
        R: Record "REC FG1 LF WKeyWInsOut";
        L: Codeunit "REC FG1 LF Log WKeyWInsOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Init(); R.Id := 20;  O += Format(R.Insert(true)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=I20 fg=0 g0={} g1={Id: 1..3|10..19} c=3 other=3 get2=Yes get4=Yes; rows=1:A,2:B,3:C,4:D,20:, after=c=3 ids=1,2,3, g0={} g1={Id: 1..3|10..19} fresh=c=3 ids=1,2,3, g0={} g1={Id: 1..3|10..19}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WKeyWInsOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WKeyWInsOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WKeyWInsOut") Out: Text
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
        Row: Record "REC FG1 LF WKeyWInsOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WKeyWInsOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WKeyWInsOut";
    begin
        S.FilterGroup(1);
        S.SetFilter(Id, '1..3|10..19');
        S.FilterGroup(0);
    end;
}

table 63012 "REC FG1 LF WKeyWDelAll"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WKeyWDelAll";
        Log: Codeunit "REC FG1 LF Log WKeyWDelAll";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63146 "REC FG1 LF Log WKeyWDelAll"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63009 "REC FG1 LF WKeyWDelAll"
{
    Subtype = Test;

    [Test]
    procedure Group1_WKeyWDelAll()
    var
        R: Record "REC FG1 LF WKeyWDelAll";
        L: Codeunit "REC FG1 LF Log WKeyWDelAll";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.DeleteAll(true); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', ' log=D1 fg=0 g0={} g1={Id: 1..3|10..19} c=3 other=3 get2=Yes get4=Yes;D2 fg=0 g0={} g1={Id: 1..3|10..19} c=2 other=2 get2=Yes get4=Yes;D3 fg=0 g0={} g1={Id: 1..3|10..19} c=1 other=1 get2=No get4=Yes; rows=4:D, after=c=0 ids= g0={} g1={Id: 1..3|10..19} fresh=c=0 ids= g0={} g1={Id: 1..3|10..19}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WKeyWDelAll";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WKeyWDelAll") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WKeyWDelAll") Out: Text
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
        Row: Record "REC FG1 LF WKeyWDelAll";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WKeyWDelAll";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WKeyWDelAll";
    begin
        S.FilterGroup(1);
        S.SetFilter(Id, '1..3|10..19');
        S.FilterGroup(0);
    end;
}

table 63013 "REC FG1 LF WSubInsOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WSubInsOut";
        Log: Codeunit "REC FG1 LF Log WSubInsOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63073 "REC FG1 LF Subs WSubInsOut"
{
    [EventSubscriber(ObjectType::Table, Database::"REC FG1 LF WSubInsOut", OnBeforeInsertEvent, '', false, false)]
    local procedure BeforeInsert(var Rec: Record "REC FG1 LF WSubInsOut")
    begin
        Rec.See('bi');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FG1 LF WSubInsOut", OnAfterModifyEvent, '', false, false)]
    local procedure AfterModify(var Rec: Record "REC FG1 LF WSubInsOut")
    begin
        Rec.See('am');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FG1 LF WSubInsOut", OnBeforeDeleteEvent, '', false, false)]
    local procedure BeforeDelete(var Rec: Record "REC FG1 LF WSubInsOut")
    begin
        Rec.See('bd');
    end;
}

codeunit 63148 "REC FG1 LF Log WSubInsOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63010 "REC FG1 LF WSubInsOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WSubInsOut()
    var
        R: Record "REC FG1 LF WSubInsOut";
        L: Codeunit "REC FG1 LF Log WSubInsOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.Init(); R.Id := 10; R.Flag := true; O += Format(R.Insert(true)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=bi10 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes;I10 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,2:B,3:C,4:D,10:, fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WSubInsOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WSubInsOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WSubInsOut") Out: Text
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
        Row: Record "REC FG1 LF WSubInsOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WSubInsOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WSubInsOut";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63014 "REC FG1 LF WSubDelAll"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WSubDelAll";
        Log: Codeunit "REC FG1 LF Log WSubDelAll";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63074 "REC FG1 LF Subs WSubDelAll"
{
    [EventSubscriber(ObjectType::Table, Database::"REC FG1 LF WSubDelAll", OnBeforeInsertEvent, '', false, false)]
    local procedure BeforeInsert(var Rec: Record "REC FG1 LF WSubDelAll")
    begin
        Rec.See('bi');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FG1 LF WSubDelAll", OnAfterModifyEvent, '', false, false)]
    local procedure AfterModify(var Rec: Record "REC FG1 LF WSubDelAll")
    begin
        Rec.See('am');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC FG1 LF WSubDelAll", OnBeforeDeleteEvent, '', false, false)]
    local procedure BeforeDelete(var Rec: Record "REC FG1 LF WSubDelAll")
    begin
        Rec.See('bd');
    end;
}

codeunit 63150 "REC FG1 LF Log WSubDelAll"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63011 "REC FG1 LF WSubDelAll"
{
    Subtype = Test;

    [Test]
    procedure Group1_WSubDelAll()
    var
        R: Record "REC FG1 LF WSubDelAll";
        L: Codeunit "REC FG1 LF Log WSubDelAll";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); L.Start(); R.DeleteAll(true); O += ' log=' + L.Take() + ' rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', ' log=bd1 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes;D1 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes;bd3 fg=0 g0={} g1={Flag: No} c=1 other=1 get2=Yes get4=Yes;D3 fg=0 g0={} g1={Flag: No} c=1 other=1 get2=Yes get4=Yes; rows=2:B,4:D, fresh=c=0 ids= g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WSubDelAll";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WSubDelAll") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WSubDelAll") Out: Text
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
        Row: Record "REC FG1 LF WSubDelAll";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WSubDelAll";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF WSubDelAll";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63015 "REC FG1 LF WSetterInsOut"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF WSetterInsOut";
        Log: Codeunit "REC FG1 LF Log WSetterInsOut";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63152 "REC FG1 LF Log WSetterInsOut"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63012 "REC FG1 LF WSetterInsOut"
{
    Subtype = Test;

    [Test]
    procedure Group1_WSetterInsOut()
    var
        R: Record "REC FG1 LF WSetterInsOut";
        L: Codeunit "REC FG1 LF Log WSetterInsOut";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        R.FilterGroup(1); R.SetRange(Flag, false); R.FilterGroup(0); L.Start(); R.Init(); R.Id := 10; R.Flag := true; O += Format(R.Insert(true)); O += ' log=' + L.Take() + ' rows=' + Rows() + ' after=' + V(R) + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=I10 fg=0 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,2:B,3:C,4:D,10:, after=c=2 ids=1,3, g0={} g1={Flag: No} fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF WSetterInsOut";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF WSetterInsOut") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF WSetterInsOut") Out: Text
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
        Row: Record "REC FG1 LF WSetterInsOut";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF WSetterInsOut";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63016 "REC FG1 LF GBool"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63013 "REC FG1 LF GBool"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBool()
    var
        R, C: Record "REC FG1 LF GBool";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); O += 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' ids=' + Ids(R); O += ' first='; if R.FindFirst() then O += Format(R.Id); O += ' step=' + Format(R.Next()) + ':' + Format(R.Id); O += ' last='; if R.FindLast() then O += Format(R.Id); O += ' get1=' + Format(R.Get(1)) + ' get2=' + Format(R.Get(2)) + ' get4=' + Format(R.Get(4)); O += ' gf={' + R.GetFilters() + '} gfl={' + R.GetFilter(Flag) + '} has=' + Format(R.HasFilter()); C.CopyFilters(R); O += ' copy=' + V(C) + ' copyhas=' + Format(C.HasFilter()); O += ' fg=' + Format(R.FilterGroup()); R.FilterGroup(0); O += ' g0c=' + Format(R.Count()) + ' g0has=' + Format(R.HasFilter()) + ' g0gfl={' + R.GetFilter(Flag) + '}';
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=2 e=No ids=1,3, first=1 step=1:3 last=3 get1=Yes get2=Yes get4=Yes gf={Flag: No} gfl={No} has=Yes copy=c=2 ids=1,3, g0={} g1={Flag: No} copyhas=Yes fg=1 g0c=2 g0has=No g0gfl={}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBool";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBool") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBool") Out: Text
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
        Row: Record "REC FG1 LF GBool";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBool";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBool";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63017 "REC FG1 LF GInt1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63014 "REC FG1 LF GInt1"
{
    Subtype = Test;

    [Test]
    procedure Group1_GInt1()
    var
        R, C: Record "REC FG1 LF GInt1";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); O += 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' ids=' + Ids(R); O += ' first='; if R.FindFirst() then O += Format(R.Id); O += ' step=' + Format(R.Next()) + ':' + Format(R.Id); O += ' last='; if R.FindLast() then O += Format(R.Id); O += ' get1=' + Format(R.Get(1)) + ' get2=' + Format(R.Get(2)) + ' get4=' + Format(R.Get(4)); O += ' gf={' + R.GetFilters() + '} gfl={' + R.GetFilter(Tag) + '} has=' + Format(R.HasFilter()); C.CopyFilters(R); O += ' copy=' + V(C) + ' copyhas=' + Format(C.HasFilter()); O += ' fg=' + Format(R.FilterGroup()); R.FilterGroup(0); O += ' g0c=' + Format(R.Count()) + ' g0has=' + Format(R.HasFilter()) + ' g0gfl={' + R.GetFilter(Tag) + '}';
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=2 e=No ids=1,4, first=1 step=1:4 last=4 get1=Yes get2=Yes get4=Yes gf={Tag: 1} gfl={1} has=Yes copy=c=2 ids=1,4, g0={} g1={Tag: 1} copyhas=Yes fg=1 g0c=2 g0has=No g0gfl={}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GInt1";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GInt1") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GInt1") Out: Text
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
        Row: Record "REC FG1 LF GInt1";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GInt1";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GInt1";
    begin
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
    end;
}

table 63018 "REC FG1 LF GFlow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63015 "REC FG1 LF GFlow"
{
    Subtype = Test;

    [Test]
    procedure Group1_GFlow()
    var
        R, C: Record "REC FG1 LF GFlow";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); O += 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' ids=' + Ids(R); O += ' first='; if R.FindFirst() then O += Format(R.Id); O += ' step=' + Format(R.Next()) + ':' + Format(R.Id); O += ' last='; if R.FindLast() then O += Format(R.Id); O += ' get1=' + Format(R.Get(1)) + ' get2=' + Format(R.Get(2)) + ' get4=' + Format(R.Get(4)); O += ' gf={' + R.GetFilters() + '} gfl={' + R.GetFilter(Fl) + '} has=' + Format(R.HasFilter()); C.CopyFilters(R); O += ' copy=' + V(C) + ' copyhas=' + Format(C.HasFilter()); O += ' fg=' + Format(R.FilterGroup()); R.FilterGroup(0); O += ' g0c=' + Format(R.Count()) + ' g0has=' + Format(R.HasFilter()) + ' g0gfl={' + R.GetFilter(Fl) + '}';
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=4 e=No ids=1,2,3,4, first=1 step=1:2 last=4 get1=Yes get2=Yes get4=Yes gf={Fl: X} gfl={X} has=Yes copy=c=4 ids=1,2,3,4, g0={} g1={Fl: X} copyhas=Yes fg=1 g0c=4 g0has=No g0gfl={}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GFlow";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GFlow") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GFlow") Out: Text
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
        Row: Record "REC FG1 LF GFlow";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GFlow";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GFlow";
    begin
        S.FilterGroup(1);
        S.SetFilter(Fl, 'X');
        S.FilterGroup(0);
    end;
}

table 63019 "REC FG1 LF GOpt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63016 "REC FG1 LF GOpt"
{
    Subtype = Test;

    [Test]
    procedure Group1_GOpt()
    var
        R, C: Record "REC FG1 LF GOpt";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); O += 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' ids=' + Ids(R); O += ' first='; if R.FindFirst() then O += Format(R.Id); O += ' step=' + Format(R.Next()) + ':' + Format(R.Id); O += ' last='; if R.FindLast() then O += Format(R.Id); O += ' get1=' + Format(R.Get(1)) + ' get2=' + Format(R.Get(2)) + ' get4=' + Format(R.Get(4)); O += ' gf={' + R.GetFilters() + '} gfl={' + R.GetFilter(Kind) + '} has=' + Format(R.HasFilter()); C.CopyFilters(R); O += ' copy=' + V(C) + ' copyhas=' + Format(C.HasFilter()); O += ' fg=' + Format(R.FilterGroup()); R.FilterGroup(0); O += ' g0c=' + Format(R.Count()) + ' g0has=' + Format(R.HasFilter()) + ' g0gfl={' + R.GetFilter(Kind) + '}';
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=3 e=No ids=1,3,4, first=1 step=1:3 last=4 get1=Yes get2=Yes get4=Yes gf={Kind: A|C} gfl={A|C} has=Yes copy=c=3 ids=1,3,4, g0={} g1={Kind: A|C} copyhas=Yes fg=1 g0c=3 g0has=No g0gfl={}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GOpt";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GOpt") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GOpt") Out: Text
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
        Row: Record "REC FG1 LF GOpt";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GOpt";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GOpt";
    begin
        S.FilterGroup(1);
        S.SetFilter(Kind, '%1|%2', S.Kind::A, S.Kind::C);
        S.FilterGroup(0);
    end;
}

table 63020 "REC FG1 LF GKeyRange"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63017 "REC FG1 LF GKeyRange"
{
    Subtype = Test;

    [Test]
    procedure Group1_GKeyRange()
    var
        R, C: Record "REC FG1 LF GKeyRange";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); O += 'c=' + Format(R.Count()) + ' e=' + Format(R.IsEmpty()) + ' ids=' + Ids(R); O += ' first='; if R.FindFirst() then O += Format(R.Id); O += ' step=' + Format(R.Next()) + ':' + Format(R.Id); O += ' last='; if R.FindLast() then O += Format(R.Id); O += ' get1=' + Format(R.Get(1)) + ' get2=' + Format(R.Get(2)) + ' get4=' + Format(R.Get(4)); O += ' gf={' + R.GetFilters() + '} gfl={' + R.GetFilter(Id) + '} has=' + Format(R.HasFilter()); C.CopyFilters(R); O += ' copy=' + V(C) + ' copyhas=' + Format(C.HasFilter()); O += ' fg=' + Format(R.FilterGroup()); R.FilterGroup(0); O += ' g0c=' + Format(R.Count()) + ' g0has=' + Format(R.HasFilter()) + ' g0gfl={' + R.GetFilter(Id) + '}';
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=2 e=No ids=2,3, first=2 step=1:3 last=3 get1=Yes get2=Yes get4=Yes gf={Id: 2..3} gfl={2..3} has=Yes copy=c=2 ids=2,3, g0={} g1={Id: 2..3} copyhas=Yes fg=1 g0c=2 g0has=No g0gfl={}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GKeyRange";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GKeyRange") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GKeyRange") Out: Text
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
        Row: Record "REC FG1 LF GKeyRange";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GKeyRange";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GKeyRange";
    begin
        S.FilterGroup(1);
        S.SetRange(Id, 2, 3);
        S.FilterGroup(0);
    end;
}

table 63021 "REC FG1 LF GBoolDeleteAll"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63018 "REC FG1 LF GBoolDeleteAll"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBoolDeleteAll()
    var
        R: Record "REC FG1 LF GBoolDeleteAll";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); R.DeleteAll(); O += 'rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'rows=2:B,4:D, fresh=c=0 ids= g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBoolDeleteAll";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBoolDeleteAll") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBoolDeleteAll") Out: Text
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
        Row: Record "REC FG1 LF GBoolDeleteAll";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBoolDeleteAll";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBoolDeleteAll";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63022 "REC FG1 LF GBoolModifyAll"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63019 "REC FG1 LF GBoolModifyAll"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBoolModifyAll()
    var
        R: Record "REC FG1 LF GBoolModifyAll";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); R.ModifyAll(Name, 'Z'); O += 'rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'rows=1:Z,2:B,3:Z,4:D, fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBoolModifyAll";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBoolModifyAll") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBoolModifyAll") Out: Text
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
        Row: Record "REC FG1 LF GBoolModifyAll";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBoolModifyAll";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBoolModifyAll";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63023 "REC FG1 LF GBoolTrigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF GBoolTrigger";
        Log: Codeunit "REC FG1 LF Log GBoolTrigger";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63167 "REC FG1 LF Log GBoolTrigger"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63020 "REC FG1 LF GBoolTrigger"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBoolTrigger()
    var
        R: Record "REC FG1 LF GBoolTrigger";
        L: Codeunit "REC FG1 LF Log GBoolTrigger";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); L.Start(); R.Init(); R.Id := 10; R.Flag := true; O += Format(R.Insert(true)); O += ' log=' + L.Take() + ' rows=' + Rows();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes log=I10 fg=1 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,2:B,3:C,4:D,10:,');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBoolTrigger";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBoolTrigger") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBoolTrigger") Out: Text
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
        Row: Record "REC FG1 LF GBoolTrigger";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBoolTrigger";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBoolTrigger";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63024 "REC FG1 LF GBoolTrigModify"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF GBoolTrigModify";
        Log: Codeunit "REC FG1 LF Log GBoolTrigModify";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63169 "REC FG1 LF Log GBoolTrigModify"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63021 "REC FG1 LF GBoolTrigModify"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBoolTrigModify()
    var
        R: Record "REC FG1 LF GBoolTrigModify";
        L: Codeunit "REC FG1 LF Log GBoolTrigModify";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); L.Start(); R.Get(2); R.Name := 'Z'; O += Format(R.Modify(true)); O += ' fg=' + Format(R.FilterGroup()) + ' log=' + L.Take() + ' rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes fg=1 log=M2 fg=1 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,2:Z,3:C,4:D, fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBoolTrigModify";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBoolTrigModify") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBoolTrigModify") Out: Text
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
        Row: Record "REC FG1 LF GBoolTrigModify";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBoolTrigModify";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBoolTrigModify";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63025 "REC FG1 LF GBoolTrigRename"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        See('I');
    end;

    trigger OnModify()
    begin
        See('M');
    end;

    trigger OnDelete()
    begin
        See('D');
    end;

    trigger OnRename()
    begin
        See('R');
    end;

    procedure See(Ev: Text)
    var
        Other: Record "REC FG1 LF GBoolTrigRename";
        Log: Codeunit "REC FG1 LF Log GBoolTrigRename";
        Group: Integer;
        Zero: Text;
        One: Text;
        N: Integer;
    begin
        if not Log.IsOn() then
            exit;
        Group := FilterGroup();
        FilterGroup(0);
        Zero := GetFilters();
        FilterGroup(1);
        One := GetFilters();
        FilterGroup(Group);
        N := Count();
        Log.Add(Ev + Format(Id) + ' fg=' + Format(Group) + ' g0={' + Zero + '} g1={' + One + '} c=' + Format(N) +
            ' other=' + Format(Other.Count()) + ' get2=' + Format(Other.Get(2)) + ' get4=' + Format(Other.Get(4)) + ';');
    end;
}

codeunit 63171 "REC FG1 LF Log GBoolTrigRename"
{
    SingleInstance = true;

    var
        On: Boolean;
        Text: Text;

    procedure Start()
    begin
        On := true;
        Text := '';
    end;

    procedure IsOn(): Boolean
    begin
        exit(On);
    end;

    procedure Add(Line: Text)
    begin
        On := false;
        Text += Line;
        On := true;
    end;

    procedure Take() Out: Text
    begin
        On := false;
        Out := Text;
        Text := '';
    end;
}

codeunit 63022 "REC FG1 LF GBoolTrigRename"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBoolTrigRename()
    var
        R: Record "REC FG1 LF GBoolTrigRename";
        L: Codeunit "REC FG1 LF Log GBoolTrigRename";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); L.Start(); R.Get(2); O += Format(R.Rename(21)); O += ' fg=' + Format(R.FilterGroup()) + ' log=' + L.Take() + ' rows=' + Rows() + ' fresh=' + Fresh();
        Observer.Observe('o', O);
        Observer.Expect('o', 'Yes fg=1 log=R21 fg=1 g0={} g1={Flag: No} c=2 other=2 get2=Yes get4=Yes; rows=1:A,3:C,4:D,21:B, fresh=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBoolTrigRename";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBoolTrigRename") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBoolTrigRename") Out: Text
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
        Row: Record "REC FG1 LF GBoolTrigRename";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBoolTrigRename";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBoolTrigRename";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63026 "REC FG1 LF GBoolInitReset"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63023 "REC FG1 LF GBoolInitReset"
{
    Subtype = Test;

    [Test]
    procedure Group1_GBoolInitReset()
    var
        R: Record "REC FG1 LF GBoolInitReset";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); R.FilterGroup(1); R.Init(); O += 'c=' + Format(R.Count()); R.Reset(); O += ' fg=' + Format(R.FilterGroup()) + ' v=' + V(R); R.FilterGroup(1); Clear(R); O += ' fg=' + Format(R.FilterGroup()) + ' v=' + V(R);
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=2 fg=0 v=c=2 ids=1,3, g0={} g1={Flag: No} fg=0 v=c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GBoolInitReset";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GBoolInitReset") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GBoolInitReset") Out: Text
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
        Row: Record "REC FG1 LF GBoolInitReset";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GBoolInitReset";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF GBoolInitReset";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63027 "REC FG1 LF GOwnOnly"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63024 "REC FG1 LF GOwnOnly"
{
    Subtype = Test;

    [Test]
    procedure Group1_GOwnOnly()
    var
        R: Record "REC FG1 LF GOwnOnly";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        R.FilterGroup(1); O += 'c=' + Format(R.Count()) + ' ids=' + Ids(R) + ' has=' + Format(R.HasFilter()); R.FilterGroup(0);
        Observer.Observe('o', O);
        Observer.Expect('o', 'c=4 ids=1,2,3,4, has=No');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF GOwnOnly";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF GOwnOnly") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF GOwnOnly") Out: Text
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
        Row: Record "REC FG1 LF GOwnOnly";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF GOwnOnly";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63028 "REC FG1 LF SFilterSame"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63025 "REC FG1 LF SFilterSame"
{
    Subtype = Test;

    [Test]
    procedure Group1_SFilterSame()
    var
        A, B, C: Record "REC FG1 LF SFilterSame";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetFilter(Flag, '%1', true); B.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=2 ids=2,4, g0={} g1={Flag: Yes} B:c=2 ids=2,4, g0={} g1={Flag: Yes} C:c=2 ids=2,4, g0={} g1={Flag: Yes} N:c=2 ids=2,4, g0={} g1={Flag: Yes}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SFilterSame";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SFilterSame") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SFilterSame") Out: Text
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
        Row: Record "REC FG1 LF SFilterSame";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SFilterSame";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63029 "REC FG1 LF SRangeOther"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63026 "REC FG1 LF SRangeOther"
{
    Subtype = Test;

    [Test]
    procedure Group1_SRangeOther()
    var
        A, B, C: Record "REC FG1 LF SRangeOther";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} B:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} C:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} N:c=1 ids=1, g0={} g1={Tag: 1, Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SRangeOther";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SRangeOther") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SRangeOther") Out: Text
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
        Row: Record "REC FG1 LF SRangeOther";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SRangeOther";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63030 "REC FG1 LF SRangeSameRet"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63027 "REC FG1 LF SRangeSameRet"
{
    Subtype = Test;

    [Test]
    procedure Group1_SRangeSameRet()
    var
        A, B, C: Record "REC FG1 LF SRangeSameRet";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        SetIt(); B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0); O += ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' B:c=2 ids=2,4, g0={} g1={Flag: Yes} C:c=2 ids=2,4, g0={} g1={Flag: Yes} N:c=2 ids=2,4, g0={} g1={Flag: Yes}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SRangeSameRet";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SRangeSameRet") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SRangeSameRet") Out: Text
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
        Row: Record "REC FG1 LF SRangeSameRet";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SRangeSameRet";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 LF SRangeSameRet";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63031 "REC FG1 LF SFilterOtherOwn"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63028 "REC FG1 LF SFilterOtherOwn"
{
    Subtype = Test;

    [Test]
    procedure Group1_SFilterOtherOwn()
    var
        A, B, C: Record "REC FG1 LF SFilterOtherOwn";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        B.FilterGroup(1); B.SetRange(Flag, false); B.FilterGroup(0); B.FilterGroup(1); B.SetFilter(Tag, '1|2'); B.FilterGroup(0); O += ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' B:c=1 ids=1, g0={} g1={Tag: 1|2, Flag: No} C:c=1 ids=1, g0={} g1={Tag: 1|2, Flag: No} N:c=1 ids=1, g0={} g1={Tag: 1|2, Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SFilterOtherOwn";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SFilterOtherOwn") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SFilterOtherOwn") Out: Text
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
        Row: Record "REC FG1 LF SFilterOtherOwn";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SFilterOtherOwn";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63036 "REC FG1 LF TTbFlagC"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63029 "REC FG1 LF TTbFlagC"
{
    Subtype = Test;

    [Test]
    procedure Group1_TTbFlagC()
    var
        A, B, C: Record "REC FG1 LF TTbFlagC";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0); C.FilterGroup(1); C.SetRange(Flag); C.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=2 ids=1,4, g0={} g1={Tag: 1} B:c=2 ids=1,4, g0={} g1={Tag: 1} C:c=2 ids=1,4, g0={} g1={Tag: 1} N:c=2 ids=1,4, g0={} g1={Tag: 1}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF TTbFlagC";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF TTbFlagC") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF TTbFlagC") Out: Text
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
        Row: Record "REC FG1 LF TTbFlagC";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF TTbFlagC";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63037 "REC FG1 LF TTbTagA"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63031 "REC FG1 LF TTbTagA"
{
    Subtype = Test;

    [Test]
    procedure Group1_TTbTagA()
    var
        A, B, C: Record "REC FG1 LF TTbTagA";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0); A.FilterGroup(1); A.SetRange(Tag); A.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=2 ids=1,3, g0={} g1={Flag: No} B:c=2 ids=1,3, g0={} g1={Flag: No} C:c=2 ids=1,3, g0={} g1={Flag: No} N:c=2 ids=1,3, g0={} g1={Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF TTbTagA";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF TTbTagA") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF TTbTagA") Out: Text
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
        Row: Record "REC FG1 LF TTbTagA";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF TTbTagA";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63038 "REC FG1 LF TResetB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63032 "REC FG1 LF TResetB"
{
    Subtype = Test;

    [Test]
    procedure Group1_TResetB()
    var
        A, B, C: Record "REC FG1 LF TResetB";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0); B.Reset(); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} B:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} C:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} N:c=1 ids=1, g0={} g1={Tag: 1, Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF TResetB";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF TResetB") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF TResetB") Out: Text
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
        Row: Record "REC FG1 LF TResetB";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF TResetB";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63039 "REC FG1 LF TClearC"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63033 "REC FG1 LF TClearC"
{
    Subtype = Test;

    [Test]
    procedure Group1_TClearC()
    var
        A, B, C: Record "REC FG1 LF TClearC";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0); Clear(C); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} B:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} C:c=1 ids=1, g0={} g1={Tag: 1, Flag: No} N:c=1 ids=1, g0={} g1={Tag: 1, Flag: No}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF TClearC";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF TClearC") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF TClearC") Out: Text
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
        Row: Record "REC FG1 LF TClearC";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF TClearC";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63040 "REC FG1 LF TSameB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63034 "REC FG1 LF TSameB"
{
    Subtype = Test;

    [Test]
    procedure Group1_TSameB()
    var
        A, B, C: Record "REC FG1 LF TSameB";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0); B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=4 ids=1,2,3,4, g0={} g1={} B:c=4 ids=1,2,3,4, g0={} g1={} C:c=4 ids=1,2,3,4, g0={} g1={} N:c=4 ids=1,2,3,4, g0={} g1={}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF TSameB";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF TSameB") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF TSameB") Out: Text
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
        Row: Record "REC FG1 LF TSameB";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF TSameB";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63041 "REC FG1 LF SKeyOther"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63035 "REC FG1 LF SKeyOther"
{
    Subtype = Test;

    [Test]
    procedure Group1_SKeyOther()
    var
        A, B, C: Record "REC FG1 LF SKeyOther";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Id, 1, 2); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Tag, 1); B.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=1 ids=1, g0={} g1={Id: 1..2, Tag: 1} B:c=1 ids=1, g0={} g1={Id: 1..2, Tag: 1} C:c=1 ids=1, g0={} g1={Id: 1..2, Tag: 1} N:c=1 ids=1, g0={} g1={Id: 1..2, Tag: 1}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SKeyOther";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SKeyOther") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SKeyOther") Out: Text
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
        Row: Record "REC FG1 LF SKeyOther";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SKeyOther";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63042 "REC FG1 LF SFlowSame"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63038 "REC FG1 LF SFlowSame"
{
    Subtype = Test;

    [Test]
    procedure Group1_SFlowSame()
    var
        A, B, C: Record "REC FG1 LF SFlowSame";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetFilter(Fl, 'X'); A.FilterGroup(0); B.FilterGroup(1); B.SetFilter(Fl, 'Y'); B.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=4 ids=1,2,3,4, g0={} g1={Fl: Y} B:c=4 ids=1,2,3,4, g0={} g1={Fl: Y} C:c=4 ids=1,2,3,4, g0={} g1={Fl: Y} N:c=4 ids=1,2,3,4, g0={} g1={Fl: Y}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SFlowSame";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SFlowSame") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SFlowSame") Out: Text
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
        Row: Record "REC FG1 LF SFlowSame";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SFlowSame";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}

table 63047 "REC FG1 LF SAgainTag"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Name; Code[20]) { }
        field(6; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 63039 "REC FG1 LF SAgainTag"
{
    Subtype = Test;

    [Test]
    procedure Group1_SAgainTag()
    var
        A, B, C: Record "REC FG1 LF SAgainTag";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Seed();
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0); B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0); A.FilterGroup(1); A.SetRange(Tag, 1); A.FilterGroup(0); O += ' A:' + V(A) + ' B:' + V(B) + ' C:' + V(C) + ' N:' + Fresh(); 
        Observer.Observe('o', O);
        Observer.Expect('o', ' A:c=1 ids=4, g0={} g1={Tag: 1, Flag: Yes} B:c=1 ids=4, g0={} g1={Tag: 1, Flag: Yes} C:c=1 ids=4, g0={} g1={Tag: 1, Flag: Yes} N:c=1 ids=4, g0={} g1={Tag: 1, Flag: Yes}');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Add(1, 1, false, 0, 'A');
        Add(2, 2, true, 1, 'B');
        Add(3, 3, false, 2, 'C');
        Add(4, 1, true, 0, 'D');
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean; NewKind: Integer; NewName: Code[20])
    var
        Row: Record "REC FG1 LF SAgainTag";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := NewKind;
        Row.Name := NewName;
        Row.Insert();
    end;

    local procedure Ids(var R: Record "REC FG1 LF SAgainTag") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 LF SAgainTag") Out: Text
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
        Row: Record "REC FG1 LF SAgainTag";
    begin
        exit(V(Row));
    end;

    local procedure Rows() Out: Text
    var
        Row: Record "REC FG1 LF SAgainTag";
        I: Integer;
    begin
        for I := 1 to 30 do
            if Row.Get(I) then
                Out += Format(I) + ':' + Row.Name + ',';
    end;
}
