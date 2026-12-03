// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Fixtures.al (own tables 73406-73409, helper 73430, DT runner 73450), XmlPortFixtures.al, QueryFixtures.al, Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// XmlPort static and instance API: unknown ids, repeated Import/Export, missing source or destination, Temp Blob codeunit and Blob field streams.
// BC versions: 29 (27 and 28 by CI)

codeunit 57184 "LT XpT Static And Insta Export"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Static_ExportWrongId()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        asserterror Helper.ExportText(1);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('err|code', 'InvalidStreamData');
        Observer.Verify();
    end;

    [Test]
    procedure Static_ExportNonexistentId()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        asserterror Helper.ExportText(73799);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'You tried to invoke the XmlPort object with the ID 73799 from the object LT XpT Helper. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('err|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;
}
