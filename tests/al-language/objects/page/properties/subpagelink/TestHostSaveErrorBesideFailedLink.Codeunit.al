// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), tables, parts and link log of "PGF Failed Link Beside Tests" (codeunit 56000)
// BC versions: 27.5+
//
// Area: a Card or Document opens on a stored row, and the value a part's SubPageLink puts on its blank line fails its validation
//   (al-runner issue 7392). The test types into the host and the save of that row fails. The matrix:
//   - the failure: TestField, an empty Error, FieldError, a missing Get, Error, Error after an Insert, OnModifyRecord answers false;
//   - the row: the one of the host or the typed row of the part beside it, which has one row, two (`TwoLines`) or three (`ThreeLines`);
//   - DelayedInsert: on no page, on the part beside it, with AutoSplitKey (`DelayedLine`), or on the host (`DelayedHost`);
//   - the step that saves: each kind of call on the part with the refused value and on the part beside it, GoToKey, GoToRecord, a
//     filter, a key, an order and OK of the host, or Close; on the part beside it also
//     GoToKey, GoToRecord, the field searches, a filter, a key and an order;
//   - the page: a TestPage, or the handler of a page that Page.Run opened (`PageRun`);
//   - the steps after it: a second call, First, Next, Previous and Last of the host, OpenEdit, GetLastErrorText;
//   - the history: no call, a call before typing, a second edit in the same or in another field, a typed row of the other part.
// Observed at every step: log = the runs of OnModifyRecord with Note and Kind, QMOD those of the part with Descr; stored = Note and Kind of the stored host, H9 when the row
//   the save inserted before its error is there, x when the typed row of the other part is stored.
// Skipped: Next, Previous and a GoToKey to another row after a save that did not fail, which end the test in BC with a CLR exception.
// local object: the host's own OnModifyRecord is what the tests check
codeunit 56291 "PGF Host Save Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        SaveLog: Codeunit "PGF Host Save Log";

    [Test]
    procedure Card_TestField_LinesLast()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_Close()
    // CLAIM: The test types testfield into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_LinesLast()
    // CLAIM: The test types empty into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(empty,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_Close()
    // CLAIM: The test types empty into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(empty,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FieldError_LinesLast()
    // CLAIM: The test types fielderror into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('fielderror');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(fielderror,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FieldError_Close()
    // CLAIM: The test types fielderror into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('fielderror');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(fielderror,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_MissingGet_LinesLast()
    // CLAIM: The test types get into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('get');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(get,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_MissingGet_Close()
    // CLAIM: The test types get into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('get');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(get,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AfterWrite_LinesLast()
    // CLAIM: The test types write into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(write,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1 H9');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AfterWrite_LinesLast_Commit()
    // CLAIM: The test types write into Note, then Last on the part with the refused link value, then Commit, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Commit();
        ObserveSaves('3 commit');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(write,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1 H9');
        Observer.Expect('log 3 commit', '');
        Observer.Expect('stored 3 commit', 'n1:K1 H9');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AfterWrite_Close()
    // CLAIM: The test types write into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(write,K1)');
        Observer.Expect('stored 2 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesRead()
    // CLAIM: The test types error into Note, then Value read on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines value', '<' + P.Lines.Descr.Value() + '>');
        ObserveSaves('2 lines value');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines value', '<>');
        Observer.Expect('log 2 lines value', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines value', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesSetValue()
    // CLAIM: The test types error into Note, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_QuietSetValue()
    // CLAIM: The test types error into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_QuietActivate()
    // CLAIM: The test types error into Note, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.Activate();
        ObserveSaves('2 quiet activate');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet activate', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet activate', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_BothParts()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('3 quiet last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet last', 'Yes');
        Observer.Expect('log 3 quiet last', '');
        Observer.Expect('stored 3 quiet last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinesLast_Error_LinesLast()
    // CLAIM: Last on the part with the refused link value, then the test types error into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('1 lines last', Format(P.Lines.Last()));
        ObserveSaves('1 lines last');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('1 lines last', 'No');
        Observer.Expect('log 1 lines last', '');
        Observer.Expect('stored 1 lines last', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(error,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LinesLast_Error_Close()
    // CLAIM: Last on the part with the refused link value, then the test types error into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('1 lines last', Format(P.Lines.Last()));
        ObserveSaves('1 lines last');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('1 lines last', 'No');
        Observer.Expect('log 1 lines last', '');
        Observer.Expect('stored 1 lines last', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_QuietLast_Error_LinesLast()
    // CLAIM: Last on the other part, then the test types error into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('1 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('1 quiet last');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('1 quiet last', 'Yes');
        Observer.Expect('log 1 quiet last', '');
        Observer.Expect('stored 1 quiet last', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_TypedAgain_QuietLast()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then the test types fine into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_OtherField_QuietLast()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostLast()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Last on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host last', Format(P.Last()));
        ObserveSaves('3 host last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host last', 'Yes');
        Observer.Expect('log 3 host last', '');
        Observer.Expect('stored 3 host last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_QuietTyped_OK()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then SetValue on the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet setvalue');
        P.OK().Invoke();
        ObserveSaves('4 ok');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet setvalue', '');
        Observer.Expect('stored 3 quiet setvalue', 'n1:K1');
        Observer.Expect('log 4 ok', '');
        Observer.Expect('stored 4 ok', 'n1:K1 x');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_QuietTyped_LinesSetValue()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then SetValue on the other part, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet setvalue');
        Observer.Observe('4 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet setvalue', '');
        Observer.Expect('stored 3 quiet setvalue', 'n1:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', '');
        Observer.Expect('stored 4 lines setvalue', 'n1:K1 x');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_QuietSetValue_LinesLast()
    // CLAIM: The test types error into Note, then SetValue on the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1 x');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_QuietLast_LinesLast()
    // CLAIM: The test types testfield into Note, then Last on the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_QuietSetValue()
    // CLAIM: The test types testfield into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_QuietSetValue_LinesLast()
    // CLAIM: The test types testfield into Note, then SetValue on the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1 x');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_TypedAgain_QuietLast()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then the test types fine into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', 'MOD(fine,K1)');
        Observer.Expect('stored 5 close', 'fine:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_OtherField_QuietLast()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(testfield,K2)');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', 'MOD(testfield,K2)');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_LinesSetValue_TypedAgain_QuietLast()
    // CLAIM: The test types testfield into Note, then SetValue on the part without a row, then the test types fine into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines setvalue', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(fine,K1)');
        Observer.Expect('stored 4 quiet last', 'fine:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'fine:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Veto_QuietSetValue()
    // CLAIM: The test types veto into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(veto,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Veto_SameValue_QuietLast()
    // CLAIM: The test types veto into Note, then SetValue on the part without a row, then the test types veto into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('veto');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(veto,K1)');
        Observer.Expect('stored 2 lines setvalue', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Veto_OtherField_QuietLast()
    // CLAIM: The test types veto into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(veto,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(veto,K2)');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_Again_LinesSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', '');
        Observer.Expect('stored 4 lines setvalue', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_Again_LinesActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Activate on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Lines.Descr.Activate();
        ObserveSaves('4 lines activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 lines activate', '');
        Observer.Expect('stored 4 lines activate', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_Again_LinesAssign()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Value assigned on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines assign', WriteCardLines(P, true));
        ObserveSaves('4 lines assign');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines assign', 'TestRowNotFound');
        Observer.Expect('log 4 lines assign', '');
        Observer.Expect('stored 4 lines assign', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_Again_QuietSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 quiet setvalue', '');
        Observer.Expect('stored 4 quiet setvalue', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_Again_QuietActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Quiet.Descr.Activate();
        ObserveSaves('4 quiet activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 quiet activate', '');
        Observer.Expect('stored 4 quiet activate', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_Again_QuietAssign()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Value assigned on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Quiet.Descr.Value := 'x';
        ObserveSaves('4 quiet assign');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 quiet assign', '');
        Observer.Expect('stored 4 quiet assign', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_OtherField_LinesSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', 'MOD(one,K2)');
        Observer.Expect('stored 4 lines setvalue', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_OtherField_LinesActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Activate on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        P.Lines.Descr.Activate();
        ObserveSaves('4 lines activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('log 4 lines activate', 'MOD(one,K2)');
        Observer.Expect('stored 4 lines activate', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_OtherField_LinesAssign()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Value assigned on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 lines assign', WriteCardLines(P, true));
        ObserveSaves('4 lines assign');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('4 lines assign', 'TestRowNotFound');
        Observer.Expect('log 4 lines assign', 'MOD(one,K2)');
        Observer.Expect('stored 4 lines assign', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_OtherField_QuietSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('log 4 quiet setvalue', 'MOD(one,K2)');
        Observer.Expect('stored 4 quiet setvalue', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_OtherField_QuietActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        P.Quiet.Descr.Activate();
        ObserveSaves('4 quiet activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('log 4 quiet activate', 'MOD(one,K2)');
        Observer.Expect('stored 4 quiet activate', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesLast_OtherField_LinesLast()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', '');
        Observer.Expect('stored 4 lines last', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(one,K2)');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesSetValue_Again_QuietLast()
    // CLAIM: The test types one into Note, then SetValue on the part without a row, then the test types two into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines setvalue', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(two,K1)');
        Observer.Expect('stored 4 quiet last', 'two:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesSetValue_Again_LinesLast()
    // CLAIM: The test types one into Note, then SetValue on the part without a row, then the test types two into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines setvalue', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', '');
        Observer.Expect('stored 4 lines last', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LinesActivate_Again_LinesSetValue()
    // CLAIM: The test types one into Note, then Activate on the part without a row, then the test types two into Note, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        P.Lines.Descr.Activate();
        ObserveSaves('2 lines activate');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines setvalue', WriteCardLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 lines activate', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines activate', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', 'MOD(two,K1)');
        Observer.Expect('stored 4 lines setvalue', 'two:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostKeyShown()
    // CLAIM: The test types error into Note, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key', Format(P.GoToKey('H1')));
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key', 'Yes');
        Observer.Expect('log 2 host key', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostKeyOther()
    // CLAIM: The test types error into Note, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostKeyOther_Statement()
    // CLAIM: The test types error into Note, then GoToKey of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', GoToCard(P, false));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'TestRowNotFound');
        Observer.Expect('log 2 host key other', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostRecordShown()
    // CLAIM: The test types error into Note, then GoToRecord of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        HostRow.Get('H1');
        Observer.Observe('2 host record', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record', 'Yes');
        Observer.Expect('log 2 host record', 'MOD(error,K1)');
        Observer.Expect('stored 2 host record', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostRecordOther()
    // CLAIM: The test types error into Note, then GoToRecord of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        HostRow.Get('H2');
        Observer.Observe('2 host record other', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record other', 'No');
        Observer.Expect('log 2 host record other', 'MOD(error,K1)');
        Observer.Expect('stored 2 host record other', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostFilter()
    // CLAIM: The test types error into Note, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(error,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostFilter_Read()
    // CLAIM: The test types error into Note, then a filter of the host, then the fields of the host are read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        Observer.Observe('3 host row', P."Code".Value() + '/' + P.Note.Value());
        ObserveSaves('3 host row');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(error,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('3 host row', 'H1/error');
        Observer.Expect('log 3 host row', '');
        Observer.Expect('stored 3 host row', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostSortKey()
    // CLAIM: The test types error into Note, then another key of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetCurrentKey("Code");
        ObserveSaves('2 host sort key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host sort key', 'MOD(error,K1)');
        Observer.Expect('stored 2 host sort key', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_HostAscending()
    // CLAIM: The test types error into Note, then a descending order of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.Ascending(false);
        ObserveSaves('2 host ascending');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host ascending', 'MOD(error,K1)');
        Observer.Expect('stored 2 host ascending', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_Ok()
    // CLAIM: The test types error into Note, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(error,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_Ok_TypedAgain_LinesLast()
    // CLAIM: The test types error into Note, then OK, then the test types fine into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(error,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', '');
        Observer.Expect('stored 4 lines last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostKeyShown()
    // CLAIM: The test types testfield into Note, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key', Format(P.GoToKey('H1')));
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key', 'Yes');
        Observer.Expect('log 2 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostKeyShown_Statement()
    // CLAIM: The test types testfield into Note, then the same GoToKey as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.GoToKey('H1');
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostKeyOther()
    // CLAIM: The test types testfield into Note, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostKeyOther_Statement()
    // CLAIM: The test types testfield into Note, then GoToKey of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', GoToCard(P, false));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'TestRowNotFound');
        Observer.Expect('log 2 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostRecordShown()
    // CLAIM: The test types testfield into Note, then GoToRecord of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        HostRow.Get('H1');
        Observer.Observe('2 host record', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record', 'Yes');
        Observer.Expect('log 2 host record', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host record', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostRecordOther()
    // CLAIM: The test types testfield into Note, then GoToRecord of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        HostRow.Get('H2');
        Observer.Observe('2 host record other', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record other', 'No');
        Observer.Expect('log 2 host record other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host record other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostRecordOther_Statement()
    // CLAIM: The test types testfield into Note, then GoToRecord of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host record other', GoToCard(P, true));
        ObserveSaves('2 host record other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record other', 'TestRowNotFound');
        Observer.Expect('log 2 host record other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host record other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostFilter()
    // CLAIM: The test types testfield into Note, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostFilter_Read()
    // CLAIM: The test types testfield into Note, then a filter of the host, then the fields of the host are read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        Observer.Observe('3 host row', P."Code".Value() + '/' + P.Note.Value());
        ObserveSaves('3 host row');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('3 host row', 'H1/testfield');
        Observer.Expect('log 3 host row', '');
        Observer.Expect('stored 3 host row', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostSortKey()
    // CLAIM: The test types testfield into Note, then another key of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetCurrentKey("Code");
        ObserveSaves('2 host sort key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host sort key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host sort key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_HostAscending()
    // CLAIM: The test types testfield into Note, then a descending order of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.Ascending(false);
        ObserveSaves('2 host ascending');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host ascending', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host ascending', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_Ok()
    // CLAIM: The test types testfield into Note, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_Ok_TypedAgain_LinesLast()
    // CLAIM: The test types testfield into Note, then OK, then the test types fine into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', 'MOD(fine,K1)');
        Observer.Expect('stored 4 lines last', 'fine:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'fine:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_HostKeyOther()
    // CLAIM: The test types empty into Note, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(empty,K1) MOD(empty,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_HostFilter()
    // CLAIM: The test types empty into Note, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(empty,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_Ok()
    // CLAIM: The test types empty into Note, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(empty,K1) MOD(empty,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostKeyShown()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key', Format(P.GoToKey('H1')));
        ObserveSaves('3 host key');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key', 'Yes');
        Observer.Expect('log 3 host key', '');
        Observer.Expect('stored 3 host key', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostKeyOther()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'No');
        Observer.Expect('log 3 host key other', '');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostKeyOther_Statement()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then GoToKey of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', GoToCard(P, false));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'TestRowNotFound');
        Observer.Expect('log 3 host key other', '');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostFilter()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('3 host filter');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 host filter', '');
        Observer.Expect('stored 3 host filter', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostAscending()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then a descending order of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Filter.Ascending(false);
        ObserveSaves('3 host ascending');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 host ascending', '');
        Observer.Expect('stored 3 host ascending', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_Ok()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', '');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostFirst()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then First on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host first', Format(P.First()));
        ObserveSaves('3 host first');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host first', 'Yes');
        Observer.Expect('log 3 host first', '');
        Observer.Expect('stored 3 host first', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostNext()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Next on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host next', Format(P.Next()));
        ObserveSaves('3 host next');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host next', 'No');
        Observer.Expect('log 3 host next', '');
        Observer.Expect('stored 3 host next', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_HostPrevious()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Previous on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host previous', Format(P.Previous()));
        ObserveSaves('3 host previous');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host previous', 'No');
        Observer.Expect('log 3 host previous', '');
        Observer.Expect('stored 3 host previous', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_LinesLast_HostKeyShown()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key', Format(P.GoToKey('H1')));
        ObserveSaves('3 host key');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key', 'Yes');
        Observer.Expect('log 3 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 host key', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_LinesLast_HostKeyOther()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'No');
        Observer.Expect('log 3 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_LinesLast_HostFilter()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('3 host filter');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 host filter', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_LinesLast_Ok()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_QuietTyped_Ok()
    // CLAIM: The test types testfield into Note, then the test types ok into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet typed');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1 x');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TestField_LinesLast_QuietTyped_Ok()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then the test types ok into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet typed');
        P.OK().Invoke();
        ObserveSaves('4 ok');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet typed', '');
        Observer.Expect('stored 3 quiet typed', 'n1:K1');
        Observer.Expect('log 4 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 4 ok', 'n1:K1 x');
        Observer.Expect('log 5 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_Ok_Reopen()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then OK, then OpenEdit again, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        Observer.Observe('4 open', ReopenCard(P));
        ObserveSaves('4 open');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', '');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('4 open', 'TestPageAlreadyOpen');
        Observer.Expect('log 4 open', '');
        Observer.Expect('stored 4 open', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LinesLast_Close_Reopen()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Close, then OpenEdit again, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        P.OpenEdit();
        ObserveSaves('4 open');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Expect('log 4 open', '');
        Observer.Expect('stored 4 open', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Veto_HostPrevious()
    // CLAIM: The test types veto into Note, then Previous on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        Observer.Observe('2 host previous', Format(P.Previous()));
        ObserveSaves('2 host previous');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host previous', 'No');
        Observer.Expect('log 2 host previous', 'MOD(veto,K1)');
        Observer.Expect('stored 2 host previous', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineError_LinesLast()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineError_Close()
    // CLAIM: The test types error into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 close', 'QMOD(error)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineError_TypedAgain_LinesLast()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet typed');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet typed', '');
        Observer.Expect('stored 3 quiet typed', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineTestField_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineTestField_Close()
    // CLAIM: The test types testfield into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 close', 'QMOD(testfield)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineEmpty_LinesLast()
    // CLAIM: The test types empty into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('empty');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(empty)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(empty)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineWrite_LinesLast()
    // CLAIM: The test types write into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('write');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(write)');
        Observer.Expect('stored 2 lines last', 'n1:K1 H9');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineVeto_LinesLast()
    // CLAIM: The test types veto into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(veto)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Typed_LineError_LinesLast()
    // CLAIM: The test types ok into Note, then the test types error into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('ok');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(ok,K1)');
        Observer.Expect('stored 2 quiet typed', 'ok:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'ok:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'ok:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Error_LineError_LinesLast()
    // CLAIM: The test types error into Note, then the test types error into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineError_Ok()
    // CLAIM: The test types error into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(error)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineTestField_Ok()
    // CLAIM: The test types testfield into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(testfield) QMOD(testfield)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineError_LinesLast_Ok()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', '');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineTestField_LinesLast_Ok()
    // CLAIM: The test types testfield into a row of the other part, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'QMOD(testfield)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LineError_LinesLast_HostLast()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then Last on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host last', Format(P.Last()));
        ObserveSaves('3 host last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host last', 'Yes');
        Observer.Expect('log 3 host last', '');
        Observer.Expect('stored 3 host last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LastError_LinesLast()
    // CLAIM: The last error is cleared, then the test types error into Note, then Last on the part with the refused link value, then the last error is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The save is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LastError_Close()
    // CLAIM: The last error is cleared, then the test types error into Note, then Close, then the last error is read: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        P.Close();
        ObserveSaves('3 close');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The save is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LastError_Line_LinesLast()
    // CLAIM: The last error is cleared, then the test types error into a row of the other part, then Last on the part with the refused link value, then the last error is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The line is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LastError_Line_Close()
    // CLAIM: The last error is cleared, then the test types error into a row of the other part, then Close, then the last error is read: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        P.Close();
        ObserveSaves('3 close');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(error)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The line is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesLast()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_Close()
    // CLAIM: The test types testfield into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Empty_LinesLast()
    // CLAIM: The test types empty into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(empty,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Empty_Close()
    // CLAIM: The test types empty into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(empty,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FieldError_LinesLast()
    // CLAIM: The test types fielderror into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('fielderror');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(fielderror,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FieldError_Close()
    // CLAIM: The test types fielderror into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('fielderror');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(fielderror,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_MissingGet_LinesLast()
    // CLAIM: The test types get into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('get');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(get,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_MissingGet_Close()
    // CLAIM: The test types get into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('get');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(get,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AfterWrite_LinesLast()
    // CLAIM: The test types write into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(write,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1 H9');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AfterWrite_LinesLast_Commit()
    // CLAIM: The test types write into Note, then Last on the part with the refused link value, then Commit, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Commit();
        ObserveSaves('3 commit');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(write,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1 H9');
        Observer.Expect('log 3 commit', '');
        Observer.Expect('stored 3 commit', 'n1:K1 H9');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AfterWrite_Close()
    // CLAIM: The test types write into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(write,K1)');
        Observer.Expect('stored 2 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesRead()
    // CLAIM: The test types error into Note, then Value read on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines value', '<' + P.Lines.Descr.Value() + '>');
        ObserveSaves('2 lines value');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines value', '<>');
        Observer.Expect('log 2 lines value', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines value', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesSetValue()
    // CLAIM: The test types error into Note, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_QuietSetValue()
    // CLAIM: The test types error into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_QuietActivate()
    // CLAIM: The test types error into Note, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.Activate();
        ObserveSaves('2 quiet activate');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet activate', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet activate', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_BothParts()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('3 quiet last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet last', 'Yes');
        Observer.Expect('log 3 quiet last', '');
        Observer.Expect('stored 3 quiet last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinesLast_Error_LinesLast()
    // CLAIM: Last on the part with the refused link value, then the test types error into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('1 lines last', Format(P.Lines.Last()));
        ObserveSaves('1 lines last');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('1 lines last', 'No');
        Observer.Expect('log 1 lines last', '');
        Observer.Expect('stored 1 lines last', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(error,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LinesLast_Error_Close()
    // CLAIM: Last on the part with the refused link value, then the test types error into Note, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('1 lines last', Format(P.Lines.Last()));
        ObserveSaves('1 lines last');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('1 lines last', 'No');
        Observer.Expect('log 1 lines last', '');
        Observer.Expect('stored 1 lines last', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_QuietLast_Error_LinesLast()
    // CLAIM: Last on the other part, then the test types error into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('1 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('1 quiet last');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('1 quiet last', 'Yes');
        Observer.Expect('log 1 quiet last', '');
        Observer.Expect('stored 1 quiet last', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_TypedAgain_QuietLast()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then the test types fine into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_OtherField_QuietLast()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostLast()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Last on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host last', Format(P.Last()));
        ObserveSaves('3 host last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host last', 'Yes');
        Observer.Expect('log 3 host last', '');
        Observer.Expect('stored 3 host last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_QuietTyped_OK()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then SetValue on the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet setvalue');
        P.OK().Invoke();
        ObserveSaves('4 ok');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet setvalue', '');
        Observer.Expect('stored 3 quiet setvalue', 'n1:K1');
        Observer.Expect('log 4 ok', '');
        Observer.Expect('stored 4 ok', 'n1:K1 x');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_QuietTyped_LinesSetValue()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then SetValue on the other part, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet setvalue');
        Observer.Observe('4 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet setvalue', '');
        Observer.Expect('stored 3 quiet setvalue', 'n1:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', '');
        Observer.Expect('stored 4 lines setvalue', 'n1:K1 x');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_QuietSetValue_LinesLast()
    // CLAIM: The test types error into Note, then SetValue on the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1 x');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_QuietLast_LinesLast()
    // CLAIM: The test types testfield into Note, then Last on the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_QuietSetValue()
    // CLAIM: The test types testfield into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_QuietSetValue_LinesLast()
    // CLAIM: The test types testfield into Note, then SetValue on the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', '');
        Observer.Expect('stored 3 lines last', 'n1:K1 x');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_TypedAgain_QuietLast()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then the test types fine into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', 'MOD(fine,K1)');
        Observer.Expect('stored 5 close', 'fine:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_OtherField_QuietLast()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(testfield,K2)');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', 'MOD(testfield,K2)');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesSetValue_TypedAgain_QuietLast()
    // CLAIM: The test types testfield into Note, then SetValue on the part without a row, then the test types fine into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines setvalue', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(fine,K1)');
        Observer.Expect('stored 4 quiet last', 'fine:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'fine:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Veto_QuietSetValue()
    // CLAIM: The test types veto into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(veto,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Veto_SameValue_QuietLast()
    // CLAIM: The test types veto into Note, then SetValue on the part without a row, then the test types veto into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('veto');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(veto,K1)');
        Observer.Expect('stored 2 lines setvalue', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Veto_OtherField_QuietLast()
    // CLAIM: The test types veto into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(veto,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(veto,K2)');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_Again_LinesSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', '');
        Observer.Expect('stored 4 lines setvalue', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_Again_LinesActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Activate on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Lines.Descr.Activate();
        ObserveSaves('4 lines activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 lines activate', '');
        Observer.Expect('stored 4 lines activate', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_Again_LinesAssign()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Value assigned on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines assign', WriteDocumentLines(P, true));
        ObserveSaves('4 lines assign');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines assign', 'TestRowNotFound');
        Observer.Expect('log 4 lines assign', '');
        Observer.Expect('stored 4 lines assign', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_Again_QuietSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 quiet setvalue', '');
        Observer.Expect('stored 4 quiet setvalue', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_Again_QuietActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Quiet.Descr.Activate();
        ObserveSaves('4 quiet activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 quiet activate', '');
        Observer.Expect('stored 4 quiet activate', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_Again_QuietAssign()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types two into Note, then Value assigned on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        P.Quiet.Descr.Value := 'x';
        ObserveSaves('4 quiet assign');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('log 4 quiet assign', '');
        Observer.Expect('stored 4 quiet assign', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_OtherField_LinesSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', 'MOD(one,K2)');
        Observer.Expect('stored 4 lines setvalue', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_OtherField_LinesActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Activate on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        P.Lines.Descr.Activate();
        ObserveSaves('4 lines activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('log 4 lines activate', 'MOD(one,K2)');
        Observer.Expect('stored 4 lines activate', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_OtherField_LinesAssign()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Value assigned on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 lines assign', WriteDocumentLines(P, true));
        ObserveSaves('4 lines assign');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('4 lines assign', 'TestRowNotFound');
        Observer.Expect('log 4 lines assign', 'MOD(one,K2)');
        Observer.Expect('stored 4 lines assign', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_OtherField_QuietSetValue()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('log 4 quiet setvalue', 'MOD(one,K2)');
        Observer.Expect('stored 4 quiet setvalue', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_OtherField_QuietActivate()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        P.Quiet.Descr.Activate();
        ObserveSaves('4 quiet activate');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('log 4 quiet activate', 'MOD(one,K2)');
        Observer.Expect('stored 4 quiet activate', 'one:K2');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesLast_OtherField_LinesLast()
    // CLAIM: The test types one into Note, then Last on the part with the refused link value, then the test types into Kind, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Kind.SetValue('K2');
        ObserveSaves('3 kind');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines last', 'one:K1');
        Observer.Expect('log 3 kind', '');
        Observer.Expect('stored 3 kind', 'one:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', '');
        Observer.Expect('stored 4 lines last', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(one,K2)');
        Observer.Expect('stored 5 close', 'one:K2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesSetValue_Again_QuietLast()
    // CLAIM: The test types one into Note, then SetValue on the part without a row, then the test types two into Note, then Last on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines setvalue', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', 'MOD(two,K1)');
        Observer.Expect('stored 4 quiet last', 'two:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesSetValue_Again_LinesLast()
    // CLAIM: The test types one into Note, then SetValue on the part without a row, then the test types two into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        Observer.Observe('2 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('2 lines setvalue');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 2 lines setvalue', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines setvalue', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', '');
        Observer.Expect('stored 4 lines last', 'one:K1');
        Observer.Expect('log 5 close', 'MOD(two,K1)');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LinesActivate_Again_LinesSetValue()
    // CLAIM: The test types one into Note, then Activate on the part without a row, then the test types two into Note, then SetValue on the part without a row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('one');
        ObserveSaves('1 note');
        P.Lines.Descr.Activate();
        ObserveSaves('2 lines activate');
        P.Note.SetValue('two');
        ObserveSaves('3 note');
        Observer.Observe('4 lines setvalue', WriteDocumentLines(P, false));
        ObserveSaves('4 lines setvalue');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 lines activate', 'MOD(one,K1)');
        Observer.Expect('stored 2 lines activate', 'one:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'one:K1');
        Observer.Expect('4 lines setvalue', 'TestRowNotFound');
        Observer.Expect('log 4 lines setvalue', 'MOD(two,K1)');
        Observer.Expect('stored 4 lines setvalue', 'two:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'two:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostKeyShown()
    // CLAIM: The test types error into Note, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key', Format(P.GoToKey('H1')));
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key', 'Yes');
        Observer.Expect('log 2 host key', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostKeyOther()
    // CLAIM: The test types error into Note, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostKeyOther_Statement()
    // CLAIM: The test types error into Note, then GoToKey of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', GoToDocument(P, false));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'TestRowNotFound');
        Observer.Expect('log 2 host key other', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostRecordShown()
    // CLAIM: The test types error into Note, then GoToRecord of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        HostRow.Get('H1');
        Observer.Observe('2 host record', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record', 'Yes');
        Observer.Expect('log 2 host record', 'MOD(error,K1)');
        Observer.Expect('stored 2 host record', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostRecordOther()
    // CLAIM: The test types error into Note, then GoToRecord of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        HostRow.Get('H2');
        Observer.Observe('2 host record other', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record other', 'No');
        Observer.Expect('log 2 host record other', 'MOD(error,K1)');
        Observer.Expect('stored 2 host record other', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostFilter()
    // CLAIM: The test types error into Note, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(error,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostFilter_Read()
    // CLAIM: The test types error into Note, then a filter of the host, then the fields of the host are read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        Observer.Observe('3 host row', P."Code".Value() + '/' + P.Note.Value());
        ObserveSaves('3 host row');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(error,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('3 host row', 'H1/error');
        Observer.Expect('log 3 host row', '');
        Observer.Expect('stored 3 host row', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostSortKey()
    // CLAIM: The test types error into Note, then another key of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetCurrentKey("Code");
        ObserveSaves('2 host sort key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host sort key', 'MOD(error,K1)');
        Observer.Expect('stored 2 host sort key', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_HostAscending()
    // CLAIM: The test types error into Note, then a descending order of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.Ascending(false);
        ObserveSaves('2 host ascending');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host ascending', 'MOD(error,K1)');
        Observer.Expect('stored 2 host ascending', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_Ok()
    // CLAIM: The test types error into Note, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(error,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_Ok_TypedAgain_LinesLast()
    // CLAIM: The test types error into Note, then OK, then the test types fine into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(error,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', '');
        Observer.Expect('stored 4 lines last', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostKeyShown()
    // CLAIM: The test types testfield into Note, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key', Format(P.GoToKey('H1')));
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key', 'Yes');
        Observer.Expect('log 2 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostKeyShown_Statement()
    // CLAIM: The test types testfield into Note, then the same GoToKey as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.GoToKey('H1');
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostKeyOther()
    // CLAIM: The test types testfield into Note, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostKeyOther_Statement()
    // CLAIM: The test types testfield into Note, then GoToKey of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', GoToDocument(P, false));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'TestRowNotFound');
        Observer.Expect('log 2 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostRecordShown()
    // CLAIM: The test types testfield into Note, then GoToRecord of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        HostRow.Get('H1');
        Observer.Observe('2 host record', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record', 'Yes');
        Observer.Expect('log 2 host record', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host record', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostRecordOther()
    // CLAIM: The test types testfield into Note, then GoToRecord of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        HostRow.Get('H2');
        Observer.Observe('2 host record other', Format(P.GoToRecord(HostRow)));
        ObserveSaves('2 host record other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record other', 'No');
        Observer.Expect('log 2 host record other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host record other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostRecordOther_Statement()
    // CLAIM: The test types testfield into Note, then GoToRecord of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host record other', GoToDocument(P, true));
        ObserveSaves('2 host record other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host record other', 'TestRowNotFound');
        Observer.Expect('log 2 host record other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host record other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostFilter()
    // CLAIM: The test types testfield into Note, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostFilter_Read()
    // CLAIM: The test types testfield into Note, then a filter of the host, then the fields of the host are read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        Observer.Observe('3 host row', P."Code".Value() + '/' + P.Note.Value());
        ObserveSaves('3 host row');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('3 host row', 'H1/testfield');
        Observer.Expect('log 3 host row', '');
        Observer.Expect('stored 3 host row', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostSortKey()
    // CLAIM: The test types testfield into Note, then another key of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetCurrentKey("Code");
        ObserveSaves('2 host sort key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host sort key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host sort key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_HostAscending()
    // CLAIM: The test types testfield into Note, then a descending order of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.Ascending(false);
        ObserveSaves('2 host ascending');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host ascending', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host ascending', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_Ok()
    // CLAIM: The test types testfield into Note, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_Ok_TypedAgain_LinesLast()
    // CLAIM: The test types testfield into Note, then OK, then the test types fine into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Note.SetValue('fine');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 note', '');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', 'MOD(fine,K1)');
        Observer.Expect('stored 4 lines last', 'fine:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'fine:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Empty_HostKeyOther()
    // CLAIM: The test types empty into Note, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(empty,K1) MOD(empty,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Empty_HostFilter()
    // CLAIM: The test types empty into Note, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(empty,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Empty_Ok()
    // CLAIM: The test types empty into Note, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(empty,K1) MOD(empty,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostKeyShown()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key', Format(P.GoToKey('H1')));
        ObserveSaves('3 host key');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key', 'Yes');
        Observer.Expect('log 3 host key', '');
        Observer.Expect('stored 3 host key', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostKeyOther()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'No');
        Observer.Expect('log 3 host key other', '');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostKeyOther_Statement()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then GoToKey of the host to another row as a statement, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', GoToDocument(P, false));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'TestRowNotFound');
        Observer.Expect('log 3 host key other', '');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostFilter()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('3 host filter');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 host filter', '');
        Observer.Expect('stored 3 host filter', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostAscending()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then a descending order of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Filter.Ascending(false);
        ObserveSaves('3 host ascending');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 host ascending', '');
        Observer.Expect('stored 3 host ascending', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_Ok()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', '');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostFirst()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then First on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host first', Format(P.First()));
        ObserveSaves('3 host first');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host first', 'Yes');
        Observer.Expect('log 3 host first', '');
        Observer.Expect('stored 3 host first', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostNext()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Next on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host next', Format(P.Next()));
        ObserveSaves('3 host next');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host next', 'No');
        Observer.Expect('log 3 host next', '');
        Observer.Expect('stored 3 host next', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_HostPrevious()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Previous on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host previous', Format(P.Previous()));
        ObserveSaves('3 host previous');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host previous', 'No');
        Observer.Expect('log 3 host previous', '');
        Observer.Expect('stored 3 host previous', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesLast_HostKeyShown()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key', Format(P.GoToKey('H1')));
        ObserveSaves('3 host key');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key', 'Yes');
        Observer.Expect('log 3 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 host key', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesLast_HostKeyOther()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'No');
        Observer.Expect('log 3 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesLast_HostFilter()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('3 host filter');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 host filter', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesLast_Ok()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_QuietTyped_Ok()
    // CLAIM: The test types testfield into Note, then the test types ok into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet typed');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1 x');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TestField_LinesLast_QuietTyped_Ok()
    // CLAIM: The test types testfield into Note, then Last on the part with the refused link value, then the test types ok into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet typed');
        P.OK().Invoke();
        ObserveSaves('4 ok');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet typed', '');
        Observer.Expect('stored 3 quiet typed', 'n1:K1');
        Observer.Expect('log 4 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 4 ok', 'n1:K1 x');
        Observer.Expect('log 5 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_Ok_Reopen()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then OK, then OpenEdit again, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        Observer.Observe('4 open', ReopenDocument(P));
        ObserveSaves('4 open');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', '');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('4 open', 'TestPageAlreadyOpen');
        Observer.Expect('log 4 open', '');
        Observer.Expect('stored 4 open', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LinesLast_Close_Reopen()
    // CLAIM: The test types error into Note, then Last on the part with the refused link value, then Close, then OpenEdit again, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        P.OpenEdit();
        ObserveSaves('4 open');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Expect('log 4 open', '');
        Observer.Expect('stored 4 open', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Veto_HostPrevious()
    // CLAIM: The test types veto into Note, then Previous on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        Observer.Observe('2 host previous', Format(P.Previous()));
        ObserveSaves('2 host previous');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host previous', 'No');
        Observer.Expect('log 2 host previous', 'MOD(veto,K1)');
        Observer.Expect('stored 2 host previous', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineError_LinesLast()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineError_Close()
    // CLAIM: The test types error into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 close', 'QMOD(error)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineError_TypedAgain_LinesLast()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet typed');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet typed', '');
        Observer.Expect('stored 3 quiet typed', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineTestField_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineTestField_Close()
    // CLAIM: The test types testfield into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 close', 'QMOD(testfield)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineEmpty_LinesLast()
    // CLAIM: The test types empty into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('empty');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(empty)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(empty)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineWrite_LinesLast()
    // CLAIM: The test types write into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('write');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(write)');
        Observer.Expect('stored 2 lines last', 'n1:K1 H9');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineVeto_LinesLast()
    // CLAIM: The test types veto into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(veto)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Typed_LineError_LinesLast()
    // CLAIM: The test types ok into Note, then the test types error into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('ok');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(ok,K1)');
        Observer.Expect('stored 2 quiet typed', 'ok:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'ok:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'ok:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Error_LineError_LinesLast()
    // CLAIM: The test types error into Note, then the test types error into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineError_Ok()
    // CLAIM: The test types error into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(error)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineTestField_Ok()
    // CLAIM: The test types testfield into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(testfield) QMOD(testfield)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineError_LinesLast_Ok()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', '');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineTestField_LinesLast_Ok()
    // CLAIM: The test types testfield into a row of the other part, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'QMOD(testfield)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LineError_LinesLast_HostLast()
    // CLAIM: The test types error into a row of the other part, then Last on the part with the refused link value, then Last on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host last', Format(P.Last()));
        ObserveSaves('3 host last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host last', 'Yes');
        Observer.Expect('log 3 host last', '');
        Observer.Expect('stored 3 host last', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LastError_LinesLast()
    // CLAIM: The last error is cleared, then the test types error into Note, then Last on the part with the refused link value, then the last error is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The save is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LastError_Close()
    // CLAIM: The last error is cleared, then the test types error into Note, then Close, then the last error is read: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Note.SetValue('error');
        ObserveSaves('2 note');
        P.Close();
        ObserveSaves('3 close');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 note', '');
        Observer.Expect('stored 2 note', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The save is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LastError_Line_LinesLast()
    // CLAIM: The last error is cleared, then the test types error into a row of the other part, then Last on the part with the refused link value, then the last error is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The line is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_LastError_Line_Close()
    // CLAIM: The last error is cleared, then the test types error into a row of the other part, then Close, then the last error is read: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        ObserveSaves('1 clear');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        P.Close();
        ObserveSaves('3 close');
        Observer.Observe('4 last error', GetLastErrorCode() + '/' + GetLastErrorText());
        ObserveSaves('4 last error');
        Observer.Expect('log 1 clear', '');
        Observer.Expect('stored 1 clear', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(error)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Expect('4 last error', 'Dialog/The line is refused.');
        Observer.Expect('log 4 last error', '');
        Observer.Expect('stored 4 last error', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineError_LinesLast()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(error)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineError_Close()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 close', 'QMOD(error)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineError_TypedAgain_LinesLast()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet typed');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet typed', '');
        Observer.Expect('stored 3 quiet typed', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineTestField_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineTestField_Close()
    // CLAIM: The test types testfield into a row of the other part, which has DelayedInsert, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 close', 'QMOD(testfield)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineEmpty_LinesLast()
    // CLAIM: The test types empty into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('empty');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(empty)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(empty)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineVeto_LinesLast()
    // CLAIM: The test types veto into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(veto)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineError_Ok()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(error) QMOD(error)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(error)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineTestField_Ok()
    // CLAIM: The test types testfield into a row of the other part, which has DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(testfield) QMOD(testfield)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineError_LinesLast_Ok()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'QMOD(error)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(error)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineTestField_LinesLast_Ok()
    // CLAIM: The test types testfield into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'QMOD(testfield)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedLineError_LinesLast_HostLast()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Last on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Delayed Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host last', Format(P.Last()));
        ObserveSaves('3 host last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host last', 'Yes');
        Observer.Expect('log 3 host last', '');
        Observer.Expect('stored 3 host last', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(error)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_LinesLast()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_Close()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostEmpty_LinesLast()
    // CLAIM: The test types empty into Note of a host with DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(empty,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostEmpty_Close()
    // CLAIM: The test types empty into Note of a host with DelayedInsert, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(empty,K1)');
        Observer.Expect('stored 2 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostAfterWrite_Close()
    // CLAIM: The test types write into Note of a host with DelayedInsert, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('write');
        ObserveSaves('1 note');
        P.Close();
        ObserveSaves('2 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 close', 'MOD(write,K1)');
        Observer.Expect('stored 2 close', 'n1:K1 H9');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_QuietSetValue()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_QuietActivate()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then Activate on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.Activate();
        ObserveSaves('2 quiet activate');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet activate', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet activate', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_HostLast()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then Last on the part with the refused link value, then Last on the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host last', Format(P.Last()));
        ObserveSaves('3 host last');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host last', 'Yes');
        Observer.Expect('log 3 host last', 'MOD(error,K1)');
        Observer.Expect('stored 3 host last', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(error,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_QuietSetValue()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostVeto_QuietSetValue()
    // CLAIM: The test types veto into Note of a host with DelayedInsert, then SetValue on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('veto');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(veto,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_HostKeyShown()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key', Format(P.GoToKey('H1')));
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key', 'Yes');
        Observer.Expect('log 2 host key', 'MOD(error,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_HostKeyOther()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(error,K1) MOD(error,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_HostFilter()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(error,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_Ok()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(error,K1) MOD(error,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_HostKeyShown()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then GoToKey of the host to the row it shows, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key', Format(P.GoToKey('H1')));
        ObserveSaves('2 host key');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key', 'Yes');
        Observer.Expect('log 2 host key', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host key', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_HostKeyOther()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_HostFilter()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_Ok()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostEmpty_HostKeyOther()
    // CLAIM: The test types empty into Note of a host with DelayedInsert, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(empty,K1) MOD(empty,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostEmpty_HostFilter()
    // CLAIM: The test types empty into Note of a host with DelayedInsert, then a filter of the host, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.Filter.SetFilter("Code", 'H1');
        ObserveSaves('2 host filter');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 host filter', 'MOD(empty,K1)');
        Observer.Expect('stored 2 host filter', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostEmpty_Ok()
    // CLAIM: The test types empty into Note of a host with DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('empty');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(empty,K1) MOD(empty,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(empty,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_LinesLast_HostKeyOther()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then Last on the part with the refused link value, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'No');
        Observer.Expect('log 3 host key other', 'MOD(error,K1) MOD(error,K1)');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(error,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostError_LinesLast_Ok()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(error,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(error,K1) MOD(error,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(error,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_LinesLast_HostKeyOther()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then Last on the part with the refused link value, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('3 host key other');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 host key other', 'No');
        Observer.Expect('log 3 host key other', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 host key other', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_LinesLast_Ok()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then Last on the part with the refused link value, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_DelayedHostTestField_QuietTyped_Ok()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then the test types ok into a row of the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedHost Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet typed');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet typed', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 ok', 'MOD(testfield,K1) MOD(testfield,K1)');
        Observer.Expect('stored 3 ok', 'n1:K1 x');
        Observer.Expect('log 4 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedLineError_LinesLast()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(error)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedLineError_TypedAgain_LinesLast()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('3 quiet typed');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet typed', '');
        Observer.Expect('stored 3 quiet typed', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedLineError_Ok()
    // CLAIM: The test types error into a row of the other part, which has DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 ok', 'QMOD(error) QMOD(error)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(error)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedLineTestField_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'QMOD(testfield)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedHostError_Ok()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.OK().Invoke();
        ObserveSaves('2 ok');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 ok', 'MOD(error,K1) MOD(error,K1)');
        Observer.Expect('stored 2 ok', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedHostError_QuietSetValue()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then SetValue on the other part, which has DelayedInsert, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('2 quiet setvalue');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('log 2 quiet setvalue', 'MOD(error,K1)');
        Observer.Expect('stored 2 quiet setvalue', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedHostError_HostKeyOther()
    // CLAIM: The test types error into Note of a host with DelayedInsert, then GoToKey of the host to another row, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('error');
        ObserveSaves('1 note');
        Observer.Observe('2 host key other', Format(P.GoToKey('H2')));
        ObserveSaves('2 host key other');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 host key other', 'No');
        Observer.Expect('log 2 host key other', 'MOD(error,K1) MOD(error,K1)');
        Observer.Expect('stored 2 host key other', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(error,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DelayedHostTestField_LinesLast()
    // CLAIM: The test types testfield into Note of a host with DelayedInsert, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF DelayedCard Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Note.SetValue('testfield');
        ObserveSaves('1 note');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 note', '');
        Observer.Expect('stored 1 note', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'MOD(testfield,K1)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 close', 'MOD(testfield,K1)');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Next on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(error)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietNext_TypedAgain()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietLast_TypedAgain()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Last on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('3 quiet last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet last', 'Yes');
        Observer.Expect('log 3 quiet last', '');
        Observer.Expect('stored 3 quiet last', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_LinesLast_QuietFirst_TypedAgain()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then First on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet first', Format(P.Quiet.First()));
        ObserveSaves('4 quiet first');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet first', 'No');
        Observer.Expect('log 4 quiet first', '');
        Observer.Expect('stored 4 quiet first', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietNext()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineVeto_LinesLast_QuietNext_Typed()
    // CLAIM: The test types veto into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(veto)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'Yes');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Next on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.Close();
        ObserveSaves('3 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(error)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 close', '');
        Observer.Expect('stored 3 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 close', '');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietNext_TypedAgain()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietLast_TypedAgain()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Last on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('3 quiet last');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet last', 'Yes');
        Observer.Expect('log 3 quiet last', '');
        Observer.Expect('stored 3 quiet last', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_LinesLast_QuietFirst_TypedAgain()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then First on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet first', Format(P.Quiet.First()));
        ObserveSaves('4 quiet first');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet first', 'No');
        Observer.Expect('log 4 quiet first', '');
        Observer.Expect('stored 4 quiet first', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietNext()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineVeto_LinesLast_QuietNext_Typed()
    // CLAIM: The test types veto into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then the test types fine into a row of the other part, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(veto)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'Yes');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietKeyOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('2 quiet key');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet key', 'No');
        Observer.Expect('log 2 quiet key', 'QMOD(error)');
        Observer.Expect('stored 2 quiet key', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFindNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then FindNextField on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet find next', Format(P.Quiet.FindNextField(P.Quiet.Descr, 'quiet')));
        ObserveSaves('2 quiet find next');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet find next', 'No');
        Observer.Expect('log 2 quiet find next', 'QMOD(error)');
        Observer.Expect('stored 2 quiet find next', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietKeyOwn()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its first row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 10000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'Yes');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietKeyOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietKeyMissing_Statement()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to a row that does not exist, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', GoToQuietCard(P));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'TestRowNotFound');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietRecordOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToRecord of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
        QuietRow: Record "PGF Quiet Row";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        QuietRow.Get('H1', 20000);
        Observer.Observe('3 quiet record', Format(P.Quiet.GoToRecord(QuietRow)));
        ObserveSaves('3 quiet record');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet record', 'No');
        Observer.Expect('log 3 quiet record', '');
        Observer.Expect('stored 3 quiet record', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFindPrevious()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then FindPreviousField on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet find previous', Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'quiet')));
        ObserveSaves('3 quiet find previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet find previous', 'No');
        Observer.Expect('log 3 quiet find previous', '');
        Observer.Expect('stored 3 quiet find previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietKeyOther()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', 'QMOD(testfield)');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'testfield');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineNoError_QuietPrevious()
    // CLAIM: The test types ok into a row of the other part, which has two rows, then Previous on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('2 quiet previous');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet previous', 'No');
        Observer.Expect('log 2 quiet previous', '');
        Observer.Expect('stored 2 quiet previous', 'n1:K1');
        Observer.Expect('3 quiet row', 'x');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineNoError_QuietKeyOwn()
    // CLAIM: The test types ok into a row of the other part, which has two rows, then GoToKey of the other part to its first row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet key', Format(P.Quiet.GoToKey('H1', 10000)));
        ObserveSaves('2 quiet key');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet key', 'Yes');
        Observer.Expect('log 2 quiet key', '');
        Observer.Expect('stored 2 quiet key', 'n1:K1');
        Observer.Expect('3 quiet row', 'x');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineVeto_QuietPrevious()
    // CLAIM: The test types veto into a row of the other part, which has two rows, then Previous on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('2 quiet previous');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet previous', 'No');
        Observer.Expect('log 2 quiet previous', '');
        Observer.Expect('stored 2 quiet previous', 'n1:K1');
        Observer.Expect('3 quiet row', 'veto');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_QuietKeyOwn()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 quiet key', 'Yes');
        Observer.Expect('log 3 quiet key', 'QMOD(error)');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_QuietPrevious()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then Previous on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('3 quiet previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 quiet previous', 'No');
        Observer.Expect('log 3 quiet previous', 'QMOD(error)');
        Observer.Expect('stored 3 quiet previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_LinesLast_QuietKeyOther()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then GoToKey of the other part to its first row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet key', Format(P.Quiet.GoToKey('H1', 10000)));
        ObserveSaves('4 quiet key');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet key', 'No');
        Observer.Expect('log 4 quiet key', '');
        Observer.Expect('stored 4 quiet key', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OneLine_LineError_QuietLast_QuietKeyMissing()
    // CLAIM: The test types error into a row of the other part, then Last on the other part, then GoToKey of the other part to a row that does not exist, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 99)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', '');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 close', 'QMOD(error)');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OneLine_LineNoError_QuietLast_QuietPrevious()
    // CLAIM: The test types ok into a row of the other part, then Last on the other part, then Previous on the other part, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('3 quiet previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', '');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet previous', 'No');
        Observer.Expect('log 3 quiet previous', '');
        Observer.Expect('stored 3 quiet previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'x');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietKeyOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('2 quiet key');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet key', 'No');
        Observer.Expect('log 2 quiet key', 'QMOD(error)');
        Observer.Expect('stored 2 quiet key', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFindNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then FindNextField on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet find next', Format(P.Quiet.FindNextField(P.Quiet.Descr, 'quiet')));
        ObserveSaves('2 quiet find next');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet find next', 'No');
        Observer.Expect('log 2 quiet find next', 'QMOD(error)');
        Observer.Expect('stored 2 quiet find next', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietKeyOwn()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its first row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 10000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'Yes');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietKeyOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietKeyMissing_Statement()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to a row that does not exist, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', GoToQuietDocument(P));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'TestRowNotFound');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietRecordOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToRecord of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
        QuietRow: Record "PGF Quiet Row";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        QuietRow.Get('H1', 20000);
        Observer.Observe('3 quiet record', Format(P.Quiet.GoToRecord(QuietRow)));
        ObserveSaves('3 quiet record');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet record', 'No');
        Observer.Expect('log 3 quiet record', '');
        Observer.Expect('stored 3 quiet record', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFindPrevious()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then FindPreviousField on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet find previous', Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'quiet')));
        ObserveSaves('3 quiet find previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet find previous', 'No');
        Observer.Expect('log 3 quiet find previous', '');
        Observer.Expect('stored 3 quiet find previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietKeyOther()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(testfield)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', 'QMOD(testfield)');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'testfield');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineNoError_QuietPrevious()
    // CLAIM: The test types ok into a row of the other part, which has two rows, then Previous on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('2 quiet previous');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet previous', 'No');
        Observer.Expect('log 2 quiet previous', '');
        Observer.Expect('stored 2 quiet previous', 'n1:K1');
        Observer.Expect('3 quiet row', 'x');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineNoError_QuietKeyOwn()
    // CLAIM: The test types ok into a row of the other part, which has two rows, then GoToKey of the other part to its first row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet key', Format(P.Quiet.GoToKey('H1', 10000)));
        ObserveSaves('2 quiet key');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet key', 'Yes');
        Observer.Expect('log 2 quiet key', '');
        Observer.Expect('stored 2 quiet key', 'n1:K1');
        Observer.Expect('3 quiet row', 'x');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineVeto_QuietPrevious()
    // CLAIM: The test types veto into a row of the other part, which has two rows, then Previous on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('veto');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('2 quiet previous');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet previous', 'No');
        Observer.Expect('log 2 quiet previous', '');
        Observer.Expect('stored 2 quiet previous', 'n1:K1');
        Observer.Expect('3 quiet row', 'veto');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_QuietKeyOwn()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 quiet key', 'Yes');
        Observer.Expect('log 3 quiet key', 'QMOD(error)');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_QuietPrevious()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then Previous on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('3 quiet previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 quiet previous', 'No');
        Observer.Expect('log 3 quiet previous', 'QMOD(error)');
        Observer.Expect('stored 3 quiet previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_LinesLast_QuietKeyOther()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then GoToKey of the other part to its first row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet key', Format(P.Quiet.GoToKey('H1', 10000)));
        ObserveSaves('4 quiet key');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet key', 'No');
        Observer.Expect('log 4 quiet key', '');
        Observer.Expect('stored 4 quiet key', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OneLine_LineError_QuietLast_QuietKeyMissing()
    // CLAIM: The test types error into a row of the other part, then Last on the other part, then GoToKey of the other part to a row that does not exist, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 99)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', '');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 close', 'QMOD(error)');
        Observer.Expect('stored 5 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OneLine_LineNoError_QuietLast_QuietPrevious()
    // CLAIM: The test types ok into a row of the other part, then Last on the other part, then Previous on the other part, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet previous', Format(P.Quiet.Previous()));
        ObserveSaves('3 quiet previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', '');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet previous', 'No');
        Observer.Expect('log 3 quiet previous', '');
        Observer.Expect('stored 3 quiet previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'x');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 close', '');
        Observer.Expect('stored 5 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFindNext_Statement()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then FindNextField on the other part for a value no row has, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.FindNextField(P.Quiet.Descr, 'none');
        ObserveSaves('3 quiet find next');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet find next', '');
        Observer.Expect('stored 3 quiet find next', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFindNext_Statement()
    // CLAIM: The test types error into a row of the other part, which has two rows, then FindNextField on the other part for a value no row has, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Quiet.FindNextField(P.Quiet.Descr, 'none');
        ObserveSaves('2 quiet find next');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 quiet find next', 'QMOD(error)');
        Observer.Expect('stored 2 quiet find next', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_QuietFindPrevious_Statement()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then FindPreviousField on the other part for a value no row has, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
        ObserveSaves('3 quiet find previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 quiet find previous', 'QMOD(error)');
        Observer.Expect('stored 3 quiet find previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietLast()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', 'QMOD(error)');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineNoError_QuietFirst()
    // CLAIM: The test types ok into a row of the other part, which has two rows, then First on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet first', Format(P.Quiet.First()));
        ObserveSaves('2 quiet first');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet first', 'Yes');
        Observer.Expect('log 2 quiet first', '');
        Observer.Expect('stored 2 quiet first', 'n1:K1');
        Observer.Expect('3 quiet row', 'x');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a filter of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('3 quiet filter');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet filter', '');
        Observer.Expect('stored 3 quiet filter', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFilterOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then a filter of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('2 quiet filter');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 quiet filter', 'QMOD(error)');
        Observer.Expect('stored 2 quiet filter', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietFilterOther()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then a filter of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('2 quiet filter');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 quiet filter', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet filter', 'n1:K1');
        Observer.Expect('3 quiet row', 'testfield');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietAscending()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a descending order of the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.Ascending(false);
        ObserveSaves('3 quiet ascending');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet ascending', '');
        Observer.Expect('stored 3 quiet ascending', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietSortKey()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then another key of the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetCurrentKey("Line No.");
        ObserveSaves('3 quiet sort key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet sort key', '');
        Observer.Expect('stored 3 quiet sort key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineError_LinesLast_QuietNext()
    // CLAIM: Next on the other part, which has three rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then Next on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        AddQuietRow(30000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('4 quiet next');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet next', 'No');
        Observer.Expect('log 4 quiet next', '');
        Observer.Expect('stored 4 quiet next', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineError_LinesLast_QuietLast()
    // CLAIM: Next on the other part, which has three rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then Last on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        AddQuietRow(30000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineError_LinesLast_QuietFirst()
    // CLAIM: Next on the other part, which has three rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then First on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        AddQuietRow(30000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet first', Format(P.Quiet.First()));
        ObserveSaves('4 quiet first');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet first', 'No');
        Observer.Expect('log 4 quiet first', '');
        Observer.Expect('stored 4 quiet first', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Card_PageRun_LineError_LinesLast_QuietNext_Handler')]
    procedure Card_PageRun_LineError_LinesLast_QuietNext()
    // CLAIM: In the handler of a page that Page.Run opened, the test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Card Save Host", HostRow);
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Card_PageRun_LineError_LinesLast_QuietNext_Handler(var P: TestPage "PGF Card Save Host")
    begin
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
    end;

    [Test]
    [HandlerFunctions('Card_PageRun_LineError_QuietLast_Handler')]
    procedure Card_PageRun_LineError_QuietLast()
    // CLAIM: In the handler of a page that Page.Run opened, the test types error into a row of the other part, which has two rows, then Last on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Card Save Host", HostRow);
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', 'QMOD(error)');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Card_PageRun_LineError_QuietLast_Handler(var P: TestPage "PGF Card Save Host")
    begin
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
    end;

    [Test]
    [HandlerFunctions('Card_PageRun_LineError_LinesLast_QuietKeyOther_Handler')]
    procedure Card_PageRun_LineError_LinesLast_QuietKeyOther()
    // CLAIM: In the handler of a page that Page.Run opened, the test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Card Save Host", HostRow);
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Card_PageRun_LineError_LinesLast_QuietKeyOther_Handler(var P: TestPage "PGF Card Save Host")
    begin
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
    end;

    [Test]
    [HandlerFunctions('Card_PageRun_SecondLineError_LinesLast_QuietFirst_Handler')]
    procedure Card_PageRun_SecondLineError_LinesLast_QuietFirst()
    // CLAIM: In the handler of a page that Page.Run opened, Next on the other part, which has two rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then First on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Card Save Host", HostRow);
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet first', 'No');
        Observer.Expect('log 4 quiet first', '');
        Observer.Expect('stored 4 quiet first', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Card_PageRun_SecondLineError_LinesLast_QuietFirst_Handler(var P: TestPage "PGF Card Save Host")
    begin
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet first', Format(P.Quiet.First()));
        ObserveSaves('4 quiet first');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_TypeNote_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Next on the other part, then the test types ok into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.Note.SetValue('ok');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 note', 'QMOD(testfield)');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', 'MOD(ok,K1)');
        Observer.Expect('stored 4 lines last', 'ok:K1');
        Observer.Expect('log 5 close', 'QMOD(testfield)');
        Observer.Expect('stored 5 close', 'ok:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_TypeNote_TypedAgain_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Next on the other part, then the test types ok into Note, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.Note.SetValue('ok');
        ObserveSaves('3 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 note', 'QMOD(testfield)');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('log 4 quiet typed', 'MOD(ok,K1)');
        Observer.Expect('stored 4 quiet typed', 'ok:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'ok:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'ok:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_Ok()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Next on the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 ok', 'QMOD(testfield) QMOD(testfield)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietKeyOther_TypeNote_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then GoToKey of the other part to its second row, then the test types ok into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('2 quiet key');
        P.Note.SetValue('ok');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet key', 'No');
        Observer.Expect('log 2 quiet key', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet key', 'n1:K1');
        Observer.Expect('log 3 note', 'QMOD(testfield)');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', 'MOD(ok,K1)');
        Observer.Expect('stored 4 lines last', 'ok:K1');
        Observer.Expect('log 5 close', 'QMOD(testfield)');
        Observer.Expect('stored 5 close', 'ok:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterOther_QuietNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a filter of the other part to its second row, then Next on the other part, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('3 quiet filter');
        Observer.Observe('4 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('4 quiet next');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet filter', '');
        Observer.Expect('stored 3 quiet filter', 'n1:K1');
        Observer.Expect('4 quiet next', 'No');
        Observer.Expect('log 4 quiet next', '');
        Observer.Expect('stored 4 quiet next', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterOwn_QuietLast()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a filter of the other part to its first row, then Last on the other part, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Card Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetFilter("Line No.", '10000');
        ObserveSaves('3 quiet filter');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet filter', '');
        Observer.Expect('stored 3 quiet filter', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFindNext_Statement()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then FindNextField on the other part for a value no row has, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.FindNextField(P.Quiet.Descr, 'none');
        ObserveSaves('3 quiet find next');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet find next', '');
        Observer.Expect('stored 3 quiet find next', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFindNext_Statement()
    // CLAIM: The test types error into a row of the other part, which has two rows, then FindNextField on the other part for a value no row has, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Quiet.FindNextField(P.Quiet.Descr, 'none');
        ObserveSaves('2 quiet find next');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 quiet find next', 'QMOD(error)');
        Observer.Expect('stored 2 quiet find next', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_QuietFindPrevious_Statement()
    // CLAIM: Next on the other part, which has two rows, then the test types error into a row of the other part, then FindPreviousField on the other part for a value no row has, as a statement, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
        ObserveSaves('3 quiet find previous');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('log 3 quiet find previous', 'QMOD(error)');
        Observer.Expect('stored 3 quiet find previous', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietLast()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', 'QMOD(error)');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineNoError_QuietFirst()
    // CLAIM: The test types ok into a row of the other part, which has two rows, then First on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet first', Format(P.Quiet.First()));
        ObserveSaves('2 quiet first');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet first', 'Yes');
        Observer.Expect('log 2 quiet first', '');
        Observer.Expect('stored 2 quiet first', 'n1:K1');
        Observer.Expect('3 quiet row', 'x');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a filter of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('3 quiet filter');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet filter', '');
        Observer.Expect('stored 3 quiet filter', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFilterOther()
    // CLAIM: The test types error into a row of the other part, which has two rows, then a filter of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('2 quiet filter');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 quiet filter', 'QMOD(error)');
        Observer.Expect('stored 2 quiet filter', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietFilterOther()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then a filter of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('2 quiet filter');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('log 2 quiet filter', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet filter', 'n1:K1');
        Observer.Expect('3 quiet row', 'testfield');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietAscending()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a descending order of the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.Ascending(false);
        ObserveSaves('3 quiet ascending');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet ascending', '');
        Observer.Expect('stored 3 quiet ascending', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietSortKey()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then another key of the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetCurrentKey("Line No.");
        ObserveSaves('3 quiet sort key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet sort key', '');
        Observer.Expect('stored 3 quiet sort key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineError_LinesLast_QuietNext()
    // CLAIM: Next on the other part, which has three rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then Next on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        AddQuietRow(30000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('4 quiet next');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet next', 'No');
        Observer.Expect('log 4 quiet next', '');
        Observer.Expect('stored 4 quiet next', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineError_LinesLast_QuietLast()
    // CLAIM: Next on the other part, which has three rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then Last on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        AddQuietRow(30000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineError_LinesLast_QuietFirst()
    // CLAIM: Next on the other part, which has three rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then First on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        AddQuietRow(30000);
        P.OpenEdit();
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet first', Format(P.Quiet.First()));
        ObserveSaves('4 quiet first');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet first', 'No');
        Observer.Expect('log 4 quiet first', '');
        Observer.Expect('stored 4 quiet first', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Document_PageRun_LineError_LinesLast_QuietNext_Handler')]
    procedure Document_PageRun_LineError_LinesLast_QuietNext()
    // CLAIM: In the handler of a page that Page.Run opened, the test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then Next on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Document Save Host", HostRow);
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet next', 'No');
        Observer.Expect('log 3 quiet next', '');
        Observer.Expect('stored 3 quiet next', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Document_PageRun_LineError_LinesLast_QuietNext_Handler(var P: TestPage "PGF Document Save Host")
    begin
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('3 quiet next');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
    end;

    [Test]
    [HandlerFunctions('Document_PageRun_LineError_QuietLast_Handler')]
    procedure Document_PageRun_LineError_QuietLast()
    // CLAIM: In the handler of a page that Page.Run opened, the test types error into a row of the other part, which has two rows, then Last on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Document Save Host", HostRow);
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet last', 'Yes');
        Observer.Expect('log 2 quiet last', 'QMOD(error)');
        Observer.Expect('stored 2 quiet last', 'n1:K1');
        Observer.Expect('3 quiet row', 'error');
        Observer.Expect('log 3 quiet row', '');
        Observer.Expect('stored 3 quiet row', 'n1:K1');
        Observer.Expect('log 4 quiet typed', '');
        Observer.Expect('stored 4 quiet typed', 'n1:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Document_PageRun_LineError_QuietLast_Handler(var P: TestPage "PGF Document Save Host")
    begin
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('2 quiet last');
        Observer.Observe('3 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('3 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
    end;

    [Test]
    [HandlerFunctions('Document_PageRun_LineError_LinesLast_QuietKeyOther_Handler')]
    procedure Document_PageRun_LineError_LinesLast_QuietKeyOther()
    // CLAIM: In the handler of a page that Page.Run opened, the test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then GoToKey of the other part to its second row, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Document Save Host", HostRow);
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('3 quiet key', 'No');
        Observer.Expect('log 3 quiet key', '');
        Observer.Expect('stored 3 quiet key', 'n1:K1');
        Observer.Expect('4 quiet row', 'error');
        Observer.Expect('log 4 quiet row', '');
        Observer.Expect('stored 4 quiet row', 'n1:K1');
        Observer.Expect('log 5 quiet typed', '');
        Observer.Expect('stored 5 quiet typed', 'n1:K1');
        Observer.Expect('6 lines last', 'No');
        Observer.Expect('log 6 lines last', '');
        Observer.Expect('stored 6 lines last', 'n1:K1');
        Observer.Expect('log 7 close', '');
        Observer.Expect('stored 7 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Document_PageRun_LineError_LinesLast_QuietKeyOther_Handler(var P: TestPage "PGF Document Save Host")
    begin
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        Observer.Observe('3 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('3 quiet key');
        Observer.Observe('4 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('4 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('5 quiet typed');
        Observer.Observe('6 lines last', Format(P.Lines.Last()));
        ObserveSaves('6 lines last');
        P.Close();
        ObserveSaves('7 close');
    end;

    [Test]
    [HandlerFunctions('Document_PageRun_SecondLineError_LinesLast_QuietFirst_Handler')]
    procedure Document_PageRun_SecondLineError_LinesLast_QuietFirst()
    // CLAIM: In the handler of a page that Page.Run opened, Next on the other part, which has two rows, then the test types error into a row of the other part, then Last on the part with the refused link value, then First on the other part, then its value is read, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        HostRow: Record "PGF Host Row";
    begin
        Initialize();
        AddQuietRow(20000);
        HostRow.Get('H1');
        Page.Run(Page::"PGF Document Save Host", HostRow);
        Observer.Expect('1 quiet next', 'Yes');
        Observer.Expect('log 1 quiet next', '');
        Observer.Expect('stored 1 quiet next', 'n1:K1');
        Observer.Expect('log 2 quiet typed', '');
        Observer.Expect('stored 2 quiet typed', 'n1:K1');
        Observer.Expect('3 lines last', 'No');
        Observer.Expect('log 3 lines last', 'QMOD(error)');
        Observer.Expect('stored 3 lines last', 'n1:K1');
        Observer.Expect('4 quiet first', 'No');
        Observer.Expect('log 4 quiet first', '');
        Observer.Expect('stored 4 quiet first', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 quiet typed', '');
        Observer.Expect('stored 6 quiet typed', 'n1:K1');
        Observer.Expect('7 lines last', 'No');
        Observer.Expect('log 7 lines last', '');
        Observer.Expect('stored 7 lines last', 'n1:K1');
        Observer.Expect('log 8 close', '');
        Observer.Expect('stored 8 close', 'n1:K1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure Document_PageRun_SecondLineError_LinesLast_QuietFirst_Handler(var P: TestPage "PGF Document Save Host")
    begin
        Observer.Observe('1 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('1 quiet next');
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('2 quiet typed');
        Observer.Observe('3 lines last', Format(P.Lines.Last()));
        ObserveSaves('3 lines last');
        Observer.Observe('4 quiet first', Format(P.Quiet.First()));
        ObserveSaves('4 quiet first');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('6 quiet typed');
        Observer.Observe('7 lines last', Format(P.Lines.Last()));
        ObserveSaves('7 lines last');
        P.Close();
        ObserveSaves('8 close');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_TypeNote_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Next on the other part, then the test types ok into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.Note.SetValue('ok');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 note', 'QMOD(testfield)');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', 'MOD(ok,K1)');
        Observer.Expect('stored 4 lines last', 'ok:K1');
        Observer.Expect('log 5 close', 'QMOD(testfield)');
        Observer.Expect('stored 5 close', 'ok:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_TypeNote_TypedAgain_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Next on the other part, then the test types ok into Note, then the test types fine into a row of the other part, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.Note.SetValue('ok');
        ObserveSaves('3 note');
        P.Quiet.Descr.SetValue('x');
        ObserveSaves('4 quiet typed');
        Observer.Observe('5 lines last', Format(P.Lines.Last()));
        ObserveSaves('5 lines last');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 note', 'QMOD(testfield)');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('log 4 quiet typed', 'MOD(ok,K1)');
        Observer.Expect('stored 4 quiet typed', 'ok:K1');
        Observer.Expect('5 lines last', 'No');
        Observer.Expect('log 5 lines last', '');
        Observer.Expect('stored 5 lines last', 'ok:K1 x');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'ok:K1 x');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_Ok()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then Next on the other part, then OK, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('2 quiet next');
        P.OK().Invoke();
        ObserveSaves('3 ok');
        P.Close();
        ObserveSaves('4 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet next', 'No');
        Observer.Expect('log 2 quiet next', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet next', 'n1:K1');
        Observer.Expect('log 3 ok', 'QMOD(testfield) QMOD(testfield)');
        Observer.Expect('stored 3 ok', 'n1:K1');
        Observer.Expect('log 4 close', 'QMOD(testfield)');
        Observer.Expect('stored 4 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietKeyOther_TypeNote_LinesLast()
    // CLAIM: The test types testfield into a row of the other part, which has two rows, then GoToKey of the other part to its second row, then the test types ok into Note, then Last on the part with the refused link value, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('testfield');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 quiet key', Format(P.Quiet.GoToKey('H1', 20000)));
        ObserveSaves('2 quiet key');
        P.Note.SetValue('ok');
        ObserveSaves('3 note');
        Observer.Observe('4 lines last', Format(P.Lines.Last()));
        ObserveSaves('4 lines last');
        P.Close();
        ObserveSaves('5 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 quiet key', 'No');
        Observer.Expect('log 2 quiet key', 'QMOD(testfield)');
        Observer.Expect('stored 2 quiet key', 'n1:K1');
        Observer.Expect('log 3 note', 'QMOD(testfield)');
        Observer.Expect('stored 3 note', 'n1:K1');
        Observer.Expect('4 lines last', 'No');
        Observer.Expect('log 4 lines last', 'MOD(ok,K1)');
        Observer.Expect('stored 4 lines last', 'ok:K1');
        Observer.Expect('log 5 close', 'QMOD(testfield)');
        Observer.Expect('stored 5 close', 'ok:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterOther_QuietNext()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a filter of the other part to its second row, then Next on the other part, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetFilter("Line No.", '20000');
        ObserveSaves('3 quiet filter');
        Observer.Observe('4 quiet next', Format(P.Quiet.Next()));
        ObserveSaves('4 quiet next');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet filter', '');
        Observer.Expect('stored 3 quiet filter', 'n1:K1');
        Observer.Expect('4 quiet next', 'No');
        Observer.Expect('log 4 quiet next', '');
        Observer.Expect('stored 4 quiet next', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterOwn_QuietLast()
    // CLAIM: The test types error into a row of the other part, which has two rows, then Last on the part with the refused link value, then a filter of the other part to its first row, then Last on the other part, then its value is read, then Close: the save of the typed row runs at the steps whose log is not empty and no error of it reaches the test.
    var
        P: TestPage "PGF Document Save Host";
    begin
        Initialize();
        AddQuietRow(20000);
        P.OpenEdit();
        P.Quiet.Descr.SetValue('error');
        ObserveSaves('1 quiet typed');
        Observer.Observe('2 lines last', Format(P.Lines.Last()));
        ObserveSaves('2 lines last');
        P.Quiet.Filter.SetFilter("Line No.", '10000');
        ObserveSaves('3 quiet filter');
        Observer.Observe('4 quiet last', Format(P.Quiet.Last()));
        ObserveSaves('4 quiet last');
        Observer.Observe('5 quiet row', P.Quiet.Descr.Value());
        ObserveSaves('5 quiet row');
        P.Close();
        ObserveSaves('6 close');
        Observer.Expect('log 1 quiet typed', '');
        Observer.Expect('stored 1 quiet typed', 'n1:K1');
        Observer.Expect('2 lines last', 'No');
        Observer.Expect('log 2 lines last', 'QMOD(error)');
        Observer.Expect('stored 2 lines last', 'n1:K1');
        Observer.Expect('log 3 quiet filter', '');
        Observer.Expect('stored 3 quiet filter', 'n1:K1');
        Observer.Expect('4 quiet last', 'Yes');
        Observer.Expect('log 4 quiet last', '');
        Observer.Expect('stored 4 quiet last', 'n1:K1');
        Observer.Expect('5 quiet row', 'error');
        Observer.Expect('log 5 quiet row', '');
        Observer.Expect('stored 5 quiet row', 'n1:K1');
        Observer.Expect('log 6 close', '');
        Observer.Expect('stored 6 close', 'n1:K1');
        Observer.Verify();
    end;

    local procedure GoToQuietCard(var P: TestPage "PGF Card Save Host"): Text
    begin
        if TryGoToQuietCard(P) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGoToQuietCard(var P: TestPage "PGF Card Save Host")
    begin
        P.Quiet.GoToKey('H1', 99);
    end;

    local procedure GoToCard(var P: TestPage "PGF Card Save Host"; ByRecord: Boolean): Text
    begin
        if TryGoToCard(P, ByRecord) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGoToCard(var P: TestPage "PGF Card Save Host"; ByRecord: Boolean)
    var
        HostRow: Record "PGF Host Row";
    begin
        HostRow.Get('H2');
        if ByRecord then
            P.GoToRecord(HostRow)
        else
            P.GoToKey('H2');
    end;

    local procedure ReopenCard(var P: TestPage "PGF Card Save Host"): Text
    begin
        if TryReopenCard(P) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryReopenCard(var P: TestPage "PGF Card Save Host")
    begin
        P.OpenEdit();
    end;

    local procedure WriteCardLines(var P: TestPage "PGF Card Save Host"; Assign: Boolean): Text
    begin
        if TryWriteCardLines(P, Assign) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryWriteCardLines(var P: TestPage "PGF Card Save Host"; Assign: Boolean)
    begin
        if Assign then
            P.Lines.Descr.Value := 'x'
        else
            P.Lines.Descr.SetValue('x');
    end;

    local procedure GoToQuietDocument(var P: TestPage "PGF Document Save Host"): Text
    begin
        if TryGoToQuietDocument(P) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGoToQuietDocument(var P: TestPage "PGF Document Save Host")
    begin
        P.Quiet.GoToKey('H1', 99);
    end;

    local procedure GoToDocument(var P: TestPage "PGF Document Save Host"; ByRecord: Boolean): Text
    begin
        if TryGoToDocument(P, ByRecord) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGoToDocument(var P: TestPage "PGF Document Save Host"; ByRecord: Boolean)
    var
        HostRow: Record "PGF Host Row";
    begin
        HostRow.Get('H2');
        if ByRecord then
            P.GoToRecord(HostRow)
        else
            P.GoToKey('H2');
    end;

    local procedure ReopenDocument(var P: TestPage "PGF Document Save Host"): Text
    begin
        if TryReopenDocument(P) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryReopenDocument(var P: TestPage "PGF Document Save Host")
    begin
        P.OpenEdit();
    end;

    local procedure WriteDocumentLines(var P: TestPage "PGF Document Save Host"; Assign: Boolean): Text
    begin
        if TryWriteDocumentLines(P, Assign) then
            exit('done');
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryWriteDocumentLines(var P: TestPage "PGF Document Save Host"; Assign: Boolean)
    begin
        if Assign then
            P.Lines.Descr.Value := 'x'
        else
            P.Lines.Descr.SetValue('x');
    end;

    local procedure ObserveSaves(StepName: Text)
    var
        HostRow: Record "PGF Host Row";
        QuietRow: Record "PGF Quiet Row";
        Stored: Text;
    begin
        Observer.Observe('log ' + StepName, SaveLog.Take());
        HostRow.Get('H1');
        Stored := HostRow.Note + ':' + HostRow.Kind;
        if HostRow.Get('H9') then
            Stored += ' H9';
        QuietRow.SetRange(Descr, 'x');
        if not QuietRow.IsEmpty() then
            Stored += ' x';
        Observer.Observe('stored ' + StepName, Stored);
    end;

    local procedure AddQuietRow(LineNo: Integer)
    var
        QuietRow: Record "PGF Quiet Row";
    begin
        QuietRow."Head Code" := 'H1';
        QuietRow."Line No." := LineNo;
        QuietRow.Descr := 'quiet';
        QuietRow.Insert();
        Commit();
    end;

    local procedure Initialize()
    var
        HostRow: Record "PGF Host Row";
        LinkRow: Record "PGF Link Row";
        QuietRow: Record "PGF Quiet Row";
        LinkLog: Codeunit "PGF Link Log";
        i: Integer;
    begin
        Observer.Discard();
        HostRow.DeleteAll();
        LinkRow.DeleteAll();
        QuietRow.DeleteAll();
        for i := 1 to 2 do begin
            HostRow."Code" := 'H' + Format(i);
            HostRow.Note := 'n1';
            HostRow.Kind := 'K1';
            HostRow.Insert();
        end;
        QuietRow."Head Code" := 'H1';
        QuietRow."Line No." := 10000;
        QuietRow.Descr := 'quiet';
        QuietRow.Insert();
        Commit();
        LinkLog.Reset('all');
        SaveLog.Reset();
    end;
}

// local object: its OnModifyRecord, which fails, is under test.
page 56289 "PGF Card Save Host"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Quiet Save Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SomeAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    SaveLog.RunAction();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.Save(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: its OnModifyRecord, which fails, is under test.
page 56293 "PGF Quiet Save Part"
{
    PageType = ListPart;
    SourceTable = "PGF Quiet Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LineAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    SaveLog.RunAction();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.SaveLine(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: its OnModifyRecord, which fails, and DelayedInsert are under test.
page 56294 "PGF Delayed Save Part"
{
    PageType = ListPart;
    SourceTable = "PGF Quiet Row";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.SaveLine(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: its OnModifyRecord, which fails, is under test.
page 56290 "PGF Document Save Host"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Quiet Save Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SomeAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    SaveLog.RunAction();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.Save(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: its OnModifyRecord, which fails, is under test.
page 56295 "PGF Delayed Save Host"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Delayed Save Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.Save(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: its OnModifyRecord, which fails, is under test.
page 56296 "PGF DelayedHost Save Host"
{
    PageType = Document;
    DelayedInsert = true;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Quiet Save Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.Save(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: its OnModifyRecord, which fails, is under test.
page 56297 "PGF DelayedCard Save Host"
{
    PageType = Card;
    DelayedInsert = true;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Delayed Save Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedInTest := SaveLog.CurrentTest();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(SaveLog.Save(OpenedInTest, Rec));
    end;

    var
        SaveLog: Codeunit "PGF Host Save Log";
        OpenedInTest: Integer;
}

// local object: it holds what OnModifyRecord of the two hosts ran; the log must outlive the page.
codeunit 56292 "PGF Host Save Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        TestNo: Integer;

    procedure Reset()
    begin
        TestNo += 1;
        Entries := '';
    end;

    procedure CurrentTest(): Integer
    begin
        exit(TestNo);
    end;

    procedure Take() Result: Text
    begin
        Result := Entries.Trim();
        Entries := '';
    end;

    procedure RunAction()
    begin
        Entries += 'ACTION ';
    end;

    // After a Close that left an edit with a TestField error, BC tries to store it again as the next test types into its page.
    // That save belongs to no test: it is not logged and stores nothing.
    procedure Save(OpenedInTest: Integer; var HostRow: Record "PGF Host Row"): Boolean
    var
        OtherRow: Record "PGF Host Row";
    begin
        if OpenedInTest <> TestNo then
            exit(false);
        Entries += 'MOD(' + HostRow.Note + ',' + HostRow.Kind + ') ';
        case HostRow.Note of
            'error':
                Error('The save is refused.');
            'testfield':
                HostRow.TestField(Note, '');
            'fielderror':
                HostRow.FieldError(Note);
            'get':
                OtherRow.Get('NONE');
            'empty':
                Error('');
            'write':
                begin
                    OtherRow."Code" := 'H9';
                    OtherRow.Insert();
                    Error('The save is refused after a write.');
                end;
            'veto':
                exit(false);
        end;
        exit(true);
    end;

    // The value x is the one that the save takes: it is not logged, the stored row shows it.
    procedure SaveLine(OpenedInTest: Integer; var QuietRow: Record "PGF Quiet Row"): Boolean
    var
        OtherRow: Record "PGF Host Row";
    begin
        if OpenedInTest <> TestNo then
            exit(false);
        if QuietRow.Descr = 'x' then
            exit(true);
        Entries += 'QMOD(' + QuietRow.Descr + ') ';
        case QuietRow.Descr of
            'error':
                Error('The line is refused.');
            'testfield':
                QuietRow.TestField(Descr, '');
            'empty':
                Error('');
            'write':
                begin
                    OtherRow."Code" := 'H9';
                    OtherRow.Insert();
                    Error('The line is refused after a write.');
                end;
            'veto':
                exit(false);
        end;
        exit(true);
    end;
}
