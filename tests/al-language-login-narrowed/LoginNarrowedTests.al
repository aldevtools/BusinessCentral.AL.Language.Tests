// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the objects of LoginNarrowedObjects.al.
// Probe: al-runner PR 10124 (issue 9977). The shapes that PR left to the main path, measured:
//   - Held login state: the login fills "LN Hold"; a Disabled codeunit, a Codeunit-isolation codeunit and a Function-isolation
//     codeunit each change it, and a later Disabled codeunit reads it. SingleInstance values (also JSON trees changed through a
//     returned JsonObject/JsonArray and through JsonToken.AsArray, and the temporary Record) keep every change for every later
//     test and codeunit; test isolation does not roll them back. The IsolatedStorage key set by a test keeps its value for the
//     later tests of the same codeunit and reads back the login's value in the next codeunit: the CI route runs every codeunit
//     through "Test Runner - Isol. Codeunit" (130450, page 130455), whatever its RequiredTestIsolation, so the write is rolled
//     back at the end of the codeunit (also in the Disabled and Function codeunits here). A test that fails rolls its own write
//     back at once (the observe run, where every test fails, read the login's value in every next test).
//   - Failing setup ask (GetDatabaseTableTriggerSetup raises, code Dialog): a RecordRef Insert, Insert(true) and an Insert whose
//     return value is used raise the subscriber's error the same as a statement Insert. Modify, Delete and Rename as the first
//     write ask and raise the same error. After a failed ask the table is not asked again in the session: a later Insert
//     (same procedure, a helper procedure, the next test method, a later test codeunit) raises nothing; a later Modify, Delete
//     or Rename of a missing row raises only the normal record-not-found error. A TryFunction (returns false) and
//     Codeunit.Run (returns false) trap the ask error the same way.
//   - Insert inside an ask (raised by a test method's write, or by the login's write): the inner table is not asked during
//     the nested Insert (statement, RecordRef, return value used, Insert(true): its OnInsert runs); its first write outside
//     an ask asks it once.
//   - Event subscribers: a setup subscriber that turned OnDatabaseInsert on before another one raised leaves no event on (no
//     OnDatabaseInsert for later Inserts). A GetGlobalTableTriggerMask subscriber that raises: the Insert raises its error,
//     the setup is not asked, later Inserts raise nothing and the mask is not asked again. An OnDatabaseInsert subscriber
//     that raises raises at every Insert. A mask of 15 gives no OnGlobalInsert in this job, with a failed setup ask (Ev G) and with
//     a working one (Ev G2, the control). An Insert inside an ask into
//     a table whose setup turns OnDatabaseInsert on: no ask and no event then; its later Insert asks and raises the event.
// Measured on BC 27.5, 28.5 and 29.0 (standalone app, local observe), 2026-12-03; the IsolatedStorage values of H2_ReadAfter and
// H3_ReadAfter measured with passing tests on the CI route (corpus PR CI, three legs, and a local standalone leg).
// BC versions: 27 - 29

codeunit 80466 "LN H0 Read"
{
    Subtype = Test;
    RequiredTestIsolation = Function;

    [Test]
    procedure H0_LoginValues()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '1');
        Observer.Expect('txt', 'login');
        Observer.Expect('json', '{"a":1,"arr":["x"]}');
        Observer.Expect('array', '["p"]');
        Observer.Expect('list', 'login;');
        Observer.Expect('dict', 'login=1;');
        Observer.Expect('temp rows', '1:login;');
        Observer.Expect('isolated', 'login');
        Observer.Verify();
    end;
}

