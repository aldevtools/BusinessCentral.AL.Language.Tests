// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-customization-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); ProfilePageMetadataFixtures.al (pages 86413 to 86417, profiles PMD *); XApp A PmdXaObjects.al (pages 54075 and 54076)
// Area: the rows of the system table "All Profile Page Metadata" (2000000246). Which page customizations of a profile it lists, for profiles,
//   profile extensions and page customizations of this app and of a dependency app; tenant profiles; filters, order, Get, RecordRef and writes.
//   A Query over this table is measured in https://github.com/aldevtools/BusinessCentral.AL.Language.Tests/pull/2777.
// Results: measured on BC 27.5, 28.5 and 29.0, all alike.
//   A row is one page customization in one profile. App ID is the app that lists the customization (the profile or its extension);
//   Profile App ID is the app of the profile. The table is read-only and a tenant copy of a profile has rows of its own.
// A row is written as: App Name (App ID) / Profile App Name (Profile App ID) / Profile ID / page; publishers follow between [ ].
// BC versions: 27.5+
codeunit 86418 "PMD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure AllProfilePageMetadata_Profile_NoCustomization_NoRow()
    // CLAIM: a profile without the property Customizations has no row.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD NONE'));
        Observer.Observe('row of PMD ONE', RowsOf('PMD ONE'));
        Observer.Expect('rows', '');
        Observer.Expect('row of PMD ONE', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_OneCustomization_OneRow()
    // CLAIM: a profile that lists one page customization has one row, with this app in both app columns and the customized page as Page ID.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_TwoCustomizations_TwoRowsByPageId()
    // CLAIM: a profile has one row per page customization, read in the order of the page ids and not in the order of the property.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD TWO'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD TWO / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD TWO / B; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_CustomizationWithoutChanges_OneRow()
    // CLAIM: a page customization with an empty body has a row too.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD NO CHANGES'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD NO CHANGES / C; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_BaseApplicationPage_OneRowOfThisApp()
    // CLAIM: a page customization of a Base Application page has a row with the app of the customization, not the app of the page.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD BASE PAGE'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD BASE PAGE / Shipping Agents; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_PageOfDependencyApp_OneRowOfThisApp()
    // CLAIM: a page customization of a page of a dependency app has a row with the app of the customization, not the app of the page.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA PAGE'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD XA PAGE / XaCard; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_Enabled_OneRow()
    // CLAIM: an enabled profile has the same row as a disabled one.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD ENABLED'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ENABLED / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_ProfileExtension_SameApp_TwoRows()
    // CLAIM: the page customization of a profile extension is a row of the profile that it extends, next to the row of the profile itself.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD EXTENDED'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD EXTENDED / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD EXTENDED / B; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_ProfileExtension_SameApp_OnlyCustomization_OneRow()
    // CLAIM: a profile without own page customizations has the row that its profile extension adds.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD EXT ONLY'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD EXT ONLY / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_DependencyProfile_OwnCustomization_OneRowOfThatApp()
    // CLAIM: a profile of a dependency app has its row with the dependency app in both app columns.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA PLAIN'));
        Observer.Expect('rows', 'AL Language XApp A (XA) [AL Language] / AL Language XApp A (XA) [AL Language] / PMD XA PLAIN / XaCard; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_DependencyProfile_ExtendedByThisApp_TwoRowsTwoApps()
    // CLAIM: App ID is the app that lists the page customization (the extension: this app) and Profile App ID is the app of the profile.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA EXTENDED'));
        Observer.Expect('rows', 'AL Language XApp A (XA) [AL Language] / AL Language XApp A (XA) [AL Language] / PMD XA EXTENDED / XaCard; AL Language Coverage Tests (main) [AL Language] / AL Language XApp A (XA) [AL Language] / PMD XA EXTENDED / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_DependencyProfile_ExtendedByThisApp_OnlyCustomization_OneRowOfThisApp()
    // CLAIM: the only row has this app as App ID and the dependency app as Profile App ID.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD XA EMPTY'));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language XApp A (XA) [AL Language] / PMD XA EMPTY / B; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Profile_NotDeclared_NoRow()
    // CLAIM: a profile id that no app declares has no row.
    begin
        Initialize();

        Observer.Observe('rows', RowsOf('PMD NO SUCH PROFILE'));
        Observer.Observe('row of PMD ONE', RowsOf('PMD ONE'));
        Observer.Expect('rows', '');
        Observer.Expect('row of PMD ONE', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Page_CustomizationInNoProfile_NoRow()
    // CLAIM: a page customization that no profile lists has no row.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Page ID", Page::"PMD Card Unlisted");
        Observer.Observe('rows', DescribeAll(Row));
        Observer.Observe('row of PMD ONE', RowsOf('PMD ONE'));
        Observer.Expect('rows', '');
        Observer.Expect('row of PMD ONE', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Page_FilterOnPage_OneRowPerProfile()
    // CLAIM: a page has one row for each profile that customizes it, also when the profiles share the page customization.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Page ID", Page::"PMD Card A");
        Observer.Observe('rows', DescribeAll(Row));
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language XApp A (XA) [AL Language] / PMD XA EXTENDED / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ENABLED / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD EXT ONLY / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD EXTENDED / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD TWO / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_AllKeyFields_FindsCustomizedPagesOnly()
    // CLAIM: a filter on the four key fields finds a row for each page the profile customizes, and none for another page or profile.
    begin
        Initialize();

        Observer.Observe('customized', Format(Customizes('PMD TWO', Page::"PMD Card A"), 0, 9));
        Observer.Observe('also customized', Format(Customizes('PMD TWO', Page::"PMD Card B"), 0, 9));
        Observer.Observe('other page', Format(Customizes('PMD TWO', Page::"PMD Card C"), 0, 9));
        Observer.Observe('base page', Format(Customizes('PMD BASE PAGE', Page::"Shipping Agents"), 0, 9));
        Observer.Observe('profile without', Format(Customizes('PMD NONE', Page::"PMD Card A"), 0, 9));
        Observer.Expect('customized', 'true');
        Observer.Expect('also customized', 'true');
        Observer.Expect('other page', 'false');
        Observer.Expect('base page', 'true');
        Observer.Expect('profile without', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_AppId_AppOfTheCustomization()
    // CLAIM: App ID filters on the app that lists the page customization, also for a profile of another app.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Row.SetRange("App ID", ThisApp());
        Observer.Observe('this app', DescribeShort(Row));
        Row.SetRange("App ID", XAppA());
        Observer.Observe('dependency app', DescribeShort(Row));
        Observer.Expect('this app', 'main/XA/PMD XA EMPTY/B; main/XA/PMD XA EXTENDED/A; main/main/PMD BASE PAGE/Shipping Agents; main/main/PMD ENABLED/A; main/main/PMD EXT ONLY/A; main/main/PMD EXTENDED/A; main/main/PMD EXTENDED/B; main/main/PMD NO CHANGES/C; main/main/PMD ONE/A; main/main/PMD TWO/A; main/main/PMD TWO/B; main/main/PMD XA PAGE/XaCard; ');
        Observer.Expect('dependency app', 'XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_ProfileAppId_AppOfTheProfile()
    // CLAIM: Profile App ID filters on the app that declares the profile.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Row.SetRange("Profile App ID", ThisApp());
        Observer.Observe('this app', DescribeShort(Row));
        Row.SetRange("Profile App ID", XAppA());
        Observer.Observe('dependency app', DescribeShort(Row));
        Observer.Expect('this app', 'main/main/PMD BASE PAGE/Shipping Agents; main/main/PMD ENABLED/A; main/main/PMD EXT ONLY/A; main/main/PMD EXTENDED/A; main/main/PMD EXTENDED/B; main/main/PMD NO CHANGES/C; main/main/PMD ONE/A; main/main/PMD TWO/A; main/main/PMD TWO/B; main/main/PMD XA PAGE/XaCard; ');
        Observer.Expect('dependency app', 'XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; main/XA/PMD XA EMPTY/B; main/XA/PMD XA EXTENDED/A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_NameFields_MatchTheAppColumns()
    // CLAIM: the name and publisher fields filter on the names of the same two apps.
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
        Observer.Expect('App Name', 'XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; ');
        Observer.Expect('Profile App Name', 'XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; main/XA/PMD XA EMPTY/B; main/XA/PMD XA EXTENDED/A; ');
        Observer.Expect('App Publisher', 'XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; main/XA/PMD XA EMPTY/B; main/XA/PMD XA EXTENDED/A; main/main/PMD XA PAGE/XaCard; ');
        Observer.Expect('Profile App Publisher', '');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_PageRange_Applied()
    // CLAIM: a range, a list and a not-equal filter on Page ID apply.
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
        Observer.Expect('range', 'main/main/PMD TWO/A; main/main/PMD TWO/B; ');
        Observer.Expect('list', 'main/main/PMD TWO/B; ');
        Observer.Expect('not', 'main/main/PMD TWO/A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Filter_LowerCaseProfileId_Matches()
    // CLAIM: a Profile ID in lower case finds the rows, through SetRange and SetFilter.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Profile ID", 'pmd two');
        Observer.Observe('SetRange', DescribeShort(Row));
        Row.SetFilter("Profile ID", 'pmd two');
        Observer.Observe('SetFilter', DescribeShort(Row));
        Observer.Expect('SetRange', 'main/main/PMD TWO/A; main/main/PMD TWO/B; ');
        Observer.Expect('SetFilter', 'main/main/PMD TWO/A; main/main/PMD TWO/B; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Count_AgreesWithRows_Agrees()
    // CLAIM: Count, CountApprox and IsEmpty agree with the rows.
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
        Observer.Expect('Count', '2');
        Observer.Expect('CountApprox', '2');
        Observer.Expect('IsEmpty', 'false');
        Observer.Expect('none Count', '0');
        Observer.Expect('none IsEmpty', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Order_FindSetAndDescending_KeyOrder()
    // CLAIM: the rows come in the order App ID, Profile App ID, Profile ID, Page ID; of the two apps the one with the lower last Guid group comes first; descending is the reverse.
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
        Observer.Expect('ascending', 'XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; main/XA/PMD XA EMPTY/B; main/XA/PMD XA EXTENDED/A; main/main/PMD BASE PAGE/Shipping Agents; main/main/PMD ENABLED/A; main/main/PMD EXT ONLY/A; main/main/PMD EXTENDED/A; main/main/PMD EXTENDED/B; main/main/PMD NO CHANGES/C; main/main/PMD ONE/A; main/main/PMD TWO/A; main/main/PMD TWO/B; main/main/PMD XA PAGE/XaCard; ');
        Observer.Expect('first', 'XA/XA/PMD XA EXTENDED/XaCard');
        Observer.Expect('last', 'main/main/PMD XA PAGE/XaCard');
        Observer.Expect('descending', 'main/main/PMD XA PAGE/XaCard; main/main/PMD TWO/B; main/main/PMD TWO/A; main/main/PMD ONE/A; main/main/PMD NO CHANGES/C; main/main/PMD EXTENDED/B; main/main/PMD EXTENDED/A; main/main/PMD EXT ONLY/A; main/main/PMD ENABLED/A; main/main/PMD BASE PAGE/Shipping Agents; main/XA/PMD XA EXTENDED/A; main/XA/PMD XA EMPTY/B; XA/XA/PMD XA PLAIN/XaCard; XA/XA/PMD XA EXTENDED/XaCard; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Order_SetCurrentKeyPageId_PageIdThenKey()
    // CLAIM: SetCurrentKey("Page ID") returns true and sorts by the page id, then by the key.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetFilter("Profile ID", 'PMD *');
        Observer.Observe('SetCurrentKey', Format(Row.SetCurrentKey("Page ID"), 0, 9));
        Observer.Observe('rows', DescribeShort(Row));
        Observer.Expect('SetCurrentKey', 'true');
        Observer.Expect('rows', 'main/main/PMD BASE PAGE/Shipping Agents; XA/XA/PMD XA EXTENDED/XaCard; XA/XA/PMD XA PLAIN/XaCard; main/main/PMD XA PAGE/XaCard; main/XA/PMD XA EXTENDED/A; main/main/PMD ENABLED/A; main/main/PMD EXT ONLY/A; main/main/PMD EXTENDED/A; main/main/PMD ONE/A; main/main/PMD TWO/A; main/XA/PMD XA EMPTY/B; main/main/PMD EXTENDED/B; main/main/PMD TWO/B; main/main/PMD NO CHANGES/C; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Get_ByPrimaryKey_ExactKeyOnly()
    // CLAIM: Get finds a row by App ID, Profile App ID, Profile ID and Page ID, and only by those exact values.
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
        Observer.Expect('row', 'true');
        Observer.Expect('columns', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A');
        Observer.Expect('other page', 'false');
        Observer.Expect('other profile', 'false');
        Observer.Expect('extension row', 'true');
        Observer.Expect('apps swapped', 'false');
        Observer.Expect('empty app', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Get_NoRow_Throws_RecordNotFound()
    // CLAIM: Get of a missing row raises the error of a missing record, with the four key fields.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        asserterror Row.Get(ThisApp(), ThisApp(), 'PMD NONE', Page::"PMD Card A");
        Observer.ObserveError('Get');
        Observer.Expect('Get|text', 'The All Profile Page Metadata does not exist. Identification fields and values: App ID=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Profile App ID=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Profile ID=''PMD NONE'',Page ID=''86414''');
        Observer.Expect('Get|code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_RecordRef_ReadsRows_SameRows()
    // CLAIM: a RecordRef opened with 2000000246 reads the same rows.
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
        Observer.Expect('Name', 'All Profile Page Metadata');
        Observer.Expect('Count', '2');
        Observer.Expect('page', 'A');
        Observer.Expect('page', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_CopyProfile_TwoCustomizations_CopyHasOwnRows()
    // CLAIM: a tenant copy has rows of its own, with an empty Guid, "(User-created)" and "Designer" as both apps; they go when the copy is deleted.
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
        Observer.Expect('copy', '(User-created) (empty) [Designer] / (User-created) (empty) [Designer] / PMD COPY / A; (User-created) (empty) [Designer] / (User-created) (empty) [Designer] / PMD COPY / B; ');
        Observer.Expect('source', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD TWO / A; AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD TWO / B; ');
        Observer.Expect('after delete', '');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_TenantProfile_Inserted_NoRow()
    // CLAIM: a tenant profile that AL code inserts has no row.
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
        Observer.Observe('row of PMD ONE', RowsOf('PMD ONE'));
        Profile.Delete();
        Observer.Expect('rows', '');
        Observer.Expect('row of PMD ONE', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Insert_NewRow_ReadOnly()
    // CLAIM: Insert raises "The All Profile Page Metadata table is read-only."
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
        Observer.Expect('Insert|text', 'The All Profile Page Metadata table is read-only.');
        Observer.Expect('Insert|code', 'DB:Ok');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Modify_ExistingRow_ReadOnly()
    // CLAIM: Modify raises "The All Profile Page Metadata table is read-only.", and the row stays as it was.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A");
        Row."App Name" := 'Changed';
        asserterror Row.Modify();
        Observer.ObserveError('Modify');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Expect('Modify|text', 'The All Profile Page Metadata table is read-only.');
        Observer.Expect('Modify|code', 'DB:Ok');
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Delete_ExistingRow_ReadOnly()
    // CLAIM: Delete raises "The All Profile Page Metadata table is read-only.", and the row stays as it was.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A");
        asserterror Row.Delete();
        Observer.ObserveError('Delete');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Expect('Delete|text', 'The All Profile Page Metadata table is read-only.');
        Observer.Expect('Delete|code', 'DB:Ok');
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_Rename_ExistingRow_ReadOnly()
    // CLAIM: Rename raises "The All Profile Page Metadata table is read-only.", and the row stays as it was.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.Get(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card A");
        asserterror Row.Rename(ThisApp(), ThisApp(), 'PMD ONE', Page::"PMD Card B");
        Observer.ObserveError('Rename');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Expect('Rename|text', 'The All Profile Page Metadata table is read-only.');
        Observer.Expect('Rename|code', 'DB:Ok');
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_DeleteAll_FilteredRows_ReadOnly()
    // CLAIM: DeleteAll raises "The All Profile Page Metadata table is read-only.", and the row stays as it was.
    var
        Row: Record "All Profile Page Metadata";
    begin
        Initialize();

        Row.SetRange("Profile ID", 'PMD ONE');
        asserterror Row.DeleteAll();
        Observer.ObserveError('DeleteAll');
        Observer.Observe('rows', RowsOf('PMD ONE'));
        Observer.Expect('DeleteAll|text', 'The All Profile Page Metadata table is read-only.');
        Observer.Expect('DeleteAll|code', 'DB:Ok');
        Observer.Expect('rows', 'AL Language Coverage Tests (main) [AL Language] / AL Language Coverage Tests (main) [AL Language] / PMD ONE / A; ');
        Observer.Verify();
    end;

    [Test]
    procedure AllProfilePageMetadata_TemporaryRecord_InsertAndRead_Writable()
    // CLAIM: a temporary record of the table is empty at first and takes an insert, and the table itself does not change.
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
        Observer.Expect('empty', 'true');
        Observer.Expect('Insert', 'true');
        Observer.Expect('rows', ' (main) [] /  (main) [] / PMD TEMP / A; ');
        Observer.Expect('table', '');
        Observer.Verify();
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
