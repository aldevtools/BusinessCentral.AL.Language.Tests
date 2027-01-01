// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
// Probe: written against a real BC 28.5 service tier; every literal below is what that tier produced. Other BC versions were not measured.
//
// A request page with a SourceTable whose handler types the primary key, then closes with OK or Cancel.
// - A free key renames the row. OnModifyRecord of the request page does not run, whatever it would answer or raise.
// - A taken key renames nothing and raises nothing. DB:RecordExists is the last error before OnQueryClosePage runs and the page
//   closes. At OK, Rec keeps the typed key; at Cancel, Rec goes back to the row. asserterror and TryFunction see no error.
// - A handler that leaves a page with no row after a TestRowNotFound, of this page or of another, closes it with Cancel.
// Fixtures used: self-contained table 96792, codeunit 96793 (log), reports 96794 to 96797, page 96798; Probe Observer
// BC versions: 28.5

table 96792 "LT RpKey Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Descr; Text[50]) { }
    }

    keys
    {
        key(PK; Code) { }
    }
}

codeunit 96793 "LT RpKey Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        StepList: Text;
        Rows: Integer;
        Ans: Integer;
        ModAns: Integer;
        Asked: Integer;

    // Ans: 1 true, 2 false, 4 false the first time and then true. ModAns: 1 true, 3 raises.
    procedure Reset(NewSteps: Text; NewRows: Integer; NewAns: Integer; NewMod: Integer)
    begin
        Txt := '';
        StepList := NewSteps;
        Rows := NewRows;
        Ans := NewAns;
        ModAns := NewMod;
        Asked := 0;
    end;

    procedure Add(Line: Text)
    begin
        Txt += Line + ';';
    end;

    procedure Joined(): Text
    begin
        exit(Txt);
    end;

    procedure Steps(): Text
    begin
        exit(StepList);
    end;

    procedure State(var R: Record "LT RpKey Row") T: Text
    var
        C: Record "LT RpKey Row" temporary;
        D: Record "LT RpKey Row";
    begin
        T := R.Code + '/' + R.Descr + ' [';
        if R.IsTemporary() then begin
            C.Copy(R, true);
            if C.FindSet() then
                repeat
                    T += C.Code + ':' + C.Descr + ',';
                until C.Next() = 0;
        end else
            if D.FindSet() then
                repeat
                    T += D.Code + ':' + D.Descr + ',';
                until D.Next() = 0;
        T += ']';
    end;

    procedure Fill(var R: Record "LT RpKey Row")
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            R.Init();
            R.Code := CopyStr('AB', I, 1);
            R.Descr := 'd' + Format(I);
            R.Insert();
        end;
        if R.FindFirst() then;
    end;

    procedure Query(var R: Record "LT RpKey Row"; X: Code[20]; A: Action): Boolean
    begin
        Asked += 1;
        Add('q' + Format(A) + ' ' + State(R) + ' x=' + X + ' lec=' + GetLastErrorCode());
        exit((Ans = 1) or ((Ans = 4) and (Asked > 1)));
    end;

    procedure QueryPlain(var R: Record "LT RpKey Row"; A: Action): Boolean
    begin
        Add('q' + Format(A) + ' ' + State(R));
        exit(Ans = 1);
    end;

    procedure Modify(): Boolean
    begin
        Add('m');
        if ModAns = 3 then
            Error('modboom');
        exit(true);
    end;
}

// Temporary source with OnAfterGetRecord and OnAfterGetCurrRecord.
report 96794 "LT RpKey Temp"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RpKey Row";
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
            Log.Fill(Rec);
        end;

        trigger OnAfterGetRecord()
        begin
            Log.Add('agr ' + Rec.Code);
        end;

        trigger OnAfterGetCurrRecord()
        begin
            Log.Add('agcr ' + Rec.Code);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, xRec.Code, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Add('c ' + Log.State(Rec));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "LT RpKey Log";
}

