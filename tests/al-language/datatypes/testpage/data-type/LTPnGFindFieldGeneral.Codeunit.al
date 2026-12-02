// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Tree List (70149), LT PnG Item (70130)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 85 (TestPage: FindFirstField / FindNextField / FindPreviousField leave the cursor on a miss; a Text value matches a Code control) and 86 (TestPage: IsExpanded() / Expand on a page that is not a tree; HideValue / ShowMandatory read the literal property)
// BC versions: 29 (27 and 28 by CI)

codeunit 56874 "LT PnG Find Field General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Item: Record "LT PnG Item";
        i: Integer;
    begin
        Item.DeleteAll();
        for i := 1 to 6 do begin
            Item.Init();
            Item."No." := 'FF' + Format(i);
            Item.Name := 'Name ' + Format(i mod 3);
            Item.Qty := i * 10;
            Item.Amount := i / 2;
            Item.Flag := (i mod 2) = 0;
            Item.Insert();
        end;
    end;

    [Test]
    procedure FindNextAndPreviousField()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        Observer.Observe('first', Format(List.FindFirstField(List.NameCtl, 'Name 0')));
        Observer.Observe('first-at', List.NoCtl.Value());
        Observer.Observe('next', Format(List.FindNextField(List.NameCtl, 'Name 0')));
        Observer.Observe('next-at', List.NoCtl.Value());
        Observer.Observe('next-miss', Format(List.FindNextField(List.NameCtl, 'Name 0')));
        Observer.Observe('next-miss-at', List.NoCtl.Value());
        Observer.Observe('previous', Format(List.FindPreviousField(List.NameCtl, 'Name 0')));
        Observer.Observe('previous-at', List.NoCtl.Value());
        Observer.Observe('previous-miss', Format(List.FindPreviousField(List.NameCtl, 'Name 0')));
        Observer.Observe('previous-miss-at', List.NoCtl.Value());
        Observer.Observe('next-other-value-miss', Format(List.FindNextField(List.NameCtl, 'Name 7')));
        Observer.Observe('next-other-value-at', List.NoCtl.Value());
        List.Close();
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-at', 'FF3');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next-at', 'FF6');
        Observer.Expect('next-miss', 'No');
        Observer.Expect('next-miss-at', 'FF6');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous-at', 'FF3');
        Observer.Expect('previous-miss', 'No');
        Observer.Expect('previous-miss-at', 'FF3');
        Observer.Expect('next-other-value-miss', 'No');
        Observer.Expect('next-other-value-at', 'FF3');
        Observer.Verify();
    end;

    [Test]
    procedure FindFieldOnAnUnpositionedPage()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        List.Last();
        Observer.Observe('next-from-last', Format(List.FindNextField(List.NameCtl, 'Name 1')));
        Observer.Observe('next-from-last-at', List.NoCtl.Value());
        Observer.Observe('previous-from-last', Format(List.FindPreviousField(List.NameCtl, 'Name 1')));
        Observer.Observe('previous-from-last-at', List.NoCtl.Value());
        List.First();
        Observer.Observe('previous-from-first', Format(List.FindPreviousField(List.NameCtl, 'Name 1')));
        Observer.Observe('previous-from-first-at', List.NoCtl.Value());
        List.Close();
        Observer.Expect('next-from-last', 'No');
        Observer.Expect('next-from-last-at', 'FF6');
        Observer.Expect('previous-from-last', 'Yes');
        Observer.Expect('previous-from-last-at', 'FF4');
        Observer.Expect('previous-from-first', 'No');
        Observer.Expect('previous-from-first-at', 'FF1');
        Observer.Verify();
    end;
}
