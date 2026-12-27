// One cell of "LT CTX Tests" (70244) and "LT CTX First Read Tests" (99999): arm the programs, start one new session, return what it logged.
#if BC28PLUS
codeunit 70246 "LT CTX Cell"
{
    var
        LoginA: Text;
        LoginB: Text;

    procedure MeasureLogin(AL: Text; BL: Text): Text
    begin
        LoginA := AL;
        LoginB := BL;
        exit(Measure('', '', '', '', ''));
    end;

    procedure Measure(AO: Text; BO: Text; AC: Text; BC: Text; Child: Text): Text
    var
        Cfg: Record "LT CTX Arm";
        R: Record "LT CTX Result";
        Ins: Record "LT CTX Insert";
        Rd: Record "LT CTX Read";
        Id: Integer;
        I: Integer;
        Val: Text;
    begin
        Cfg.DeleteAll();
        R.DeleteAll();
        Ins.DeleteAll();
        if Rd.IsEmpty() then begin
            Rd.PK := 1;
            Rd.Insert();
        end;
        Cfg.AO := CopyStr(AO, 1, 250);
        Cfg.BO := CopyStr(BO, 1, 250);
        Cfg.AC := CopyStr(AC, 1, 250);
        Cfg.BC := CopyStr(BC, 1, 250);
        Cfg.Child := CopyStr(Child, 1, 250);
        Cfg.AL := CopyStr(LoginA, 1, 250);
        Cfg.BL := CopyStr(LoginB, 1, 250);
        LoginA := '';
        LoginB := '';
        Cfg.Insert();
        Commit();
        ClearLastError();
        if not StartSession(Id, Codeunit::"LT CTX XA Ran") then begin
            if Cfg.Get() then begin
                Cfg.Delete();
                Commit();
            end;
            exit('StartSession false ' + GetLastErrorText());
        end;
        while Session.IsSessionActive(Id) and (I < 150) do begin
            Sleep(200);
            I += 1;
        end;
        if Cfg.Get() then begin
            Cfg.Delete();
            Commit();
        end;
        SelectLatestVersion();
        I := 0;
        if Child <> '' then
            while (not R.Get('CHILD')) and (I < 100) do begin
                Sleep(200);
                SelectLatestVersion();
                I += 1;
            end;
        if R.Get('RES') then
            Val := R.Val
        else
            Val := 'no result';
        if R.Get('CHILD') then
            Val += ' || ' + R.Val;
        exit(Val + ' || rows=' + Format(Ins.Count()));
    end;
}
#endif
