// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-single-instance-codeunits
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "ML T Kv" (80918); "ML G Hold" (81437, tests/al-language-login-a/LoginTypes.al).
// Probe: al-runner issue 10624. Value types a dependency app's login subscriber leaves in a SingleInstance codeunit, read by the
//   first test codeunit, by a trigger setup ask made in a test, and by a later test codeunit; then changed by a test and read
//   by the next codeunit. The three codeunits run in id order in one session: each reads what the one before left.
//   Types that "ML A Hold" carries are asserted by LoginSession.al and are not repeated here.
// BC versions: 27 - 29

codeunit 81443 "ML T Types Expect"
{
    procedure Start(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('filled', 'Yes');
        Observer.Expect('sameSession', 'Yes');
        Observer.Expect('dateformula', '1M+2D');
        Observer.Expect('char', '90');
        Observer.Expect('byte', '200');
        Observer.Expect('arrText', 'a1,,a3');
        Observer.Expect('arrInt', '11,0,33');
        Observer.Expect('listCode', 'C1,');
        Observer.Expect('listGuid', '{00000000-0000-0000-0000-000000000007},');
        Observer.Expect('dictList', '1:s1,');
        Observer.Expect('textbuilder', 'tb');
        Observer.Expect('bigtext', 'big');
        Observer.Expect('jsonarray', '[5]');
        Observer.Expect('jsontoken', '5');
        Observer.Expect('jsontokenIntoObject', '{}');
        Observer.Expect('xml', 'r/0');
        Observer.Expect('http', 'https://example.com/');
        Observer.Expect('recordid', '2000000038/Yes');
        Observer.Expect('recordref', '2000000038/ML G Row/filtered:Yes');
        Observer.Expect('recordrefShutNo', '0');
        Observer.Expect('fieldref', '4/ML G Row');
    end;

    // The position of the temporary record is the only value of the login state that a test's Next() moves.
    procedure StartRest(var Observer: Codeunit "Probe Observer"; TempRec: Text)
    begin
        Observer.Expect('temprec', TempRec);
        Observer.Expect('blob', 'blobtext');
        Observer.Expect('cuvarSingle', '1');
        Observer.Expect('faceSingle', '1');
        Observer.Expect('faceNormal', '1');
        Observer.Expect('variantText', 'vtext');
        Observer.Expect('variantRec', 'rec/2/t2');
        Observer.Expect('secretEmpty', 'No');
    end;

    procedure Changed(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('filled', 'Yes');
        Observer.Expect('sameSession', 'Yes');
        Observer.Expect('dateformula', '1Y');
        Observer.Expect('char', '81');
        Observer.Expect('byte', '201');
        Observer.Expect('arrText', 'a1,a2,a3');
        Observer.Expect('arrInt', '11,22,33');
        Observer.Expect('listCode', 'C1,C2,');
        Observer.Expect('listGuid', '{00000000-0000-0000-0000-000000000007},{00000000-0000-0000-0000-000000000008},');
        Observer.Expect('dictList', '1:s1,s2,');
        Observer.Expect('textbuilder', 'tb+');
        Observer.Expect('bigtext', 'big+');
        Observer.Expect('jsonarray', '[5,6]');
        Observer.Expect('jsontoken', '5');
        Observer.Expect('jsontokenIntoObject', '{"in":1}');
        Observer.Expect('xml', 'r/1');
        Observer.Expect('http', 'https://example.org/');
        Observer.Expect('recordid', '2000000038/Yes');
        Observer.Expect('recordref', '2000000038/rrchanged/filtered:Yes');
        Observer.Expect('recordrefShutNo', '0');
        Observer.Expect('fieldref', '4/rrchanged');
        Observer.Expect('temprec', '4/cur:3/t3/filter:1..4');
        Observer.Expect('blob', 'blob2');
        Observer.Expect('cuvarSingle', '2');
        Observer.Expect('faceSingle', '2');
        Observer.Expect('faceNormal', '2');
        Observer.Expect('variantText', 'vtext2');
        Observer.Expect('variantRec', 'rec/2/t2');
        Observer.Expect('secretEmpty', 'Yes');
    end;
}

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
        Expect: Codeunit "ML T Types Expect";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Expect.Start(Observer);
        Expect.StartRest(Observer, '3/cur:2/t2/filter:1..3');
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
        Observer.Expect('ask equals test read', 'Yes');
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
        Observer.Expect('ins.eosBefore', 'No');
        Observer.Expect('ins.read', 'blobtext');
        Observer.Expect('ins.eosAfter', 'Yes');
        Observer.Expect('tmp.next', '1/3');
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
        Expect: Codeunit "ML T Types Expect";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Expect.Start(Observer);
        Expect.StartRest(Observer, '3/cur:3/t3/filter:1..3');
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
        Observer.Expect('ins.eosBefore', 'Yes');
        Observer.Expect('ins.read', '');
        Observer.Expect('ins.eosAfter', 'Yes');
        Observer.Expect('tmp.next', '0/3');
        Observer.Verify();
    end;

    [Test]
    procedure T03_Change()
    var
        Observer: Codeunit "Probe Observer";
        Kv: Codeunit "ML T Kv";
        Expect: Codeunit "ML T Types Expect";
        Hold: Codeunit "ML G Hold";
    begin
        Hold.Change();
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Expect.Changed(Observer);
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
        Expect: Codeunit "ML T Types Expect";
        Hold: Codeunit "ML G Hold";
    begin
        Kv.Kv(Observer, '', Hold.Dump(), '');
        Expect.Changed(Observer);
        Observer.Verify();
    end;
}
