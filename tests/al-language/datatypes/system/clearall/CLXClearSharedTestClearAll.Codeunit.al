// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clear-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained objects 75580, 75581, 75582
// Probe: written against BC 29.0 on Linux (al-runner issue 8912), observed first, then asserted.
// Facts: Clear and ClearAll of a non-SingleInstance codeunit variable X whose instance an interface, a second codeunit
//   variable (Y := X) or a value parameter shares. X is either unused before the share or used once
//   (X.Get()). After the clear the test writes 5 through the alias and reads X and the alias.
//   Also the same shares without a clear, and a second codeunit variable of the same codeunit.
//   Measured on BC 29.0 (Linux):
//   - Clear(X) gives X a fresh instance, whether X was unused or used once: X.Get() reads 0 afterwards. The
//     interface, the codeunit alias or the value parameter keeps the old instance: it reads the 5 written after
//     the clear, or the 3 it wrote before. The same when X is cleared through a var parameter.
//   - An unused X shares its instance on assignment: after I := X or Y := X a write through either side is
//     seen through the other (both 5). A value parameter shares the instance too.
//   - ClearAll on the codeunit that owns X does not detach X: it resets the globals of X's instance in place.
//     An alias that wrote 3 before reads 0 afterwards, and a write after the ClearAll is seen through X (5).
//     Without an alias, ClearAll resets X (0) and the owner's Integer global (0).
//   - A second codeunit variable Z of the same codeunit has its own instance: Z.Set(7) leaves X at 0.
// BC versions: 27, 28, 29

codeunit 56223 "CLX Clear Shared Test ClearAll"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ClearAll_GlobalUnusedIface()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLX Holder";
        I: Interface "CLX IStore";
    begin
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
        H: Codeunit "CLX Holder";
        Y: Codeunit "CLX Store";
    begin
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
        H: Codeunit "CLX Holder";
        A: Integer;
    begin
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
        H: Codeunit "CLX Holder";
        I: Interface "CLX IStore";
    begin
        H.ShareIface(I);
        I.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(I.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '0');
        Observer.Expect('x', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUnusedAlias_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLX Holder";
        Y: Codeunit "CLX Store";
    begin
        H.ShareAlias(Y);
        Y.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '0');
        Observer.Expect('x', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedIface()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLX Holder";
        I: Interface "CLX IStore";
    begin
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
        H: Codeunit "CLX Holder";
        Y: Codeunit "CLX Store";
    begin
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
        H: Codeunit "CLX Holder";
        A: Integer;
    begin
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
        H: Codeunit "CLX Holder";
        I: Interface "CLX IStore";
    begin
        H.UseX();
        H.ShareIface(I);
        I.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(I.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '0');
        Observer.Expect('x', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalUsedAlias_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLX Holder";
        Y: Codeunit "CLX Store";
    begin
        H.UseX();
        H.ShareAlias(Y);
        Y.Set(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Format(Y.Get()));
        Observer.Observe('x', Format(H.GetX()));
        Observer.Expect('alias', '0');
        Observer.Expect('x', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_GlobalSetX_NoAlias()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLX Holder";
    begin
        H.SetX(3);
        H.SetCount(4);
        H.ClearAllGlobals();
        Observer.Observe('x', Format(H.GetX()));
        Observer.Observe('count', Format(H.GetCount()));
        Observer.Expect('x', '0');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;
}
