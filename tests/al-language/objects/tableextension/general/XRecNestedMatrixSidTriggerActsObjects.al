// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Fixtures of XRecNestedMatrixSidTriggerActsTests.Codeunit.al

table 80610 "LT XN7T Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
        field(3; Qty; Integer) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        State: Codeunit "LT XN7T State";
        Src: Record "LT XN7T Row";
        Ref: RecordRef;
    begin
        if State.Place() = 'Called' then begin
            State.Run(Rec);
            exit;
        end;
        if State.Place() <> 'Trigger' then
            exit;
        State.Disarm();
        State.Note('in');
        case State.Act() of
            'None':
                begin
                end;
            'SetRecFilter':
                begin
                    Rec.SetRecFilter();
                end;
            'Reset':
                begin
                    Rec.Reset();
                end;
            'SetCurrentKey':
                begin
                    Rec.SetCurrentKey(Val);
                end;
            'RenameIf':
                begin
                    if Rec.Rename('R2') then;
                end;
            'RenameRaw':
                begin
                    Rec.Rename('R2');
                end;
            'DeleteIf':
                begin
                    if Rec.Delete() then;
                end;
            'DeleteRaw':
                begin
                    Rec.Delete();
                end;
            'DeleteTrueIf':
                begin
                    if Rec.Delete(true) then;
                end;
            'SetRange':
                begin
                    Rec.SetRange(K, 'OUT');
                end;
            'FindNone':
                begin
                    Rec.SetRange(K, 'NONE');
 if Rec.FindFirst() then;
                end;
            'FindOther':
                begin
                    Rec.SetRange(K, 'OTH');
 if Rec.FindFirst() then;
 Rec.K := 'NEW';
                end;
            'AsgSrc':
                begin
                    Src.Get('OTH');
 Rec := Src;
 Rec.K := 'NEW';
                end;
            'AsgSrcSid':
                begin
                    Src.Get('OTH');
 Rec := Src;
 Rec.K := 'NEW';
 Rec.SystemId := CreateGuid();
                end;
            'AsgSrcKey':
                begin
                    Src.Get('OTH');
 Rec := Src;
                end;
            'AsgFresh':
                begin
                    Src.K := 'NEW';
 Rec := Src;
                end;
            'AsgFreshSid':
                begin
                    Src.K := 'NEW';
 Src.SystemId := CreateGuid();
 Rec := Src;
                end;
            'CopySrc':
                begin
                    Src.Get('OTH');
 Rec.Copy(Src);
 Rec.K := 'NEW';
                end;
            'TfSrc':
                begin
                    Src.Get('OTH');
 Rec.TransferFields(Src);
 Rec.K := 'NEW';
                end;
            'TfSrcNoKey':
                begin
                    Src.Get('OTH');
 Rec.TransferFields(Src, false);
                end;
            'TfFresh':
                begin
                    Src.K := 'NEW';
 Rec.TransferFields(Src);
                end;
            'RefSet':
                begin
                    Src.Get('OTH');
 Ref.GetTable(Src);
 Ref.SetTable(Rec);
 Rec.K := 'NEW';
                end;
            'GetNewSid':
                begin
                    Rec.Get('OTH');
 Rec.K := 'NEW';
 Rec.SystemId := CreateGuid();
                end;
            'PSidOther':
                begin
                    Src.Get('OTH');
 Rec.SystemId := Src.SystemId;
                end;
            'PSidNew':
                begin
                    Rec.SystemId := CreateGuid();
                end;
            'RenameExisting':
                begin
                    Rec.Rename('OTH');
                end;
            'RenameExistingIf':
                begin
                    if Rec.Rename('OTH') then;
                end;
            'RenameSameKey':
                begin
                    Rec.Rename('NEW');
                end;
        end;
        State.Note('acted');
        Rec.Val := 'mod';
        Rec.Modify();
        State.Note('modified ' + Rec.K);
    end;

    trigger OnRename()
    var
        State: Codeunit "LT XN7T State";
    begin
        State.Note('OnRename ' + Rec.K);
    end;

    trigger OnModify()
    var
        State: Codeunit "LT XN7T State";
    begin
        State.Note('OnModify ' + Rec.K);
    end;
}

codeunit 80611 "LT XN7T Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7T Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "LT XN7T Row")
    var
        State: Codeunit "LT XN7T State";
    begin
        case State.Place() of
            'SubscriberCalled':
                State.Run(Rec);
            'Subscriber':
                begin
                    State.Disarm();
                    State.Note('in');
                    case State.Act() of
                        'RenameRaw':
                            Rec.Rename('R2');
                        'RenameIf':
                            if Rec.Rename('R2') then;
                    end;
                    State.Note('acted');
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7T Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BeforeRename(var Rec: Record "LT XN7T Row")
    var
        State: Codeunit "LT XN7T State";
    begin
        State.Note('OnBeforeRenameEvent ' + Rec.K);
    end;
}

codeunit 80612 "LT XN7T State"
{
    SingleInstance = true;

    var
        Where: Text;
        Current: Text;
        Log: Text;

    procedure Arm(P: Text; A: Text)
    begin
        Where := P;
        Current := A;
        Log := '';
    end;

    procedure Disarm()
    begin
        Where := '';
    end;

    procedure Place(): Text
    begin
        exit(Where);
    end;

    procedure Act(): Text
    begin
        exit(Current);
    end;

    procedure Run(var Rec: Record "LT XN7T Row")
    begin
        Where := '';
        Note('in');
        case Current of
            'RenameRaw':
                Rec.Rename('R2');
            'RenameIf':
                if Rec.Rename('R2') then;
            'RenameExisting':
                Rec.Rename('OTH');
            'RenameExistingIf':
                if Rec.Rename('OTH') then;
            'RenameSameKey':
                Rec.Rename('NEW');
            'GetNewSid':
                begin
                    Rec.Get('OTH');
                    Rec.K := 'NEW';
                    Rec.SystemId := CreateGuid();
                end;
            'GetInit':
                begin
                    Rec.Get('OTH');
                    Rec.K := 'NEW';
                    Rec.Init();
                end;
            'GetNewSidRename':
                begin
                    Rec.Get('OTH');
                    Rec.K := 'NEW';
                    Rec.SystemId := CreateGuid();
                    Rec.Rename('R2');
                end;
        end;
        Note('acted');
        Rec.Val := 'mod';
        if Current = 'GetNewSid' then
            Rec.Modify(true)
        else
            Rec.Modify();
        Note('modified ' + Rec.K);
    end;

    procedure Note(T: Text)
    begin
        Log += T + ',';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;
}

page 80610 "LT XN7T List"
{
    PageType = List;
    SourceTable = "LT XN7T Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(Val; Rec.Val) { ApplicationArea = All; }
            }
        }
    }
}

page 80611 "LT XN7T Card"
{
    PageType = Card;
    SourceTable = "LT XN7T Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(Val; Rec.Val) { ApplicationArea = All; }
        }
    }
}