// Stored source with the same triggers.
report 96795 "LT RpKey Stored"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RpKey Row";

        layout
        {
            area(Content)
            {
                field(CodeCtl; Rec.Code) { }
                field(DescrCtl; Rec.Descr) { }
            }
        }

        trigger OnAfterGetRecord()
        begin
            Log.Add('agr ' + Rec.Code);
        end;

        trigger OnAfterGetCurrRecord()
        begin
            Log.Add('agcr ' + Rec.Code);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(Rec, xRec.Code, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Add('c ' + Log.State(Rec));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "LT RpKey Log";
}

// Temporary source with OnModifyRecord.
report 96796 "LT RpKey Modify"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RpKey Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(CodeCtl; Rec.Code) { }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Fill(Rec);
        end;

        trigger OnModifyRecord(): Boolean
        begin
            exit(Log.Modify());
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.QueryPlain(Rec, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Add('c ' + Log.State(Rec));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "LT RpKey Log";
}

// Temporary source without record triggers.
report 96797 "LT RpKey Plain"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RpKey Row";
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
            Log.Fill(Rec);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.QueryPlain(Rec, CloseAction));
        end;

        trigger OnClosePage()
        begin
            Log.Add('c ' + Log.State(Rec));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('RUN');
    end;

    var
        Log: Codeunit "LT RpKey Log";
}

page 96798 "LT RpKey List"
{
    PageType = List;
    SourceTable = "LT RpKey Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec.Code) { }
            }
        }
    }
}

