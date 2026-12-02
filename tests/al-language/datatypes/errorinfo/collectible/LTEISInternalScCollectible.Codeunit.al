// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-error-collection
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 77430 (tests) and table 77431 (a row whose Name stays empty)
// Probe: follow-up of ErrorInfoInternalText.al (al-runner issue 9409), written against local BC on Linux legs that mirror the corpus
// CI. Every literal asserted below is what those legs produced.
// Facts: the text of an Internal ErrorInfo error (Message 'x' or another text) in error collection shapes. In every shape below the id
// has 36 characters, lower case hex with dashes and NO braces (it equals LowerCase(Format(Guid, 0, 4))). A raised text has one
// backslash before 'Correlation ID: ' (length 140), a collected Message has CR LF there (length 141). Code Dialog.
//   - Nested collecting procedures: the inner one sees 1 collected error with the bare id; the outer one goes on after the inner one
//     returns and sees the same single error; the end of the outer one raises the backslash text with the same id.
//   - A collected Client error first, then the Internal one: 2 collected errors, the second has the bare id.
//   - An ErrorInfo that GetCollectedErrors returned (still collectible, type Internal), made non-collectible and raised again: the
//     backslash text with a NEW id; the variable keeps its collected Message.
//   - The same ErrorInfo collected again in a second collecting procedure: its Message stays the same (same id, the label once).
//   - A non-collectible Internal error while the scope holds a collected Client error: the backslash text.
//   - Title, Verbosity, DataClassification, ControlName, TableId, FieldNo, PageNo set to the value a fresh ErrorInfo has (each one
//     alone, and all of them): the same text as without them.
//   - A collected Client error, the list emptied by ClearCollectedErrors or by GetCollectedErrors(true), then the Internal one:
//     1 collected error with the bare id; a procedure that ends there raises the backslash text.
//   - TestField(Name, ErrorInfo) with a collectible Internal ErrorInfo, in a collecting procedure: 1 collected error with the bare id;
//     the end of the procedure raises the backslash text with the same id. With an ErrorInfo that GetCollectedErrors returned in an
//     earlier collecting procedure, TestField collects that Message unchanged (same id) and the end raises it with the backslash.
//   Not measured here: the failure text read in a TestRunner's OnAfterTestRun (a test cannot run a TestRunner codeunit: "You cannot
//   nest the execution of test codeunits", events/platform-triggers/PTestRunnerTriggers.al).
// BC versions: 27.5, 28.5, 29.0

codeunit 56264 "LT EIS Internal Sc Collectible"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CidLbl: Label 'Correlation ID: ', Locked = true;
        InnerCount: Integer;
        InnerLastMessage: Text;
        OuterReached: Boolean;
        OuterCount: Integer;
        OuterLastMessage: Text;

    // The Probe Observer replaces everything after "Correlation ID: " up to the next backslash by x. Shape keeps the text
    // around every id, writes each label as "Correlation ID=" and replaces each hex digit of the id by h (0-9, a-f) or
    // H (A-F). Braces and dashes stay as they are.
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

    // The id after the first label, without braces, in lower case: two ids compare equal whatever their form.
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

    // Shape and length of one text, and whether its first id equals the lower case Format 4 of the Guid it parses as.
    local procedure ObserveId(var Observer: Codeunit "Probe Observer"; Name: Text; T: Text)
    var
        G: Guid;
        Id: Text;
        P: Integer;
    begin
        Observer.Observe(Name + ' shape', Shape(T));
        Observer.Observe(Name + ' len', Format(StrLen(T)));
        P := StrPos(T, CidLbl);
        if P > 0 then
            Id := IdPart(CopyStr(T, P + StrLen(CidLbl)));
        Observer.Observe(Name + ' id = lower format 4', Format(Evaluate(G, Id) and (LowerCase(Format(G, 0, 4)) = Id)));
    end;

    local procedure Internal(Msg: Text): ErrorInfo
    var
        EI: ErrorInfo;
    begin
        EI.Message(Msg);
        EI.ErrorType(ErrorType::Internal);
        exit(EI);
    end;

    local procedure CollectibleInternal(Msg: Text): ErrorInfo
    var
        EI: ErrorInfo;
    begin
        EI := Internal(Msg);
        EI.Collectible(true);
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

    // Cell 6: a collected Client error, then a non-collectible Internal one.
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectThenRaise(ClientEI: ErrorInfo; EI: ErrorInfo)
    begin
        Error(ClientEI);
        Error(EI);
    end;

    // Cell 4: an ErrorInfo that GetCollectedErrors returned, made non-collectible and raised again.
    [Test]
    procedure Collected_RaisedAgain_NotCollectible_Text()
    var
        Observer: Codeunit "Probe Observer";
        Collected: ErrorInfo;
        Count: Integer;
        CollectedMessage: Text;
    begin
        CollectOne(CollectibleInternal('collect then raise'), Collected, Count);
        CollectedMessage := Collected.Message;
        Collected.Collectible(false);
        asserterror Error(Collected);
        Observer.Observe('count', Format(Count));
        ObserveId(Observer, 'collected message', CollectedMessage);
        ObserveId(Observer, 'text', GetLastErrorText());
        Observer.Observe('text id = collected id', Format(IdOf(GetLastErrorText()) = IdOf(CollectedMessage)));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('message after raise = collected message', Format(Collected.Message = CollectedMessage));
        Observer.Expect('count', '1');
        Observer.Expect('collected message shape', 'An error has occurred. If the error persists, please contact your system administrator.\r\nCorrelation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('collected message len', '141');
        Observer.Expect('collected message id = lower format 4', 'Yes');
        Observer.Expect('text shape', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('text len', '140');
        Observer.Expect('text id = lower format 4', 'Yes');
        Observer.Expect('text id = collected id', 'No');
        Observer.Expect('code', 'Dialog');
        Observer.Expect('message after raise = collected message', 'Yes');
        Observer.Verify();
    end;

    // Cell 6: a non-collectible Internal error while the collecting scope holds a collected Client error.
    [Test]
    procedure NotCollectible_AfterCollected_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror CollectThenRaise(CollectibleClient('client held'), Internal('internal not collectible'));
        ObserveId(Observer, 'text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('text shape', 'An error has occurred. If the error persists, please contact your system administrator.\Correlation ID=hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh');
        Observer.Expect('text len', '140');
        Observer.Expect('text id = lower format 4', 'Yes');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
    end;
}
