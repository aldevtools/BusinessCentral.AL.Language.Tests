// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: every expected string below is what a local BC 28.5 tier answered. BC 27.5 and 29.0 are checked by the corpus CI matrix.
// Facts: GetLastErrorCode and GetLastErrorText read inside the request page handler, before the invoke, after a refused or allowed
// OK or Cancel, after a second invoke, and after the run. OnQueryClosePage answers true, false, raises, or false then true.
// Fixtures used: RpsFixtures.al (reports 83184-83185, codeunit 83172)

codeunit 83175 "RPS Last Error Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPS Log E";

    local procedure Check(Rep: Integer; EndKind: Integer; Ans: Integer; Before: Integer; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell(Rep, EndKind, Ans, Before), StrSubstNo('report %1, end %2, answer %3, earlier error %4', Rep, EndKind, Ans, Before));
    end;

    local procedure Cell(Rep: Integer; EndKind: Integer; Ans: Integer; Before: Integer): Text
    var
        Row: Record "RPS Row";
        Res: Text;
    begin
        Row.DeleteAll();
        if Rep = 2 then begin
            Row.Init();
            Row.Code := 'A';
            Row.Descr := 'd1';
            Row.Amount := 1;
            Row.Insert();
        end;
        Commit();
        Log.Reset(Ans, EndKind, Before);
        ClearLastError();
        asserterror begin
            Report.Run(83183 + Rep);
            Log.Lec('after');
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            Res := 'ok'
        else
            Res := 'ERR ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 120);
        exit(Log.Joined() + ' => ' + Res);
    end;

    [MessageHandler]
    procedure HM(M: Text[1024])
    begin
        Log.Add('msg ' + M);
    end;

    [RequestPageHandler]
    procedure HT(var P: TestRequestPage "RPS Lec Temp")
    begin
        if Log.BeforeKind() = 1 then
            asserterror Error('earlier');
        Log.Lec('H');
        case Log.EndKind() of
            1, 3:
                P.OK().Invoke();
            2, 4:
                P.Cancel().Invoke();
        end;
        Log.Lec('inv1');
        if Log.AnswerKind() = 4 then
            case Log.EndKind() of
                1, 4:
                    begin
                        P.OK().Invoke();
                        Log.Lec('inv2');
                    end;
                2, 3:
                    begin
                        P.Cancel().Invoke();
                        Log.Lec('inv2');
                    end;
            end;
    end;

    [RequestPageHandler]
    procedure HS(var P: TestRequestPage "RPS Lec Stored")
    begin
        if Log.BeforeKind() = 1 then
            asserterror Error('earlier');
        Log.Lec('H');
        case Log.EndKind() of
            1, 3:
                P.OK().Invoke();
            2, 4:
                P.Cancel().Invoke();
        end;
        Log.Lec('inv1');
        if Log.AnswerKind() = 4 then
            case Log.EndKind() of
                1, 4:
                    begin
                        P.OK().Invoke();
                        Log.Lec('inv2');
                    end;
                2, 3:
                    begin
                        P.Cancel().Invoke();
                        Log.Lec('inv2');
                    end;
            end;
    end;
}
