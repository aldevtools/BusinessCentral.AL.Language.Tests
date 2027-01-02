// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 27, 28, 29
// Area: Format with a format string on the option types of the platform (not on an Option or an Enum an app declares: "LT OT Format Tests"),
//   the numbers of PromptMode, and Evaluate of `-0` and of texts with white space other than blank and TAB into five of the types
//   ("LT SO Eval ..." hold the other texts). The type Action has its own codeunit, "DTY Action Values Tests".
// Not here: PageStyle and HttpRequestType.

codeunit 88171 "DTY Platform Option Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ObjectType_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Page]');
        Observer.Expect('<Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Pagex]');
        Observer.Expect('length -3', 'formatted [Pag]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''ObjectType''.');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Error]');
        Observer.Expect('<Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Error]');
        Observer.Expect('length -3', 'formatted [Err]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''Verbosity''.');
        Observer.Verify();
    end;

    [Test]
    procedure TelemetryScope_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [All]');
        Observer.Expect('<Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Allx ]');
        Observer.Expect('length -3', 'formatted [All]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''TelemetryScope''.');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [AccountData]');
        Observer.Expect('<Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Accou]');
        Observer.Expect('length -3', 'formatted [Acc]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''DataClassification''.');
        Observer.Verify();
    end;

    [Test]
    procedure TransactionType_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Update]');
        Observer.Expect('<Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Updat]');
        Observer.Expect('length -3', 'formatted [Upd]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''TransactionType''.');
        Observer.Verify();
    end;

    [Test]
    procedure ReportFormat_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Pdf]');
        Observer.Expect('<Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Pdfx ]');
        Observer.Expect('length -3', 'formatted [Pdf]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''ReportFormat''.');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorType_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Internal]');
        Observer.Expect('<Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Inter]');
        Observer.Expect('length -3', 'formatted [Int]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''ALErrorType''.');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultLayout_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Word]');
        Observer.Expect('<Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Wordx]');
        Observer.Expect('length -3', 'formatted [Wor]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''DefaultLayout''.');
        Observer.Verify();
    end;

    [Test]
    procedure TestPermissions_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Disabled]');
        Observer.Expect('<Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Disab]');
        Observer.Expect('length -3', 'formatted [Dis]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''TestPermissions''.');
        Observer.Verify();
    end;

    [Test]
    procedure DataScope_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(DataScope::User, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(DataScope::User, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(DataScope::User, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [User]');
        Observer.Expect('<Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Userx]');
        Observer.Expect('length -3', 'formatted [Use]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''DataScope''.');
        Observer.Verify();
    end;

    [Test]
    procedure ExecutionContext_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Install]');
        Observer.Expect('<Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Insta]');
        Observer.Expect('length -3', 'formatted [Ins]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''ExecutionContext''.');
        Observer.Verify();
    end;

    [Test]
    procedure NotificationScope_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [LocalScope]');
        Observer.Expect('<Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Local]');
        Observer.Expect('length -3', 'formatted [Loc]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''NotificationScope''.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldClass_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [FlowField]');
        Observer.Expect('<Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [FlowF]');
        Observer.Expect('length -3', 'formatted [Flo]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''FieldClass''.');
        Observer.Verify();
    end;

    [Test]
    procedure SecurityFilter_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Filtered]');
        Observer.Expect('<Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Filte]');
        Observer.Expect('length -3', 'formatted [Fil]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''SecurityFiltering''.');
        Observer.Verify();
    end;

    [Test]
    procedure ClientType_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ClientType::Web, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ClientType::Web, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Web]');
        Observer.Expect('<Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Webx ]');
        Observer.Expect('length -3', 'formatted [Web]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''ClientType''.');
        Observer.Verify();
    end;

    [Test]
    procedure ExecutionMode_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Standard]');
        Observer.Expect('<Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Stand]');
        Observer.Expect('length -3', 'formatted [Sta]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''ExecutionMode''.');
        Observer.Verify();
    end;

    [Test]
    procedure TableConnectionType_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [CRM]');
        Observer.Expect('<Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [CRMx ]');
        Observer.Expect('length -3', 'formatted [CRM]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''TableConnectionType''.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldType_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(FieldType::Code, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(FieldType::Code, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Code]');
        Observer.Expect('<Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Codex]');
        Observer.Expect('length -3', 'formatted [Cod]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''TypeId''.');
        Observer.Verify();
    end;

    [Test]
    procedure IsolationLevel_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [UpdLock]');
        Observer.Expect('<Standard Format,2>x', 'formatted [UpdLockx]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [UpdLo]');
        Observer.Expect('length -3', 'formatted [Upd]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''IsolationLevel''.');
        Observer.Verify();
    end;

    [Test]
    procedure TextEncoding_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [UTF8]');
        Observer.Expect('<Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [UTF8x]');
        Observer.Expect('length -3', 'formatted [UTF]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''TextEncoding''.');
        Observer.Verify();
    end;

    [Test]
    procedure AuditCategory_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Other]');
        Observer.Expect('<Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Other]');
        Observer.Expect('length -3', 'formatted [Oth]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''AuditCategory''.');
        Observer.Verify();
    end;

    [Test]
    procedure SecurityOperationResult_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Success]');
        Observer.Expect('<Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Succe]');
        Observer.Expect('length -3', 'formatted [Suc]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''SecurityOperationResult''.');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_FormatStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Text>'));
        Observer.Observe('<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Number>'));
        Observer.Observe('<Number>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Number,5>'));
        Observer.Observe('<Number,5>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Integer>'));
        Observer.Observe('<Integer>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, 'x<Text>'));
        Observer.Observe('x<Text>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Foo>'));
        Observer.Observe('<Foo>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Text'));
        Observer.Observe('<Text', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, ''));
        Observer.Observe('', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, 'abc'));
        Observer.Observe('abc', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Standard Format,0>'));
        Observer.Observe('<Standard Format,0>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Standard Format,2>x'));
        Observer.Observe('<Standard Format,2>x', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Filler Character,*>'));
        Observer.Observe('<Filler Character,*>', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Precision,2:2>x'));
        Observer.Observe('<Precision,2:2>x', Outcome());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 5, '<Standard Format,0>x'));
        Observer.Observe('length 5', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, -3, '<Standard Format,0>x'));
        Observer.Observe('length -3', GetLastErrorText());
        asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, 3));
        Observer.Observe('number 3', GetLastErrorText());
        Observer.Expect('<Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('<Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('<Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('<Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('<Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('<Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('', 'formatted []');
        Observer.Expect('abc', 'formatted [abc]');
        Observer.Expect('<Standard Format,0>', 'formatted [Content]');
        Observer.Expect('<Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('<Filler Character,*>', 'formatted []');
        Observer.Expect('<Precision,2:2>x', 'formatted [x]');
        Observer.Expect('length 5', 'formatted [Conte]');
        Observer.Expect('length -3', 'formatted [Con]');
        Observer.Expect('number 3', 'Standard format number 3 does not exist for the type ''PromptMode''.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldClass_FormatStringErrorText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Error(Format(FieldClass::FlowField, 0, '<Text>'));
        Observer.ObserveError('<Text>');
        Observer.Expect('<Text>|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('<Text>|code', 'InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_Numbers()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Num: Integer;
        Mode: PromptMode;
    begin
        Initialize();
        Held := PromptMode::Prompt;
        Num := Held;
        Observer.Observe('Prompt', Format(Num) + '/' + Format(PromptMode::Prompt, 0, 2) + '/' + Format(PromptMode::Prompt, 0, 9) + '/' + Format(PromptMode::Prompt));
        Held := PromptMode::Content;
        Num := Held;
        Observer.Observe('Content', Format(Num) + '/' + Format(PromptMode::Content, 0, 2) + '/' + Format(PromptMode::Content, 0, 9) + '/' + Format(PromptMode::Content));
        Held := PromptMode::Generate;
        Num := Held;
        Observer.Observe('Generate', Format(Num) + '/' + Format(PromptMode::Generate, 0, 2) + '/' + Format(PromptMode::Generate, 0, 9) + '/' + Format(PromptMode::Generate));
        Observer.Observe('never assigned', Format(Mode) + '/' + Format(Mode, 0, 2));
        Observer.Expect('Prompt', '1/1/1/Prompt');
        Observer.Expect('Content', '3/3/3/Content');
        Observer.Expect('Generate', '2/2/2/Generate');
        Observer.Expect('never assigned', 'None/0');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
        Mode: PromptMode;
        Ok: Boolean;
    begin
        Initialize();
        Ok := Evaluate(Mode, 'Prompt');
        Observer.Observe('[Prompt]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, 'content');
        Observer.Observe('[content]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, 'Gen');
        Observer.Observe('[Gen]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, 'None');
        Observer.Observe('[None]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, '0');
        Observer.Observe('[0]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, '1');
        Observer.Observe('[1]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, '2');
        Observer.Observe('[2]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, '3');
        Observer.Observe('[3]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, '4');
        Observer.Observe('[4]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, 'bogus');
        Observer.Observe('[bogus]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        Ok := Evaluate(Mode, '');
        Observer.Observe('[]', Format(Ok) + '/' + Format(Mode) + '/' + Format(Mode, 0, 2));
        asserterror Evaluate(Mode, 'bogus');
        Observer.ObserveError('statement');
        Observer.Expect('[Prompt]', 'Yes/Prompt/1');
        Observer.Expect('[content]', 'Yes/Content/3');
        Observer.Expect('[Gen]', 'Yes/Generate/2');
        Observer.Expect('[None]', 'Yes/None/0');
        Observer.Expect('[0]', 'Yes/None/0');
        Observer.Expect('[1]', 'Yes/Prompt/1');
        Observer.Expect('[2]', 'Yes/Generate/2');
        Observer.Expect('[3]', 'Yes/Content/3');
        Observer.Expect('[4]', 'No/Content/3');
        Observer.Expect('[bogus]', 'No/Content/3');
        Observer.Expect('[]', 'Yes/None/0');
        Observer.Expect('statement|text', '''bogus'' is not an option. The existing options are: None, Prompt, Generate, Content');
        Observer.Expect('statement|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectType_EvaluateWhiteSpaceAndMinusZero()
    var
        Observer: Codeunit "Probe Observer";
        Value: ObjectType;
        Ok: Boolean;
    begin
        Initialize();
        Value := ObjectType::Query;
        Ok := Evaluate(Value, '-0');
        Observer.Observe('-0', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, '-00');
        Observer.Observe('-00', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, '-1');
        Observer.Observe('-1', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, Character(160) + '1');
        Observer.Observe('no-break space and number', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, '1' + Character(8195));
        Observer.Observe('number and em space', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, Character(10) + '1');
        Observer.Observe('line feed and number', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, Character(12288));
        Observer.Observe('ideographic space', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, Character(8203) + '1');
        Observer.Observe('zero width space and number', Format(Ok) + '/' + Format(Value));
        Value := ObjectType::Query;
        Ok := Evaluate(Value, Character(31) + '1');
        Observer.Observe('unit separator and number', Format(Ok) + '/' + Format(Value));
        asserterror Evaluate(Value, Character(160) + 'bogus' + Character(10));
        Observer.ObserveError('statement');
        GlobalLanguage(1031);
        asserterror Evaluate(Value, 'bogus');
        GlobalLanguage(1031);
        Observer.Observe('German', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('-0', 'Yes/TableData');
        Observer.Expect('-00', 'Yes/TableData');
        Observer.Expect('-1', 'No/Query');
        Observer.Expect('no-break space and number', 'Yes/Table');
        Observer.Expect('number and em space', 'Yes/Table');
        Observer.Expect('line feed and number', 'Yes/Table');
        Observer.Expect('ideographic space', 'Yes/TableData');
        Observer.Expect('zero width space and number', 'No/Query');
        Observer.Expect('unit separator and number', 'No/Query');
        Observer.Expect('statement|text', '''bogus'' is not an option. The existing options are: TableData, Table, Form, Report, Codeunit, XmlPort, MenuSuite, Page, Query, Enum');
        Observer.Expect('statement|code', 'InvalidOptionString');
        Observer.Expect('German', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: TableData, Table, Form, Report, Codeunit, XmlPort, MenuSuite, Page, Query, Enum');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_EvaluateWhiteSpaceAndMinusZero()
    var
        Observer: Codeunit "Probe Observer";
        Value: Verbosity;
        Ok: Boolean;
    begin
        Initialize();
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, '-0');
        Observer.Observe('-0', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, '-00');
        Observer.Observe('-00', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, '-1');
        Observer.Observe('-1', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, Character(160) + '1');
        Observer.Observe('no-break space and number', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, '1' + Character(8195));
        Observer.Observe('number and em space', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, Character(10) + '1');
        Observer.Observe('line feed and number', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, Character(12288));
        Observer.Observe('ideographic space', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, Character(8203) + '1');
        Observer.Observe('zero width space and number', Format(Ok) + '/' + Format(Value));
        Value := Verbosity::Normal;
        Ok := Evaluate(Value, Character(31) + '1');
        Observer.Observe('unit separator and number', Format(Ok) + '/' + Format(Value));
        asserterror Evaluate(Value, Character(160) + 'bogus' + Character(10));
        Observer.ObserveError('statement');
        GlobalLanguage(1031);
        asserterror Evaluate(Value, 'bogus');
        GlobalLanguage(1031);
        Observer.Observe('German', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('-0', 'No/Normal');
        Observer.Expect('-00', 'No/Normal');
        Observer.Expect('-1', 'No/Normal');
        Observer.Expect('no-break space and number', 'Yes/Critical');
        Observer.Expect('number and em space', 'Yes/Critical');
        Observer.Expect('line feed and number', 'Yes/Critical');
        Observer.Expect('ideographic space', 'Yes/Critical');
        Observer.Expect('zero width space and number', 'No/Normal');
        Observer.Expect('unit separator and number', 'No/Normal');
        Observer.Expect('statement|text', '''bogus'' is not an option. The existing options are: Critical, Error, Warning, Normal, Verbose');
        Observer.Expect('statement|code', 'InvalidOptionString');
        Observer.Expect('German', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: Critical, Error, Warning, Normal, Verbose');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_EvaluateWhiteSpaceAndMinusZero()
    var
        Observer: Codeunit "Probe Observer";
        Value: DataClassification;
        Ok: Boolean;
    begin
        Initialize();
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, '-0');
        Observer.Observe('-0', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, '-00');
        Observer.Observe('-00', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, '-1');
        Observer.Observe('-1', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, Character(160) + '1');
        Observer.Observe('no-break space and number', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, '1' + Character(8195));
        Observer.Observe('number and em space', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, Character(10) + '1');
        Observer.Observe('line feed and number', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, Character(12288));
        Observer.Observe('ideographic space', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, Character(8203) + '1');
        Observer.Observe('zero width space and number', Format(Ok) + '/' + Format(Value));
        Value := DataClassification::AccountData;
        Ok := Evaluate(Value, Character(31) + '1');
        Observer.Observe('unit separator and number', Format(Ok) + '/' + Format(Value));
        asserterror Evaluate(Value, Character(160) + 'bogus' + Character(10));
        Observer.ObserveError('statement');
        GlobalLanguage(1031);
        asserterror Evaluate(Value, 'bogus');
        GlobalLanguage(1031);
        Observer.Observe('German', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('-0', 'Yes/CustomerContent');
        Observer.Expect('-00', 'Yes/CustomerContent');
        Observer.Expect('-1', 'No/AccountData');
        Observer.Expect('no-break space and number', 'Yes/ToBeClassified');
        Observer.Expect('number and em space', 'Yes/ToBeClassified');
        Observer.Expect('line feed and number', 'Yes/ToBeClassified');
        Observer.Expect('ideographic space', 'Yes/CustomerContent');
        Observer.Expect('zero width space and number', 'No/AccountData');
        Observer.Expect('unit separator and number', 'No/AccountData');
        Observer.Expect('statement|text', '''bogus'' is not an option. The existing options are: CustomerContent, ToBeClassified, EndUserIdentifiableInformation, AccountData, EndUserPseudonymousIdentifiers, OrganizationIdentifiableInformation, SystemMetadata');
        Observer.Expect('statement|code', 'InvalidOptionString');
        Observer.Expect('German', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: CustomerContent, ToBeClassified, EndUserIdentifiableInformation, AccountData, EndUserPseudonymousIdentifiers, OrganizationIdentifiableInformation, SystemMetadata');
        Observer.Verify();
    end;

    [Test]
    procedure ReportFormat_EvaluateWhiteSpaceAndMinusZero()
    var
        Observer: Codeunit "Probe Observer";
        Value: ReportFormat;
        Ok: Boolean;
    begin
        Initialize();
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, '-0');
        Observer.Observe('-0', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, '-00');
        Observer.Observe('-00', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, '-1');
        Observer.Observe('-1', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, Character(160) + '1');
        Observer.Observe('no-break space and number', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, '1' + Character(8195));
        Observer.Observe('number and em space', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, Character(10) + '1');
        Observer.Observe('line feed and number', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, Character(12288));
        Observer.Observe('ideographic space', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, Character(8203) + '1');
        Observer.Observe('zero width space and number', Format(Ok) + '/' + Format(Value));
        Value := ReportFormat::Word;
        Ok := Evaluate(Value, Character(31) + '1');
        Observer.Observe('unit separator and number', Format(Ok) + '/' + Format(Value));
        asserterror Evaluate(Value, Character(160) + 'bogus' + Character(10));
        Observer.ObserveError('statement');
        GlobalLanguage(1031);
        asserterror Evaluate(Value, 'bogus');
        GlobalLanguage(1031);
        Observer.Observe('German', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('-0', 'Yes/None');
        Observer.Expect('-00', 'Yes/None');
        Observer.Expect('-1', 'No/Word');
        Observer.Expect('no-break space and number', 'Yes/Excel');
        Observer.Expect('number and em space', 'Yes/Excel');
        Observer.Expect('line feed and number', 'Yes/Excel');
        Observer.Expect('ideographic space', 'Yes/None');
        Observer.Expect('zero width space and number', 'No/Word');
        Observer.Expect('unit separator and number', 'No/Word');
        Observer.Expect('statement|text', '''bogus'' is not an option. The existing options are: None, Excel, Pdf, Word, Xml, Html, Jpeg, Xps, Meta, ExcelDataset, Custom, Zip');
        Observer.Expect('statement|code', 'InvalidOptionString');
        Observer.Expect('German', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: None, Excel, Pdf, Word, Xml, Html, Jpeg, Xps, Meta, ExcelDataset, Custom, Zip');
        Observer.Verify();
    end;

    [Test]
    procedure FieldClass_EvaluateWhiteSpaceAndMinusZero()
    var
        Observer: Codeunit "Probe Observer";
        Value: FieldClass;
        Ok: Boolean;
    begin
        Initialize();
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, '-0');
        Observer.Observe('-0', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, '-00');
        Observer.Observe('-00', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, '-1');
        Observer.Observe('-1', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, Character(160) + '1');
        Observer.Observe('no-break space and number', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, '1' + Character(8195));
        Observer.Observe('number and em space', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, Character(10) + '1');
        Observer.Observe('line feed and number', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, Character(12288));
        Observer.Observe('ideographic space', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, Character(8203) + '1');
        Observer.Observe('zero width space and number', Format(Ok) + '/' + Format(Value));
        Value := FieldClass::FlowFilter;
        Ok := Evaluate(Value, Character(31) + '1');
        Observer.Observe('unit separator and number', Format(Ok) + '/' + Format(Value));
        asserterror Evaluate(Value, Character(160) + 'bogus' + Character(10));
        Observer.ObserveError('statement');
        GlobalLanguage(1031);
        asserterror Evaluate(Value, 'bogus');
        GlobalLanguage(1031);
        Observer.Observe('German', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('-0', 'Yes/Normal');
        Observer.Expect('-00', 'Yes/Normal');
        Observer.Expect('-1', 'No/FlowFilter');
        Observer.Expect('no-break space and number', 'Yes/FlowField');
        Observer.Expect('number and em space', 'Yes/FlowField');
        Observer.Expect('line feed and number', 'Yes/FlowField');
        Observer.Expect('ideographic space', 'Yes/Normal');
        Observer.Expect('zero width space and number', 'No/FlowFilter');
        Observer.Expect('unit separator and number', 'No/FlowFilter');
        Observer.Expect('statement|text', '''bogus'' is not an option. The existing options are: Normal, FlowField, FlowFilter, KeyFieldReference');
        Observer.Expect('statement|code', 'InvalidOptionString');
        Observer.Expect('German', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: Normal, FlowField, FlowFilter, KeyFieldReference');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    local procedure Character(Number: Integer): Text
    var
        Result: Text[1];
    begin
        Result[1] := Number;
        exit(Result);
    end;

    // 'invalid' and the code stand for the error text that FieldClass_FormatStringErrorText has in full; a served format string raises 'formatted [..]'.
    local procedure Outcome(): Text
    var
        Invalid: Label 'An invalid field or attribute has been specified for the ''Format'' property.\\', Locked = true;
    begin
        if GetLastErrorCode() = 'Dialog' then
            exit(GetLastErrorText());
        if GetLastErrorText().StartsWith(Invalid) then
            exit('invalid ' + CopyStr(GetLastErrorText(), StrLen(Invalid) + 1) + '|' + GetLastErrorCode());
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;
}
