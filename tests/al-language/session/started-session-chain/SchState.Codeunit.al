// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionChainTests.al. Used by no other test.
codeunit 96091 "LT SCH State"
{
    SingleInstance = true;

    var
        Pos: Integer;
        Acted: Boolean;

    procedure GetPos(): Integer
    begin
        exit(Pos);
    end;

    procedure Note(Kind: Code[10]; P: Integer; Ok: Boolean; Txt: Text)
    var
        R: Record "LT SCH Row";
    begin
        R.Kind := Kind;
        R.Pos := P;
        R.Ok := Ok;
        R.Sid := SessionId();
        R.Txt := CopyStr(Txt, 1, MaxStrLen(R.Txt));
        if not Ok then begin
            R.OriginalId := IdAfter(GetLastErrorText(), 'original session ID: ');
            R.CurrentId := IdAfter(GetLastErrorText(), 'current session ID: ');
        end;
        R.Insert();
        Commit();
    end;

    // The number that follows Marker in ErrorText, 0 when there is none.
    procedure IdAfter(ErrorText: Text; Marker: Text) Id: Integer
    var
        P: Integer;
    begin
        P := StrPos(ErrorText, Marker);
        if P = 0 then
            exit(0);
        P += StrLen(Marker);
        while (P <= StrLen(ErrorText)) and (StrPos('0123456789', CopyStr(ErrorText, P, 1)) > 0) do begin
            Id := Id * 10 + StrPos('0123456789', CopyStr(ErrorText, P, 1)) - 1;
            P += 1;
        end;
    end;

    // The error without the digits of its text: the two session ids in it change from run to run.
    procedure ErrText(): Text
    begin
        exit(GetLastErrorCode() + '|' + DelChr(GetLastErrorText(), '=', '0123456789'));
    end;

    // True only in a session that a chain test started: the setup row is there, of this company, and not expired.
    procedure Armed(var Setup: Record "LT SCH Setup"): Boolean
    begin
        if not Setup.Get('') then
            exit(false);
        if (Setup.TestSession = SessionId()) or (Setup.TestCompany <> CompanyName()) then
            exit(false);
        if CurrentClientType() <> ClientType::Background then
            exit(false);
        exit(CurrentDateTime() <= Setup.Deadline);
    end;

    [TryFunction]
    local procedure TryStart()
    var
        Id: Integer;
    begin
        StartSession(Id, Codeunit::"LT SCH Ran");
    end;

    [TryFunction]
    local procedure TryStartId(var Id: Integer)
    begin
        StartSession(Id, Codeunit::"LT SCH Ran");
    end;

    // The modes that read the SessionId variable, which holds -5 before each call. SIDF, SIDT and SIDA read it in the session
    // whose call is refused at the limit (function form, statement form in a TryFunction, statement form in asserterror). ERR
    // raises a plain Error in the company open of session N; the session before it reads whether the variable names that session.
    local procedure OpenedReadingId(var Setup: Record "LT SCH Setup")
    var
        R: Record "LT SCH Row";
        Id: Integer;
        Ok: Boolean;
    begin
        if (Setup.Mode = 'ERR') and (Pos = Setup.N) then
            Error('plain subscriber error');
        Id := -5;
        if (Setup.Mode = 'SIDA') and (Pos = 13) then begin
            asserterror StartSession(Id, Codeunit::"LT SCH Ran");
            Note('SID', Pos, true, Format(Id, 0, 9));
            exit;
        end;
        if Setup.Mode = 'SIDT' then
            Ok := TryStartId(Id)
        else
            Ok := StartSession(Id, Codeunit::"LT SCH Ran");
        Note('RET', Pos, Ok, ErrText());
        if Setup.Mode = 'ERR' then begin
            SelectLatestVersion();
            R.SetRange(Kind, 'OPEN');
            R.SetRange(Pos, Pos + 1);
            if R.FindFirst() then
                Note('SID', Pos, true, Format(Id = R.Sid));
        end else
            if not Ok then
                Note('SID', Pos, true, Format(Id, 0, 9));
    end;

    // Called by each company-open subscriber with the name of its own event. One event of a session starts the next session.
    procedure Opened(Ev: Code[10])
    var
        Setup: Record "LT SCH Setup";
        R: Record "LT SCH Row";
        C: Integer;
        Id: Integer;
        Ok: Boolean;
    begin
        if not Armed(Setup) then
            exit;
        if Acted or (Setup.Mode in ['RUN', 'RUNWAIT']) then
            exit;
        if Setup.Mode = 'TREE' then begin
            if Ev = Setup.Ev then
                Tree(Setup);
            exit;
        end;
        R.SetRange(Kind, 'OPEN');
        C := R.Count();
        if Setup.Ev = 'ALT' then begin
            // the three events take turns along the chain
            case C mod 3 of
                0:
                    if Ev <> 'OPEN' then
                        exit;
                1:
                    if Ev <> 'DONE' then
                        exit;
                2:
                    if Ev <> 'LOGIN' then
                        exit;
            end;
        end else
            if Ev <> Setup.Ev then
                exit;
        Acted := true;
        Pos := C + 1;
        if C >= Setup.N then
            exit;
        Note('OPEN', Pos, true, '');
        ClearLastError();
        case Setup.Mode of
            'SIDF', 'SIDT', 'SIDA', 'ERR':
                OpenedReadingId(Setup);
            'STMT':
                begin
                    StartSession(Id, Codeunit::"LT SCH Ran");
                    Note('RET', Pos, true, '');
                end;
            'TRY':
                begin
                    Ok := TryStart();
                    Note('RET', Pos, Ok, ErrText());
                end;
            else begin
                Ok := StartSession(Id, Codeunit::"LT SCH Ran");
                Note('RET', Pos, Ok, ErrText());
            end;
        end;
    end;

    // A session at a depth below N starts Kids sessions. StartSession opens the company of the new session before it answers,
    // so the starter writes the depth of the new session before each call.
    local procedure Tree(var Setup: Record "LT SCH Setup")
    var
        Id: Integer;
        Ok: Boolean;
        I: Integer;
        Depth: Integer;
    begin
        Acted := true;
        SelectLatestVersion();
        Setup.Get('');
        Depth := Setup.NextDepth;
        Pos := Depth;
        Note('OPEN', Depth, true, '');
        if Depth >= Setup.N then
            exit;
        for I := 1 to Setup.Kids do begin
            SetNextDepth(Depth + 1);
            ClearLastError();
            Ok := StartSession(Id, Codeunit::"LT SCH Ran");
            Note('RET', Depth, Ok, ErrText());
        end;
    end;

    local procedure SetNextDepth(Depth: Integer)
    var
        Setup: Record "LT SCH Setup";
    begin
        SelectLatestVersion();
        Setup.Get('');
        Setup.NextDepth := Depth;
        Setup.Modify();
        Commit();
    end;

    procedure Down(Levels: Integer): Integer
    begin
        if Levels <= 1 then
            exit(1);
        exit(1 + Down(Levels - 1));
    end;
}
