// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000), SH Trace (53001); pages in NoSrcPartHostMovePages.al
// Probe (al-runner issue 11548): a test moves a host page over ALT Universal (rows 1 to 3) whose part has NO SourceTable;
// al-runner panics there. Each cell opens the host, optionally touches the part (_AfterRead: reads it; _AfterMark: a host
// action sets its global; _AfterType: the test types into it), moves the host, then reads the part, calls First() and
// Next() on it and invokes a host action that reads its global. _HostSets: the host's OnAfterGetCurrRecord sets the part's
// global, without CurrPage.Update. Hosts: Document, Card, ListPlus; the part in the content area or FactBoxes.
// Result (BC 27.5, 28.5 and 29.0 the same):
//   - GoToKey, GoToRecord, Next and First answer true; GoToKey of a missing key answers false and the host stays on row 1.
//     GoToKey and GoToRecord run the host's row triggers for each row from row 1 up to the target (a missing key: rows 1,
//     2, 3 and then row 1 again), also when the host stands on row 2; First runs them for row 1; Next for the target only.
//   - No move runs a trigger of a sourceless part, touched before or not. OnFindRecord and OnNextRecord of such a part are
//     not logged in any cell.
//   - The part shows the global as of its last refresh: the open's value, or the value an action or a typed value left. A
//     value the host's row trigger sets during the move is not shown; First() on the part reads it.
//   - First() on a sourceless part answers true, Next() false. First() and Next() run its OnAfterGetCurrRecord where it has
//     one, and no other trigger.
//   - Control, a ListPart with a source table (unlinked): the move runs no trigger of it either; First() answers true with
//     no trigger, Next() true and runs OnAfterGetRecord twice and OnAfterGetCurrRecord once.
// Not measured: Previous, Last, OpenNew, a CardPart with a source table, a linked part, List and Worksheet hosts, a modal or
// trapped run, more than one part, OnFindRecord or OnNextRecord that answer false or move, those two triggers outside a
// Document content part.
// BC versions: 27, 28, 29 by CI

