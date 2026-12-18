// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: self-contained tables 74096, 74099, 74100, 74104 (RcLockTableWaitNs.al), table extensions 74097 and 74098 (on Customer), codeunits 74101 to 74103, table 74092 of RcLockTableWait.al, Probe Observer 69160
// Probe: written against BC 27.5, 28.5 and 29.0 (identical on all three) on a local BC (the default connection name cells of Table_Crm and Table_Crm_DefaultName: local BC 28.5, the other versions by the corpus CI); every literal asserted below is what that BC produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.LockTable and RecordRef.LockTable with the seven argument forms (), (true), (false), (true, true), (true, false), (false, true), (false, false), given as literals and as Boolean variables,
// on the tables a runner could treat apart: a normal table, a table in a namespace, a table with a table extension, a Base Application table (Customer, Currency) also with a table extension,
// a temporary variable, TableType = Temporary, TableType = CRM, platform tables (Integer, Date, Company), uncaught (asserterror), caught by Codeunit.Run (if not Run) and inside a TryFunction (nested and direct),
// outside and inside a write transaction.
// A row below holds seven tokens, one per argument form in the order above: ok = no error; wait = 'The request to lock the <table name> table with a Wait parameter of FALSE is not supported.' with code AL:LockTableBadParm.
// Measured: the forms (false), (true, true), (false, true), (false, false) give wait, () (true) and (true, false) give ok; literals and variables, Record and RecordRef, inside and outside a write transaction agree. The text carries the
// table name without its namespace. Table extensions, a Base Application table, and the platform tables Integer, Date and Company change nothing; so does TableType = Temporary (as a temporary variable does).
// Inside a TryFunction (called as `if F() then`): on a table that is not temporary EVERY form, also () and (true), raises the hard error with code TryFunctionWrite (its text names the call stack, so only the code is asserted);
// on a temporary table the try returns false for the wait forms, with the wait text (code Dialog). A TryFunction called as a statement runs its body as a plain call: () (true) (true, false) pass, the others raise wait.
// A table of TableType = CRM without a registered connection raises 'Table connection  for table type CRM must be registered ...' (code Argument) for every form including (). The gap between 'connection' and 'for' holds the session's default CRM connection name: after
// SetDefaultTableConnection(CRM, 'LtRcLwsConn') the text says 'Table connection LTRCLWSCONN for ...' (upper case, for Record and RecordRef), after
// SetDefaultTableConnection(CRM, '') the name is empty again. Another test of the same run can leave a default set (corpus CI showed P161CONN from
// TableConnectionDuplicateRegister.al), so Table_Crm clears it first. TableType = ExternalSQL, Exchange and MicrosoftGraph do not compile for Cloud (AL0447).
// Not asserted: Codeunit.Run inside a write transaction (raises a general 'An error occurred and the transaction is stopped' for every form, not LockTable's own behavior).
// BC versions: 27, 28, 29

using LtRcLws.Space;

table 74096 "LT RcLWS Ext"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

tableextension 74097 "LT RcLWS ExtX" extends "LT RcLWS Ext"
{
    fields
    {
        field(74096; Extra; Integer) { }
    }
}

tableextension 74098 "LT RcLWS CustX" extends Customer
{
    fields
    {
        field(74096; LtRcLwsExtra; Integer) { }
    }
}

