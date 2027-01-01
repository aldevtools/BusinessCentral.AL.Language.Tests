// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-errortype-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer, ALT Universal (through codeunit 77564)
// Area: the correlation id of an Internal ErrorInfo by its history. One test per history: how it was built (Create, order,
//   a default value written, a property written twice), what was done with it before (raised, collected, given to TestField
//   or FieldError, also as a Client error), and the variable that was given to a collected error. Each on every path: raised,
//   beside a Client error, collected, second, nested, the end of the scope, collected again, TestField, raised again.
//   Then every property read after a raise, a collection and a TestField, of the variable given and of the one collected.
// Not covered: two or more Internal errors in one scope and the other property sets, see corpus:"LT EIP Internal Props"
//   (PropertySets_*, HeldErrors_*, CollectedThenChanged_KeepsId). GetLastErrorObject: codeunit 99053 of the OnPrem DotNet app.
// BC versions: 27, 28, 29

codeunit 77565 "ERR ErrorInfo Histories"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "ERR ErrorInfo History Paths";
        CidLbl: Label 'Correlation ID: ', Locked = true;
        RaisedLbl: Label 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh', Locked = true;
        CollectedLbl: Label 'An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh', Locked = true;
        RemovedLbl: Label 'This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.', Locked = true;
        NotShownLbl: Label 'Message not shown because the NavBaseException constructor was used without privacy classification', Locked = true;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.DeleteAll();
        Clear(Observer);
    end;

    // Each hex digit of a correlation id as h (0-9, a-f) or H (A-F); braces and dashes stay. An equals sign, because the observer blanks the id after a colon.
    local procedure Shape(T: Text): Text
    var
        I: Integer;
        Id: Text;
        Result: Text;
    begin
        if StrPos(T, CidLbl) = 0 then
            exit(T);
        Id := IdOf(T);
        for I := 1 to StrLen(Id) do
            case true of
                Id[I] in ['0' .. '9', 'a' .. 'f']:
                    Result += 'h';
                Id[I] in ['A' .. 'F']:
                    Result += 'H';
                else
                    Result += CopyStr(Id, I, 1);
            end;
        exit(CopyStr(T, 1, StrPos(T, CidLbl) - 1) + 'Correlation ID=' + Result);
    end;

    local procedure IdOf(T: Text): Text
    begin
        if StrPos(T, CidLbl) = 0 then
            exit('');
        exit(CopyStr(T, StrPos(T, CidLbl) + StrLen(CidLbl)));
    end;

    // Every path from a new ErrorInfo of this history. The last part says whether the id is the one it was collected with before.
    local procedure ObservePaths(History: Text)
    var
        Way: Text;
        Text: Text;
    begin
        foreach Way in RaiseWays() do begin
            asserterror Paths.Raise(Way, History);
            Observer.Observe(Way, Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
            Observer.Observe(Way + ' true', GetLastErrorText(true));
        end;
        foreach Way in CollectWays() do begin
            Text := Paths.Collected(Way, History);
            Observer.Observe(Way, Shape(Text) + ' | ' + Format(IdOf(Text) = IdOf(Paths.LastBefore())));
        end;
    end;

    local procedure RaiseWays() Ways: List of [Text]
    begin
        Ways.AddRange('raise', 'raise beside client', 'end', 'nested end', 'testfield end', 'collected again end', 'raised again');
    end;

    local procedure CollectWays() Ways: List of [Text]
    begin
        Ways.AddRange('collected', 'second', 'nested', 'collected again', 'testfield', 'testfield value');
    end;

    // KeepsId: it was collected before, and every path but the two raises shows that id again.
    local procedure ExpectPaths(KeepsId: Boolean)
    begin
        Observer.Expect('raise', RaisedLbl + ' | Dialog | No');
        Observer.Expect('raise true', RemovedLbl);
        Observer.Expect('raise beside client', RaisedLbl + ' | Dialog | No');
        Observer.Expect('raise beside client true', RemovedLbl);
        Observer.Expect('end', RaisedLbl + ' | Dialog | ' + Format(KeepsId));
        Observer.Expect('end true', NotShownLbl);
        Observer.Expect('nested end', RaisedLbl + ' | Dialog | ' + Format(KeepsId));
        Observer.Expect('nested end true', NotShownLbl);
        Observer.Expect('testfield end', RaisedLbl + ' | Dialog | ' + Format(KeepsId));
        Observer.Expect('testfield end true', NotShownLbl);
        Observer.Expect('collected again end', RaisedLbl + ' | Dialog | ' + Format(KeepsId));
        Observer.Expect('collected again end true', NotShownLbl);
        Observer.Expect('raised again', RaisedLbl + ' | Dialog | No');
        Observer.Expect('raised again true', RemovedLbl);
        Observer.Expect('collected', CollectedLbl + ' | ' + Format(KeepsId));
        Observer.Expect('second', CollectedLbl + ' | ' + Format(KeepsId));
        Observer.Expect('nested', CollectedLbl + ' | ' + Format(KeepsId));
        Observer.Expect('collected again', CollectedLbl + ' | ' + Format(KeepsId));
        Observer.Expect('testfield', CollectedLbl + ' | ' + Format(KeepsId));
        Observer.Expect('testfield value', CollectedLbl + ' | ' + Format(KeepsId));
    end;

    [Test]
    procedure InternalErrorInfo_Create_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, built with ErrorInfo.Create(Message), shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('Create');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CreateCollectible_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, built with ErrorInfo.Create(Message, true), shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('CreateCollectible');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CreateThenMessage_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, built with ErrorInfo.Create() and a Message set after it, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('CreateThenMessage');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_MessageAfterErrorType_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Message set after ErrorType, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('MessageAfterErrorType');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_DetailedMessageAfterErrorType_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, DetailedMessage set after ErrorType, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('DetailedMessageAfterErrorType');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CollectibleFirst_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Collectible set before Message and ErrorType, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('CollectibleFirst');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_TitleDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Title set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('TitleDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ControlNameDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, ControlName set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('ControlNameDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_TableIdDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, TableId set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('TableIdDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_FieldNoDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, FieldNo set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('FieldNoDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_PageNoDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, PageNo set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('PageNoDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_DetailedMessageDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, DetailedMessage set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('DetailedMessageDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_DataClassificationDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, DataClassification set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('DataClassificationDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_VerbosityDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Verbosity set once, to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('VerbosityDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_MessageDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Message set once, to '', shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('MessageDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_EveryDefault_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, every one of these properties set to the value a fresh ErrorInfo has, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('EveryDefault');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_TitleRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Title set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('TitleRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ControlNameRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, ControlName set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('ControlNameRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_TableIdRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, TableId set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('TableIdRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_FieldNoRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, FieldNo set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('FieldNoRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_PageNoRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, PageNo set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('PageNoRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_DetailedMessageRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, DetailedMessage set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('DetailedMessageRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_DataClassificationRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, DataClassification set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('DataClassificationRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_VerbosityRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Verbosity set to another value and back, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('VerbosityRestored');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_MessageTwice_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, Message set twice, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('MessageTwice');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_DataClassificationTwice_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, DataClassification set twice to the same value, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('DataClassificationTwice');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ErrorTypeTwice_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, ErrorType set to Internal, Client and Internal, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('ErrorTypeTwice');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ClientFirst_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, ErrorType set to Client and then Internal, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('ClientFirst');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_Raised_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('Raised');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedThenTitle_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before, and then Title set, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedThenTitle');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedThenDetailedMessage_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before, and then DetailedMessage set, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedThenDetailedMessage');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedThenDataClassification_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before, and then DataClassification set, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedThenDataClassification');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedThenVerbosity_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before, and then Verbosity set, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedThenVerbosity');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedThenMessage_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before without a Message, and then Message set, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedThenMessage');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedBesideClient_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before while a collecting scope held a Client error, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedBesideClient');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedAsClient_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, raised before as a Client error, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('RaisedAsClient');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_TestFieldAsClient_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, given to a failing TestField before as a Client error, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('TestFieldAsClient');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_FieldErrorAsClient_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, given to FieldError before as a Client error, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('FieldErrorAsClient');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CollectedAsClient_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, given to a collected Error before as a Client error, shows its correlation id without braces on every path, a new one each time.
    begin
        Initialize();

        ObservePaths('CollectedAsClient');
        ExpectPaths(false);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_GivenToError_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, given to an Error before that collected it, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('GivenToError');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_GivenToTestField_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, given to a TestField before that collected it, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('GivenToTestField');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedClientAgain_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, set to Client and back to Internal, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedClientAgain');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedClientAgainAndClassification_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, set to Client and back to Internal, with a DataClassification set after it, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedClientAgainAndClassification');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedCollectedAsClientAgain_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, collected again as a Client error and set back to Internal, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedCollectedAsClientAgain');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedCollectedAsClientAgainAndClassification_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, collected again as a Client error and set back to Internal, with a DataClassification set after it, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedCollectedAsClientAgainAndClassification');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedRaisedAsClientAgain_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, raised as a Client error and set back to Internal, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedRaisedAsClientAgain');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedRaisedAsClientAgainAndClassification_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, raised as a Client error and set back to Internal, with a DataClassification set after it, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedRaisedAsClientAgainAndClassification');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedTestFieldAsClientAgain_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, collected again by TestField as a Client error and set back to Internal, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedTestFieldAsClientAgain');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedTestFieldAsClientAgainAndClassification_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, collected again by TestField as a Client error and set back to Internal, with a DataClassification set after it, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedTestFieldAsClientAgainAndClassification');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedTitleSame_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, and then Title set to '', shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedTitleSame');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedTitleRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, and then Title set and cleared, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedTitleRestored');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedMessageRestored_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected, and then Message replaced and set back, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedMessageRestored');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedRaised_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected and then raised, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedRaised');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedBesideClient_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected as the second error after a Client one, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedBesideClient');
        ExpectPaths(true);
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_ReturnedNested_EveryPath_BareId()
    // CLAIM: an Internal ErrorInfo, collected in the inner one of two collecting scopes, shows its correlation id without braces on every path, and keeps the id it was collected with until it is raised.
    begin
        Initialize();

        ObservePaths('ReturnedNested');
        ExpectPaths(true);
        Observer.Verify();
    end;

    // An Internal ErrorInfo with every property set, or only a Message.
    local procedure Full(AllSet: Boolean) EI: ErrorInfo
    var
        Row: Record "ALT Universal";
        Dimensions: Dictionary of [Text, Text];
    begin
        EI.Message('internal');
        EI.ErrorType(ErrorType::Internal);
        EI.Collectible(true);
        if not AllSet then
            exit;
        Row."Entry No." := 1;
        Dimensions.Add('Key', 'Value');
        EI.DetailedMessage('detail');
        EI.Title('A title');
        EI.ControlName('Control');
        EI.TableId(Database::"ALT Child");
        EI.FieldNo(2);
        EI.PageNo(22);
        EI.RecordId(Row.RecordId);
        EI.SystemId('{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
        EI.CustomDimensions(Dimensions);
        EI.DataClassification(DataClassification::SystemMetadata);
        EI.Verbosity(Verbosity::Warning);
    end;

    local procedure ObserveProperties(EI: ErrorInfo)
    var
        Names: Text;
        Name: Text;
    begin
        Observer.Observe('message', Shape(EI.Message));
        Observer.Observe('detailed message', EI.DetailedMessage);
        Observer.Observe('title', EI.Title);
        Observer.Observe('control name', EI.ControlName);
        Observer.Observe('table', Format(EI.TableId) + ' | ' + Format(EI.FieldNo) + ' | ' + Format(EI.PageNo));
        Observer.Observe('record', Format(EI.RecordId));
        Observer.Observe('system id', Format(EI.SystemId));
        foreach Name in EI.CustomDimensions.Keys() do
            Names += Name + '=' + EI.CustomDimensions.Get(Name) + ';';
        Observer.Observe('custom dimensions', Names);
        Observer.Observe('kind', Format(EI.DataClassification) + ' | ' + Format(EI.Verbosity) + ' | ' + Format(EI.ErrorType) + ' | ' + Format(EI.Collectible));
        Observer.Observe('has call stack', Format(EI.Callstack <> ''));
    end;

    [Test]
    procedure InternalErrorInfo_RaisedEveryProperty_PropertiesAfter()
    // CLAIM: the variable that was raised keeps every property but the DataClassification, which reads CustomerContent.
    var
        EI: ErrorInfo;
    begin
        Initialize();

        EI := Full(true);
        EI.Collectible(false);
        if Paths.TryError(EI) then;
        ObserveProperties(EI);
        Observer.Expect('message', 'internal');
        Observer.Expect('detailed message', 'detail');
        Observer.Expect('title', 'A title');
        Observer.Expect('control name', 'Control');
        Observer.Expect('table', '60005 | 2 | 22');
        Observer.Expect('record', 'ALT Universal: 1');
        Observer.Expect('system id', '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
        Observer.Expect('custom dimensions', 'Key=Value;');
        Observer.Expect('kind', 'CustomerContent | Warning | Internal | No');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_RaisedNoProperty_PropertiesAfter()
    // CLAIM: the variable that was raised without other properties keeps its Message and the default of each other property.
    var
        EI: ErrorInfo;
    begin
        Initialize();

        EI := Full(false);
        EI.Collectible(false);
        if Paths.TryError(EI) then;
        ObserveProperties(EI);
        Observer.Expect('message', 'internal');
        Observer.Expect('detailed message', '');
        Observer.Expect('title', '');
        Observer.Expect('control name', '');
        Observer.Expect('table', '0 | 0 | 0');
        Observer.Expect('record', '');
        Observer.Expect('system id', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('custom dimensions', '');
        Observer.Expect('kind', 'CustomerContent | Error | Internal | No');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_GivenToErrorEveryProperty_PropertiesAfter()
    // CLAIM: the variable given to an Error that collected it keeps every property, its Message and DataClassification too.
    var
        EI: ErrorInfo;
        C: ErrorInfo;
    begin
        Initialize();

        EI := Full(true);
        C := Paths.Collect(EI);
        ObserveProperties(EI);
        Observer.Expect('message', 'internal');
        Observer.Expect('detailed message', 'detail');
        Observer.Expect('title', 'A title');
        Observer.Expect('control name', 'Control');
        Observer.Expect('table', '60005 | 2 | 22');
        Observer.Expect('record', 'ALT Universal: 1');
        Observer.Expect('system id', '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
        Observer.Expect('custom dimensions', 'Key=Value;');
        Observer.Expect('kind', 'SystemMetadata | Warning | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_GivenToErrorNoProperty_PropertiesAfter()
    // CLAIM: the variable given to an Error that collected it keeps its Message and the default of each other property.
    var
        EI: ErrorInfo;
        C: ErrorInfo;
    begin
        Initialize();

        EI := Full(false);
        C := Paths.Collect(EI);
        ObserveProperties(EI);
        Observer.Expect('message', 'internal');
        Observer.Expect('detailed message', '');
        Observer.Expect('title', '');
        Observer.Expect('control name', '');
        Observer.Expect('table', '0 | 0 | 0');
        Observer.Expect('record', '');
        Observer.Expect('system id', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('custom dimensions', '');
        Observer.Expect('kind', 'CustomerContent | Error | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_GivenToTestFieldEveryProperty_PropertiesAfter()
    // CLAIM: the variable given to a TestField that collected it keeps every property, its Message and DataClassification too.
    var
        EI: ErrorInfo;
        C: ErrorInfo;
    begin
        Initialize();

        EI := Full(true);
        C := Paths.CollectByTestField(EI);
        ObserveProperties(EI);
        Observer.Expect('message', 'internal');
        Observer.Expect('detailed message', 'detail');
        Observer.Expect('title', 'A title');
        Observer.Expect('control name', 'Control');
        Observer.Expect('table', '60005 | 2 | 22');
        Observer.Expect('record', 'ALT Universal: 1');
        Observer.Expect('system id', '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
        Observer.Expect('custom dimensions', 'Key=Value;');
        Observer.Expect('kind', 'SystemMetadata | Warning | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_GivenToTestFieldNoProperty_PropertiesAfter()
    // CLAIM: the variable given to a TestField that collected it keeps its Message and the defaults; the field is not written to it.
    var
        EI: ErrorInfo;
        C: ErrorInfo;
    begin
        Initialize();

        EI := Full(false);
        C := Paths.CollectByTestField(EI);
        ObserveProperties(EI);
        Observer.Expect('message', 'internal');
        Observer.Expect('detailed message', '');
        Observer.Expect('title', '');
        Observer.Expect('control name', '');
        Observer.Expect('table', '0 | 0 | 0');
        Observer.Expect('record', '');
        Observer.Expect('system id', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('custom dimensions', '');
        Observer.Expect('kind', 'CustomerContent | Error | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CollectedByErrorEveryProperty_PropertiesAfter()
    // CLAIM: the ErrorInfo an Error collected has the generic Message with a correlation id and every other property that was set.
    var
        EI: ErrorInfo;
    begin
        Initialize();

        EI := Full(true);
        EI := Paths.Collect(EI);
        ObserveProperties(EI);
        Observer.Expect('message', CollectedLbl);
        Observer.Expect('detailed message', 'detail');
        Observer.Expect('title', 'A title');
        Observer.Expect('control name', 'Control');
        Observer.Expect('table', '60005 | 2 | 22');
        Observer.Expect('record', 'ALT Universal: 1');
        Observer.Expect('system id', '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
        Observer.Expect('custom dimensions', 'Key=Value;');
        Observer.Expect('kind', 'SystemMetadata | Warning | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CollectedByErrorNoProperty_PropertiesAfter()
    // CLAIM: the ErrorInfo an Error collected has the generic Message with a correlation id and the default of each other property.
    var
        EI: ErrorInfo;
    begin
        Initialize();

        EI := Full(false);
        EI := Paths.Collect(EI);
        ObserveProperties(EI);
        Observer.Expect('message', CollectedLbl);
        Observer.Expect('detailed message', '');
        Observer.Expect('title', '');
        Observer.Expect('control name', '');
        Observer.Expect('table', '0 | 0 | 0');
        Observer.Expect('record', '');
        Observer.Expect('system id', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('custom dimensions', '');
        Observer.Expect('kind', 'CustomerContent | Error | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CollectedByTestFieldEveryProperty_PropertiesAfter()
    // CLAIM: the ErrorInfo a TestField collected has the generic Message with a correlation id and every other property that was set.
    var
        EI: ErrorInfo;
    begin
        Initialize();

        EI := Full(true);
        EI := Paths.CollectByTestField(EI);
        ObserveProperties(EI);
        Observer.Expect('message', CollectedLbl);
        Observer.Expect('detailed message', 'detail');
        Observer.Expect('title', 'A title');
        Observer.Expect('control name', 'Control');
        Observer.Expect('table', '60005 | 2 | 22');
        Observer.Expect('record', 'ALT Universal: 1');
        Observer.Expect('system id', '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
        Observer.Expect('custom dimensions', 'Key=Value;');
        Observer.Expect('kind', 'SystemMetadata | Warning | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InternalErrorInfo_CollectedByTestFieldNoProperty_PropertiesAfter()
    // CLAIM: the ErrorInfo a TestField collected has the generic Message with a correlation id, and DetailedMessage, TableId, FieldNo and RecordId of the field.
    var
        EI: ErrorInfo;
    begin
        Initialize();

        EI := Full(false);
        EI := Paths.CollectByTestField(EI);
        ObserveProperties(EI);
        Observer.Expect('message', CollectedLbl);
        Observer.Expect('detailed message', 'Text Field must have a value in ALT Universal: Entry No.=1. It cannot be zero or empty.');
        Observer.Expect('title', '');
        Observer.Expect('control name', '');
        Observer.Expect('table', '60000 | 6 | 0');
        Observer.Expect('record', 'ALT Universal: 1');
        Observer.Expect('system id', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('custom dimensions', '');
        Observer.Expect('kind', 'CustomerContent | Error | Internal | Yes');
        Observer.Expect('has call stack', 'Yes');
        Observer.Verify();
    end;
}
