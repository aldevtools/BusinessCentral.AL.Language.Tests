// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionChainTests.al. Used by no other test.
codeunit 96093 "LT SCH Ran"
{
    trigger OnRun()
    var
        Setup: Record "LT SCH Setup";
        R: Record "LT SCH Row";
        Active: Record "Active Session";
        State: Codeunit "LT SCH State";
        Id: Integer;
        I: Integer;
        Ok: Boolean;
        C: Integer;
        Starter: Text;
    begin
        if not State.Armed(Setup) then
            exit;
        if Setup.Mode in ['RUN', 'RUNWAIT'] then begin
            // a chain through OnRun only, no company-open subscriber takes part
            R.SetRange(Kind, 'RUN');
            C := R.Count() + 1;
            if (Setup.Mode = 'RUNWAIT') and (C > 1) then begin
                // let the session that started this one end first
                R.SetRange(Pos, C - 1);
                if R.FindFirst() then begin
                    Active.SetRange("Session ID", R.Sid);
                    for I := 1 to 100 do
                        if not Active.IsEmpty() then begin
                            Sleep(100);
                            SelectLatestVersion();
                        end;
                    Starter := Format(not Active.IsEmpty(), 0, 9);
                end;
            end;
            State.Note('RUN', C, true, Starter);
            if C < Setup.N then begin
                ClearLastError();
                Ok := StartSession(Id, Codeunit::"LT SCH Ran");
                State.Note('RET', C, Ok, State.ErrText());
            end;
            exit;
        end;
        if (Setup.Mode = 'DEEP') and (State.GetPos() = Setup.N) then
            State.Note('DEEP', State.GetPos(), true, Format(State.Down(900), 0, 9));
        State.Note('RUN', State.GetPos(), true, '');
        // the session one past the chain's last starter calls StartSession from its OnRun
        if (Setup.Mode = 'AFTER') and (State.GetPos() = Setup.N + 1) then begin
            ClearLastError();
            Ok := StartSession(Id, Codeunit::"LT SCH Noop");
            State.Note('AFTER', State.GetPos(), Ok, State.ErrText());
        end;
    end;
}
