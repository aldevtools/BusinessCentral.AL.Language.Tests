// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: none; objects of XRecNestedMatrixSidMatrixTests.Codeunit.al
// Probe (al-runner issue 6924, pull request 11114): when Modify and Rename raise the SystemId error.
//   SidMatrix_<act before>_<operation>_<source of Rec>: one line per place of the statement (T OnInsert, S OnBeforeInsertEvent, TC and SC a
//   procedure they call, N no Insert at all, ...), "i" when the result is used. Answer: SID the SystemId error, NE the row does not exist, EX it
//   exists already, STALE the stale-row error, EXID the SystemId is taken, OK no error; then what ran, the variable and the stored rows.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

table 80650 "LT XN7M Row"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
        field(3; Trig; Integer)
        {
            trigger OnValidate()
            var
                State: Codeunit "LT XN7M State";
            begin
                case State.What() of
                    'KeyHeld': begin Rec.K := 'OUT'; end;
                    'KeyOther': begin Rec.K := 'OTH'; end;
                    'KeyFree': begin Rec.K := 'ZZ'; end;
                    'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
                    'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
                    'Get': begin Rec.Get('OTH'); end;
                    'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
                    'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
                    'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
                    'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
                    'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
                    'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
                    'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
                end;
                Rec.Val := 'mod';
                case State.Act() of
                    'RenFree': Rec.Rename('R2');
                    'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
                    'RenOther': Rec.Rename(State.Other(Rec.K));
                    'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
                    'RenSame': Rec.Rename(Rec.K);
                    'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
                    'Mod': Rec.Modify();
                    'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
                    'ModT': Rec.Modify(true);
                    'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
                    'Del': Rec.Delete();
                    'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
                end;
                State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
            end;
        }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        State: Codeunit "LT XN7M State";
        Deep: Codeunit "LT XN7M Deep";
    begin
        case State.Take('T') of
            'T':
                begin
                    case State.What() of
                        'KeyHeld': begin Rec.K := 'OUT'; end;
                        'KeyOther': begin Rec.K := 'OTH'; end;
                        'KeyFree': begin Rec.K := 'ZZ'; end;
                        'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
                        'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
                        'Get': begin Rec.Get('OTH'); end;
                        'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
                        'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
                        'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
                        'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
                        'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
                        'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
                        'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
                    end;
                    Rec.Val := 'mod';
                    case State.Act() of
                        'RenFree': Rec.Rename('R2');
                        'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
                        'RenOther': Rec.Rename(State.Other(Rec.K));
                        'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
                        'RenSame': Rec.Rename(Rec.K);
                        'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
                        'Mod': Rec.Modify();
                        'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
                        'ModT': Rec.Modify(true);
                        'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
                        'Del': Rec.Delete();
                        'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
                    end;
                    State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
                end;
            'TC':
                State.Act_(Rec);
            'CC':
                Deep.Act_(Rec);
            'TP':
                Own();
            'TQ':
                Rec.Own();
            'V':
                Rec.Validate(Trig, 1);
            'E':
                Raise(Rec);
        end;
    end;

    trigger OnRename()
    var
        State: Codeunit "LT XN7M State";
    begin
        State.Note('ren ' + Rec.K);
    end;

    trigger OnModify()
    var
        State: Codeunit "LT XN7M State";
    begin
        State.Note('mod');
    end;

    procedure Own()
    var
        State: Codeunit "LT XN7M State";
    begin
        case State.What() of
            'KeyHeld': begin Rec.K := 'OUT'; end;
            'KeyOther': begin Rec.K := 'OTH'; end;
            'KeyFree': begin Rec.K := 'ZZ'; end;
            'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
            'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
            'Get': begin Rec.Get('OTH'); end;
            'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
            'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
            'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
            'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
            'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
            'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
            'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
        end;
        Rec.Val := 'mod';
        case State.Act() of
            'RenFree': Rec.Rename('R2');
            'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
            'RenOther': Rec.Rename(State.Other(Rec.K));
            'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
            'RenSame': Rec.Rename(Rec.K);
            'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
            'Mod': Rec.Modify();
            'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
            'ModT': Rec.Modify(true);
            'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
            'Del': Rec.Delete();
            'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
        end;
        State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
    end;

    [IntegrationEvent(false, false)]
    local procedure Raise(var Rec: Record "LT XN7M Row")
    begin
    end;
}

