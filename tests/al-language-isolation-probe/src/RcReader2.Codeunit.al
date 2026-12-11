namespace ALLanguage.IsolationProbe;

// A test fails with 'RCn did not run' when the cell never remembered its sequence name (its C test did not run in this session), so a missing sequence is never read as 'undone' for a cell that did not run.
// Reader: what a later test codeunit sees of every cell of Rc21Fixture.al (Rc21-Rc31) (the cell codeunits have run and ended). Runs last (highest id).
codeunit 79442 "LT RC Reader2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "LT RC Help";
        Log: Codeunit "LT RC Log";

    [Test]
    procedure RC21_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC21') then
            Error('RC21 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC21')) + ' | rows=' + Help.Rows('RC21');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC21: %1', Actual);
    end;

    [Test]
    procedure RC22_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC22') then
            Error('RC22 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC22')) + ' | rows=' + Help.Rows('RC22');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC22: %1', Actual);
    end;

    [Test]
    procedure RC23_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC23') then
            Error('RC23 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC23')) + ' | rows=' + Help.Rows('RC23');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC23: %1', Actual);
    end;

    [Test]
    procedure RC24_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC24') then
            Error('RC24 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC24')) + ' | rows=' + Help.Rows('RC24');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC24: %1', Actual);
    end;

    [Test]
    procedure RC25_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC25') then
            Error('RC25 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC25')) + ' | rows=' + Help.Rows('RC25');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC25: %1', Actual);
    end;

    [Test]
    procedure RC26_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC26') then
            Error('RC26 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC26')) + ' | rows=' + Help.Rows('RC26');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC26: %1', Actual);
    end;

    [Test]
    procedure RC27_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC27') then
            Error('RC27 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC27')) + ' | rows=' + Help.Rows('RC27');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC27: %1', Actual);
    end;

    [Test]
    procedure RC28_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC28') then
            Error('RC28 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC28')) + ' | rows=' + Help.Rows('RC28');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC28: %1', Actual);
    end;

    [Test]
    procedure RC29_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC29') then
            Error('RC29 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC29')) + ' | rows=' + Help.Rows('RC29');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC29: %1', Actual);
    end;

    [Test]
    procedure RC30_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC30') then
            Error('RC30 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC30')) + ' | rows=' + Help.Rows('RC30');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC30: %1', Actual);
    end;

    [Test]
    procedure RC31_Later()
    var
        Actual: Text;
    begin
        if not Log.Has('RC31') then
            Error('RC31 did not run');
        Actual := 'state=' + Help.State(Log.Name('RC31')) + ' | rows=' + Help.Rows('RC31');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC31: %1', Actual);
    end;
}
