// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: P112Fix.al (tables 71831-71833, helper 71834), SingleInstance log 71840 (used only by test codeunit 71843), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlPort (Format VariableText) triggers OnInitXmlPort, OnPreXmlItem, OnBeforePassField, OnAfterAssignField on export and import: order, effect of changing the record in them, and of currXMLport.Skip / Break / BreakUnbound / Quit in them on the exported text and the imported rows
// BC versions: 29 (27 and 28 by CI)

codeunit 56450 "LT P112 Csv Tests Arithmetic"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Ctl: Codeunit "LT P112 Csv Ctl";
        Helper: Codeunit "LT P112 Helper";

    local procedure ExportMod(): Text
    var
        Xp: XmlPort "LT P112 Csv Mod";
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
        Xp: XmlPort "LT P112 Csv Mod";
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
        Observer.Observe('csv', ExportMod());
        Observer.Observe('rows after', Helper.DumpItems());
        Observer.Expect('csv', '"1","xAlpha","1010"<LF>"2","xBeta","1020"');
        Observer.Expect('rows after', '[1=Alpha/10;2=Beta/20;]');
        Observer.Verify();
    end;

    [Test]
    procedure P112_Mod_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Wipe();
        asserterror ImportMod('1,Alpha,10' + Helper.Chr(10) + '2,Beta,20');
        Observer.ObserveError('af397');
        Observer.Expect('af397|text', 'If you choose XMLport format Fixed Text or Variable Text, then the root element must have source type Text.');
        Observer.Expect('af397|code', 'XmlPortInvalidNodeType');
        Observer.Verify();
    end;
}