table 74099 "LT RcLWS TempT"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; K; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 74100 "LT RcLWS Crm"
{
    DataClassification = SystemMetadata;
    TableType = CRM;

    fields
    {
        field(1; K; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}
codeunit 74101 "LT RcLWS Disp"
{
    procedure Lck(Kind: Integer; Arm: Integer; Vars: Boolean; ByRef: Boolean)
    begin
        if ByRef then begin
            LckRef(Kind, Arm, Vars);
            exit;
        end;
        case Kind of
            1: Rec1(Arm, Vars);
            2: Rec2(Arm, Vars);
            3: Rec3(Arm, Vars);
            4: Rec4(Arm, Vars);
            5: Rec5(Arm, Vars);
            6: Rec6(Arm, Vars);
            7: Rec7(Arm, Vars);
            8: Rec8(Arm, Vars);
            9: Rec9(Arm, Vars);
            10: Rec10(Arm, Vars);
            11: Rec11(Arm, Vars);
            12: Rec12(Arm, Vars);
        end;
    end;

    local procedure LckRef(Kind: Integer; Arm: Integer; Vars: Boolean)
    var
        R: RecordRef;
        W: Boolean;
        V: Boolean;
    begin
        case Kind of
            1: R.Open(74092, false);
            2: R.Open(74092, true);
            3: R.Open(74096, false);
            4: R.Open(74104, false);
            5: R.Open(74099, false);
            6: R.Open(18, false);
            7: R.Open(18, true);
            8: R.Open(4, false);
            9: R.Open(2000000026, false);
            10: R.Open(2000000007, false);
            11: R.Open(2000000006, false);
            12: R.Open(74100, false);
        end;
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec1(Arm: Integer; Vars: Boolean)
    var
        R: Record "LT RcLW Row";
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec2(Arm: Integer; Vars: Boolean)
    var
        R: Record "LT RcLW Row" temporary;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec3(Arm: Integer; Vars: Boolean)
    var
        R: Record "LT RcLWS Ext";
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec4(Arm: Integer; Vars: Boolean)
    var
        R: Record LtRcLws.Space."LT RcLWS Spaced";
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec5(Arm: Integer; Vars: Boolean)
    var
        R: Record "LT RcLWS TempT";
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec6(Arm: Integer; Vars: Boolean)
    var
        R: Record Customer;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec7(Arm: Integer; Vars: Boolean)
    var
        R: Record Customer temporary;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec8(Arm: Integer; Vars: Boolean)
    var
        R: Record Currency;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec9(Arm: Integer; Vars: Boolean)
    var
        R: Record Integer;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec10(Arm: Integer; Vars: Boolean)
    var
        R: Record Date;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec11(Arm: Integer; Vars: Boolean)
    var
        R: Record Company;
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    local procedure Rec12(Arm: Integer; Vars: Boolean)
    var
        R: Record "LT RcLWS Crm";
        W: Boolean;
        V: Boolean;
    begin
        case Arm of
            1: R.LockTable();
            2: if Vars then begin W := true; R.LockTable(W); end else R.LockTable(true);
            3: if Vars then begin W := false; R.LockTable(W); end else R.LockTable(false);
            4: if Vars then begin W := true; V := true; R.LockTable(W, V); end else R.LockTable(true, true);
            5: if Vars then begin W := true; V := false; R.LockTable(W, V); end else R.LockTable(true, false);
            6: if Vars then begin W := false; V := true; R.LockTable(W, V); end else R.LockTable(false, true);
            7: if Vars then begin W := false; V := false; R.LockTable(W, V); end else R.LockTable(false, false);
        end;
    end;

    [TryFunction]
    procedure DirectTryLiteral(Arm: Integer)
    var
        R: Record "LT RcLW Row";
    begin
        case Arm of
            1: R.LockTable();
            2: R.LockTable(true);
            3: R.LockTable(false);
            4: R.LockTable(true, true);
            5: R.LockTable(true, false);
            6: R.LockTable(false, true);
            7: R.LockTable(false, false);
        end;
    end;

    [TryFunction]
    procedure DirectTryRef(Arm: Integer)
    var
        RR: RecordRef;
    begin
        RR.Open(74092);
        case Arm of
            1: RR.LockTable();
            2: RR.LockTable(true);
            3: RR.LockTable(false);
            4: RR.LockTable(true, true);
            5: RR.LockTable(true, false);
            6: RR.LockTable(false, true);
            7: RR.LockTable(false, false);
        end;
    end;
}

codeunit 74102 "LT RcLWS Runner"
{
    trigger OnRun()
    var
        D: Codeunit "LT RcLWS Disp";
    begin
        D.Lck(Kind, Arm, Vars, ByRef);
    end;

    procedure SetAll(NewKind: Integer; NewArm: Integer; NewVars: Boolean; NewByRef: Boolean)
    begin
        Kind := NewKind;
        Arm := NewArm;
        Vars := NewVars;
        ByRef := NewByRef;
    end;

    var
        Kind: Integer;
        Arm: Integer;
        Vars: Boolean;
        ByRef: Boolean;
}

codeunit 74103 "LT RcLWS Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Catch: 1 asserterror, 2 Codeunit.Run, 3 TryFunction around the call.
    local procedure Row(Kind: Integer; TableName: Text; Vars: Boolean; ByRef: Boolean; Catch: Integer; Inside: Boolean): Text
    var
        Arm: Integer;
        Result: Text;
    begin
        for Arm := 1 to 7 do begin
            if Arm > 1 then
                Result += ';';
            Result += Token(Outcome(Kind, Arm, Vars, ByRef, Catch, Inside), TableName);
        end;
        exit(Result);
    end;

    local procedure Outcome(Kind: Integer; Arm: Integer; Vars: Boolean; ByRef: Boolean; Catch: Integer; Inside: Boolean): Text
    var
        D: Codeunit "LT RcLWS Disp";
        Runner: Codeunit "LT RcLWS Runner";
        Norm: Record "LT RcLW Row";
        Ok: Boolean;
    begin
        ClearLastError();
        if Inside then begin
            Norm.DeleteAll();
            Norm.K := 1;
            Norm.Insert();
        end;
        case Catch of
            1:
                asserterror begin
                    D.Lck(Kind, Arm, Vars, ByRef);
                    Error('OKMARK');
                end;
            2:
                begin
                    Runner.SetAll(Kind, Arm, Vars, ByRef);
                    asserterror begin
                        Ok := Runner.Run();
                        if Ok then
                            Error('OKMARK');
                        Error('RUNFALSE: ' + GetLastErrorText() + ' / ' + GetLastErrorCode());
                    end;
                end;
            3:
                asserterror begin
                    Ok := TryLck(D, Kind, Arm, Vars, ByRef);
                    if Ok then
                        Error('OKMARK');
                    Error('TRYFALSE: ' + GetLastErrorText());
                end;
        end;
        exit(Captured());
    end;

    local procedure Captured(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        if StrPos(T, 'OKMARK') = 1 then
            exit('ok');
        exit(T);
    end;

    [TryFunction]
    local procedure TryLck(D: Codeunit "LT RcLWS Disp"; Kind: Integer; Arm: Integer; Vars: Boolean; ByRef: Boolean)
    begin
        D.Lck(Kind, Arm, Vars, ByRef);
    end;

    local procedure Token(Full: Text; TableName: Text): Text
    var
        Wait: Text;
    begin
        Wait := 'The request to lock the ' + TableName + ' table with a Wait parameter of FALSE is not supported.';
        if Full = 'ok' then
            exit('ok');
        if Full = Wait + ' | AL:LockTableBadParm' then
            exit('wait');
        if Full = 'TRYFALSE: ' + Wait + ' | Dialog' then
            exit('tryfalse-wait');
        if Full = 'RUNFALSE: ' + Wait + ' / AL:LockTableBadParm | Dialog' then
            exit('runfalse-wait');
        if Full.Contains('for table type CRM must be registered') then begin
            if Full.StartsWith('RUNFALSE') then
                exit('crm-run');
            if Full.StartsWith('TRYFALSE') then
                exit('crm-try');
            exit('crm');
        end;
        if Full.EndsWith('| TryFunctionWrite') then
            exit('tryfunctionwrite');
        if Full.StartsWith('TRYSTMT: ') then
            exit('stmt-ok');
        exit(Full);
    end;

    [Test]
    procedure Table_Norm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(1, 'LT RcLW Row', false, false, 1, false));
        Observer.Observe('rec run', Row(1, 'LT RcLW Row', false, false, 2, false));
        Observer.Observe('rec try', Row(1, 'LT RcLW Row', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(1, 'LT RcLW Row', false, false, 1, true));
        Observer.Observe('ref assert', Row(1, 'LT RcLW Row', false, true, 1, false));
        Observer.Observe('ref run', Row(1, 'LT RcLW Row', false, true, 2, false));
        Observer.Observe('ref try', Row(1, 'LT RcLW Row', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(1, 'LT RcLW Row', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_NormTempVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(2, 'LT RcLW Row', false, false, 1, false));
        Observer.Observe('rec run', Row(2, 'LT RcLW Row', false, false, 2, false));
        Observer.Observe('rec try', Row(2, 'LT RcLW Row', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(2, 'LT RcLW Row', false, false, 1, true));
        Observer.Observe('ref assert', Row(2, 'LT RcLW Row', false, true, 1, false));
        Observer.Observe('ref run', Row(2, 'LT RcLW Row', false, true, 2, false));
        Observer.Observe('ref try', Row(2, 'LT RcLW Row', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(2, 'LT RcLW Row', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'ok;ok;tryfalse-wait;tryfalse-wait;ok;tryfalse-wait;tryfalse-wait');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'ok;ok;tryfalse-wait;tryfalse-wait;ok;tryfalse-wait;tryfalse-wait');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(3, 'LT RcLWS Ext', false, false, 1, false));
        Observer.Observe('rec run', Row(3, 'LT RcLWS Ext', false, false, 2, false));
        Observer.Observe('rec try', Row(3, 'LT RcLWS Ext', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(3, 'LT RcLWS Ext', false, false, 1, true));
        Observer.Observe('ref assert', Row(3, 'LT RcLWS Ext', false, true, 1, false));
        Observer.Observe('ref run', Row(3, 'LT RcLWS Ext', false, true, 2, false));
        Observer.Observe('ref try', Row(3, 'LT RcLWS Ext', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(3, 'LT RcLWS Ext', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Spaced()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(4, 'LT RcLWS Spaced', false, false, 1, false));
        Observer.Observe('rec run', Row(4, 'LT RcLWS Spaced', false, false, 2, false));
        Observer.Observe('rec try', Row(4, 'LT RcLWS Spaced', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(4, 'LT RcLWS Spaced', false, false, 1, true));
        Observer.Observe('ref assert', Row(4, 'LT RcLWS Spaced', false, true, 1, false));
        Observer.Observe('ref run', Row(4, 'LT RcLWS Spaced', false, true, 2, false));
        Observer.Observe('ref try', Row(4, 'LT RcLWS Spaced', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(4, 'LT RcLWS Spaced', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_TempType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(5, 'LT RcLWS TempT', false, false, 1, false));
        Observer.Observe('rec run', Row(5, 'LT RcLWS TempT', false, false, 2, false));
        Observer.Observe('rec try', Row(5, 'LT RcLWS TempT', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(5, 'LT RcLWS TempT', false, false, 1, true));
        Observer.Observe('ref assert', Row(5, 'LT RcLWS TempT', false, true, 1, false));
        Observer.Observe('ref run', Row(5, 'LT RcLWS TempT', false, true, 2, false));
        Observer.Observe('ref try', Row(5, 'LT RcLWS TempT', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(5, 'LT RcLWS TempT', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'ok;ok;tryfalse-wait;tryfalse-wait;ok;tryfalse-wait;tryfalse-wait');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'ok;ok;tryfalse-wait;tryfalse-wait;ok;tryfalse-wait;tryfalse-wait');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Cust()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(6, 'Customer', false, false, 1, false));
        Observer.Observe('rec run', Row(6, 'Customer', false, false, 2, false));
        Observer.Observe('rec try', Row(6, 'Customer', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(6, 'Customer', false, false, 1, true));
        Observer.Observe('ref assert', Row(6, 'Customer', false, true, 1, false));
        Observer.Observe('ref run', Row(6, 'Customer', false, true, 2, false));
        Observer.Observe('ref try', Row(6, 'Customer', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(6, 'Customer', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_CustTempVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(7, 'Customer', false, false, 1, false));
        Observer.Observe('rec run', Row(7, 'Customer', false, false, 2, false));
        Observer.Observe('rec try', Row(7, 'Customer', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(7, 'Customer', false, false, 1, true));
        Observer.Observe('ref assert', Row(7, 'Customer', false, true, 1, false));
        Observer.Observe('ref run', Row(7, 'Customer', false, true, 2, false));
        Observer.Observe('ref try', Row(7, 'Customer', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(7, 'Customer', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'ok;ok;tryfalse-wait;tryfalse-wait;ok;tryfalse-wait;tryfalse-wait');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'ok;ok;tryfalse-wait;tryfalse-wait;ok;tryfalse-wait;tryfalse-wait');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Currency()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(8, 'Currency', false, false, 1, false));
        Observer.Observe('rec run', Row(8, 'Currency', false, false, 2, false));
        Observer.Observe('rec try', Row(8, 'Currency', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(8, 'Currency', false, false, 1, true));
        Observer.Observe('ref assert', Row(8, 'Currency', false, true, 1, false));
        Observer.Observe('ref run', Row(8, 'Currency', false, true, 2, false));
        Observer.Observe('ref try', Row(8, 'Currency', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(8, 'Currency', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Integer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(9, 'Integer', false, false, 1, false));
        Observer.Observe('rec run', Row(9, 'Integer', false, false, 2, false));
        Observer.Observe('rec try', Row(9, 'Integer', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(9, 'Integer', false, false, 1, true));
        Observer.Observe('ref assert', Row(9, 'Integer', false, true, 1, false));
        Observer.Observe('ref run', Row(9, 'Integer', false, true, 2, false));
        Observer.Observe('ref try', Row(9, 'Integer', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(9, 'Integer', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(10, 'Date', false, false, 1, false));
        Observer.Observe('rec run', Row(10, 'Date', false, false, 2, false));
        Observer.Observe('rec try', Row(10, 'Date', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(10, 'Date', false, false, 1, true));
        Observer.Observe('ref assert', Row(10, 'Date', false, true, 1, false));
        Observer.Observe('ref run', Row(10, 'Date', false, true, 2, false));
        Observer.Observe('ref try', Row(10, 'Date', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(10, 'Date', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Company()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec assert', Row(11, 'Company', false, false, 1, false));
        Observer.Observe('rec run', Row(11, 'Company', false, false, 2, false));
        Observer.Observe('rec try', Row(11, 'Company', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(11, 'Company', false, false, 1, true));
        Observer.Observe('ref assert', Row(11, 'Company', false, true, 1, false));
        Observer.Observe('ref run', Row(11, 'Company', false, true, 2, false));
        Observer.Observe('ref try', Row(11, 'Company', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(11, 'Company', false, true, 1, true));
        Observer.Expect('rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('rec txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('ref txn assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Table_Crm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // The text names the session's default CRM connection; another test of the same run may have set one. Clear it first.
        Observer.Observe('reset default', TrySetDefault(''));
        Observer.Observe('rec assert', Row(12, 'LT RcLWS Crm', false, false, 1, false));
        Observer.Observe('rec run', Row(12, 'LT RcLWS Crm', false, false, 2, false));
        Observer.Observe('rec try', Row(12, 'LT RcLWS Crm', false, false, 3, false));
        Observer.Observe('rec txn assert', Row(12, 'LT RcLWS Crm', false, false, 1, true));
        Observer.Observe('ref assert', Row(12, 'LT RcLWS Crm', false, true, 1, false));
        Observer.Observe('ref run', Row(12, 'LT RcLWS Crm', false, true, 2, false));
        Observer.Observe('ref try', Row(12, 'LT RcLWS Crm', false, true, 3, false));
        Observer.Observe('ref txn assert', Row(12, 'LT RcLWS Crm', false, true, 1, true));
        Observer.Observe('crm text', Outcome(12, 1, false, false, 1, false));
        Observer.Expect('reset default', 'ok');
        Observer.Expect('rec assert', 'crm;crm;crm;crm;crm;crm;crm');
        Observer.Expect('rec run', 'crm-run;crm-run;crm-run;crm-run;crm-run;crm-run;crm-run');
        Observer.Expect('rec try', 'crm-try;crm-try;crm-try;crm-try;crm-try;crm-try;crm-try');
        Observer.Expect('rec txn assert', 'crm;crm;crm;crm;crm;crm;crm');
        Observer.Expect('ref assert', 'crm;crm;crm;crm;crm;crm;crm');
        Observer.Expect('ref run', 'crm-run;crm-run;crm-run;crm-run;crm-run;crm-run;crm-run');
        Observer.Expect('ref try', 'crm-try;crm-try;crm-try;crm-try;crm-try;crm-try;crm-try');
        Observer.Expect('ref txn assert', 'crm;crm;crm;crm;crm;crm;crm');
        Observer.Expect('crm text', 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used. | Argument');
        Observer.Verify();
    end;

    // The same LockTable call after SetDefaultTableConnection names a connection that is not registered.
    [Test]
    procedure Table_Crm_DefaultName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('set default', TrySetDefault('LtRcLwsConn'));
        Observer.Observe('crm text', Outcome(12, 1, false, false, 1, false));
        Observer.Observe('ref crm text', Outcome(12, 1, false, true, 1, false));
        Observer.Observe('reset default', TrySetDefault(''));
        Observer.Observe('crm text after reset', Outcome(12, 1, false, false, 1, false));
        Observer.Expect('set default', 'ok');
        Observer.Expect('crm text', 'Table connection LTRCLWSCONN for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used. | Argument');
        Observer.Expect('ref crm text', 'Table connection LTRCLWSCONN for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used. | Argument');
        Observer.Expect('reset default', 'ok');
        Observer.Expect('crm text after reset', 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used. | Argument');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetDefaultInner(Name: Text)
    begin
        Database.SetDefaultTableConnection(TableConnectionType::CRM, Name);
    end;

    local procedure TrySetDefault(Name: Text): Text
    begin
        ClearLastError();
        if TrySetDefaultInner(Name) then
            exit('ok');
        exit(GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    // The argument forms given as Boolean variables.
    [Test]
    procedure Variables_Norm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Norm rec assert', Row(1, 'LT RcLW Row', true, false, 1, false));
        Observer.Observe('Norm rec run', Row(1, 'LT RcLW Row', true, false, 2, false));
        Observer.Observe('Norm rec try', Row(1, 'LT RcLW Row', true, false, 3, false));
        Observer.Observe('Norm ref assert', Row(1, 'LT RcLW Row', true, true, 1, false));
        Observer.Observe('Norm ref run', Row(1, 'LT RcLW Row', true, true, 2, false));
        Observer.Observe('Norm ref try', Row(1, 'LT RcLW Row', true, true, 3, false));
        Observer.Expect('Norm rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Norm rec run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('Norm rec try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('Norm ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Norm ref run', 'ok;ok;runfalse-wait;runfalse-wait;ok;runfalse-wait;runfalse-wait');
        Observer.Expect('Norm ref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Verify();
    end;

    // Variables on a table in a namespace and on a Base Application table.
    [Test]
    procedure Variables_Namespace_Customer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Spaced rec assert', Row(4, 'LT RcLWS Spaced', true, false, 1, false));
        Observer.Observe('Spaced ref assert', Row(4, 'LT RcLWS Spaced', true, true, 1, false));
        Observer.Observe('Cust rec assert', Row(6, 'Customer', true, false, 1, false));
        Observer.Observe('Cust ref assert', Row(6, 'Customer', true, true, 1, false));
        Observer.Observe('Norm rec assert', Row(1, 'LT RcLW Row', true, false, 1, false));
        Observer.Observe('Norm ref assert', Row(1, 'LT RcLW Row', true, true, 1, false));
        Observer.Expect('Spaced rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Spaced ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Cust rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Cust ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Norm rec assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Expect('Norm ref assert', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    [Test]
    procedure Variables_InsideWriteTransaction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('norm rec assert txn', Row(1, 'LT RcLW Row', true, false, 1, true));
        Observer.Expect('norm rec assert txn', 'ok;ok;wait;wait;ok;wait;wait');
        Observer.Verify();
    end;

    // A TryFunction that contains the call itself (used in if) and one called as a statement.
    [Test]
    procedure Direct_TryFunction_Forms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('direct literal try', DirectRow(1));
        Observer.Observe('direct recordref try', DirectRow(2));
        Observer.Observe('direct as statement', DirectRow(3));
        Observer.Expect('direct literal try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('direct recordref try', 'tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite;tryfunctionwrite');
        Observer.Expect('direct as statement', 'stmt-ok;stmt-ok;wait;wait;stmt-ok;wait;wait');
        Observer.Verify();
    end;

    local procedure DirectRow(Mode: Integer): Text
    var
        D: Codeunit "LT RcLWS Disp";
        Arm: Integer;
        Result: Text;
        Ok: Boolean;
    begin
        for Arm := 1 to 7 do begin
            if Arm > 1 then
                Result += ';';
            ClearLastError();
            case Mode of
                1:
                    asserterror begin
                        Ok := D.DirectTryLiteral(Arm);
                        if Ok then
                            Error('OKMARK');
                        Error('TRYFALSE: ' + GetLastErrorText());
                    end;
                2:
                    asserterror begin
                        Ok := D.DirectTryRef(Arm);
                        if Ok then
                            Error('OKMARK');
                        Error('TRYFALSE: ' + GetLastErrorText());
                    end;
                3:
                    asserterror begin
                        D.DirectTryLiteral(Arm);
                        Error('TRYSTMT: ' + GetLastErrorText());
                    end;
            end;
            Result += Token(Captured(), 'LT RcLW Row');
        end;
        exit(Result);
    end;
}
