// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: none (own objects only); "XMB Log" and "XMB Logger" of XRecManualBindObjects.al. Objects of the second part
//   of the xRec manual-binding probe (al-runner issue 6924); the tests are the XRecManualBindTrig*Tests.al files next to this one.
// local object: ids 78160-78170 and the "XMB V " names were free on master and in every open pull request when written.
// Table "XMB V Row": its field OnValidate (Fld), OnInsert, OnModify and OnDelete triggers raise an integration event when Via
//   is set: TD the table's event OnXmbV(var XmbRow) straight from the trigger, TX the table's event OnXmbVX(var XmbRow, var
//   xXmbRow) with Rec and xRec straight from the trigger, TP OnXmbV from the table procedure RaiseFromProc the trigger calls,
//   CD the event OnXmbCu(var XmbRow) of codeunit "XMB V Pub" through its procedure Raise(var XmbRow) the trigger calls, CP the
//   same through the table procedure RaiseCuFromProc. The trigger logs its Rec and xRec (Fld|Mark) before and after.
// Every subscriber logs its Rec (and its xRec parameter on OnXmbVX), calls the table procedure ReadX on its Rec (ReadX logs
//   Rec and its implicit xRec, P1), appends its tag and event to Rec.Mark (and to the xRec parameter's Mark with a leading x),
//   calls Rec.Modify(false) when Flag is MOD, then calls ReadX again (P2).
// Subscribers: "XMB V Static Sub" (StaticAutomatic, tag S, acts only on Mode S), "XMB V Manual Sub" (Manual, tag M plus the
//   instance id), "XMB V Manual SI Sub" (Manual + SingleInstance, tag I).
// BC versions: 27, 28, 29


