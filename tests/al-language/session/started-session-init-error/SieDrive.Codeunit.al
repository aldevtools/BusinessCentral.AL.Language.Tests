// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionInitErrorTests.al. Used by no other test.
codeunit 96156 "LT SIE Drive"
{
    var
        State: Codeunit "LT SIE State";

    // One cell: arm the subscribers, start one session in the form Call, and describe what happened.
    procedure Cell(Ev: Code[10]; How: Code[10]; Call: Code[10]; Old: Integer; Quiet: Boolean; Who: Integer; Two: Boolean): Text
    var
        Setup: Record "LT SIE Setup";
        Id: Integer;
        Ok: Boolean;
        CallText: Text;
        LastError: Text;
        Sid: Integer;
    begin
        Arm(Setup);
        Setup.Ev := Ev;
        Setup.How := How;
        Setup.Who := Who;
        Setup.Two := Two;
        Setup.Quiet := Quiet;
        Setup.Insert();
        Commit();
        Id := Old;
        asserterror Error('earlier error');
        case Call of
            'FN':
                begin
                    Ok := StartSession(Id, Codeunit::"LT SIE Ran");
                    CallText := 'answered ' + Format(Ok);
                end;
            'STMT':
                begin
                    StartSession(Id, Codeunit::"LT SIE Ran");
                    CallText := 'returned';
                end;
            'ASERR':
                begin
                    asserterror StartSession(Id, Codeunit::"LT SIE Ran");
                    CallText := 'raised';
                end;
            'TRYFN':
                begin
                    if TryAnswer(Id, Ok) then
                        CallText := 'try Yes, answered ' + Format(Ok)
                    else
                        CallText := 'try No';
                end;
            'TRYSTMT':
                CallText := 'try ' + Format(TryStatement(Id));
        end;
        LastError := Err();
        WaitFor(Id, Ok);
        Sid := State.Current('SID');
        if Sid = 0 then
            Sid := State.Current('RSID');
        Setup.DeleteAll();
        Commit();
        exit('call=' + CallText + ' ~ err=' + LastError + ' ~ var=' + IdText(Id, Old, Sid) + ' ~ steps=' + Trail() + ' ~ rows=' + Rows());
    end;

    local procedure Arm(var Setup: Record "LT SIE Setup")
    var
        R: Record "LT SIE Row";
    begin
        Setup.DeleteAll();
        R.DeleteAll();
        Fresh('ORD');
        Fresh('SID');
        Fresh('RSID');
        Fresh('INIT1');
        Fresh('INIT2');
        Fresh('OPEN1');
        Fresh('OPEN2');
        Fresh('LOGIN1');
        Fresh('LOGIN2');
        Fresh('DONE1');
        Fresh('DONE2');
        Fresh('RUN');
        Fresh('AFTER');
        Fresh('NOTCAUGHT');
        Setup.Init();
        Setup.TestSession := SessionId();
        Setup.TestCompany := CopyStr(CompanyName(), 1, MaxStrLen(Setup.TestCompany));
        Setup.Deadline := CurrentDateTime() + 60000;
    end;

    // a sequence whose current value is 0
    local procedure Fresh(Name: Text)
    begin
        if NumberSequence.Exists('LTSIE_' + Name) then
            NumberSequence.Delete('LTSIE_' + Name);
        NumberSequence.Insert('LTSIE_' + Name, 0, 1);
        if NumberSequence.Next('LTSIE_' + Name) <> 0 then
            Error('sequence does not start at 0');
    end;

    [TryFunction]
    local procedure TryAnswer(var Id: Integer; var Ok: Boolean)
    begin
        Ok := StartSession(Id, Codeunit::"LT SIE Ran");
    end;

    [TryFunction]
    local procedure TryStatement(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SIE Ran");
    end;

    local procedure WaitFor(Id: Integer; Ok: Boolean)
    var
        Active: Record "Active Session";
        I: Integer;
        Sid: Integer;
    begin
        Sleep(400);
        for I := 1 to 80 do begin
            SelectLatestVersion();
            Sid := State.Current('SID');
            if Sid <= 0 then
                Sid := State.Current('RSID');
            if Sid <= 0 then
                Sid := Id;
            Active.SetFilter("Session ID", '%1|%2', Sid, Id);
            Active.SetRange("Client Type", Active."Client Type"::Background);
            if Active.IsEmpty() and (not Ok or (State.Current('RUN') > 0)) then
                I := 80
            else
                Sleep(100);
        end;
        Sleep(200);
        SelectLatestVersion();
    end;

    local procedure IdText(Id: Integer; Old: Integer; Sid: Integer): Text
    begin
        if Id = Old then
            exit('old');
        if Id <= 0 then
            exit('other, not positive');
        if Id = SessionId() then
            exit('the test session');
        exit('new positive, the started session ' + Format(Id = Sid));
    end;

    local procedure Trail() Result: Text
    var
        Names: List of [Text];
        Name: Text;
        V: Integer;
    begin
        Names.AddRange('INIT1', 'INIT2', 'OPEN1', 'OPEN2', 'LOGIN1', 'LOGIN2', 'DONE1', 'DONE2', 'AFTER', 'NOTCAUGHT', 'RUN');
        for V := 1 to State.Current('ORD') do
            foreach Name in Names do
                if State.Current(Name) = V then
                    Result += Name + ' ';
        Result := Result.TrimEnd();
    end;

    local procedure Rows() Result: Text
    var
        R: Record "LT SIE Row";
    begin
        if R.FindSet() then
            repeat
                Result += R.Kind + ' ';
            until R.Next() = 0;
        Result := Result.TrimEnd();
    end;

    procedure Err() Result: Text
    begin
        Result := GetLastErrorCode() + '|' + GetLastErrorText().Replace(CompanyName(), '<company>');
        // the call stack behind the text is not asserted
        if StrPos(Result, 'AL stack trace') > 0 then
            Result := CopyStr(Result, 1, StrPos(Result, 'AL stack trace') - 1);
    end;

    // Ids: the test starts session 1, waits, then starts one more. The answer ranks every id that was seen:
    // T the test session, o<level> the output argument of the call that started that level, s<level> SessionId() read in it,
    // oL and sL the same for the session the test starts last.
    procedure IdsCell(Nest: Code[10]; Levels: Integer; FailFirst: Boolean): Text
    var
        Setup: Record "LT SIE Setup";
        R: Record "LT SIE Row";
        Out1: Integer;
        Out2: Integer;
        Ok1: Boolean;
        Ok2: Boolean;
        Ids: List of [Integer];
        Labels: List of [Text];
        Result: Text;
        Level: Integer;
        I: Integer;
        LastRoot: Integer;
    begin
        Arm(Setup);
        Setup.Nest := Nest;
        Setup.Levels := Levels;
        Setup.Level := 1;
        Setup.FailNext := FailFirst;
        Setup.Insert();
        Commit();
        Ok1 := StartSession(Out1, Codeunit::"LT SIE Ran");
        Quiet();
        SelectLatestVersion();
        Setup.Get('');
        Setup.Level := 1;
        Setup.Modify();
        R.FindLast();
        LastRoot := R.EntryNo;
        Commit();
        Ok2 := StartSession(Out2, Codeunit::"LT SIE Ran");
        Quiet();
        Add(Ids, Labels, 'T', SessionId());
        Add(Ids, Labels, 'o1', Out1);
        for Level := 1 to Levels do begin
            R.Reset();
            R.SetRange(Lvl, Level);
            R.SetRange(EntryNo, 1, LastRoot);
            R.SetFilter(Kind, 'OUT|OUTNO');
            if R.FindSet() then
                repeat
                    Add(Ids, Labels, LowerCase(R.Kind) + Format(Level), R.OutId);
                until R.Next() = 0;
            R.SetRange(Kind, 'AT');
            if R.FindSet() then
                repeat
                    Add(Ids, Labels, 's' + Format(Level), R.Sid);
                until R.Next() = 0;
        end;
        Add(Ids, Labels, 'oL', Out2);
        R.Reset();
        R.SetRange(Kind, 'AT');
        R.SetFilter(EntryNo, '>%1', LastRoot);
        if R.FindSet() then
            repeat
                Add(Ids, Labels, 'sL', R.Sid);
            until R.Next() = 0;
        for I := 1 to Ids.Count() do
            Result += Labels.Get(I) + '=' + Format(Rank(Ids, Ids.Get(I))) + ' ';
        Setup.DeleteAll();
        Commit();
        exit('first ' + Format(Ok1) + ', last ' + Format(Ok2) + ' ~ ranks ' + Result.TrimEnd());
    end;

    local procedure Add(var Ids: List of [Integer]; var Labels: List of [Text]; Name: Text; Id: Integer)
    begin
        Ids.Add(Id);
        Labels.Add(Name);
    end;

    // the number of different ids below Id
    local procedure Rank(Ids: List of [Integer]; Id: Integer) Result: Integer
    var
        Seen: List of [Integer];
        Other: Integer;
    begin
        foreach Other in Ids do
            if (Other < Id) and not Seen.Contains(Other) then
                Seen.Add(Other);
        Result := Seen.Count();
    end;

    // wait until the rows stop changing
    local procedure Quiet()
    var
        R: Record "LT SIE Row";
        Last: Integer;
        Same: Integer;
    begin
        Last := -1;
        repeat
            Sleep(500);
            SelectLatestVersion();
            if R.Count() = Last then
                Same += 1
            else
                Same := 0;
            Last := R.Count();
        until Same >= 3;
    end;
}
