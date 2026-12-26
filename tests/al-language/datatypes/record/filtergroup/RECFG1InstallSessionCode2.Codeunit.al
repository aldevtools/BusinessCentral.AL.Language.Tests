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

codeunit 63184 "REC FG1 IN Act SC"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN SC Rows";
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
        A: Record "REC FG1 IN SC Rows";
        B: Record "REC FG1 IN SC Rows";
        C: Record "REC FG1 IN SC Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('SC-1COUNT', 'c=' + Format(A.Count()));
        W.Put('SC-2SET', 'ids=' + Ids(A));
        W.Put('SC-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('SC-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('SC-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN SC Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN SC Rows") Out: Text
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
        Row: Record "REC FG1 IN SC Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN SC Rows";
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

codeunit 63187 "REC FG1 IN Act SD"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN SD Rows";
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
        A: Record "REC FG1 IN SD Rows";
        B: Record "REC FG1 IN SD Rows";
        C: Record "REC FG1 IN SD Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('SD-1COUNT', 'c=' + Format(A.Count()));
        W.Put('SD-2SET', 'ids=' + Ids(A));
        W.Put('SD-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('SD-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('SD-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN SD Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN SD Rows") Out: Text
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
        Row: Record "REC FG1 IN SD Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN SD Rows";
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

codeunit 63188 "REC FG1 IN Act XD"
{
    procedure SetIt()
    var
        S: Record "REC FG1 IN XD Rows";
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
        A: Record "REC FG1 IN XD Rows";
        B: Record "REC FG1 IN XD Rows";
        C: Record "REC FG1 IN XD Rows";
        W: Codeunit "REC FG1 IN Writer";
    begin
        W.Put('XD-1COUNT', 'c=' + Format(A.Count()));
        W.Put('XD-2SET', 'ids=' + Ids(A));
        W.Put('XD-3FILTERS', V(A));
        B.FilterGroup(1);
        B.SetRange(Flag, false);
        B.FilterGroup(0);
        W.Put('XD-4SECOND', 'A: ' + V(A) + ' B: ' + V(B) + ' N: ' + Fresh());
        C.FilterGroup(1);
        C.SetRange(Tag);
        C.FilterGroup(0);
        W.Put('XD-5TAKEBACK', 'A: ' + V(A) + ' C: ' + V(C) + ' N: ' + Fresh());
    end;

    local procedure Ids(var R: Record "REC FG1 IN XD Rows") Out: Text
    begin
        if R.FindSet() then
            repeat
                Out += Format(R.Id) + ',';
            until R.Next() = 0;
    end;

    local procedure V(var R: Record "REC FG1 IN XD Rows") Out: Text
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
        Row: Record "REC FG1 IN XD Rows";
    begin
        exit(V(Row));
    end;

    local procedure Seed()
    var
        Row: Record "REC FG1 IN XD Rows";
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

codeunit 63189 "REC FG1 IN Helper"
{
    procedure PerCompany()
    var
        Act: Codeunit "REC FG1 IN Act HC";
    begin
        Act.RunIt();
    end;

    procedure PerDatabase()
    var
        Act: Codeunit "REC FG1 IN Act HD";
    begin
        Act.RunIt();
    end;
}

codeunit 63190 "REC FG1 IN Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        Row: Record "REC FG1 IN PD Rows";
        S: Record "REC FG1 IN PD Rows";
        Act: Codeunit "REC FG1 IN Act PD";
        Cross: Codeunit "REC FG1 IN Act XD";
        Helper: Codeunit "REC FG1 IN Helper";
        I: Integer;
    begin
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := I;
            Row.Tag := Tags(I);
            Row.Flag := I in [3, 4, 6];
            if Row.Insert() then;
        end;
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
        Act.ReadIt();
        Cross.ReadIt();
        Helper.PerDatabase();
    end;

    trigger OnInstallAppPerCompany()
    var
        Row: Record "REC FG1 IN PC Rows";
        S: Record "REC FG1 IN PC Rows";
        Row2: Record "REC FG1 IN XD Rows";
        Act: Codeunit "REC FG1 IN Act PC";
        Cross: Codeunit "REC FG1 IN Act XD";
        Helper: Codeunit "REC FG1 IN Helper";
        I: Integer;
        ActTT: Codeunit "REC FG1 IN Act TT";
        ActFR: Codeunit "REC FG1 IN Act FR";
        ActTRY: Codeunit "REC FG1 IN Act TRY";
    begin
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := I;
            Row.Tag := Tags(I);
            Row.Flag := I in [3, 4, 6];
            if Row.Insert() then;
            Row2.Init();
            Row2.Id := I;
            Row2.Tag := Tags(I);
            Row2.Flag := I in [3, 4, 6];
            if Row2.Insert() then;
        end;
        S.FilterGroup(1);
        S.SetRange(Tag, 1);
        S.FilterGroup(0);
        Act.ReadIt();
        Cross.SetIt();
        Helper.PerCompany();
        ActTT.RunIt();
        ActFR.RunIt();
        ActTRY.RunIt();
    end;

    local procedure Tags(I: Integer): Integer
    begin
        case I of
            1, 3, 5:
                exit(1);
            2, 4:
                exit(2);
        end;
        exit(3);
    end;
}

codeunit 63192 "REC FG1 IN Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Act: Codeunit "REC FG1 IN Act SC";
    begin
        Act.RunIt();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerDatabase', '', false, false)]
    local procedure InstallPerDatabase()
    var
        Act: Codeunit "REC FG1 IN Act SD";
    begin
        Act.RunIt();
    end;
}
