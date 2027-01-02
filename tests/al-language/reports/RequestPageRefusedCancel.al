// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/requestpage/devenv-onqueryclosepage-requestpage-trigger
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the reports under test, their table, the log codeunit and the test codeunit.
// Probe (al-runner issue 12975): a request page over a source table whose handler types a primary key another row has, then
// ends in one of ten ways, while OnQueryClosePage answers false (tests F*) or raises an error (tests R*). The last digit of a
// name is the way the handler ends: 0 nothing, 1 OK, 2 Cancel, 3 and 4 OK or Cancel inside asserterror, 5 and 6 OK or Cancel
// inside a TryFunction, 7 and 8 asserterror then the same action again, 9 OK and then the handler reads the last error,
// ValidationErrorCount and the control. T is the report with a temporary source table, S the report with a stored one.
// Measured on BC 28.5. Not measured: a request page with OnModifyRecord, OnAfterGetCurrRecord.

table 60298 "RQC Row"
{
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Descr; Text[50]) { }
    }
    keys { key(PK; Code) { } }
}

codeunit 60298 "RQC Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        Ans: Integer;
        EndMode: Integer;

    procedure Reset(NewAns: Integer; NewEnd: Integer)
    begin
        Txt := '';
        Ans := NewAns;
        EndMode := NewEnd;
    end;

    procedure Add(Line: Text)
    begin
        Txt += Line + ';';
    end;

    procedure Joined(): Text
    begin
        exit(Txt);
    end;

    procedure EndKind(): Integer
    begin
        exit(EndMode);
    end;

    local procedure State(var R: Record "RQC Row") T: Text
    var
        TempRow: Record "RQC Row" temporary;
        Row: Record "RQC Row";
    begin
        T := R.Code + '/' + R.Descr + ' [';
        if R.IsTemporary() then begin
            TempRow.Copy(R, true);
            if TempRow.FindSet() then
                repeat
                    T += TempRow.Code + ':' + TempRow.Descr + ',';
                until TempRow.Next() = 0;
        end else
            if Row.FindSet() then
                repeat
                    T += Row.Code + ':' + Row.Descr + ',';
                until Row.Next() = 0;
        T += ']';
    end;

    procedure Open(var R: Record "RQC Row")
    begin
        if not R.IsTemporary() then
            exit;
        Fill(R);
        if R.FindFirst() then;
    end;

    procedure Fill(var R: Record "RQC Row")
    var
        I: Integer;
    begin
        for I := 1 to 2 do begin
            R.Init();
            R.Code := CopyStr('AB', I, 1);
            R.Descr := 'd' + Format(I);
            R.Insert();
        end;
    end;

    // 2 answers false, 3 raises.
    procedure Query(var R: Record "RQC Row"; A: Action): Boolean
    begin
        Add('q' + Format(A) + ' ' + State(R));
        if Ans = 3 then
            Error('boom');
        exit(false);
    end;

    procedure Close(var R: Record "RQC Row")
    begin
        Add('c ' + State(R));
    end;
}

report 60298 "RQC Temporary"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RQC Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Open(Rec);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "RQC Log";
}

