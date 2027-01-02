// Probe: Clear of a CRM record that was never used, without a table connection. The shape was reported in AL Runner issue 12208.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clear-joker-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); own codeunits 59337 (holds a global record) and 59339
// Each cell runs its statement with fresh local variables in four states of the CRM table connection: N none registered, R the test
//   connection '@@test@@' registered but not the default, U registered as default and unregistered again, C registered and default.
//   The reading per state is "ran", or the statement that raised: "<step>:noconn" for the connection error (code Argument).
// MEASURED on BC 28.5 and 29.0 with a standalone app before this pull request: every expected reading here.
// BC versions: 27, 28, 29 by CI

// local object: a codeunit that holds a CRM record in a global.
codeunit 59337 "REC CrmClear Holder"
{
    var
        Held: Record "ALT CRM Entity";

    procedure ClearIt()
    begin
        Clear(Held);
    end;

    procedure ClearAllIt()
    begin
        ClearAll();
    end;

    procedure ReadName()
    begin
        if Held.Name = '' then;
    end;
}

codeunit 59339 "REC CrmClear Unused Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Step: Text;

    [Test]
    procedure C01_Clear_Runs()
    // CLAIM: Clear of a fresh record runs without a connection.
    begin
        Check(1, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C02_ClearInVarProcedure_Runs()
    // CLAIM: the same in a procedure that takes the record as a var parameter.
    begin
        Check(2, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C03_ClearThenNullGuidExit_Runs()
    // CLAIM: a procedure that clears its var record and leaves on a null Guid runs.
    begin
        Check(3, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C04_ClearTwice_Runs()
    // CLAIM: a second Clear runs too.
    begin
        Check(4, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C05_ClearArray_Runs()
    // CLAIM: Clear of an array of records runs.
    begin
        Check(5, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C06_ClearArrayElement_Runs()
    // CLAIM: Clear of one array element runs.
    begin
        Check(6, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C07_ClearThenFieldRead_RaisesAtTheRead()
    // CLAIM: Clear does not open the record: the field read after it raises.
    begin
        Check(7, 'N=read:noconn; R=read:noconn; U=read:noconn; C=ran');
    end;

    [Test]
    procedure C08_ClearThenInit_RaisesAtInit()
    // CLAIM: Init after Clear raises.
    begin
        Check(8, 'N=init:noconn; R=init:noconn; U=init:noconn; C=ran');
    end;

    [Test]
    procedure C09_Init_Raises()
    // CLAIM: Init of a fresh record raises.
    begin
        Check(9, 'N=init:noconn; R=init:noconn; U=init:noconn; C=ran');
    end;

    [Test]
    procedure C10_Reset_Raises()
    // CLAIM: Reset of a fresh record raises.
    begin
        Check(10, 'N=reset:noconn; R=reset:noconn; U=reset:noconn; C=ran');
    end;

    [Test]
    procedure C11_Assign_Raises()
    // CLAIM: assignment from a fresh record raises.
    begin
        Check(11, 'N=assign:noconn; R=assign:noconn; U=assign:noconn; C=ran');
    end;

    [Test]
    procedure C12_Copy_Raises()
    // CLAIM: Copy of a fresh record raises.
    begin
        Check(12, 'N=copy:noconn; R=copy:noconn; U=copy:noconn; C=ran');
    end;

    [Test]
    procedure C13_IsEmpty_Raises()
    // CLAIM: IsEmpty raises.
    begin
        Check(13, 'N=isempty:noconn; R=isempty:noconn; U=isempty:noconn; C=ran');
    end;

    [Test]
    procedure C14_Count_Raises()
    // CLAIM: Count raises.
    begin
        Check(14, 'N=count:noconn; R=count:noconn; U=count:noconn; C=ran');
    end;

    [Test]
    procedure C15_ClearAllWithLocalRecordDeclared_Runs()
    // CLAIM: ClearAll in a codeunit whose running procedure declares the record runs.
    begin
        Check(15, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C16_VarParameterOnly_Runs()
    // CLAIM: handing the record to a var parameter runs.
    begin
        Check(16, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C17_ClearElementOfTwoDimensionalArray_Runs()
    // CLAIM: Clear of one element of a two-dimensional array runs.
    begin
        Check(17, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C18_ClearRowOfTwoDimensionalArray_Runs()
    // CLAIM: Clear of a row of a two-dimensional array runs.
    begin
        Check(18, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C19_ClearTwoDimensionalArray_Runs()
    // CLAIM: Clear of a two-dimensional array runs.
    begin
        Check(19, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C20_ClearGlobalOfCodeunit_Runs()
    // CLAIM: Clear of a fresh global record of a codeunit runs.
    begin
        Check(20, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C21_ClearAllThenReadGlobal_RaisesAtTheRead()
    // CLAIM: ClearAll does not open a global record: the read after it raises.
    begin
        Check(21, 'N=read:noconn; R=read:noconn; U=read:noconn; C=ran');
    end;

    [Test]
    procedure C22_ClearTemporaryThenRead_Runs()
    // CLAIM: a temporary record needs no connection.
    begin
        Check(22, 'N=ran; R=ran; U=ran; C=ran');
    end;

    [Test]
    procedure C23_ClearThenTemporaryCopies_Raises()
    // CLAIM: a temporary record that copies from the cleared record raises.
    begin
        Check(23, 'N=copy:noconn; R=copy:noconn; U=copy:noconn; C=ran');
    end;

    [Test]
    procedure C24_ClearThenByValue_Raises()
    // CLAIM: handing the cleared record to a by-value parameter raises.
    begin
        Check(24, 'N=byvalue:noconn; R=byvalue:noconn; U=byvalue:noconn; C=ran');
    end;

    [Test]
    procedure C25_ClearThenTableCaption_Raises()
    // CLAIM: TableCaption after Clear raises.
    begin
        Check(25, 'N=caption:noconn; R=caption:noconn; U=caption:noconn; C=ran');
    end;

    [Test]
    procedure C26_ClearFieldOfFreshRecord_Raises()
    // CLAIM: Clear of a field of a fresh record raises.
    begin
        Check(26, 'N=clearfield:noconn; R=clearfield:noconn; U=clearfield:noconn; C=ran');
    end;

    [Test]
    procedure C27_ClearThenConnectUseDisconnectUse_Runs()
    // CLAIM: a record cleared without a connection, then used with one, is open: it is read after the connection is unregistered.
    var
        Observer: Codeunit "Probe Observer";
        Reading: Text;
    begin
        Cleanup();
        Step := 'start';
        asserterror begin
            UseAfterClear();
            Error('cell done');
        end;
        Reading := Outcome();
        Cleanup();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'ran');
        Observer.Verify();
    end;

    local procedure UseAfterClear()
    var
        A: Record "ALT CRM Entity";
    begin
        Step := 'clear';
        Clear(A);
        Register(true);
        Step := 'clear connected';
        Clear(A);
        Step := 'write';
        A.Name := 'x';
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCCU');
        Step := 'read';
        if A.Name = '' then;
    end;

    local procedure Check(Statement: Integer; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
        Actual: Text;
    begin
        Actual := 'N=' + Cell(Statement, 'N') + '; R=' + Cell(Statement, 'R') + '; U=' + Cell(Statement, 'U') + '; C=' + Cell(Statement, 'C');
        Observer.Observe('reading', Actual);
        Observer.Expect('reading', Expected);
        Observer.Verify();
    end;

    local procedure Cell(Statement: Integer; State: Text) Reading: Text
    begin
        Cleanup();
        case State of
            'R':
                Register(false);
            'U':
                begin
                    Register(true);
                    UnregisterTableConnection(TableConnectionType::CRM, 'LTCCU');
                end;
            'C':
                Register(true);
        end;
        Step := 'start';
        asserterror begin
            Act(Statement);
            Error('cell done');
        end;
        Reading := Outcome();
        Cleanup();
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('ran');
        if (GetLastErrorCode() = 'Argument') and (GetLastErrorText() = 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.') then
            exit(Step + ':noconn');
        exit(Step + ':' + GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    local procedure Register(MakeDefault: Boolean)
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCCU', '@@test@@');
        if MakeDefault then
            SetDefaultTableConnection(TableConnectionType::CRM, 'LTCCU');
    end;

    local procedure Cleanup()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCCU') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTCCU');
    end;

    local procedure Act(Statement: Integer)
    var
        Holder: Codeunit "REC CrmClear Holder";
        A: Record "ALT CRM Entity";
        B: Record "ALT CRM Entity";
        Temp: Record "ALT CRM Entity" temporary;
        Arr: array[2] of Record "ALT CRM Entity";
        Arr2D: array[2, 2] of Record "ALT CRM Entity";
        NullId: Guid;
        Number: Integer;
        Caption: Text;
    begin
        Step := 'clear';
        case Statement of
            1:
                Clear(A);
            2:
                ClearByVar(A);
            3:
                if GetEntity(NullId, A) then
                    Error('unexpected');
            4:
                begin
                    Clear(A);
                    Clear(A);
                end;
            5:
                Clear(Arr);
            6:
                Clear(Arr[1]);
            7:
                begin
                    Clear(A);
                    Step := 'read';
                    if A.Name = '' then;
                end;
            8:
                begin
                    Clear(A);
                    Step := 'init';
                    A.Init();
                end;
            9:
                begin
                    Step := 'init';
                    A.Init();
                end;
            10:
                begin
                    Step := 'reset';
                    A.Reset();
                end;
            11:
                begin
                    Step := 'assign';
                    A := B;
                end;
            12:
                begin
                    Step := 'copy';
                    A.Copy(B);
                end;
            13:
                begin
                    Step := 'isempty';
                    if A.IsEmpty() then;
                end;
            14:
                begin
                    Step := 'count';
                    Number := A.Count();
                end;
            15:
                begin
                    Step := 'clearall';
                    ClearAll();
                end;
            16:
                TakeByVar(A);
            17:
                Clear(Arr2D[1, 1]);
            18:
                Clear(Arr2D[1]);
            19:
                Clear(Arr2D);
            20:
                Holder.ClearIt();
            21:
                begin
                    Step := 'clearall';
                    Holder.ClearAllIt();
                    Step := 'read';
                    Holder.ReadName();
                end;
            22:
                begin
                    Clear(Temp);
                    Step := 'read';
                    if Temp.Name = '' then;
                end;
            23:
                begin
                    Clear(A);
                    Step := 'copy';
                    Temp.Copy(A);
                end;
            24:
                begin
                    Clear(A);
                    Step := 'byvalue';
                    TakeByValue(A);
                end;
            25:
                begin
                    Clear(A);
                    Step := 'caption';
                    Caption := A.TableCaption();
                end;
            26:
                begin
                    Step := 'clearfield';
                    Clear(A.Name);
                end;
        end;
    end;

    local procedure ClearByVar(var Entity: Record "ALT CRM Entity")
    begin
        Clear(Entity);
    end;

    local procedure TakeByVar(var Entity: Record "ALT CRM Entity")
    begin
    end;

    local procedure TakeByValue(Entity: Record "ALT CRM Entity")
    begin
    end;

    local procedure GetEntity(Id: Guid; var Entity: Record "ALT CRM Entity"): Boolean
    begin
        Clear(Entity);
        if IsNullGuid(Id) then
            exit(false);
        exit(true);
    end;
}
