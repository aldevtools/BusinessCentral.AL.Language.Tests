// Split from P112XpCsv.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50088 "LT P112 Csv Tests Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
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
