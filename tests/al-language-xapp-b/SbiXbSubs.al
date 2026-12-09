// Cross-app fixture of the probe for al-runner issue 10531 (a subscriber that names its publisher by object id, in a dependency app), app B.
// Tests: tests/al-language/events/subscriber-by-id/SbiMsTableTests.al. A table of its own (76272), a log (SingleInstance, used by that test codeunit
// only) and two subscriber codeunits: one subscribes to the Microsoft table 10 "Shipment Method", the other to the table 76272, each event twice, once
// by object id and once by name. The method names start with a letter that orders them (A to J); the form that sorts first alternates by event.
// The log records only while the test has started it.

table 76272 "LT SBI XB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 76273 "LT SBI XB Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Active: Boolean;

    procedure Start()
    begin
        Entries := '';
        Active := true;
    end;

    procedure Stop()
    begin
        Active := false;
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        if Active then
            Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

codeunit 76274 "LT SBI XB Ms Subs"
{
    [EventSubscriber(ObjectType::Table, 10, 'OnBeforeInsertEvent', '', false, false)]
    local procedure A_BeforeInsertId(var Rec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('A_BeforeInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shipment Method", 'OnBeforeInsertEvent', '', false, false)]
    local procedure B_BeforeInsertName(var Rec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('B_BeforeInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shipment Method", 'OnAfterInsertEvent', '', false, false)]
    local procedure C_AfterInsertName(var Rec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('C_AfterInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 10, 'OnAfterInsertEvent', '', false, false)]
    local procedure D_AfterInsertId(var Rec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('D_AfterInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 10, 'OnAfterModifyEvent', '', false, false)]
    local procedure E_AfterModifyId(var Rec: Record "Shipment Method"; var xRec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('E_AfterModifyId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shipment Method", 'OnAfterModifyEvent', '', false, false)]
    local procedure F_AfterModifyName(var Rec: Record "Shipment Method"; var xRec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('F_AfterModifyName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shipment Method", 'OnAfterDeleteEvent', '', false, false)]
    local procedure G_AfterDeleteName(var Rec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('G_AfterDeleteName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 10, 'OnAfterDeleteEvent', '', false, false)]
    local procedure H_AfterDeleteId(var Rec: Record "Shipment Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('H_AfterDeleteId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 10, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure I_AfterValidateId(var Rec: Record "Shipment Method"; var xRec: Record "Shipment Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('I_AfterValidateId(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shipment Method", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure J_AfterValidateName(var Rec: Record "Shipment Method"; var xRec: Record "Shipment Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('J_AfterValidateName(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

}

codeunit 76275 "LT SBI XB Own Subs"
{
    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeInsertEvent', '', false, false)]
    local procedure A_BeforeInsertId(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('A_BeforeInsertId(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure B_BeforeInsertName(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('B_BeforeInsertName(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure C_AfterInsertName(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('C_AfterInsertName(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterInsertEvent', '', false, false)]
    local procedure D_AfterInsertId(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('D_AfterInsertId(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterModifyEvent', '', false, false)]
    local procedure E_AfterModifyId(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('E_AfterModifyId(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure F_AfterModifyName(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('F_AfterModifyName(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure G_AfterDeleteName(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('G_AfterDeleteName(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterDeleteEvent', '', false, false)]
    local procedure H_AfterDeleteId(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('H_AfterDeleteId(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure I_AfterValidateId(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('I_AfterValidateId(' + Format(Rec.Id) + ',' + Rec.Name + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure J_AfterValidateName(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('J_AfterValidateName(' + Format(Rec.Id) + ',' + Rec.Name + ')');
    end;

}
