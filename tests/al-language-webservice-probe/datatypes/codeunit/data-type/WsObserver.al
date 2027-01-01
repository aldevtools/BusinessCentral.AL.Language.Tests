// The observe-and-assert helper of this app: the parts of Probe Observer (codeunit 69160 of the main corpus app) that the tests here
// use, with the same message format, so the corpus writer tools turn Finish() into Expect/Verify as for the main app. A copy and
// not a dependency: the app then runs on its own, without publishing the main corpus app (see app.json).
//   pair separator: U+241E, name/value separator: U+241F
//   a value is the text as given with CR, LF and TAB written as \r, \n and \t, and the digits of a session or server instance id
//   in an error text (Server Instance ID='..', Session ID='..') written as n
//   ObserveError(Name) records GetLastErrorText() as Name|text and GetLastErrorCode() as Name|code, then clears the last error.
// Finish() raises Error('OBSERVE:' + the pairs). Not a test codeunit.
codeunit 97890 "LT WS Observer"
{
    var
        Pairs: Text;
        Expected: Text;

    procedure Observe(ObservedName: Text; ObservedValue: Text)
    var
        Rs: Text[1];
        Us: Text[1];
        Cr: Text[1];
        Lf: Text[1];
        Tab: Text[1];
    begin
        Rs[1] := 9246;
        Us[1] := 9247;
        Cr[1] := 13;
        Lf[1] := 10;
        Tab[1] := 9;
        ObservedValue := ScrubIds(ObservedValue, 'Server Instance ID=''');
        ObservedValue := ScrubIds(ObservedValue, 'Session ID=''');
        Pairs += ObservedName + Us + ObservedValue.Replace(Rs, '?').Replace(Us, '?').Replace(Cr, '\r').Replace(Lf, '\n').Replace(Tab, '\t') + Rs;
    end;

    // Every Tag + digits + ' becomes Tag + n + '.
    local procedure ScrubIds(Value: Text; Tag: Text): Text
    var
        Result: Text;
        Rest: Text;
        At: Integer;
    begin
        Rest := Value;
        At := Rest.IndexOf(Tag);
        while At > 0 do begin
            Result += Rest.Substring(1, At + StrLen(Tag) - 1);
            Rest := Rest.Substring(At + StrLen(Tag));
            while (StrLen(Rest) > 0) and (Rest[1] in ['0' .. '9']) do
                Rest := CopyStr(Rest, 2);
            Result += 'n';
            At := Rest.IndexOf(Tag);
        end;
        exit(Result + Rest);
    end;

    procedure ObserveError(ObservedName: Text)
    begin
        Observe(ObservedName + '|text', GetLastErrorText());
        Observe(ObservedName + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    procedure Expect(ExpectedName: Text; ExpectedValue: Text)
    var
        Rs: Text[1];
        Us: Text[1];
    begin
        Rs[1] := 9246;
        Us[1] := 9247;
        Expected += ExpectedName + Us + ExpectedValue + Rs;
    end;

    procedure Verify()
    var
        Rs: Text[1];
        Us: Text[1];
        Got: Text;
        Want: Text;
        GotList: List of [Text];
        WantList: List of [Text];
        Index: Integer;
    begin
        Rs[1] := 9246;
        Us[1] := 9247;
        Got := Pairs;
        Want := Expected;
        Pairs := '';
        Expected := '';
        if Got = Want then
            exit;
        GotList := Got.Split(Rs);
        WantList := Want.Split(Rs);
        for Index := 1 to WantList.Count() do begin
            if Index > GotList.Count() then
                Error('observation %1 missing: expected [%2]', Index, WantList.Get(Index).Replace(Us, ' = '));
            if GotList.Get(Index) <> WantList.Get(Index) then
                Error('observation %1: expected [%2] but was [%3]', Index, WantList.Get(Index).Replace(Us, ' = '), GotList.Get(Index).Replace(Us, ' = '));
        end;
        Error('%1 more observation(s) than expected, the first [%2]', GotList.Count() - WantList.Count(), GotList.Get(WantList.Count() + 1).Replace(Us, ' = '));
    end;

    procedure Finish()
    var
        Rest: Text;
    begin
        Rest := Pairs;
        Pairs := '';
        Error('OBSERVE:%1', Rest);
    end;
}
