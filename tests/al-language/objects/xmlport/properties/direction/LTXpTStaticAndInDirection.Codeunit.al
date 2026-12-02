// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Fixtures.al (own tables 73406-73409, helper 73430, DT runner 73450), XmlPortFixtures.al, QueryFixtures.al, Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// XmlPort static and instance API: unknown ids, repeated Import/Export, missing source or destination, Temp Blob codeunit and Blob field streams.
// BC versions: 29 (27 and 28 by CI)

codeunit 57185 "LT XpT Static And In Direction"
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
