// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: every expected string below is what a local BC 28.5 tier answered. BC 27.5 and 29.0 are checked by the corpus CI matrix.
// Facts: GetLastErrorCode and GetLastErrorText read inside the request page handler, before the invoke, after a refused or allowed
// OK or Cancel, after a second invoke, and after the run. OnQueryClosePage answers true, false, raises, or false then true.
// Fixtures used: RpsFixtures.al (reports 83101-83102, codeunit 83080)

codeunit 83104 "RQS Last Error Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RQS Log E";

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_NoEarlierError_OK()
    begin
        Check(1, 1, 1, 0, 'H |;qOK;c;inv1 |;RUN;after |; => ok');
        Check(1, 1, 2, 0, 'H |;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 'H |;qOK;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(1, 1, 4, 0, 'H |;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_NoEarlierError_Cancel()
    begin
        Check(1, 2, 1, 0, 'H |;qCancel;c;inv1 |;after |; => ok');
        Check(1, 2, 2, 0, 'H |;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(1, 2, 3, 0, 'H |;qCancel;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(1, 2, 4, 0, 'H |;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure TempRows1_NoEarlierError_OKThenCancel()
    begin
        Check(1, 3, 4, 0, 'H |;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure TempRows1_NoEarlierError_CancelThenOK()
    begin
        Check(1, 4, 4, 0, 'H |;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_EarlierError_OK()
    begin
        Check(1, 1, 1, 1, 'H Dialog|earlier;qOK;c;inv1 Dialog|earlier;RUN;after Dialog|earlier; => ok');
        Check(1, 1, 2, 1, 'H Dialog|earlier;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 'H Dialog|earlier;qOK;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(1, 1, 4, 1, 'H Dialog|earlier;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_EarlierError_Cancel()
    begin
        Check(1, 2, 1, 1, 'H Dialog|earlier;qCancel;c;inv1 Dialog|earlier;after Dialog|earlier; => ok');
        Check(1, 2, 2, 1, 'H Dialog|earlier;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(1, 2, 3, 1, 'H Dialog|earlier;qCancel;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(1, 2, 4, 1, 'H Dialog|earlier;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure TempRows1_EarlierError_OKThenCancel()
    begin
        Check(1, 3, 4, 1, 'H Dialog|earlier;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure TempRows1_EarlierError_CancelThenOK()
    begin
        Check(1, 4, 4, 1, 'H Dialog|earlier;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_NoEarlierError_OK()
    begin
        Check(2, 1, 1, 0, 'H |;qOK;c;inv1 |;RUN;after |; => ok');
        Check(2, 1, 2, 0, 'H |;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(2, 1, 3, 0, 'H |;qOK;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(2, 1, 4, 0, 'H |;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_NoEarlierError_Cancel()
    begin
        Check(2, 2, 1, 0, 'H |;qCancel;c;inv1 |;after |; => ok');
        Check(2, 2, 2, 0, 'H |;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(2, 2, 3, 0, 'H |;qCancel;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(2, 2, 4, 0, 'H |;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure StoredRows1_NoEarlierError_OKThenCancel()
    begin
        Check(2, 3, 4, 0, 'H |;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure StoredRows1_NoEarlierError_CancelThenOK()
    begin
        Check(2, 4, 4, 0, 'H |;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_EarlierError_OK()
    begin
        Check(2, 1, 1, 1, 'H Dialog|earlier;qOK;c;inv1 Dialog|earlier;RUN;after Dialog|earlier; => ok');
        Check(2, 1, 2, 1, 'H Dialog|earlier;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(2, 1, 3, 1, 'H Dialog|earlier;qOK;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(2, 1, 4, 1, 'H Dialog|earlier;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_EarlierError_Cancel()
    begin
        Check(2, 2, 1, 1, 'H Dialog|earlier;qCancel;c;inv1 Dialog|earlier;after Dialog|earlier; => ok');
        Check(2, 2, 2, 1, 'H Dialog|earlier;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
        Check(2, 2, 3, 1, 'H Dialog|earlier;qCancel;msg boom;inv1 Dialog|boom;qCancel;msg boom;RUN;after Dialog|boom; => ok');
        Check(2, 2, 4, 1, 'H Dialog|earlier;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure StoredRows1_EarlierError_OKThenCancel()
    begin
        Check(2, 3, 4, 1, 'H Dialog|earlier;qOK;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qCancel;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure StoredRows1_EarlierError_CancelThenOK()
    begin
        Check(2, 4, 4, 1, 'H Dialog|earlier;qCancel;inv1 FormCloseNotAllowed|The page cannot be closed at this time.;qOK;c;inv2 FormCloseNotAllowed|The page cannot be closed at this time.;RUN;after FormCloseNotAllowed|The page cannot be closed at this time.; => ok');
    end;

    local procedure Check(Rep: Integer; EndKind: Integer; Ans: Integer; Before: Integer; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell(Rep, EndKind, Ans, Before), StrSubstNo('report %1, end %2, answer %3, earlier error %4', Rep, EndKind, Ans, Before));
    end;

    local procedure Cell(Rep: Integer; EndKind: Integer; Ans: Integer; Before: Integer): Text
    var
        Row: Record "RQS Row";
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
            Report.Run(83100 + Rep);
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
    procedure HT(var P: TestRequestPage "RQS Lec Temp")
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
    procedure HS(var P: TestRequestPage "RQS Lec Stored")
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