codeunit 80467 "LN H1 Change Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure H1_ReadThenChange()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
        J: JsonObject;
        A: JsonArray;
    begin
        Hold.Observe(Observer);
        Hold.Change('w1', 2);
        J := Hold.JsonRef();
        J.Add('refw1', true);
        A := Hold.ArrRef();
        A.Add('refw1');
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '1');
        Observer.Expect('txt', 'login');
        Observer.Expect('json', '{"a":1,"arr":["x"]}');
        Observer.Expect('array', '["p"]');
        Observer.Expect('list', 'login;');
        Observer.Expect('dict', 'login=1;');
        Observer.Expect('temp rows', '1:login;');
        Observer.Expect('isolated', 'login');
        Observer.Expect('fills', '1');
        Observer.Expect('int', '2');
        Observer.Expect('txt', 'w1');
        Observer.Expect('json', '{"a":1,"arr":["x","w1"],"w1":2,"refw1":true}');
        Observer.Expect('array', '["p","w1","refw1"]');
        Observer.Expect('list', 'login;w1;');
        Observer.Expect('dict', 'login=1;w1=2;');
        Observer.Expect('temp rows', '1:login;2:w1;');
        Observer.Expect('isolated', 'w1');
        Observer.Verify();
    end;
}

codeunit 80468 "LN H2 Change Codeunit"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;

    [Test]
    procedure H2_Read()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '2');
        Observer.Expect('txt', 'w1');
        Observer.Expect('json', '{"a":1,"arr":["x","w1"],"w1":2,"refw1":true}');
        Observer.Expect('array', '["p","w1","refw1"]');
        Observer.Expect('list', 'login;w1;');
        Observer.Expect('dict', 'login=1;w1=2;');
        Observer.Expect('temp rows', '1:login;2:w1;');
        Observer.Expect('isolated', 'login'); // CI route (130450): the previous codeunit's write was rolled back at its end.
        Observer.Verify();
    end;

    [Test]
    procedure H2_Change()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Change('w2', 3);
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '3');
        Observer.Expect('txt', 'w2');
        Observer.Expect('json', '{"a":1,"arr":["x","w1","w2"],"w1":2,"refw1":true,"w2":3}');
        Observer.Expect('array', '["p","w1","refw1","w2"]');
        Observer.Expect('list', 'login;w1;w2;');
        Observer.Expect('dict', 'login=1;w1=2;w2=3;');
        Observer.Expect('temp rows', '1:login;2:w1;3:w2;');
        Observer.Expect('isolated', 'w2');
        Observer.Verify();
    end;

    [Test]
    procedure H2_ReadAfter()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '3');
        Observer.Expect('txt', 'w2');
        Observer.Expect('json', '{"a":1,"arr":["x","w1","w2"],"w1":2,"refw1":true,"w2":3}');
        Observer.Expect('array', '["p","w1","refw1","w2"]');
        Observer.Expect('list', 'login;w1;w2;');
        Observer.Expect('dict', 'login=1;w1=2;w2=3;');
        Observer.Expect('temp rows', '1:login;2:w1;3:w2;');
        Observer.Expect('isolated', 'w2'); // CI route (130450): kept until the codeunit ends.
        Observer.Verify();
    end;
}

codeunit 80469 "LN H3 Change Function"
{
    Subtype = Test;
    RequiredTestIsolation = Function;

    [Test]
    procedure H3_Read()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '3');
        Observer.Expect('txt', 'w2');
        Observer.Expect('json', '{"a":1,"arr":["x","w1","w2"],"w1":2,"refw1":true,"w2":3}');
        Observer.Expect('array', '["p","w1","refw1","w2"]');
        Observer.Expect('list', 'login;w1;w2;');
        Observer.Expect('dict', 'login=1;w1=2;w2=3;');
        Observer.Expect('temp rows', '1:login;2:w1;3:w2;');
        Observer.Expect('isolated', 'login'); // CI route (130450): the previous codeunit's write was rolled back at its end.
        Observer.Verify();
    end;

    [Test]
    procedure H3_Change()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Change('w3', 4);
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '4');
        Observer.Expect('txt', 'w3');
        Observer.Expect('json', '{"a":1,"arr":["x","w1","w2","w3"],"w1":2,"refw1":true,"w2":3,"w3":4}');
        Observer.Expect('array', '["p","w1","refw1","w2","w3"]');
        Observer.Expect('list', 'login;w1;w2;w3;');
        Observer.Expect('dict', 'login=1;w1=2;w2=3;w3=4;');
        Observer.Expect('temp rows', '1:login;2:w1;3:w2;4:w3;');
        Observer.Expect('isolated', 'w3');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ReadAfter()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '4');
        Observer.Expect('txt', 'w3');
        Observer.Expect('json', '{"a":1,"arr":["x","w1","w2","w3"],"w1":2,"refw1":true,"w2":3,"w3":4}');
        Observer.Expect('array', '["p","w1","refw1","w2","w3"]');
        Observer.Expect('list', 'login;w1;w2;w3;');
        Observer.Expect('dict', 'login=1;w1=2;w2=3;w3=4;');
        Observer.Expect('temp rows', '1:login;2:w1;3:w2;4:w3;');
        Observer.Expect('isolated', 'w3'); // CI route (130450): kept until the codeunit ends, also under Function.
        Observer.Verify();
    end;
}