codeunit 96799 "LT RpKey Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT RpKey Log";

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure TakenKey_Temp_OK()
    begin
        RunLogged(Report::"LT RpKey Temp", 'BO', 1,
          'agr A;agcr A;#B;#O;qOK B/d1 [A:d1,B:d2,] x=B lec=DB:RecordExists;c B/d1 [A:d1,B:d2,];RUN;' +
          'lec DB:RecordExists <The record in table LT RpKey Row already exists. Identification fields and values: Code=''B''>;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure TakenKey_Temp_Cancel()
    begin
        RunLogged(Report::"LT RpKey Temp", 'BC', 1,
          'agr A;agcr A;#B;#C;agr A;agcr A;qCancel A/d1 [A:d1,B:d2,] x=A lec=DB:RecordExists;c A/d1 [A:d1,B:d2,];' +
          'lec DB:RecordExists <The record in table LT RpKey Row already exists. Identification fields and values: Code=''B''>;');
    end;

    [Test]
    [HandlerFunctions('StoredHandler')]
    procedure TakenKey_Stored_OK()
    begin
        RunLogged(Report::"LT RpKey Stored", 'BO', 1,
          'agr A;agcr A;#B;#O;qOK B/d1 [A:d1,B:d2,] x=B lec=DB:RecordExists;c B/d1 [A:d1,B:d2,];RUN;' +
          'lec DB:RecordExists <The record in table LT RpKey Row already exists. Identification fields and values: Code=''B''>;');
    end;

    [Test]
    [HandlerFunctions('StoredHandler')]
    procedure TakenKey_Stored_Cancel()
    begin
        RunLogged(Report::"LT RpKey Stored", 'BC', 1,
          'agr A;agcr A;#B;#C;agr A;agcr A;qCancel A/d1 [A:d1,B:d2,] x=A lec=DB:RecordExists;c A/d1 [A:d1,B:d2,];' +
          'lec DB:RecordExists <The record in table LT RpKey Row already exists. Identification fields and values: Code=''B''>;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure TakenKey_OKRefused_ThenPlatformCancel()
    begin
        RunLogged(Report::"LT RpKey Temp", 'BO', 4,
          'agr A;agcr A;#B;#O;qOK B/d1 [A:d1,B:d2,] x=B lec=DB:RecordExists;agr A;qCancel B/d1 [A:d1,B:d2,] x=B lec=FormCloseNotAllowed;' +
          'c B/d1 [A:d1,B:d2,];lec FormCloseNotAllowed <The page cannot be closed at this time.>;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure TakenKey_OKRefused_ThenOK()
    begin
        RunLogged(Report::"LT RpKey Temp", 'BOO', 4,
          'agr A;agcr A;#B;#O;qOK B/d1 [A:d1,B:d2,] x=B lec=DB:RecordExists;#O;agr A;qOK B/d1 [A:d1,B:d2,] x=B lec=FormCloseNotAllowed;' +
          'c B/d1 [A:d1,B:d2,];RUN;lec FormCloseNotAllowed <The page cannot be closed at this time.>;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure TakenKey_OKRefused_TypeFreeKey_OK()
    begin
        RunLogged(Report::"LT RpKey Temp", 'BOVZO', 4,
          'agr A;agcr A;#B;#O;qOK B/d1 [A:d1,B:d2,] x=B lec=DB:RecordExists;#V;v=B ve1 lec=FormCloseNotAllowed;#Z;#O;agr A;' +
          'qOK Z/d1 [B:d2,Z:d1,] x=Z lec=FormCloseNotAllowed;c Z/d1 [B:d2,Z:d1,];RUN;' +
          'lec FormCloseNotAllowed <The page cannot be closed at this time.>;');
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure TakenKey_AssertError_SeesNoError()
    begin
        RunPlain(Report::"LT RpKey Plain", 'BA', 2, 1,
          'set ve0;qOK B/d1 [A:d1,B:d2,];c B/d1 [A:d1,B:d2,];caught Dialog NR;after;end;RUN;');
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure TakenKey_TryFunction_SeesNoError()
    begin
        RunPlain(Report::"LT RpKey Plain", 'BT', 2, 1,
          'set ve0;qOK B/d1 [A:d1,B:d2,];c B/d1 [A:d1,B:d2,];after;end;RUN;');
        Observer.Observe('lec', GetLastErrorCode());
        Observer.Expect('lec', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModifyHandler')]
    procedure FreeKey_OK_ModifyTriggerNotRun()
    begin
        RunModify('ZO', 1, 'set ve0;qOK Z/d1 [Z:d1,];c Z/d1 [Z:d1,];after;end;RUN;');
    end;

    [Test]
    [HandlerFunctions('ModifyHandler')]
    procedure FreeKey_OK_RaisingModifyTriggerNotRun()
    begin
        RunModify('ZO', 3, 'set ve0;qOK Z/d1 [Z:d1,];c Z/d1 [Z:d1,];after;end;RUN;');
    end;

    [Test]
    [HandlerFunctions('ModifyHandler')]
    procedure FreeKey_Cancel_ModifyTriggerNotRun()
    begin
        RunModify('ZC', 1, 'set ve0;qCancel Z/d1 [Z:d1,];c Z/d1 [Z:d1,];after;end;');
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure NoRow_GoToKey_ClosesWithCancel()
    begin
        RunNoRow('K', 'qCancel / [];c / [];');
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure NoRow_OtherPageGoToKey_ClosesWithCancel()
    begin
        RunNoRow('G', 'other;qCancel / [];c / [];');
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure NoRow_CaughtOtherPage_ThenSetValue_ClosesWithCancel()
    begin
        RunNoRow('H', 'other;qCancel / [];c / [];');
    end;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Prepare(Steps: Text; Rows: Integer; Ans: Integer; ModAns: Integer)
    var
        Row: Record "LT RpKey Row";
    begin
        Row.DeleteAll();
        Log.Reset(Steps, Rows, Ans, ModAns);
        Commit();
        ClearLastError();
    end;

    // The report runs inside asserterror, so the last error of the run is read before the test raises its own.
    local procedure RunLogged(ReportId: Integer; Steps: Text; Ans: Integer; Expected: Text)
    var
        Row: Record "LT RpKey Row";
    begin
        Prepare(Steps, 2, Ans, 1);
        if ReportId = Report::"LT RpKey Stored" then
            Log.Fill(Row);
        Commit();
        asserterror begin
            Report.Run(ReportId);
            Log.Add('lec ' + GetLastErrorCode() + ' <' + GetLastErrorText() + '>');
            Error('NOERR');
        end;
        Observer.Observe('log', Log.Joined());
        Observer.Expect('log', Expected);
        Observer.Observe('end', GetLastErrorText());
        Observer.Expect('end', 'NOERR');
        Observer.Verify();
    end;

    local procedure RunPlain(ReportId: Integer; Steps: Text; Rows: Integer; Ans: Integer; Expected: Text)
    begin
        Prepare(Steps, Rows, Ans, 1);
        Report.Run(ReportId);
        Observer.Observe('log', Log.Joined());
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;

    local procedure RunModify(Steps: Text; ModAns: Integer; Expected: Text)
    begin
        Prepare(Steps, 1, 1, ModAns);
        Report.Run(Report::"LT RpKey Modify");
        Observer.Observe('log', Log.Joined());
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;

    local procedure RunNoRow(Steps: Text; Expected: Text)
    begin
        Prepare(Steps, 0, 1, 1);
        asserterror Report.Run(Report::"LT RpKey Plain");
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('code', 'TestRowNotFound');
        Observer.Observe('log', Log.Joined());
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure TempHandler(var P: TestRequestPage "LT RpKey Temp")
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Log.Steps()) do begin
            Log.Add('#' + CopyStr(Log.Steps(), I, 1));
            case CopyStr(Log.Steps(), I, 1) of
                'B':
                    P.CodeCtl.SetValue('B');
                'Z':
                    P.CodeCtl.SetValue('Z');
                'O':
                    P.OK().Invoke();
                'C':
                    P.Cancel().Invoke();
                'V':
                    Log.Add('v=' + P.CodeCtl.Value() + ' ve' + Format(P.ValidationErrorCount()) + ' lec=' + GetLastErrorCode());
            end;
        end;
    end;

    [RequestPageHandler]
    procedure StoredHandler(var P: TestRequestPage "LT RpKey Stored")
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Log.Steps()) do begin
            Log.Add('#' + CopyStr(Log.Steps(), I, 1));
            case CopyStr(Log.Steps(), I, 1) of
                'B':
                    P.CodeCtl.SetValue('B');
                'O':
                    P.OK().Invoke();
                'C':
                    P.Cancel().Invoke();
            end;
        end;
    end;

    [RequestPageHandler]
    procedure ModifyHandler(var P: TestRequestPage "LT RpKey Modify")
    begin
        P.CodeCtl.SetValue('Z');
        Log.Add('set ve' + Format(P.ValidationErrorCount()));
        if CopyStr(Log.Steps(), 2, 1) = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
        Log.Add('after');
        Log.Add('end');
    end;

    [RequestPageHandler]
    procedure PlainHandler(var P: TestRequestPage "LT RpKey Plain")
    begin
        case Log.Steps() of
            'BA':
                begin
                    P.CodeCtl.SetValue('B');
                    Log.Add('set ve' + Format(P.ValidationErrorCount()));
                    asserterror
                    begin
                        P.OK().Invoke();
                        Error('NR');
                    end;
                    Log.Add('caught ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 120));
                end;
            'BT':
                begin
                    P.CodeCtl.SetValue('B');
                    Log.Add('set ve' + Format(P.ValidationErrorCount()));
                    if TryOk(P) then;
                end;
            'K':
                P.GoToKey('ZZ');
            'G':
                OtherGoToKey();
            'H':
                begin
                    asserterror OtherGoToKey();
                    P.DescrCtl.SetValue('typed');
                end;
        end;
        if (Log.Steps() = 'BA') or (Log.Steps() = 'BT') then begin
            Log.Add('after');
            Log.Add('end');
        end;
    end;

    [TryFunction]
    local procedure TryOk(var P: TestRequestPage "LT RpKey Plain")
    begin
        P.OK().Invoke();
    end;

    local procedure OtherGoToKey()
    var
        L: TestPage "LT RpKey List";
    begin
        L.OpenEdit();
        Log.Add('other');
        L.GoToKey('ZZ');
        Log.Add('otherkey');
        L.Close();
    end;
}
