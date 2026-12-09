// Cross-app fixture of the probe for al-runner issue 10531 (a subscriber that names its publisher by object id, in a dependency app), app B.
// Tests: tests/al-language/events/subscriber-by-id/SbiMsTableTests.al. A table of its own (76272), a log (SingleInstance, used by that test codeunit
// only) and two subscriber codeunits: one subscribes to the Microsoft table 259 "Transport Method", the other to the table 76272, each event twice, once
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
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', false, false)]
    local procedure A_BeforeInsertId(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('A_BeforeInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', false, false)]
    local procedure B_BeforeInsertName(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('B_BeforeInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', false, false)]
    local procedure C_AfterInsertName(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('C_AfterInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', false, false)]
    local procedure D_AfterInsertId(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('D_AfterInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', false, false)]
    local procedure E_AfterModifyId(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('E_AfterModifyId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', false, false)]
    local procedure F_AfterModifyName(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('F_AfterModifyName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', false, false)]
    local procedure G_AfterDeleteName(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('G_AfterDeleteName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', false, false)]
    local procedure H_AfterDeleteId(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('H_AfterDeleteId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure I_AfterValidateId(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Log";
    begin
        L.Add('I_AfterValidateId(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure J_AfterValidateName(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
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

// The order probe: the subscribers of the app under test and of this app on ONE event (Transport Method OnBeforeInsertEvent and
// OnAfterInsertEvent), all writing to one log. The log records only the subscriber codes the test names.
codeunit 76290 "LT SBI XB Ord Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Codes: Text;

    procedure Start(NewCodes: Text)
    begin
        Entries := '';
        Codes := ',' + NewCodes + ',';
    end;

    procedure Stop()
    begin
        Entries := '';
        Codes := '';
    end;

    procedure Add(Code: Text; Entry: Text)
    begin
        if Codes = '' then
            exit;
        if StrPos(Codes, ',' + Code + ',') > 0 then
            Entries += Code + '.' + Entry + ';';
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

codeunit 76291 "LT SBI XB Ord Id"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DI', 'B(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', false, false)]
    local procedure AInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DI', 'A(' + Format(Rec.Code) + ')');
    end;

}

codeunit 76292 "LT SBI XB Ord Name"
{
    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DN', 'B(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', false, false)]
    local procedure AInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DN', 'A(' + Format(Rec.Code) + ')');
    end;

}

// Skip flags: the attribute's SkipOnMissingLicense and SkipOnMissingPermission are true, true. One subscriber by id, one by name.
codeunit 76293 "LT SBI XB Skip Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeModifyEvent', '', true, true)]
    local procedure ModifyId(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DSI', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeModifyEvent', '', true, true)]
    local procedure ModifyName(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DSN', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;
}

// Skip flags true, true on the other events (see the app under test, SbiMsTableTests.al): codes DEI and DEN.
codeunit 76297 "LT SBI XB Skip Ev Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', true, true)]
    local procedure BeforeInsertDEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEI', 'BeforeInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', true, true)]
    local procedure BeforeInsertDEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEN', 'BeforeInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', true, true)]
    local procedure AfterInsertDEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEI', 'AfterInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', true, true)]
    local procedure AfterInsertDEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEN', 'AfterInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', true, true)]
    local procedure AfterModifyDEI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEI', 'AfterModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', true, true)]
    local procedure AfterModifyDEN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEN', 'AfterModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeDeleteEvent', '', true, true)]
    local procedure BeforeDeleteDEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEI', 'BeforeDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeDeleteEvent', '', true, true)]
    local procedure BeforeDeleteDEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEN', 'BeforeDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', true, true)]
    local procedure AfterDeleteDEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEI', 'AfterDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', true, true)]
    local procedure AfterDeleteDEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEN', 'AfterDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', true, true)]
    local procedure AfterValidateDEI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEI', 'AfterValidate(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', true, true)]
    local procedure AfterValidateDEN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DEN', 'AfterValidate(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;
}

// Mixed skip flags on OnBeforeModify: true, false (codes DTFI, DTFN) and false, true (DFTI, DFTN).
codeunit 76298 "LT SBI XB Skip Mixed Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeModifyEvent', '', true, false)]
    local procedure BeforeModifyDTFI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DTFI', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeModifyEvent', '', true, false)]
    local procedure BeforeModifyDTFN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DTFN', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeModifyEvent', '', false, true)]
    local procedure BeforeModifyDFTI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DFTI', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeModifyEvent', '', false, true)]
    local procedure BeforeModifyDFTN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('DFTN', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;
}


// Order probe 2 (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): one subscriber per event, by id, dependency app.
codeunit 76299 "LT SBI XB Ord2 Id"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterValidate(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('XI', 'V(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('XI', 'M(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('XI', 'D(' + Format(Rec.Code) + ')');
    end;
}

// Order probe 2 (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): one subscriber per event, by name, dependency app.
codeunit 76300 "LT SBI XB Ord2 Name"
{
    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterValidate(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('XN', 'V(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('XN', 'M(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('XN', 'D(' + Format(Rec.Code) + ')');
    end;
}