codeunit 80470 "LN Ask Cells"
{
    Subtype = Test;
    RequiredTestIsolation = Function;

    [Test]
    procedure A_R_RecordRefInsertAfterFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        RR: RecordRef;
    begin
        RR.Open(Database::"LN Boom R");
        RR.Init();
        asserterror RR.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after first', Log.Get('ask Boom R'));
        RR.Init();
        asserterror begin
            RR.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('second insert');
        Observer.Observe('asks after second', Log.Get('ask Boom R'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom R');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after first', '1');
        Observer.Expect('second insert|text', 'LN no error');
        Observer.Expect('second insert|code', 'Dialog');
        Observer.Expect('asks after second', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_T_InsertTrueAfterFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom T";
    begin
        Boom.Init();
        asserterror Boom.Insert(true);
        Observer.ObserveError('first insert');
        Observer.Observe('asks after first', Log.Get('ask Boom T'));
        Boom.Init();
        asserterror begin
            Boom.Insert(true);
            Error('LN no error');
        end;
        Observer.ObserveError('second insert');
        Observer.Observe('asks after second', Log.Get('ask Boom T'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom T');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after first', '1');
        Observer.Expect('second insert|text', 'LN no error');
        Observer.Expect('second insert|code', 'Dialog');
        Observer.Expect('asks after second', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_V_ReturnValueInsertFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom V";
        Ok: Boolean;
    begin
        Boom.Init();
        asserterror begin
            Ok := Boom.Insert();
            Error('LN returned %1', Ok);
        end;
        Observer.ObserveError('first insert');
        Observer.Observe('asks after first', Log.Get('ask Boom V'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('second statement insert');
        Observer.Observe('asks after second', Log.Get('ask Boom V'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom V');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after first', '1');
        Observer.Expect('second statement insert|text', 'LN no error');
        Observer.Expect('second statement insert|code', 'Dialog');
        Observer.Expect('asks after second', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_M_ModifyAfterFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom M";
    begin
        Boom.Init();
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after insert', Log.Get('ask Boom M'));
        Boom.Init();
        Boom."No." := 1;
        asserterror begin
            Boom.Modify();
            Error('LN no error');
        end;
        Observer.ObserveError('modify');
        Observer.Observe('asks after modify', Log.Get('ask Boom M'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom M');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after insert', '1');
        Observer.Expect('modify|text', 'The LN Boom M does not exist. Identification fields and values: No.=''1''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('asks after modify', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_M2_ModifyAsFirstWrite()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom M2";
    begin
        Boom.Init();
        Boom."No." := 1;
        asserterror begin
            Boom.Modify();
            Error('LN no error');
        end;
        Observer.ObserveError('modify');
        Observer.Observe('asks after modify', Log.Get('ask Boom M2'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('later insert');
        Observer.Observe('asks after insert', Log.Get('ask Boom M2'));
        Observer.Expect('modify|text', 'LN ask failed: Boom M2');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Expect('asks after modify', '1');
        Observer.Expect('later insert|text', 'LN no error');
        Observer.Expect('later insert|code', 'Dialog');
        Observer.Expect('asks after insert', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_D_DeleteAfterFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom D";
    begin
        Boom.Init();
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after insert', Log.Get('ask Boom D'));
        Boom.Init();
        Boom."No." := 1;
        asserterror begin
            Boom.Delete();
            Error('LN no error');
        end;
        Observer.ObserveError('delete');
        Observer.Observe('asks after delete', Log.Get('ask Boom D'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom D');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after insert', '1');
        Observer.Expect('delete|text', 'The LN Boom D does not exist. Identification fields and values: No.=''1''');
        Observer.Expect('delete|code', 'DB:RecordNotFound');
        Observer.Expect('asks after delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_D2_DeleteAsFirstWrite()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom D2";
    begin
        Boom.Init();
        Boom."No." := 1;
        asserterror begin
            Boom.Delete();
            Error('LN no error');
        end;
        Observer.ObserveError('delete');
        Observer.Observe('asks after delete', Log.Get('ask Boom D2'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('later insert');
        Observer.Observe('asks after insert', Log.Get('ask Boom D2'));
        Observer.Expect('delete|text', 'LN ask failed: Boom D2');
        Observer.Expect('delete|code', 'Dialog');
        Observer.Expect('asks after delete', '1');
        Observer.Expect('later insert|text', 'LN no error');
        Observer.Expect('later insert|code', 'Dialog');
        Observer.Expect('asks after insert', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_N_RenameAfterFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom N";
    begin
        Boom.Init();
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after insert', Log.Get('ask Boom N'));
        Boom.Init();
        Boom."No." := 1;
        asserterror begin
            Boom.Rename(99);
            Error('LN no error');
        end;
        Observer.ObserveError('rename');
        Observer.Observe('asks after rename', Log.Get('ask Boom N'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom N');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after insert', '1');
        Observer.Expect('rename|text', 'The LN Boom N does not exist. Identification fields and values: No.=''1''');
        Observer.Expect('rename|code', 'DB:RecordNotFound');
        Observer.Expect('asks after rename', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_N2_RenameAsFirstWrite()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom N2";
    begin
        Boom.Init();
        Boom."No." := 1;
        asserterror begin
            Boom.Rename(99);
            Error('LN no error');
        end;
        Observer.ObserveError('rename');
        Observer.Observe('asks after rename', Log.Get('ask Boom N2'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('later insert');
        Observer.Observe('asks after insert', Log.Get('ask Boom N2'));
        Observer.Expect('rename|text', 'LN ask failed: Boom N2');
        Observer.Expect('rename|code', 'Dialog');
        Observer.Expect('asks after rename', '1');
        Observer.Expect('later insert|text', 'LN no error');
        Observer.Expect('later insert|code', 'Dialog');
        Observer.Expect('asks after insert', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_P_LaterInsertInHelperAfterFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom P";
    begin
        Boom.Init();
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after first', Log.Get('ask Boom P'));
        asserterror begin
            InsertP();
            Error('LN no error');
        end;
        Observer.ObserveError('helper insert');
        Observer.Observe('asks after helper', Log.Get('ask Boom P'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom P');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after first', '1');
        Observer.Expect('helper insert|text', 'LN no error');
        Observer.Expect('helper insert|code', 'Dialog');
        Observer.Expect('asks after helper', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_P2a_FailedAskInFirstTest()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom P2";
    begin
        Boom.Init();
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after first', Log.Get('ask Boom P2'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom P2');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after first', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_P2b_InsertInNextTest()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom P2";
    begin
        Observer.Observe('asks before', Log.Get('ask Boom P2'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('next test insert');
        Observer.Observe('asks after', Log.Get('ask Boom P2'));
        Observer.Expect('asks before', '1');
        Observer.Expect('next test insert|text', 'LN no error');
        Observer.Expect('next test insert|code', 'Dialog');
        Observer.Expect('asks after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_P3a_FailedAskBeforeLaterCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom P3";
    begin
        Boom.Init();
        asserterror Boom.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('asks after first', Log.Get('ask Boom P3'));
        Observer.Expect('first insert|text', 'LN ask failed: Boom P3');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('asks after first', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Y_TryFunctionInsertFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom Y";
    begin
        if TryInsertY() then
            Observer.Observe('try', 'true')
        else
            Observer.Observe('try error', GetLastErrorText());
        Observer.Observe('asks after try', Log.Get('ask Boom Y'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('later insert');
        Observer.Observe('asks after later', Log.Get('ask Boom Y'));
        Observer.Expect('try error', 'LN ask failed: Boom Y');
        Observer.Expect('asks after try', '1');
        Observer.Expect('later insert|text', 'LN no error');
        Observer.Expect('later insert|code', 'Dialog');
        Observer.Expect('asks after later', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_C_CodeunitRunInsertFailedAsk()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom C";
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"LN Run Ins");
        Observer.Observe('run', Format(Ok));
        Observer.Observe('run error', GetLastErrorText());
        Observer.Observe('asks after run', Log.Get('ask Boom C'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('later insert');
        Observer.Observe('asks after later', Log.Get('ask Boom C'));
        Observer.Expect('run', 'No');
        Observer.Expect('run error', 'LN ask failed: Boom C');
        Observer.Expect('asks after run', '1');
        Observer.Expect('later insert|text', 'LN no error');
        Observer.Expect('later insert|code', 'Dialog');
        Observer.Expect('asks after later', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_N1_InsertInsideAskOfTestWrite()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Outer: Record "LN Outer";
        I1: Record "LN Inner1";
        I2: Record "LN Inner2";
        I3: Record "LN Inner3";
        I4: Record "LN Inner4";
    begin
        Observer.Observe('notes before', Log.TakeNotes());
        Outer.Init();
        Outer.Insert();
        Observer.Observe('asks Outer', Log.Get('ask Outer'));
        Observer.Observe('asks Inner1', Log.Get('ask Inner1'));
        Observer.Observe('asks Inner2', Log.Get('ask Inner2'));
        Observer.Observe('asks Inner3', Log.Get('ask Inner3'));
        Observer.Observe('asks Inner4', Log.Get('ask Inner4'));
        Observer.Observe('notes', Log.TakeNotes());
        Observer.Observe('inner1 rows', Format(I1.Count()));
        Observer.Observe('inner2 rows', Format(I2.Count()));
        Observer.Observe('inner3 rows', Format(I3.Count()));
        Observer.Observe('inner4 rows', Format(I4.Count()));
        I1.Init();
        I1.Insert();
        I2.Init();
        I2.Insert();
        I3.Init();
        I3.Insert();
        I4.Init();
        I4.Insert(true);
        Observer.Observe('later asks Inner1', Log.Get('ask Inner1'));
        Observer.Observe('later asks Inner2', Log.Get('ask Inner2'));
        Observer.Observe('later asks Inner3', Log.Get('ask Inner3'));
        Observer.Observe('later asks Inner4', Log.Get('ask Inner4'));
        Observer.Observe('later notes', Log.TakeNotes());
        Observer.Expect('notes before', '');
        Observer.Expect('asks Outer', '1');
        Observer.Expect('asks Inner1', '0');
        Observer.Expect('asks Inner2', '0');
        Observer.Expect('asks Inner3', '0');
        Observer.Expect('asks Inner4', '0');
        Observer.Expect('notes', 'Inner3 inserted,Inner4 OnInsert');
        Observer.Expect('inner1 rows', '1');
        Observer.Expect('inner2 rows', '1');
        Observer.Expect('inner3 rows', '1');
        Observer.Expect('inner4 rows', '1');
        Observer.Expect('later asks Inner1', '1');
        Observer.Expect('later asks Inner2', '1');
        Observer.Expect('later asks Inner3', '1');
        Observer.Expect('later asks Inner4', '1');
        Observer.Expect('later notes', 'Inner4 OnInsert');
        Observer.Verify();
    end;

    [Test]
    procedure A_N2_InsertInsideAskOfLoginWrite()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        I5: Record "LN Inner5";
    begin
        Observer.Observe('asks LoginOuter', Log.Get('ask LoginOuter'));
        Observer.Observe('asks Inner5', Log.Get('ask Inner5'));
        I5.Init();
        I5.Insert();
        Observer.Observe('later asks Inner5', Log.Get('ask Inner5'));
        Observer.Expect('asks LoginOuter', '1');
        Observer.Expect('asks Inner5', '0');
        Observer.Expect('later asks Inner5', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A_N3_InnerInsertInNextTest()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        I1: Record "LN Inner1";
        I4: Record "LN Inner4";
    begin
        I1.Init();
        I1.Insert();
        I4.Init();
        I4.Insert(true);
        Observer.Observe('asks Outer', Log.Get('ask Outer'));
        Observer.Observe('asks Inner1', Log.Get('ask Inner1'));
        Observer.Observe('asks Inner4', Log.Get('ask Inner4'));
        Observer.Observe('notes', Log.TakeNotes());
        Observer.Expect('asks Outer', '1');
        Observer.Expect('asks Inner1', '1');
        Observer.Expect('asks Inner4', '1');
        Observer.Expect('notes', 'Inner4 OnInsert');
        Observer.Verify();
    end;

    [Test]
    procedure A_P4_InlineInsertAfterFailedAskInHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom P4";
    begin
        asserterror InsertP4();
        Observer.ObserveError('helper insert');
        Observer.Observe('asks after helper', Log.Get('ask Boom P4'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('inline insert');
        Observer.Observe('asks after inline', Log.Get('ask Boom P4'));
        Observer.Expect('helper insert|text', 'LN ask failed: Boom P4');
        Observer.Expect('helper insert|code', 'Dialog');
        Observer.Expect('asks after helper', '1');
        Observer.Expect('inline insert|text', 'LN no error');
        Observer.Expect('inline insert|code', 'Dialog');
        Observer.Expect('asks after inline', '1');
        Observer.Verify();
    end;

    local procedure InsertP4()
    var
        Boom: Record "LN Boom P4";
    begin
        Boom.Init();
        Boom.Insert();
    end;

    local procedure InsertP()
    var
        Boom: Record "LN Boom P";
    begin
        Boom.Init();
        Boom.Insert();
    end;

    [TryFunction]
    local procedure TryInsertY()
    var
        Boom: Record "LN Boom Y";
    begin
        Boom.Init();
        Boom.Insert();
    end;
}

codeunit 80471 "LN Ask Later Codeunit"
{
    Subtype = Test;
    RequiredTestIsolation = Function;

    [Test]
    procedure A_P3b_InsertInLaterCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Boom: Record "LN Boom P3";
    begin
        Observer.Observe('asks before', Log.Get('ask Boom P3'));
        Boom.Init();
        asserterror begin
            Boom.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('later codeunit insert');
        Observer.Observe('asks after', Log.Get('ask Boom P3'));
        Observer.Expect('asks before', '1');
        Observer.Expect('later codeunit insert|text', 'LN no error');
        Observer.Expect('later codeunit insert|code', 'Dialog');
        Observer.Expect('asks after', '1');
        Observer.Verify();
    end;
}

codeunit 80472 "LN Ev Cells"
{
    Subtype = Test;
    RequiredTestIsolation = Function;

    [Test]
    procedure E_A_InsertAfterFailedFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Rec: Record "LN Ev A";
    begin
        Observer.Observe('notes before', Log.TakeNotes());
        Rec.Init();
        asserterror Rec.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('mask A', Log.Get('mask Ev A'));
        Observer.Observe('ask A', Log.Get('ask Ev A'));
        Observer.Observe('dbins A', Log.Get('dbins Ev A'));
        Observer.Observe('global A', Log.Get('global Ev A'));
        Observer.Observe('notes', Log.TakeNotes());
        Rec.Init();
        asserterror begin
            Rec.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('second insert');
        Observer.Observe('mask A', Log.Get('mask Ev A'));
        Observer.Observe('ask A', Log.Get('ask Ev A'));
        Observer.Observe('dbins A', Log.Get('dbins Ev A'));
        Observer.Observe('global A', Log.Get('global Ev A'));
        Observer.Expect('notes before', '');
        Observer.Expect('first insert|text', 'LN ask failed: Ev A');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('mask A', '1');
        Observer.Expect('ask A', '1');
        Observer.Expect('dbins A', '0');
        Observer.Expect('global A', '0');
        Observer.Expect('notes', 'S1 on,S2 raises');
        Observer.Expect('second insert|text', 'LN no error');
        Observer.Expect('second insert|code', 'Dialog');
        Observer.Expect('mask A', '1');
        Observer.Expect('ask A', '1');
        Observer.Expect('dbins A', '0');
        Observer.Expect('global A', '0');
        Observer.Verify();
    end;

    [Test]
    procedure E_M_InsertAfterFailedFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Rec: Record "LN Ev M";
    begin
        Observer.Observe('notes before', Log.TakeNotes());
        Rec.Init();
        asserterror Rec.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('mask M', Log.Get('mask Ev M'));
        Observer.Observe('ask M', Log.Get('ask Ev M'));
        Observer.Observe('dbins M', Log.Get('dbins Ev M'));
        Observer.Observe('global M', Log.Get('global Ev M'));
        Observer.Observe('notes', Log.TakeNotes());
        Rec.Init();
        asserterror begin
            Rec.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('second insert');
        Observer.Observe('mask M', Log.Get('mask Ev M'));
        Observer.Observe('ask M', Log.Get('ask Ev M'));
        Observer.Observe('dbins M', Log.Get('dbins Ev M'));
        Observer.Observe('global M', Log.Get('global Ev M'));
        Observer.Expect('notes before', '');
        Observer.Expect('first insert|text', 'LN mask failed: Ev M');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('mask M', '1');
        Observer.Expect('ask M', '0');
        Observer.Expect('dbins M', '0');
        Observer.Expect('global M', '0');
        Observer.Expect('notes', '');
        Observer.Expect('second insert|text', 'LN no error');
        Observer.Expect('second insert|code', 'Dialog');
        Observer.Expect('mask M', '1');
        Observer.Expect('ask M', '0');
        Observer.Expect('dbins M', '0');
        Observer.Expect('global M', '0');
        Observer.Verify();
    end;

    [Test]
    procedure E_R_InsertAfterFailedFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Rec: Record "LN Ev R";
    begin
        Observer.Observe('notes before', Log.TakeNotes());
        Rec.Init();
        asserterror Rec.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('mask R', Log.Get('mask Ev R'));
        Observer.Observe('ask R', Log.Get('ask Ev R'));
        Observer.Observe('dbins R', Log.Get('dbins Ev R'));
        Observer.Observe('global R', Log.Get('global Ev R'));
        Observer.Observe('notes', Log.TakeNotes());
        Rec.Init();
        asserterror begin
            Rec.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('second insert');
        Observer.Observe('mask R', Log.Get('mask Ev R'));
        Observer.Observe('ask R', Log.Get('ask Ev R'));
        Observer.Observe('dbins R', Log.Get('dbins Ev R'));
        Observer.Observe('global R', Log.Get('global Ev R'));
        Observer.Expect('notes before', '');
        Observer.Expect('first insert|text', 'LN database insert failed: Ev R');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('mask R', '1');
        Observer.Expect('ask R', '1');
        Observer.Expect('dbins R', '1');
        Observer.Expect('global R', '0');
        Observer.Expect('notes', '');
        Observer.Expect('second insert|text', 'LN database insert failed: Ev R');
        Observer.Expect('second insert|code', 'Dialog');
        Observer.Expect('mask R', '1');
        Observer.Expect('ask R', '1');
        Observer.Expect('dbins R', '2');
        Observer.Expect('global R', '0');
        Observer.Verify();
    end;

    [Test]
    procedure E_G_InsertAfterFailedFirst()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Rec: Record "LN Ev G";
    begin
        Observer.Observe('notes before', Log.TakeNotes());
        Rec.Init();
        asserterror Rec.Insert();
        Observer.ObserveError('first insert');
        Observer.Observe('mask G', Log.Get('mask Ev G'));
        Observer.Observe('ask G', Log.Get('ask Ev G'));
        Observer.Observe('dbins G', Log.Get('dbins Ev G'));
        Observer.Observe('global G', Log.Get('global Ev G'));
        Observer.Observe('notes', Log.TakeNotes());
        Rec.Init();
        asserterror begin
            Rec.Insert();
            Error('LN no error');
        end;
        Observer.ObserveError('second insert');
        Observer.Observe('mask G', Log.Get('mask Ev G'));
        Observer.Observe('ask G', Log.Get('ask Ev G'));
        Observer.Observe('dbins G', Log.Get('dbins Ev G'));
        Observer.Observe('global G', Log.Get('global Ev G'));
        Observer.Expect('notes before', '');
        Observer.Expect('first insert|text', 'LN ask failed: Ev G');
        Observer.Expect('first insert|code', 'Dialog');
        Observer.Expect('mask G', '1');
        Observer.Expect('ask G', '1');
        Observer.Expect('dbins G', '0');
        Observer.Expect('global G', '0');
        Observer.Expect('notes', '');
        Observer.Expect('second insert|text', 'LN no error');
        Observer.Expect('second insert|code', 'Dialog');
        Observer.Expect('mask G', '1');
        Observer.Expect('ask G', '1');
        Observer.Expect('dbins G', '0');
        Observer.Expect('global G', '0');
        Observer.Verify();
    end;

    [Test]
    procedure E_B_InsertInsideAskIntoEventOnTable()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Outer: Record "LN Ev Outer";
        Inner: Record "LN Ev Inner";
    begin
        Outer.Init();
        Outer.Insert();
        Observer.Observe('mask Outer', Log.Get('mask Ev Outer'));
        Observer.Observe('ask Outer', Log.Get('ask Ev Outer'));
        Observer.Observe('dbins Outer', Log.Get('dbins Ev Outer'));
        Observer.Observe('global Outer', Log.Get('global Ev Outer'));
        Observer.Observe('mask Inner', Log.Get('mask Ev Inner'));
        Observer.Observe('ask Inner', Log.Get('ask Ev Inner'));
        Observer.Observe('dbins Inner', Log.Get('dbins Ev Inner'));
        Observer.Observe('global Inner', Log.Get('global Ev Inner'));
        Observer.Observe('inner rows', Format(Inner.Count()));
        Inner.Init();
        Inner.Insert();
        Observer.Observe('mask Inner', Log.Get('mask Ev Inner'));
        Observer.Observe('ask Inner', Log.Get('ask Ev Inner'));
        Observer.Observe('dbins Inner', Log.Get('dbins Ev Inner'));
        Observer.Observe('global Inner', Log.Get('global Ev Inner'));
        Observer.Expect('mask Outer', '1');
        Observer.Expect('ask Outer', '1');
        Observer.Expect('dbins Outer', '0');
        Observer.Expect('global Outer', '0');
        Observer.Expect('mask Inner', '0');
        Observer.Expect('ask Inner', '0');
        Observer.Expect('dbins Inner', '0');
        Observer.Expect('global Inner', '0');
        Observer.Expect('inner rows', '1');
        Observer.Expect('mask Inner', '1');
        Observer.Expect('ask Inner', '1');
        Observer.Expect('dbins Inner', '1');
        Observer.Expect('global Inner', '0');
        Observer.Verify();
    end;

    [Test]
    procedure E_G2_GlobalInsertControl()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LN Log";
        Rec: Record "LN Ev G2";
    begin
        Rec.Init();
        Rec.Insert();
        Observer.Observe('mask G2', Log.Get('mask Ev G2'));
        Observer.Observe('ask G2', Log.Get('ask Ev G2'));
        Observer.Observe('global G2', Log.Get('global Ev G2'));
        Rec.Init();
        Rec."No." := 0;
        Rec.Insert();
        Observer.Observe('global G2 after second', Log.Get('global Ev G2'));
        Observer.Expect('mask G2', '1');
        Observer.Expect('ask G2', '1');
        Observer.Expect('global G2', '0');
        Observer.Expect('global G2 after second', '0');
        Observer.Verify();
    end;
}

codeunit 80473 "LN H9 Read Disabled"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure H9_ReadLast()
    var
        Observer: Codeunit "Probe Observer";
        Hold: Codeunit "LN Hold";
    begin
        Hold.Observe(Observer);
        Observer.Expect('fills', '1');
        Observer.Expect('int', '4');
        Observer.Expect('txt', 'w3');
        Observer.Expect('json', '{"a":1,"arr":["x","w1","w2","w3"],"w1":2,"refw1":true,"w2":3,"w3":4}');
        Observer.Expect('array', '["p","w1","refw1","w2","w3"]');
        Observer.Expect('list', 'login;w1;w2;w3;');
        Observer.Expect('dict', 'login=1;w1=2;w2=3;w3=4;');
        Observer.Expect('temp rows', '1:login;2:w1;3:w2;4:w3;');
        Observer.Expect('isolated', 'login'); // CI route (130450): every codeunit's write was rolled back at its end.
        Observer.Verify();
    end;
}
