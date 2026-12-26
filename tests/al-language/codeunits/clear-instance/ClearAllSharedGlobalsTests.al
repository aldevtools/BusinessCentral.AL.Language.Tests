// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CTZ Shared ..." objects of ClearAllSharedGlobalsObjects.al; the
//   "CTZ Walk ..." objects of ClearAllWalkReportObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: several globals of a Test codeunit reach the same codeunit: two or three Codeunit globals, a global of a codeunit
//   that holds it and a global of itself in both orders, an Interface and a Codeunit global in both orders. After
//   ClearAll() in that Test codeunit every one of them reads the Integer 0, and a later write through one is read through
//   the others: the links stay.
// Not measured: owners other than a Test codeunit.

codeunit 62012 "CTZ Shared Two Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Shared Store";
        Second: Codeunit "CTZ Shared Store";

    [Test]
    procedure TwoGlobals()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime(3);
        O.Observe('before First', First.State());
        O.Observe('before Second', Second.State());
        ClearAll();
        O.Observe('after First', First.State());
        O.Observe('after Second', Second.State());
        First.Prime(7);
        O.Observe('linked First', First.State());
        O.Observe('linked Second', Second.State());
        O.Expect('before First', 'num=3');
        O.Expect('before Second', 'num=3');
        O.Expect('after First', 'num=0');
        O.Expect('after Second', 'num=0');
        O.Expect('linked First', 'num=7');
        O.Expect('linked Second', 'num=7');
        O.Verify();
    end;
}

codeunit 62013 "CTZ Shared Three Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Shared Store";
        Second: Codeunit "CTZ Shared Store";
        Third: Codeunit "CTZ Shared Store";

    [Test]
    procedure ThreeGlobals()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        Third := First;
        First.Prime(3);
        O.Observe('before First', First.State());
        O.Observe('before Second', Second.State());
        O.Observe('before Third', Third.State());
        ClearAll();
        O.Observe('after First', First.State());
        O.Observe('after Second', Second.State());
        O.Observe('after Third', Third.State());
        Third.Prime(7);
        O.Observe('linked First', First.State());
        O.Observe('linked Second', Second.State());
        O.Observe('linked Third', Third.State());
        O.Expect('before First', 'num=3');
        O.Expect('before Second', 'num=3');
        O.Expect('before Third', 'num=3');
        O.Expect('after First', 'num=0');
        O.Expect('after Second', 'num=0');
        O.Expect('after Third', 'num=0');
        O.Expect('linked First', 'num=7');
        O.Expect('linked Second', 'num=7');
        O.Expect('linked Third', 'num=7');
        O.Verify();
    end;
}

codeunit 62014 "CTZ Shared Root Node Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Root: Codeunit "CTZ Shared Root";
        Node: Codeunit "CTZ Shared Store";

    [Test]
    procedure RootThenNode()
    var
        O: Codeunit "Probe Observer";
    begin
        Root.Link(Node);
        Root.Prime(3);
        Node.Prime(4);
        O.Observe('before Root', Root.State());
        O.Observe('before Node', Node.State());
        ClearAll();
        O.Observe('after Root', Root.State());
        O.Observe('after Node', Node.State());
        Node.Prime(7);
        O.Observe('linked Root', Root.State());
        O.Observe('linked Node', Node.State());
        O.Expect('before Root', 'root=3 node[num=4]');
        O.Expect('before Node', 'num=4');
        O.Expect('after Root', 'root=0 node[num=0]');
        O.Expect('after Node', 'num=0');
        O.Expect('linked Root', 'root=0 node[num=7]');
        O.Expect('linked Node', 'num=7');
        O.Verify();
    end;
}

codeunit 62015 "CTZ Shared Node Root Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Node: Codeunit "CTZ Shared Store";
        Root: Codeunit "CTZ Shared Root";

    [Test]
    procedure NodeThenRoot()
    var
        O: Codeunit "Probe Observer";
    begin
        Root.Link(Node);
        Root.Prime(3);
        Node.Prime(4);
        O.Observe('before Node', Node.State());
        O.Observe('before Root', Root.State());
        ClearAll();
        O.Observe('after Node', Node.State());
        O.Observe('after Root', Root.State());
        Node.Prime(7);
        O.Observe('linked Node', Node.State());
        O.Observe('linked Root', Root.State());
        O.Expect('before Node', 'num=4');
        O.Expect('before Root', 'root=3 node[num=4]');
        O.Expect('after Node', 'num=0');
        O.Expect('after Root', 'root=0 node[num=0]');
        O.Expect('linked Node', 'num=7');
        O.Expect('linked Root', 'root=0 node[num=7]');
        O.Verify();
    end;
}

codeunit 62016 "CTZ Shared Face Store Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Face: Interface "CTZ Shared Face";
        Store: Codeunit "CTZ Shared Store";

    [Test]
    procedure InterfaceThenCodeunit()
    var
        O: Codeunit "Probe Observer";
    begin
        Face := Store;
        Store.Prime(3);
        O.Observe('before Face', Face.State());
        O.Observe('before Store', Store.State());
        ClearAll();
        O.Observe('after Face', Face.State());
        O.Observe('after Store', Store.State());
        Store.Prime(7);
        O.Observe('linked Face', Face.State());
        O.Observe('linked Store', Store.State());
        O.Expect('before Face', 'num=3');
        O.Expect('before Store', 'num=3');
        O.Expect('after Face', 'num=0');
        O.Expect('after Store', 'num=0');
        O.Expect('linked Face', 'num=7');
        O.Expect('linked Store', 'num=7');
        O.Verify();
    end;
}

codeunit 62017 "CTZ Shared Store Face Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTZ Shared Store";
        Face: Interface "CTZ Shared Face";

    [Test]
    procedure CodeunitThenInterface()
    var
        O: Codeunit "Probe Observer";
    begin
        Face := Store;
        Store.Prime(3);
        O.Observe('before Store', Store.State());
        O.Observe('before Face', Face.State());
        ClearAll();
        O.Observe('after Store', Store.State());
        O.Observe('after Face', Face.State());
        Store.Prime(7);
        O.Observe('linked Store', Store.State());
        O.Observe('linked Face', Face.State());
        O.Expect('before Store', 'num=3');
        O.Expect('before Face', 'num=3');
        O.Expect('after Store', 'num=0');
        O.Expect('after Face', 'num=0');
        O.Expect('linked Store', 'num=7');
        O.Expect('linked Face', 'num=7');
        O.Verify();
    end;
}

codeunit 62018 "CTZ Shared Report Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Store";
        Second: Codeunit "CTZ Walk Report Store";

    [Test]
    procedure ReportStoreLinked()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseProcedure();
        O.Observe('before First', First.State());
        O.Observe('before Second', Second.State());
        ClearAll();
        O.Observe('after First', First.State());
        O.Observe('after Second', Second.State());
        First.UseProcedure();
        O.Observe('linked First', First.State());
        O.Observe('linked Second', Second.State());
        O.Expect('before First', 'num=3 report=5');
        O.Expect('before Second', 'num=3 report=5');
        O.Expect('after First', 'num=0 report=0');
        O.Expect('after Second', 'num=0 report=0');
        O.Expect('linked First', 'num=0 report=5');
        O.Expect('linked Second', 'num=0 report=5');
        O.Verify();
    end;
}
