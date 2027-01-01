// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: the objects of StaleCommittedTriggerObjects.al
// local object: codeunit 65319 is the only test codeunit that reads the log of "SWT State".
// Probe: al-runner issue 12735. A committed row is read into a variable B, another variable writes it without a Commit, and B
// writes: beside a LockTable of another table, after a ModifyAll of the other variable (by how B read the row), and with the read
// standing in a report, page, trigger or subscriber. Each expected value is the error code and text (or NONE) and the log BC
// produced on BC 29.0.
// BC versions: 27+

codeunit 65319 "SWT Row Tests"
{
    Subtype = Test;

    var
        State: Codeunit "SWT State";

    local procedure LockRun(Lock: Integer; Before: Boolean; CommitAfterLock: Boolean)
    var
        B: Record "SWT Row";
    begin
        State.Seed();
        asserterror
        begin
            if Before then
                LockOther(Lock);
            if CommitAfterLock then
                Commit();
            B.Get('A');
            if not Before then
                LockOther(Lock);
            State.AWrite('A');
            B.N += 10;
            B.Modify();
            Error('NONE');
        end;
        VerifyChanged('');
    end;

    local procedure LockOther(Lock: Integer)
    var
        Other: Record "SWT Other";
        Ref: RecordRef;
    begin
        if Lock = 1 then
            Other.LockTable()
        else begin
            Ref.Open(Database::"SWT Other");
            Ref.LockTable();
        end;
    end;

    local procedure VerifyChanged(Log: Text)
    begin
        State.Verify('DB:RecordChanged ' + State.Changed() + '|' + Log);
    end;

    [Test]
    procedure Lock_Other_Before()
    begin
        LockRun(1, true, false);
    end;

    [Test]
    procedure Lock_Other_After()
    begin
        LockRun(1, false, false);
    end;

    [Test]
    procedure RefLock_Other_Before()
    begin
        LockRun(2, true, false);
    end;

    [Test]
    procedure RefLock_Other_After()
    begin
        LockRun(2, false, false);
    end;

    [Test]
    procedure Lock_Other_Commit_Read()
    begin
        LockRun(1, true, true);
    end;

    local procedure AllRun(Buffer: Integer; Filtered: Boolean; RunTrigger: Boolean)
    var
        A: Record "SWT Row";
        B: Record "SWT Row";
        C: Record "SWT Row";
    begin
        State.Seed();
        asserterror
        begin
            case Buffer of
                1:
                    B.Get('A');
                2:
                    B.FindFirst();
                3:
                    B.FindSet();
                4:
                    begin
                        B.FindSet();
                        B.Next();
                    end;
                5:
                    begin
                        B.Get('A');
                        B.Next();
                    end;
                6:
                    begin
                        C.Get('A');
                        B := C;
                    end;
                7:
                    begin
                        C.FindFirst();
                        B := C;
                    end;
                8:
                    B.FindLast();
            end;
            if Filtered then
                A.SetRange(PK, B.PK);
            A.ModifyAll(N, 5, RunTrigger);
            B.N += 10;
            B.Modify();
            Error('NONE');
        end;
        State.Verify('DB:RecordChanged Sorry, we just updated this page. Reopen it, and try again.|');
    end;

    [Test]
    procedure All_Get()
    begin
        AllRun(1, true, false);
    end;

    [Test]
    procedure All_FindFirst()
    begin
        AllRun(2, true, false);
    end;

    [Test]
    procedure All_FindSet()
    begin
        AllRun(3, true, false);
    end;

    [Test]
    procedure All_FindSet_Next()
    begin
        AllRun(4, true, false);
    end;

    [Test]
    procedure All_Get_Next()
    begin
        AllRun(5, true, false);
    end;

    [Test]
    procedure All_CopyOfGet()
    begin
        AllRun(6, true, false);
    end;

    [Test]
    procedure All_CopyOfFind()
    begin
        AllRun(7, true, false);
    end;

    [Test]
    procedure All_FindLast()
    begin
        AllRun(8, true, false);
    end;

    [Test]
    procedure All_Unfiltered_Get()
    begin
        AllRun(1, false, false);
    end;

    [Test]
    procedure All_Unfiltered_Find()
    begin
        AllRun(2, false, false);
    end;

    [Test]
    procedure All_True_Get()
    begin
        AllRun(1, true, true);
    end;

    [Test]
    procedure All_True_Find()
    begin
        AllRun(2, true, true);
    end;

    local procedure InPlace(Where: Text; ReadOnly: Boolean)
    var
        Other: Record "SWT Other";
        P: TestPage "SWT Page";
    begin
        State.Seed();
        State.Arm(Where, ReadOnly);
        asserterror
        begin
            case Where of
                'reportPre', 'reportGet':
                    Report.Run(Report::"SWT Triggers");
                'pageOpen':
                    P.OpenEdit();
                'pageAction':
                    begin
                        P.OpenEdit();
                        P.Go.Invoke();
                    end;
                'tableOnModify':
                    begin
                        Other.Get('A');
                        Other.N += 1;
                        Other.Modify(true);
                    end;
                'evBeforeModify':
                    begin
                        Other.Get('A');
                        Other.N += 1;
                        Other.Modify(false);
                    end;
                'evAfterInsert':
                    begin
                        Other.PK := 'Z';
                        Other.Insert(false);
                    end;
            end;
            if ReadOnly then begin
                State.AWrite('A');
                State.WriteHeld();
            end;
            Error('NONE');
        end;
    end;

    [Test]
    procedure ReportPre_Same()
    begin
        InPlace('reportPre', false);
        VerifyChanged('in-reportPre;');
    end;

    [Test]
    procedure ReportGet_Same()
    begin
        InPlace('reportGet', false);
        VerifyChanged('in-reportGet;');
    end;

    [Test]
    procedure PageOpen_Same()
    begin
        InPlace('pageOpen', false);
        VerifyChanged('in-pageOpen;');
    end;

    [Test]
    procedure PageAction_Same()
    begin
        InPlace('pageAction', false);
        State.Verify('TestWrapped:CSide ' + State.Changed() + '|in-pageAction;');
    end;

    [Test]
    procedure TableOnModify_Same()
    begin
        InPlace('tableOnModify', false);
        VerifyChanged('in-tableOnModify;');
    end;

    [Test]
    procedure EvBeforeModify_Same()
    begin
        InPlace('evBeforeModify', false);
        VerifyChanged('in-evBeforeModify;');
    end;

    [Test]
    procedure EvAfterInsert_Same()
    begin
        InPlace('evAfterInsert', false);
        VerifyChanged('in-evAfterInsert;');
    end;

    [Test]
    procedure ReportGet_ReadThere()
    begin
        InPlace('reportGet', true);
        VerifyChanged('in-reportGet;');
    end;

    [Test]
    procedure PageAction_ReadThere()
    begin
        InPlace('pageAction', true);
        VerifyChanged('in-pageAction;');
    end;

    [Test]
    procedure TableOnModify_ReadThere()
    begin
        InPlace('tableOnModify', true);
        VerifyChanged('in-tableOnModify;');
    end;

    [Test]
    procedure EvBeforeModify_ReadThere()
    begin
        InPlace('evBeforeModify', true);
        VerifyChanged('in-evBeforeModify;');
    end;

    local procedure Column(Id: Integer)
    begin
        State.Seed();
        asserterror
        begin
            Report.Run(Id);
            Error('NONE');
        end;
        State.Verify('ReportSourceExpression The SourceExpr for report control ''c'' is not valid. The following error occurred: ' + State.Changed() + '|');
    end;

    [Test]
    procedure Column_BareCall()
    begin
        Column(Report::"SWT Bare Column");
    end;

    [Test]
    procedure Column_Expression()
    begin
        Column(Report::"SWT Expr Column");
    end;
}
