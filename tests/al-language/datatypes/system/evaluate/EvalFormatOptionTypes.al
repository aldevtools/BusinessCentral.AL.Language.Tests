// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021), enum 62011 "Eval Fmt Option Enum".
// Probe: Evaluate of a text into platform option types, an own Option and an own Enum, with format numbers 0, 1, 2 and 9.
//   Format numbers 0, 1, 2 and 9 gave the same result for every text. Measured on BC 28.5; every literal asserted is what that
//   run produced.
// A cell is 'T:' or 'F:' (the result of Evaluate) and Format of the variable after the call. It starts at a non-default member.
// Culture: session language 1033, set by each test and restored.
// Not measured: other session languages; SecurityFilter, AuditCategory, SecurityOperationResult, PageBackgroundTaskErrorLevel.
// BC versions: 28.5 measured (27 and 29 by CI)

enum 62011 "Eval Fmt Option Enum"
{
    value(0; "First") { Caption = 'First Caption'; }
    value(1; "Second") { Caption = 'Second Caption'; }
}

codeunit 62053 "Eval Format Option Types"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SavedLanguage: Integer;

    [Test]
    procedure TextEncodingNames()
    begin
        BeginLanguage();
        Check('TextEncoding', 'UTF8', 'T:UTF8');
        Check('TextEncoding', 'utf8', 'T:UTF8');
        Check('TextEncoding', ' UTF8 ', 'T:UTF8');
        EndLanguage();
    end;

    [Test]
    procedure TextEncodingOrdinalInRange()
    begin
        BeginLanguage();
        Check('TextEncoding', '1', 'T:UTF8');
        EndLanguage();
    end;

    [Test]
    procedure TextEncodingOrdinalOutOfRangeRejected()
    begin
        BeginLanguage();
        Check('TextEncoding', '99', 'F:UTF16');
        EndLanguage();
    end;

    [Test]
    procedure TextEncodingUnknownTextRejected()
    begin
        BeginLanguage();
        Check('TextEncoding', 'UTF-8', 'F:UTF16');
        Check('TextEncoding', 'zzz', 'F:UTF16');
        EndLanguage();
    end;

    [Test]
    procedure TextEncodingEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('TextEncoding', '', 'T:MSDos');
        EndLanguage();
    end;

    [Test]
    procedure ObjectTypeNames()
    begin
        BeginLanguage();
        Check('ObjectType', 'Report', 'T:Report');
        Check('ObjectType', 'report', 'T:Report');
        Check('ObjectType', ' Report ', 'T:Report');
        EndLanguage();
    end;

    [Test]
    procedure ObjectTypeOrdinals()
    begin
        BeginLanguage();
        Check('ObjectType', '1', 'T:Table');
        Check('ObjectType', '99', 'F:Page');
        EndLanguage();
    end;

    [Test]
    procedure ObjectTypeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('ObjectType', 'Table Data', 'F:Page');
        Check('ObjectType', 'zzz', 'F:Page');
        EndLanguage();
    end;

    [Test]
    procedure ObjectTypeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('ObjectType', '', 'T:TableData');
        EndLanguage();
    end;

    [Test]
    procedure TableConnectionTypeNames()
    begin
        BeginLanguage();
        Check('TableConnectionType', 'CRM', 'T:CRM');
        Check('TableConnectionType', 'crm', 'T:CRM');
        Check('TableConnectionType', ' CRM ', 'T:CRM');
        EndLanguage();
    end;

    [Test]
    procedure TableConnectionTypeOrdinals()
    begin
        BeginLanguage();
        Check('TableConnectionType', '1', 'T:ExternalSQL');
        Check('TableConnectionType', '99', 'F:MicrosoftGraph');
        EndLanguage();
    end;

    [Test]
    procedure TableConnectionTypeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('TableConnectionType', 'External SQL', 'F:MicrosoftGraph');
        Check('TableConnectionType', 'zzz', 'F:MicrosoftGraph');
        EndLanguage();
    end;

    [Test]
    procedure TableConnectionTypeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('TableConnectionType', '', 'T:CRM');
        EndLanguage();
    end;

    [Test]
    procedure DefaultLayoutNames()
    begin
        BeginLanguage();
        Check('DefaultLayout', 'RDLC', 'T:RDLC');
        Check('DefaultLayout', 'rdlc', 'T:RDLC');
        Check('DefaultLayout', ' RDLC ', 'T:RDLC');
        EndLanguage();
    end;

    [Test]
    procedure DefaultLayoutOrdinals()
    begin
        BeginLanguage();
        Check('DefaultLayout', '1', 'T:RDLC');
        Check('DefaultLayout', '99', 'F:Word');
        EndLanguage();
    end;

    [Test]
    procedure DefaultLayoutUnknownTextRejected()
    begin
        BeginLanguage();
        Check('DefaultLayout', 'Word Layout', 'F:Word');
        Check('DefaultLayout', 'zzz', 'F:Word');
        EndLanguage();
    end;

    [Test]
    procedure DefaultLayoutEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('DefaultLayout', '', 'T:None');
        EndLanguage();
    end;

    [Test]
    procedure ReportFormatNames()
    begin
        BeginLanguage();
        Check('ReportFormat', 'Pdf', 'T:Pdf');
        Check('ReportFormat', 'pdf', 'T:Pdf');
        Check('ReportFormat', ' Pdf ', 'T:Pdf');
        EndLanguage();
    end;

    [Test]
    procedure ReportFormatOrdinals()
    begin
        BeginLanguage();
        Check('ReportFormat', '1', 'T:Excel');
        Check('ReportFormat', '99', 'F:Word');
        EndLanguage();
    end;

    [Test]
    procedure ReportFormatUnknownTextRejected()
    begin
        BeginLanguage();
        Check('ReportFormat', 'PDF Document', 'F:Word');
        Check('ReportFormat', 'zzz', 'F:Word');
        EndLanguage();
    end;

    [Test]
    procedure ReportFormatEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('ReportFormat', '', 'T:None');
        EndLanguage();
    end;

    [Test]
    procedure VerbosityNames()
    begin
        BeginLanguage();
        Check('Verbosity', 'Warning', 'T:Warning');
        Check('Verbosity', 'warning', 'T:Warning');
        Check('Verbosity', ' Warning ', 'T:Warning');
        EndLanguage();
    end;

    [Test]
    procedure VerbosityOrdinals()
    begin
        BeginLanguage();
        Check('Verbosity', '1', 'T:Critical');
        Check('Verbosity', '99', 'F:Error');
        EndLanguage();
    end;

    [Test]
    procedure VerbosityUnknownTextRejected()
    begin
        BeginLanguage();
        Check('Verbosity', 'Critical Error', 'F:Error');
        Check('Verbosity', 'zzz', 'F:Error');
        EndLanguage();
    end;

    [Test]
    procedure VerbosityEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('Verbosity', '', 'T:Critical');
        EndLanguage();
    end;

    [Test]
    procedure DataClassificationNames()
    begin
        BeginLanguage();
        Check('DataClassification', 'CustomerContent', 'T:CustomerContent');
        Check('DataClassification', 'customercontent', 'T:CustomerContent');
        Check('DataClassification', ' CustomerContent ', 'T:CustomerContent');
        EndLanguage();
    end;

    [Test]
    procedure DataClassificationOrdinals()
    begin
        BeginLanguage();
        Check('DataClassification', '1', 'T:ToBeClassified');
        Check('DataClassification', '99', 'F:SystemMetadata');
        EndLanguage();
    end;

    [Test]
    procedure DataClassificationUnknownTextRejected()
    begin
        BeginLanguage();
        Check('DataClassification', 'Customer Content', 'F:SystemMetadata');
        Check('DataClassification', 'zzz', 'F:SystemMetadata');
        EndLanguage();
    end;

    [Test]
    procedure DataClassificationEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('DataClassification', '', 'T:CustomerContent');
        EndLanguage();
    end;

    [Test]
    procedure TransactionTypeNames()
    begin
        BeginLanguage();
        Check('TransactionType', 'Browse', 'T:Browse');
        Check('TransactionType', 'browse', 'T:Browse');
        Check('TransactionType', ' Browse ', 'T:Browse');
        EndLanguage();
    end;

    [Test]
    procedure TransactionTypeOrdinals()
    begin
        BeginLanguage();
        Check('TransactionType', '1', 'T:Update');
        Check('TransactionType', '99', 'F:Update');
        EndLanguage();
    end;

    [Test]
    procedure TransactionTypeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('TransactionType', 'Update No Locks', 'F:Update');
        Check('TransactionType', 'zzz', 'F:Update');
        EndLanguage();
    end;

    [Test]
    procedure TransactionTypeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('TransactionType', '', 'T:UpdateNoLocks');
        EndLanguage();
    end;

    [Test]
    procedure ExecutionModeNames()
    begin
        BeginLanguage();
        Check('ExecutionMode', 'Standard', 'T:Standard');
        Check('ExecutionMode', 'standard', 'T:Standard');
        Check('ExecutionMode', ' Standard ', 'T:Standard');
        EndLanguage();
    end;

    [Test]
    procedure ExecutionModeOrdinals()
    begin
        BeginLanguage();
        Check('ExecutionMode', '1', 'T:Debug');
        Check('ExecutionMode', '99', 'F:Debug');
        EndLanguage();
    end;

    [Test]
    procedure ExecutionModeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('ExecutionMode', 'Debug Mode', 'F:Debug');
        Check('ExecutionMode', 'zzz', 'F:Debug');
        EndLanguage();
    end;

    [Test]
    procedure ExecutionModeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('ExecutionMode', '', 'T:Standard');
        EndLanguage();
    end;

    [Test]
    procedure TelemetryScopeNames()
    begin
        BeginLanguage();
        Check('TelemetryScope', 'ExtensionPublisher', 'T:ExtensionPublisher');
        Check('TelemetryScope', 'extensionpublisher', 'T:ExtensionPublisher');
        EndLanguage();
    end;

    [Test]
    procedure TelemetryScopeOrdinals()
    begin
        BeginLanguage();
        Check('TelemetryScope', '1', 'T:ExtensionPublisher');
        Check('TelemetryScope', '99', 'F:All');
        EndLanguage();
    end;

    [Test]
    procedure TelemetryScopeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('TelemetryScope', 'Extension Publisher', 'F:All');
        Check('TelemetryScope', 'zzz', 'F:All');
        EndLanguage();
    end;

    [Test]
    procedure TelemetryScopeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('TelemetryScope', '', 'T:ExtensionPublisher');
        EndLanguage();
    end;

    [Test]
    procedure IsolationLevelNames()
    begin
        BeginLanguage();
        Check('IsolationLevel', 'UpdLock', 'T:UpdLock');
        Check('IsolationLevel', 'updlock', 'T:UpdLock');
        EndLanguage();
    end;

    [Test]
    procedure IsolationLevelOrdinals()
    begin
        BeginLanguage();
        Check('IsolationLevel', '1', 'T:ReadUncommitted');
        Check('IsolationLevel', '99', 'F:ReadCommitted');
        EndLanguage();
    end;

    [Test]
    procedure IsolationLevelUnknownTextRejected()
    begin
        BeginLanguage();
        Check('IsolationLevel', 'Read Committed', 'F:ReadCommitted');
        Check('IsolationLevel', 'zzz', 'F:ReadCommitted');
        EndLanguage();
    end;

    [Test]
    procedure IsolationLevelEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('IsolationLevel', '', 'T:Default');
        EndLanguage();
    end;

    [Test]
    procedure ErrorTypeNames()
    begin
        BeginLanguage();
        Check('ErrorType', 'Client', 'T:Client');
        Check('ErrorType', 'client', 'T:Client');
        EndLanguage();
    end;

    [Test]
    procedure ErrorTypeOrdinals()
    begin
        BeginLanguage();
        Check('ErrorType', '1', 'T:Internal');
        Check('ErrorType', '99', 'F:Internal');
        EndLanguage();
    end;

    [Test]
    procedure ErrorTypeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('ErrorType', 'Client Error', 'F:Internal');
        Check('ErrorType', 'zzz', 'F:Internal');
        EndLanguage();
    end;

    [Test]
    procedure ErrorTypeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('ErrorType', '', 'T:Client');
        EndLanguage();
    end;

    [Test]
    procedure ClientTypeNames()
    begin
        BeginLanguage();
        Check('ClientType', 'Phone', 'T:Phone');
        Check('ClientType', 'phone', 'T:Phone');
        EndLanguage();
    end;

    [Test]
    procedure ClientTypeOrdinals()
    begin
        BeginLanguage();
        Check('ClientType', '1', 'T:Default');
        Check('ClientType', '99', 'F:Web');
        EndLanguage();
    end;

    [Test]
    procedure ClientTypeUnknownTextRejected()
    begin
        BeginLanguage();
        Check('ClientType', 'Web Client', 'F:Web');
        Check('ClientType', 'zzz', 'F:Web');
        EndLanguage();
    end;

    [Test]
    procedure ClientTypeEmptyTextIsFirstMember()
    begin
        BeginLanguage();
        Check('ClientType', '', 'T:Current');
        EndLanguage();
    end;

    [Test]
    procedure OwnOptionNames()
    begin
        BeginLanguage();
        Check('Option', 'Beta', 'T:Beta');
        Check('Option', 'beta', 'T:Beta');
        Check('Option', ' Beta ', 'T:Beta');
        EndLanguage();
    end;

    [Test]
    procedure OwnOptionOrdinalIsNotBounded()
    begin
        BeginLanguage();
        Check('Option', '1', 'T:Beta');
        Check('Option', '99', 'T:99');
        EndLanguage();
    end;

    [Test]
    procedure OwnOptionUnknownTextRejected()
    begin
        BeginLanguage();
        Check('Option', 'Be ta', 'F:Gamma');
        Check('Option', 'zzz', 'F:Gamma');
        EndLanguage();
    end;

    [Test]
    procedure OwnOptionEmptyTextRejected()
    begin
        BeginLanguage();
        Check('Option', '', 'F:Gamma');
        EndLanguage();
    end;

    [Test]
    procedure OwnEnumNamesAndCaption()
    begin
        BeginLanguage();
        Check('Enum', 'First', 'T:First Caption');
        Check('Enum', 'first', 'T:First Caption');
        Check('Enum', ' First ', 'T:First Caption');
        Check('Enum', 'First Caption', 'T:First Caption');
        EndLanguage();
    end;

    [Test]
    procedure OwnEnumOrdinalIsNotBounded()
    begin
        BeginLanguage();
        Check('Enum', '1', 'T:Second Caption');
        Check('Enum', '99', 'T:99');
        EndLanguage();
    end;

    [Test]
    procedure OwnEnumUnknownTextRejected()
    begin
        BeginLanguage();
        Check('Enum', 'zzz', 'F:Second Caption');
        EndLanguage();
    end;

    [Test]
    procedure OwnEnumEmptyTextRejected()
    begin
        BeginLanguage();
        Check('Enum', '', 'F:Second Caption');
        EndLanguage();
    end;

    local procedure Check(Kind: Text; Input: Text; Expected: Text)
    begin
        CheckFormat(Kind, Input, 0, Expected);
        CheckFormat(Kind, Input, 1, Expected);
        CheckFormat(Kind, Input, 2, Expected);
        CheckFormat(Kind, Input, 9, Expected);
    end;

    local procedure CheckFormat(Kind: Text; Input: Text; FormatNo: Integer; Expected: Text)
    var
        Actual: Text;
    begin
        case Kind of
            'TextEncoding':
                Actual := OfTextEncoding(Input, FormatNo);
            'ObjectType':
                Actual := OfObjectType(Input, FormatNo);
            'TableConnectionType':
                Actual := OfTableConnectionType(Input, FormatNo);
            'DefaultLayout':
                Actual := OfDefaultLayout(Input, FormatNo);
            'ReportFormat':
                Actual := OfReportFormat(Input, FormatNo);
            'Verbosity':
                Actual := OfVerbosity(Input, FormatNo);
            'DataClassification':
                Actual := OfDataClassification(Input, FormatNo);
            'TransactionType':
                Actual := OfTransactionType(Input, FormatNo);
            'ExecutionMode':
                Actual := OfExecutionMode(Input, FormatNo);
            'TelemetryScope':
                Actual := OfTelemetryScope(Input, FormatNo);
            'IsolationLevel':
                Actual := OfIsolationLevel(Input, FormatNo);
            'ErrorType':
                Actual := OfErrorType(Input, FormatNo);
            'ClientType':
                Actual := OfClientType(Input, FormatNo);
            'Option':
                Actual := OfOption(Input, FormatNo);
            'Enum':
                Actual := OfEnum(Input, FormatNo);
        end;
        Assert.AreEqual(Expected, Actual, StrSubstNo('%1 [%2] format %3', Kind, Input, FormatNo));
    end;

    local procedure Flag(Ok: Boolean): Text
    begin
        if Ok then
            exit('T:');
        exit('F:');
    end;

    local procedure OfTextEncoding(Input: Text; FormatNo: Integer): Text
    var
        V: TextEncoding;
        Ok: Boolean;
    begin
        V := TextEncoding::UTF16;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfObjectType(Input: Text; FormatNo: Integer): Text
    var
        V: ObjectType;
        Ok: Boolean;
    begin
        V := ObjectType::Page;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfTableConnectionType(Input: Text; FormatNo: Integer): Text
    var
        V: TableConnectionType;
        Ok: Boolean;
    begin
        V := TableConnectionType::MicrosoftGraph;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfDefaultLayout(Input: Text; FormatNo: Integer): Text
    var
        V: DefaultLayout;
        Ok: Boolean;
    begin
        V := DefaultLayout::Word;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfReportFormat(Input: Text; FormatNo: Integer): Text
    var
        V: ReportFormat;
        Ok: Boolean;
    begin
        V := ReportFormat::Word;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfVerbosity(Input: Text; FormatNo: Integer): Text
    var
        V: Verbosity;
        Ok: Boolean;
    begin
        V := Verbosity::Error;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfDataClassification(Input: Text; FormatNo: Integer): Text
    var
        V: DataClassification;
        Ok: Boolean;
    begin
        V := DataClassification::SystemMetadata;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfTransactionType(Input: Text; FormatNo: Integer): Text
    var
        V: TransactionType;
        Ok: Boolean;
    begin
        V := TransactionType::Update;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfExecutionMode(Input: Text; FormatNo: Integer): Text
    var
        V: ExecutionMode;
        Ok: Boolean;
    begin
        V := ExecutionMode::Debug;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfTelemetryScope(Input: Text; FormatNo: Integer): Text
    var
        V: TelemetryScope;
        Ok: Boolean;
    begin
        V := TelemetryScope::All;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfIsolationLevel(Input: Text; FormatNo: Integer): Text
    var
        V: IsolationLevel;
        Ok: Boolean;
    begin
        V := IsolationLevel::ReadCommitted;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfErrorType(Input: Text; FormatNo: Integer): Text
    var
        V: ErrorType;
        Ok: Boolean;
    begin
        V := ErrorType::Internal;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfClientType(Input: Text; FormatNo: Integer): Text
    var
        V: ClientType;
        Ok: Boolean;
    begin
        V := ClientType::Web;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfOption(Input: Text; FormatNo: Integer): Text
    var
        V: Option Alpha,Beta,Gamma;
        Ok: Boolean;
    begin
        V := V::Gamma;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure OfEnum(Input: Text; FormatNo: Integer): Text
    var
        V: Enum "Eval Fmt Option Enum";
        Ok: Boolean;
    begin
        V := V::Second;
        Ok := Evaluate(V, Input, FormatNo);
        exit(Flag(Ok) + Format(V));
    end;

    local procedure BeginLanguage()
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
    end;

    local procedure EndLanguage()
    begin
        GlobalLanguage(SavedLanguage);
    end;
}
