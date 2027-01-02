// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-errortype-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal
// Area: the objects behind codeunits 77565 and 99053: builds an Internal ErrorInfo with a history and uses it in every way.
// BC versions: 27, 28, 29

// local object: the Cloud and the OnPrem DotNet test app build and use the same ErrorInfo through it.
codeunit 77564 "ERR ErrorInfo History Paths"
{
    // An Internal ErrorInfo with the given history. LastBefore is the text it was raised or collected with before as an Internal error, or blank.
    procedure Make(History: Text; Collectible: Boolean) EI: ErrorInfo
    var
        Collected: ErrorInfo;
    begin
        Before := '';
        case History of
            'Create':
                begin
                    EI := ErrorInfo.Create('internal');
                    EI.ErrorType(ErrorType::Internal);
                end;
            'CreateCollectible':
                begin
                    EI := ErrorInfo.Create('internal', true);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'CreateThenMessage':
                begin
                    EI := ErrorInfo.Create();
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                end;
            'MessageAfterErrorType':
                begin
                    EI.ErrorType(ErrorType::Internal);
                    EI.Message('internal');
                end;
            'DetailedMessageAfterErrorType':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.DetailedMessage('detail');
                end;
            'CollectibleFirst':
                begin
                    EI.Collectible(true);
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                end;
            'TitleDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Title('');
                end;
            'ControlNameDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.ControlName('');
                end;
            'TableIdDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.TableId(0);
                end;
            'FieldNoDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.FieldNo(0);
                end;
            'PageNoDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.PageNo(0);
                end;
            'DetailedMessageDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.DetailedMessage('');
                end;
            'DataClassificationDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::CustomerContent);
                end;
            'VerbosityDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Verbosity(Verbosity::Error);
                end;
            'MessageDefault':
                begin
                    EI.Message('');
                    EI.ErrorType(ErrorType::Internal);
                end;
            'EveryDefault':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Title('');
                    EI.ControlName('');
                    EI.TableId(0);
                    EI.FieldNo(0);
                    EI.PageNo(0);
                    EI.DetailedMessage('');
                    EI.DataClassification(DataClassification::CustomerContent);
                    EI.Verbosity(Verbosity::Error);
                end;
            'TitleRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Title('A title');
                    EI.Title('');
                end;
            'ControlNameRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.ControlName('Text Field');
                    EI.ControlName('');
                end;
            'TableIdRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.TableId(Database::"ALT Universal");
                    EI.TableId(0);
                end;
            'FieldNoRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.FieldNo(6);
                    EI.FieldNo(0);
                end;
            'PageNoRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.PageNo(22);
                    EI.PageNo(0);
                end;
            'DetailedMessageRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.DetailedMessage('detail');
                    EI.DetailedMessage('');
                end;
            'DataClassificationRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::SystemMetadata);
                    EI.DataClassification(DataClassification::CustomerContent);
                end;
            'VerbosityRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Verbosity(Verbosity::Verbose);
                    EI.Verbosity(Verbosity::Error);
                end;
            'MessageTwice':
                begin
                    EI.Message('first');
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                end;
            'DataClassificationTwice':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::SystemMetadata);
                    EI.DataClassification(DataClassification::SystemMetadata);
                end;
            'ErrorTypeTwice':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.ErrorType(ErrorType::Client);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'ClientFirst':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Client);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'Raised':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    if TryError(EI) then;
                    Before := GetLastErrorText();
                end;
            'RaisedThenTitle':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    if TryError(EI) then;
                    Before := GetLastErrorText();
                    EI.Title('A title');
                end;
            'RaisedThenDetailedMessage':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    if TryError(EI) then;
                    Before := GetLastErrorText();
                    EI.DetailedMessage('detail');
                end;
            'RaisedThenDataClassification':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    if TryError(EI) then;
                    Before := GetLastErrorText();
                    EI.DataClassification(DataClassification::SystemMetadata);
                end;
            'RaisedThenVerbosity':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    if TryError(EI) then;
                    Before := GetLastErrorText();
                    EI.Verbosity(Verbosity::Verbose);
                end;
            'RaisedThenMessage':
                begin
                    EI.ErrorType(ErrorType::Internal);
                    if TryError(EI) then;
                    Before := GetLastErrorText();
                    EI.Message('internal');
                end;
            'RaisedBesideClient':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    if TryErrorInScope(EI) then;
                    Before := GetLastErrorText();
                end;
            'RaisedAsClient':
                begin
                    EI.Message('internal');
                    if TryError(EI) then;
                    EI.ErrorType(ErrorType::Internal);
                end;
            'TestFieldAsClient':
                begin
                    EI.Message('internal');
                    if TryTestField(EI) then;
                    EI.ErrorType(ErrorType::Internal);
                end;
            'FieldErrorAsClient':
                begin
                    EI.Message('internal');
                    if TryFieldError(EI) then;
                    EI.ErrorType(ErrorType::Internal);
                end;
            'CollectedAsClient':
                begin
                    EI.Message('internal');
                    EI.Collectible(true);
                    Collected := Collect(EI);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'GivenToError':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    Before := Collect(EI).Message;
                end;
            'GivenToTestField':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    Before := CollectByTestField(EI).Message;
                end;
            'ReturnedClientAgain':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'ReturnedClientAgainAndClassification':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::SystemMetadata);
                end;
            'ReturnedCollectedAsClientAgain':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI := Collect(EI);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'ReturnedCollectedAsClientAgainAndClassification':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI := Collect(EI);
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::SystemMetadata);
                end;
            'ReturnedRaisedAsClientAgain':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI.Collectible(false);
                    if TryError(EI) then;
                    EI.ErrorType(ErrorType::Internal);
                end;
            'ReturnedRaisedAsClientAgainAndClassification':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI.Collectible(false);
                    if TryError(EI) then;
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::SystemMetadata);
                end;
            'ReturnedTestFieldAsClientAgain':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI := CollectByTestField(EI);
                    EI.ErrorType(ErrorType::Internal);
                end;
            'ReturnedTestFieldAsClientAgainAndClassification':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.ErrorType(ErrorType::Client);
                    EI := CollectByTestField(EI);
                    EI.ErrorType(ErrorType::Internal);
                    EI.DataClassification(DataClassification::SystemMetadata);
                end;
            'ReturnedTitleSame':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.Title('');
                end;
            'ReturnedTitleRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.Title('A title');
                    EI.Title('');
                end;
            'ReturnedMessageRestored':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.Message('another');
                    EI.Message(Before);
                end;
            'ReturnedRaised':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := Collect(EI);
                    Before := EI.Message;
                    EI.Collectible(false);
                    if TryError(EI) then;
                end;
            'ReturnedBesideClient':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := CollectSecond(EI);
                    Before := EI.Message;
                end;
            'ReturnedNested':
                begin
                    EI.Message('internal');
                    EI.ErrorType(ErrorType::Internal);
                    EI.Collectible(true);
                    EI := CollectNested(EI);
                    Before := EI.Message;
                end;
            else
                Error('no history %1', History);
        end;
        EI.Collectible(Collectible);
    end;

    procedure LastBefore(): Text
    begin
        exit(Before);
    end;

    // The ways that end in an error.
    procedure Raise(Way: Text; History: Text)
    begin
        case Way of
            'raise':
                Error(Make(History, false));
            'raise beside client':
                RaiseBesideClient(Make(History, false));
            'end':
                Leave(Make(History, true));
            'nested end':
                LeaveNested(Make(History, true));
            'testfield end':
                LeaveTestField(Make(History, true), false);
            'collected again end':
                Leave(CollectValue(Make(History, true)));
            'raised again':
                RaiseNotCollectible(CollectValue(Make(History, true)));
            else
                Error('no way %1', Way);
        end;
    end;

    // The ways that collect: the collected Message.
    procedure Collected(Way: Text; History: Text): Text
    begin
        case Way of
            'collected':
                exit(CollectValue(Make(History, true)).Message);
            'second':
                exit(CollectSecond(Make(History, true)).Message);
            'nested':
                exit(CollectNested(Make(History, true)).Message);
            'collected again':
                exit(CollectValue(CollectValue(Make(History, true))).Message);
            'testfield':
                exit(CollectTestFieldValue(Make(History, true)).Message);
            'testfield value':
                exit(CollectTestFieldWithValue(Make(History, true)).Message);
            else
                Error('no way %1', Way);
        end;
    end;

    // The collecting procedures take EI by reference, so a history can go on with the variable it gave.
    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure Collect(var EI: ErrorInfo): ErrorInfo
    begin
        Error(EI);
        exit(GetCollectedErrors(true).Get(1));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure CollectByTestField(var EI: ErrorInfo): ErrorInfo
    begin
        TestEmptyField(EI, false);
        exit(GetCollectedErrors(true).Get(1));
    end;

    [TryFunction]
    procedure TryError(var EI: ErrorInfo)
    begin
        Error(EI);
    end;

    local procedure CollectValue(EI: ErrorInfo): ErrorInfo
    begin
        exit(Collect(EI));
    end;

    local procedure CollectTestFieldValue(EI: ErrorInfo): ErrorInfo
    begin
        exit(CollectByTestField(EI));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectTestFieldWithValue(EI: ErrorInfo): ErrorInfo
    begin
        TestEmptyField(EI, true);
        exit(GetCollectedErrors(true).Get(1));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectSecond(EI: ErrorInfo): ErrorInfo
    begin
        Error(ClientError());
        Error(EI);
        exit(GetCollectedErrors(true).Get(2));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectNested(EI: ErrorInfo): ErrorInfo
    begin
        exit(CollectValue(EI));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure RaiseBesideClient(EI: ErrorInfo)
    begin
        Error(ClientError());
        Error(EI);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Leave(EI: ErrorInfo)
    begin
        Error(EI);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure LeaveNested(EI: ErrorInfo)
    begin
        Leave(EI);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure LeaveTestField(EI: ErrorInfo; WithValue: Boolean)
    begin
        TestEmptyField(EI, WithValue);
    end;

    local procedure RaiseNotCollectible(EI: ErrorInfo)
    begin
        EI.Collectible(false);
        Error(EI);
    end;

    [TryFunction]
    local procedure TryErrorInScope(var EI: ErrorInfo)
    begin
        ErrorInScope(EI);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure ErrorInScope(var EI: ErrorInfo)
    begin
        Error(ClientError());
        Error(EI);
    end;

    [TryFunction]
    local procedure TryTestField(var EI: ErrorInfo)
    begin
        TestEmptyField(EI, false);
    end;

    [TryFunction]
    local procedure TryFieldError(var EI: ErrorInfo)
    var
        Row: Record "ALT Universal";
    begin
        Row.FieldError("Text Field", EI);
    end;

    local procedure TestEmptyField(var EI: ErrorInfo; WithValue: Boolean)
    var
        Row: Record "ALT Universal";
    begin
        Row."Entry No." := 1;
        if WithValue then
            Row.TestField("Text Field", 'x', EI)
        else
            Row.TestField("Text Field", EI);
    end;

    local procedure ClientError() EI: ErrorInfo
    begin
        EI.Message('client');
        EI.Collectible(true);
    end;

    var
        Before: Text;
}
