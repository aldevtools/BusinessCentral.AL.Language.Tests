// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: P112Fix.al (tables 71831-71833, helper 71834), SingleInstance log 71840 (used only by test codeunit 71843), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlPort (Format VariableText) triggers OnInitXmlPort, OnPreXmlItem, OnBeforePassField, OnAfterAssignField on export and import: order, effect of changing the record in them, and of currXMLport.Skip / Break / BreakUnbound / Quit in them on the exported text and the imported rows
// BC versions: 29 (27 and 28 by CI)

codeunit 56449 "LT P112 Csv Tests Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Ctl: Codeunit "LT P112 Csv Ctl";
        Helper: Codeunit "LT P112 Helper";

    local procedure ImportTrig(Content: Text)
    var
        Xp: XmlPort "LT P112 Csv Trig";
        Row: Record "LT P112 Blob" temporary;
        InS: InStream;
    begin
        Helper.Source(Row, Content, InS);
        Xp.SetSource(InS);
        Xp.Import();
    end;

    local procedure ThreeRowsCsv(): Text
    begin
        exit('1,Alpha' + Helper.Chr(10) + '2,Beta' + Helper.Chr(10) + '3,Gamma');
    end;

    local procedure ImportRoot(Content: Text)
    var
        Xp: XmlPort "LT P112 Csv Root";
        Row: Record "LT P112 Blob" temporary;
        InS: InStream;
    begin
        Helper.Source(Row, Content, InS);
        Xp.SetSource(InS);
        Xp.Import();
    end;

    local procedure ArmedImport2(var Observer: Codeunit "Probe Observer"; Tag: Text; Site: Text; Action: Text; Hit: Integer)
    begin
        Helper.Wipe();
        Ctl.Reset();
        Ctl.Arm(Site, Action, Hit);
        ImportRoot(ThreeRowsCsv());
        Observer.Observe(Tag + ' log', Ctl.Take());
        Observer.Observe(Tag + ' rows', Helper.DumpItems());
        Ctl.Reset();
    end;

    local procedure ArmedImport(var Observer: Codeunit "Probe Observer"; Tag: Text; Site: Text; Action: Text; Hit: Integer)
    begin
        Helper.Wipe();
        Ctl.Reset();
        Ctl.Arm(Site, Action, Hit);
        ImportTrig(ThreeRowsCsv());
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
        Commit(); // an empty committed state: the asserterror below rolls back to it
        Ctl.Reset();
        asserterror ImportTrig('1,Alpha' + Helper.Chr(10) + '2,Beta');
        Observer.ObserveError('af328');
        Observer.Observe('log', Ctl.Take());
        Observer.Observe('rows', Helper.DumpItems());
        Ctl.Reset();
        Observer.Expect('af328|text', 'If you choose XMLport format Fixed Text or Variable Text, then the root element must have source type Text.');
        Observer.Expect('af328|code', 'XmlPortInvalidNodeType');
        Observer.Expect('log', 'init 1;init done;prePort 1;prePort done;');
        Observer.Expect('rows', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_EmptySource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        Commit(); // an empty committed state: the asserterror below rolls back to it
        Ctl.Reset();
        asserterror ImportTrig('');
        Observer.ObserveError('af343');
        Observer.Observe('log', Ctl.Take());
        Observer.Observe('rows', Helper.DumpItems());
        Ctl.Reset();
        Observer.Expect('af343|text', 'Cannot import the specified XML document because the file is empty.');
        Observer.Expect('af343|code', 'XmlPortData');
        Observer.Expect('log', 'init 1;init done;');
        Observer.Expect('rows', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Import_Skip()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport2(Observer, 'getRec2', 'getRec', 'skip', 2);
        ArmedImport2(Observer, 'beforeIns2', 'beforeIns', 'skip', 2);
        ArmedImport2(Observer, 'afterIns2', 'afterIns', 'skip', 2);
        ArmedImport2(Observer, 'idAfter2', 'idAfter', 'skip', 2);
        ArmedImport2(Observer, 'nameAfter2', 'nameAfter', 'skip', 2);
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
        ArmedImport2(Observer, 'getRec2', 'getRec', 'break', 2);
        ArmedImport2(Observer, 'beforeIns2', 'beforeIns', 'break', 2);
        ArmedImport2(Observer, 'afterIns2', 'afterIns', 'break', 2);
        ArmedImport2(Observer, 'idAfter2', 'idAfter', 'break', 2);
        ArmedImport2(Observer, 'nameAfter2', 'nameAfter', 'break', 2);
        Observer.Expect('getRec2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('getRec2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Expect('beforeIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2 break;postPort 1;postPort done;');
        Observer.Expect('beforeIns2 rows', '[1=Alpha/0;]');
        Observer.Expect('afterIns2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2;nameAfter done;beforeIns 2;beforeIns done;afterIns 2 break;postPort 1;postPort done;');
        Observer.Expect('afterIns2 rows', '[1=Alpha/0;2=Beta/0;]');
        Observer.Expect('idAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2 break;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 2;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('idAfter2 rows', '[1=Alpha/0;2=/0;3=Gamma/0;]');
        Observer.Expect('nameAfter2 log', 'init 1;init done;prePort 1;prePort done;idAfter 1;idAfter done;nameAfter 1;nameAfter done;beforeIns 1;beforeIns done;afterIns 1;afterIns done;idAfter 2;idAfter done;nameAfter 2 break;beforeIns 2;beforeIns done;afterIns 2;afterIns done;idAfter 3;idAfter done;nameAfter 3;nameAfter done;beforeIns 3;beforeIns done;afterIns 3;afterIns done;postPort 1;postPort done;');
        Observer.Expect('nameAfter2 rows', '[1=Alpha/0;2=Beta/0;3=Gamma/0;]');
        Observer.Verify();
    end;





    [Test]
    procedure P112_Import_BreakUnbound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArmedImport2(Observer, 'getRec2', 'getRec', 'unbound', 2);
        ArmedImport2(Observer, 'beforeIns2', 'beforeIns', 'unbound', 2);
        ArmedImport2(Observer, 'idAfter2', 'idAfter', 'unbound', 2);
        ArmedImport2(Observer, 'nameAfter2', 'nameAfter', 'unbound', 2);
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
        ArmedImport2(Observer, 'getRec2', 'getRec', 'quit', 2);
        ArmedImport2(Observer, 'beforeIns2', 'beforeIns', 'quit', 2);
        ArmedImport2(Observer, 'idAfter2', 'idAfter', 'quit', 2);
        ArmedImport2(Observer, 'nameAfter2', 'nameAfter', 'quit', 2);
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
        ArmedImport2(Observer, 'preItem skip', 'preItem', 'skip', 1);
        ArmedImport2(Observer, 'preItem break', 'preItem', 'break', 1);
        ArmedImport2(Observer, 'preItem quit', 'preItem', 'quit', 1);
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
        asserterror ArmedImport(Observer, 'init skip', 'init', 'skip', 1);
        Observer.ObserveError('af540');
        ArmedImport(Observer, 'init quit', 'init', 'quit', 1);
        Observer.Expect('af540|text', 'If you choose XMLport format Fixed Text or Variable Text, then the root element must have source type Text.');
        Observer.Expect('af540|code', 'XmlPortInvalidNodeType');
        Observer.Expect('init quit log', 'init 1 quit;');
        Observer.Expect('init quit rows', '[]');
        Observer.Verify();
    end;
}