table 78160 "XMB V Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Mode; Code[10]) { }
        field(3; Via; Code[10]) { }
        field(4; Flag; Code[10]) { }
        field(5; Fld; Text[30])
        {
            trigger OnValidate()
            begin
                if Via = '' then
                    exit;
                Lg.Add('T VAL pre rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
                case Via of
                    'TD':
                        OnXmbV(Rec);
                    'TX':
                        OnXmbVX(Rec, xRec);
                    'TP':
                        RaiseFromProc();
                    'CD':
                        CuPub.Raise(Rec);
                    'CP':
                        RaiseCuFromProc();
                end;
                Lg.Add('T VAL post rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
            end;
        }
        field(6; Mark; Text[250]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Lg: Codeunit "XMB Logger";
        CuPub: Codeunit "XMB V Pub";

    trigger OnInsert()
    begin
        if Via = '' then
            exit;
        Lg.Add('T INS pre rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
        case Via of
            'TD':
                OnXmbV(Rec);
            'TX':
                OnXmbVX(Rec, xRec);
            'TP':
                RaiseFromProc();
            'CD':
                CuPub.Raise(Rec);
            'CP':
                RaiseCuFromProc();
        end;
        Lg.Add('T INS post rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
    end;

    trigger OnModify()
    begin
        if Via = '' then
            exit;
        Lg.Add('T MOD pre rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
        case Via of
            'TD':
                OnXmbV(Rec);
            'TX':
                OnXmbVX(Rec, xRec);
            'TP':
                RaiseFromProc();
            'CD':
                CuPub.Raise(Rec);
            'CP':
                RaiseCuFromProc();
        end;
        Lg.Add('T MOD post rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
    end;

    trigger OnDelete()
    begin
        if Via = '' then
            exit;
        Lg.Add('T DEL pre rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
        case Via of
            'TD':
                OnXmbV(Rec);
            'TX':
                OnXmbVX(Rec, xRec);
            'TP':
                RaiseFromProc();
            'CD':
                CuPub.Raise(Rec);
            'CP':
                RaiseCuFromProc();
        end;
        Lg.Add('T DEL post rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
    end;

    // Reads the implicit xRec of the record it is called on.
    procedure ReadX(Tag: Text)
    begin
        Lg.Add(Tag + ' rec=' + Rec.Fld + '|' + Rec.Mark + ' x=' + xRec.Fld + '|' + xRec.Mark);
    end;

    procedure RaiseFromProc()
    begin
        OnXmbV(Rec);
    end;

    procedure RaiseCuFromProc()
    begin
        CuPub.Raise(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmbV(var XmbRow: Record "XMB V Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmbVX(var XmbRow: Record "XMB V Row"; var xXmbRow: Record "XMB V Row")
    begin
    end;
}

// Publishes an integration event of a codeunit with the record by var.
codeunit 78161 "XMB V Pub"
{
    procedure Raise(var XmbRow: Record "XMB V Row")
    begin
        OnXmbCu(XmbRow);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmbCu(var XmbRow: Record "XMB V Row")
    begin
    end;
}

// Static subscriber: acts only on rows with Mode S (so it stays silent in the manual-binding tests).
codeunit 78162 "XMB V Static Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"XMB V Row", 'OnXmbV', '', false, false)]
    local procedure SV(var XmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'S') then
            exit;
        Lg.Add('S' + ' V rec=' + XmbRow.Fld + '|' + XmbRow.Mark);
        XmbRow.ReadX('S' + ' V P1');
        XmbRow.Mark := XmbRow.Mark + 'S' + 'V;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('S' + ' V P2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB V Row", 'OnXmbVX', '', false, false)]
    local procedure SVX(var XmbRow: Record "XMB V Row"; var xXmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'S') then
            exit;
        Lg.Add('S' + ' VX rec=' + XmbRow.Fld + '|' + XmbRow.Mark + ' x=' + xXmbRow.Fld + '|' + xXmbRow.Mark);
        XmbRow.ReadX('S' + ' VX P1');
        XmbRow.Mark := XmbRow.Mark + 'S' + 'VX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'S' + 'VX;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('S' + ' VX P2');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XMB V Pub", 'OnXmbCu', '', false, false)]
    local procedure SCu(var XmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'S') then
            exit;
        Lg.Add('S' + ' CU rec=' + XmbRow.Fld + '|' + XmbRow.Mark);
        XmbRow.ReadX('S' + ' CU P1');
        XmbRow.Mark := XmbRow.Mark + 'S' + 'CU;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('S' + ' CU P2');
    end;
}

// Manual subscriber (not SingleInstance). Its tag is M plus the id the test gives the instance.
codeunit 78163 "XMB V Manual Sub"
{
    EventSubscriberInstance = Manual;

    var
        Id: Text;
        FireCount: Integer;

    procedure SetId(NewId: Text)
    begin
        Id := NewId;
    end;

    procedure Fired(): Integer
    begin
        exit(FireCount);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB V Row", 'OnXmbV', '', false, false)]
    local procedure SV(var XmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' V rec=' + XmbRow.Fld + '|' + XmbRow.Mark);
        XmbRow.ReadX('M' + Id + ' V P1');
        XmbRow.Mark := XmbRow.Mark + 'M' + Id + 'V;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('M' + Id + ' V P2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB V Row", 'OnXmbVX', '', false, false)]
    local procedure SVX(var XmbRow: Record "XMB V Row"; var xXmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' VX rec=' + XmbRow.Fld + '|' + XmbRow.Mark + ' x=' + xXmbRow.Fld + '|' + xXmbRow.Mark);
        XmbRow.ReadX('M' + Id + ' VX P1');
        XmbRow.Mark := XmbRow.Mark + 'M' + Id + 'VX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'M' + Id + 'VX;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('M' + Id + ' VX P2');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XMB V Pub", 'OnXmbCu', '', false, false)]
    local procedure SCu(var XmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' CU rec=' + XmbRow.Fld + '|' + XmbRow.Mark);
        XmbRow.ReadX('M' + Id + ' CU P1');
        XmbRow.Mark := XmbRow.Mark + 'M' + Id + 'CU;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('M' + Id + ' CU P2');
    end;
}

// Manual SingleInstance subscriber. Tag I.
codeunit 78164 "XMB V Manual SI Sub"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    var
        FireCount: Integer;

    procedure Reset()
    begin
        FireCount := 0;
    end;

    procedure Fired(): Integer
    begin
        exit(FireCount);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB V Row", 'OnXmbV', '', false, false)]
    local procedure SV(var XmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' V rec=' + XmbRow.Fld + '|' + XmbRow.Mark);
        XmbRow.ReadX('I' + ' V P1');
        XmbRow.Mark := XmbRow.Mark + 'I' + 'V;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('I' + ' V P2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB V Row", 'OnXmbVX', '', false, false)]
    local procedure SVX(var XmbRow: Record "XMB V Row"; var xXmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' VX rec=' + XmbRow.Fld + '|' + XmbRow.Mark + ' x=' + xXmbRow.Fld + '|' + xXmbRow.Mark);
        XmbRow.ReadX('I' + ' VX P1');
        XmbRow.Mark := XmbRow.Mark + 'I' + 'VX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'I' + 'VX;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('I' + ' VX P2');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XMB V Pub", 'OnXmbCu', '', false, false)]
    local procedure SCu(var XmbRow: Record "XMB V Row")
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' CU rec=' + XmbRow.Fld + '|' + XmbRow.Mark);
        XmbRow.ReadX('I' + ' CU P1');
        XmbRow.Mark := XmbRow.Mark + 'I' + 'CU;';
        if XmbRow.Flag = 'MOD' then
            XmbRow.Modify(false);
        XmbRow.ReadX('I' + ' CU P2');
    end;
}
