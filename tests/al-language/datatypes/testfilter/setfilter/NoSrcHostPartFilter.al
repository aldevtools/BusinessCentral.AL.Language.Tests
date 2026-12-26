// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67489, pages 67490 and 67491
//
// A TestPage filter, key or order on a ListPart over a temporary table whose host page has NO source table, before and after a
// second host action refilled the part (from an al-runner issue, #11239). The part's Refill runs Rec.Reset(), deletes and inserts its rows and ends
// with CurrPage.Update(false); RefillQuiet does the same without the Update and also writes BELL (control).
// Result: the same values on BC 27.5, 28.5 and 29.0 (CI), no version guard. Every filter, key and order call succeeds. After
//   a refill a filter on 'WHEEL' finds WHEEL, also after a filter on 'SADDLE' before it, with OpenEdit or OpenView. The
//   filter tests with the Update do not by themselves show that the second refill ran (the KeyRightAfter and
//   DescendingRightAfter tests do, through OpenEdit). SetCurrentKey("Component No.") and Ascending(false) show SADDLE first and WHEEL next: after the
//   filter is cleared (OpenEdit and OpenView), and with the 'SADDLE' filter still set before the second action (OpenEdit).
//   Before the first refill the part is empty and First and Next answer No; a SetCurrentKey made then does not show after the
//   first refill (WHEEL first). Next on the only row a filter leaves answers Yes and shows an empty value.
// Not measured: a CardPart, a part over a stored table, a part with a SubPageLink, a host without a source table that is not a
// Card, RunModal and Trap routes, OpenNew, page triggers on the host or the part, a refill with other rows than WHEEL and
// SADDLE (plus BELL in the quiet one), a refill without Rec.Reset(), a first refill without CurrPage.Update, a filter on another field than "Component No.", the refill without CurrPage.Update through OpenView or before a key
// or order, a key or order with the 'SADDLE' filter still set through OpenView, Ascending(false) after SetCurrentKey, a key or
// order after a second SetFilter other than the clearing one, before the first action Ascending at all and a key through
// OpenEdit, a filter that matches no row of a refilled part, WHEEL filtered before SADDLE, a part no test call read before
// the second action, and a host with a second part.

// local object: the part's temporary rows.
table 67489 "LT NSPF Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Line No."; Integer) { DataClassification = CustomerContent; }
        field(2; "Component No."; Code[20]) { DataClassification = CustomerContent; }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
        key(Component; "Component No.") { }
    }
}

// local object: the part's own refill, with and without CurrPage.Update, is the shape under test.
page 67490 "LT NSPF Part"
{
    PageType = ListPart;
    SourceTable = "LT NSPF Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill()
    begin
        Fill();
        CurrPage.Update(false);
    end;

    // Also writes BELL, a row only this refill writes, so a test can see that it ran.
    procedure RefillQuiet()
    begin
        Fill();
        AddLine(30000, 'BELL');
    end;

    local procedure Fill()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(10000, 'WHEEL');
        AddLine(20000, 'SADDLE');
    end;

    local procedure AddLine(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Insert();
    end;
}

// local object: a host without a source table is the shape under test.
page 67491 "LT NSPF Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT NSPF Part") { ApplicationArea = All; }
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
                    CurrPage.Lines.Page.Refill();
                end;
            }
            action(BuildQuiet)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.RefillQuiet();
                end;
            }
        }
    }
}

