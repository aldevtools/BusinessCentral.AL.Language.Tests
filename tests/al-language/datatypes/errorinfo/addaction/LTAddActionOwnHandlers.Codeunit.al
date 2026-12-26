// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-addaction-method
// Scope: in-scope (Cloud-compatible)
// Area: the parameter types, codeunit shapes and apps that codeunit 75842 "LT EnT ErrorInfo Run Action" leaves open for a codeunit that
// declares the procedure AddAction names itself (al-runner issue 11351).
// The rule the cells show, next to the one in 75842:
// - Subtype, SingleInstance, EventSubscriberInstance, Access and the app of the codeunit make no difference to its own Run. A public or
//   internal procedure of another app counts, also when no code calls it.
// - Parameter types, measured with every type the compiler takes for a parameter: ErrorInfo, Variant and a control add-in take the action
//   (DotNet types too: codeunit 61452 in the OnPrem DotNet app). An array of any type, with any number of elements and dimensions, and 22
//   option types of the platform are refused with the name of the .NET type. Every other type is passed over: 75842 measures that with Run.
//   A method name that is no platform member is taken there too (tests ErrorInfo_AddAction_OtherNameEveryType_*); those cells cannot tell
//   "passed over" from "takes the action".
// - RUN is tried before run (ordinal order), also when run stands first in the source; the other source order is not measured.
// List and Dictionary cannot be the element type of an array (AL0408).
// Fixtures used: Probe Observer (69160); table 73026 and codeunit 73027 (EnTErrorInfoProps.al, EnTErrorInfoRaise.al); IALTCompute (60011);
// control add-in "MX Cl AddIn"; codeunits 94456 to 94458 (AL Language XApp A); ALTFixtureCleanup (60019); self-contained codeunits 88874 to 88884.
// BC versions: 27.5+

