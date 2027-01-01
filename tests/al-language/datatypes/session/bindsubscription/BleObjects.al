// Fixtures of BleLastErrorTests.al: one subscriber codeunit per shape of BindSubscription / UnbindSubscription.
table 61980 "BLE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 61981 "BLE Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnPing()
    begin
    end;
}

codeunit 61982 "BLE Static"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BLE Publisher", 'OnPing', '', false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 61983 "BLE Static NoSubs"
{
}

codeunit 61984 "BLE Single Static"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BLE Publisher", 'OnPing', '', false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 61985 "BLE Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BLE Publisher", 'OnPing', '', false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 61986 "BLE Manual NoSubs"
{
    EventSubscriberInstance = Manual;
}

codeunit 61987 "BLE Single Manual"
{
    SingleInstance = true;
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BLE Publisher", 'OnPing', '', false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 61988 "BLE Manual Table"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"BLE Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertRow(var Rec: Record "BLE Row")
    begin
    end;
}

codeunit 61989 "BLE Runner"
{
    trigger OnRun()
    var
        Row: Record "BLE Row";
        Static: Codeunit "BLE Static";
        Bound: Boolean;
    begin
        Row.Id := 'RUN';
        Row.Insert();
        Bound := BindSubscription(Static);
    end;
}

// One instance of every shape. A fresh variable of this codeunit gives fresh instances.
codeunit 61990 "BLE Instances"
{
    var
        K1: Codeunit "BLE Static";
        K2: Codeunit "BLE Static NoSubs";
        K3: Codeunit "BLE Single Static";
        K4: Codeunit "BLE Manual";
        K5: Codeunit "BLE Manual NoSubs";
        K6: Codeunit "BLE Single Manual";
        K7: Codeunit "BLE Manual Table";

    procedure Stmt(Kind: Integer; IsBind: Boolean)
    begin
        if IsBind then
            case Kind of
                1: BindSubscription(K1);
                2: BindSubscription(K2);
                3: BindSubscription(K3);
                4: BindSubscription(K4);
                5: BindSubscription(K5);
                6: BindSubscription(K6);
                7: BindSubscription(K7);
            end
        else
            case Kind of
                1: UnbindSubscription(K1);
                2: UnbindSubscription(K2);
                3: UnbindSubscription(K3);
                4: UnbindSubscription(K4);
                5: UnbindSubscription(K5);
                6: UnbindSubscription(K6);
                7: UnbindSubscription(K7);
            end;
    end;

    procedure Bool(Kind: Integer; IsBind: Boolean) Ok: Boolean
    begin
        if IsBind then
            case Kind of
                1: Ok := BindSubscription(K1);
                2: Ok := BindSubscription(K2);
                3: Ok := BindSubscription(K3);
                4: Ok := BindSubscription(K4);
                5: Ok := BindSubscription(K5);
                6: Ok := BindSubscription(K6);
                7: Ok := BindSubscription(K7);
            end
        else
            case Kind of
                1: Ok := UnbindSubscription(K1);
                2: Ok := UnbindSubscription(K2);
                3: Ok := UnbindSubscription(K3);
                4: Ok := UnbindSubscription(K4);
                5: Ok := UnbindSubscription(K5);
                6: Ok := UnbindSubscription(K6);
                7: Ok := UnbindSubscription(K7);
            end;
    end;
}
