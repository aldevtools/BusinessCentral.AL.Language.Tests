// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493, page 67494 (NoSrcHostPartFilterRows.al); page 67407
//
// More TestPage filter and key sequences on a ListPart over a temporary table whose host page has NO source table (from an
// al-runner issue, #11239; follows NoSrcHostPartFilter.al). The host action Build refills the part with WHEEL and SADDLE and
// ends in CurrPage.Update(false); the other actions do the same with other rows. A look is First and the value shown, then
// Next and the value shown. A walk is First and the value shown, then Next and the value shown until Next answers No.
// Result: the same values on BC 27.5, 28.5 and 29.0, no version guard. Every call and every Close succeeds. A blank line
//   below is Next answering Yes with an empty value; the Next after it answers No.
//   OpenView, a filter SADDLE set on the empty part: First and Next answer No, the value is empty. After Build, the filter
//   SADDLE again walks SADDLE, blank; after BuildTwoWheels the filter WHEEL walks WHEEL, WHEEL, blank; after Build the filter
//   BELL, which matches no row, answers First No and Next No. That last test shows the same values before and after Build,
//   so it does not by itself show that Build ran.
//   OpenView, a value read before that first filter returns an empty value, and the later calls give the same values:
//   nothing on the empty part, then WHEEL, blank for the filter WHEEL after Build.
//   OpenEdit, Build, the filter SADDLE, a first look, a second refill, then SetCurrentKey("Component No.") as the first part
//   call after it: the walk shows every row of the refilled part by Component No., the rows the SADDLE filter hid included.
//   After WHEEL and SADDLE: SADDLE, WHEEL, blank, whether the first look was First alone, ended on a second SADDLE row, or
//   walked until Next answered No (with one or two SADDLE rows). After WHEEL alone: WHEEL, blank. After the five rows: BOLT,
//   NUT, SADDLE, SEAT, WHEEL, blank.
// Not measured: other page types for host or part, a host with a source table, a part over a stored table, the empty-part
// filter sequences through OpenEdit, the SetCurrentKey sequences through OpenView, a filter matching more than two rows,
// other fields, other keys, Ascending, a first look ending elsewhere than above, other rows after the second refill, a value
// read before the first filter on a part with rows, and Previous or Last.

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
    procedure ViewHost_EmptyPartFiltered_BuildThenSameValue_ShowsRowThenBlankLine()
    // CLAIM: a filter set on the empty part shows nothing, and the same value set again after Build walks SADDLE, then the blank line.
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
        Observer.Expect('empty first', 'No');
        Observer.Expect('empty value', '');
        Observer.Expect('empty next', 'No');
        Observer.Expect('empty after next', '');
        Observer.Expect('second first', 'Yes');
        Observer.Expect('second value', 'SADDLE');
        Observer.Expect('second next 1', 'Yes');
        Observer.Expect('second after next 1', '');
        Observer.Expect('second next 2', 'No');
        Observer.Expect('second after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_EmptyPartFiltered_BuildThenNoRowValue_ShowsNoRow()
    // CLAIM: after a filter on the empty part and Build, a value that matches no row leaves First and Next answering No.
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
        Observer.Expect('empty first', 'No');
        Observer.Expect('empty value', '');
        Observer.Expect('empty next', 'No');
        Observer.Expect('empty after next', '');
        Observer.Expect('second first', 'No');
        Observer.Expect('second value', '');
        Observer.Expect('second next 1', 'No');
        Observer.Expect('second after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_EmptyPartFiltered_BuildThenTwoRowValue_ShowsBothThenBlankLine()
    // CLAIM: after a filter on the empty part and a refill, a value that matches two rows walks both, then the blank line.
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
        Observer.Expect('empty first', 'No');
        Observer.Expect('empty value', '');
        Observer.Expect('empty next', 'No');
        Observer.Expect('empty after next', '');
        Observer.Expect('second first', 'Yes');
        Observer.Expect('second value', 'WHEEL');
        Observer.Expect('second next 1', 'Yes');
        Observer.Expect('second after next 1', 'WHEEL');
        Observer.Expect('second next 2', 'Yes');
        Observer.Expect('second after next 2', '');
        Observer.Expect('second next 3', 'No');
        Observer.Expect('second after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyAfterRefill_FirstOnlyLook_ShowsBothRows()
    // CLAIM: after a first look of First alone and a second refill, SetCurrentKey walks SADDLE, WHEEL, then the blank line.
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
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next 1', 'Yes');
        Observer.Expect('key after next 1', 'WHEEL');
        Observer.Expect('key next 2', 'Yes');
        Observer.Expect('key after next 2', '');
        Observer.Expect('key next 3', 'No');
        Observer.Expect('key after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyAfterRefill_LookOnSecondSaddle_ShowsBothRows()
    // CLAIM: after a first look that ended on a second SADDLE row and a second refill, SetCurrentKey walks SADDLE, WHEEL, then the blank line.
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
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', 'SADDLE');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next 1', 'Yes');
        Observer.Expect('key after next 1', 'WHEEL');
        Observer.Expect('key next 2', 'Yes');
        Observer.Expect('key after next 2', '');
        Observer.Expect('key next 3', 'No');
        Observer.Expect('key after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyAfterRefill_WalkedLook_ShowsBothRows()
    // CLAIM: after a first look walked until Next answered No and a second refill, SetCurrentKey walks SADDLE, WHEEL, then the blank line.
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
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next 1', 'Yes');
        Observer.Expect('key after next 1', 'WHEEL');
        Observer.Expect('key next 2', 'Yes');
        Observer.Expect('key after next 2', '');
        Observer.Expect('key next 3', 'No');
        Observer.Expect('key after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyAfterRefill_WalkedTwoSaddlesLook_ShowsBothRows()
    // CLAIM: after a first look walked over two SADDLE rows and a second refill, SetCurrentKey walks SADDLE, WHEEL, then the blank line.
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
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', 'SADDLE');
        Observer.Expect('saddle next 2', 'Yes');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('saddle next 3', 'No');
        Observer.Expect('saddle after next 3', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next 1', 'Yes');
        Observer.Expect('key after next 1', 'WHEEL');
        Observer.Expect('key next 2', 'Yes');
        Observer.Expect('key after next 2', '');
        Observer.Expect('key next 3', 'No');
        Observer.Expect('key after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyAfterRefillToWheel_ShowsWheel()
    // CLAIM: after a second refill that leaves only WHEEL, SetCurrentKey walks WHEEL, then the blank line, although the SADDLE filter was set before it.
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
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'WHEEL');
        Observer.Expect('key next 1', 'Yes');
        Observer.Expect('key after next 1', '');
        Observer.Expect('key next 2', 'No');
        Observer.Expect('key after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyAfterRefillToFive_ShowsFiveByComponent()
    // CLAIM: after a second refill that leaves five rows, SetCurrentKey walks all five by Component No., then the blank line.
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
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'BOLT');
        Observer.Expect('key next 1', 'Yes');
        Observer.Expect('key after next 1', 'NUT');
        Observer.Expect('key next 2', 'Yes');
        Observer.Expect('key after next 2', 'SADDLE');
        Observer.Expect('key next 3', 'Yes');
        Observer.Expect('key after next 3', 'SEAT');
        Observer.Expect('key next 4', 'Yes');
        Observer.Expect('key after next 4', 'WHEEL');
        Observer.Expect('key next 5', 'Yes');
        Observer.Expect('key after next 5', '');
        Observer.Expect('key next 6', 'No');
        Observer.Expect('key after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_EmptyPartReadBeforeFilter_ReadsEmptyValue()
    // CLAIM: a value read before the first filter on the empty part returns an empty value, and after Build the filter WHEEL shows WHEEL, then the blank line.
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
        Observer.Expect('before', '');
        Observer.Expect('saddle first', 'No');
        Observer.Expect('saddle value', '');
        Observer.Expect('saddle next', 'No');
        Observer.Expect('saddle after next', '');
        Observer.Expect('wheel first', 'Yes');
        Observer.Expect('wheel value', 'WHEEL');
        Observer.Expect('wheel next', 'Yes');
        Observer.Expect('wheel after next', '');
        Observer.Verify();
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
