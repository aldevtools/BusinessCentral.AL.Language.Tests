// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT SIE tables and codeunits of this folder.
// Probe: al-runner pull request 12131. What does StartSession do when a subscriber of the new session's company open raises?
//   Each answer names: how the call ended, the starter's last error (preset to "earlier error"), the SessionId variable,
//   the steps that ran in order (INIT1 = OnAfterInitialization of subscriber 1, AFTER = behind the raising statement) and
//   the rows left (W = written by the raising subscriber).
// BC result (measured on BC 28.5 and 29.0, the same on both):
//   1. OnAfterInitialization and OnCompanyOpen: the open fails. The function form answers false, nothing later runs, every
//      uncommitted write of the new session is rolled back and the last error of the starter is unchanged. The statement form
//      raises "While opening company ...".
//   2. OnAfterLogin and OnCompanyOpenCompleted: the error is swallowed. Only that subscriber's uncommitted writes are rolled
//      back; the other subscribers, the later steps and OnRun run.
//   3. The SessionId variable names the new session also when its open failed. Every session gets a new, larger id.
//   4. asserterror in a subscriber rolls back every uncommitted write of the new session so far.
// The subscribers do nothing unless a test of this codeunit armed them.
// BC 28 and later only: StartSession needs TestIsolation = Disabled, which BC 27 has no runner for.
#if BC28PLUS
codeunit 96157 "LT SIE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Drive: Codeunit "LT SIE Drive";

    [Test]
    procedure OnAfterInitialization_Error_Function()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_Error_AssertError()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'ASERR', -5, false, 1, false));
        Observer.Expect('cell', 'call=raised ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_Error_FunctionInTry()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'TRYFN', -5, false, 1, false));
        Observer.Expect('cell', 'call=try Yes, answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_Error_StatementInTry()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'TRYSTMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=try No ~ err=DB:Ok|While opening company ''<company>'', the following error occurred: ''plain subscriber error''\\ ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_ErrorAfterInsert_Function()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'INS', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_ErrorAfterCommit_Function()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'COM', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=W');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_DivisionByZero_Function()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'DIV', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_CaughtByTryFunction_Function()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'TRY', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 AFTER OPEN1 LOGIN1 DONE1 RUN ~ rows=W OPEN1 LOGIN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_CaughtByAssertError_Function()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ASE', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 AFTER OPEN1 LOGIN1 DONE1 RUN ~ rows=OPEN1 LOGIN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_NoError_Statement()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'OK', 'STMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=returned ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 AFTER OPEN1 LOGIN1 DONE1 RUN ~ rows=W OPEN1 LOGIN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_Error_Function_IdWasZero()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'FN', 0, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_TwoSubscribers_Sub1Raises()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'FN', -5, false, 1, true));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterInitialization_TwoSubscribers_Sub2Raises()
    begin
        Observer.Observe('cell', Drive.Cell('INIT', 'ERR', 'FN', -5, false, 2, true));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_Error_Function()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_Error_AssertError()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'ASERR', -5, false, 1, false));
        Observer.Expect('cell', 'call=raised ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_Error_FunctionInTry()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'TRYFN', -5, false, 1, false));
        Observer.Expect('cell', 'call=try Yes, answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_Error_StatementInTry()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'TRYSTMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=try No ~ err=DB:Ok|While opening company ''<company>'', the following error occurred: ''plain subscriber error''\\ ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_ErrorAfterInsert_Function()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'INS', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_ErrorAfterCommit_Function()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'COM', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=INIT1 W');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_DivisionByZero_Function()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'DIV', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_CaughtByTryFunction_Function()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'TRY', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 AFTER LOGIN1 DONE1 RUN ~ rows=INIT1 W LOGIN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_CaughtByAssertError_Function()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ASE', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 AFTER LOGIN1 DONE1 RUN ~ rows=LOGIN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_NoError_Statement()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'OK', 'STMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=returned ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 AFTER LOGIN1 DONE1 RUN ~ rows=INIT1 W LOGIN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_Error_Function_IdWasZero()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'FN', 0, false, 1, false));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_TwoSubscribers_Sub1Raises()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'FN', -5, false, 1, true));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 OPEN1 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpen_TwoSubscribers_Sub2Raises()
    begin
        Observer.Observe('cell', Drive.Cell('OPEN', 'ERR', 'FN', -5, false, 2, true));
        Observer.Expect('cell', 'call=answered No ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 OPEN1 OPEN2 ~ rows=');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_Error_Function()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_Error_Statement()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'STMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=returned ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_Error_FunctionInTry()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'TRYFN', -5, false, 1, false));
        Observer.Expect('cell', 'call=try Yes, answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_Error_StatementInTry()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'TRYSTMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=try Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_ErrorAfterInsert_Function()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'INS', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_ErrorAfterCommit_Function()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'COM', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 W DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_DivisionByZero_Function()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'DIV', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_CaughtByTryFunction_Function()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'TRY', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 AFTER DONE1 RUN ~ rows=INIT1 OPEN1 W DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_CaughtByAssertError_Function()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ASE', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 AFTER DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_NoError_Statement()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'OK', 'STMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=returned ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 AFTER DONE1 RUN ~ rows=INIT1 OPEN1 W DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_Error_Function_IdWasZero()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'FN', 0, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_TwoSubscribers_Sub1Raises()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'FN', -5, false, 1, true));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 LOGIN2 DONE1 DONE2 RUN ~ rows=INIT1 INIT2 OPEN1 OPEN2 LOGIN2 DONE1 DONE2 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnAfterLogin_TwoSubscribers_Sub2Raises()
    begin
        Observer.Observe('cell', Drive.Cell('LOGIN', 'ERR', 'FN', -5, false, 2, true));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 LOGIN2 DONE1 DONE2 RUN ~ rows=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 DONE1 DONE2 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_Error_Function()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_Error_Statement()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'STMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=returned ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_Error_FunctionInTry()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'TRYFN', -5, false, 1, false));
        Observer.Expect('cell', 'call=try Yes, answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_Error_StatementInTry()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'TRYSTMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=try Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_ErrorAfterInsert_Function()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'INS', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_ErrorAfterCommit_Function()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'COM', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 W RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_DivisionByZero_Function()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'DIV', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_CaughtByTryFunction_Function()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'TRY', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 AFTER RUN ~ rows=INIT1 OPEN1 LOGIN1 W RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_CaughtByAssertError_Function()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ASE', 'FN', -5, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 AFTER RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_NoError_Statement()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'OK', 'STMT', -5, false, 1, false));
        Observer.Expect('cell', 'call=returned ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 AFTER RUN ~ rows=INIT1 OPEN1 LOGIN1 W RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_Error_Function_IdWasZero()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'FN', 0, false, 1, false));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 OPEN1 LOGIN1 DONE1 RUN ~ rows=INIT1 OPEN1 LOGIN1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_TwoSubscribers_Sub1Raises()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'FN', -5, false, 1, true));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 LOGIN2 DONE1 DONE2 RUN ~ rows=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 LOGIN2 DONE2 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure OnCompanyOpenCompleted_TwoSubscribers_Sub2Raises()
    begin
        Observer.Observe('cell', Drive.Cell('DONE', 'ERR', 'FN', -5, false, 2, true));
        Observer.Expect('cell', 'call=answered Yes ~ err=Dialog|earlier error ~ var=new positive, the started session Yes ~ steps=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 LOGIN2 DONE1 DONE2 RUN ~ rows=INIT1 INIT2 OPEN1 OPEN2 LOGIN1 LOGIN2 DONE1 RUN');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_TwoRoots_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('RUN', 1, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 oL=2 sL=2');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_NestedFromOnRun_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('RUN', 2, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 oL=3 sL=3 sL=4');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_ThreeLevelsFromOnRun_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('RUN', 3, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 out3=3 s3=3 oL=4 sL=4 sL=5 sL=6');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_NestedFromOnAfterInitialization_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('INIT', 2, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 oL=3 sL=3 sL=4');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_NestedFromOnCompanyOpen_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('OPEN', 2, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 oL=3 sL=3 sL=4');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_NestedFromOnAfterLogin_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('LOGIN', 2, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 oL=3 sL=3 sL=4');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_NestedFromOnCompanyOpenCompleted_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('DONE', 2, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 oL=3 sL=3 sL=4');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_ThreeLevelsFromOnCompanyOpen_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('OPEN', 3, false));
        Observer.Expect('cell', 'first Yes, last Yes ~ ranks T=0 o1=1 s1=1 out2=2 s2=2 out3=3 s3=3 oL=4 sL=4 sL=5 sL=6');
        Observer.Verify();
    end;

    [Test]
    procedure SessionIds_AfterAFailedStart_AllDifferentAndGrowing()
    begin
        Observer.Observe('cell', Drive.IdsCell('RUN', 1, true));
        Observer.Expect('cell', 'first No, last Yes ~ ranks T=0 o1=1 s1=1 oL=2 sL=2');
        Observer.Verify();
    end;
}
#endif
