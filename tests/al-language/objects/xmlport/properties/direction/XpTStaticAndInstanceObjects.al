// Split from XpTStaticAndInstance.al (corpus restructure): the tests of this file that belong to objects/xmlport/properties/direction.

codeunit 50197 "LT XpT Static And Instance Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Instance_ExportAfterImportDirection()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
        Xp: XmlPort "LT XpT Xml Items";
        TB: Record "LT XpT Blob" temporary;
        OutS: OutStream;
        InS: InStream;
    begin
        Helper.Wipe();
        Helper.Seed();
        TB.Data.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        TB.Data.CreateInStream(InS);
        Xp.SetSource(InS);
        Helper.Wipe();
        Xp.Import();
        Observer.Observe('err', 'no error');
        Observer.Observe('items', Helper.DumpItems());
        Observer.Expect('err', 'no error');
        Observer.Expect('items', '1|Alpha|10|1.5|true|A|2024-01-15;2|Beta|20|2.5|false|A|2023-12-31;3|Gamma|30|3.5|true|B|;');
        Observer.Verify();
    end;
}
