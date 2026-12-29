// Dependency-app half of tests/al-language/events/company-open-state: acts only when a test armed "LT COS Arm"; else one read.
table 86535 "LT COS Arm"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Ev; Code[10]) { }
        field(3; Arm; Code[10]) { }
        field(4; Stp; Code[10]) { }
        field(5; Ev2; Code[10]) { }
    }
    keys { key(K; PK) { } }
}

table 86536 "LT COS Lock"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

table 86537 "LT COS Insert"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

table 86538 "LT COS Read"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields { field(1; PK; Integer) { } }
    keys { key(K; PK) { } }
}

codeunit 86536 "LT COS XA State"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    SingleInstance = true;

    var
        EvV: Text;
        ArmV: Text;
        Ev2V: Text;
        StpV: Text;
        Loaded: Boolean;
        ActedV: Text;

    // One-shot: takes the armed cell, removes it and commits, so that the step under test starts from a clean transaction
    // and a session started by that step finds nothing to do.
    procedure Load()
    var
        Cfg: Record "LT COS Arm";
    begin
        if Loaded then
            exit;
        Loaded := true;
        if not Cfg.ReadPermission() then
            exit;
        if not Cfg.Get() then
            exit;
        EvV := Cfg.Ev;
        ArmV := Cfg.Arm;
        StpV := Cfg.Stp;
        Ev2V := Cfg.Ev2;
        Cfg.Delete();
        Commit();
    end;

    procedure Act(Ev: Text)
    var
        Lck: Record "LT COS Lock";
        Ins: Record "LT COS Insert";
        Rd: Record "LT COS Read";
        RR: RecordRef;
    begin
        Load();
        if EvV <> Ev then
            exit;
        ActedV := 'A first, A sees write=';
        case ArmV of
            'LOCK':
                Lck.LockTable();
            'INSERT':
                begin
                    Ins.PK := SessionId();
                    Ins.Insert();
                end;
            'READ':
                if Rd.FindFirst() then;
            'FINDSET':
                if Rd.FindSet() then;
            'RILOCK':
                begin
                    Rd.ReadIsolation := IsolationLevel::UpdLock;
                    if Rd.FindSet() then;
                end;
            'RRLOCK':
                begin
                    RR.Open(Database::"LT COS Lock");
                    RR.LockTable();
                end;
            'RRREAD':
                begin
                    RR.Open(Database::"LT COS Read");
                    if RR.FindSet() then;
                end;
            'REPEAT':
                begin
                    Rd.ReadIsolation := IsolationLevel::RepeatableRead;
                    if Rd.FindSet() then;
                end;
            'RRILOCK':
                begin
                    RR.Open(Database::"LT COS Read");
                    RR.ReadIsolation := IsolationLevel::UpdLock;
                    if RR.FindSet() then;
                end;
        end;
        ActedV += Format(Database.IsInWriteTransaction(), 0, 9);
    end;

    procedure Acted(): Text
    begin
        exit(ActedV);
    end;

    procedure Step(Ev: Text): Text
    begin
        if Ev2V <> Ev then
            exit('');
        exit(StpV);
    end;
}

codeunit 86537 "LT COS XA Subs"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        St: Codeunit "LT COS XA State";
    begin
        St.Act('OPEN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompleted()
    var
        St: Codeunit "LT COS XA State";
    begin
        St.Act('COMPL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        St: Codeunit "LT COS XA State";
    begin
        St.Act('LOGIN');
    end;
}
