// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160); own test codeunit 68988. Table 68982, codeunits 68983 and 68984 and
//   pages 68985 and 68986 of TleTempListOpenEdges.al.
// Probe (al-runner issue 12438): a list over a temporary table opened on a later row: Previous() past the top row it
//   holds and Next() onto the bottom row it holds, with 1, 20, 21 and 40 rows left unread past it.
// local object: the pages of TleTempListOpenEdges.al log their own triggers
// BC versions: 27, 28, 29

codeunit 68988 "LT TE Unread Count Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";

    [Test]
    procedure Find_1Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 27 rows and Rec left on row 22, Previous() up to the top row held, then past it with 1 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(27, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_1Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 5, Next() onto the bottom row held with 1 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_20Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 46 rows and Rec left on row 41, Previous() up to the top row held, then past it with 20 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(46, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_20Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 44 rows and Rec left on row 5, Next() onto the bottom row held with 20 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(44, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_21Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 47 rows and Rec left on row 42, Previous() up to the top row held, then past it with 21 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(47, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_21Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 45 rows and Rec left on row 5, Next() onto the bottom row held with 21 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(45, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_40Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 66 rows and Rec left on row 61, Previous() up to the top row held, then past it with 40 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(66, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_40Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 64 rows and Rec left on row 5, Next() onto the bottom row held with 40 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(64, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_1Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 27 rows and Rec left on row 22, Previous() up to the top row held, then past it with 1 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(27, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_1Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 5, Next() onto the bottom row held with 1 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_20Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 46 rows and Rec left on row 41, Previous() up to the top row held, then past it with 20 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(46, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_20Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 44 rows and Rec left on row 5, Next() onto the bottom row held with 20 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(44, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_21Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 47 rows and Rec left on row 42, Previous() up to the top row held, then past it with 21 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(47, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_21Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 45 rows and Rec left on row 5, Next() onto the bottom row held with 21 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_40Above_PreviousAtTheTopRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 66 rows and Rec left on row 61, Previous() up to the top row held, then past it with 40 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(66, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_40Below_NextAtTheBottomRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 64 rows and Rec left on row 5, Next() onto the bottom row held with 40 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(64, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Finish();
    end;


    [TryFunction]
    local procedure TryMoveFind(var P: TestPage "LT TE Find List"; How: Text; var Moved: Boolean)
    begin
        case How of
            'First':
                Moved := P.First();
            'Last':
                Moved := P.Last();
            'Next':
                Moved := P.Next();
            'Previous':
                Moved := P.Previous();
        end;
    end;

    local procedure MoveFind(var P: TestPage "LT TE Find List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMoveFind(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    [TryFunction]
    local procedure TryMovePlain(var P: TestPage "LT TE Plain List"; How: Text; var Moved: Boolean)
    begin
        case How of
            'First':
                Moved := P.First();
            'Last':
                Moved := P.Last();
            'Next':
                Moved := P.Next();
            'Previous':
                Moved := P.Previous();
        end;
    end;

    local procedure MovePlain(var P: TestPage "LT TE Plain List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMovePlain(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    local procedure Initialize(Total: Integer; StandNo: Integer)
    begin
        Observer.Discard();
        Trace.Take();
        Setup.Setup(Total, StandNo);
    end;
}
