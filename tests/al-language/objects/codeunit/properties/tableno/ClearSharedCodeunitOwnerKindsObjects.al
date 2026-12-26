// Split from ClearSharedCodeunitOwnerKinds.al (corpus restructure): the tests of this file that belong to objects/codeunit/properties/tableno.

codeunit 50063 "CLQ Owner Kind Tests Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TableNoOwner_Written_NoAlias()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLQ TableNo Owner";
    begin
        H.WriteX(3);
        H.SetCnt(4);
        H.ClearAllGlobals();
        Observer.Observe('cnt', Format(H.GetCnt()));
        Observer.Observe('x', H.StateX());
        H.WriteX(5);
        Observer.Observe('x after write', H.StateX());
        Observer.Expect('cnt', '0');
        Observer.Expect('x', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('x after write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoOwner_AliasWroteBefore()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLQ TableNo Owner";
        Y: Codeunit "CLB Store";
    begin
        H.ShareAlias(Y);
        Y.Write(3);
        H.ClearAllGlobals();
        Observer.Observe('alias', Y.State());
        Observer.Observe('x', H.StateX());
        Y.Write(5);
        Observer.Observe('alias after write', Y.State());
        Observer.Observe('x after write', H.StateX());
        Observer.Expect('alias', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('x', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('alias after write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0');
        Observer.Expect('x after write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoOwner_UnusedAlias()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "CLQ TableNo Owner";
        Y: Codeunit "CLB Store";
    begin
        H.ShareAlias(Y);
        H.ClearAllGlobals();
        Y.Write(5);
        Observer.Observe('alias after write', Y.State());
        Observer.Observe('x after write', H.StateX());
        Observer.Expect('alias after write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0');
        Observer.Expect('x after write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0');
        Observer.Verify();
    end;
}
