// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493, page 67494 (NoSrcHostPartFilterRows.al); page 67407
//
// More TestPage filter and key sequences on a ListPart over a temporary table whose host page has NO source table (from an
// al-runner issue, #11239; follows NoSrcHostPartFilter.al). The host action Build refills the part with WHEEL and SADDLE and
// ends in CurrPage.Update(false); the other actions do the same with other rows. A look is First and the value shown, then
// Next and the value shown. A walk is First and the value shown, then Next and the value shown until Next answers No.
// Observe round: every test ends in Probe Observer Finish and fails with the values BC produced.

// local object: a host without a source table, with refills that leave other rows, is the shape under test.
page 67407 "PAG NSG Host"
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
            action(Build)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE');
                end;
            }
            action(BuildTwoWheels)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,WHEEL');
                end;
            }
            action(BuildTwoSaddles)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,SADDLE');
                end;
            }
            action(BuildWheel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL');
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
        }
    }
}

codeunit 67408 "PAG NSG Tests"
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
    procedure ViewHost_EmptyPartFiltered_BuildThenSameValue()
    // CLAIM: observe a filter on the empty part, the action, then the same filter value again.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'saddle');
        Look(Host, 'empty');
        Step(Host, 'step 2', 'build');
        Step(Host, 'step 3', 'saddle');
        Walk(Host, 'second');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_EmptyPartFiltered_BuildThenNoRowValue()
    // CLAIM: observe a filter on the empty part, the action, then a value that matches no row.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'saddle');
        Look(Host, 'empty');
        Step(Host, 'step 2', 'build');
        Step(Host, 'step 3', 'bell');
        Walk(Host, 'second');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_EmptyPartFiltered_BuildThenTwoRowValue()
    // CLAIM: observe a filter on the empty part, the action, then a value that matches two rows.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'saddle');
        Look(Host, 'empty');
        Step(Host, 'step 2', 'buildtwowheels');
        Step(Host, 'step 3', 'wheel');
        Walk(Host, 'second');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_FirstOnly_SetCurrentKeyRightAfterSecondAction()
    // CLAIM: observe SetCurrentKey right after the second action when the first look was First alone.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'key');
        Walk(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_NextOntoSecondRow_SetCurrentKeyRightAfterSecondAction()
    // CLAIM: observe SetCurrentKey right after the second action when the first look ended on a second SADDLE row.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'buildtwosaddles');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'key');
        Walk(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_WalkedToNo_SetCurrentKeyRightAfterSecondAction()
    // CLAIM: observe SetCurrentKey right after the second action when the first look walked until Next answered No.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Walk(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'key');
        Walk(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_TwoSaddlesWalkedToNo_SetCurrentKeyRightAfterSecondAction()
    // CLAIM: observe the same with two SADDLE rows at the first look.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'buildtwosaddles');
        Step(Host, 'step 2', 'saddle');
        Walk(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'key');
        Walk(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_SecondRefillOneRow_SetCurrentKeyRightAfter()
    // CLAIM: observe SetCurrentKey right after a second action that leaves one row.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'buildwheel');
        Step(Host, 'step 4', 'key');
        Walk(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_SecondRefillFiveRows_SetCurrentKeyRightAfter()
    // CLAIM: observe SetCurrentKey right after a second action that leaves five rows.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'buildfive');
        Step(Host, 'step 4', 'key');
        Walk(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_EmptyPartReadBeforeFilter()
    // CLAIM: observe a value read of the part control before the first filter on the empty part.
    var
        Host: TestPage "PAG NSG Host";
    begin
        Initialize();
        Host.OpenView();
        Show(Host, 'before');
        Step(Host, 'step 1', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 2', 'build');
        Step(Host, 'step 3', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    local procedure Step(var Host: TestPage "PAG NSG Host"; Name: Text; What: Text)
    begin
        ClearLastError();
        if not TryStep(Host, What) then
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "PAG NSG Host"; What: Text)
    begin
        case What of
            'build':
                Host.Build.Invoke();
            'buildtwowheels':
                Host.BuildTwoWheels.Invoke();
            'buildtwosaddles':
                Host.BuildTwoSaddles.Invoke();
            'buildwheel':
                Host.BuildWheel.Invoke();
            'buildfive':
                Host.BuildFive.Invoke();
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'wheel':
                Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
            'bell':
                Host.Lines.Filter.SetFilter("Component No.", 'BELL');
            'key':
                Host.Lines.Filter.SetCurrentKey("Component No.");
            'close':
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var Host: TestPage "PAG NSG Host"; var Found: Boolean)
    begin
        Found := Host.Lines.First();
    end;

    [TryFunction]
    local procedure TryNext(var Host: TestPage "PAG NSG Host"; var Found: Boolean)
    begin
        Found := Host.Lines.Next();
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "PAG NSG Host"; var Value: Text)
    begin
        Value := Host.Lines.ComponentNo.Value();
    end;

    // First and the value shown.
    local procedure FirstOnly(var Host: TestPage "PAG NSG Host"; Name: Text) Found: Boolean
    begin
        if TryFirst(Host, Found) then
            Observer.Observe(Name + ' first', Format(Found))
        else begin
            Observer.ObserveError(Name + ' first');
            Found := false;
        end;
        Show(Host, Name + ' value');
    end;

    // Next and the value shown.
    local procedure NextOnce(var Host: TestPage "PAG NSG Host"; Name: Text; Suffix: Text) Found: Boolean
    begin
        if TryNext(Host, Found) then
            Observer.Observe(Name + ' next' + Suffix, Format(Found))
        else begin
            Observer.ObserveError(Name + ' next' + Suffix);
            Found := false;
        end;
        Show(Host, Name + ' after next' + Suffix);
    end;

    // First, the value shown, Next and the value shown.
    local procedure Look(var Host: TestPage "PAG NSG Host"; Name: Text)
    begin
        FirstOnly(Host, Name);
        NextOnce(Host, Name, '');
    end;

    // First and the value shown, then Next and the value shown until Next answers No, ten times at most.
    local procedure Walk(var Host: TestPage "PAG NSG Host"; Name: Text)
    var
        i: Integer;
    begin
        FirstOnly(Host, Name);
        for i := 1 to 10 do
            if not NextOnce(Host, Name, ' ' + Format(i)) then
                exit;
    end;

    local procedure Show(var Host: TestPage "PAG NSG Host"; Name: Text)
    var
        Value: Text;
    begin
        if TryRead(Host, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;
}
