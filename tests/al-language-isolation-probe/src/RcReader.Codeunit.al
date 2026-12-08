namespace ALLanguage.IsolationProbe;

// A test fails with 'RCn did not run' when the cell never remembered its sequence name (its C test did not run in this session), so a missing sequence is never read as 'undone' for a cell that did not run.
// Reader: what a later test codeunit sees of every cell of RcFixture.al (Rc01-Rc20) (the cell codeunits have run and ended). Runs last (highest id).
codeunit 79499 "LT RC Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "LT RC Help";
        Log: Codeunit "LT RC Log";

    [Test]
    procedure RC1_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC1') then
            Error('RC1 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC1')) + ' | rows=' + Help.Rows('RC1');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC1: %1', Actual);
    end;

    [Test]
    procedure RC2_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC2') then
            Error('RC2 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC2')) + ' | rows=' + Help.Rows('RC2');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC2: %1', Actual);
    end;

    [Test]
    procedure RC3_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC3') then
            Error('RC3 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC3')) + ' | rows=' + Help.Rows('RC3');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC3: %1', Actual);
    end;

    [Test]
    procedure RC4_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC4') then
            Error('RC4 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC4')) + ' | rows=' + Help.Rows('RC4');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC4: %1', Actual);
    end;

    [Test]
    procedure RC5_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC5') then
            Error('RC5 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC5')) + ' | rows=' + Help.Rows('RC5');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC5: %1', Actual);
    end;

    [Test]
    procedure RC6_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC6') then
            Error('RC6 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC6')) + ' | rows=' + Help.Rows('RC6');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC6: %1', Actual);
    end;

    [Test]
    procedure RC7_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC7') then
            Error('RC7 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC7')) + ' | rows=' + Help.Rows('RC7');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC7: %1', Actual);
    end;

    [Test]
    procedure RC8_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC8') then
            Error('RC8 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC8')) + ' | rows=' + Help.Rows('RC8');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC8: %1', Actual);
    end;

    [Test]
    procedure RC9_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC9') then
            Error('RC9 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC9')) + ' | rows=' + Help.Rows('RC9');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC9: %1', Actual);
    end;

    [Test]
    procedure RC10_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC10') then
            Error('RC10 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC10')) + ' | rows=' + Help.Rows('RC10');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC10: %1', Actual);
    end;

    [Test]
    procedure RC11_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC11') then
            Error('RC11 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC11')) + ' | rows=' + Help.Rows('RC11');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC11: %1', Actual);
    end;

    [Test]
    procedure RC12_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC12') then
            Error('RC12 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC12')) + ' | rows=' + Help.Rows('RC12');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC12: %1', Actual);
    end;

    [Test]
    procedure RC13_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC13') then
            Error('RC13 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC13')) + ' | rows=' + Help.Rows('RC13');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC13: %1', Actual);
    end;

    [Test]
    procedure RC14_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC14') then
            Error('RC14 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC14')) + ' | rows=' + Help.Rows('RC14');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC14: %1', Actual);
    end;

    [Test]
    procedure RC15_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC15') then
            Error('RC15 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC15')) + ' | rows=' + Help.Rows('RC15');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC15: %1', Actual);
    end;

    [Test]
    procedure RC16_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC16') then
            Error('RC16 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC16')) + ' | rows=' + Help.Rows('RC16');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC16: %1', Actual);
    end;

    [Test]
    procedure RC17_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC17') then
            Error('RC17 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC17')) + ' | rows=' + Help.Rows('RC17');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC17: %1', Actual);
    end;

    [Test]
    procedure RC18_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC18') then
            Error('RC18 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC18')) + ' | rows=' + Help.Rows('RC18');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC18: %1', Actual);
    end;

    [Test]
    procedure RC19_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC19') then
            Error('RC19 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC19')) + ' | rows=' + Help.Rows('RC19');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC19: %1', Actual);
    end;

    [Test]
    procedure RC20_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC20') then
            Error('RC20 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC20')) + ' | rows=' + Help.Rows('RC20');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC20: %1', Actual);
    end;

}