report 60299 "RQC Stored"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "RQC Row";

        layout
        {
            area(Content)
            {
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Open(Rec);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Close(Rec);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "RQC Log";
}

codeunit 60299 "RQC Refused Cancel Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RQC Log";

    // Expected texts write the two rows "[A:d1,B:d2,]" as "@".
    local procedure Run(ReportId: Integer; Ans: Integer; EndKind: Integer; Expected: Text)
    var
        Row: Record "RQC Row";
        Res: Text;
    begin
        Row.DeleteAll();
        if ReportId = Report::"RQC Stored" then
            Log.Fill(Row);
        Commit();
        Log.Reset(Ans, EndKind);
        ClearLastError();
        asserterror begin
            Report.Run(ReportId);
            if GetLastErrorCode() <> '' then
                Log.Add('lec ' + GetLastErrorCode());
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            Res := 'ok'
        else
            Res := 'ERR ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 160);
        Assert.AreEqual(Expected, (Log.Joined() + ' => ' + Res).Replace('[A:d1,B:d2,]', '@'), 'What the request page did');
    end;

    local procedure Caught(How: Text)
    begin
        Log.Add(How + ' ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 120));
    end;

    // BC shows the error that OnQueryClosePage raises as a message.
    [MessageHandler]
    procedure HM(Message: Text[1024])
    begin
        Log.Add('msg ' + Message);
    end;

    [TryFunction]
    local procedure TryTemporary(var P: TestRequestPage "RQC Temporary"; Ok: Boolean)
    begin
        if Ok then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryStored(var P: TestRequestPage "RQC Stored"; Ok: Boolean)
    begin
        if Ok then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HT(var P: TestRequestPage "RQC Temporary")
    begin
        P.CodeCtl.SetValue('B');
        Log.Add('set ve' + Format(P.ValidationErrorCount()));
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3, 7:
                begin
                    asserterror begin
                        P.OK().Invoke();
                        Error('NR');
                    end;
                    Caught('caught');
                end;
            4, 8:
                begin
                    asserterror begin
                        P.Cancel().Invoke();
                        Error('NR');
                    end;
                    Caught('caught');
                end;
            5:
                if not TryTemporary(P, true) then
                    Caught('tried');
            6:
                if not TryTemporary(P, false) then
                    Caught('tried');
        end;
        Log.Add('after');
        case Log.EndKind() of
            7:
                P.OK().Invoke();
            8:
                P.Cancel().Invoke();
            9:
                begin
                    P.OK().Invoke();
                    Log.Add('caught ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 120) +
                        ' ve' + Format(P.ValidationErrorCount()) + ' v=' + P.CodeCtl.Value());
                end;
        end;
        Log.Add('end');
    end;

    [RequestPageHandler]
    procedure HS(var P: TestRequestPage "RQC Stored")
    begin
        P.CodeCtl.SetValue('B');
        Log.Add('set ve' + Format(P.ValidationErrorCount()));
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3, 7:
                begin
                    asserterror begin
                        P.OK().Invoke();
                        Error('NR');
                    end;
                    Caught('caught');
                end;
            4, 8:
                begin
                    asserterror begin
                        P.Cancel().Invoke();
                        Error('NR');
                    end;
                    Caught('caught');
                end;
            5:
                if not TryStored(P, true) then
                    Caught('tried');
            6:
                if not TryStored(P, false) then
                    Caught('tried');
        end;
        Log.Add('after');
        case Log.EndKind() of
            7:
                P.OK().Invoke();
            8:
                P.Cancel().Invoke();
            9:
                begin
                    P.OK().Invoke();
                    Log.Add('caught ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 120) +
                        ' ve' + Format(P.ValidationErrorCount()) + ' v=' + P.CodeCtl.Value());
                end;
        end;
        Log.Add('end');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F0_T()
    begin
        Run(Report::"RQC Temporary", 2, 0, 'set ve0;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F1_T()
    begin
        Run(Report::"RQC Temporary", 2, 1, 'set ve0;qOK B/d1 @;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F2_T()
    begin
        Run(Report::"RQC Temporary", 2, 2, 'set ve0;qCancel A/d1 @;after;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F3_T()
    begin
        Run(Report::"RQC Temporary", 2, 3, 'set ve0;qOK B/d1 @;caught Dialog NR;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F4_T()
    begin
        Run(Report::"RQC Temporary", 2, 4, 'set ve0;qCancel A/d1 @;caught Dialog NR;after;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F5_T()
    begin
        Run(Report::"RQC Temporary", 2, 5, 'set ve0;qOK B/d1 @;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F6_T()
    begin
        Run(Report::"RQC Temporary", 2, 6, 'set ve0;qCancel A/d1 @;after;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F7_T()
    begin
        Run(Report::"RQC Temporary", 2, 7, 'set ve0;qOK B/d1 @;caught Dialog NR;after;qOK B/d1 @;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F8_T()
    begin
        Run(Report::"RQC Temporary", 2, 8, 'set ve0;qCancel A/d1 @;caught Dialog NR;after;qCancel A/d1 @;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure F9_T()
    begin
        Run(Report::"RQC Temporary", 2, 9, 'set ve0;after;qOK B/d1 @;caught FormCloseNotAllowed The page cannot be closed at this time. ve1 v=B;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R0_T()
    begin
        Run(Report::"RQC Temporary", 3, 0, 'set ve0;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R1_T()
    begin
        Run(Report::"RQC Temporary", 3, 1, 'set ve0;qOK B/d1 @;msg boom;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R2_T()
    begin
        Run(Report::"RQC Temporary", 3, 2, 'set ve0;qCancel A/d1 @;msg boom;after;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R3_T()
    begin
        Run(Report::"RQC Temporary", 3, 3, 'set ve0;qOK B/d1 @;msg boom;caught Dialog NR;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R4_T()
    begin
        Run(Report::"RQC Temporary", 3, 4, 'set ve0;qCancel A/d1 @;msg boom;caught Dialog NR;after;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R5_T()
    begin
        Run(Report::"RQC Temporary", 3, 5, 'set ve0;qOK B/d1 @;msg boom;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R6_T()
    begin
        Run(Report::"RQC Temporary", 3, 6, 'set ve0;qCancel A/d1 @;msg boom;after;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R7_T()
    begin
        Run(Report::"RQC Temporary", 3, 7, 'set ve0;qOK B/d1 @;msg boom;caught Dialog NR;after;qOK B/d1 @;msg boom;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R8_T()
    begin
        Run(Report::"RQC Temporary", 3, 8, 'set ve0;qCancel A/d1 @;msg boom;caught Dialog NR;after;qCancel A/d1 @;msg boom;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure R9_T()
    begin
        Run(Report::"RQC Temporary", 3, 9, 'set ve0;after;qOK B/d1 @;msg boom;caught Dialog boom ve1 v=B;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F0_S()
    begin
        Run(Report::"RQC Stored", 2, 0, 'set ve0;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F1_S()
    begin
        Run(Report::"RQC Stored", 2, 1, 'set ve0;qOK B/d1 @;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F2_S()
    begin
        Run(Report::"RQC Stored", 2, 2, 'set ve0;qCancel A/d1 @;after;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F3_S()
    begin
        Run(Report::"RQC Stored", 2, 3, 'set ve0;qOK B/d1 @;caught Dialog NR;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F4_S()
    begin
        Run(Report::"RQC Stored", 2, 4, 'set ve0;qCancel A/d1 @;caught Dialog NR;after;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F5_S()
    begin
        Run(Report::"RQC Stored", 2, 5, 'set ve0;qOK B/d1 @;after;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F6_S()
    begin
        Run(Report::"RQC Stored", 2, 6, 'set ve0;qCancel A/d1 @;after;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F7_S()
    begin
        Run(Report::"RQC Stored", 2, 7, 'set ve0;qOK B/d1 @;caught Dialog NR;after;qOK B/d1 @;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F8_S()
    begin
        Run(Report::"RQC Stored", 2, 8, 'set ve0;qCancel A/d1 @;caught Dialog NR;after;qCancel A/d1 @;end;qCancel A/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure F9_S()
    begin
        Run(Report::"RQC Stored", 2, 9, 'set ve0;after;qOK B/d1 @;caught FormCloseNotAllowed The page cannot be closed at this time. ve1 v=B;end;qCancel B/d1 @;RUN;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R0_S()
    begin
        Run(Report::"RQC Stored", 3, 0, 'set ve0;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R1_S()
    begin
        Run(Report::"RQC Stored", 3, 1, 'set ve0;qOK B/d1 @;msg boom;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R2_S()
    begin
        Run(Report::"RQC Stored", 3, 2, 'set ve0;qCancel A/d1 @;msg boom;after;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R3_S()
    begin
        Run(Report::"RQC Stored", 3, 3, 'set ve0;qOK B/d1 @;msg boom;caught Dialog NR;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R4_S()
    begin
        Run(Report::"RQC Stored", 3, 4, 'set ve0;qCancel A/d1 @;msg boom;caught Dialog NR;after;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R5_S()
    begin
        Run(Report::"RQC Stored", 3, 5, 'set ve0;qOK B/d1 @;msg boom;after;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R6_S()
    begin
        Run(Report::"RQC Stored", 3, 6, 'set ve0;qCancel A/d1 @;msg boom;after;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R7_S()
    begin
        Run(Report::"RQC Stored", 3, 7, 'set ve0;qOK B/d1 @;msg boom;caught Dialog NR;after;qOK B/d1 @;msg boom;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R8_S()
    begin
        Run(Report::"RQC Stored", 3, 8, 'set ve0;qCancel A/d1 @;msg boom;caught Dialog NR;after;qCancel A/d1 @;msg boom;end;qCancel A/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure R9_S()
    begin
        Run(Report::"RQC Stored", 3, 9, 'set ve0;after;qOK B/d1 @;msg boom;caught Dialog boom ve1 v=B;end;qCancel B/d1 @;msg boom;RUN;lec Dialog; => ok');
    end;
}