codeunit 80652 "LT XN7M Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7M Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Before(var Rec: Record "LT XN7M Row")
    var
        State: Codeunit "LT XN7M State";
    begin
        case State.Take('S') of
            'S':
                begin
                    case State.What() of
                        'KeyHeld': begin Rec.K := 'OUT'; end;
                        'KeyOther': begin Rec.K := 'OTH'; end;
                        'KeyFree': begin Rec.K := 'ZZ'; end;
                        'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
                        'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
                        'Get': begin Rec.Get('OTH'); end;
                        'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
                        'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
                        'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
                        'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
                        'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
                        'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
                        'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
                    end;
                    Rec.Val := 'mod';
                    case State.Act() of
                        'RenFree': Rec.Rename('R2');
                        'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
                        'RenOther': Rec.Rename(State.Other(Rec.K));
                        'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
                        'RenSame': Rec.Rename(Rec.K);
                        'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
                        'Mod': Rec.Modify();
                        'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
                        'ModT': Rec.Modify(true);
                        'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
                        'Del': Rec.Delete();
                        'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
                    end;
                    State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
                end;
            'SC':
                State.Act_(Rec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7M Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure After(var Rec: Record "LT XN7M Row")
    var
        State: Codeunit "LT XN7M State";
    begin
        case State.Take('A') of
            'A':
                begin
                    case State.What() of
                        'KeyHeld': begin Rec.K := 'OUT'; end;
                        'KeyOther': begin Rec.K := 'OTH'; end;
                        'KeyFree': begin Rec.K := 'ZZ'; end;
                        'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
                        'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
                        'Get': begin Rec.Get('OTH'); end;
                        'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
                        'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
                        'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
                        'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
                        'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
                        'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
                        'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
                    end;
                    Rec.Val := 'mod';
                    case State.Act() of
                        'RenFree': Rec.Rename('R2');
                        'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
                        'RenOther': Rec.Rename(State.Other(Rec.K));
                        'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
                        'RenSame': Rec.Rename(Rec.K);
                        'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
                        'Mod': Rec.Modify();
                        'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
                        'ModT': Rec.Modify(true);
                        'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
                        'Del': Rec.Delete();
                        'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
                    end;
                    State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7M Row", 'Raise', '', false, false)]
    local procedure OnRaise(var Rec: Record "LT XN7M Row")
    var
        State: Codeunit "LT XN7M State";
    begin
        case State.What() of
            'KeyHeld': begin Rec.K := 'OUT'; end;
            'KeyOther': begin Rec.K := 'OTH'; end;
            'KeyFree': begin Rec.K := 'ZZ'; end;
            'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
            'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
            'Get': begin Rec.Get('OTH'); end;
            'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
            'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
            'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
            'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
            'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
            'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
            'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
        end;
        Rec.Val := 'mod';
        case State.Act() of
            'RenFree': Rec.Rename('R2');
            'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
            'RenOther': Rec.Rename(State.Other(Rec.K));
            'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
            'RenSame': Rec.Rename(Rec.K);
            'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
            'Mod': Rec.Modify();
            'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
            'ModT': Rec.Modify(true);
            'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
            'Del': Rec.Delete();
            'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
        end;
        State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
    end;
}

codeunit 80653 "LT XN7M Deep"
{
    procedure Act_(var Rec: Record "LT XN7M Row")
    var
        State: Codeunit "LT XN7M State";
    begin
        State.Act_(Rec);
    end;
}

