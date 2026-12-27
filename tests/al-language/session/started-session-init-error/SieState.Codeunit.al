// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionInitErrorTests.al. Used by no other test.
codeunit 96152 "LT SIE State"
{
    // Sequences survive the rollback of a failed company open: they record which steps ran, in which order.
    procedure Mark(Name: Text)
    var
        V: Integer;
    begin
        V := NumberSequence.Next('LTSIE_ORD');
        Reserve(Name, V);
    end;

    // moves the current value of a sequence up by Count
    procedure Reserve(Name: Text; Count: Integer)
    var
        First: BigInteger;
    begin
        First := NumberSequence.Range('LTSIE_' + Name, Count);
    end;

    // True only in a session that a test of this folder started.
    procedure Armed(var Setup: Record "LT SIE Setup"): Boolean
    begin
        if not Setup.Get('') then
            exit(false);
        if (Setup.TestSession = SessionId()) or (Setup.TestCompany <> CompanyName()) then
            exit(false);
        if CurrentClientType() <> ClientType::Background then
            exit(false);
        exit(CurrentDateTime() <= Setup.Deadline);
    end;

    procedure Row(Kind: Code[10]; OutId: Integer; Ok: Boolean)
    var
        R: Record "LT SIE Row";
    begin
        R.Kind := Kind;
        R.Sid := SessionId();
        R.OutId := OutId;
        R.Ok := Ok;
        R.Insert();
    end;

    // Called by the subscribers: Ev is the event, Sub the number of the subscriber codeunit.
    procedure Step(Ev: Code[10]; Sub: Integer)
    var
        Setup: Record "LT SIE Setup";
        Name: Code[10];
    begin
        if not Armed(Setup) then
            exit;
        if Setup.Nest <> '' then begin
            if Sub = 1 then
                Ids(Setup, Ev);
            exit;
        end;
        if (Sub = 2) and not Setup.Two then
            exit;
        Name := Ev + Format(Sub);
        Mark(Name);
        if (Ev = Setup.Ev) and (Sub = Setup.Who) then begin
            Reserve('SID', SessionId());
            Raiser(Setup.How);
            Mark('AFTER');
        end else
            if not Setup.Quiet then
                Row(Name, 0, true);
    end;

    local procedure Raiser(How: Code[10])
    var
        Zero: Integer;
        Result: Decimal;
    begin
        case How of
            'OK':
                Row('W', 0, true);
            'ERR':
                Error('plain subscriber error');
            'INS':
                begin
                    Row('W', 0, true);
                    Error('plain subscriber error');
                end;
            'COM':
                begin
                    Row('W', 0, true);
                    Commit();
                    Error('plain subscriber error');
                end;
            'TRY':
                begin
                    Row('W', 0, true);
                    if Fails() then
                        Mark('NOTCAUGHT');
                end;
            'ASE':
                begin
                    Row('W', 0, true);
                    asserterror Error('asserted subscriber error');
                end;
            'DIV':
                Result := 1 / Zero;
        end;
    end;

    [TryFunction]
    local procedure Fails()
    begin
        Error('tried subscriber error');
    end;

    // Ids mode: the event (or OnRun) of one session starts the next one until Levels sessions exist.
    local procedure Ids(var Setup: Record "LT SIE Setup"; Ev: Code[10])
    begin
        if Ev = 'INIT' then begin
            // StartSession opens the company before it answers, so Level is the level of this session
            SelectLatestVersion();
            Setup.Get('');
            IdRow('AT', 0, Setup.Level);
            if Setup.FailNext then begin
                Setup.FailNext := false;
                Setup.Modify();
                Commit();
                Error('plain subscriber error');
            end;
        end;
        if Ev = Setup.Nest then
            Next();
    end;

    local procedure IdRow(Kind: Code[10]; OutId: Integer; Lvl: Integer)
    var
        R: Record "LT SIE Row";
    begin
        R.Kind := Kind;
        R.Sid := SessionId();
        R.OutId := OutId;
        R.Lvl := Lvl;
        R.Insert();
    end;

    procedure Next()
    var
        Setup: Record "LT SIE Setup";
        R: Record "LT SIE Row";
        Id: Integer;
        Level: Integer;
    begin
        SelectLatestVersion();
        Setup.Get('');
        R.SetRange(Kind, 'AT');
        R.SetRange(Sid, SessionId());
        R.FindLast();
        Level := R.Lvl;
        if Level >= Setup.Levels then
            exit;
        Setup.Level := Level + 1;
        Setup.Modify();
        Commit();
        if StartSession(Id, Codeunit::"LT SIE Ran") then
            IdRow('OUT', Id, Level + 1)
        else
            IdRow('OUTNO', Id, Level + 1);
        Commit();
    end;

    procedure Current(Name: Text): Integer
    begin
        exit(NumberSequence.Current('LTSIE_' + Name));
    end;
}