codeunit 58860 "LT GKM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Observer: Codeunit "Probe Observer";

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true then true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Key2Rec3()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Row.Get(3);
        Observer.Observe('move2', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move2 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('move2', 'true');
        Observer.Expect('move2 log', 'ha1;hc1;ha2;hc2;ha3;hc3; r3');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha3;ask=;ha3;ha3;hc3; r3 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Next()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_First()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.First(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true then true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Key3First()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(3), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move2', Format(Host.First(), 0, 9));
        Observer.Observe('move2 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2;ha3;hc3; r3');
        Observer.Expect('move2', 'true');
        Observer.Expect('move2 log', 'ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Key1()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(1), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers false and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Key9()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(9), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'false');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2;ha3;hc3;ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true then true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key2Rec3()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Row.Get(3);
        Observer.Observe('move2', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move2 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('move2', 'true');
        Observer.Expect('move2 log', 'ha1;hc1;ha2;hc2;ha3;hc3; r3');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha3;ask=;ha3;ha3;hc3; r3 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Next()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_First()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.First(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true then true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key3First()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(3), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move2', Format(Host.First(), 0, 9));
        Observer.Observe('move2 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2;ha3;hc3; r3');
        Observer.Expect('move2', 'true');
        Observer.Expect('move2 log', 'ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key1()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(1), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers false and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key9()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(9), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'false');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2;ha3;hc3;ha1;hc1; r1');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha1;ask=;ha1;ha1;hc1; r1 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true then true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Key2Rec3()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Row.Get(3);
        Observer.Observe('move2', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move2 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('move2', 'true');
        Observer.Expect('move2 log', 'ha1;hc1;ha2;hc2;ha3;hc3; r3');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha3;ask=open;ha3;ha3;hc3;pc; r3 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Next()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_First()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.First(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1; r1');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha1;ask=open;ha1;ha1;hc1;pc; r1 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true then true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Key3First()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(3), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move2', Format(Host.First(), 0, 9));
        Observer.Observe('move2 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2;ha3;hc3; r3');
        Observer.Expect('move2', 'true');
        Observer.Expect('move2 log', 'ha1;hc1; r1');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha1;ask=open;ha1;ha1;hc1;pc; r1 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Key1()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(1), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1; r1');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha1;ask=open;ha1;ha1;hc1;pc; r1 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers false and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Key9()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(9), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'false');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2;ha3;hc3;ha1;hc1; r1');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha1;ask=open;ha1;ha1;hc1;pc; r1 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont FL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont FL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPC_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont PC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPC_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont PC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLC_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLC_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFC_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont FC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFC_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont FC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocContSL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Cont SL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocContSL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Cont SL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocFactPL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Fact PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocFactPL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Fact PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocFactLL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Fact LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocFactLL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Fact LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocFactLC_View_Key2()
    var
        Host: TestPage "LT GKM Doc Fact LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocFactLC_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Fact LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocFactSL_View_Key2()
    var
        Host: TestPage "LT GKM Doc Fact SL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocFactSL_Edit_Key2()
    var
        Host: TestPage "LT GKM Doc Fact SL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure CardContPL_View_Key2()
    var
        Host: TestPage "LT GKM Card Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure CardContPL_Edit_Key2()
    var
        Host: TestPage "LT GKM Card Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLL_View_Key2()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLL_Edit_Key2()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLC_View_Key2()
    var
        Host: TestPage "LT GKM Card Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLC_Edit_Key2()
    var
        Host: TestPage "LT GKM Card Cont LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure CardFactPL_View_Key2()
    var
        Host: TestPage "LT GKM Card Fact PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure CardFactPL_Edit_Key2()
    var
        Host: TestPage "LT GKM Card Fact PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardFactLL_View_Key2()
    var
        Host: TestPage "LT GKM Card Fact LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardFactLL_Edit_Key2()
    var
        Host: TestPage "LT GKM Card Fact LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardFactLC_View_Key2()
    var
        Host: TestPage "LT GKM Card Fact LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardFactLC_Edit_Key2()
    var
        Host: TestPage "LT GKM Card Fact LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure PlusContPL_View_Key2()
    var
        Host: TestPage "LT GKM Plus Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure PlusContPL_Edit_Key2()
    var
        Host: TestPage "LT GKM Plus Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLL_View_Key2()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLL_Edit_Key2()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLC_View_Key2()
    var
        Host: TestPage "LT GKM Plus Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLC_Edit_Key2()
    var
        Host: TestPage "LT GKM Plus Cont LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure PlusFactPL_View_Key2()
    var
        Host: TestPage "LT GKM Plus Fact PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure PlusFactPL_Edit_Key2()
    var
        Host: TestPage "LT GKM Plus Fact PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusFactLL_View_Key2()
    var
        Host: TestPage "LT GKM Plus Fact LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusFactLL_Edit_Key2()
    var
        Host: TestPage "LT GKM Plus Fact LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusFactLC_View_Key2()
    var
        Host: TestPage "LT GKM Plus Fact LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusFactLC_Edit_Key2()
    var
        Host: TestPage "LT GKM Plus Fact LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLC_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont FL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFC_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont FC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocFactLL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Fact LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocContSL_View_Rec2()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont SL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLC_View_Next()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFL_View_Next()
    var
        Host: TestPage "LT GKM Doc Cont FL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocContSL_View_Next()
    var
        Host: TestPage "LT GKM Doc Cont SL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLL_View_Next()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLL_View_Next()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows '', First() answers true and reads '', Next() answers false.
    [Test]
    procedure DocContPL_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('before', ' ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', ' visible=true ');
        Observer.Expect('first', 'true  ');
        Observer.Expect('next', 'false  ');
        Observer.Expect('ask', 'ha2;ask=;ha2;ha2;hc2; r2 V=');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContPL_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked ');
        Observer.Expect('next', 'false marked ');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked ');
        Observer.Expect('next', 'false marked ');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'typed', First() answers true and reads 'typed', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key2_AfterType()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Sub.V.SetValue('typed');
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('before', ' r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'typed visible=true ');
        Observer.Expect('first', 'true typed ');
        Observer.Expect('next', 'false typed ');
        Observer.Expect('ask', 'ha2;ask=typed;ha2;ha2;hc2; r2 V=typed');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLL_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'open ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContLL_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContLL_Edit_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'typed', First() answers true and reads 'typed', Next() answers false.
    [Test]
    procedure DocContLL_Edit_Key2_AfterType()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Sub.V.SetValue('typed');
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', ' r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'typed visible=true ');
        Observer.Expect('first', 'true typed pc;');
        Observer.Expect('next', 'false typed pc;');
        Observer.Expect('ask', 'ha2;ask=typed;ha2;ha2;hc2;pc; r2 V=typed');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContLC_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'open ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContLC_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContLC_Edit_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'typed', First() answers true and reads 'typed', Next() answers false.
    [Test]
    procedure DocContLC_Edit_Key2_AfterType()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Sub.V.SetValue('typed');
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', ' r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'typed visible=true ');
        Observer.Expect('first', 'true typed pc;');
        Observer.Expect('next', 'false typed pc;');
        Observer.Expect('ask', 'ha2;ask=typed;ha2;ha2;hc2;pc; r2 V=typed');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure CardContLL_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'open ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure CardContLL_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure CardContLL_Edit_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'typed', First() answers true and reads 'typed', Next() answers false.
    [Test]
    procedure CardContLL_Edit_Key2_AfterType()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Sub.V.SetValue('typed');
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', ' r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'typed visible=true ');
        Observer.Expect('first', 'true typed pc;');
        Observer.Expect('next', 'false typed pc;');
        Observer.Expect('ask', 'ha2;ask=typed;ha2;ha2;hc2;pc; r2 V=typed');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure PlusContLL_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'open ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure PlusContLL_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure PlusContLL_Edit_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'typed', First() answers true and reads 'typed', Next() answers false.
    [Test]
    procedure PlusContLL_Edit_Key2_AfterType()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Sub.V.SetValue('typed');
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', ' r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'typed visible=true ');
        Observer.Expect('first', 'true typed pc;');
        Observer.Expect('next', 'false typed pc;');
        Observer.Expect('ask', 'ha2;ask=typed;ha2;ha2;hc2;pc; r2 V=typed');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers false.
    [Test]
    procedure DocContFL_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Doc Cont FL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'open ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open pc;');
        Observer.Expect('next', 'false open pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContFL_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont FL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'open', First() answers true and reads 'open', Next() answers true.
    [Test]
    procedure DocContSL_View_Key2_AfterRead()
    var
        Host: TestPage "LT GKM Doc Cont SL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('before', 'open ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'open visible=true ');
        Observer.Expect('first', 'true open ');
        Observer.Expect('next', 'true open pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=open;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=open');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers true.
    [Test]
    procedure DocContSL_View_Key2_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont SL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pa;pa;pa;pa;pa;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked ');
        Observer.Expect('next', 'true marked pa;pa;pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pa;pa;pa;pa;pa;pa;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContLL_View_Rec2_AfterMark()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'marked', First() answers true and reads 'marked', Next() answers false.
    [Test]
    procedure DocContLL_View_Next_AfterMark()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Host.Mark.Invoke();
        Observer.Observe('before', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('before', 'ha1;ha1;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'marked visible=true ');
        Observer.Expect('first', 'true marked pc;');
        Observer.Expect('next', 'false marked pc;');
        Observer.Expect('ask', 'ha2;ask=marked;ha2;ha2;hc2;pc; r2 V=marked');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContPL_View_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 ');
        Observer.Expect('next', 'false r2 ');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContPL_Edit_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 ');
        Observer.Expect('next', 'false r2 ');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContLL_View_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContLL_Edit_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContLC_View_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContLC_Edit_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont LC";
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocFactLL_View_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Fact LL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocFactLL_Edit_Key2_HostSets()
    var
        Host: TestPage "LT GKM Doc Fact LL";
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure CardContLL_View_Key2_HostSets()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure CardContLL_Edit_Key2_HostSets()
    var
        Host: TestPage "LT GKM Card Cont LL";
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure PlusContLL_View_Key2_HostSets()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure PlusContLL_Edit_Key2_HostSets()
    var
        Host: TestPage "LT GKM Plus Cont LL";
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContLL_View_Rec2_HostSets()
    var
        Row: Record "ALT Universal";
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Row.Get(2);
        Observer.Observe('move1', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContLL_View_Next_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont LL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('move1', Format(Host.Next(), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;po;ha1;hc1;pc; r1');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 pc;');
        Observer.Expect('next', 'false r2 pc;');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2;pc; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: the move answers true and runs no trigger of the part; the part then shows 'r1', First() answers true and reads 'r2', Next() answers false.
    [Test]
    procedure DocContPL_View_Key2_AfterRead_HostSets()
    var
        Host: TestPage "LT GKM Doc Cont PL";
    begin
        Initialize(true);
        Host.OpenView();
        Observer.Observe('open', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('before', Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('move1', Format(Host.GoToKey(2), 0, 9));
        Observer.Observe('move1 log', Log.Take() + ' r' + Host.No.Value);
        Observer.Observe('part', Host.Sub.V.Value + ' visible=' + Format(Host.Sub.V.Visible(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('first', Format(Host.Sub.First(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Observer.Observe('next', Format(Host.Sub.Next(), 0, 9) + ' ' + Host.Sub.V.Value + ' ' + Log.Take());
        Host.Ask.Invoke();
        Observer.Observe('ask', Log.Take() + ' r' + Host.No.Value + ' V=' + Host.Sub.V.Value);
        Host.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'ho;ha1;hc1; r1');
        Observer.Expect('before', 'r1 ');
        Observer.Expect('move1', 'true');
        Observer.Expect('move1 log', 'ha1;hc1;ha2;hc2; r2');
        Observer.Expect('part', 'r1 visible=true ');
        Observer.Expect('first', 'true r2 ');
        Observer.Expect('next', 'false r2 ');
        Observer.Expect('ask', 'ha2;ask=r2;ha2;ha2;hc2; r2 V=r2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Initialize(HostSets: Boolean)
    var
        Row: Record "ALT Universal";
        Number: Integer;
    begin
        Row.DeleteAll();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row.Insert();
        end;
        Log.Reset();
        Log.SetAnswer('Write', HostSets);
        Observer.Discard();
    end;
}
