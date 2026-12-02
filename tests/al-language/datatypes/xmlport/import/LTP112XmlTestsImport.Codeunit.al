// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: P112Fix.al (tables 71831-71833, helper 71834), SingleInstance log 71835 (used only by test codeunit 71839), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlPort (Format Xml) triggers OnInitXmlPort, OnPreXmlItem, OnBeforePassField, OnAfterAssignField on export and import: order, effect of changing the record in them, and of currXMLport.Skip / Break / BreakUnbound / Quit in them on the exported text and the imported rows
// BC versions: 29 (27 and 28 by CI)

codeunit 56451 "LT P112 Xml Tests Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Ctl: Codeunit "LT P112 Xml Ctl";
        Helper: Codeunit "LT P112 Helper";

    local procedure ImportTrig(Content: Text)
    var
        Xp: XmlPort "LT P112 Xml Trig";
        Row: Record "LT P112 Blob" temporary;
        InS: InStream;
    begin
        Helper.Source(Row, Content, InS);
        Xp.SetSource(InS);
        Xp.Import();
    end;

    local procedure ImportNested(Content: Text)
    var
        Xp: XmlPort "LT P112 Xml Nested";
        Row: Record "LT P112 Blob" temporary;
        InS: InStream;
    begin
        Helper.Source(Row, Content, InS);
        Xp.SetSource(InS);
        Xp.Import();
    end;

    local procedure ThreeItemsXml(): Text
    begin
        exit('<Root><Item Id="1"><Name>Alpha</Name></Item><Item Id="2"><Name>Beta</Name></Item><Item Id="3"><Name>Gamma</Name></Item></Root>');
    end;

    local procedure ArmedImport(var Observer: Codeunit "Probe Observer"; Tag: Text; Site: Text; Action: Text; Hit: Integer)
    begin
        Helper.Wipe();
        Ctl.Reset();
        Ctl.Arm(Site, Action, Hit);
        ImportTrig(ThreeItemsXml());
        Observer.Observe(Tag + ' log', Ctl.Take());
        Observer.Observe(Tag + ' rows', Helper.DumpItems());
        Ctl.Reset();
    end;

    [Test]
    procedure P112_Import_TriggerOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        Ctl.Reset();
        ImportTrig('<Root><Item Id="1"><Name>Alpha</Name></Item><Item Id="2"><Name>Beta</Name></Item></Root>');
        Observer.Observe('log', Ctl.Take());
        Observer.Observe('rows', Helper.DumpItems());
        Ctl.Reset();
        Observer.Expect('log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;postPort 1;postPort done;');
        Observer.Expect('rows', '[1=Alpha/0;2=Beta/0;]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_EmptyRoot()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        Ctl.Reset();
        asserterror ImportTrig('<Root/>');
        Observer.ObserveError('af424');
        Observer.Observe('log', Ctl.Take());
        Ctl.Reset();
        Observer.Expect('af424|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''Item''.');
        Observer.Expect('af424|code', 'XmlPortInvalidXml');
        Observer.Expect('log', 'init 1;init done;prePort 1;prePort done;');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_ElementOrderSwapped()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        Ctl.Reset();
        ImportTrig('<Root><Item Id="5"><Name>Five</Name></Item></Root>');
        Observer.Observe('log one row', Ctl.Take());
        Ctl.Reset();
        asserterror ImportTrig('<Root><Item Id="6"></Item></Root>');
        Observer.ObserveError('af442');
        Observer.Observe('log missing name', Ctl.Take());
        Ctl.Reset();
        Observer.Expect('log one row', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;postPort 1;postPort done;');
        Observer.Expect('af442|text', 'Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.');
        Observer.Expect('af442|code', 'XmlPortInvalidXml');
        Observer.Expect('log missing name', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Nested_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        Ctl.Reset();
        ImportNested('<Root><Item Id="1"><Line Id="11"><Note>a1</Note></Line><Line Id="12"><Note>a2</Note></Line></Item><Item Id="2"><Line Id="21"><Note>b1</Note></Line></Item></Root>');
        Observer.Observe('log', Ctl.Take());
        Observer.Observe('items', Helper.DumpItems());
        Observer.Observe('lines', Helper.DumpLines());
        Ctl.Reset();
        Observer.Expect('log', 'init;lineIdAfter;lineIdAfter;lineIdAfter;');
        Observer.Expect('items', '[1=/0;2=/0;]');
        Observer.Expect('lines', '[11=1/a1;12=0/a2;21=2/b1;]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_Skip()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport(Observer, 'getRec2', 'getRec', 'skip', 2);
        ArmedImport(Observer, 'beforeIns2', 'beforeIns', 'skip', 2);
        ArmedImport(Observer, 'afterIns2', 'afterIns', 'skip', 2);
        ArmedImport(Observer, 'idAfter2', 'idAfter', 'skip', 2);
        ArmedImport(Observer, 'nameAfter2', 'nameAfter', 'skip', 2);
        Observer.Expect('getRec2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('getRec2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('beforeIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2 skip;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 2;afterIns done;postPort 1;postPort done;');
        Observer.Expect('beforeIns2 rows', '[1=Alpha/0;3=Gamma/0;]');
        Observer.Expect('afterIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2 skip;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('afterIns2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('idAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2 skip;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('idAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('nameAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2 skip;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('nameAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Verify();
    end;





    [Test]
    procedure P112_Import_Break()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport(Observer, 'getRec2', 'getRec', 'break', 2);
        ArmedImport(Observer, 'beforeIns2', 'beforeIns', 'break', 2);
        ArmedImport(Observer, 'afterIns2', 'afterIns', 'break', 2);
        ArmedImport(Observer, 'idAfter2', 'idAfter', 'break', 2);
        ArmedImport(Observer, 'nameAfter2', 'nameAfter', 'break', 2);
        Observer.Expect('getRec2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('getRec2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('beforeIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2 break;postPort 1;postPort done;');
        Observer.Expect('beforeIns2 rows', '[1=Alpha/0;]');
        Observer.Expect('afterIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2 break;postPort 1;postPort done;');
        Observer.Expect('afterIns2 rows', '[1=Alpha/0;2=Beta/0;]');
        Observer.Expect('idAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2 break;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('idAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('nameAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2 break;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('nameAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Verify();
    end;





    [Test]
    procedure P112_Import_BreakUnbound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport(Observer, 'getRec2', 'getRec', 'unbound', 2);
        ArmedImport(Observer, 'beforeIns2', 'beforeIns', 'unbound', 2);
        ArmedImport(Observer, 'idAfter2', 'idAfter', 'unbound', 2);
        ArmedImport(Observer, 'nameAfter2', 'nameAfter', 'unbound', 2);
        Observer.Expect('getRec2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('getRec2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('beforeIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2 unbound;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 2;afterIns done;postPort 1;postPort done;');
        Observer.Expect('beforeIns2 rows', '[1=Alpha/0;3=Gamma/0;]');
        Observer.Expect('idAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2 unbound;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('idAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('nameAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2 unbound;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('nameAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_Quit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport(Observer, 'getRec2', 'getRec', 'quit', 2);
        ArmedImport(Observer, 'beforeIns2', 'beforeIns', 'quit', 2);
        ArmedImport(Observer, 'idAfter2', 'idAfter', 'quit', 2);
        ArmedImport(Observer, 'nameAfter2', 'nameAfter', 'quit', 2);
        Observer.Expect('getRec2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('getRec2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('beforeIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2 quit;');
        Observer.Expect('beforeIns2 rows', '[1=Alpha/0;]');
        Observer.Expect('idAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2 quit;');
        Observer.Expect('idAfter2 rows', '[1=Alpha/0;]');
        Observer.Expect('nameAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2 quit;');
        Observer.Expect('nameAfter2 rows', '[1=Alpha/0;]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_PreItem_Actions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport(Observer, 'preItem skip', 'preItem', 'skip', 1);
        ArmedImport(Observer, 'preItem break', 'preItem', 'break', 1);
        ArmedImport(Observer, 'preItem quit', 'preItem', 'quit', 1);
        Observer.Expect('preItem skip log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('preItem skip rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('preItem break log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('preItem break rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('preItem quit log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('preItem quit rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_Init_Actions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport(Observer, 'init skip', 'init', 'skip', 1);
        ArmedImport(Observer, 'init quit', 'init', 'quit', 1);
        Observer.Expect('init skip log', 'init 1 skip;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('init skip rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('init quit log', 'init 1 quit;');
        Observer.Expect('init quit rows', '[]');
        Observer.Verify();
    end;
}
