// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: reads the rows and tables of RECFG1InstallSessionCode
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: what install code read while a filter in group 1 stood, and what the test session then sees
// BC versions: measured on BC 28.5 by a local run (standalone app). That result becomes proof when the corpus CI has run
// these tests on the BC versions it covers; 27.5 and 29.0 are not measured yet.
// The install code here reads and writes only the eight "REC FG1 IN ..." tables of RECFG1InstallSessionCode1: no number
// sequence, no Commit, no other table, no IsolatedStorage (owner decision for .github/scripts/check-install-triggers.py).

codeunit 63194 "REC FG1 IN Test PC"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_PerCompanyTrigger()
    var
        N: Record "REC FG1 IN PC Rows";
        N2: Record "REC FG1 IN PC Rows";
        B: Record "REC FG1 IN PC Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'PC-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_PC', O);
        Observer.Expect('TIN_Test_PC', 'PC-1COUNT => c=3 || PC-2SET => ids=1,3,5, || PC-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || PC-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || PC-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN PC Rows";
        Y: Record "REC FG1 IN PC Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}

codeunit 63196 "REC FG1 IN Test PD"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_PerDatabaseTrigger()
    var
        N: Record "REC FG1 IN PD Rows";
        N2: Record "REC FG1 IN PD Rows";
        B: Record "REC FG1 IN PD Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'PD-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_PD', O);
        Observer.Expect('TIN_Test_PD', 'PD-1COUNT => c=3 || PD-2SET => ids=1,3,5, || PD-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || PD-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || PD-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN PD Rows";
        Y: Record "REC FG1 IN PD Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}

codeunit 63198 "REC FG1 IN Test HC"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_HelperFromPerCompany()
    var
        N: Record "REC FG1 IN HC Rows";
        N2: Record "REC FG1 IN HC Rows";
        B: Record "REC FG1 IN HC Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'HC-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_HC', O);
        Observer.Expect('TIN_Test_HC', 'HC-1COUNT => c=3 || HC-2SET => ids=1,3,5, || HC-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || HC-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || HC-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN HC Rows";
        Y: Record "REC FG1 IN HC Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}

codeunit 63200 "REC FG1 IN Test HD"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_HelperFromPerDatabase()
    var
        N: Record "REC FG1 IN HD Rows";
        N2: Record "REC FG1 IN HD Rows";
        B: Record "REC FG1 IN HD Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'HD-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_HD', O);
        Observer.Expect('TIN_Test_HD', 'HD-1COUNT => c=3 || HD-2SET => ids=1,3,5, || HD-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || HD-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || HD-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN HD Rows";
        Y: Record "REC FG1 IN HD Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}

codeunit 63202 "REC FG1 IN Test SC"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_SubscriberPerCompany()
    var
        N: Record "REC FG1 IN SC Rows";
        N2: Record "REC FG1 IN SC Rows";
        B: Record "REC FG1 IN SC Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'SC-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_SC', O);
        Observer.Expect('TIN_Test_SC', 'SC-1COUNT => c=3 || SC-2SET => ids=1,3,5, || SC-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || SC-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || SC-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN SC Rows";
        Y: Record "REC FG1 IN SC Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}

codeunit 63205 "REC FG1 IN Test SD"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_SubscriberPerDatabase()
    var
        N: Record "REC FG1 IN SD Rows";
        N2: Record "REC FG1 IN SD Rows";
        B: Record "REC FG1 IN SD Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'SD-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_SD', O);
        Observer.Expect('TIN_Test_SD', 'SD-1COUNT => c=3 || SD-2SET => ids=1,3,5, || SD-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || SD-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || SD-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN SD Rows";
        Y: Record "REC FG1 IN SD Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}

codeunit 63207 "REC FG1 IN Test XD"
{
    Subtype = Test;

    [Test]
    procedure Group1_Install_SetPerCompanyReadPerDb()
    var
        N: Record "REC FG1 IN XD Rows";
        N2: Record "REC FG1 IN XD Rows";
        B: Record "REC FG1 IN XD Rows";
        Res: Record "REC FG1 IN Result";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Res.SetFilter(Code, 'XD-*');
        if Res.FindSet() then
            repeat
                O += Res.Code + ' => ' + Res.Value + ' || ';
            until Res.Next() = 0;
        O += 'TEST N: ' + V(N) + ' e=' + Format(N.IsEmpty()) + ' first=';
        if N.FindFirst() then
            O += Format(N.Id);
        N.FilterGroup(1);
        O += ' N1: c=' + Format(N.Count()) + ' ids=' + Ids(N);
        N.FilterGroup(0);
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        O += ' | second B: ' + V(B) + ' N: ' + V(N2);
        O += Clean();
        Observer.Observe('TIN_Test_XD', O);
        Observer.Expect('TIN_Test_XD', 'XD-1COUNT => c=3 || XD-2SET => ids=1,3,5, || XD-3FILTERS => c=3 ids=1,3,5, g0={} g1={Tag: 1} || XD-4SECOND => A: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} B: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} N: c=2 ids=1,5, g0={} g1={Tag: 1, Flag: No} || XD-5TAKEBACK => A: c=3 ids=1,2,5, g0={} g1={Flag: No} C: c=3 ids=1,2,5, g0={} g1={Flag: No} N: c=3 ids=1,2,5, g0={} g1={Flag: No} || TEST N: c=6 ids=1,2,3,4,5,6, g0={} g1={} e=No first=1 N1: c=6 ids=1,2,3,4,5,6, | second B: c=3 ids=3,4,6, g0={} g1={Flag: Yes} N: c=3 ids=3,4,6, g0={} g1={Flag: Yes} left={}');
        Observer.Verify();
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

    local procedure Clean(): Text
    var
        Z: Record "REC FG1 IN XD Rows";
        Y: Record "REC FG1 IN XD Rows";
    begin
        Z.FilterGroup(1);
        Z.SetRange(Id);
        Z.SetRange(Tag);
        Z.SetRange(Flag);
        Z.FilterGroup(0);
        Y.FilterGroup(1);
        exit(' left={' + Y.GetFilters() + '}');
    end;
}
