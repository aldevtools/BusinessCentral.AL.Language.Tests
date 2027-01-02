// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: none; objects of XRecNestedMatrixSidOrderTests.Codeunit.al
// Probe (al-runner issue 6924, pull request 11114): the SystemId error of Modify and Rename beside the stale-row error, a trigger that
//   puts the id back or clears it, and what the variable holds after the error. No Insert runs. The answers are the ones of SidMatrix_*.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

table 80680 "LT XN7O Row"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnModify()
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('OnModify'); if State.Take('OnModify') then State.Put(Rec);
    end;

    trigger OnRename()
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('OnRename'); if State.Take('OnRename') then State.Put(Rec);
    end;
}

table 80681 "LT XN7O Other"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
        field(3; Data; Blob) { }
    }
    keys { key(PK; K) { Clustered = true; } }
}

codeunit 80682 "LT XN7O Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7O Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeMod(var Rec: Record "LT XN7O Row")
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('OnBeforeMod'); if State.Take('OnBeforeMod') then State.Put(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7O Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterMod(var Rec: Record "LT XN7O Row")
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('OnAfterMod'); if State.Take('OnAfterMod') then State.Put(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7O Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRen(var Rec: Record "LT XN7O Row")
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('OnBeforeRen'); if State.Take('OnBeforeRen') then State.Put(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7O Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure OnAfterRen(var Rec: Record "LT XN7O Row")
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('OnAfterRen'); if State.Take('OnAfterRen') then State.Put(Rec);
    end;
}

page 80680 "LT XN7O Card"
{
    PageType = Card;
    SourceTable = "LT XN7O Row";
    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(Val; Rec.Val)
            {
                ApplicationArea = All;
                trigger OnValidate()
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('PgValidate'); if State.Take('PgValidate') then State.Put(Rec);
    end;
            }
        }
    }
    trigger OnAfterGetRecord()
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('PgAfterGet'); if State.Take('PgAfterGet') then State.Put(Rec);
    end;

    trigger OnModifyRecord(): Boolean
    var
        State: Codeunit "LT XN7O State";
    begin
        State.Note('PgModify'); if State.Take('PgModify') then State.Put(Rec);
    end;
}

report 80680 "LT XN7O Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; "LT XN7O Row")
        {
            trigger OnAfterGetRecord()
            var
                State: Codeunit "LT XN7O State";
            begin
                if State.Take('Report') then
                    Row.SystemId := CreateGuid();
                Row.Val := 'rep';
                Row.Modify();
            end;
        }
    }
}

xmlport 80680 "LT XN7O Replace"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7O Row")
            {
                AutoReplace = true;
                AutoUpdate = false;
                AutoSave = true;
                fieldelement(K; Row.K) { }
                fieldelement(Val; Row.Val) { }
            }
        }
    }
}

xmlport 80681 "LT XN7O Update"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7O Row")
            {
                AutoReplace = false;
                AutoUpdate = true;
                AutoSave = true;
                fieldelement(K; Row.K) { }
                fieldelement(Val; Row.Val) { }
            }
        }
    }
}

xmlport 80682 "LT XN7O Insert"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7O Row")
            {
                AutoReplace = false;
                AutoUpdate = false;
                AutoSave = true;
                fieldelement(K; Row.K) { }
                fieldelement(Val; Row.Val) { }
            }
        }
    }
}

xmlport 80683 "LT XN7O Sid"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7O Row")
            {
                AutoReplace = false;
                AutoUpdate = true;
                AutoSave = true;
                fieldelement(K; Row.K) { }
                fieldelement(Val; Row.Val) { }

                trigger OnBeforeModifyRecord()
                begin
                    Row.SystemId := CreateGuid();
                end;
            }
        }
    }
}

codeunit 80680 "LT XN7O State"
{
    SingleInstance = true;

    var
        Where: Text;
        Log: Text;
        Rows: Text;
        Oth: Guid;
        Out: Guid;
        TmpId: Guid;
        Mode: Text;

    procedure Seed()
    var
        Row: Record "LT XN7O Row";
        Other: Record "LT XN7O Other";
    begin
        Where := '';
        Log := '';
        Rows := '';
        Clear(TmpId);
        Row.DeleteAll();
        Row.K := 'OTH';
        Row.Insert();
        Oth := Row.SystemId;
        Clear(Row);
        Row.K := 'OUT';
        Row.Insert();
        Out := Row.SystemId;
        Other.DeleteAll();
        Other.K := 'OTH';
        Other.Insert();
        Clear(Other);
        Other.K := 'OUT';
        Other.Insert();
        Commit();
        ClearLastError();
    end;

    procedure Arm(P: Text)
    begin
        Where := P;
    end;

    procedure Take(At: Text): Boolean
    begin
        if Where <> At then
            exit(false);
        Where := '';
        Note('*');
        exit(true);
    end;

    procedure Put(var Rec: Record "LT XN7O Row")
    begin
        case Mode of
            'back': Rec.SystemId := Out;
            'null': Clear(Rec.SystemId);
            'sid': Rec.SystemId := CreateGuid();
        end;
    end;

    procedure ClearLog()
    begin
        Log := '';
    end;

    procedure SetMode(M: Text)
    begin
        Mode := M;
    end;

    procedure State_(var Row: Record "LT XN7O Row"): Text
    begin
        exit(' after ' + Row.K + '/' + Label(Row.SystemId) + '/' + Row.Val);
    end;

    procedure Tmp(G: Guid)
    begin
        TmpId := G;
    end;

    procedure IdOf(K: Text): Guid
    begin
        if K = 'OTH' then
            exit(Oth);
        exit(Out);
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
            G = TmpId:
                exit('tmp');
        end;
        exit('n');
    end;

    procedure Note(T: Text)
    begin
        Log += T + ' ';
    end;

    procedure Answer(): Text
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
            StrPos(E, 'cannot be saved because some information') > 0:
                exit('STALE ' + Log);
        end;
        exit(CopyStr(E, 1, 200) + ' ' + Log);
    end;

    procedure Dump(var Var_: Record "LT XN7O Row")
    var
        Row: Record "LT XN7O Row";
    begin
        Rows := 'var ' + Var_.K + '/' + Label(Var_.SystemId) + ' rows';
        if Row.FindSet() then
            repeat
                Rows += ' ' + Row.K + '/' + Label(Row.SystemId) + '/' + Row.Val;
            until Row.Next() = 0;
    end;
}
