// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-single-instance-codeunits
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the "ML F" holders (tests/al-language-login-a/LoginFill.al).
// Probe: al-runner issue 10624. What a test sees of a dependency app's SingleInstance holders that its login subscriber writes
//   and its trigger setup ask subscribers read, fill or overwrite. The three codeunits run in id order in one session.
// BC versions: 27 - 29

codeunit 81795 "ML T Fill Read"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_HoldersTheAsksOnlyReadKeepTheLogin()
    var
        Observer: Codeunit "Probe Observer";
        Held: Codeunit "ML F Held";
        Own: Codeunit "ML F Self";
    begin
        Observer.Observe('held', Held.Dump());
        Observer.Observe('self', Own.Dump());
        Observer.Expect('held', 'count=1 dict=1/login temp=2/two');
        Observer.Expect('self', 'count=1 dict=1/login temp=1/one');
        Observer.Verify();
    end;

    [Test]
    procedure T02_AskInTestReadsTheLogin()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "ML F Log";
        Fresh: Record "ML F Fresh";
    begin
        Fresh."No." := 1;
        Fresh.Insert();
        Observer.Observe('ask of another codeunit', Log.Get('other'));
        Observer.Observe('ask of the holder itself', Log.Get('self'));
        Observer.Expect('ask of another codeunit', 'count=1 dict=1/login temp=2/two');
        Observer.Expect('ask of the holder itself', 'count=1 dict=1/login temp=1/one');
        Observer.Verify();
    end;

    [Test]
    procedure T03_HoldersAnAskFillsKeepTheAsk()
    var
        Observer: Codeunit "Probe Observer";
        Lazy: Codeunit "ML F Lazy";
        LazySelf: Codeunit "ML F Lazy Self";
    begin
        Observer.Observe('filled by another codeunit', Lazy.Dump());
        Observer.Observe('filled by its own subscriber', LazySelf.Dump());
        Observer.Expect('filled by another codeunit', 'dict=1/ask temp=1/ask');
        Observer.Expect('filled by its own subscriber', 'dict=1/ask temp=1/ask');
        Observer.Verify();
    end;

    [Test]
    procedure T04_FourTypeHoldersAnAskFillsKeepTheAsk()
    var
        Observer: Codeunit "Probe Observer";
        LazyFour: Codeunit "ML F Lazy Four";
        LazyFourSelf: Codeunit "ML F Lazy Four Self";
        Overwritten: Codeunit "ML F Overwritten Four";
        Fresh: Record "ML F Fresh";
    begin
        Observer.Observe('filled by another codeunit', LazyFour.Dump());
        Observer.Observe('filled by its own subscriber', LazyFourSelf.Dump());
        Fresh."No." := 2;
        Fresh.Insert();
        Observer.Observe('overwritten by an ask', Overwritten.Dump());
        Observer.Expect('filled by another codeunit', 'loaded=Yes n=2 from=ask list=1/ask');
        Observer.Expect('filled by its own subscriber', 'loaded=Yes n=2 from=ask list=1/ask');
        Observer.Expect('overwritten by an ask', 'written=Yes n=2 from=ask list=2/ask');
        Observer.Verify();
    end;
}

codeunit 81796 "ML T Fill Change"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_LaterCodeunitReadsTheSame()
    var
        Observer: Codeunit "Probe Observer";
        Held: Codeunit "ML F Held";
        Own: Codeunit "ML F Self";
        LazyFour: Codeunit "ML F Lazy Four";
        LazyFourSelf: Codeunit "ML F Lazy Four Self";
        Overwritten: Codeunit "ML F Overwritten Four";
    begin
        Observer.Observe('held', Held.Dump());
        Observer.Observe('self', Own.Dump());
        Observer.Observe('filled by another codeunit', LazyFour.Dump());
        Observer.Observe('filled by its own subscriber', LazyFourSelf.Dump());
        Observer.Observe('overwritten by an ask', Overwritten.Dump());
        Observer.Expect('held', 'count=1 dict=1/login temp=2/two');
        Observer.Expect('self', 'count=1 dict=1/login temp=1/one');
        Observer.Expect('filled by another codeunit', 'loaded=Yes n=2 from=ask list=1/ask');
        Observer.Expect('filled by its own subscriber', 'loaded=Yes n=2 from=ask list=1/ask');
        Observer.Expect('overwritten by an ask', 'written=Yes n=2 from=ask list=2/ask');
        Observer.Verify();
    end;

    [Test]
    procedure T02_ChangeHeld()
    var
        Observer: Codeunit "Probe Observer";
        Held: Codeunit "ML F Held";
    begin
        Held.Change();
        Observer.Observe('held', Held.Dump());
        Observer.Expect('held', 'count=2 dict=1/test temp=3/three');
        Observer.Verify();
    end;
}

codeunit 81797 "ML T Fill Later"
{
    Subtype = Test;
    RequiredTestIsolation = Function;
    TestPermissions = NonRestrictive;

    [Test]
    procedure T01_ReadsTheChangedHolder()
    var
        Observer: Codeunit "Probe Observer";
        Held: Codeunit "ML F Held";
    begin
        Observer.Observe('held', Held.Dump());
        Observer.Expect('held', 'count=2 dict=1/test temp=3/three');
        Observer.Verify();
    end;
}
