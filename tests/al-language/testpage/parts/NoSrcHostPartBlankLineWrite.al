// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493, page 67494 (NoSrcHostPartFilterRows.al); page 67409
//
// SetValue on the blank line of a filtered ListPart over a temporary table whose host page has NO source table, opened with
// OpenView (from an al-runner issue, #11997; follows ValueFilter_SetValueOnBlankLine_RowShowsUnderFilter in
// NoSrcHostPartViewBlankLine.al). A host action refills the part and ends in CurrPage.Update(false), a filter SADDLE is set,
// First and Next reach the blank line, and SetValue writes on it. A walk is First and the value shown, then Next and the value
// shown until Next answers No.
// Observe round: every test ends in Probe Observer Finish and fails with the values BC produced.

// local object: a host without a source table, with refills that leave other rows, is the shape under test.
page 67409 "PAG BLW Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT NSPR Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(BuildSaddle)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('SADDLE');
                end;
            }
            action(Build)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE');
                end;
            }
            action(BuildFive)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,BOLT,NUT,SEAT');
                end;
            }
            action(BuildFiveTwoSaddles)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,BOLT,SADDLE,SEAT');
                end;
            }
        }
    }
}

codeunit 67409 "PAG BLW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    begin
        // The only table is the part's temporary source: nothing outlives a test.
        Observer.Discard();
    end;

    [Test]
    procedure OneRow_SetValueOnBlankLine()
    // CLAIM: observe SetValue on the blank line of a part whose only row is the filtered one.
    var
        Host: TestPage "PAG BLW Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'buildsaddle');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next 1', 'next');
        Step(Host, 'set', 'setbell');
        Show(Host, 'after set');
        Walk(Host, 'reread');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure TwoRows_SetValueOfHiddenRowOnBlankLine()
    // CLAIM: observe SetValue of the hidden row value on the blank line.
    var
        Host: TestPage "PAG BLW Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next 1', 'next');
        Step(Host, 'set', 'setwheel');
        Show(Host, 'after set');
        Walk(Host, 'reread');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure FiveRows_SetValueOnBlankLine()
    // CLAIM: observe SetValue on the blank line of five rows with one under the filter.
    var
        Host: TestPage "PAG BLW Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'buildfive');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next 1', 'next');
        Step(Host, 'set', 'setbell');
        Show(Host, 'after set');
        Walk(Host, 'reread');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure FiveRowsTwoShown_SetValueOnBlankLine()
    // CLAIM: observe SetValue on the blank line of five rows with two under the filter.
    var
        Host: TestPage "PAG BLW Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'buildfivetwosaddles');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next 1', 'next');
        Move(Host, 'next 2', 'next');
        Step(Host, 'set', 'setbell');
        Show(Host, 'after set');
        Walk(Host, 'reread');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure TwoRows_CloseRightAfterSetValueOnBlankLine()
    // CLAIM: observe Close right after SetValue on the blank line.
    var
        Host: TestPage "PAG BLW Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next 1', 'next');
        Step(Host, 'set', 'setbell');
        Show(Host, 'after set');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    local procedure Step(var Host: TestPage "PAG BLW Host"; Name: Text; What: Text)
    begin
        ClearLastError();
        if TryStep(Host, What) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "PAG BLW Host"; What: Text)
    begin
        case What of
            'buildsaddle':
                Host.BuildSaddle.Invoke();
            'build':
                Host.Build.Invoke();
            'buildfive':
                Host.BuildFive.Invoke();
            'buildfivetwosaddles':
                Host.BuildFiveTwoSaddles.Invoke();
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'setbell':
                Host.Lines.ComponentNo.SetValue('BELL');
            'setwheel':
                Host.Lines.ComponentNo.SetValue('WHEEL');
            'close':
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryMove(var Host: TestPage "PAG BLW Host"; What: Text; var Found: Boolean)
    begin
        case What of
            'first':
                Found := Host.Lines.First();
            'next':
                Found := Host.Lines.Next();
        end;
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "PAG BLW Host"; var Value: Text)
    begin
        Value := Host.Lines.ComponentNo.Value();
    end;

    // One move: its answer (or its error), then the value shown.
    local procedure Move(var Host: TestPage "PAG BLW Host"; Name: Text; What: Text) Found: Boolean
    begin
        ClearLastError();
        if TryMove(Host, What, Found) then
            Observer.Observe(Name, Format(Found))
        else begin
            Observer.ObserveError(Name);
            Found := false;
        end;
        Show(Host, Name + ' value');
    end;

    // First and the value shown, then Next and the value shown until Next answers No, ten times at most.
    local procedure Walk(var Host: TestPage "PAG BLW Host"; Name: Text)
    var
        i: Integer;
    begin
        Move(Host, Name + ' first', 'first');
        for i := 1 to 10 do
            if not Move(Host, Name + ' next ' + Format(i), 'next') then
                exit;
    end;

    local procedure Show(var Host: TestPage "PAG BLW Host"; Name: Text)
    var
        Value: Text;
    begin
        if TryRead(Host, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;
}