codeunit 88874 "ERR AddAct Own Handlers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunOnEverySubtype_TakesTheAction()
    // CLAIM: Subtype Install, Upgrade and Test, and SingleInstance, EventSubscriberInstance and Access together, make no difference to a codeunit with its own Run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"ERR AddAct Own Install", 'Run');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"ERR AddAct Own Upgrade", 'Run');
        ObserveAddAction(Observer, 'test', Codeunit::"ERR AddAct Own Test", 'Run');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Own Props", 'Run');
        Observer.Expect('install', 'taken: cell message/Dialog');
        Observer.Expect('upgrade', 'taken: cell message/Dialog');
        Observer.Expect('test', 'taken: cell message/Dialog');
        Observer.Expect('properties', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnProcedureOfAnotherApp_Counts()
    // CLAIM: a public or internal procedure of a codeunit of another app counts like one of the own app, also when no code calls it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'public run', Codeunit::"ERR AddAct XA Handler", 'Run');
        ObserveAddAction(Observer, 'array', Codeunit::"ERR AddAct XA Handler", 'OfArray');
        ObserveAddAction(Observer, 'objecttype', Codeunit::"ERR AddAct XA Handler", 'OfObjectType');
        ObserveAddAction(Observer, 'text', Codeunit::"ERR AddAct XA Handler", 'OfText');
        ObserveAddAction(Observer, 'two parameters', Codeunit::"ERR AddAct XA Internal", 'ToString');
        ObserveAddAction(Observer, 'internal run', Codeunit::"ERR AddAct XA Internal", 'Run');
        ObserveAddAction(Observer, 'local', Codeunit::"ERR AddAct XA Internal", 'CompareTo');
        ObserveAddAction(Observer, 'text run', Codeunit::"ERR AddAct XA Text", 'Run');
        Observer.Expect('public run', 'taken: cell message/Dialog');
        Observer.Expect('array', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('objecttype', 'The type Microsoft.Dynamics.Nav.Types.NavObjectType is unknown./NotSupportedType');
        Observer.Expect('text', 'taken: cell message/Dialog');
        Observer.Expect('two parameters', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('internal run', 'taken: cell message/Dialog');
        Observer.Expect('local', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('text run', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_1()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of TextSized', Codeunit::"ERR AddAct Own Arrays", 'OfTextSized');
        ObserveAddAction(Observer, 'array of CodeSized', Codeunit::"ERR AddAct Own Arrays", 'OfCodeSized');
        ObserveAddAction(Observer, 'array of Text', Codeunit::"ERR AddAct Own Arrays", 'OfText');
        ObserveAddAction(Observer, 'array of Option', Codeunit::"ERR AddAct Own Arrays", 'OfOption');
        ObserveAddAction(Observer, 'array of Enum', Codeunit::"ERR AddAct Own Arrays", 'OfEnum');
        ObserveAddAction(Observer, 'array of Interface', Codeunit::"ERR AddAct Own Arrays", 'OfInterface');
        ObserveAddAction(Observer, 'array of Record', Codeunit::"ERR AddAct Own Arrays", 'OfRecord');
        ObserveAddAction(Observer, 'array of TempRecord', Codeunit::"ERR AddAct Own Arrays", 'OfTempRecord');
        Observer.Expect('array of TextSized', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavText] is unknown./NotSupportedType');
        Observer.Expect('array of CodeSized', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavCode] is unknown./NotSupportedType');
        Observer.Expect('array of Text', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavText] is unknown./NotSupportedType');
        Observer.Expect('array of Option', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavOption] is unknown./NotSupportedType');
        Observer.Expect('array of Enum', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavOption] is unknown./NotSupportedType');
        Observer.Expect('array of Interface', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle] is unknown./NotSupportedType');
        Observer.Expect('array of Record', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.INavRecordHandle] is unknown./NotSupportedType');
        Observer.Expect('array of TempRecord', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.INavRecordHandle] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_2()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of Codeunit', Codeunit::"ERR AddAct Own Arrays", 'OfCodeunit');
        ObserveAddAction(Observer, 'array of Page', Codeunit::"ERR AddAct Own Arrays", 'OfPage');
        ObserveAddAction(Observer, 'array of Report', Codeunit::"ERR AddAct Own Arrays", 'OfReport');
        ObserveAddAction(Observer, 'array of XmlPort', Codeunit::"ERR AddAct Own Arrays", 'OfXmlPort');
        ObserveAddAction(Observer, 'array of Query', Codeunit::"ERR AddAct Own Arrays", 'OfQuery');
        ObserveAddAction(Observer, 'array of TestPage', Codeunit::"ERR AddAct Own Arrays", 'OfTestPage');
        ObserveAddAction(Observer, 'array of TestRequestPage', Codeunit::"ERR AddAct Own Arrays", 'OfTestRequestPage');
        ObserveAddAction(Observer, 'array of ControlAddIn', Codeunit::"ERR AddAct Own Arrays", 'OfControlAddIn');
        Observer.Expect('array of Codeunit', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavCodeunitHandle] is unknown./NotSupportedType');
        Observer.Expect('array of Page', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavFormHandle] is unknown./NotSupportedType');
        Observer.Expect('array of Report', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavReportHandle] is unknown./NotSupportedType');
        Observer.Expect('array of XmlPort', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlPortHandle] is unknown./NotSupportedType');
        Observer.Expect('array of Query', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavQueryHandle] is unknown./NotSupportedType');
        Observer.Expect('array of TestPage', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTestPageHandle] is unknown./NotSupportedType');
        Observer.Expect('array of TestRequestPage', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTestPageHandle] is unknown./NotSupportedType');
        Observer.Expect('array of ControlAddIn', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDotNet] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_3()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of Boolean', Codeunit::"ERR AddAct Own Arrays", 'OfBoolean');
        ObserveAddAction(Observer, 'array of Byte', Codeunit::"ERR AddAct Own Arrays", 'OfByte');
        ObserveAddAction(Observer, 'array of Char', Codeunit::"ERR AddAct Own Arrays", 'OfChar');
        ObserveAddAction(Observer, 'array of Integer', Codeunit::"ERR AddAct Own Arrays", 'OfInteger');
        ObserveAddAction(Observer, 'array of BigInteger', Codeunit::"ERR AddAct Own Arrays", 'OfBigInteger');
        ObserveAddAction(Observer, 'array of Decimal', Codeunit::"ERR AddAct Own Arrays", 'OfDecimal');
        ObserveAddAction(Observer, 'array of Date', Codeunit::"ERR AddAct Own Arrays", 'OfDate');
        ObserveAddAction(Observer, 'array of Time', Codeunit::"ERR AddAct Own Arrays", 'OfTime');
        Observer.Expect('array of Boolean', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Boolean] is unknown./NotSupportedType');
        Observer.Expect('array of Byte', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Byte] is unknown./NotSupportedType');
        Observer.Expect('array of Char', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Char] is unknown./NotSupportedType');
        Observer.Expect('array of Integer', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('array of BigInteger', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int64] is unknown./NotSupportedType');
        Observer.Expect('array of Decimal', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.Decimal18] is unknown./NotSupportedType');
        Observer.Expect('array of Date', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDate] is unknown./NotSupportedType');
        Observer.Expect('array of Time', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTime] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_4()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of DateTime', Codeunit::"ERR AddAct Own Arrays", 'OfDateTime');
        ObserveAddAction(Observer, 'array of Duration', Codeunit::"ERR AddAct Own Arrays", 'OfDuration');
        ObserveAddAction(Observer, 'array of Guid', Codeunit::"ERR AddAct Own Arrays", 'OfGuid');
        ObserveAddAction(Observer, 'array of DateFormula', Codeunit::"ERR AddAct Own Arrays", 'OfDateFormula');
        ObserveAddAction(Observer, 'array of RecordId', Codeunit::"ERR AddAct Own Arrays", 'OfRecordId');
        ObserveAddAction(Observer, 'array of RecordRef', Codeunit::"ERR AddAct Own Arrays", 'OfRecordRef');
        ObserveAddAction(Observer, 'array of FieldRef', Codeunit::"ERR AddAct Own Arrays", 'OfFieldRef');
        ObserveAddAction(Observer, 'array of KeyRef', Codeunit::"ERR AddAct Own Arrays", 'OfKeyRef');
        Observer.Expect('array of DateTime', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDateTime] is unknown./NotSupportedType');
        Observer.Expect('array of Duration', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDuration] is unknown./NotSupportedType');
        Observer.Expect('array of Guid', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Guid] is unknown./NotSupportedType');
        Observer.Expect('array of DateFormula', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDateFormula] is unknown./NotSupportedType');
        Observer.Expect('array of RecordId', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavRecordId] is unknown./NotSupportedType');
        Observer.Expect('array of RecordRef', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavRecordRef] is unknown./NotSupportedType');
        Observer.Expect('array of FieldRef', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavFieldRef] is unknown./NotSupportedType');
        Observer.Expect('array of KeyRef', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavKeyRef] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_5()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of BigText', Codeunit::"ERR AddAct Own Arrays", 'OfBigText');
        ObserveAddAction(Observer, 'array of TextBuilder', Codeunit::"ERR AddAct Own Arrays", 'OfTextBuilder');
        ObserveAddAction(Observer, 'array of SecretText', Codeunit::"ERR AddAct Own Arrays", 'OfSecretText');
        ObserveAddAction(Observer, 'array of InStream', Codeunit::"ERR AddAct Own Arrays", 'OfInStream');
        ObserveAddAction(Observer, 'array of OutStream', Codeunit::"ERR AddAct Own Arrays", 'OfOutStream');
        ObserveAddAction(Observer, 'array of File', Codeunit::"ERR AddAct Own Arrays", 'OfFile');
        ObserveAddAction(Observer, 'array of FileUpload', Codeunit::"ERR AddAct Own Arrays", 'OfFileUpload');
        ObserveAddAction(Observer, 'array of Cookie', Codeunit::"ERR AddAct Own Arrays", 'OfCookie');
        Observer.Expect('array of BigText', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavBigText] is unknown./NotSupportedType');
        Observer.Expect('array of TextBuilder', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTextBuilder] is unknown./NotSupportedType');
        Observer.Expect('array of SecretText', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavSecretText] is unknown./NotSupportedType');
        Observer.Expect('array of InStream', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavInStream] is unknown./NotSupportedType');
        Observer.Expect('array of OutStream', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavOutStream] is unknown./NotSupportedType');
        Observer.Expect('array of File', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavFile] is unknown./NotSupportedType');
        Observer.Expect('array of FileUpload', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavFileUpload] is unknown./NotSupportedType');
        Observer.Expect('array of Cookie', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavCookie] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_6()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of Variant', Codeunit::"ERR AddAct Own Arrays", 'OfVariant');
        ObserveAddAction(Observer, 'array of ErrorInfo', Codeunit::"ERR AddAct Own Arrays", 'OfErrorInfo');
        ObserveAddAction(Observer, 'array of Notification', Codeunit::"ERR AddAct Own Arrays", 'OfNotification');
        ObserveAddAction(Observer, 'array of SessionSettings', Codeunit::"ERR AddAct Own Arrays", 'OfSessionSettings');
        ObserveAddAction(Observer, 'array of ModuleInfo', Codeunit::"ERR AddAct Own Arrays", 'OfModuleInfo');
        ObserveAddAction(Observer, 'array of ModuleDependencyInfo', Codeunit::"ERR AddAct Own Arrays", 'OfModuleDependencyInfo');
        ObserveAddAction(Observer, 'array of DataTransfer', Codeunit::"ERR AddAct Own Arrays", 'OfDataTransfer');
        ObserveAddAction(Observer, 'array of Dialog', Codeunit::"ERR AddAct Own Arrays", 'OfDialog');
        Observer.Expect('array of Variant', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavVariant] is unknown./NotSupportedType');
        Observer.Expect('array of ErrorInfo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavALErrorInfo] is unknown./NotSupportedType');
        Observer.Expect('array of Notification', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavNotification] is unknown./NotSupportedType');
        Observer.Expect('array of SessionSettings', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavSessionSettings] is unknown./NotSupportedType');
        Observer.Expect('array of ModuleInfo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavModuleInfo] is unknown./NotSupportedType');
        Observer.Expect('array of ModuleDependencyInfo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavModuleDependencyInfo] is unknown./NotSupportedType');
        Observer.Expect('array of DataTransfer', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDataTransfer] is unknown./NotSupportedType');
        Observer.Expect('array of Dialog', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDialog] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_7()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of FilterPageBuilder', Codeunit::"ERR AddAct Own Arrays", 'OfFilterPageBuilder');
        ObserveAddAction(Observer, 'array of Version', Codeunit::"ERR AddAct Own Arrays", 'OfVersion');
        ObserveAddAction(Observer, 'array of WebServiceActionContext', Codeunit::"ERR AddAct Own Arrays", 'OfWebServiceActionContext');
        ObserveAddAction(Observer, 'array of JsonObject', Codeunit::"ERR AddAct Own Arrays", 'OfJsonObject');
        ObserveAddAction(Observer, 'array of JsonArray', Codeunit::"ERR AddAct Own Arrays", 'OfJsonArray');
        ObserveAddAction(Observer, 'array of JsonToken', Codeunit::"ERR AddAct Own Arrays", 'OfJsonToken');
        ObserveAddAction(Observer, 'array of JsonValue', Codeunit::"ERR AddAct Own Arrays", 'OfJsonValue');
        ObserveAddAction(Observer, 'array of HttpClient', Codeunit::"ERR AddAct Own Arrays", 'OfHttpClient');
        Observer.Expect('array of FilterPageBuilder', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavFilterPageBuilder] is unknown./NotSupportedType');
        Observer.Expect('array of Version', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavVersion] is unknown./NotSupportedType');
        Observer.Expect('array of WebServiceActionContext', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavWebServiceActionContext] is unknown./NotSupportedType');
        Observer.Expect('array of JsonObject', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavJsonObject] is unknown./NotSupportedType');
        Observer.Expect('array of JsonArray', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavJsonArray] is unknown./NotSupportedType');
        Observer.Expect('array of JsonToken', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavJsonToken] is unknown./NotSupportedType');
        Observer.Expect('array of JsonValue', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavJsonValue] is unknown./NotSupportedType');
        Observer.Expect('array of HttpClient', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavHttpClient] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_8()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of HttpContent', Codeunit::"ERR AddAct Own Arrays", 'OfHttpContent');
        ObserveAddAction(Observer, 'array of HttpHeaders', Codeunit::"ERR AddAct Own Arrays", 'OfHttpHeaders');
        ObserveAddAction(Observer, 'array of HttpRequestMessage', Codeunit::"ERR AddAct Own Arrays", 'OfHttpRequestMessage');
        ObserveAddAction(Observer, 'array of HttpResponseMessage', Codeunit::"ERR AddAct Own Arrays", 'OfHttpResponseMessage');
        ObserveAddAction(Observer, 'array of TestHttpRequestMessage', Codeunit::"ERR AddAct Own Arrays", 'OfTestHttpRequestMessage');
        ObserveAddAction(Observer, 'array of TestHttpResponseMessage', Codeunit::"ERR AddAct Own Arrays", 'OfTestHttpResponseMessage');
        ObserveAddAction(Observer, 'array of XmlDocument', Codeunit::"ERR AddAct Own Arrays", 'OfXmlDocument');
        ObserveAddAction(Observer, 'array of XmlElement', Codeunit::"ERR AddAct Own Arrays", 'OfXmlElement');
        Observer.Expect('array of HttpContent', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavHttpContent] is unknown./NotSupportedType');
        Observer.Expect('array of HttpHeaders', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavHttpHeaders] is unknown./NotSupportedType');
        Observer.Expect('array of HttpRequestMessage', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavHttpRequestMessage] is unknown./NotSupportedType');
        Observer.Expect('array of HttpResponseMessage', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavHttpResponseMessage] is unknown./NotSupportedType');
        Observer.Expect('array of TestHttpRequestMessage', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTestHttpRequestMessage] is unknown./NotSupportedType');
        Observer.Expect('array of TestHttpResponseMessage', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTestHttpResponseMessage] is unknown./NotSupportedType');
        Observer.Expect('array of XmlDocument', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlDocument] is unknown./NotSupportedType');
        Observer.Expect('array of XmlElement', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlElement] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_9()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of XmlNode', Codeunit::"ERR AddAct Own Arrays", 'OfXmlNode');
        ObserveAddAction(Observer, 'array of XmlNodeList', Codeunit::"ERR AddAct Own Arrays", 'OfXmlNodeList');
        ObserveAddAction(Observer, 'array of XmlAttribute', Codeunit::"ERR AddAct Own Arrays", 'OfXmlAttribute');
        ObserveAddAction(Observer, 'array of XmlAttributeCollection', Codeunit::"ERR AddAct Own Arrays", 'OfXmlAttributeCollection');
        ObserveAddAction(Observer, 'array of XmlCData', Codeunit::"ERR AddAct Own Arrays", 'OfXmlCData');
        ObserveAddAction(Observer, 'array of XmlComment', Codeunit::"ERR AddAct Own Arrays", 'OfXmlComment');
        ObserveAddAction(Observer, 'array of XmlDeclaration', Codeunit::"ERR AddAct Own Arrays", 'OfXmlDeclaration');
        ObserveAddAction(Observer, 'array of XmlDocumentType', Codeunit::"ERR AddAct Own Arrays", 'OfXmlDocumentType');
        Observer.Expect('array of XmlNode', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlNode] is unknown./NotSupportedType');
        Observer.Expect('array of XmlNodeList', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlNodeList] is unknown./NotSupportedType');
        Observer.Expect('array of XmlAttribute', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute] is unknown./NotSupportedType');
        Observer.Expect('array of XmlAttributeCollection', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection] is unknown./NotSupportedType');
        Observer.Expect('array of XmlCData', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlCData] is unknown./NotSupportedType');
        Observer.Expect('array of XmlComment', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlComment] is unknown./NotSupportedType');
        Observer.Expect('array of XmlDeclaration', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration] is unknown./NotSupportedType');
        Observer.Expect('array of XmlDocumentType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_10()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of XmlNamespaceManager', Codeunit::"ERR AddAct Own Arrays", 'OfXmlNamespaceManager');
        ObserveAddAction(Observer, 'array of XmlNameTable', Codeunit::"ERR AddAct Own Arrays", 'OfXmlNameTable');
        ObserveAddAction(Observer, 'array of XmlProcessingInstruction', Codeunit::"ERR AddAct Own Arrays", 'OfXmlProcessingInstruction');
        ObserveAddAction(Observer, 'array of XmlText', Codeunit::"ERR AddAct Own Arrays", 'OfXmlText');
        ObserveAddAction(Observer, 'array of XmlReadOptions', Codeunit::"ERR AddAct Own Arrays", 'OfXmlReadOptions');
        ObserveAddAction(Observer, 'array of XmlWriteOptions', Codeunit::"ERR AddAct Own Arrays", 'OfXmlWriteOptions');
        ObserveAddAction(Observer, 'array of Action', Codeunit::"ERR AddAct Own Arrays", 'OfAction');
        ObserveAddAction(Observer, 'array of AuditCategory', Codeunit::"ERR AddAct Own Arrays", 'OfAuditCategory');
        Observer.Expect('array of XmlNamespaceManager', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlNamespaceManager] is unknown./NotSupportedType');
        Observer.Expect('array of XmlNameTable', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlNameTable] is unknown./NotSupportedType');
        Observer.Expect('array of XmlProcessingInstruction', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction] is unknown./NotSupportedType');
        Observer.Expect('array of XmlText', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlText] is unknown./NotSupportedType');
        Observer.Expect('array of XmlReadOptions', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlReadOptions] is unknown./NotSupportedType');
        Observer.Expect('array of XmlWriteOptions', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavXmlWriteOptions] is unknown./NotSupportedType');
        Observer.Expect('array of Action', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.FormResult] is unknown./NotSupportedType');
        Observer.Expect('array of AuditCategory', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.ALAuditCategory] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_11()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of ClientType', Codeunit::"ERR AddAct Own Arrays", 'OfClientType');
        ObserveAddAction(Observer, 'array of DataClassification', Codeunit::"ERR AddAct Own Arrays", 'OfDataClassification');
        ObserveAddAction(Observer, 'array of DataScope', Codeunit::"ERR AddAct Own Arrays", 'OfDataScope');
        ObserveAddAction(Observer, 'array of DefaultLayout', Codeunit::"ERR AddAct Own Arrays", 'OfDefaultLayout');
        ObserveAddAction(Observer, 'array of ErrorType', Codeunit::"ERR AddAct Own Arrays", 'OfErrorType');
        ObserveAddAction(Observer, 'array of ExecutionContext', Codeunit::"ERR AddAct Own Arrays", 'OfExecutionContext');
        ObserveAddAction(Observer, 'array of ExecutionMode', Codeunit::"ERR AddAct Own Arrays", 'OfExecutionMode');
        ObserveAddAction(Observer, 'array of FieldClass', Codeunit::"ERR AddAct Own Arrays", 'OfFieldClass');
        Observer.Expect('array of ClientType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.NavClientType] is unknown./NotSupportedType');
        Observer.Expect('array of DataClassification', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.DataClassification] is unknown./NotSupportedType');
        Observer.Expect('array of DataScope', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.DataScope] is unknown./NotSupportedType');
        Observer.Expect('array of DefaultLayout', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDefaultLayout] is unknown./NotSupportedType');
        Observer.Expect('array of ErrorType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.ALErrorType] is unknown./NotSupportedType');
        Observer.Expect('array of ExecutionContext', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.ExecutionContext] is unknown./NotSupportedType');
        Observer.Expect('array of ExecutionMode', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.ExecutionMode] is unknown./NotSupportedType');
        Observer.Expect('array of FieldClass', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.Metadata.FieldClass] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_12()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of FieldType', Codeunit::"ERR AddAct Own Arrays", 'OfFieldType');
        ObserveAddAction(Observer, 'array of HttpRequestType', Codeunit::"ERR AddAct Own Arrays", 'OfHttpRequestType');
        ObserveAddAction(Observer, 'array of IsolationLevel', Codeunit::"ERR AddAct Own Arrays", 'OfIsolationLevel');
        ObserveAddAction(Observer, 'array of NotificationScope', Codeunit::"ERR AddAct Own Arrays", 'OfNotificationScope');
        ObserveAddAction(Observer, 'array of ObjectType', Codeunit::"ERR AddAct Own Arrays", 'OfObjectType');
        ObserveAddAction(Observer, 'array of PageBackgroundTaskErrorLevel', Codeunit::"ERR AddAct Own Arrays", 'OfPageBackgroundTaskErrorLevel');
        ObserveAddAction(Observer, 'array of PageStyle', Codeunit::"ERR AddAct Own Arrays", 'OfPageStyle');
        ObserveAddAction(Observer, 'array of PromptMode', Codeunit::"ERR AddAct Own Arrays", 'OfPromptMode');
        Observer.Expect('array of FieldType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.NavType] is unknown./NotSupportedType');
        Observer.Expect('array of HttpRequestType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.HttpRequestType] is unknown./NotSupportedType');
        Observer.Expect('array of IsolationLevel', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.ALIsolationLevel] is unknown./NotSupportedType');
        Observer.Expect('array of NotificationScope', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.NotificationScope] is unknown./NotSupportedType');
        Observer.Expect('array of ObjectType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.NavObjectType] is unknown./NotSupportedType');
        Observer.Expect('array of PageBackgroundTaskErrorLevel', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.PageBackgroundTaskErrorLevel] is unknown./NotSupportedType');
        Observer.Expect('array of PageStyle', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.ALPageStyle] is unknown./NotSupportedType');
        Observer.Expect('array of PromptMode', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.Metadata.PromptMode] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_13()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of ReportFormat', Codeunit::"ERR AddAct Own Arrays", 'OfReportFormat');
        ObserveAddAction(Observer, 'array of ReportLayoutType', Codeunit::"ERR AddAct Own Arrays", 'OfReportLayoutType');
        ObserveAddAction(Observer, 'array of SecurityFilter', Codeunit::"ERR AddAct Own Arrays", 'OfSecurityFilter');
        ObserveAddAction(Observer, 'array of SecurityOperationResult', Codeunit::"ERR AddAct Own Arrays", 'OfSecurityOperationResult');
        ObserveAddAction(Observer, 'array of TableConnectionType', Codeunit::"ERR AddAct Own Arrays", 'OfTableConnectionType');
        ObserveAddAction(Observer, 'array of TelemetryScope', Codeunit::"ERR AddAct Own Arrays", 'OfTelemetryScope');
        ObserveAddAction(Observer, 'array of TestPermissions', Codeunit::"ERR AddAct Own Arrays", 'OfTestPermissions');
        ObserveAddAction(Observer, 'array of TextEncoding', Codeunit::"ERR AddAct Own Arrays", 'OfTextEncoding');
        Observer.Expect('array of ReportFormat', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavReportFormat] is unknown./NotSupportedType');
        Observer.Expect('array of ReportLayoutType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavReportLayoutType] is unknown./NotSupportedType');
        Observer.Expect('array of SecurityFilter', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.SecurityFiltering] is unknown./NotSupportedType');
        Observer.Expect('array of SecurityOperationResult', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.ALSecurityOperationResult] is unknown./NotSupportedType');
        Observer.Expect('array of TableConnectionType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.TableConnectionType] is unknown./NotSupportedType');
        Observer.Expect('array of TelemetryScope', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.ALTelemetryScope] is unknown./NotSupportedType');
        Observer.Expect('array of TestPermissions', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavTestPermissions] is unknown./NotSupportedType');
        Observer.Expect('array of TextEncoding', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.TextEncoding] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfEveryType_RefusesWithTheTypeName_14()
    // CLAIM: a procedure whose one parameter is an array of one of these types is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of TransactionModel', Codeunit::"ERR AddAct Own Arrays", 'OfTransactionModel');
        ObserveAddAction(Observer, 'array of TransactionType', Codeunit::"ERR AddAct Own Arrays", 'OfTransactionType');
        ObserveAddAction(Observer, 'array of Verbosity', Codeunit::"ERR AddAct Own Arrays", 'OfVerbosity');
        ObserveAddAction(Observer, 'array of WebServiceActionResultCode', Codeunit::"ERR AddAct Own Arrays", 'OfWebServiceActionResultCode');
        Observer.Expect('array of TransactionModel', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.TestTransactionModel] is unknown./NotSupportedType');
        Observer.Expect('array of TransactionType', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.TransactionType] is unknown./NotSupportedType');
        Observer.Expect('array of Verbosity', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Types.ALVerbosity] is unknown./NotSupportedType');
        Observer.Expect('array of WebServiceActionResultCode', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.WebServiceActionResultCode] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayOfOtherShape_RefusesWithTheTypeName()
    // CLAIM: the number of elements and dimensions and var make no difference to the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'one element', Codeunit::"ERR AddAct Own Arrays", 'OfOneElement');
        ObserveAddAction(Observer, 'var', Codeunit::"ERR AddAct Own Arrays", 'OfVar');
        ObserveAddAction(Observer, 'two dimensions', Codeunit::"ERR AddAct Own Arrays", 'OfPlane');
        ObserveAddAction(Observer, 'three dimensions', Codeunit::"ERR AddAct Own Arrays", 'OfCube');
        Observer.Expect('one element', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('var', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('two dimensions', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('three dimensions', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavText] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OtherNameEveryType_1()
    // CLAIM: a method name that is no platform member, declared with one parameter of each type: the action is taken, or refused with the name of the type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'TextSized', Codeunit::"ERR AddAct Own Types", 'OfTextSized');
        ObserveAddAction(Observer, 'CodeSized', Codeunit::"ERR AddAct Own Types", 'OfCodeSized');
        ObserveAddAction(Observer, 'Text', Codeunit::"ERR AddAct Own Types", 'OfText');
        ObserveAddAction(Observer, 'Option', Codeunit::"ERR AddAct Own Types", 'OfOption');
        ObserveAddAction(Observer, 'Enum', Codeunit::"ERR AddAct Own Types", 'OfEnum');
        ObserveAddAction(Observer, 'Interface', Codeunit::"ERR AddAct Own Types", 'OfInterface');
        ObserveAddAction(Observer, 'Record', Codeunit::"ERR AddAct Own Types", 'OfRecord');
        ObserveAddAction(Observer, 'TempRecord', Codeunit::"ERR AddAct Own Types", 'OfTempRecord');
        ObserveAddAction(Observer, 'Codeunit', Codeunit::"ERR AddAct Own Types", 'OfCodeunit');
        ObserveAddAction(Observer, 'Page', Codeunit::"ERR AddAct Own Types", 'OfPage');
        ObserveAddAction(Observer, 'Report', Codeunit::"ERR AddAct Own Types", 'OfReport');
        ObserveAddAction(Observer, 'XmlPort', Codeunit::"ERR AddAct Own Types", 'OfXmlPort');
        ObserveAddAction(Observer, 'Query', Codeunit::"ERR AddAct Own Types", 'OfQuery');
        ObserveAddAction(Observer, 'TestPage', Codeunit::"ERR AddAct Own Types", 'OfTestPage');
        ObserveAddAction(Observer, 'TestRequestPage', Codeunit::"ERR AddAct Own Types", 'OfTestRequestPage');
        ObserveAddAction(Observer, 'ControlAddIn', Codeunit::"ERR AddAct Own Types", 'OfControlAddIn');
        ObserveAddAction(Observer, 'Boolean', Codeunit::"ERR AddAct Own Types", 'OfBoolean');
        ObserveAddAction(Observer, 'Byte', Codeunit::"ERR AddAct Own Types", 'OfByte');
        ObserveAddAction(Observer, 'Char', Codeunit::"ERR AddAct Own Types", 'OfChar');
        ObserveAddAction(Observer, 'Integer', Codeunit::"ERR AddAct Own Types", 'OfInteger');
        ObserveAddAction(Observer, 'BigInteger', Codeunit::"ERR AddAct Own Types", 'OfBigInteger');
        ObserveAddAction(Observer, 'Decimal', Codeunit::"ERR AddAct Own Types", 'OfDecimal');
        ObserveAddAction(Observer, 'Date', Codeunit::"ERR AddAct Own Types", 'OfDate');
        ObserveAddAction(Observer, 'Time', Codeunit::"ERR AddAct Own Types", 'OfTime');
        Observer.Expect('TextSized', 'taken: cell message/Dialog');
        Observer.Expect('CodeSized', 'taken: cell message/Dialog');
        Observer.Expect('Text', 'taken: cell message/Dialog');
        Observer.Expect('Option', 'taken: cell message/Dialog');
        Observer.Expect('Enum', 'taken: cell message/Dialog');
        Observer.Expect('Interface', 'taken: cell message/Dialog');
        Observer.Expect('Record', 'taken: cell message/Dialog');
        Observer.Expect('TempRecord', 'taken: cell message/Dialog');
        Observer.Expect('Codeunit', 'taken: cell message/Dialog');
        Observer.Expect('Page', 'taken: cell message/Dialog');
        Observer.Expect('Report', 'taken: cell message/Dialog');
        Observer.Expect('XmlPort', 'taken: cell message/Dialog');
        Observer.Expect('Query', 'taken: cell message/Dialog');
        Observer.Expect('TestPage', 'taken: cell message/Dialog');
        Observer.Expect('TestRequestPage', 'taken: cell message/Dialog');
        Observer.Expect('ControlAddIn', 'taken: cell message/Dialog');
        Observer.Expect('Boolean', 'taken: cell message/Dialog');
        Observer.Expect('Byte', 'taken: cell message/Dialog');
        Observer.Expect('Char', 'taken: cell message/Dialog');
        Observer.Expect('Integer', 'taken: cell message/Dialog');
        Observer.Expect('BigInteger', 'taken: cell message/Dialog');
        Observer.Expect('Decimal', 'taken: cell message/Dialog');
        Observer.Expect('Date', 'taken: cell message/Dialog');
        Observer.Expect('Time', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OtherNameEveryType_2()
    // CLAIM: a method name that is no platform member, declared with one parameter of each type: the action is taken, or refused with the name of the type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'DateTime', Codeunit::"ERR AddAct Own Types", 'OfDateTime');
        ObserveAddAction(Observer, 'Duration', Codeunit::"ERR AddAct Own Types", 'OfDuration');
        ObserveAddAction(Observer, 'Guid', Codeunit::"ERR AddAct Own Types", 'OfGuid');
        ObserveAddAction(Observer, 'DateFormula', Codeunit::"ERR AddAct Own Types", 'OfDateFormula');
        ObserveAddAction(Observer, 'RecordId', Codeunit::"ERR AddAct Own Types", 'OfRecordId');
        ObserveAddAction(Observer, 'RecordRef', Codeunit::"ERR AddAct Own Types", 'OfRecordRef');
        ObserveAddAction(Observer, 'FieldRef', Codeunit::"ERR AddAct Own Types", 'OfFieldRef');
        ObserveAddAction(Observer, 'KeyRef', Codeunit::"ERR AddAct Own Types", 'OfKeyRef');
        ObserveAddAction(Observer, 'BigText', Codeunit::"ERR AddAct Own Types", 'OfBigText');
        ObserveAddAction(Observer, 'TextBuilder', Codeunit::"ERR AddAct Own Types", 'OfTextBuilder');
        ObserveAddAction(Observer, 'SecretText', Codeunit::"ERR AddAct Own Types", 'OfSecretText');
        ObserveAddAction(Observer, 'InStream', Codeunit::"ERR AddAct Own Types", 'OfInStream');
        ObserveAddAction(Observer, 'OutStream', Codeunit::"ERR AddAct Own Types", 'OfOutStream');
        ObserveAddAction(Observer, 'File', Codeunit::"ERR AddAct Own Types", 'OfFile');
        ObserveAddAction(Observer, 'FileUpload', Codeunit::"ERR AddAct Own Types", 'OfFileUpload');
        ObserveAddAction(Observer, 'Cookie', Codeunit::"ERR AddAct Own Types", 'OfCookie');
        ObserveAddAction(Observer, 'Notification', Codeunit::"ERR AddAct Own Types", 'OfNotification');
        ObserveAddAction(Observer, 'SessionSettings', Codeunit::"ERR AddAct Own Types", 'OfSessionSettings');
        ObserveAddAction(Observer, 'ModuleInfo', Codeunit::"ERR AddAct Own Types", 'OfModuleInfo');
        ObserveAddAction(Observer, 'ModuleDependencyInfo', Codeunit::"ERR AddAct Own Types", 'OfModuleDependencyInfo');
        ObserveAddAction(Observer, 'DataTransfer', Codeunit::"ERR AddAct Own Types", 'OfDataTransfer');
        ObserveAddAction(Observer, 'Dialog', Codeunit::"ERR AddAct Own Types", 'OfDialog');
        ObserveAddAction(Observer, 'FilterPageBuilder', Codeunit::"ERR AddAct Own Types", 'OfFilterPageBuilder');
        ObserveAddAction(Observer, 'Version', Codeunit::"ERR AddAct Own Types", 'OfVersion');
        Observer.Expect('DateTime', 'taken: cell message/Dialog');
        Observer.Expect('Duration', 'taken: cell message/Dialog');
        Observer.Expect('Guid', 'taken: cell message/Dialog');
        Observer.Expect('DateFormula', 'taken: cell message/Dialog');
        Observer.Expect('RecordId', 'taken: cell message/Dialog');
        Observer.Expect('RecordRef', 'taken: cell message/Dialog');
        Observer.Expect('FieldRef', 'taken: cell message/Dialog');
        Observer.Expect('KeyRef', 'taken: cell message/Dialog');
        Observer.Expect('BigText', 'taken: cell message/Dialog');
        Observer.Expect('TextBuilder', 'taken: cell message/Dialog');
        Observer.Expect('SecretText', 'taken: cell message/Dialog');
        Observer.Expect('InStream', 'taken: cell message/Dialog');
        Observer.Expect('OutStream', 'taken: cell message/Dialog');
        Observer.Expect('File', 'taken: cell message/Dialog');
        Observer.Expect('FileUpload', 'taken: cell message/Dialog');
        Observer.Expect('Cookie', 'taken: cell message/Dialog');
        Observer.Expect('Notification', 'taken: cell message/Dialog');
        Observer.Expect('SessionSettings', 'taken: cell message/Dialog');
        Observer.Expect('ModuleInfo', 'taken: cell message/Dialog');
        Observer.Expect('ModuleDependencyInfo', 'taken: cell message/Dialog');
        Observer.Expect('DataTransfer', 'taken: cell message/Dialog');
        Observer.Expect('Dialog', 'taken: cell message/Dialog');
        Observer.Expect('FilterPageBuilder', 'taken: cell message/Dialog');
        Observer.Expect('Version', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OtherNameEveryType_3()
    // CLAIM: a method name that is no platform member, declared with one parameter of each type: the action is taken, or refused with the name of the type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'WebServiceActionContext', Codeunit::"ERR AddAct Own Types", 'OfWebServiceActionContext');
        ObserveAddAction(Observer, 'JsonObject', Codeunit::"ERR AddAct Own Types", 'OfJsonObject');
        ObserveAddAction(Observer, 'JsonArray', Codeunit::"ERR AddAct Own Types", 'OfJsonArray');
        ObserveAddAction(Observer, 'JsonToken', Codeunit::"ERR AddAct Own Types", 'OfJsonToken');
        ObserveAddAction(Observer, 'JsonValue', Codeunit::"ERR AddAct Own Types", 'OfJsonValue');
        ObserveAddAction(Observer, 'HttpClient', Codeunit::"ERR AddAct Own Types", 'OfHttpClient');
        ObserveAddAction(Observer, 'HttpContent', Codeunit::"ERR AddAct Own Types", 'OfHttpContent');
        ObserveAddAction(Observer, 'HttpHeaders', Codeunit::"ERR AddAct Own Types", 'OfHttpHeaders');
        ObserveAddAction(Observer, 'HttpRequestMessage', Codeunit::"ERR AddAct Own Types", 'OfHttpRequestMessage');
        ObserveAddAction(Observer, 'HttpResponseMessage', Codeunit::"ERR AddAct Own Types", 'OfHttpResponseMessage');
        ObserveAddAction(Observer, 'TestHttpRequestMessage', Codeunit::"ERR AddAct Own Types", 'OfTestHttpRequestMessage');
        ObserveAddAction(Observer, 'TestHttpResponseMessage', Codeunit::"ERR AddAct Own Types", 'OfTestHttpResponseMessage');
        ObserveAddAction(Observer, 'XmlDocument', Codeunit::"ERR AddAct Own Types", 'OfXmlDocument');
        ObserveAddAction(Observer, 'XmlElement', Codeunit::"ERR AddAct Own Types", 'OfXmlElement');
        ObserveAddAction(Observer, 'XmlNode', Codeunit::"ERR AddAct Own Types", 'OfXmlNode');
        ObserveAddAction(Observer, 'XmlNodeList', Codeunit::"ERR AddAct Own Types", 'OfXmlNodeList');
        ObserveAddAction(Observer, 'XmlAttribute', Codeunit::"ERR AddAct Own Types", 'OfXmlAttribute');
        ObserveAddAction(Observer, 'XmlAttributeCollection', Codeunit::"ERR AddAct Own Types", 'OfXmlAttributeCollection');
        ObserveAddAction(Observer, 'XmlCData', Codeunit::"ERR AddAct Own Types", 'OfXmlCData');
        ObserveAddAction(Observer, 'XmlComment', Codeunit::"ERR AddAct Own Types", 'OfXmlComment');
        ObserveAddAction(Observer, 'XmlDeclaration', Codeunit::"ERR AddAct Own Types", 'OfXmlDeclaration');
        ObserveAddAction(Observer, 'XmlDocumentType', Codeunit::"ERR AddAct Own Types", 'OfXmlDocumentType');
        ObserveAddAction(Observer, 'XmlNamespaceManager', Codeunit::"ERR AddAct Own Types", 'OfXmlNamespaceManager');
        ObserveAddAction(Observer, 'XmlNameTable', Codeunit::"ERR AddAct Own Types", 'OfXmlNameTable');
        Observer.Expect('WebServiceActionContext', 'taken: cell message/Dialog');
        Observer.Expect('JsonObject', 'taken: cell message/Dialog');
        Observer.Expect('JsonArray', 'taken: cell message/Dialog');
        Observer.Expect('JsonToken', 'taken: cell message/Dialog');
        Observer.Expect('JsonValue', 'taken: cell message/Dialog');
        Observer.Expect('HttpClient', 'taken: cell message/Dialog');
        Observer.Expect('HttpContent', 'taken: cell message/Dialog');
        Observer.Expect('HttpHeaders', 'taken: cell message/Dialog');
        Observer.Expect('HttpRequestMessage', 'taken: cell message/Dialog');
        Observer.Expect('HttpResponseMessage', 'taken: cell message/Dialog');
        Observer.Expect('TestHttpRequestMessage', 'taken: cell message/Dialog');
        Observer.Expect('TestHttpResponseMessage', 'taken: cell message/Dialog');
        Observer.Expect('XmlDocument', 'taken: cell message/Dialog');
        Observer.Expect('XmlElement', 'taken: cell message/Dialog');
        Observer.Expect('XmlNode', 'taken: cell message/Dialog');
        Observer.Expect('XmlNodeList', 'taken: cell message/Dialog');
        Observer.Expect('XmlAttribute', 'taken: cell message/Dialog');
        Observer.Expect('XmlAttributeCollection', 'taken: cell message/Dialog');
        Observer.Expect('XmlCData', 'taken: cell message/Dialog');
        Observer.Expect('XmlComment', 'taken: cell message/Dialog');
        Observer.Expect('XmlDeclaration', 'taken: cell message/Dialog');
        Observer.Expect('XmlDocumentType', 'taken: cell message/Dialog');
        Observer.Expect('XmlNamespaceManager', 'taken: cell message/Dialog');
        Observer.Expect('XmlNameTable', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OtherNameEveryType_4()
    // CLAIM: a method name that is no platform member, declared with one parameter of each type: the action is taken, or refused with the name of the type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'XmlProcessingInstruction', Codeunit::"ERR AddAct Own Types", 'OfXmlProcessingInstruction');
        ObserveAddAction(Observer, 'XmlText', Codeunit::"ERR AddAct Own Types", 'OfXmlText');
        ObserveAddAction(Observer, 'XmlReadOptions', Codeunit::"ERR AddAct Own Types", 'OfXmlReadOptions');
        ObserveAddAction(Observer, 'XmlWriteOptions', Codeunit::"ERR AddAct Own Types", 'OfXmlWriteOptions');
        ObserveAddAction(Observer, 'Action', Codeunit::"ERR AddAct Own Types", 'OfAction');
        ObserveAddAction(Observer, 'AuditCategory', Codeunit::"ERR AddAct Own Types", 'OfAuditCategory');
        ObserveAddAction(Observer, 'ClientType', Codeunit::"ERR AddAct Own Types", 'OfClientType');
        ObserveAddAction(Observer, 'DataClassification', Codeunit::"ERR AddAct Own Types", 'OfDataClassification');
        ObserveAddAction(Observer, 'DataScope', Codeunit::"ERR AddAct Own Types", 'OfDataScope');
        ObserveAddAction(Observer, 'DefaultLayout', Codeunit::"ERR AddAct Own Types", 'OfDefaultLayout');
        ObserveAddAction(Observer, 'ErrorType', Codeunit::"ERR AddAct Own Types", 'OfErrorType');
        ObserveAddAction(Observer, 'ExecutionContext', Codeunit::"ERR AddAct Own Types", 'OfExecutionContext');
        ObserveAddAction(Observer, 'ExecutionMode', Codeunit::"ERR AddAct Own Types", 'OfExecutionMode');
        ObserveAddAction(Observer, 'FieldClass', Codeunit::"ERR AddAct Own Types", 'OfFieldClass');
        ObserveAddAction(Observer, 'FieldType', Codeunit::"ERR AddAct Own Types", 'OfFieldType');
        ObserveAddAction(Observer, 'HttpRequestType', Codeunit::"ERR AddAct Own Types", 'OfHttpRequestType');
        ObserveAddAction(Observer, 'IsolationLevel', Codeunit::"ERR AddAct Own Types", 'OfIsolationLevel');
        ObserveAddAction(Observer, 'NotificationScope', Codeunit::"ERR AddAct Own Types", 'OfNotificationScope');
        ObserveAddAction(Observer, 'ObjectType', Codeunit::"ERR AddAct Own Types", 'OfObjectType');
        ObserveAddAction(Observer, 'PageBackgroundTaskErrorLevel', Codeunit::"ERR AddAct Own Types", 'OfPageBackgroundTaskErrorLevel');
        ObserveAddAction(Observer, 'PageStyle', Codeunit::"ERR AddAct Own Types", 'OfPageStyle');
        ObserveAddAction(Observer, 'PromptMode', Codeunit::"ERR AddAct Own Types", 'OfPromptMode');
        ObserveAddAction(Observer, 'ReportFormat', Codeunit::"ERR AddAct Own Types", 'OfReportFormat');
        ObserveAddAction(Observer, 'ReportLayoutType', Codeunit::"ERR AddAct Own Types", 'OfReportLayoutType');
        Observer.Expect('XmlProcessingInstruction', 'taken: cell message/Dialog');
        Observer.Expect('XmlText', 'taken: cell message/Dialog');
        Observer.Expect('XmlReadOptions', 'taken: cell message/Dialog');
        Observer.Expect('XmlWriteOptions', 'taken: cell message/Dialog');
        Observer.Expect('Action', 'The type Microsoft.Dynamics.Nav.Types.FormResult is unknown./NotSupportedType');
        Observer.Expect('AuditCategory', 'The type Microsoft.Dynamics.Nav.Runtime.ALAuditCategory is unknown./NotSupportedType');
        Observer.Expect('ClientType', 'The type Microsoft.Dynamics.Nav.Types.NavClientType is unknown./NotSupportedType');
        Observer.Expect('DataClassification', 'taken: cell message/Dialog');
        Observer.Expect('DataScope', 'taken: cell message/Dialog');
        Observer.Expect('DefaultLayout', 'The type Microsoft.Dynamics.Nav.Runtime.NavDefaultLayout is unknown./NotSupportedType');
        Observer.Expect('ErrorType', 'taken: cell message/Dialog');
        Observer.Expect('ExecutionContext', 'The type Microsoft.Dynamics.Nav.Types.ExecutionContext is unknown./NotSupportedType');
        Observer.Expect('ExecutionMode', 'The type Microsoft.Dynamics.Nav.Types.ExecutionMode is unknown./NotSupportedType');
        Observer.Expect('FieldClass', 'The type Microsoft.Dynamics.Nav.Types.Metadata.FieldClass is unknown./NotSupportedType');
        Observer.Expect('FieldType', 'The type Microsoft.Dynamics.Nav.Types.NavType is unknown./NotSupportedType');
        Observer.Expect('HttpRequestType', 'The type Microsoft.Dynamics.Nav.Types.HttpRequestType is unknown./NotSupportedType');
        Observer.Expect('IsolationLevel', 'taken: cell message/Dialog');
        Observer.Expect('NotificationScope', 'The type Microsoft.Dynamics.Nav.Types.NotificationScope is unknown./NotSupportedType');
        Observer.Expect('ObjectType', 'The type Microsoft.Dynamics.Nav.Types.NavObjectType is unknown./NotSupportedType');
        Observer.Expect('PageBackgroundTaskErrorLevel', 'taken: cell message/Dialog');
        Observer.Expect('PageStyle', 'The type Microsoft.Dynamics.Nav.Types.ALPageStyle is unknown./NotSupportedType');
        Observer.Expect('PromptMode', 'The type Microsoft.Dynamics.Nav.Types.Metadata.PromptMode is unknown./NotSupportedType');
        Observer.Expect('ReportFormat', 'The type Microsoft.Dynamics.Nav.Runtime.NavReportFormat is unknown./NotSupportedType');
        Observer.Expect('ReportLayoutType', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OtherNameEveryType_5()
    // CLAIM: a method name that is no platform member, declared with one parameter of each type: the action is taken, or refused with the name of the type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'SecurityFilter', Codeunit::"ERR AddAct Own Types", 'OfSecurityFilter');
        ObserveAddAction(Observer, 'SecurityOperationResult', Codeunit::"ERR AddAct Own Types", 'OfSecurityOperationResult');
        ObserveAddAction(Observer, 'TableConnectionType', Codeunit::"ERR AddAct Own Types", 'OfTableConnectionType');
        ObserveAddAction(Observer, 'TelemetryScope', Codeunit::"ERR AddAct Own Types", 'OfTelemetryScope');
        ObserveAddAction(Observer, 'TestPermissions', Codeunit::"ERR AddAct Own Types", 'OfTestPermissions');
        ObserveAddAction(Observer, 'TextEncoding', Codeunit::"ERR AddAct Own Types", 'OfTextEncoding');
        ObserveAddAction(Observer, 'TransactionModel', Codeunit::"ERR AddAct Own Types", 'OfTransactionModel');
        ObserveAddAction(Observer, 'TransactionType', Codeunit::"ERR AddAct Own Types", 'OfTransactionType');
        ObserveAddAction(Observer, 'Verbosity', Codeunit::"ERR AddAct Own Types", 'OfVerbosity');
        ObserveAddAction(Observer, 'WebServiceActionResultCode', Codeunit::"ERR AddAct Own Types", 'OfWebServiceActionResultCode');
        ObserveAddAction(Observer, 'List', Codeunit::"ERR AddAct Own Types", 'OfList');
        ObserveAddAction(Observer, 'Dictionary', Codeunit::"ERR AddAct Own Types", 'OfDictionary');
        ObserveAddAction(Observer, 'UserVerbosity', Codeunit::"ERR AddAct Own Types", 'OfUserVerbosity');
        Observer.Expect('SecurityFilter', 'The type Microsoft.Dynamics.Nav.Runtime.SecurityFiltering is unknown./NotSupportedType');
        Observer.Expect('SecurityOperationResult', 'The type Microsoft.Dynamics.Nav.Runtime.ALSecurityOperationResult is unknown./NotSupportedType');
        Observer.Expect('TableConnectionType', 'The type Microsoft.Dynamics.Nav.Types.TableConnectionType is unknown./NotSupportedType');
        Observer.Expect('TelemetryScope', 'The type Microsoft.Dynamics.Nav.Runtime.ALTelemetryScope is unknown./NotSupportedType');
        Observer.Expect('TestPermissions', 'taken: cell message/Dialog');
        Observer.Expect('TextEncoding', 'The type Microsoft.Dynamics.Nav.Runtime.TextEncoding is unknown./NotSupportedType');
        Observer.Expect('TransactionModel', 'The type Microsoft.Dynamics.Nav.Runtime.TestTransactionModel is unknown./NotSupportedType');
        Observer.Expect('TransactionType', 'The type Microsoft.Dynamics.Nav.Types.TransactionType is unknown./NotSupportedType');
        Observer.Expect('Verbosity', 'The type Microsoft.Dynamics.Nav.Types.ALVerbosity is unknown./NotSupportedType');
        Observer.Expect('WebServiceActionResultCode', 'taken: cell message/Dialog');
        Observer.Expect('List', 'taken: cell message/Dialog');
        Observer.Expect('Dictionary', 'taken: cell message/Dialog');
        Observer.Expect('UserVerbosity', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunWithControlAddIn_TakesTheAction()
    // CLAIM: a Run with a control add-in parameter takes the action like one with an ErrorInfo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'control add-in before an array overload', Codeunit::"ERR AddAct Own Run AddIn", 'Run');
        Observer.Expect('control add-in before an array overload', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunWithOptionLikeVerbosity_Refuses()
    // CLAIM: a Run with an Option parameter that has the members of Verbosity is passed over; it is not taken for Verbosity.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'option', Codeunit::"ERR AddAct Own Run Option", 'Run');
        Observer.Expect('option', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OverloadsInDifferentLetterCase_FirstDecides()
    // CLAIM: names that differ in letter case only are tried in ordinal order too: RUN before run, also when run stands first in the source, and whatever the case of the method name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'run array, RUN errorinfo', Codeunit::"ERR AddAct Case Array Run", 'Run');
        ObserveAddAction(Observer, 'run errorinfo, RUN array', Codeunit::"ERR AddAct Case Info Run", 'Run');
        ObserveAddAction(Observer, 'run array, RUN errorinfo by run', Codeunit::"ERR AddAct Case Array Run", 'run');
        ObserveAddAction(Observer, 'run errorinfo, RUN array by RUN', Codeunit::"ERR AddAct Case Info Run", 'RUN');
        Observer.Expect('run array, RUN errorinfo', 'taken: cell message/Dialog');
        Observer.Expect('run errorinfo, RUN array', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('run array, RUN errorinfo by run', 'taken: cell message/Dialog');
        Observer.Expect('run errorinfo, RUN array by RUN', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    // Adds the action inside a TryFunction and observes one value: the text and code of the refusal, or "taken: " with the text and
    // code of the Error call that raises the ErrorInfo.
    local procedure ObserveAddAction(var Observer: Codeunit "Probe Observer"; CellName: Text; CodeunitId: Integer; MethodName: Text)
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'cell message';
        ClearLastError();
        if not TryAddAction(ErrInfo, CodeunitId, MethodName) then begin
            Observer.Observe(CellName, GetLastErrorText() + '/' + GetLastErrorCode());
            exit;
        end;
        asserterror Error(ErrInfo);
        Observer.Observe(CellName, 'taken: ' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryAddAction(var ErrInfo: ErrorInfo; CodeunitId: Integer; MethodName: Text)
    begin
        ErrInfo.AddAction('Fix it', CodeunitId, MethodName);
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;
}

// local object: the Subtype is under test; it has no trigger, so publishing runs nothing, which no shared fixture has.
codeunit 88875 "ERR AddAct Own Install"
{
    Subtype = Install;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: the Subtype is under test; it has no trigger, so publishing runs nothing, which no shared fixture has.
codeunit 88876 "ERR AddAct Own Upgrade"
{
    Subtype = Upgrade;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: the Subtype is under test, which no shared fixture has.
codeunit 88877 "ERR AddAct Own Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ErrorInfo_AddAction_RunOfTheRunningTestCodeunit_TakesTheAction()
    // CLAIM: a test codeunit can name its own Run(ErrorInfo) while one of its tests runs; Run of a codeunit without a Run of its own is refused.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'own Run', Codeunit::"ERR AddAct Own Test");
        ObserveAddAction(Observer, 'no own Run', Codeunit::"Probe Observer");
        Observer.Expect('own Run', 'taken: cell message/Dialog');
        Observer.Expect('no own Run', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    procedure Run(Info: ErrorInfo)
    begin
    end;

    // Like ObserveAddAction of codeunit 88874, with the method name Run.
    local procedure ObserveAddAction(var Observer: Codeunit "Probe Observer"; CellName: Text; CodeunitId: Integer)
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'cell message';
        ClearLastError();
        if not TryAddAction(ErrInfo, CodeunitId) then begin
            Observer.Observe(CellName, GetLastErrorText() + '/' + GetLastErrorCode());
            exit;
        end;
        asserterror Error(ErrInfo);
        Observer.Observe(CellName, 'taken: ' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryAddAction(var ErrInfo: ErrorInfo; CodeunitId: Integer)
    begin
        ErrInfo.AddAction('Fix it', CodeunitId, 'Run');
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;
}

// local object: the properties are under test, which no shared fixture has.
codeunit 88878 "ERR AddAct Own Props"
{
    SingleInstance = true;
    EventSubscriberInstance = Manual;
    Access = Internal;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: a procedure for the array of each type is under test, which no shared fixture has.
codeunit 88879 "ERR AddAct Own Arrays"
{
    procedure OfTextSized(V: array[2] of Text[50])
    begin
    end;

    procedure OfCodeSized(V: array[2] of Code[20])
    begin
    end;

    procedure OfText(V: array[2] of Text)
    begin
    end;

    procedure OfOption(V: array[2] of Option A,B)
    begin
    end;

    procedure OfEnum(V: array[2] of Enum "Sales Document Type")
    begin
    end;

    procedure OfInterface(V: array[2] of Interface IALTCompute)
    begin
    end;

    procedure OfRecord(V: array[2] of Record "LT EnT Info Rec")
    begin
    end;

    procedure OfTempRecord(V: array[2] of Record "LT EnT Info Rec" temporary)
    begin
    end;

    procedure OfCodeunit(V: array[2] of Codeunit "LT EnT ErrorInfo Actions")
    begin
    end;

    procedure OfPage(V: array[2] of Page "Customer List")
    begin
    end;

    procedure OfReport(V: array[2] of Report "Customer - List")
    begin
    end;

    procedure OfXmlPort(V: array[2] of XmlPort "Export Contact")
    begin
    end;

    procedure OfQuery(V: array[2] of Query "Dimension Sets")
    begin
    end;

    procedure OfTestPage(V: array[2] of TestPage "Customer List")
    begin
    end;

    procedure OfTestRequestPage(V: array[2] of TestRequestPage "Customer - List")
    begin
    end;

    procedure OfControlAddIn(V: array[2] of ControlAddIn "MX Cl AddIn")
    begin
    end;

    procedure OfBoolean(V: array[2] of Boolean)
    begin
    end;

    procedure OfByte(V: array[2] of Byte)
    begin
    end;

    procedure OfChar(V: array[2] of Char)
    begin
    end;

    procedure OfInteger(V: array[2] of Integer)
    begin
    end;

    procedure OfBigInteger(V: array[2] of BigInteger)
    begin
    end;

    procedure OfDecimal(V: array[2] of Decimal)
    begin
    end;

    procedure OfDate(V: array[2] of Date)
    begin
    end;

    procedure OfTime(V: array[2] of Time)
    begin
    end;

    procedure OfDateTime(V: array[2] of DateTime)
    begin
    end;

    procedure OfDuration(V: array[2] of Duration)
    begin
    end;

    procedure OfGuid(V: array[2] of Guid)
    begin
    end;

    procedure OfDateFormula(V: array[2] of DateFormula)
    begin
    end;

    procedure OfRecordId(V: array[2] of RecordId)
    begin
    end;

    procedure OfRecordRef(V: array[2] of RecordRef)
    begin
    end;

    procedure OfFieldRef(V: array[2] of FieldRef)
    begin
    end;

    procedure OfKeyRef(V: array[2] of KeyRef)
    begin
    end;

    procedure OfBigText(V: array[2] of BigText)
    begin
    end;

    procedure OfTextBuilder(V: array[2] of TextBuilder)
    begin
    end;

    procedure OfSecretText(V: array[2] of SecretText)
    begin
    end;

    procedure OfInStream(V: array[2] of InStream)
    begin
    end;

    procedure OfOutStream(V: array[2] of OutStream)
    begin
    end;

    procedure OfFile(V: array[2] of File)
    begin
    end;

    procedure OfFileUpload(V: array[2] of FileUpload)
    begin
    end;

    procedure OfCookie(V: array[2] of Cookie)
    begin
    end;

    procedure OfVariant(V: array[2] of Variant)
    begin
    end;

    procedure OfErrorInfo(V: array[2] of ErrorInfo)
    begin
    end;

    procedure OfNotification(V: array[2] of Notification)
    begin
    end;

    procedure OfSessionSettings(V: array[2] of SessionSettings)
    begin
    end;

    procedure OfModuleInfo(V: array[2] of ModuleInfo)
    begin
    end;

    procedure OfModuleDependencyInfo(V: array[2] of ModuleDependencyInfo)
    begin
    end;

    procedure OfDataTransfer(V: array[2] of DataTransfer)
    begin
    end;

    procedure OfDialog(var V: array[2] of Dialog)
    begin
    end;

    procedure OfFilterPageBuilder(V: array[2] of FilterPageBuilder)
    begin
    end;

    procedure OfVersion(V: array[2] of Version)
    begin
    end;

    procedure OfWebServiceActionContext(V: array[2] of WebServiceActionContext)
    begin
    end;

    procedure OfJsonObject(V: array[2] of JsonObject)
    begin
    end;

    procedure OfJsonArray(V: array[2] of JsonArray)
    begin
    end;

    procedure OfJsonToken(V: array[2] of JsonToken)
    begin
    end;

    procedure OfJsonValue(V: array[2] of JsonValue)
    begin
    end;

    procedure OfHttpClient(V: array[2] of HttpClient)
    begin
    end;

    procedure OfHttpContent(V: array[2] of HttpContent)
    begin
    end;

    procedure OfHttpHeaders(V: array[2] of HttpHeaders)
    begin
    end;

    procedure OfHttpRequestMessage(V: array[2] of HttpRequestMessage)
    begin
    end;

    procedure OfHttpResponseMessage(V: array[2] of HttpResponseMessage)
    begin
    end;

    procedure OfTestHttpRequestMessage(V: array[2] of TestHttpRequestMessage)
    begin
    end;

    procedure OfTestHttpResponseMessage(V: array[2] of TestHttpResponseMessage)
    begin
    end;

    procedure OfXmlDocument(V: array[2] of XmlDocument)
    begin
    end;

    procedure OfXmlElement(V: array[2] of XmlElement)
    begin
    end;

    procedure OfXmlNode(V: array[2] of XmlNode)
    begin
    end;

    procedure OfXmlNodeList(V: array[2] of XmlNodeList)
    begin
    end;

    procedure OfXmlAttribute(V: array[2] of XmlAttribute)
    begin
    end;

    procedure OfXmlAttributeCollection(V: array[2] of XmlAttributeCollection)
    begin
    end;

    procedure OfXmlCData(V: array[2] of XmlCData)
    begin
    end;

    procedure OfXmlComment(V: array[2] of XmlComment)
    begin
    end;

    procedure OfXmlDeclaration(V: array[2] of XmlDeclaration)
    begin
    end;

    procedure OfXmlDocumentType(V: array[2] of XmlDocumentType)
    begin
    end;

    procedure OfXmlNamespaceManager(V: array[2] of XmlNamespaceManager)
    begin
    end;

    procedure OfXmlNameTable(V: array[2] of XmlNameTable)
    begin
    end;

    procedure OfXmlProcessingInstruction(V: array[2] of XmlProcessingInstruction)
    begin
    end;

    procedure OfXmlText(V: array[2] of XmlText)
    begin
    end;

    procedure OfXmlReadOptions(V: array[2] of XmlReadOptions)
    begin
    end;

    procedure OfXmlWriteOptions(V: array[2] of XmlWriteOptions)
    begin
    end;

    procedure OfAction(V: array[2] of Action)
    begin
    end;

    procedure OfAuditCategory(V: array[2] of AuditCategory)
    begin
    end;

    procedure OfClientType(V: array[2] of ClientType)
    begin
    end;

    procedure OfDataClassification(V: array[2] of DataClassification)
    begin
    end;

    procedure OfDataScope(V: array[2] of DataScope)
    begin
    end;

    procedure OfDefaultLayout(V: array[2] of DefaultLayout)
    begin
    end;

    procedure OfErrorType(V: array[2] of ErrorType)
    begin
    end;

    procedure OfExecutionContext(V: array[2] of ExecutionContext)
    begin
    end;

    procedure OfExecutionMode(V: array[2] of ExecutionMode)
    begin
    end;

    procedure OfFieldClass(V: array[2] of FieldClass)
    begin
    end;

    procedure OfFieldType(V: array[2] of FieldType)
    begin
    end;

    procedure OfHttpRequestType(V: array[2] of HttpRequestType)
    begin
    end;

    procedure OfIsolationLevel(V: array[2] of IsolationLevel)
    begin
    end;

    procedure OfNotificationScope(V: array[2] of NotificationScope)
    begin
    end;

    procedure OfObjectType(V: array[2] of ObjectType)
    begin
    end;

    procedure OfPageBackgroundTaskErrorLevel(V: array[2] of PageBackgroundTaskErrorLevel)
    begin
    end;

    procedure OfPageStyle(V: array[2] of PageStyle)
    begin
    end;

    procedure OfPromptMode(V: array[2] of PromptMode)
    begin
    end;

    procedure OfReportFormat(V: array[2] of ReportFormat)
    begin
    end;

    procedure OfReportLayoutType(V: array[2] of ReportLayoutType)
    begin
    end;

    procedure OfSecurityFilter(V: array[2] of SecurityFilter)
    begin
    end;

    procedure OfSecurityOperationResult(V: array[2] of SecurityOperationResult)
    begin
    end;

    procedure OfTableConnectionType(V: array[2] of TableConnectionType)
    begin
    end;

    procedure OfTelemetryScope(V: array[2] of TelemetryScope)
    begin
    end;

    procedure OfTestPermissions(V: array[2] of TestPermissions)
    begin
    end;

    procedure OfTextEncoding(V: array[2] of TextEncoding)
    begin
    end;

    procedure OfTransactionModel(V: array[2] of TransactionModel)
    begin
    end;

    procedure OfTransactionType(V: array[2] of TransactionType)
    begin
    end;

    procedure OfVerbosity(V: array[2] of Verbosity)
    begin
    end;

    procedure OfWebServiceActionResultCode(V: array[2] of WebServiceActionResultCode)
    begin
    end;

    procedure OfOneElement(V: array[1] of Integer)
    begin
    end;

    procedure OfVar(var V: array[2] of Integer)
    begin
    end;

    procedure OfPlane(V: array[2, 3] of Integer)
    begin
    end;

    procedure OfCube(V: array[2, 3, 4] of Text)
    begin
    end;
}

// local object: a procedure for each parameter type is under test, which no shared fixture has.
codeunit 88880 "ERR AddAct Own Types"
{
    procedure OfTextSized(V: Text[50])
    begin
    end;

    procedure OfCodeSized(V: Code[20])
    begin
    end;

    procedure OfText(V: Text)
    begin
    end;

    procedure OfOption(V: Option A,B)
    begin
    end;

    procedure OfEnum(V: Enum "Sales Document Type")
    begin
    end;

    procedure OfInterface(V: Interface IALTCompute)
    begin
    end;

    procedure OfRecord(V: Record "LT EnT Info Rec")
    begin
    end;

    procedure OfTempRecord(V: Record "LT EnT Info Rec" temporary)
    begin
    end;

    procedure OfCodeunit(V: Codeunit "LT EnT ErrorInfo Actions")
    begin
    end;

    procedure OfPage(V: Page "Customer List")
    begin
    end;

    procedure OfReport(V: Report "Customer - List")
    begin
    end;

    procedure OfXmlPort(V: XmlPort "Export Contact")
    begin
    end;

    procedure OfQuery(V: Query "Dimension Sets")
    begin
    end;

    procedure OfTestPage(V: TestPage "Customer List")
    begin
    end;

    procedure OfTestRequestPage(V: TestRequestPage "Customer - List")
    begin
    end;

    procedure OfControlAddIn(V: ControlAddIn "MX Cl AddIn")
    begin
    end;

    procedure OfBoolean(V: Boolean)
    begin
    end;

    procedure OfByte(V: Byte)
    begin
    end;

    procedure OfChar(V: Char)
    begin
    end;

    procedure OfInteger(V: Integer)
    begin
    end;

    procedure OfBigInteger(V: BigInteger)
    begin
    end;

    procedure OfDecimal(V: Decimal)
    begin
    end;

    procedure OfDate(V: Date)
    begin
    end;

    procedure OfTime(V: Time)
    begin
    end;

    procedure OfDateTime(V: DateTime)
    begin
    end;

    procedure OfDuration(V: Duration)
    begin
    end;

    procedure OfGuid(V: Guid)
    begin
    end;

    procedure OfDateFormula(V: DateFormula)
    begin
    end;

    procedure OfRecordId(V: RecordId)
    begin
    end;

    procedure OfRecordRef(V: RecordRef)
    begin
    end;

    procedure OfFieldRef(V: FieldRef)
    begin
    end;

    procedure OfKeyRef(V: KeyRef)
    begin
    end;

    procedure OfBigText(V: BigText)
    begin
    end;

    procedure OfTextBuilder(V: TextBuilder)
    begin
    end;

    procedure OfSecretText(V: SecretText)
    begin
    end;

    procedure OfInStream(V: InStream)
    begin
    end;

    procedure OfOutStream(V: OutStream)
    begin
    end;

    procedure OfFile(V: File)
    begin
    end;

    procedure OfFileUpload(V: FileUpload)
    begin
    end;

    procedure OfCookie(V: Cookie)
    begin
    end;

    procedure OfNotification(V: Notification)
    begin
    end;

    procedure OfSessionSettings(V: SessionSettings)
    begin
    end;

    procedure OfModuleInfo(V: ModuleInfo)
    begin
    end;

    procedure OfModuleDependencyInfo(V: ModuleDependencyInfo)
    begin
    end;

    procedure OfDataTransfer(V: DataTransfer)
    begin
    end;

    procedure OfDialog(var V: Dialog)
    begin
    end;

    procedure OfFilterPageBuilder(V: FilterPageBuilder)
    begin
    end;

    procedure OfVersion(V: Version)
    begin
    end;

    procedure OfWebServiceActionContext(V: WebServiceActionContext)
    begin
    end;

    procedure OfJsonObject(V: JsonObject)
    begin
    end;

    procedure OfJsonArray(V: JsonArray)
    begin
    end;

    procedure OfJsonToken(V: JsonToken)
    begin
    end;

    procedure OfJsonValue(V: JsonValue)
    begin
    end;

    procedure OfHttpClient(V: HttpClient)
    begin
    end;

    procedure OfHttpContent(V: HttpContent)
    begin
    end;

    procedure OfHttpHeaders(V: HttpHeaders)
    begin
    end;

    procedure OfHttpRequestMessage(V: HttpRequestMessage)
    begin
    end;

    procedure OfHttpResponseMessage(V: HttpResponseMessage)
    begin
    end;

    procedure OfTestHttpRequestMessage(V: TestHttpRequestMessage)
    begin
    end;

    procedure OfTestHttpResponseMessage(V: TestHttpResponseMessage)
    begin
    end;

    procedure OfXmlDocument(V: XmlDocument)
    begin
    end;

    procedure OfXmlElement(V: XmlElement)
    begin
    end;

    procedure OfXmlNode(V: XmlNode)
    begin
    end;

    procedure OfXmlNodeList(V: XmlNodeList)
    begin
    end;

    procedure OfXmlAttribute(V: XmlAttribute)
    begin
    end;

    procedure OfXmlAttributeCollection(V: XmlAttributeCollection)
    begin
    end;

    procedure OfXmlCData(V: XmlCData)
    begin
    end;

    procedure OfXmlComment(V: XmlComment)
    begin
    end;

    procedure OfXmlDeclaration(V: XmlDeclaration)
    begin
    end;

    procedure OfXmlDocumentType(V: XmlDocumentType)
    begin
    end;

    procedure OfXmlNamespaceManager(V: XmlNamespaceManager)
    begin
    end;

    procedure OfXmlNameTable(V: XmlNameTable)
    begin
    end;

    procedure OfXmlProcessingInstruction(V: XmlProcessingInstruction)
    begin
    end;

    procedure OfXmlText(V: XmlText)
    begin
    end;

    procedure OfXmlReadOptions(V: XmlReadOptions)
    begin
    end;

    procedure OfXmlWriteOptions(V: XmlWriteOptions)
    begin
    end;

    procedure OfAction(V: Action)
    begin
    end;

    procedure OfAuditCategory(V: AuditCategory)
    begin
    end;

    procedure OfClientType(V: ClientType)
    begin
    end;

    procedure OfDataClassification(V: DataClassification)
    begin
    end;

    procedure OfDataScope(V: DataScope)
    begin
    end;

    procedure OfDefaultLayout(V: DefaultLayout)
    begin
    end;

    procedure OfErrorType(V: ErrorType)
    begin
    end;

    procedure OfExecutionContext(V: ExecutionContext)
    begin
    end;

    procedure OfExecutionMode(V: ExecutionMode)
    begin
    end;

    procedure OfFieldClass(V: FieldClass)
    begin
    end;

    procedure OfFieldType(V: FieldType)
    begin
    end;

    procedure OfHttpRequestType(V: HttpRequestType)
    begin
    end;

    procedure OfIsolationLevel(V: IsolationLevel)
    begin
    end;

    procedure OfNotificationScope(V: NotificationScope)
    begin
    end;

    procedure OfObjectType(V: ObjectType)
    begin
    end;

    procedure OfPageBackgroundTaskErrorLevel(V: PageBackgroundTaskErrorLevel)
    begin
    end;

    procedure OfPageStyle(V: PageStyle)
    begin
    end;

    procedure OfPromptMode(V: PromptMode)
    begin
    end;

    procedure OfReportFormat(V: ReportFormat)
    begin
    end;

    procedure OfReportLayoutType(V: ReportLayoutType)
    begin
    end;

    procedure OfSecurityFilter(V: SecurityFilter)
    begin
    end;

    procedure OfSecurityOperationResult(V: SecurityOperationResult)
    begin
    end;

    procedure OfTableConnectionType(V: TableConnectionType)
    begin
    end;

    procedure OfTelemetryScope(V: TelemetryScope)
    begin
    end;

    procedure OfTestPermissions(V: TestPermissions)
    begin
    end;

    procedure OfTextEncoding(V: TextEncoding)
    begin
    end;

    procedure OfTransactionModel(V: TransactionModel)
    begin
    end;

    procedure OfTransactionType(V: TransactionType)
    begin
    end;

    procedure OfVerbosity(V: Verbosity)
    begin
    end;

    procedure OfWebServiceActionResultCode(V: WebServiceActionResultCode)
    begin
    end;

    procedure OfList(V: List of [Text])
    begin
    end;

    procedure OfDictionary(V: Dictionary of [Text, Text])
    begin
    end;

    procedure OfUserVerbosity(V: Option Critical,Error,Warning,Normal,Verbose)
    begin
    end;
}

// local object: the control add-in parameter is under test, which no shared fixture has.
codeunit 88881 "ERR AddAct Own Run AddIn"
{
    procedure Run(V: ControlAddIn "MX Cl AddIn")
    begin
    end;

    procedure Run(V: array[2] of Integer)
    begin
    end;
}

// local object: the option parameter is under test, which no shared fixture has.
codeunit 88882 "ERR AddAct Own Run Option"
{
    procedure Run(V: Option Critical,Error,Warning,Normal,Verbose)
    begin
    end;
}

// local object: the letter case of the overloads is under test, which no shared fixture has.
codeunit 88883 "ERR AddAct Case Array Run"
{
    procedure run(V: array[2] of Integer)
    begin
    end;

    procedure RUN(Info: ErrorInfo)
    begin
    end;
}

// local object: the letter case of the overloads is under test, which no shared fixture has.
codeunit 88884 "ERR AddAct Case Info Run"
{
    procedure run(Info: ErrorInfo)
    begin
    end;

    procedure RUN(V: array[2] of Integer)
    begin
    end;
}
