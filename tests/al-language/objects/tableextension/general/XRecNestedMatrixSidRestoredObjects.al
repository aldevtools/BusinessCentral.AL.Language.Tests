table 80690 "LT XN7P Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnModify()
    var
        Arm: Codeunit "LT XN7P Arm";
    begin
        Arm.Hit('T', Rec);
    end;

    trigger OnRename()
    var
        Arm: Codeunit "LT XN7P Arm";
    begin
        Arm.Hit('T', Rec);
    end;
}

codeunit 80690 "LT XN7P Arm"
{
    SingleInstance = true;

    var
        HookAt: Text;
        How: Text;
        Saved: Guid;
        Trace: Text;
        Active: Boolean;

    procedure Set(NewAt: Text; NewHow: Text; Id: Guid)
    begin
        HookAt := NewAt;
        How := NewHow;
        Saved := Id;
        Trace := '';
        Active := true;
    end;

    procedure Stop()
    begin
        Active := false;
    end;

    procedure Ran(): Text
    begin
        exit(Trace);
    end;

    procedure Hit(From: Text; var Rec: Record "LT XN7P Row")
    var
        NewKey: Code[20];
        NewVal: Text[30];
    begin
        if not Active then
            exit;
        Trace += From;
        if From <> HookAt then
            exit;
        case How of
            'assign':
                Rec.SystemId := Saved;
            'reread':
                begin
                    NewKey := Rec.K;
                    NewVal := Rec.Val;
                    if NewKey = 'B' then
                        Rec.Get('A')
                    else
                        Rec.Get(NewKey);
                    Rec.K := NewKey;
                    Rec.Val := NewVal;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7P Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "LT XN7P Row")
    begin
        Hit('S', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7P Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BeforeRename(var Rec: Record "LT XN7P Row")
    begin
        Hit('S', Rec);
    end;
}

codeunit 80691 "LT XN7P Worker"
{
    var
        Op: Text;
        HookAt: Text;
        How: Text;
        Stale: Boolean;

    procedure Prepare(NewOp: Text; NewStale: Boolean; NewAt: Text; NewHow: Text)
    begin
        Op := NewOp;
        Stale := NewStale;
        HookAt := NewAt;
        How := NewHow;
    end;

    trigger OnRun()
    var
        Row: Record "LT XN7P Row";
        Other: Record "LT XN7P Row";
        Arm: Codeunit "LT XN7P Arm";
    begin
        Row.Get('A');
        if Stale then begin
            Other.Get('A');
            Other.Val := 'other';
            Other.Modify();
        end;
        Arm.Set(HookAt, How, Row.SystemId);
        Row.SystemId := CreateGuid();
        Row.Val := 'mine';
        case Op of
            'Modify':
                Row.Modify();
            'ModifyTrue':
                Row.Modify(true);
            'Rename':
                Row.Rename('B');
        end;
    end;
}
