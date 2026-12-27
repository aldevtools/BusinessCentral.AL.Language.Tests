// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-single-instance-codeunits
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "ML T Kv" (80918); tests/al-language-login-g.
// Probe: al-runner issue 10624. Every value type a dependency app's login subscriber leaves in a SingleInstance codeunit, read by
//   the first test codeunit, by a trigger setup ask made in a test, and by a later test codeunit; then changed by a test and read
//   by the next codeunit. The three codeunits run in id order in one session: each reads what the one before left.
// BC versions: 27 - 29

codeunit 81440 "ML T Types Read"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_ValuesAfterLogin()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Observer.Verify();
    end;

    [Test]
    procedure T02_AskReadsTheSame()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "ML G Hold";
        Fresh: Record "ML G Fresh";
    begin
        Fresh."No." := 1;
        Fresh.Insert();
        Observer.Observe('ask equals test read', Format(Hold.AskedDump() = Hold.Dump()));
        Observer.Verify();
    end;

    [Test]
    procedure T03_StreamAndPosition()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.ReadStream(), '');
        Kv.Kv(Observer, '', Hold.StepTmp(), '');
        Observer.Verify();
    end;
}

codeunit 81441 "ML T Types Change"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_LaterCodeunitReads()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Observer.Verify();
    end;

    [Test]
    procedure T02_StreamAndPositionStayAdvanced()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.ReadStream(), '');
        Kv.Kv(Observer, '', Hold.StepTmp(), '');
        Observer.Verify();
    end;

    [Test]
    procedure T03_Change()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Hold: Codeunit "ML G Hold";
    begin
        Hold.Change();
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Observer.Verify();
    end;
}

codeunit 81442 "ML T Types Later"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_ReadsTheChangedValues()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Observer.Verify();
    end;
}