codeunit 67492 "LT NSPF Test"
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
    procedure EditHost_FilterAfterAction_PartShowsFilteredRow()
    // CLAIM: after a host action refilled the part, a filter on the part finds the row.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_FilterTwiceAroundSecondAction_PartShowsFilteredRow()
    // CLAIM: a second filter, set after a second action on the part, finds the row of the new filter.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('wheel first', 'Yes');
        Observer.Expect('wheel value', 'WHEEL');
        Observer.Expect('wheel next', 'Yes');
        Observer.Expect('wheel after next', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_FilterTwiceAroundSecondAction_PartShowsFilteredRow()
    // CLAIM: the same through OpenView.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('wheel first', 'Yes');
        Observer.Expect('wheel value', 'WHEEL');
        Observer.Expect('wheel next', 'Yes');
        Observer.Expect('wheel after next', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_KeyAfterSecondAction_PartSortsByComponent()
    // CLAIM: after the second action and a cleared filter, SetCurrentKey sorts the part by the key.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next', 'Yes');
        Observer.Expect('key after next', 'WHEEL');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_KeyAfterSecondAction_PartSortsByComponent()
    // CLAIM: the same through OpenView.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next', 'Yes');
        Observer.Expect('key after next', 'WHEEL');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_DescendingAfterSecondAction_PartSortsDescending()
    // CLAIM: after the second action and a cleared filter, Ascending(false) reverses the part's order.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'descending');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('descending first', 'Yes');
        Observer.Expect('descending value', 'SADDLE');
        Observer.Expect('descending next', 'Yes');
        Observer.Expect('descending after next', 'WHEEL');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_DescendingAfterSecondAction_PartSortsDescending()
    // CLAIM: the same through OpenView.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'descending');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('descending first', 'Yes');
        Observer.Expect('descending value', 'SADDLE');
        Observer.Expect('descending next', 'Yes');
        Observer.Expect('descending after next', 'WHEEL');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_FilterTwiceAroundQuietRefill_PartShowsFilteredRow()
    // CLAIM: a refill without CurrPage.Update is seen by the next filter on the part, also for a row only it wrote.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'quiet');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'step 5', 'bell');
        Look(Host, 'bell');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('wheel first', 'Yes');
        Observer.Expect('wheel value', 'WHEEL');
        Observer.Expect('wheel next', 'Yes');
        Observer.Expect('wheel after next', '');
        Observer.Expect('bell first', 'Yes');
        Observer.Expect('bell value', 'BELL');
        Observer.Expect('bell next', 'Yes');
        Observer.Expect('bell after next', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_FilterWithoutActionBefore_PartEmptyUntilRefill()
    // CLAIM: a filter on the part before any refill finds no row, and one after the refill finds it.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 2', 'build');
        Step(Host, 'step 3', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'close', 'close');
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

    [Test]
    procedure ViewHost_FilterWithoutActionBefore_PartEmptyUntilRefill()
    // CLAIM: the same through OpenView.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 2', 'build');
        Step(Host, 'step 3', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'close', 'close');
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

    [Test]
    procedure ViewHost_KeyWithoutActionBefore_RefillShowsPrimaryKeyOrder()
    // CLAIM: a key set on the empty part does not show after the first refill.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'key');
        Look(Host, 'key');
        Step(Host, 'step 2', 'build');
        Look(Host, 'built');
        Step(Host, 'step 3', 'wheel');
        Look(Host, 'wheel');
        Step(Host, 'close', 'close');
        Observer.Expect('key first', 'No');
        Observer.Expect('key value', '');
        Observer.Expect('key next', 'No');
        Observer.Expect('key after next', '');
        Observer.Expect('built first', 'Yes');
        Observer.Expect('built value', 'WHEEL');
        Observer.Expect('built next', 'Yes');
        Observer.Expect('built after next', 'SADDLE');
        Observer.Expect('wheel first', 'Yes');
        Observer.Expect('wheel value', 'WHEEL');
        Observer.Expect('wheel next', 'Yes');
        Observer.Expect('wheel after next', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_KeyRightAfterSecondAction_PartSortsByComponent()
    // CLAIM: SetCurrentKey as the first part call after the second action sorts by the key, both rows shown.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'key');
        Look(Host, 'key');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('key first', 'Yes');
        Observer.Expect('key value', 'SADDLE');
        Observer.Expect('key next', 'Yes');
        Observer.Expect('key after next', 'WHEEL');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_DescendingRightAfterSecondAction_PartSortsDescending()
    // CLAIM: Ascending(false) as the first part call after the second action reverses the order, both rows shown.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'descending');
        Look(Host, 'descending');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next', 'Yes');
        Observer.Expect('saddle after next', '');
        Observer.Expect('descending first', 'Yes');
        Observer.Expect('descending value', 'SADDLE');
        Observer.Expect('descending next', 'Yes');
        Observer.Expect('descending after next', 'WHEEL');
        Observer.Verify();
    end;

    local procedure Step(var Host: TestPage "LT NSPF Host"; Name: Text; What: Text)
    begin
        ClearLastError();
        if not TryStep(Host, What) then
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "LT NSPF Host"; What: Text)
    begin
        case What of
            'build':
                Host.Build.Invoke();
            'quiet':
                Host.BuildQuiet.Invoke();
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'wheel':
                Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
            'bell':
                Host.Lines.Filter.SetFilter("Component No.", 'BELL');
            'clear':
                Host.Lines.Filter.SetFilter("Component No.", '');
            'key':
                Host.Lines.Filter.SetCurrentKey("Component No.");
            'descending':
                Host.Lines.Filter.Ascending(false);
            'close':
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var Host: TestPage "LT NSPF Host"; var Found: Boolean)
    begin
        Found := Host.Lines.First();
    end;

    [TryFunction]
    local procedure TryNext(var Host: TestPage "LT NSPF Host"; var Found: Boolean)
    begin
        Found := Host.Lines.Next();
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT NSPF Host"; var Value: Text)
    begin
        Value := Host.Lines.ComponentNo.Value();
    end;

    // First, the value shown, Next and the value shown.
    local procedure Look(var Host: TestPage "LT NSPF Host"; Name: Text)
    var
        Found: Boolean;
    begin
        if TryFirst(Host, Found) then
            Observer.Observe(Name + ' first', Format(Found))
        else
            Observer.ObserveError(Name + ' first');
        Show(Host, Name + ' value');
        if TryNext(Host, Found) then
            Observer.Observe(Name + ' next', Format(Found))
        else
            Observer.ObserveError(Name + ' next');
        Show(Host, Name + ' after next');
    end;

    local procedure Show(var Host: TestPage "LT NSPF Host"; Name: Text)
    var
        Value: Text;
    begin
        if TryRead(Host, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;
}
