// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/feature-management
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: the text columns Description, Learn More Link and Description In English of the platform table "Feature Key" (2000000211) for EVERY row on BC 27.5, the sibling of
// FeatureKeyRowsReads290.al (29.0) and FeatureKeyRowsReads291.al (29.1). BaFeatureKeyTexts.al pins five keys only; PFFeatureKeyColumns.al pins the other columns.
// The tests only run on application 27.5 (the version is the last word of "Application System Constants".ApplicationVersion()); on every other version they do nothing.
// The text is per list, not per key: AdvancedTellMe reads 'Feature: Advanced Tell Me (preview)' here and 'Feature: Advanced Tell Me' on 29.0 and 29.1.
// Cells (one test each): Description, Learn More Link and Description In English of every row (Rows_DescriptionPerId, Rows_LearnMoreLinkPerId and Rows_DescriptionInEnglishPerId), Get of each id equals the scan (Rows_GetEachId_EqualsScan),
// the ids in order and the count (Rows_IdsInOrder), filters on the three text columns (Rows_FiltersOnTextColumns), the same texts through a RecordRef (Rows_RecordRefDescription, Rows_RecordRefLearnMoreLink, Rows_RecordRefDescriptionInEnglish).
// Not covered: writes on the platform table, other builds of 27.5, countries other than W1.
// BC versions: 27.5
codeunit 99990 "LT FK Texts 27.5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Applies(): Boolean
    var
        AppConstants: Codeunit "Application System Constants";
        Version: Text;
    begin
        Version := AppConstants.ApplicationVersion();
        // The text starts with the country and may carry words ('W1 27.5.54899.0', 'DE Business Central 27.5'): keep the last word, the version.
        while Version.Contains(' ') do
            Version := CopyStr(Version, StrPos(Version, ' ') + 1);
        exit((Version + '.').StartsWith('27.5.'));
    end;

    [Test]
    procedure Rows_DescriptionPerId()
    var
        FeatureKey: Record "Feature Key";
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        if FeatureKey.FindSet() then
            repeat
                Observer.Observe('desc ' + FeatureKey.ID, FeatureKey.Description);
            until FeatureKey.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure Rows_LearnMoreLinkPerId()
    var
        FeatureKey: Record "Feature Key";
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        if FeatureKey.FindSet() then
            repeat
                Observer.Observe('link ' + FeatureKey.ID, FeatureKey."Learn More Link");
            until FeatureKey.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure Rows_DescriptionInEnglishPerId()
    var
        FeatureKey: Record "Feature Key";
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        if FeatureKey.FindSet() then
            repeat
                Observer.Observe('eng ' + FeatureKey.ID, FeatureKey."Description In English");
            until FeatureKey.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure Rows_GetEachId_EqualsScan()
    var
        FeatureKey: Record "Feature Key";
        ByGet: Record "Feature Key";
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        if FeatureKey.FindSet() then
            repeat
                Clear(ByGet);
                Observer.Observe('get ' + FeatureKey.ID, Format(ByGet.Get(FeatureKey.ID)) + ' ' + Format(ByGet.Description = FeatureKey.Description) + ' ' + Format(ByGet."Learn More Link" = FeatureKey."Learn More Link") + ' ' + Format(ByGet."Description In English" = FeatureKey."Description In English"));
            until FeatureKey.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure Rows_IdsInOrder()
    var
        FeatureKey: Record "Feature Key";
        Observer: Codeunit "Probe Observer";
        Ids: Text;
    begin
        if not Applies() then
            exit;
        Observer.Observe('count', Format(FeatureKey.Count()));
        FeatureKey.FindSet();
        repeat
            Ids += FeatureKey.ID + ',';
        until FeatureKey.Next() = 0;
        Observer.Observe('ids in order', Ids);
        Observer.Finish();
    end;

    [Test]
    procedure Rows_FiltersOnTextColumns()
    var
        FeatureKey: Record "Feature Key";
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        FeatureKey.SetFilter(Description, '@*sales*');
        Observer.Observe('description sales', Format(FeatureKey.Count()));
        FeatureKey.Reset();
        FeatureKey.SetFilter("Description In English", '@*sales*');
        Observer.Observe('description in english sales', Format(FeatureKey.Count()));
        FeatureKey.Reset();
        FeatureKey.SetFilter("Description In English", 'Feature Update:*');
        Observer.Observe('description in english feature update', Format(FeatureKey.Count()));
        FeatureKey.Reset();
        FeatureKey.SetFilter("Learn More Link", 'https*');
        Observer.Observe('learn more link https', Format(FeatureKey.Count()));
        FeatureKey.Reset();
        FeatureKey.SetFilter("Learn More Link", '*linkid=2299833');
        Observer.Observe('learn more link linkid 2299833', Format(FeatureKey.Count()));
        FeatureKey.Reset();
        FeatureKey.SetFilter(Description, '*(preview)');
        Observer.Observe('description preview', Format(FeatureKey.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure Rows_RecordRefDescription()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        RecRef.Open(Database::"Feature Key");
        if RecRef.FindSet() then
            repeat
                Observer.Observe('ref desc ' + Format(RecRef.Field(1).Value()), Format(RecRef.Field(3).Value()));
            until RecRef.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure Rows_RecordRefLearnMoreLink()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        RecRef.Open(Database::"Feature Key");
        if RecRef.FindSet() then
            repeat
                Observer.Observe('ref link ' + Format(RecRef.Field(1).Value()), Format(RecRef.Field(4).Value()));
            until RecRef.Next() = 0;
        Observer.Finish();
    end;

    [Test]
    procedure Rows_RecordRefDescriptionInEnglish()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        if not Applies() then
            exit;
        RecRef.Open(Database::"Feature Key");
        if RecRef.FindSet() then
            repeat
                Observer.Observe('ref eng ' + Format(RecRef.Field(1).Value()), Format(RecRef.Field(10).Value()));
            until RecRef.Next() = 0;
        Observer.Finish();
    end;
}
