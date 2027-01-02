// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrorobject-method
// Scope: OnPrem (DotNet)
// Fixtures used: Probe Observer, ALT Universal (through codeunit 77564 of the Cloud app)
// Area: GetLastErrorObject after an Internal ErrorInfo, by its history: the histories and the raising paths of codeunit 77565.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.Exception"; ErrHistException) { }
    }
}

codeunit 99053 "ERR ErrorInfo Hist Object"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "ERR ErrorInfo History Paths";
        CidLbl: Label 'Correlation ID: ', Locked = true;
        EmptyIdLbl: Label '00000000-0000-0000-0000-000000000000', Locked = true;
        CollectedLbl: Label 'An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=00000000-0000-0000-0000-000000000000', Locked = true;
        CollectedRaisedLbl: Label 'An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh', Locked = true;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Clear(Observer);
    end;

    // The empty id stays as it is; of any other one each hex digit is h (0-9, a-f) or H (A-F), braces and dashes stay. An equals sign, because the observer blanks the id after a colon.
    local procedure Shape(T: Text): Text
    var
        I: Integer;
        Id: Text;
        Result: Text;
    begin
        if StrPos(T, CidLbl) = 0 then
            exit(T);
        Id := IdOf(T);
        if Id = EmptyIdLbl then
            exit(CopyStr(T, 1, StrPos(T, CidLbl) - 1) + 'Correlation ID=' + Id);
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

    // The Message of the exception, and whether its id is the one of GetLastErrorText.
    local procedure ObservePaths(History: Text)
    var
        Exc: DotNet ErrHistException;
        Ways: List of [Text];
        Way: Text;
        LastText: Text;
        ExcMessage: Text;
    begin
        Ways.AddRange('raise', 'raise beside client', 'end', 'nested end', 'testfield end', 'collected again end', 'raised again');
        foreach Way in Ways do begin
            asserterror Paths.Raise(Way, History);
            LastText := GetLastErrorText();
            Exc := GetLastErrorObject();
            ExcMessage := Exc.Message;
            Observer.Observe(Way, Shape(ExcMessage) + ' | ' + Format(IdOf(ExcMessage) = IdOf(LastText)));
        end;
    end;

    local procedure ExpectPaths()
    begin
        Observer.Expect('raise', CollectedRaisedLbl + ' | Yes');
        Observer.Expect('raise beside client', CollectedRaisedLbl + ' | Yes');
        Observer.Expect('end', CollectedLbl + ' | Yes');
        Observer.Expect('nested end', CollectedLbl + ' | Yes');
        Observer.Expect('testfield end', CollectedLbl + ' | Yes');
        Observer.Expect('collected again end', CollectedLbl + ' | Yes');
        Observer.Expect('raised again', CollectedRaisedLbl + ' | Yes');
    end;

    [Test]
    procedure GetLastErrorObject_Create_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, built with ErrorInfo.Create(Message), gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('Create');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_CreateCollectible_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, built with ErrorInfo.Create(Message, true), gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('CreateCollectible');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_CreateThenMessage_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, built with ErrorInfo.Create() and a Message set after it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('CreateThenMessage');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_MessageAfterErrorType_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Message set after ErrorType, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('MessageAfterErrorType');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_DetailedMessageAfterErrorType_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, DetailedMessage set after ErrorType, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('DetailedMessageAfterErrorType');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_CollectibleFirst_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Collectible set before Message and ErrorType, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('CollectibleFirst');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_TitleDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Title set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('TitleDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ControlNameDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, ControlName set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ControlNameDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_TableIdDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, TableId set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('TableIdDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_FieldNoDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, FieldNo set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('FieldNoDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_PageNoDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, PageNo set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('PageNoDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_DetailedMessageDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, DetailedMessage set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('DetailedMessageDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_DataClassificationDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, DataClassification set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('DataClassificationDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_VerbosityDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Verbosity set once, to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('VerbosityDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_MessageDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Message set once, to '', gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('MessageDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_EveryDefault_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, every one of these properties set to the value a fresh ErrorInfo has, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('EveryDefault');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_TitleRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Title set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('TitleRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ControlNameRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, ControlName set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ControlNameRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_TableIdRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, TableId set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('TableIdRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_FieldNoRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, FieldNo set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('FieldNoRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_PageNoRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, PageNo set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('PageNoRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_DetailedMessageRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, DetailedMessage set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('DetailedMessageRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_DataClassificationRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, DataClassification set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('DataClassificationRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_VerbosityRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Verbosity set to another value and back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('VerbosityRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_MessageTwice_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, Message set twice, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('MessageTwice');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_DataClassificationTwice_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, DataClassification set twice to the same value, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('DataClassificationTwice');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ErrorTypeTwice_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, ErrorType set to Internal, Client and Internal, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ErrorTypeTwice');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ClientFirst_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, ErrorType set to Client and then Internal, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ClientFirst');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_Raised_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('Raised');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedThenTitle_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before, and then Title set, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedThenTitle');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedThenDetailedMessage_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before, and then DetailedMessage set, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedThenDetailedMessage');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedThenDataClassification_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before, and then DataClassification set, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedThenDataClassification');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedThenVerbosity_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before, and then Verbosity set, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedThenVerbosity');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedThenMessage_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before without a Message, and then Message set, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedThenMessage');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedBesideClient_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before while a collecting scope held a Client error, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedBesideClient');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_RaisedAsClient_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, raised before as a Client error, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('RaisedAsClient');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_TestFieldAsClient_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, given to a failing TestField before as a Client error, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('TestFieldAsClient');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_FieldErrorAsClient_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, given to FieldError before as a Client error, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('FieldErrorAsClient');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_CollectedAsClient_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, given to a collected Error before as a Client error, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('CollectedAsClient');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_GivenToError_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, given to an Error before that collected it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('GivenToError');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_GivenToTestField_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, given to a TestField before that collected it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('GivenToTestField');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedClientAgain_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, set to Client and back to Internal, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedClientAgain');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedClientAgainAndClassification_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, set to Client and back to Internal, with a DataClassification set after it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedClientAgainAndClassification');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedCollectedAsClientAgain_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, collected again as a Client error and set back to Internal, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedCollectedAsClientAgain');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedCollectedAsClientAgainAndClassification_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, collected again as a Client error and set back to Internal, with a DataClassification set after it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedCollectedAsClientAgainAndClassification');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedRaisedAsClientAgain_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, raised as a Client error and set back to Internal, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedRaisedAsClientAgain');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedRaisedAsClientAgainAndClassification_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, raised as a Client error and set back to Internal, with a DataClassification set after it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedRaisedAsClientAgainAndClassification');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedTestFieldAsClientAgain_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, collected again by TestField as a Client error and set back to Internal, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedTestFieldAsClientAgain');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedTestFieldAsClientAgainAndClassification_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, collected again by TestField as a Client error and set back to Internal, with a DataClassification set after it, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedTestFieldAsClientAgainAndClassification');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedTitleSame_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, and then Title set to '', gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedTitleSame');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedTitleRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, and then Title set and cleared, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedTitleRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedMessageRestored_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected, and then Message replaced and set back, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedMessageRestored');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedRaised_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected and then raised, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedRaised');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedBesideClient_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected as the second error after a Client one, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedBesideClient');
        ExpectPaths();
        Observer.Verify();
    end;

    [Test]
    procedure GetLastErrorObject_ReturnedNested_IdOfLastErrorText()
    // CLAIM: an Internal ErrorInfo, collected in the inner one of two collecting scopes, gives GetLastErrorObject the generic text, a line break and the id of GetLastErrorText, the empty Guid when a collecting procedure ends.
    begin
        Initialize();

        ObservePaths('ReturnedNested');
        ExpectPaths();
        Observer.Verify();
    end;
}
