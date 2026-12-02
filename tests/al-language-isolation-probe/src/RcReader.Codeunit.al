namespace ALLanguage.IsolationProbe;

// Reader: what a later test codeunit sees of every cell of RcCells.al (the cell codeunits have run and ended). Runs last (highest id).
codeunit 79399 "LT RC Reader"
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
        Actual := 'state=' + Help.State(Log.Name('RC1')) + ' | rows=' + Help.Rows('RC1');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC1: %1', Actual);
    end;

    [Test]
    procedure RC2_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC2')) + ' | rows=' + Help.Rows('RC2');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC2: %1', Actual);
    end;

    [Test]
    procedure RC3_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC3')) + ' | rows=' + Help.Rows('RC3');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC3: %1', Actual);
    end;

    [Test]
    procedure RC4_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC4')) + ' | rows=' + Help.Rows('RC4');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC4: %1', Actual);
    end;

    [Test]
    procedure RC5_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC5')) + ' | rows=' + Help.Rows('RC5');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC5: %1', Actual);
    end;

    [Test]
    procedure RC6_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC6')) + ' | rows=' + Help.Rows('RC6');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC6: %1', Actual);
    end;

    [Test]
    procedure RC7_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC7')) + ' | rows=' + Help.Rows('RC7');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC7: %1', Actual);
    end;

    [Test]
    procedure RC8_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC8')) + ' | rows=' + Help.Rows('RC8');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC8: %1', Actual);
    end;

    [Test]
    procedure RC9_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC9')) + ' | rows=' + Help.Rows('RC9');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC9: %1', Actual);
    end;

    [Test]
    procedure RC10_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC10')) + ' | rows=' + Help.Rows('RC10');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC10: %1', Actual);
    end;

    [Test]
    procedure RC11_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC11')) + ' | rows=' + Help.Rows('RC11');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC11: %1', Actual);
    end;

    [Test]
    procedure RC12_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC12')) + ' | rows=' + Help.Rows('RC12');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC12: %1', Actual);
    end;

    [Test]
    procedure RC13_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC13')) + ' | rows=' + Help.Rows('RC13');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC13: %1', Actual);
    end;

    [Test]
    procedure RC14_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC14')) + ' | rows=' + Help.Rows('RC14');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC14: %1', Actual);
    end;

    [Test]
    procedure RC15_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC15')) + ' | rows=' + Help.Rows('RC15');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC15: %1', Actual);
    end;

    [Test]
    procedure RC16_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC16')) + ' | rows=' + Help.Rows('RC16');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC16: %1', Actual);
    end;

    [Test]
    procedure RC17_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC17')) + ' | rows=' + Help.Rows('RC17');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC17: %1', Actual);
    end;

    [Test]
    procedure RC18_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC18')) + ' | rows=' + Help.Rows('RC18');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC18: %1', Actual);
    end;

    [Test]
    procedure RC19_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC19')) + ' | rows=' + Help.Rows('RC19');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC19: %1', Actual);
    end;

    [Test]
    procedure RC20_Later()
    var
        Actual: Text;
    begin
        Actual := 'state=' + Help.State(Log.Name('RC20')) + ' | rows=' + Help.Rows('RC20');
        if Actual <> 'state=missing | rows=none' then
            Error('L-RC20: %1', Actual);
    end;

}
