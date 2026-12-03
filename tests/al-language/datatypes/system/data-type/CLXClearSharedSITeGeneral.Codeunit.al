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

codeunit 56225 "CLX Clear Shared SI Te General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Share_LocalUnusedIface_WriteThroughAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        I := X;
        I.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUnusedIface_WriteThroughX()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        I := X;
        X.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUnusedAlias_WriteThroughAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        Y := X;
        Y.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUnusedAlias_WriteThroughX()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        Y := X;
        X.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUnusedValueParam_WriteThroughParam()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        SetThrough(X);
        Observer.Observe('x', Format(X.Get()));
        Observer.Expect('x', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_GlobalUnusedIface_WriteThroughAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        H.ShareIface(I);
        I.Set(5);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Second_LocalUnusedX_OtherVariableWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        Z: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        Z.Set(7);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('z', Format(Z.Get()));
        Observer.Expect('x', '7');
        Observer.Expect('z', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Second_GlobalUnusedX_OtherVariableWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        Z: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        Z.Set(7);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('z', Format(Z.Get()));
        Observer.Expect('x', '7');
        Observer.Expect('z', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUsedIface_WriteThroughAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        X.Get();
        I := X;
        I.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUsedIface_WriteThroughX()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        X.Get();
        I := X;
        X.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUsedAlias_WriteThroughAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        X.Get();
        Y := X;
        Y.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUsedAlias_WriteThroughX()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        Y: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        X.Get();
        Y := X;
        X.Set(5);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_LocalUsedValueParam_WriteThroughParam()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        X.Get();
        SetThrough(X);
        Observer.Observe('x', Format(X.Get()));
        Observer.Expect('x', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Share_GlobalUsedIface_WriteThroughAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        I: Interface "CLX IStore";
    begin
        R.Set(0);
        H.UseX();
        H.ShareIface(I);
        I.Set(5);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('alias', Format(I.Get()));
        Observer.Expect('x', '5');
        Observer.Expect('alias', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Second_LocalUsedX_OtherVariableWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        X: Codeunit "CLX SI Store";
        Z: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        X.Get();
        Z.Set(7);
        Observer.Observe('x', Format(X.Get()));
        Observer.Observe('z', Format(Z.Get()));
        Observer.Expect('x', '7');
        Observer.Expect('z', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Second_GlobalUsedX_OtherVariableWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CLX SI Store";
        H: Codeunit "CLX SI Holder";
        Z: Codeunit "CLX SI Store";
    begin
        R.Set(0);
        H.UseX();
        Z.Set(7);
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('z', Format(Z.Get()));
        Observer.Expect('x', '7');
        Observer.Expect('z', '7');
        Observer.Verify();
    end;

    local procedure SetThrough(P: Codeunit "CLX SI Store")
    begin
        P.Set(5);
    end;
}
