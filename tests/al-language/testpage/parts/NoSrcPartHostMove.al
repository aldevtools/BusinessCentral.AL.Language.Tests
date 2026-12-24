// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000), SH Trace (53001); pages in NoSrcPartHostMovePages.al
// Probe (al-runner issue 11548): a test moves a host page whose part has NO SourceTable, the move being the first call after
// the open. al-runner panics there.
// Observe round: every test ends in Observer.Finish(), so it fails by design and its message is the measurement.

codeunit 58860 "LT GKM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Observer: Codeunit "Probe Observer";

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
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
