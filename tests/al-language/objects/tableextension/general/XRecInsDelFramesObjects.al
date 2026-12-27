// Objects of the xRec frames probe (XRecInsDelFramesTests.al, al-runner issue 6924): the target table and its table extension
// (every insert and delete trigger logs Rec and xRec), a source table for TransferFields, two host tables and a card page whose
// triggers, an action and event subscribers run the act the test arms in "LT XRF Setup".
// BC versions: 27, 28, 29
table 76780 "LT XRF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('T.OnInsert', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('T.OnDelete', Rec, xRec);
    end;
}

tableextension 76781 "LT XRF Row Ext" extends "LT XRF Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('E.OnBeforeInsert', Rec, xRec);
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('E.OnInsert', Rec, xRec);
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('E.OnAfterInsert', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('E.OnBeforeDelete', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('E.OnDelete', Rec, xRec);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XRF Log";
    begin
        Log.Add('E.OnAfterDelete', Rec, xRec);
    end;
}

table 76782 "LT XRF Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 76783 "LT XRF Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; Go; Integer)
        {
            trigger OnValidate()
            var
                T: Record "LT XRF Row";
                T2: Record "LT XRF Row";
                S: Record "LT XRF Src";
                Setup: Codeunit "LT XRF Setup";
                Doer: Codeunit "LT XRF Doer";
            begin
                if Setup.Take('OV') then begin
                    case Setup.Act() of
                        11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                        12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                        13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                        14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                        15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                        21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                        22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                        23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                        24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                        25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                        31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                        32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                    end;
                end;
                if Setup.Take('OVC') then begin
                    Doer.DoAct();
                end;
            end;
        }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnInsert()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('HI') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;

    trigger OnModify()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('HM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;

    procedure RaiseHostEvent()
    begin
        OnHostEvent();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnHostEvent()
    begin
    end;
}

table 76784 "LT XRF Host2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

page 76791 "LT XRF Host Card"
{
    PageType = Card;
    SourceTable = "LT XRF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoAct)
            {
                ApplicationArea = All;
                Caption = 'Do act';

                trigger OnAction()
                var
                    T: Record "LT XRF Row";
                    T2: Record "LT XRF Row";
                    S: Record "LT XRF Src";
                    Setup: Codeunit "LT XRF Setup";
                begin
                    if Setup.Take('PAC') then begin
                        case Setup.Act() of
                            11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                            12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                            13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                            14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                            15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                            21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                            22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                            23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                            24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                            25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                            31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                            32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                        end;
                    end;
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('POP') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;
}

codeunit 76785 "LT XRF Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Add(Where: Text; R: Record "LT XRF Row"; X: Record "LT XRF Row")
    begin
        Lines.Add(StrSubstNo('%1 R=%2/%3 X=%4/%5', Where, R.K, R.V, X.K, X.V));
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;
}

// The frame that runs the act and which act: the test arms it, the frame takes it once.
codeunit 76786 "LT XRF Setup"
{
    SingleInstance = true;

    var
        ArmedFrame: Text;
        ActCode: Integer;

    procedure Arm(Frame: Text; NewAct: Integer)
    begin
        ArmedFrame := Frame;
        ActCode := NewAct;
    end;

    procedure Take(Frame: Text): Boolean
    begin
        if ArmedFrame <> Frame then
            exit(false);
        ArmedFrame := '';
        exit(true);
    end;

    procedure Act(): Integer
    begin
        exit(ActCode);
    end;
}

// A plain codeunit procedure that a field OnValidate calls (frame OVC).
codeunit 76787 "LT XRF Doer"
{
    procedure DoAct()
    var
                T: Record "LT XRF Row";
                T2: Record "LT XRF Row";
                S: Record "LT XRF Src";
                Setup: Codeunit "LT XRF Setup";
    begin
        case Setup.Act() of
            11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
            12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
            13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
            14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
            15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
            21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
            22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
            23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
            24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
            25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
            31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
        end;
    end;
}

codeunit 76788 "LT XRF Pub"
{
    procedure RaisePub()
    begin
        OnPubEvent();
    end;

    procedure RaiseManual()
    begin
        OnManualEvent();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPubEvent()
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnManualEvent()
    begin
    end;
}

codeunit 76789 "LT XRF Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XRF Pub", 'OnPubEvent', '', false, false)]
    local procedure OnPubEvent()
    var
                T: Record "LT XRF Row";
                T2: Record "LT XRF Row";
                S: Record "LT XRF Src";
                Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('ECU') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRF Host", 'OnHostEvent', '', false, false)]
    local procedure OnHostEvent()
    var
                T: Record "LT XRF Row";
                T2: Record "LT XRF Row";
                S: Record "LT XRF Src";
                Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('ETB') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRF Host2", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertHost2(var Rec: Record "LT XRF Host2"; RunTrigger: Boolean)
    var
                T: Record "LT XRF Row";
                T2: Record "LT XRF Row";
                S: Record "LT XRF Src";
                Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('EDB') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;
}

codeunit 76790 "LT XRF Manual Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XRF Pub", 'OnManualEvent', '', false, false)]
    local procedure OnManualEvent()
    var
                T: Record "LT XRF Row";
                T2: Record "LT XRF Row";
                S: Record "LT XRF Src";
                Setup: Codeunit "LT XRF Setup";
    begin
        if Setup.Take('EMB') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;
}
