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

codeunit 79661 "LT SBI XB Ord Name"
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
codeunit 79662 "LT SBI XB Skip Subs"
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

// Round 3. Order probe on the dependency's OWN table 76272: one subscriber codeunit per form (by id TDI, by name TDN), each on all seven events
// (OnBeforeInsert, OnAfterInsert, OnBeforeModify, OnAfterModify, OnBeforeDelete, OnAfterDelete, OnAfterValidate of Name), one shared log (Ord Log).
codeunit 79663 "LT SBI XB Tord Id"
{
    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BITDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'BI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterInsertEvent', '', false, false)]
    local procedure AITDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'AI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeModifyEvent', '', false, false)]
    local procedure BMTDI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterModifyEvent', '', false, false)]
    local procedure AMTDI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'AM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BDTDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'BD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterDeleteEvent', '', false, false)]
    local procedure ADTDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'AD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AVTDI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDI', 'AV(' + Format(Rec.Id) + ',' + Rec.Name + ')');
    end;
}

codeunit 79664 "LT SBI XB Tord Name"
{
    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BITDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'BI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AITDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'AI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BMTDN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AMTDN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'AM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BDTDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'BD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure ADTDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'AD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AVTDN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TDN', 'AV(' + Format(Rec.Id) + ',' + Rec.Name + ')');
    end;
}

// Skip flags true, true on table 76272, all seven events, by id (TSDI) and by name (TSDN).
codeunit 79665 "LT SBI XB Tskip Subs"
{
    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeInsertEvent', '', true, true)]
    local procedure BITSDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'BI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterInsertEvent', '', true, true)]
    local procedure AITSDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'AI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeModifyEvent', '', true, true)]
    local procedure BMTSDI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterModifyEvent', '', true, true)]
    local procedure AMTSDI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'AM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeDeleteEvent', '', true, true)]
    local procedure BDTSDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'BD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterDeleteEvent', '', true, true)]
    local procedure ADTSDI(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'AD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnAfterValidateEvent', 'Name', true, true)]
    local procedure AVTSDI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDI', 'AV(' + Format(Rec.Id) + ',' + Rec.Name + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeInsertEvent', '', true, true)]
    local procedure BITSDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'BI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterInsertEvent', '', true, true)]
    local procedure AITSDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'AI(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeModifyEvent', '', true, true)]
    local procedure BMTSDN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterModifyEvent', '', true, true)]
    local procedure AMTSDN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'AM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeDeleteEvent', '', true, true)]
    local procedure BDTSDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'BD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterDeleteEvent', '', true, true)]
    local procedure ADTSDN(var Rec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'AD(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnAfterValidateEvent', 'Name', true, true)]
    local procedure AVTSDN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TSDN', 'AV(' + Format(Rec.Id) + ',' + Rec.Name + ')');
    end;
}

// Mixed skip flags on table 76272 OnBeforeModify: true, false (TMDTFI, TMDTFN) and false, true (TMDFTI, TMDFTN).
codeunit 79666 "LT SBI XB Tmix Subs"
{
    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeModifyEvent', '', true, false)]
    local procedure BeforeModifyTMDTFI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TMDTFI', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeModifyEvent', '', true, false)]
    local procedure BeforeModifyTMDTFN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TMDTFN', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 76272, 'OnBeforeModifyEvent', '', false, true)]
    local procedure BeforeModifyTMDFTI(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TMDFTI', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SBI XB Row", 'OnBeforeModifyEvent', '', false, true)]
    local procedure BeforeModifyTMDFTN(var Rec: Record "LT SBI XB Row"; var xRec: Record "LT SBI XB Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('TMDFTN', 'BM(' + Format(Rec.Id) + ',' + Format(RunTrigger) + ')');
    end;
}

// Skip flags false, false (the default) on OnBeforeDelete of table 259, by id (GDI) and by name (GDN).
codeunit 79667 "LT SBI XB Bdel Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDeleteGDI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('GDI', 'BD(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDeleteGDN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('GDN', 'BD(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;
}
