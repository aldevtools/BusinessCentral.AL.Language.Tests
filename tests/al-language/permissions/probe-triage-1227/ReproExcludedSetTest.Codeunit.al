using System.Environment.Configuration;
using System.Media;
using System.TestLibraries.Security.AccessControl;

codeunit 99797 "Repro Excluded Set Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        PermissionsMock: Codeunit "Permissions Mock";

    [Test]
    procedure AnAssistedSetupIsInsertedUnderAWildcardSetWithAnExcludedSet()
    var
        GuidedExperience: Codeunit "Guided Experience";
    begin
        PermissionsMock.Start();
        PermissionsMock.SetExactPermissionSet('REPRO EXCL RUN');
        PermissionsMock.Assign('REPRO ALL BUT APP');

        GuidedExperience.InsertAssistedSetup('Repro setup', 'Repro', 'Repro', 1, ObjectType::Page, Page::"Repro Banner Stub",
            "Assisted Setup Group"::Uncategorized, '', "Video Category"::Uncategorized, '');
        PermissionsMock.Stop();

        Assert.IsTrue(GuidedExperience.Exists("Guided Experience Type"::"Assisted Setup", ObjectType::Page, Page::"Repro Banner Stub"), 'The setup is listed');
    end;
}
