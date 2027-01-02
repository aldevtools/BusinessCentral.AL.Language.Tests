// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-dataclassification-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALT Universal (table 60000), ALT ErrorInfo Action Sink (codeunit 60352) and
//   LT EIT Raiser (codeunit 77401, ErrorInfoInternalText.al); self-contained test codeunit 77480
// Probe: follow-up of ErrorInfoInternalText.al (al-runner issue 9741: an Internal ErrorInfo with DataClassification SystemMetadata),
// written against a local BC 29.1 OnPrem container. Every literal asserted below is what that container produced.
// Facts: an Internal ErrorInfo with a Message and ONE property set to a value other than a fresh ErrorInfo's shows the same text as
// without that property. Ids are written as h, as in ErrorInfoInternalText.al: 36 characters, lower case hex with dashes, NO braces.
//   - The *_EveryPath tests: every member of DataClassification other than CustomerContent (ToBeClassified,
//     EndUserIdentifiableInformation, AccountData, EndUserPseudonymousIdentifiers, OrganizationIdentifiableInformation,
//     SystemMetadata) and every member of Verbosity other than Error (Critical, Warning, Normal, Verbose), each set before ErrorType
//     and each set after it (the *AfterErrorType_EveryPath tests); SystemMetadata and Verbose also by assignment; and with no property set: with a Message, without one,
//     and with a DetailedMessage. On every path:
//     - raised not collectible: after asserterror, a [TryFunction] that returns false, Codeunit.Run of an instance that returns
//       false, and while the collecting scope holds a collected Client error: the generic text, a backslash, 'Correlation ID: '
//       and the id; code Dialog. After asserterror, GetLastErrorText(false) is the same text and GetLastErrorText(true) is the
//       personal data removed text.
//     - collected in one collecting procedure, as the second error after a collected Client error, and in the inner one of two
//       nested collecting procedures: the generic text, CR LF, 'Correlation ID: ' and the id. The end of the collecting procedure
//       (and of the outer nested one, with the inner id) raises it with a backslash, code Dialog.
//     - an ErrorInfo GetCollectedErrors returned, collected again: the same Message (same id); given to TestField("Text Field",
//       EI) in a collecting procedure: that Message collected unchanged, and the end raises its id; collected again by a
//       collecting procedure that ends with it: the backslash text with the same id; made not collectible and raised: the
//       backslash text with a NEW id.
//     - TestField("Text Field", EI) and TestField("Text Field", 'x', EI) on a row whose Text Field is empty, in a collecting
//       procedure: 1 collected error with the CR LF text; the end of the procedure raises the backslash text with the same id.
//     - GetLastErrorText(true) after the end of every collecting procedure above that holds the collected error is 'Message not
//       shown because the NavBaseException constructor was used without privacy classification', not the personal data removed
//       text a direct raise gives. GetLastErrorText(false) there is the backslash text, as GetLastErrorText().
//   - The *_RaisedText tests, one value each: Title, ControlName, TableId (an existing table), FieldNo, PageNo, RecordId, SystemId,
//     CustomDimensions (one entry, or only read), one AddAction, one AddNavigationAction, and SystemMetadata together with a
//     DetailedMessage, without a Message or with Verbose: raised not collectible under asserterror, the same backslash text, code
//     Dialog; GetLastErrorText(false) the same text, GetLastErrorText(true) the personal data removed text.
//   - The matrix tests at the end: every property alone, every pair and all of them, on every path; no property while the scope holds
//     other errors, Internal ones included, and in three nested scopes; and one changed after it was collected. The id never has
//     braces. One collected before keeps its id, also when its Message was changed since.
//   - NoProperty_DetailedMessageWithoutMessage_EveryPath: a DetailedMessage without a Message gives the same on every path.
//   The order of the setters makes no difference: each member set after ErrorType gives what it gives set before it.
//   Not measured here: other values of the open-valued properties, ErrorInfo.Create with a record, and the failure text
//   read in a TestRunner's OnAfterTestRun (a test cannot run a TestRunner codeunit, see ErrorInfoInternalText.al).
// BC versions: 27, 28, 29 (the same values on 27.5, 28.5 and 29.0 in corpus CI, and on 29.1 locally; the tests from NoProperty_DetailedMessageWithoutMessage_EveryPath on: 28.5 locally).

