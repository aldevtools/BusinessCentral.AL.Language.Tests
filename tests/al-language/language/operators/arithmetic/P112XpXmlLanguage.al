// Split from P112XpXml.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50096 "LT P112 Xml Tests Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT P112 Helper";

    local procedure ExportMod(): Text
    var
        Xp: XmlPort "LT P112 Xml Mod";
        Row: Record "LT P112 Blob" temporary;
        OutS: OutStream;
    begin
        Row.Data.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        exit(Helper.ReadBlob(Row));
    end;

    local procedure ImportMod(Content: Text)
    var
        Xp: XmlPort "LT P112 Xml Mod";
        Row: Record "LT P112 Blob" temporary;
        InS: InStream;
    begin
        Helper.Source(Row, Content, InS);
        Xp.SetSource(InS);
        Xp.Import();
    end;

    [Test]
    procedure P112_Mod_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Alpha', 10);
        Helper.AddItem(2, 'Beta', 20);
        asserterror Observer.Observe('xml', ExportMod());
        Observer.ObserveError('af506');
        Observer.Expect('af506|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('af506|code', 'InvalidStreamData');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Mod_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        ImportMod('<Root><Item Id="1"><Name>Alpha</Name><Qty>10</Qty></Item><Item Id="2"><Name>Beta</Name><Qty>20</Qty></Item></Root>');
        Observer.Observe('rows', Helper.DumpItems());
        Observer.Expect('rows', '[1=ALPHA/20;2=BETA/40;]');
        Observer.Verify();
    end;
}