codeunit 80650 "LT XN7M State"
{
    SingleInstance = true;

    var
        Where: Text;
        First: Text;
        Op: Text;
        Log: Text;
        Oth: Guid;
        Out: Guid;

    procedure Seed(var Row: Record "LT XN7M Row")
    begin
        Where := '';
        Row.DeleteAll();
        Row.Init();
        Row.K := 'OTH';
        Row.Insert();
        Oth := Row.SystemId;
        Row.Init();
        Row.K := 'OUT';
        Clear(Row.SystemId);
        Row.Insert();
        Out := Row.SystemId;
        Clear(Row);
        Commit();
    end;

    procedure Arm(P: Text; S: Text; O: Text)
    begin
        Where := P;
        First := S;
        Op := O;
        Log := '';
    end;

    // The armed place when it starts in trigger `At` (T: OnInsert, S and A: the event subscribers); it fires once.
    procedure Take(At: Text) P: Text
    begin
        P := Where;
        case At of
            'S':
                if not (P in ['S', 'SC']) then
                    exit('');
            'A':
                if P <> 'A' then
                    exit('');
            else
                if P in ['S', 'SC', 'A', 'N'] then
                    exit('');
        end;
        Where := '';
    end;

    procedure What(): Text
    begin
        exit(First);
    end;

    procedure Act(): Text
    begin
        exit(Op);
    end;

    procedure IdOf(K: Text): Guid
    begin
        if K = 'OTH' then
            exit(Oth);
        exit(Out);
    end;

    procedure Other(K: Text): Text
    begin
        if K = 'OTH' then
            exit('OUT');
        exit('OTH');
    end;

    procedure Label(G: Guid): Text
    begin
        case true of
            IsNullGuid(G):
                exit('0');
            G = Oth:
                exit('oth');
            G = Out:
                exit('out');
        end;
        exit('n');
    end;

    procedure Act_(var Rec: Record "LT XN7M Row")
    var
        State: Codeunit "LT XN7M State";
    begin
        case State.What() of
            'KeyHeld': begin Rec.K := 'OUT'; end;
            'KeyOther': begin Rec.K := 'OTH'; end;
            'KeyFree': begin Rec.K := 'ZZ'; end;
            'KeyOtherSid': begin Rec.K := 'OTH'; Rec.SystemId := CreateGuid(); end;
            'KeyOtherHis': begin Rec.K := 'OTH'; Rec.SystemId := State.IdOf('OTH'); end;
            'Get': begin Rec.Get('OTH'); end;
            'GetSid': begin Rec.Get('OTH'); Rec.SystemId := CreateGuid(); end;
            'GetMove': begin Rec.Get('OTH'); Rec.K := 'OUT'; end;
            'GetMoveSid': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := CreateGuid(); end;
            'GetMoveHis': begin Rec.Get('OTH'); Rec.K := 'OUT'; Rec.SystemId := State.IdOf('OUT'); end;
            'GetNew': begin Rec.Get('OTH'); Rec.K := 'NEW'; end;
            'GetNewSid': begin Rec.Get('OTH'); Rec.K := 'NEW'; Rec.SystemId := CreateGuid(); end;
            'GetNull': begin Rec.Get('OTH'); Clear(Rec.SystemId); end;
        end;
        Rec.Val := 'mod';
        case State.Act() of
            'RenFree': Rec.Rename('R2');
            'RenFreeIf': if Rec.Rename('R2') then State.Note('t') else State.Note('f');
            'RenOther': Rec.Rename(State.Other(Rec.K));
            'RenOtherIf': if Rec.Rename(State.Other(Rec.K)) then State.Note('t') else State.Note('f');
            'RenSame': Rec.Rename(Rec.K);
            'RenSameIf': if Rec.Rename(Rec.K) then State.Note('t') else State.Note('f');
            'Mod': Rec.Modify();
            'ModIf': if Rec.Modify() then State.Note('t') else State.Note('f');
            'ModT': Rec.Modify(true);
            'ModTIf': if Rec.Modify(true) then State.Note('t') else State.Note('f');
            'Del': Rec.Delete();
            'DelIf': if Rec.Delete() then State.Note('t') else State.Note('f');
        end;
        State.Note('>' + Rec.K + '/' + State.Label(Rec.SystemId));
    end;

    procedure Note(T: Text)
    begin
        Log += T + ' ';
    end;

    procedure Answer(var Row: Record "LT XN7M Row"): Text
    var
        E: Text;
        Key_: Text;
    begin
        E := GetLastErrorText();
        if StrPos(E, '=''') > 0 then
            Key_ := CopyStr(E, StrPos(E, '='''));
        case true of
            StrPos(E, 'cannot be saved because') > 0:
                exit('STALE ' + Log);
            StrPos(E, 'same values in a unique index') > 0:
                exit('EXID ' + Log);
            E = 'DONE':
                exit('OK ' + Log + Rows);
            StrPos(E, 'You cannot change the value of the SystemId field.') = 1:
                exit('SID' + Key_ + ' ' + Log);
            StrPos(E, 'does not exist') > 0:
                exit('NE' + Key_ + ' ' + Log);
            StrPos(E, 'already exists') > 0:
                exit('EX' + Key_ + ' ' + Log);
        end;
        exit(CopyStr(E, 1, 150) + ' ' + Log);
    end;

    var
        Rows: Text;

    procedure Dump(var Row: Record "LT XN7M Row"; var Var_: Record "LT XN7M Row")
    begin
        Rows := 'var ' + Var_.K + '/' + Label(Var_.SystemId) + ' rows';
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += ' ' + Row.K + '/' + Label(Row.SystemId) + '/' + Row.Val;
            until Row.Next() = 0;
    end;
}
