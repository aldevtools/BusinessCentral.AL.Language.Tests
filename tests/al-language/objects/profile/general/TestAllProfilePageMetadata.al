// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-customization-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); ProfilePageMetadataFixtures.al (pages 86413 to 86417, profiles PMD *); XApp A PmdXaObjects.al (pages 54075 and 54076)
// Area: the rows of the system table "All Profile Page Metadata" (2000000246). Which page customizations of a profile it lists, for profiles,
//   profile extensions and page customizations of this app and of a dependency app; tenant profiles; filters, order, Get, RecordRef and writes.
//   A Query over this table is measured in https://github.com/aldevtools/BusinessCentral.AL.Language.Tests/pull/2777.
// Results: still measuring; every test ends with Observer.Finish, so it fails and prints what BC answers.
// A row is written as: App Name (App ID) / Profile App Name (Profile App ID) / Profile ID / page; publishers follow between [ ].
// BC versions: 27.5+
codeunit 86418 "PMD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure AllProfilePageMetadata_Profile_NoCustomization()
    // Question: a profile without the property Customizations.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD NONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_OneCustomization()
    // Question: a profile that lists one page customization.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_TwoCustomizations()
    // Question: a profile that lists two page customizations, not in the order of the page ids.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD TWO'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_CustomizationWithoutChanges()
    // Question: a page customization with an empty body.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD NO CHANGES'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_BaseApplicationPage()
    // Question: a page customization of a page of the Base Application.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD BASE PAGE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_PageOfDependencyApp()
    // Question: a page customization of a page of a dependency app.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA PAGE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_Enabled()
    // Question: an enabled profile that shares its page customization with other profiles.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD ENABLED'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_ProfileExtension_SameApp()
    // Question: a profile extension of the same app adds a second page customization.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD EXTENDED'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_ProfileExtension_SameApp_OnlyCustomization()
    // Question: only the profile extension lists a page customization.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD EXT ONLY'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_DependencyProfile_OwnCustomization()
    // Question: a profile of a dependency app with a page customization of that app.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA PLAIN'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_DependencyProfile_ExtendedByThisApp()
    // Question: this app extends a profile of a dependency app that has its own page customization.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA EXTENDED'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_DependencyProfile_ExtendedByThisApp_OnlyCustomization()
    // Question: this app adds the only page customization to a profile of a dependency app.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA EMPTY'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_NotDeclared()
    // Question: a profile id that no app declares.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD NO SUCH PROFILE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Page_CustomizationInNoProfile()
    // Question: a page customization that no profile lists.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Page ID", Page::"PMD Card Unlisted");
        Observer.Observe('rows', DescribeAll(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Page_FilterOnPage()
    // Question: all rows of one page, over every profile.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Page ID", Page::"PMD Card A");
        Observer.Observe('rows', DescribeAll(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_AllKeyFields()
    // Question: IsEmpty under a filter on the four key fields, for a page the profile customizes and for one it does not.
    begin
        Initialize();

        Observer.Observe('customized', Format(Customizes('PMD TWO', Page::"PMD Card A"), 0, 9));
        Observer.Observe('also customized', Format(Customizes('PMD TWO', Page::"PMD Card B"), 0, 9));
        Observer.Observe('other page', Format(Customizes('PMD TWO', Page::"PMD Card C"), 0, 9));
        Observer.Observe('base page', Format(Customizes('PMD BASE PAGE', Page::"Shipping Agents"), 0, 9));
        Observer.Observe('profile without', Format(Customizes('PMD NONE', Page::"PMD Card A"), 0, 9));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_AppId()
    // Question: a filter on "App ID" of this app and of the dependency app.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Row.SetRange("App ID", ThisApp());
        Observer.Observe('this app', DescribeShort(Row));
        Row.SetRange("App ID", XAppA());
        Observer.Observe('dependency app', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_ProfileAppId()
    // Question: a filter on "Profile App ID" of this app and of the dependency app.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Row.SetRange("Profile App ID", ThisApp());
        Observer.Observe('this app', DescribeShort(Row));
        Row.SetRange("Profile App ID", XAppA());
        Observer.Observe('dependency app', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_NameFields()
    // Question: filters on the four name and publisher fields.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD XA *');
        Row.SetRange("App Name", 'AL Language XApp A');
        Observer.Observe('App Name', DescribeShort(Row));
        Row.SetRange("App Name");
        Row.SetRange("Profile App Name", 'AL Language XApp A');
        Observer.Observe('Profile App Name', DescribeShort(Row));
        Row.SetRange("Profile App Name");
        Row.SetRange("App Publisher", 'AL Language');
        Observer.Observe('App Publisher', DescribeShort(Row));
        Row.SetRange("App Publisher");
        Row.SetRange("Profile App Publisher", 'No such publisher');
        Observer.Observe('Profile App Publisher', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_PageRange()
    // Question: a filter with a range and a filter with a list on "Page ID".
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Profile ID", 'PMD TWO');
        Row.SetRange("Page ID", Page::"PMD Card A", Page::"PMD Card B");
        Observer.Observe('range', DescribeShort(Row));
        Row.SetFilter("Page ID", '%1|%2', Page::"PMD Card B", Page::"PMD Card C");
        Observer.Observe('list', DescribeShort(Row));
        Row.SetFilter("Page ID", '<>%1', Page::"PMD Card B");
        Observer.Observe('not', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_LowerCaseProfileId()
    // Question: the profile id in lower case.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Profile ID", 'pmd two');
        Observer.Observe('SetRange', DescribeShort(Row));
        Row.SetFilter("Profile ID", 'pmd two');
        Observer.Observe('SetFilter', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Count_AgreesWithRows()
    // Question: Count, CountApprox and IsEmpty.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Profile ID", 'PMD TWO');
        Observer.Observe('Count', Format(Row.Count(), 0, 9));
        Observer.Observe('CountApprox', Format(Row.CountApprox(), 0, 9));
        Observer.Observe('IsEmpty', Format(Row.IsEmpty(), 0, 9));
        Row.SetRange("Profile ID", 'PMD NONE');
        Observer.Observe('none Count', Format(Row.Count(), 0, 9));
        Observer.Observe('none IsEmpty', Format(Row.IsEmpty(), 0, 9));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Order_FindSetAndDescending()
    // Question: the order of the rows, ascending and descending, and FindFirst and FindLast.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Observer.Observe('ascending', DescribeShort(Row));
        Row.FindFirst();
        Observer.Observe('first', Short(Row));
        Row.FindLast();
        Observer.Observe('last', Short(Row));
        Row.Ascending(false);
        Observer.Observe('descending', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Order_SetCurrentKeyPageId()
    // Question: SetCurrentKey on a field that no key starts with.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Observer.Observe('SetCurrentKey', Format(Row.SetCurrentKey("Page ID"), 0, 9));
        Observer.Observe('rows', DescribeShort(Row));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Get_ByPrimaryKey()
    // Question: Get of a row that exists and of four that do not.
    var
        Row: Record "All Profile Page Metadata";
        EmptyGuid: Guid;
    begin
        Initialize();

        Observer.Observe('row', Format(Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A"), 0, 9));
        Observer.Observe('columns', Describe(Row));
        Clear(Row);
        Observer.Observe('other page', Format(Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card B"), 0, 9));
        Observer.Observe('other profile', Format(Row.Get(ThisApp(), ThisApp(), 'PMD NONE', Page::"PMD Card A"), 0, 9));
        Observer.Observe('extension row', Format(Row.Get(ThisApp(), XAppA(), 'PMD XA EXTENDED', Page::"PMD Card A"), 0, 9));
        Observer.Observe('apps swapped', Format(Row.Get(XAppA(), ThisApp(), 'PMD XA EXTENDED', Page::"PMD Card A"), 0, 9));
        Observer.Observe('empty app', Format(Row.Get(EmptyGuid, ThisApp(), 'PMD ONE', Page::"PMD Card A"), 0, 9));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Get_NoRow_Throws()
    // Question: Get without a return value of a row that does not exist.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        asserterror Row.Get(ThisApp(), ThisApp(), 'PMD NONE', Page::"PMD Card A");
        Observer.ObserveError('Get');
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_RecordRef_ReadsRows()
    // Question: the same rows through a RecordRef opened with the table number.
    var
        Ref: RecordRef;
    begin
        Initialize();

        Ref.Open(2000000246);
        Ref.Field(3).SetRange('PMD TWO');
        Observer.Observe('Name', Ref.Name());
        Observer.Observe('Count', Format(Ref.Count(), 0, 9));
        if Ref.FindSet() then
            repeat
                Observer.Observe('page', PageName(Ref.Field(4).Value()));
            until Ref.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_CopyProfile_TwoCustomizations()
    // Question: a tenant copy of a profile with two page customizations, and after the copy is deleted.
    var
        Profile: Record "All Profile";
        Copied: Record "All Profile";
        PersonalizationMgt: Codeunit "Conf./Personalization Mgt.";
        EmptyGuid: Guid;
    begin
        Initialize();

        if Profile.Get(Profile.Scope::Tenant, EmptyGuid, 'PMD COPY') then
            Profile.Delete();
        Profile.Get(Profile.Scope::Tenant, ThisApp(), 'PMD TWO');
        PersonalizationMgt.CopyProfile(Profile, 'PMD COPY', 'PMD COPY', Copied);
        Observer.Observe('copy', RowsOf('PMD COPY'));
        Observer.Observe('source', RowsOf('PMD TWO'));
        Profile.Get(Profile.Scope::Tenant, EmptyGuid, 'PMD COPY');
        Profile.Delete();
        Observer.Observe('after delete', RowsOf('PMD COPY'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_TenantProfile_Inserted()
    // Question: a tenant profile that AL code inserts.
    var
        Profile: Record "All Profile";
        EmptyGuid: Guid;
    begin
        Initialize();

        if Profile.Get(Profile.Scope::Tenant, EmptyGuid, 'PMD TENANT') then
            Profile.Delete();
        Clear(Profile);
        Profile.Scope := Profile.Scope::Tenant;
        Profile."Profile ID" := 'PMD TENANT';
        Profile."Role Center ID" := Page::"PMD Role Center";
        Profile.Enabled := false;
        Profile.Insert();
        Observer.Observe('rows', RowsOf('PMD TENANT'));
        Profile.Delete();
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Insert_NewRow()
    // Question: Insert of a row.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row."App ID" := ThisApp();
        Row."Profile App ID" := ThisApp();
        Row."Profile ID" := 'PMD NONE';
        Row."Page ID" := Page::"PMD Card A";
        asserterror Row.Insert();
        Observer.ObserveError('Insert');
        Observer.Observe('rows', RowsOf('PMD NONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Modify_ExistingRow()
    // Question: Modify of a row.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A");
        Row."App Name" := 'Changed';
        asserterror Row.Modify();
        Observer.ObserveError('Modify');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Delete_ExistingRow()
    // Question: Delete of a row.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A");
        asserterror Row.Delete();
        Observer.ObserveError('Delete');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_Rename_ExistingRow()
    // Question: Rename of a row.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A");
        asserterror Row.Rename(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card B");
        Observer.ObserveError('Rename');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_DeleteAll_FilteredRows()
    // Question: DeleteAll under a filter that holds one row.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Profile ID", 'PMD ONE');
        asserterror Row.DeleteAll();
        Observer.ObserveError('DeleteAll');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Finish();
    end;

    [Test]
    procedure AllProfilePageMetadata_TemporaryRecord_InsertAndRead()
    // Question: a temporary record of the table: empty at first, then writable.
    var
        TempRow: Record "All Profile Page Metadata" temporary;
    begin
        Initialize();

        Observer.Observe('empty', Format(TempRow.IsEmpty(), 0, 9));
        TempRow."App ID" := ThisApp();
        TempRow."Profile App ID" := ThisApp();
        TempRow."Profile ID" := 'pmd temp';
        TempRow."Page ID" := Page::"PMD Card A";
        Observer.Observe('Insert', Format(TempRow.Insert(), 0, 9));
        Observer.Observe('rows', DescribeAll(TempRow));
        Observer.Observe('table', RowsOf('PMD TEMP'));
        Observer.Finish();
    end;

    local procedure Initialize()
    begin
        Observer.Discard();
        ClearLastError();
    end;

    local procedure ThisApp(): Guid
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        exit(Info.Id());
    end;

    local procedure XAppA() Id: Guid
    begin
        Evaluate(Id, '{cd6a4292-f27b-4af9-89bc-15a5956f5c71}');
    end;

    local procedure Customizes(ProfileId: Code[30]; PageId: Integer): Boolean
    var
        Row: Record "All Profile Page Metadata";
    begin
        Row.SetRange("App ID", ThisApp());
        Row.SetRange("Profile App ID", ThisApp());
        Row.SetRange("Profile ID", ProfileId);
        Row.SetRange("Page ID", PageId);
        exit(not Row.IsEmpty());
    end;

    local procedure RowsOf(ProfileId: Code[30]): Text
    var
        Row: Record "All Profile Page Metadata";
    begin
        Row.SetRange("Profile ID", ProfileId);
        exit(DescribeAll(Row));
    end;

    local procedure DescribeAll(var Row: Record "All Profile Page Metadata") Result: Text
    begin
        if Row.FindSet() then
            repeat
                Result += Describe(Row) + '; ';
            until Row.Next() = 0;
    end;

    local procedure Describe(var Row: Record "All Profile Page Metadata"): Text
    begin
        exit(
            Row."App Name" + ' (' + AppText(Row."App ID") + ') [' + Row."App Publisher" + '] / ' +
            Row."Profile App Name" + ' (' + AppText(Row."Profile App ID") + ') [' + Row."Profile App Publisher" + '] / ' +
            Row."Profile ID" + ' / ' + PageName(Row."Page ID"));
    end;

    local procedure DescribeShort(var Row: Record "All Profile Page Metadata") Result: Text
    begin
        if Row.FindSet() then
            repeat
                Result += Short(Row) + '; ';
            until Row.Next() = 0;
    end;

    local procedure Short(var Row: Record "All Profile Page Metadata"): Text
    begin
        exit(AppText(Row."App ID") + '/' + AppText(Row."Profile App ID") + '/' + Row."Profile ID" + '/' + PageName(Row."Page ID"));
    end;

    local procedure AppText(Id: Guid): Text
    begin
        if IsNullGuid(Id) then
            exit('empty');
        if Id = ThisApp() then
            exit('main');
        if Id = XAppA() then
            exit('XA');
        exit(Format(Id));
    end;

    local procedure PageName(PageId: Integer): Text
    begin
        case PageId of
            Page::"PMD Card A":
                exit('A');
            Page::"PMD Card B":
                exit('B');
            Page::"PMD Card C":
                exit('C');
            Page::"PMD Card Unlisted":
                exit('Unlisted');
            Page::"PMD Xa Card":
                exit('XaCard');
            Page::"Shipping Agents":
                exit('Shipping Agents');
        end;
        exit(Format(PageId, 0, 9));
    end;
}
