// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: install code writes what it reads; each place has its own table
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: install code sets and reads a filter in group 1; the rows it writes are read by RECFG1InstallSession
// BC versions: measured on BC 28.5 by a local run (standalone app). That result becomes proof when the corpus CI has run
// these tests on the BC versions it covers; 27.5 and 29.0 are not measured yet.
// The install code here reads and writes only the eight "REC FG1 IN ..." tables of RECFG1InstallSessionCode1: no number
// sequence, no Commit, no other table, no IsolatedStorage (owner decision for .github/scripts/check-install-triggers.py).

table 63128 "REC FG1 IN PC Rows"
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

table 63129 "REC FG1 IN PD Rows"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63130 "REC FG1 IN HC Rows"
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

table 63131 "REC FG1 IN HD Rows"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63132 "REC FG1 IN SC Rows"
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

table 63133 "REC FG1 IN SD Rows"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63134 "REC FG1 IN XD Rows"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63127 "REC FG1 IN Result"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Value; Text[2048]) { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

codeunit 63173 "REC FG1 IN Writer"
{
    procedure Put(NewCode: Text; NewValue: Text)
    var
        Row: Record "REC FG1 IN Result";
    begin
        Row.Code := CopyStr(NewCode, 1, 20);
        Row.Value := CopyStr(NewValue, 1, 2048);
        if Row.Insert() then;
    end;
}

codeunit 63175 "REC FG1 IN Act PC"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN PC Rows";
    begin
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
    end;

    procedure RunIt()
    begin
        Seed();
        SetIt();
        ReadIt();
    end;

    procedure ReadIt()
    var
        A: Record "REC FG1 IN PC Rows";
        B: Record "REC FG1 IN PC Rows";
        C: Record "REC FG1 IN PC Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('PC-1COUNT', 'c=' + Format(A.Count()));
        W.Put('PC-2SET', 'ids=' + Ids(A));
        W.Put('PC-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('PC-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('PC-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN PC Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN PC Rows") Out: Text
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
        Row: Record "REC FG1 IN PC Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN PC Rows";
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

codeunit 63178 "REC FG1 IN Act PD"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN PD Rows";
    begin
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
    end;

    procedure RunIt()
    begin
        Seed();
        SetIt();
        ReadIt();
    end;

    procedure ReadIt()
    var
        A: Record "REC FG1 IN PD Rows";
        B: Record "REC FG1 IN PD Rows";
        C: Record "REC FG1 IN PD Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('PD-1COUNT', 'c=' + Format(A.Count()));
        W.Put('PD-2SET', 'ids=' + Ids(A));
        W.Put('PD-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('PD-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('PD-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN PD Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN PD Rows") Out: Text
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
        Row: Record "REC FG1 IN PD Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN PD Rows";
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

codeunit 63180 "REC FG1 IN Act HC"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN HC Rows";
    begin
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
    end;

    procedure RunIt()
    begin
        Seed();
        SetIt();
        ReadIt();
    end;

    procedure ReadIt()
    var
        A: Record "REC FG1 IN HC Rows";
        B: Record "REC FG1 IN HC Rows";
        C: Record "REC FG1 IN HC Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('HC-1COUNT', 'c=' + Format(A.Count()));
        W.Put('HC-2SET', 'ids=' + Ids(A));
        W.Put('HC-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('HC-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('HC-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN HC Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN HC Rows") Out: Text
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
        Row: Record "REC FG1 IN HC Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN HC Rows";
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

codeunit 63182 "REC FG1 IN Act HD"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN HD Rows";
    begin
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
    end;

    procedure RunIt()
    begin
        Seed();
        SetIt();
        ReadIt();
    end;

    procedure ReadIt()
    var
        A: Record "REC FG1 IN HD Rows";
        B: Record "REC FG1 IN HD Rows";
        C: Record "REC FG1 IN HD Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('HD-1COUNT', 'c=' + Format(A.Count()));
        W.Put('HD-2SET', 'ids=' + Ids(A));
        W.Put('HD-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('HD-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('HD-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN HD Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN HD Rows") Out: Text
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
        Row: Record "REC FG1 IN HD Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN HD Rows";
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
