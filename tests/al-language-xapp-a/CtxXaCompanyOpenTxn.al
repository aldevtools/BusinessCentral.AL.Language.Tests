// Dependency-app half of tests/al-language/events/company-open-transactions.
// Silent unless armed: every company open of every session runs these subscribers. Each one only asks ReadPermission() and Get() on "LT CTX Arm",
// which is empty except between the arming Commit of a cell and the session that cell starts. That session takes the row, deletes it and commits.
// Unarmed, nothing is written, locked, set or committed, and the program dictionary stays empty, so every subscriber returns.
table 86690 "LT CTX Arm"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; AO; Text[250]) { }
        field(3; BO; Text[250]) { }
        field(4; AC; Text[250]) { }
        field(5; BC; Text[250]) { }
        field(6; Child; Text[250]) { }
        field(7; AL; Text[250]) { }
        field(8; BL; Text[250]) { }
        field(9; AI; Text[250]) { }
        field(10; BI; Text[250]) { }
    }
    keys { key(K; PK) { } }
}

table 86691 "LT CTX Lock"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

table 86692 "LT CTX Insert"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

table 86693 "LT CTX Read"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Integer) { }
        field(2; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("LT CTX Lock"); }
    }
    keys { key(K; PK) { } }
}

table 86694 "LT CTX None"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

table 86695 "LT CTX Result"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Code[20]) { }
        field(2; Val; Text[2048]) { }
    }
    keys { key(K; PK) { } }
}

// Company-open first-read table 1 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99515 "LT CTX First 1"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 2 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99516 "LT CTX First 2"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 3 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99517 "LT CTX First 3"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 4 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99518 "LT CTX First 4"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 5 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99519 "LT CTX First 5"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 6 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99520 "LT CTX First 6"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 7 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99521 "LT CTX First 7"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

// Company-open first-read table 8 of "LT CTX First Find Tests" (99998): only that codeunit reads it.
table 99522 "LT CTX First 8"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

