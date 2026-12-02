// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: P112Fix.al (tables 71831-71833, helper 71834), SingleInstance log 71835 (used only by test codeunit 71839), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlPort (Format Xml) triggers OnInitXmlPort, OnPreXmlItem, OnBeforePassField, OnAfterAssignField on export and import: order, effect of changing the record in them, and of currXMLport.Skip / Break / BreakUnbound / Quit in them on the exported text and the imported rows
// BC versions: 29 (27 and 28 by CI)

codeunit 56452 "LT P112 Xml Tests Arithmetic"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Ctl: Codeunit "LT P112 Xml Ctl";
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
