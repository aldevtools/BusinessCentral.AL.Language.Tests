// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clear-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained objects 75583, 75584, 75585
// Probe: written against BC 29.0 on Linux (al-runner issue 8912), observed first, then asserted.
// Facts: Clear and ClearAll of a SingleInstance codeunit variable X whose instance an interface, a second codeunit
//   variable (Y := X) or a value parameter shares. X is either unused before the share or used once
//   (X.Get()). After the clear the test writes 5 through the alias and reads X and the alias.
//   Also the same shares without a clear, and a second codeunit variable of the same codeunit.
//   Measured on BC 29.0 (Linux):
//   - Clear and ClearAll change nothing for a SingleInstance codeunit variable: X, the interface, the alias,
//     the value parameter and a second variable all read the one instance (5, 3 or 7). ClearAll still resets
//     the owner's own Integer global (0).
//   Every test first writes 0 through a separate variable R: the single instance lives for the session.
// BC versions: 27, 28, 29

codeunit 56226 "CLX Clear Shared SI T ClearAll"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ClearAll_GlobalUnusedIface()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        H.ShareIface(I);
        H.ClearAllGlobals();
        I.Set(5);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUnusedAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        H.ShareAlias(Y);
        H.ClearAllGlobals();
        Y.Set(5);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUnusedValueParam()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        A: Integer;
    begin
        R.Set(0);
        A := H.ValueParam(true);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(A));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUnusedIface_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        H.ShareIface(I);
        I.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(I.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '3');
        Observer.Expect('x', '3');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUnusedAlias_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        H.ShareAlias(Y);
        Y.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '3');
        Observer.Expect('x', '3');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedIface()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        H.UseX();
        H.ShareIface(I);
        H.ClearAllGlobals();
        I.Set(5);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        H.UseX();
        H.ShareAlias(Y);
        H.ClearAllGlobals();
        Y.Set(5);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedValueParam()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        A: Integer;
    begin
        R.Set(0);
        H.UseX();
        A := H.ValueParam(true);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(A));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedIface_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        H.UseX();
        H.ShareIface(I);
        I.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(I.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '3');
        Observer.Expect('x', '3');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedAlias_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        H.UseX();
        H.ShareAlias(Y);
        Y.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '3');
        Observer.Expect('x', '3');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalSetX_NoAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
    begin
        R.Set(0);
        H.SetX(3);
        H.SetCount(4);
        H.ClearAllGlobals();
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('count', Format(H.GetCount()));
        Observer.Expect('x', '3');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;
}