codeunit 77480 "LT EIP Internal Props"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Shape writes every "Correlation ID: " label as "Correlation ID=" and each hex digit of the id after it as h (0-9, a-f) or
    // H (A-F); braces and dashes stay. IdOf is the id after the first label, without braces, in lower case.
    local procedure Shape(T: Text): Text
    var
        P: Integer;
        Result: Text;
        Rest: Text;
        Id: Text;
    begin
        if StrPos(T, CidLbl) = 0 then
            exit('[no id] ' + T);
        Rest := T;
        P := StrPos(Rest, CidLbl);
        while P > 0 do begin
            Result += CopyStr(Rest, 1, P - 1) + 'Correlation ID=';
            Rest := CopyStr(Rest, P + StrLen(CidLbl));
            Id := IdPart(Rest);
            Result += HexShape(Id);
            Rest := CopyStr(Rest, StrLen(Id) + 1);
            P := StrPos(Rest, CidLbl);
        end;
        exit(Result + Rest);
    end;

    local procedure IdPart(Rest: Text): Text
    var
        i: Integer;
    begin
        i := 1;
        while (i <= StrLen(Rest)) and (StrPos('0123456789abcdefABCDEF{}-', CopyStr(Rest, i, 1)) > 0) do
            i += 1;
        exit(CopyStr(Rest, 1, i - 1));
    end;

    local procedure IdOf(T: Text): Text
    var
        P: Integer;
    begin
        P := StrPos(T, CidLbl);
        if P = 0 then
            exit('');
        exit(LowerCase(DelChr(IdPart(CopyStr(T, P + StrLen(CidLbl))), '=', '{}')));
    end;

    local procedure HexShape(Id: Text): Text
    var
        i: Integer;
        C: Integer;
        Result: Text;
    begin
        for i := 1 to StrLen(Id) do begin
            C := Id[i];
            case true of
                (C >= 48) and (C <= 57), (C >= 97) and (C <= 102):
                    Result += 'h';
                (C >= 65) and (C <= 70):
                    Result += 'H';
                else
                    Result += CopyStr(Id, i, 1);
            end;
        end;
        exit(Result);
    end;

    // A fresh ErrorInfo with a Message, the one property of Kind set to a value other than a fresh ErrorInfo's, ErrorType Internal
    // and the given Collectible, set in the order the repro of al-runner issue 9741 sets them. Kind 0 sets none, kinds 1 to 12 are
    // enum values (every member other than the fresh one), 13 to 22 each member of kinds 1 to 12 set after ErrorType, 101 to 114
    // other properties and combinations, 115 no Message, 116 a DetailedMessage and 117 a DetailedMessage without a Message, with no
    // other property.
    local procedure Build(Kind: Integer; Collectible: Boolean): ErrorInfo
    var
        EI: ErrorInfo;
        Row: Record "ALT Universal";
        Dimensions: Dictionary of [Text, Text];
    begin
        if not (Kind in [113, 115, 117]) then
            EI.Message('internal with one property set');
        case Kind of
            1:
                EI.DataClassification(DataClassification::ToBeClassified);
            2:
                EI.DataClassification(DataClassification::EndUserIdentifiableInformation);
            3:
                EI.DataClassification(DataClassification::AccountData);
            4:
                EI.DataClassification(DataClassification::EndUserPseudonymousIdentifiers);
            5:
                EI.DataClassification(DataClassification::OrganizationIdentifiableInformation);
            6:
                EI.DataClassification(DataClassification::SystemMetadata);
            7:
                EI.DataClassification := DataClassification::SystemMetadata;
            8:
                EI.Verbosity(Verbosity::Critical);
            9:
                EI.Verbosity(Verbosity::Warning);
            10:
                EI.Verbosity(Verbosity::Normal);
            11:
                EI.Verbosity(Verbosity::Verbose);
            12:
                EI.Verbosity := Verbosity::Verbose;
            101:
                EI.Title('A title');
            102:
                EI.ControlName('Text Field');
            103:
                EI.TableId(Database::"ALT Universal");
            104:
                EI.FieldNo(6);
            105:
                EI.PageNo(22);
            106:
                begin
                    Row."Entry No." := 1;
                    EI.RecordId(Row.RecordId);
                end;
            107:
                EI.SystemId(CreateGuid());
            108:
                begin
                    Dimensions.Add('Key', 'Value');
                    EI.CustomDimensions(Dimensions);
                end;
            109:
                EI.CustomDimensions();
            110:
                EI.AddAction('Fix it', Codeunit::"ALT ErrorInfo Action Sink", 'HandleErrorAction');
            111:
                EI.AddNavigationAction('Open it');
            112:
                begin
                    EI.DataClassification(DataClassification::SystemMetadata);
                    EI.DetailedMessage('detail of the internal error');
                end;
            113:
                EI.DataClassification(DataClassification::SystemMetadata);
            114:
                begin
                    EI.DataClassification(DataClassification::SystemMetadata);
                    EI.Verbosity(Verbosity::Verbose);
                end;
            116, 117:
                EI.DetailedMessage('detail of the internal error');
        end;
        EI.ErrorType(ErrorType::Internal);
        // Kinds 13 to 22 set the property after ErrorType.
        case Kind of
            13:
                EI.DataClassification(DataClassification::SystemMetadata);
            14:
                EI.Verbosity(Verbosity::Verbose);
            15:
                EI.DataClassification(DataClassification::ToBeClassified);
            16:
                EI.DataClassification(DataClassification::EndUserIdentifiableInformation);
            17:
                EI.DataClassification(DataClassification::AccountData);
            18:
                EI.DataClassification(DataClassification::EndUserPseudonymousIdentifiers);
            19:
                EI.DataClassification(DataClassification::OrganizationIdentifiableInformation);
            20:
                EI.Verbosity(Verbosity::Critical);
            21:
                EI.Verbosity(Verbosity::Warning);
            22:
                EI.Verbosity(Verbosity::Normal);
        end;
        EI.Collectible(Collectible);
        exit(EI);
    end;

    local procedure CollectibleClient(Msg: Text): ErrorInfo
    var
        EI: ErrorInfo;
    begin
        EI.Message(Msg);
        EI.ErrorType(ErrorType::Client);
        EI.Collectible(true);
        exit(EI);
    end;

    [TryFunction]
    local procedure TryRaise(EI: ErrorInfo)
    begin
        Error(EI);
    end;

    // A collected Client error, then EI (not collectible).
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectClientThenRaise(ClientEI: ErrorInfo; EI: ErrorInfo)
    begin
        Error(ClientEI);
        Error(EI);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectOne(EI: ErrorInfo; var Collected: ErrorInfo; var Count: Integer)
    var
        Errors: List of [ErrorInfo];
    begin
        Error(EI);
        Errors := GetCollectedErrors(true);
        Count := Errors.Count();
        if Count > 0 then
            Errors.Get(1, Collected);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectAndLeave(EI: ErrorInfo)
    begin
        Error(EI);
    end;

    // A Client error and then EI, both collectible, in one collecting procedure.
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectTwo(ClientEI: ErrorInfo; EI: ErrorInfo; var Count: Integer; var Second: Text)
    var
        Errors: List of [ErrorInfo];
    begin
        Error(ClientEI);
        Error(EI);
        Errors := GetCollectedErrors(true);
        Count := Errors.Count();
        if Count > 1 then
            Second := Errors.Get(2).Message;
    end;

    // Outer collects and calls Inner, which collects too: Inner raises EI and reads the list without clearing it.
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Outer(EI: ErrorInfo)
    begin
        Inner(EI);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Inner(EI: ErrorInfo)
    var
        Errors: List of [ErrorInfo];
    begin
        Error(EI);
        Errors := GetCollectedErrors(false);
        InnerCount := Errors.Count();
        if InnerCount > 0 then
            InnerLastMessage := Errors.Get(InnerCount).Message;
    end;

    // TestField("Text Field", EI), or TestField("Text Field", 'x', EI) when WithValue, on a row whose Text Field is empty, in a
    // collecting procedure that reads the list without clearing it, so the procedure ends holding what TestField collected.
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure TestFieldCollect(EI: ErrorInfo; WithValue: Boolean; var Count: Integer; var First: Text)
    var
        Row: Record "ALT Universal";
        Errors: List of [ErrorInfo];
    begin
        Row.Init();
        Row."Entry No." := 1;
        if WithValue then
            Row.TestField("Text Field", 'x', EI)
        else
            Row.TestField("Text Field", EI);
        Errors := GetCollectedErrors(false);
        Count := Errors.Count();
        if Count > 0 then
            First := Errors.Get(1).Message;
    end;

    // The texts of an Internal ErrorInfo of Kind on every path: raised not collectible (asserterror, TryFunction, Codeunit.Run, while
    // the collecting scope holds a Client error), collected (one scope, its end, after a Client error, nested scopes), collected and
    // then collected again and raised again not collectible, and collected by TestField (with and without a value, and an ErrorInfo
    // that GetCollectedErrors returned).
    local procedure ObservePaths(var Observer: Codeunit "Probe Observer"; Kind: Integer)
    var
        Raiser: Codeunit "LT EIT Raiser";
        Collected: ErrorInfo;
        Recollected: ErrorInfo;
        Count: Integer;
        Msg: Text;
    begin
        asserterror Error(Build(Kind, false));
        Observer.Observe('raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode());
        Observer.Observe('raise true', Shape(GetLastErrorText(true)));
        Observer.Observe('raise false', Shape(GetLastErrorText(false)));
        ClearLastError();
        Observer.Observe('try', Format(TryRaise(Build(Kind, false))) + ' | ' + Shape(GetLastErrorText()));
        ClearLastError();
        Raiser.SetInfo(Build(Kind, false));
        Observer.Observe('run', Format(Raiser.Run()) + ' | ' + Shape(GetLastErrorText()));
        asserterror CollectClientThenRaise(CollectibleClient('client first'), Build(Kind, false));
        Observer.Observe('held', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode());

        CollectOne(Build(Kind, true), Collected, Count);
        Observer.Observe('collected', Format(Count) + ' | ' + Shape(Collected.Message));
        asserterror CollectAndLeave(Build(Kind, true));
        Observer.Observe('leave', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode());
        Observer.Observe('leave true', Shape(GetLastErrorText(true)));
        Observer.Observe('leave false', Shape(GetLastErrorText(false)));
        CollectTwo(CollectibleClient('client first'), Build(Kind, true), Count, Msg);
        Observer.Observe('second', Format(Count) + ' | ' + Shape(Msg));
        InnerCount := -1;
        InnerLastMessage := '';
        asserterror Outer(Build(Kind, true));
        Observer.Observe('nested inner', Format(InnerCount) + ' | ' + Shape(InnerLastMessage));
        Observer.Observe('nested end', Shape(GetLastErrorText()));
        Observer.Observe('nested end id = inner id', Format(IdOf(GetLastErrorText()) = IdOf(InnerLastMessage)));
        Observer.Observe('nested end true', Shape(GetLastErrorText(true)));
        Observer.Observe('nested end false', Shape(GetLastErrorText(false)));

        CollectOne(Collected, Recollected, Count);
        Observer.Observe('collected again', Format(Count) + ' | ' + Format(Recollected.Message = Collected.Message));
        asserterror TestFieldCollect(Recollected, false, Count, Msg);
        Observer.Observe('testfield returned', Format(Count) + ' | ' + Format(Msg = Collected.Message));
        Observer.Observe('testfield returned end', Format(IdOf(GetLastErrorText()) = IdOf(Collected.Message)) + ' | ' + Shape(GetLastErrorText(true)));
        asserterror CollectAndLeave(Recollected);
        Observer.Observe('collected again leave', Shape(GetLastErrorText()) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Collected.Message)) + ' | ' + Shape(GetLastErrorText(true)));
        Collected.Collectible(false);
        asserterror Error(Collected);
        Observer.Observe('raised again', Shape(GetLastErrorText()));
        Observer.Observe('raised again id = collected id', Format(IdOf(GetLastErrorText()) = IdOf(Recollected.Message)));

        asserterror TestFieldCollect(Build(Kind, true), false, Count, Msg);
        Observer.Observe('testfield', Format(Count) + ' | ' + Shape(Msg));
        Observer.Observe('testfield end', Shape(GetLastErrorText()) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Msg)));
        Observer.Observe('testfield end true', Shape(GetLastErrorText(true)));
        Observer.Observe('testfield end false', Shape(GetLastErrorText(false)));
        asserterror TestFieldCollect(Build(Kind, true), true, Count, Msg);
        Observer.Observe('testfield value', Format(Count) + ' | ' + Shape(Msg));
        Observer.Observe('testfield value end', Shape(GetLastErrorText()) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Msg)));
        Observer.Observe('testfield value end true', Shape(GetLastErrorText(true)));
    end;

    // The text of an Internal ErrorInfo of Kind raised not collectible under asserterror.
    local procedure ObserveRaise(var Observer: Codeunit "Probe Observer"; Kind: Integer)
    begin
        asserterror Error(Build(Kind, false));
        Observer.Observe('raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode());
        Observer.Observe('raise true', Shape(GetLastErrorText(true)));
        Observer.Observe('raise false', Shape(GetLastErrorText(false)));
    end;

    [Test]
    procedure Title_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 101);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure ControlName_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 102);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure TableId_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 103);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure FieldNo_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 104);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure PageNo_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 105);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure RecordId_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 106);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure SystemId_Set_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 107);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure CustomDimensions_OneEntry_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 108);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure CustomDimensions_Read_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 109);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure AddAction_One_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 110);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure AddNavigationAction_One_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 111);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure SystemMetadata_WithDetailedMessage_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 112);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure SystemMetadata_NoMessage_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 113);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    [Test]
    procedure SystemMetadata_AndVerbose_RaisedText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRaise(Observer, 114);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    // The *_EveryPath tests: one Kind of Build each, on every path of ObservePaths.
    [Test]
    procedure DataClassification_ToBeClassified_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 1);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_EndUserIdentifiable_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 2);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_AccountData_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 3);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_EndUserPseudonymous_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 4);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_OrganizationIdentifiable_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 5);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_SystemMetadata_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 6);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_SystemMetadataAssigned_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 7);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_Critical_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 8);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_Warning_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 9);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_Normal_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 10);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_Verbose_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 11);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_VerboseAssigned_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 12);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure NoProperty_Fresh_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 0);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_SystemMetadataAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 13);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_VerboseAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 14);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure NoProperty_NoMessage_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 115);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure NoProperty_DetailedMessage_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 116);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_ToBeClassifiedAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 15);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_EndUserIdentifiableAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 16);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_AccountDataAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 17);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_EndUserPseudonymousAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 18);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_OrganizationIdentifiableAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 19);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_CriticalAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 20);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_WarningAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 21);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_NormalAfterErrorType_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 22);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    // A DetailedMessage without a Message and with no other property.
    [Test]
    procedure NoProperty_DetailedMessageWithoutMessage_EveryPath()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObservePaths(Observer, 117);
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('raise true', '[no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raise false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('try', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('run', 'No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('held', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('collected', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog');
        Observer.Expect('leave true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('leave false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('second', '2 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested inner', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested end id = inner id', 'Yes');
        Observer.Expect('nested end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected again', '1 | Yes');
        Observer.Expect('testfield returned', '1 | Yes');
        Observer.Expect('testfield returned end', 'Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again leave', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('raised again', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('raised again id = collected id', 'No');
        Observer.Expect('testfield', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end false', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value', '1 | An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield value end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield value end true', '[no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    local procedure Add(var Seen: Dictionary of [Text, Integer]; Name: Text; Value: Text)
    begin
        if not Seen.ContainsKey(Name + ': ' + Value) then
            Seen.Add(Name + ': ' + Value, 0);
        Seen.Set(Name + ': ' + Value, Seen.Get(Name + ': ' + Value) + 1);
        if not SeenIn.ContainsKey(Name + ': ' + Value) then
            SeenIn.Add(Name + ': ' + Value, '');
        SeenIn.Set(Name + ': ' + Value, SeenIn.Get(Name + ': ' + Value) + ' ' + CurrentCase);
    end;

    // Every path and value seen, with the number of times. A path with more than one value also shows where a value with up to 20
    // times came from: the property set (the Bits of "LT EIP Paths".BuildSet), the held errors or the change.
    local procedure ObserveSeen(var Observer: Codeunit "Probe Observer"; Seen: Dictionary of [Text, Integer])
    var
        Values: Dictionary of [Text, Integer];
        Path: Text;
        Value: Text;
        Where: Text;
    begin
        foreach Value in Seen.Keys() do begin
            Path := Value.Split(': ').Get(1);
            if not Values.ContainsKey(Path) then
                Values.Add(Path, 0);
            Values.Set(Path, Values.Get(Path) + 1);
        end;
        foreach Value in Seen.Keys() do begin
            Path := Value.Split(': ').Get(1);
            Where := '';
            if (Values.Get(Path) > 1) and (Seen.Get(Value) <= 20) then
                Where := ' (in:' + SeenIn.Get(Value) + ')';
            Observer.Observe(Value.Split(': ').Get(1), Format(Seen.Get(Value)) + ' x ' + CopyStr(Value, StrPos(Value, ': ') + 2) + Where);
        end;
    end;

    // Every property alone, every pair and all of them (107 sets), raised not collectible.
    [Test]
    procedure PropertySets_Raised_BareId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
        Raiser: Codeunit "LT EIT Raiser";
        Seen: Dictionary of [Text, Integer];
        Bits: Integer;
    begin
        foreach Bits in Paths.PropertySets() do begin
            CurrentCase := Format(Bits, 0, 9);
            asserterror Paths.Raise('raise', Bits);
            Add(Seen, 'raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.Raise('held', Bits);
            Add(Seen, 'held', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.Raise('raised again', Bits);
            Add(Seen, 'raised again', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            ClearLastError();
            Add(Seen, 'try', Format(TryRaise(Paths.BuildSet(Bits, false))) + ' | ' + Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            ClearLastError();
            Clear(Raiser);
            Raiser.SetInfo(Paths.BuildSet(Bits, false));
            Add(Seen, 'run', Format(Raiser.Run()) + ' | ' + Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
        end;
        ObserveSeen(Observer, Seen);
        Observer.Expect('raise', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('held', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('raised again', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('try', '107 x No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('run', '107 x No | An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Verify();
    end;

    // The same sets collected: the collected Message, and whether it has the id the ErrorInfo already had.
    [Test]
    procedure PropertySets_Collected_BareId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
        Seen: Dictionary of [Text, Integer];
        Bits: Integer;
        Before: Text;
        Message: Text;
    begin
        foreach Bits in Paths.PropertySets() do begin
            CurrentCase := Format(Bits, 0, 9);
            Message := Paths.CollectedMessage('collected', Bits, Before);
            Add(Seen, 'collected', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedMessage('second', Bits, Before);
            Add(Seen, 'second', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedMessage('nested', Bits, Before);
            Add(Seen, 'nested', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedMessage('collected again', Bits, Before);
            Add(Seen, 'collected again', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedMessage('testfield', Bits, Before);
            Add(Seen, 'testfield', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedMessage('testfield value', Bits, Before);
            Add(Seen, 'testfield value', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedMessage('testfield returned', Bits, Before);
            Add(Seen, 'testfield returned', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
        end;
        ObserveSeen(Observer, Seen);
        Observer.Expect('collected', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('second', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('nested', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('collected again', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('testfield value', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('testfield returned', '107 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Verify();
    end;

    // The same sets, held by a collecting procedure that ends.
    [Test]
    procedure PropertySets_EndOfScope_BareId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
        Seen: Dictionary of [Text, Integer];
        Bits: Integer;
    begin
        foreach Bits in Paths.PropertySets() do begin
            CurrentCase := Format(Bits, 0, 9);
            asserterror Paths.Raise('end', Bits);
            Add(Seen, 'end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.Raise('nested end', Bits);
            Add(Seen, 'nested end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.Raise('testfield end', Bits);
            Add(Seen, 'testfield end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.Raise('testfield value end', Bits);
            Add(Seen, 'testfield value end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.Raise('collected again end', Bits);
            Add(Seen, 'collected again end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
        end;
        ObserveSeen(Observer, Seen);
        Observer.Expect('end', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('nested end', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield end', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('testfield value end', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('collected again end', '107 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Verify();
    end;

    // No property, while the open scope holds nothing, one or two Client errors, an Internal one, or both in either order, and in nested scopes.
    [Test]
    procedure HeldErrors_NoProperty_BareId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
        Seen: Dictionary of [Text, Integer];
        Held: Text;
        Message: Text;
    begin
        foreach Held in Paths.HeldStates() do begin
            CurrentCase := '''' + Held + '''';
            asserterror Paths.RaiseHeld('raise', Held);
            Add(Seen, 'raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            asserterror Paths.RaiseHeld('nested raise', Held);
            Add(Seen, 'nested raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
            Message := Paths.CollectedHeld('collect', Held);
            Add(Seen, 'collect', Shape(Message));
            Message := Paths.CollectedHeld('nested', Held);
            Add(Seen, 'nested', Shape(Message));
            Message := Paths.CollectedHeld('nested twice', Held);
            Add(Seen, 'nested twice', Shape(Message));
            Message := Paths.CollectedHeld('testfield', Held);
            Add(Seen, 'testfield', Shape(Message));
            Message := Paths.CollectedHeld('nested testfield', Held);
            Add(Seen, 'nested testfield', Shape(Message));
        end;
        ObserveSeen(Observer, Seen);
        Observer.Expect('raise', '6 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('nested raise', '6 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Expect('collect', '6 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested', '6 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested twice', '6 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('testfield', '6 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('nested testfield', '6 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Verify();
    end;

    // Collectible, but raised where no scope is open.
    [Test]
    procedure NoScope_Collectible_BareId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
    begin
        asserterror Error(Paths.BuildSet(0, true));
        Observer.Observe('raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)));
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId.');
        Observer.Verify();
    end;

    // Collected (or collected by TestField) and then changed, its Message included: collected again it gets the same Message and id again.
    [Test]
    procedure CollectedThenChanged_KeepsId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
        Seen: Dictionary of [Text, Integer];
        Change: Text;
        Before: Text;
        Message: Text;
    begin
        foreach Change in Paths.Changes() do begin
            CurrentCase := '''' + Change + '''';
            Message := Paths.CollectedChanged('collect', Change, Before);
            Add(Seen, 'collect', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            Message := Paths.CollectedChanged('testfield', Change, Before);
            Add(Seen, 'testfield', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
            asserterror Paths.RaiseChanged('end', Change);
            Add(Seen, 'end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
            asserterror Paths.RaiseChanged('testfield end', Change);
            Add(Seen, 'testfield end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
            asserterror Paths.RaiseChanged('raise', Change);
            Add(Seen, 'raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
        end;
        ObserveSeen(Observer, Seen);
        Observer.Expect('collect', '9 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('testfield', '9 x An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Yes');
        Observer.Expect('end', '9 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification | Yes');
        Observer.Expect('testfield end', '9 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification | Yes');
        Observer.Expect('raise', '9 x An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | No');
        Observer.Verify();
    end;

    // Collected as a Client error and then set to Internal: raised or collected again it gets the generic text with a new id.
    [Test]
    procedure CollectedAsClient_ThenInternal_NewId()
    var
        Observer: Codeunit "Probe Observer";
        Paths: Codeunit "LT EIP Paths";
        Before: Text;
        Message: Text;
    begin
        Message := Paths.CollectedChanged('collect', 'client first', Before);
        Observer.Observe('collect', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
        Message := Paths.CollectedChanged('testfield', 'client first', Before);
        Observer.Observe('testfield', Shape(Message) + ' | ' + Format(IdOf(Message) = IdOf(Before)));
        asserterror Paths.RaiseChanged('end', 'client first');
        Observer.Observe('end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
        asserterror Paths.RaiseChanged('testfield end', 'client first');
        Observer.Observe('testfield end', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
        asserterror Paths.RaiseChanged('raise', 'client first');
        Observer.Observe('raise', Shape(GetLastErrorText()) + ' | ' + GetLastErrorCode() + ' | ' + Shape(GetLastErrorText(true)) + ' | ' + Format(IdOf(GetLastErrorText()) = IdOf(Paths.LastBefore())));
        Observer.Expect('collect', 'An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('testfield', 'An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | No');
        Observer.Expect('end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification | No');
        Observer.Expect('testfield end', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] Message not shown because the NavBaseException constructor was used without privacy classification | No');
        Observer.Expect('raise', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh | Dialog | [no id] This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | No');
        Observer.Verify();
    end;

    var
        SeenIn: Dictionary of [Text, Text];
        CurrentCase: Text;
        InnerCount: Integer;
        InnerLastMessage: Text;
        CidLbl: Label 'Correlation ID: ', Locked = true;
}

// The paths of an Internal ErrorInfo for the matrix tests above and those of codeunit 95312. It raises to its caller, so each test
// codeunit reads the last error itself. Bits is a set of properties, bit N for property N of BuildSet.
codeunit 77481 "LT EIP Paths"
{
    procedure BuildSet(Bits: Integer; Collectible: Boolean): ErrorInfo
    var
        EI: ErrorInfo;
        Row: Record "ALT Universal";
        Dimensions: Dictionary of [Text, Text];
    begin
        Dimensions.Add('Key', 'Value');
        Row."Entry No." := 1;
        EI.Message('internal');
        if Has(Bits, 0) then
            EI.Title('A title');
        if Has(Bits, 1) then
            EI.ControlName('Text Field');
        if Has(Bits, 2) then
            EI.TableId(Database::"ALT Universal");
        if Has(Bits, 3) then
            EI.FieldNo(6);
        if Has(Bits, 4) then
            EI.PageNo(22);
        if Has(Bits, 5) then
            EI.RecordId(Row.RecordId);
        if Has(Bits, 6) then
            EI.SystemId(CreateGuid());
        if Has(Bits, 7) then
            EI.CustomDimensions(Dimensions);
        if Has(Bits, 8) then
            EI.AddAction('Fix it', Codeunit::"ALT ErrorInfo Action Sink", 'HandleErrorAction');
        if Has(Bits, 9) then
            EI.AddNavigationAction('Open it');
        if Has(Bits, 10) then
            EI.DataClassification(DataClassification::SystemMetadata);
        if Has(Bits, 11) then
            EI.Verbosity(Verbosity::Verbose);
        if Has(Bits, 12) then
            EI.DetailedMessage('detail');
        if Has(Bits, 13) then
            EI.Message('');
        EI.ErrorType(ErrorType::Internal);
        EI.Collectible(Collectible);
        exit(EI);
    end;

    local procedure Has(Bits: Integer; Property: Integer): Boolean
    begin
        exit((Bits div Power(2, Property)) mod 2 = 1);
    end;

    // Each of the 14 properties alone, each pair, all but the empty Message, and all.
    procedure PropertySets() Sets: List of [Integer]
    var
        A: Integer;
        B: Integer;
    begin
        for A := 0 to 13 do begin
            Sets.Add(Power(2, A));
            for B := A + 1 to 13 do
                Sets.Add(Power(2, A) + Power(2, B));
        end;
        Sets.Add(8191);
        Sets.Add(16383);
    end;

    // What the scope holds: C a Client error, I an Internal one.
    procedure HeldStates() States: List of [Text]
    begin
        States.AddRange('', 'C', 'CC', 'I', 'CI', 'IC');
    end;

    // What a test changes on a collected one; see Changed.
    procedure Changes() Result: List of [Text]
    begin
        Result.AddRange('message', 'no message', 'same message', 'title', 'detail', 'verbosity', 'classification', 'type', 'testfield');
    end;

    procedure Raise(Path: Text; Bits: Integer)
    var
        Inner: Text;
    begin
        case Path of
            'raise':
                Error(BuildSet(Bits, false));
            'held':
                InScope('C', 'raise', BuildSet(Bits, false), Inner);
            'raised again':
                RaiseNotCollectible(Collect(BuildSet(Bits, true)));
            'end':
                Leave(BuildSet(Bits, true));
            'nested end':
                LeaveNested(BuildSet(Bits, true));
            'testfield end':
                LeaveTestField(BuildSet(Bits, true), false);
            'testfield value end':
                LeaveTestField(BuildSet(Bits, true), true);
            'collected again end':
                Leave(Collect(BuildSet(Bits, true)));
        end;
    end;

    // The Message collected on Path. Before is the Message of the ErrorInfo that was collected.
    procedure CollectedMessage(Path: Text; Bits: Integer; var Before: Text) Result: Text
    var
        EI: ErrorInfo;
    begin
        EI := BuildSet(Bits, true);
        if Path in ['collected again', 'testfield returned'] then
            EI := Collect(EI);
        Before := EI.Message;
        case Path of
            'collected', 'collected again':
                InScope('', 'collect', EI, Result);
            'second':
                InScope('C', 'collect', EI, Result);
            'nested':
                InScope('', 'nested', EI, Result);
            'testfield', 'testfield returned':
                InScope('', 'testfield', EI, Result);
            'testfield value':
                InScope('', 'testfield value', EI, Result);
        end;
    end;

    procedure RaiseHeld(Way: Text; Held: Text)
    var
        Inner: Text;
    begin
        InScope(Held, Way, BuildSet(0, false), Inner);
    end;

    procedure CollectedHeld(Way: Text; Held: Text) Result: Text
    begin
        InScope(Held, Way, BuildSet(0, true), Result);
    end;

    procedure CollectedChanged(Way: Text; Change: Text; var Before: Text) Result: Text
    var
        EI: ErrorInfo;
    begin
        EI := Changed(Change);
        Before := BeforeText;
        InScope('', Way, EI, Result);
    end;

    procedure RaiseChanged(Way: Text; Change: Text)
    var
        EI: ErrorInfo;
    begin
        EI := Changed(Change);
        case Way of
            'end':
                Leave(EI);
            'testfield end':
                LeaveTestField(EI, false);
            'raise':
                RaiseNotCollectible(EI);
        end;
    end;

    // The collected Message before the last Change.
    procedure LastBefore(): Text
    begin
        exit(BeforeText);
    end;

    // One collected and then changed; 'client first' was a Client error when it was collected, 'testfield' is one that TestField collected, which sets its TableId, FieldNo and RecordId.
    local procedure Changed(Change: Text) EI: ErrorInfo
    begin
        case Change of
            'testfield':
                EI := CollectByTestField(BuildSet(0, true));
            'client first':
                begin
                    EI := BuildSet(0, true);
                    EI.ErrorType(ErrorType::Client);
                    EI.Message('client');
                    EI := Collect(EI);
                    EI.ErrorType(ErrorType::Internal);
                end;
            else
                EI := Collect(BuildSet(0, true));
        end;
        BeforeText := EI.Message;
        case Change of
            'message':
                EI.Message('another message');
            'no message':
                EI.Message('');
            'same message':
                EI.Message(EI.Message);
            'title':
                EI.Title('A title');
            'detail':
                EI.DetailedMessage('detail');
            'verbosity':
                EI.Verbosity(Verbosity::Verbose);
            'classification':
                EI.DataClassification(DataClassification::SystemMetadata);
            'type':
                begin
                    EI.ErrorType(ErrorType::Client);
                    EI.ErrorType(ErrorType::Internal);
                end;
        end;
    end;

    local procedure RaiseNotCollectible(EI: ErrorInfo)
    begin
        EI.Collectible(false);
        Error(EI);
    end;

    local procedure TestEmptyField(EI: ErrorInfo; WithValue: Boolean)
    var
        Row: Record "ALT Universal";
    begin
        Row."Entry No." := 1;
        if WithValue then
            Row.TestField("Text Field", 'x', EI)
        else
            Row.TestField("Text Field", EI);
    end;

    // Fills the scope with Held, then raises or collects EI the given way; Result is the Message collected last. Nothing stays held.
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure InScope(Held: Text; Way: Text; EI: ErrorInfo; var Result: Text)
    var
        Client: ErrorInfo;
        Errors: List of [ErrorInfo];
        I: Integer;
    begin
        Client.Message('client');
        Client.Collectible(true);
        for I := 1 to StrLen(Held) do
            if Held[I] = 'C' then
                Error(Client)
            else
                Error(BuildSet(0, true));
        case Way of
            'raise', 'collect':
                Error(EI);
            'testfield':
                TestEmptyField(EI, false);
            'testfield value':
                TestEmptyField(EI, true);
            'nested raise', 'nested':
                InScope('', 'collect', EI, Result);
            'nested twice':
                InScope('', 'nested', EI, Result);
            'nested testfield':
                InScope('', 'testfield', EI, Result);
        end;
        Errors := GetCollectedErrors(true);
        if Errors.Count() > StrLen(Held) then
            Result := Errors.Get(Errors.Count()).Message;
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Collect(EI: ErrorInfo): ErrorInfo
    begin
        Error(EI);
        exit(GetCollectedErrors(true).Get(1));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectByTestField(EI: ErrorInfo): ErrorInfo
    begin
        TestEmptyField(EI, false);
        exit(GetCollectedErrors(true).Get(1));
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

    var
        BeforeText: Text;
}