codeunit 86690 "LT CTX XA State"
{
    InherentPermissions = X;
    InherentEntitlements = X;
    SingleInstance = true;

    var
        Prg: Dictionary of [Text, Text];
        Loaded: Boolean;
        LogV: Text;

    // One-shot: takes the armed cell, removes it and commits, so that the cell starts from a clean transaction.
    procedure Load()
    var
        Cfg: Record "LT CTX Arm";
        R: Record "LT CTX Result";
    begin
        if Loaded then
            exit;
        Loaded := true;
        if not Cfg.ReadPermission() then
            exit;
        if not Cfg.Get() then
            exit;
        Prg.Add('A.OPEN', Cfg.AO);
        Prg.Add('B.OPEN', Cfg.BO);
        Prg.Add('A.COMPL', Cfg.AC);
        Prg.Add('B.COMPL', Cfg.BC);
        Prg.Add('A.LOGIN', Cfg.AL);
        Prg.Add('B.LOGIN', Cfg.BL);
        Prg.Add('A.INIT', Cfg.AI);
        Prg.Add('B.INIT', Cfg.BI);
        Cfg.Delete();
        R.PK := 'CHILDPRG';
        R.Val := Cfg.Child;
        R.Insert();
        Commit();
    end;

    local procedure ChildProgram(): Text
    var
        R: Record "LT CTX Result";
    begin
        if R.Get('CHILDPRG') then
            exit(R.Val);
    end;

    procedure Log(): Text
    begin
        exit(LogV);
    end;

    procedure Run(Who: Text; Ev: Text)
    var
        P: Text;
    begin
        Load();
        if not Prg.Get(Who + '.' + Ev, P) then
            exit;
        Exec(Who + '.' + Ev, P);
    end;

    procedure RunChild()
    var
        R: Record "LT CTX Result";
        P: Text;
    begin
        P := ChildProgram();
        LogV := '';
        Exec('CHILD', P);
        Commit();
        if TrySet('TXN') then;
        R.PK := 'CHILD';
        R.Val := CopyStr(LogV, 1, 2048);
        R.Insert();
    end;

    procedure Flush()
    var
        R: Record "LT CTX Result";
    begin
        LogV += 'RUN: T=' + Format(CurrentTransactionType) + ' W=' + Format(Database.IsInWriteTransaction(), 0, 9);
        Commit();
        if TrySet('TXN') then;
        R.PK := 'RES';
        R.Val := CopyStr(LogV, 1, 2048);
        R.Insert();
    end;

    local procedure Exec(Tag: Text; P: Text)
    var
        Ins: Record "LT CTX Insert";
        Op: Text;
        Res: Text;
    begin
        if P = '' then
            exit;
        LogV += Tag + ':';
        foreach Op in P.Split(',') do begin
            Res := '';
            if Op.StartsWith('PL:') then
                LockCacheTable(Op);
            case Op of
                'INSERT':
                    begin
                        Ins.PK := SessionId();
                        Ins.Insert();
                        Res := 'done';
                    end;
                'TXUX':
                    begin
                        CurrentTransactionType(TransactionType::Update);
                        Res := 'ok';
                    end;
                'SLEEP':
                    Sleep(3000);
                'COMMIT':
                    Commit();
                else
                    if not TryOp(Op, Res) then begin
                        Res := 'E:' + GetLastErrorCode();
                        if GetLastErrorCode() <> 'DB:CannotChangeTransactionType' then
                            Res += ' ' + CopyStr(GetLastErrorText(), 1, 80);
                        ClearLastError();
                    end;
            end;
            LogV += ' ' + Op + '=' + Res;
        end;
        LogV += '; ';
    end;

    local procedure LockCacheTable(Op: Text)
    var
        CacheOps: Codeunit "LT CTX XA Cache Ops";
        N: Integer;
    begin
        Evaluate(N, Op.Substring(4));
        CacheOps.LockLate(N);
        CacheOps.WriteLate(N);
    end;

    [TryFunction]
    local procedure TrySet(Op: Text)
    begin
        case Op of
            'TXN':
                CurrentTransactionType(TransactionType::UpdateNoLocks);
            'TXU':
                CurrentTransactionType(TransactionType::Update);
            'TXS':
                CurrentTransactionType(TransactionType::Snapshot);
            'TXB':
                CurrentTransactionType(TransactionType::Browse);
            'TXR':
                CurrentTransactionType(TransactionType::Report);
        end;
    end;

    [TryFunction]
    local procedure TryOp(Op: Text; var Res: Text)
    var
        Lck: Record "LT CTX Lock";
        Ins: Record "LT CTX Insert";
        Rd: Record "LT CTX Read";
        Tmp: Record "LT CTX Read" temporary;
        R: Record "LT CTX Result";
        CacheOps: Codeunit "LT CTX XA Cache Ops";
        RR: RecordRef;
        Id: Integer;
    begin
        case true of
            Op.StartsWith('PE:'):
                begin
                    Evaluate(Id, Op.Substring(4));
                    CacheOps.Early(Id, Res);
                end;
            Op.StartsWith('PL:'), Op.StartsWith('PG:'):
                begin
                    Evaluate(Id, Op.Substring(4));
                    CacheOps.Later(Id, Res);
                end;
            Op = 'T':
                Res := Format(CurrentTransactionType);
            Op = 'W':
                Res := Format(Database.IsInWriteTransaction(), 0, 9);
            Op in ['TXN', 'TXU', 'TXS', 'TXB', 'TXR']:
                begin
                    TrySet(Op);
                    Res := 'ok';
                end;
            Op = 'LOCKTABLE':
                Lck.LockTable();
            Op = 'F:LOCKTABLE':
                begin
                    RR.Open(Database::"LT CTX Lock");
                    RR.LockTable();
                end;
            Op = 'ICOUNT':
                Res := Format(Ins.Count());
            Op = 'SESSION':
                Res := Format(StartSession(Id, Codeunit::"LT CTX XA Child"), 0, 9);
            Op = 'CHILDDONE':
                Res := Format(R.Get('CHILD'), 0, 9);
            Op.StartsWith('FE:'):
                RefOp(Database::"LT CTX None", Op.Substring(4), Res);
            Op.StartsWith('F:'):
                RefOp(Database::"LT CTX Read", Op.Substring(3), Res);
            Op.StartsWith('M:'):
                RecOp(Tmp, Op.Substring(3), Res);
            Op.StartsWith('X1:'):
                FirstOp1(Op.Substring(4), Res);
            Op.StartsWith('X2:'):
                FirstOp2(Op.Substring(4), Res);
            Op.StartsWith('X6:'):
                FirstOp6(Op.Substring(4), Res);
            Op.StartsWith('X7:'):
                FirstOp7(Op.Substring(4), Res);
            Op.StartsWith('X8:'):
                FirstOp8(Op.Substring(4), Res);
            Op.StartsWith('Q3:'):
                RefOp(Database::"LT CTX First 3", Op.Substring(4), Res);
            Op.StartsWith('Q4:'):
                RefOp(Database::"LT CTX First 4", Op.Substring(4), Res);
            Op.StartsWith('Q5:'):
                RefOp(Database::"LT CTX First 5", Op.Substring(4), Res);
            else
                RecOp(Rd, Op, Res);
        end;
    end;

    local procedure FirstOp1(Op: Text; var Res: Text)
    var
        Rd: Record "LT CTX First 1";
    begin
        case Op of
            'FINDFIRST':
                Res := Format(Rd.FindFirst(), 0, 9);
            'FINDLAST':
                Res := Format(Rd.FindLast(), 0, 9);
            else
                Error('unknown op %1', Op);
        end;
    end;

    local procedure FirstOp2(Op: Text; var Res: Text)
    var
        Rd: Record "LT CTX First 2";
    begin
        case Op of
            'FINDFIRST':
                Res := Format(Rd.FindFirst(), 0, 9);
            'FINDLAST':
                Res := Format(Rd.FindLast(), 0, 9);
            else
                Error('unknown op %1', Op);
        end;
    end;

    local procedure FirstOp6(Op: Text; var Res: Text)
    var
        Rd: Record "LT CTX First 6";
    begin
        case Op of
            'COUNT':
                Res := Format(Rd.Count());
            else
                Error('unknown op %1', Op);
        end;
    end;

    local procedure FirstOp7(Op: Text; var Res: Text)
    var
        Rd: Record "LT CTX First 7";
    begin
        case Op of
            'ISEMPTY':
                Res := Format(Rd.IsEmpty(), 0, 9);
            else
                Error('unknown op %1', Op);
        end;
    end;

    local procedure FirstOp8(Op: Text; var Res: Text)
    var
        Rd: Record "LT CTX First 8";
    begin
        case Op of
            'GET':
                Res := Format(Rd.Get(1), 0, 9);
            else
                Error('unknown op %1', Op);
        end;
    end;

    local procedure RecOp(var Rd: Record "LT CTX Read"; Op: Text; var Res: Text)
    begin
        if Op.StartsWith('UL.') then begin
            Rd.ReadIsolation := IsolationLevel::UpdLock;
            Op := Op.Substring(4);
        end;
        if Op.StartsWith('RR.') then begin
            Rd.ReadIsolation := IsolationLevel::RepeatableRead;
            Op := Op.Substring(4);
        end;
        case Op of
            'NONE':
                Res := 'set';
            'GET':
                Res := Format(Rd.Get(1), 0, 9);
            'ISEMPTY':
                Res := Format(Rd.IsEmpty(), 0, 9);
            'COUNT':
                Res := Format(Rd.Count());
            'FINDFIRST':
                Res := Format(Rd.FindFirst(), 0, 9);
            'FINDLAST':
                Res := Format(Rd.FindLast(), 0, 9);
            'FIND':
                Res := Format(Rd.Find('-'), 0, 9);
            'FINDSET':
                Res := Format(Rd.FindSet(), 0, 9);
            'CALC':
                begin
                    Rd.PK := 1;
                    Rd.CalcFields(Cnt);
                    Res := Format(Rd.Cnt);
                end;
            else
                Error('unknown op %1', Op);
        end;
    end;

    local procedure RefOp(TableNo: Integer; Op: Text; var Res: Text)
    var
        Rd: Record "LT CTX Read";
        RR: RecordRef;
    begin
        RR.Open(TableNo);
        if Op.StartsWith('UL.') then begin
            RR.ReadIsolation := IsolationLevel::UpdLock;
            Op := Op.Substring(4);
        end;
        if Op.StartsWith('RR.') then begin
            RR.ReadIsolation := IsolationLevel::RepeatableRead;
            Op := Op.Substring(4);
        end;
        case Op of
            'NONE':
                Res := 'set';
            'GET':
                begin
                    Rd.PK := 1;
                    Res := Format(RR.Get(Rd.RecordId), 0, 9);
                end;
            'ISEMPTY':
                Res := Format(RR.IsEmpty(), 0, 9);
            'COUNT':
                Res := Format(RR.Count());
            'FINDFIRST':
                Res := Format(RR.FindFirst(), 0, 9);
            'FINDLAST':
                Res := Format(RR.FindLast(), 0, 9);
            'FIND':
                Res := Format(RR.Find('-'), 0, 9);
            'FINDSET':
                Res := Format(RR.FindSet(), 0, 9);
            else
                Error('unknown op %1', Op);
        end;
    end;
}

codeunit 86691 "LT CTX XA Subs"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure OnInit()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('A', 'INIT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('A', 'OPEN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompleted()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('A', 'COMPL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('A', 'LOGIN');
    end;
}

codeunit 86692 "LT CTX XA Child"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnRun()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.RunChild();
    end;
}

codeunit 86693 "LT CTX XA Ran"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnRun()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Flush();
    end;
}
