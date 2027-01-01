// Split from ClearSharedCodeunitOwnerKinds.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50059 "CLQ Owner Kind Tests Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure StorePlus_Written_NoAlias()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLQ Plus Holder";
    begin
        H.WriteX(3);
        H.SetXN(6);
        H.ClearAllGlobals();
        Observer.Observe('x', H.StateX());
        H.WriteX(5);
        Observer.Observe('x after write', H.StateX());
        Observer.Expect('x', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('x after write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure StorePlus_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLQ Plus Holder";
        Y: Codeunit "CLQ Store Plus";
    begin
        H.ShareAlias(Y);
        Y.Write(3);
        Y.SetN(6);
        H.ClearAllGlobals();
        Observer.Observe('alias', Y.State());
        Observer.Observe('x', H.StateX());
        Y.Write(5);
        Observer.Observe('alias after write', Y.State());
        Observer.Observe('x after write', H.StateX());
        Observer.Expect('alias', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('x', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('alias after write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Expect('x after write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure StorePlus_UnusedAlias()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLQ Plus Holder";
        Y: Codeunit "CLQ Store Plus";
    begin
        H.ShareAlias(Y);
        H.ClearAllGlobals();
        Y.Write(5);
        Observer.Observe('alias after write', Y.State());
        Observer.Observe('x after write', H.StateX());
        Observer.Expect('alias after write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Expect('x after write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;
}
