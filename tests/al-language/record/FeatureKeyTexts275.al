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
        Observer.Expect('desc AdvancedTellMe', 'Feature: Advanced Tell Me (preview)');
        Observer.Expect('desc CalcOnlyVisibleFlowFields', 'Feature: Calculate only visible FlowFields');
        Observer.Expect('desc ConcealedMaskType', 'Feature: Introduce UI support for masking sensitive data.');
        Observer.Expect('desc ConcurrentInventoryPosting', 'Feature Update: Enable multiple users to post item ledger entries and value entries at the same time');
        Observer.Expect('desc ConcurrentJobPosting', 'Feature Update: Enable multiple users to post job ledger entries at the same time');
        Observer.Expect('desc ConcurrentResourcePosting', 'Feature Update: Enable multiple users to post resource ledger entries at the same time');
        Observer.Expect('desc DisableSoapWebServicesOnMicrosoftUIPages', 'Feature: Disable SOAP web services on Microsoft UI pages');
        Observer.Expect('desc EnableMcpAccess', 'Feature: Enable MCP Server access');
        Observer.Expect('desc FinancialReportDefaults', 'Feature Update: Provides functionality for having default values for financial reports');
        Observer.Expect('desc FullTextSearch', 'Feature: Use optimized text search in lists');
        Observer.Expect('desc GLCurrencyRevaluation', 'Feature Update: Enable use of G/L currency revaluation');
        Observer.Expect('desc Manufacturing_FlushingMethod_ActivateManualWoPick', 'Feature Update: ''Manual'' flushing method without requiring pick');
        Observer.Expect('desc ReminderTermsCommunicationTexts', 'Feature Update: Use new communication texts for reminder terms');
        Observer.Expect('desc SalesPrices', 'Feature Update: New sales pricing experience');
        Observer.Expect('desc SaveValueToDatabasePromptly', 'Feature Update: Auto-save with every field change');
        Observer.Expect('desc SemanticMetadataSearch', 'Feature: Preview semantic similarity search on application metadata.');
        Observer.Verify();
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
        Observer.Expect('link AdvancedTellMe', 'https://go.microsoft.com/fwlink/?linkid=2331650');
        Observer.Expect('link CalcOnlyVisibleFlowFields', 'https://go.microsoft.com/fwlink/?linkid=2288107');
        Observer.Expect('link ConcealedMaskType', 'https://go.microsoft.com/fwlink/?linkid=2333197');
        Observer.Expect('link ConcurrentInventoryPosting', 'https://go.microsoft.com/fwlink/?linkid=2299833');
        Observer.Expect('link ConcurrentJobPosting', 'https://go.microsoft.com/fwlink/?linkid=2299833');
        Observer.Expect('link ConcurrentResourcePosting', 'https://go.microsoft.com/fwlink/?linkid=2299833');
        Observer.Expect('link DisableSoapWebServicesOnMicrosoftUIPages', 'https://go.microsoft.com/fwlink/?linkid=2312202');
        Observer.Expect('link EnableMcpAccess', 'https://go.microsoft.com/fwlink/?linkid=2336932');
        Observer.Expect('link FinancialReportDefaults', 'https://learn.microsoft.com/en-us/dynamics365/release-plan/2025wave2/smb/dynamics365-business-central/use-enhanced-financial-reporting');
        Observer.Expect('link FullTextSearch', 'https://go.microsoft.com/fwlink/?linkid=2280603');
        Observer.Expect('link GLCurrencyRevaluation', 'https://go.microsoft.com/fwlink/?linkid=2269301');
        Observer.Expect('link Manufacturing_FlushingMethod_ActivateManualWoPick', 'https://go.microsoft.com/fwlink/?linkid=2311787');
        Observer.Expect('link ReminderTermsCommunicationTexts', 'https://go.microsoft.com/fwlink/?linkid=2259668');
        Observer.Expect('link SalesPrices', 'https://go.microsoft.com/fwlink/?linkid=2136722');
        Observer.Expect('link SaveValueToDatabasePromptly', 'https://go.microsoft.com/fwlink/?linkid=2212032');
        Observer.Expect('link SemanticMetadataSearch', 'https://go.microsoft.com/fwlink/?linkid=2312404');
        Observer.Verify();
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
        Observer.Expect('eng AdvancedTellMe', 'Feature: Advanced Tell Me (preview)');
        Observer.Expect('eng CalcOnlyVisibleFlowFields', 'Feature: Calculate only visible FlowFields');
        Observer.Expect('eng ConcealedMaskType', 'Feature: Introduce UI support for masking sensitive data.');
        Observer.Expect('eng ConcurrentInventoryPosting', 'Feature Update: Enable multiple users to post item ledger entries and value entries at the same time');
        Observer.Expect('eng ConcurrentJobPosting', 'Feature Update: Enable multiple users to post job ledger entries at the same time');
        Observer.Expect('eng ConcurrentResourcePosting', 'Feature Update: Enable multiple users to post resource ledger entries at the same time');
        Observer.Expect('eng DisableSoapWebServicesOnMicrosoftUIPages', 'Feature: Disable SOAP web services on Microsoft UI pages');
        Observer.Expect('eng EnableMcpAccess', 'Feature: Enable MCP Server access');
        Observer.Expect('eng FinancialReportDefaults', 'Feature Update: Provides functionality for having default values for financial reports');
        Observer.Expect('eng FullTextSearch', 'Feature: Use optimized text search in lists');
        Observer.Expect('eng GLCurrencyRevaluation', 'Feature Update: Enable use of G/L currency revaluation');
        Observer.Expect('eng Manufacturing_FlushingMethod_ActivateManualWoPick', 'Feature Update: ''Manual'' flushing method without requiring pick');
        Observer.Expect('eng ReminderTermsCommunicationTexts', 'Feature Update: Use new communication texts for reminder terms');
        Observer.Expect('eng SalesPrices', 'Feature Update: New sales pricing experience');
        Observer.Expect('eng SaveValueToDatabasePromptly', 'Feature Update: Auto-save with every field change');
        Observer.Expect('eng SemanticMetadataSearch', 'Feature: Preview semantic similarity search on application metadata.');
        Observer.Verify();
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
        Observer.Expect('get AdvancedTellMe', 'Yes Yes Yes Yes');
        Observer.Expect('get CalcOnlyVisibleFlowFields', 'Yes Yes Yes Yes');
        Observer.Expect('get ConcealedMaskType', 'Yes Yes Yes Yes');
        Observer.Expect('get ConcurrentInventoryPosting', 'Yes Yes Yes Yes');
        Observer.Expect('get ConcurrentJobPosting', 'Yes Yes Yes Yes');
        Observer.Expect('get ConcurrentResourcePosting', 'Yes Yes Yes Yes');
        Observer.Expect('get DisableSoapWebServicesOnMicrosoftUIPages', 'Yes Yes Yes Yes');
        Observer.Expect('get EnableMcpAccess', 'Yes Yes Yes Yes');
        Observer.Expect('get FinancialReportDefaults', 'Yes Yes Yes Yes');
        Observer.Expect('get FullTextSearch', 'Yes Yes Yes Yes');
        Observer.Expect('get GLCurrencyRevaluation', 'Yes Yes Yes Yes');
        Observer.Expect('get Manufacturing_FlushingMethod_ActivateManualWoPick', 'Yes Yes Yes Yes');
        Observer.Expect('get ReminderTermsCommunicationTexts', 'Yes Yes Yes Yes');
        Observer.Expect('get SalesPrices', 'Yes Yes Yes Yes');
        Observer.Expect('get SaveValueToDatabasePromptly', 'Yes Yes Yes Yes');
        Observer.Expect('get SemanticMetadataSearch', 'Yes Yes Yes Yes');
        Observer.Verify();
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
        Observer.Expect('count', '16');
        Observer.Expect('ids in order', 'AdvancedTellMe,CalcOnlyVisibleFlowFields,ConcealedMaskType,ConcurrentInventoryPosting,ConcurrentJobPosting,ConcurrentResourcePosting,DisableSoapWebServicesOnMicrosoftUIPages,EnableMcpAccess,FinancialReportDefaults,FullTextSearch,GLCurrencyRevaluation,Manufacturing_FlushingMethod_ActivateManualWoPick,ReminderTermsCommunicationTexts,SalesPrices,SaveValueToDatabasePromptly,SemanticMetadataSearch,');
        Observer.Verify();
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
        FeatureKey.SetFilter("Learn More Link", '*2299833');
        Observer.Observe('learn more link linkid 2299833', Format(FeatureKey.Count()));
        FeatureKey.Reset();
        FeatureKey.SetFilter(Description, '*preview*');
        Observer.Observe('description preview', Format(FeatureKey.Count()));
        Observer.Expect('description sales', '1');
        Observer.Expect('description in english sales', '1');
        Observer.Expect('description in english feature update', '9');
        Observer.Expect('learn more link https', '16');
        Observer.Expect('learn more link linkid 2299833', '3');
        Observer.Expect('description preview', '1');
        Observer.Verify();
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
        Observer.Expect('ref desc AdvancedTellMe', 'Feature: Advanced Tell Me (preview)');
        Observer.Expect('ref desc CalcOnlyVisibleFlowFields', 'Feature: Calculate only visible FlowFields');
        Observer.Expect('ref desc ConcealedMaskType', 'Feature: Introduce UI support for masking sensitive data.');
        Observer.Expect('ref desc ConcurrentInventoryPosting', 'Feature Update: Enable multiple users to post item ledger entries and value entries at the same time');
        Observer.Expect('ref desc ConcurrentJobPosting', 'Feature Update: Enable multiple users to post job ledger entries at the same time');
        Observer.Expect('ref desc ConcurrentResourcePosting', 'Feature Update: Enable multiple users to post resource ledger entries at the same time');
        Observer.Expect('ref desc DisableSoapWebServicesOnMicrosoftUIPages', 'Feature: Disable SOAP web services on Microsoft UI pages');
        Observer.Expect('ref desc EnableMcpAccess', 'Feature: Enable MCP Server access');
        Observer.Expect('ref desc FinancialReportDefaults', 'Feature Update: Provides functionality for having default values for financial reports');
        Observer.Expect('ref desc FullTextSearch', 'Feature: Use optimized text search in lists');
        Observer.Expect('ref desc GLCurrencyRevaluation', 'Feature Update: Enable use of G/L currency revaluation');
        Observer.Expect('ref desc Manufacturing_FlushingMethod_ActivateManualWoPick', 'Feature Update: ''Manual'' flushing method without requiring pick');
        Observer.Expect('ref desc ReminderTermsCommunicationTexts', 'Feature Update: Use new communication texts for reminder terms');
        Observer.Expect('ref desc SalesPrices', 'Feature Update: New sales pricing experience');
        Observer.Expect('ref desc SaveValueToDatabasePromptly', 'Feature Update: Auto-save with every field change');
        Observer.Expect('ref desc SemanticMetadataSearch', 'Feature: Preview semantic similarity search on application metadata.');
        Observer.Verify();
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
        Observer.Expect('ref link AdvancedTellMe', 'https://go.microsoft.com/fwlink/?linkid=2331650');
        Observer.Expect('ref link CalcOnlyVisibleFlowFields', 'https://go.microsoft.com/fwlink/?linkid=2288107');
        Observer.Expect('ref link ConcealedMaskType', 'https://go.microsoft.com/fwlink/?linkid=2333197');
        Observer.Expect('ref link ConcurrentInventoryPosting', 'https://go.microsoft.com/fwlink/?linkid=2299833');
        Observer.Expect('ref link ConcurrentJobPosting', 'https://go.microsoft.com/fwlink/?linkid=2299833');
        Observer.Expect('ref link ConcurrentResourcePosting', 'https://go.microsoft.com/fwlink/?linkid=2299833');
        Observer.Expect('ref link DisableSoapWebServicesOnMicrosoftUIPages', 'https://go.microsoft.com/fwlink/?linkid=2312202');
        Observer.Expect('ref link EnableMcpAccess', 'https://go.microsoft.com/fwlink/?linkid=2336932');
        Observer.Expect('ref link FinancialReportDefaults', 'https://learn.microsoft.com/en-us/dynamics365/release-plan/2025wave2/smb/dynamics365-business-central/use-enhanced-financial-reporting');
        Observer.Expect('ref link FullTextSearch', 'https://go.microsoft.com/fwlink/?linkid=2280603');
        Observer.Expect('ref link GLCurrencyRevaluation', 'https://go.microsoft.com/fwlink/?linkid=2269301');
        Observer.Expect('ref link Manufacturing_FlushingMethod_ActivateManualWoPick', 'https://go.microsoft.com/fwlink/?linkid=2311787');
        Observer.Expect('ref link ReminderTermsCommunicationTexts', 'https://go.microsoft.com/fwlink/?linkid=2259668');
        Observer.Expect('ref link SalesPrices', 'https://go.microsoft.com/fwlink/?linkid=2136722');
        Observer.Expect('ref link SaveValueToDatabasePromptly', 'https://go.microsoft.com/fwlink/?linkid=2212032');
        Observer.Expect('ref link SemanticMetadataSearch', 'https://go.microsoft.com/fwlink/?linkid=2312404');
        Observer.Verify();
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
        Observer.Expect('ref eng AdvancedTellMe', 'Feature: Advanced Tell Me (preview)');
        Observer.Expect('ref eng CalcOnlyVisibleFlowFields', 'Feature: Calculate only visible FlowFields');
        Observer.Expect('ref eng ConcealedMaskType', 'Feature: Introduce UI support for masking sensitive data.');
        Observer.Expect('ref eng ConcurrentInventoryPosting', 'Feature Update: Enable multiple users to post item ledger entries and value entries at the same time');
        Observer.Expect('ref eng ConcurrentJobPosting', 'Feature Update: Enable multiple users to post job ledger entries at the same time');
        Observer.Expect('ref eng ConcurrentResourcePosting', 'Feature Update: Enable multiple users to post resource ledger entries at the same time');
        Observer.Expect('ref eng DisableSoapWebServicesOnMicrosoftUIPages', 'Feature: Disable SOAP web services on Microsoft UI pages');
        Observer.Expect('ref eng EnableMcpAccess', 'Feature: Enable MCP Server access');
        Observer.Expect('ref eng FinancialReportDefaults', 'Feature Update: Provides functionality for having default values for financial reports');
        Observer.Expect('ref eng FullTextSearch', 'Feature: Use optimized text search in lists');
        Observer.Expect('ref eng GLCurrencyRevaluation', 'Feature Update: Enable use of G/L currency revaluation');
        Observer.Expect('ref eng Manufacturing_FlushingMethod_ActivateManualWoPick', 'Feature Update: ''Manual'' flushing method without requiring pick');
        Observer.Expect('ref eng ReminderTermsCommunicationTexts', 'Feature Update: Use new communication texts for reminder terms');
        Observer.Expect('ref eng SalesPrices', 'Feature Update: New sales pricing experience');
        Observer.Expect('ref eng SaveValueToDatabasePromptly', 'Feature Update: Auto-save with every field change');
        Observer.Expect('ref eng SemanticMetadataSearch', 'Feature: Preview semantic similarity search on application metadata.');
        Observer.Verify();
    end;
}
