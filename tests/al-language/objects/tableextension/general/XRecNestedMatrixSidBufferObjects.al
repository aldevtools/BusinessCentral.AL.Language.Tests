// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: none; objects of XRecNestedMatrixSidBufferTests.Codeunit.al
// Probe (al-runner issue 6924, pull request 11114): Modify and Rename of a variable whose SystemId is not the one of its row, for each way the variable
//   got its row and its id. No Insert runs. The answers are the ones of SidMatrix_*.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

table 80654 "LT XN7B Row"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnModify()
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('OnModify') then
            Rec.SystemId := CreateGuid();
        if State.Take('NullOnModify') then
            Clear(Rec.SystemId);
    end;

    trigger OnRename()
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('OnRename') then
            Rec.SystemId := CreateGuid();
        if State.Take('NullOnRename') then
            Clear(Rec.SystemId);
    end;
}

table 80655 "LT XN7B Other"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
        field(3; Data; Blob) { }
    }
    keys { key(PK; K) { Clustered = true; } }
}

codeunit 80656 "LT XN7B Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7B Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeMod(var Rec: Record "LT XN7B Row")
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('OnBeforeMod') then
            Rec.SystemId := CreateGuid();
        if State.Take('NullOnBeforeMod') then
            Clear(Rec.SystemId);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7B Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterMod(var Rec: Record "LT XN7B Row")
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('OnAfterMod') then
            Rec.SystemId := CreateGuid();
        if State.Take('NullOnAfterMod') then
            Clear(Rec.SystemId);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7B Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRen(var Rec: Record "LT XN7B Row")
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('OnBeforeRen') then
            Rec.SystemId := CreateGuid();
        if State.Take('NullOnBeforeRen') then
            Clear(Rec.SystemId);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7B Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure OnAfterRen(var Rec: Record "LT XN7B Row")
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('OnAfterRen') then
            Rec.SystemId := CreateGuid();
        if State.Take('NullOnAfterRen') then
            Clear(Rec.SystemId);
    end;
}

page 80654 "LT XN7B Card"
{
    PageType = Card;
    SourceTable = "LT XN7B Row";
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
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('PgValidate') then
            Rec.SystemId := CreateGuid();
    end;
            }
        }
    }
    trigger OnAfterGetRecord()
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('PgAfterGet') then
            Rec.SystemId := CreateGuid();
    end;

    trigger OnModifyRecord(): Boolean
    var
        State: Codeunit "LT XN7B State";
    begin
        if State.Take('PgModify') then
            Rec.SystemId := CreateGuid();
    end;
}

report 80654 "LT XN7B Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; "LT XN7B Row")
        {
            trigger OnAfterGetRecord()
            var
                State: Codeunit "LT XN7B State";
            begin
                if State.Take('Report') then
                    Row.SystemId := CreateGuid();
                Row.Val := 'rep';
                Row.Modify();
            end;
        }
    }
}

xmlport 80654 "LT XN7B Replace"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7B Row")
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

xmlport 80655 "LT XN7B Update"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7B Row")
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

xmlport 80656 "LT XN7B Insert"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7B Row")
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

xmlport 80657 "LT XN7B Sid"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT XN7B Row")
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

codeunit 80657 "LT XN7B State"
{
    SingleInstance = true;

    var
        Where: Text;
        Log: Text;
        Rows: Text;
        Oth: Guid;
        Out: Guid;
        TmpId: Guid;

    procedure Seed()
    var
        Row: Record "LT XN7B Row";
        Other: Record "LT XN7B Other";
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

    procedure Dump(var Var_: Record "LT XN7B Row")
    var
        Row: Record "LT XN7B Row";
    begin
        Rows := 'var ' + Var_.K + '/' + Label(Var_.SystemId) + ' rows';
        if Row.FindSet() then
            repeat
                Rows += ' ' + Row.K + '/' + Label(Row.SystemId) + '/' + Row.Val;
            until Row.Next() = 0;
    end;
}
