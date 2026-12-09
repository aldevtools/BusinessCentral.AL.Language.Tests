// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures used: tests/al-language-xapp-b/SbiXbSubs.al (table 76272, logs 76273 and 76290, subscribers 76274, 76275 and 76291 to 76293), the log,
//   subscribers and order and skip subscribers below (76276, 76277, 76286, 76287, 76294 to 76296), Probe Observer (69160).
// Probe (al-runner issue 10531, follow-up of issue 8470): is a subscriber that names its publisher by object id called for the events of a
//   Microsoft table (table 259 "Transport Method", [EventSubscriber(ObjectType::Table, 259, ...)]; no other corpus test uses this table), and is it
//   called the same way as the subscriber that names the table, in the app under test and in a dependency app (the cross-app fixture app B)?
//   Events: OnBeforeInsertEvent, OnAfterInsertEvent, OnAfterModifyEvent, OnAfterDeleteEvent and OnAfterValidateEvent of a field, with RunTrigger
//   true and false, on a temporary record and on a stored record (deleted again at the end). The same events of a table of the dependency app
//   (76272). Order within one codeunit, and across the two apps on one event (OnBeforeInsertEvent and OnAfterInsertEvent), for every pair of
//   forms (id, name) and with the codeunit ids of the app under test below and above those of the dependency. The attribute with
//   SkipOnMissingLicense = true and SkipOnMissingPermission = true, on a subscriber by id and by name, in both apps.
// Facts (BC 27, 28 and 29 gave the same): see the Expect lines. A subscriber written by object id is called exactly as the subscriber that
//   names the table, with the same record and the same RunTrigger, for a temporary and a stored record, in the app under test and in the
//   dependency app. The events are raised for Insert(false), Modify(false) and Delete(false) as well. The subscribers of one codeunit run in the
//   alphabetical order of their method names, whichever form each one uses. Across the apps on one event the subscribers of the dependency
//   app run first, then those of the app under test, each app by codeunit id, whatever the forms and whatever the codeunit ids of the two apps.
//   Skip flags true, true do not change any of this: not on OnBeforeInsert, OnAfterInsert, OnAfterValidate, OnAfterModify, OnBeforeDelete and
//   OnAfterDelete either. Mixed flags (true, false and false, true) on OnBeforeModify: all four subscribers of each app are called, in the same
//   order as with true, true. The cross-app order (dependency app first, then the app under test, whatever the forms and the codeunit ids)
//   also holds on OnAfterValidateEvent, OnAfterModifyEvent and OnAfterDeleteEvent.
// Probe: written against a local BC service tier; every literal asserted below is what BC produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 27 - 29

codeunit 76276 "LT SBI MS Log"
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

codeunit 76277 "LT SBI MS Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', false, false)]
    local procedure A_BeforeInsertId(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('A_BeforeInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', false, false)]
    local procedure B_BeforeInsertName(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('B_BeforeInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', false, false)]
    local procedure C_AfterInsertName(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('C_AfterInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', false, false)]
    local procedure D_AfterInsertId(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('D_AfterInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', false, false)]
    local procedure E_AfterModifyId(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('E_AfterModifyId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', false, false)]
    local procedure F_AfterModifyName(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('F_AfterModifyName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', false, false)]
    local procedure G_AfterDeleteName(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('G_AfterDeleteName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', false, false)]
    local procedure H_AfterDeleteId(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('H_AfterDeleteId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure I_AfterValidateId(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('I_AfterValidateId(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure J_AfterValidateName(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('J_AfterValidateName(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

}

// Order probe (the dependency app has codeunits 76291 and 76292 on the same events): app codeunit ids below (Lo) and above (Hi) them.
codeunit 76286 "LT SBI MS Ord Id Lo"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AIL', 'B(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', false, false)]
    local procedure AInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AIL', 'A(' + Format(Rec.Code) + ')');
    end;
}

codeunit 76287 "LT SBI MS Ord Name Lo"
{
    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ANL', 'B(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', false, false)]
    local procedure AInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ANL', 'A(' + Format(Rec.Code) + ')');
    end;
}

codeunit 76294 "LT SBI MS Ord Id Hi"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', false, false)]
    local procedure BInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AIH', 'B(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', false, false)]
    local procedure AInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AIH', 'A(' + Format(Rec.Code) + ')');
    end;
}

codeunit 76295 "LT SBI MS Ord Name Hi"
{
    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ANH', 'B(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', false, false)]
    local procedure AInsert(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ANH', 'A(' + Format(Rec.Code) + ')');
    end;
}

codeunit 76296 "LT SBI MS Skip Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeModifyEvent', '', true, true)]
    local procedure ModifyId(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ASI', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeModifyEvent', '', true, true)]
    local procedure ModifyName(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ASN', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;
}

// Skip flags true, true on the other events: OnBeforeInsert, OnAfterInsert, OnAfterModify, OnBeforeDelete, OnAfterDelete, OnAfterValidate (Description), by id and by name. Codes ASI and ASN.
codeunit 76279 "LT SBI MS Skip Ev Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeInsertEvent', '', true, true)]
    local procedure BeforeInsertAEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEI', 'BeforeInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeInsertEvent', '', true, true)]
    local procedure BeforeInsertAEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEN', 'BeforeInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterInsertEvent', '', true, true)]
    local procedure AfterInsertAEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEI', 'AfterInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterInsertEvent', '', true, true)]
    local procedure AfterInsertAEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEN', 'AfterInsert(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', true, true)]
    local procedure AfterModifyAEI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEI', 'AfterModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', true, true)]
    local procedure AfterModifyAEN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEN', 'AfterModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeDeleteEvent', '', true, true)]
    local procedure BeforeDeleteAEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEI', 'BeforeDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeDeleteEvent', '', true, true)]
    local procedure BeforeDeleteAEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEN', 'BeforeDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', true, true)]
    local procedure AfterDeleteAEI(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEI', 'AfterDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', true, true)]
    local procedure AfterDeleteAEN(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEN', 'AfterDelete(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', true, true)]
    local procedure AfterValidateAEI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEI', 'AfterValidate(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', true, true)]
    local procedure AfterValidateAEN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AEN', 'AfterValidate(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;
}

// Mixed skip flags on OnBeforeModify, by id and by name: SkipOnMissingLicense, SkipOnMissingPermission = true, false (codes ATFI, ATFN) and false, true (AFTI, AFTN).
codeunit 76280 "LT SBI MS Skip Mixed Subs"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeModifyEvent', '', true, false)]
    local procedure BeforeModifyATFI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ATFI', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeModifyEvent', '', true, false)]
    local procedure BeforeModifyATFN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ATFN', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnBeforeModifyEvent', '', false, true)]
    local procedure BeforeModifyAFTI(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AFTI', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnBeforeModifyEvent', '', false, true)]
    local procedure BeforeModifyAFTN(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('AFTN', 'BeforeModify(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;
}

// Order probe 2 (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): one subscriber per event, by id, app codeunit id below the dependency's.
codeunit 76281 "LT SBI MS Ord2 Id Lo"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterValidate(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('OIL', 'V(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('OIL', 'M(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('OIL', 'D(' + Format(Rec.Code) + ')');
    end;
}

// Order probe 2 (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): one subscriber per event, by name, app codeunit id below.
codeunit 76282 "LT SBI MS Ord2 Name Lo"
{
    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterValidate(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ONL', 'V(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ONL', 'M(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ONL', 'D(' + Format(Rec.Code) + ')');
    end;
}

// Order probe 2 (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): one subscriber per event, by id, app codeunit id above.
codeunit 76301 "LT SBI MS Ord2 Id Hi"
{
    [EventSubscriber(ObjectType::Table, 259, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterValidate(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('OIH', 'V(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('OIH', 'M(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 259, 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('OIH', 'D(' + Format(Rec.Code) + ')');
    end;
}

// Order probe 2 (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): one subscriber per event, by name, app codeunit id above.
codeunit 76302 "LT SBI MS Ord2 Name Hi"
{
    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterValidate(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ONH', 'V(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "Transport Method"; var xRec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ONH', 'M(' + Format(Rec.Code) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transport Method", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "Transport Method"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Add('ONH', 'D(' + Format(Rec.Code) + ')');
    end;
}

codeunit 76278 "LT SBI MS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Start(Dep: Boolean)
    var
        AppLog: Codeunit "LT SBI MS Log";
        DepLog: Codeunit "LT SBI XB Log";
    begin
        if Dep then
            DepLog.Start()
        else
            AppLog.Start();
    end;

    local procedure Stop(Dep: Boolean)
    var
        AppLog: Codeunit "LT SBI MS Log";
        DepLog: Codeunit "LT SBI XB Log";
    begin
        if Dep then
            DepLog.Stop()
        else
            AppLog.Stop();
    end;

    local procedure Take(Dep: Boolean): Text
    var
        AppLog: Codeunit "LT SBI MS Log";
        DepLog: Codeunit "LT SBI XB Log";
    begin
        if Dep then
            exit(DepLog.Take());
        exit(AppLog.Take());
    end;

    local procedure CleanMethods()
    var
        Method: Record "Transport Method";
    begin
        Method.SetFilter(Code, 'SBI*|ORD*|SKP*');
        Method.DeleteAll(false);
    end;

    // The five events on a Transport Method record (temporary or stored), RunTrigger true and false. Dep: the subscribers of the dependency app.
    local procedure FiveEvents(var Method: Record "Transport Method"; Dep: Boolean; var Observer: Codeunit "Probe Observer")
    begin
        Start(Dep);
        Method.Code := 'SBI1';
        Method.Insert(true);
        Observer.Observe('insert true', Take(Dep));
        Method.Code := 'SBI2';
        Method.Insert(false);
        Observer.Observe('insert false', Take(Dep));
        Method.Validate(Description, 'd1');
        Observer.Observe('validate', Take(Dep));
        Method.Modify(true);
        Observer.Observe('modify true', Take(Dep));
        Method.Modify(false);
        Observer.Observe('modify false', Take(Dep));
        Method.Delete(true);
        Observer.Observe('delete true', Take(Dep));
        Method.Code := 'SBI1';
        Method.Delete(false);
        Observer.Observe('delete false', Take(Dep));
        Stop(Dep);
    end;

    [Test]
    procedure MsTable_AppUnderTest_Temporary_ByIdAndName_Events()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        FiveEvents(Method, false, Observer);
        Observer.Expect('insert true', 'A_BeforeInsertId(SBI1,Yes);B_BeforeInsertName(SBI1,Yes);C_AfterInsertName(SBI1,Yes);D_AfterInsertId(SBI1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(SBI2,No);B_BeforeInsertName(SBI2,No);C_AfterInsertName(SBI2,No);D_AfterInsertId(SBI2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(SBI2,d1);J_AfterValidateName(SBI2,d1);');
        Observer.Expect('modify true', 'E_AfterModifyId(SBI2,Yes);F_AfterModifyName(SBI2,Yes);');
        Observer.Expect('modify false', 'E_AfterModifyId(SBI2,No);F_AfterModifyName(SBI2,No);');
        Observer.Expect('delete true', 'G_AfterDeleteName(SBI2,Yes);H_AfterDeleteId(SBI2,Yes);');
        Observer.Expect('delete false', 'G_AfterDeleteName(SBI1,No);H_AfterDeleteId(SBI1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_DependencyApp_Temporary_ByIdAndName_Events()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        FiveEvents(Method, true, Observer);
        Observer.Expect('insert true', 'A_BeforeInsertId(SBI1,Yes);B_BeforeInsertName(SBI1,Yes);C_AfterInsertName(SBI1,Yes);D_AfterInsertId(SBI1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(SBI2,No);B_BeforeInsertName(SBI2,No);C_AfterInsertName(SBI2,No);D_AfterInsertId(SBI2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(SBI2,d1);J_AfterValidateName(SBI2,d1);');
        Observer.Expect('modify true', 'E_AfterModifyId(SBI2,Yes);F_AfterModifyName(SBI2,Yes);');
        Observer.Expect('modify false', 'E_AfterModifyId(SBI2,No);F_AfterModifyName(SBI2,No);');
        Observer.Expect('delete true', 'G_AfterDeleteName(SBI2,Yes);H_AfterDeleteId(SBI2,Yes);');
        Observer.Expect('delete false', 'G_AfterDeleteName(SBI1,No);H_AfterDeleteId(SBI1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_AppUnderTest_Stored_ByIdAndName_Events()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        FiveEvents(Method, false, Observer);
        CleanMethods();
        Observer.Expect('insert true', 'A_BeforeInsertId(SBI1,Yes);B_BeforeInsertName(SBI1,Yes);C_AfterInsertName(SBI1,Yes);D_AfterInsertId(SBI1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(SBI2,No);B_BeforeInsertName(SBI2,No);C_AfterInsertName(SBI2,No);D_AfterInsertId(SBI2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(SBI2,d1);J_AfterValidateName(SBI2,d1);');
        Observer.Expect('modify true', 'E_AfterModifyId(SBI2,Yes);F_AfterModifyName(SBI2,Yes);');
        Observer.Expect('modify false', 'E_AfterModifyId(SBI2,No);F_AfterModifyName(SBI2,No);');
        Observer.Expect('delete true', 'G_AfterDeleteName(SBI2,Yes);H_AfterDeleteId(SBI2,Yes);');
        Observer.Expect('delete false', 'G_AfterDeleteName(SBI1,No);H_AfterDeleteId(SBI1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_DependencyApp_Stored_ByIdAndName_Events()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        FiveEvents(Method, true, Observer);
        CleanMethods();
        Observer.Expect('insert true', 'A_BeforeInsertId(SBI1,Yes);B_BeforeInsertName(SBI1,Yes);C_AfterInsertName(SBI1,Yes);D_AfterInsertId(SBI1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(SBI2,No);B_BeforeInsertName(SBI2,No);C_AfterInsertName(SBI2,No);D_AfterInsertId(SBI2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(SBI2,d1);J_AfterValidateName(SBI2,d1);');
        Observer.Expect('modify true', 'E_AfterModifyId(SBI2,Yes);F_AfterModifyName(SBI2,Yes);');
        Observer.Expect('modify false', 'E_AfterModifyId(SBI2,No);F_AfterModifyName(SBI2,No);');
        Observer.Expect('delete true', 'G_AfterDeleteName(SBI2,Yes);H_AfterDeleteId(SBI2,Yes);');
        Observer.Expect('delete false', 'G_AfterDeleteName(SBI1,No);H_AfterDeleteId(SBI1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTable_DependencyApp_Temporary_ByIdAndName_Events()
    var
        Row: Record "LT SBI XB Row" temporary;
        L: Codeunit "LT SBI XB Log";
        Observer: Codeunit "Probe Observer";
    begin
        L.Start();
        Row.Id := 1;
        Row.Insert(true);
        Observer.Observe('insert true', L.Take());
        Row.Id := 2;
        Row.Insert(false);
        Observer.Observe('insert false', L.Take());
        Row.Validate(Name, 'n1');
        Observer.Observe('validate', L.Take());
        Row.Modify(true);
        Observer.Observe('modify true', L.Take());
        Row.Modify(false);
        Observer.Observe('modify false', L.Take());
        Row.Delete(true);
        Observer.Observe('delete true', L.Take());
        Row.Id := 1;
        Row.Delete(false);
        Observer.Observe('delete false', L.Take());
        L.Stop();
        Observer.Expect('insert true', 'A_BeforeInsertId(1,Yes);B_BeforeInsertName(1,Yes);C_AfterInsertName(1,Yes);D_AfterInsertId(1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(2,No);B_BeforeInsertName(2,No);C_AfterInsertName(2,No);D_AfterInsertId(2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(2,n1);J_AfterValidateName(2,n1);');
        Observer.Expect('modify true', 'E_AfterModifyId(2,Yes);F_AfterModifyName(2,Yes);');
        Observer.Expect('modify false', 'E_AfterModifyId(2,No);F_AfterModifyName(2,No);');
        Observer.Expect('delete true', 'G_AfterDeleteName(2,Yes);H_AfterDeleteId(2,Yes);');
        Observer.Expect('delete false', 'G_AfterDeleteName(1,No);H_AfterDeleteId(1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTable_DependencyApp_Stored_ByIdAndName_Events()
    var
        Row: Record "LT SBI XB Row";
        L: Codeunit "LT SBI XB Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        L.Start();
        Row.Id := 1;
        Row.Insert(true);
        Observer.Observe('insert true', L.Take());
        Row.Id := 2;
        Row.Insert(false);
        Observer.Observe('insert false', L.Take());
        Row.Validate(Name, 'n1');
        Observer.Observe('validate', L.Take());
        Row.Modify(true);
        Observer.Observe('modify true', L.Take());
        Row.Modify(false);
        Observer.Observe('modify false', L.Take());
        Row.Delete(true);
        Observer.Observe('delete true', L.Take());
        Row.Id := 1;
        Row.Delete(false);
        Observer.Observe('delete false', L.Take());
        L.Stop();
        Row.DeleteAll();
        Observer.Expect('insert true', 'A_BeforeInsertId(1,Yes);B_BeforeInsertName(1,Yes);C_AfterInsertName(1,Yes);D_AfterInsertId(1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(2,No);B_BeforeInsertName(2,No);C_AfterInsertName(2,No);D_AfterInsertId(2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(2,n1);J_AfterValidateName(2,n1);');
        Observer.Expect('modify true', 'E_AfterModifyId(2,Yes);F_AfterModifyName(2,Yes);');
        Observer.Expect('modify false', 'E_AfterModifyId(2,No);F_AfterModifyName(2,No);');
        Observer.Expect('delete true', 'G_AfterDeleteName(2,Yes);H_AfterDeleteId(2,Yes);');
        Observer.Expect('delete false', 'G_AfterDeleteName(1,No);H_AfterDeleteId(1,No);');
        Observer.Verify();
    end;

    // One event (Transport Method insert), the subscribers of both apps in one log. Pairs: app form and codeunit id (Lo below, Hi above the
    // dependency codeunits 76291 and 76292) with the dependency form.
    local procedure OrderPairs(var Method: Record "Transport Method"; var Observer: Codeunit "Probe Observer")
    var
        L: Codeunit "LT SBI XB Ord Log";
        AppCodes: List of [Text];
        DepCodes: List of [Text];
        AppCode: Text;
        DepCode: Text;
        n: Integer;
    begin
        AppCodes.Add('AIL');
        AppCodes.Add('ANL');
        AppCodes.Add('AIH');
        AppCodes.Add('ANH');
        DepCodes.Add('DI');
        DepCodes.Add('DN');
        foreach AppCode in AppCodes do
            foreach DepCode in DepCodes do begin
                n += 1;
                L.Start(AppCode + ',' + DepCode);
                Method.Code := 'ORD' + Format(n);
                Method.Insert(true);
                Observer.Observe(AppCode + '+' + DepCode, L.Take());
                Method.Delete(false);
            end;
        L.Start('AIL,ANL,AIH,ANH,DI,DN');
        Method.Code := 'ORD9';
        Method.Insert(true);
        Observer.Observe('all six', L.Take());
        Method.Delete(false);
        L.Stop();
    end;

    [Test]
    procedure MsTable_CrossApp_SameEvent_Order_Temporary()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        OrderPairs(Method, Observer);
        Observer.Expect('AIL+DI', 'DI.B(ORD1);AIL.B(ORD1);DI.A(ORD1);AIL.A(ORD1);');
        Observer.Expect('AIL+DN', 'DN.B(ORD2);AIL.B(ORD2);DN.A(ORD2);AIL.A(ORD2);');
        Observer.Expect('ANL+DI', 'DI.B(ORD3);ANL.B(ORD3);DI.A(ORD3);ANL.A(ORD3);');
        Observer.Expect('ANL+DN', 'DN.B(ORD4);ANL.B(ORD4);DN.A(ORD4);ANL.A(ORD4);');
        Observer.Expect('AIH+DI', 'DI.B(ORD5);AIH.B(ORD5);DI.A(ORD5);AIH.A(ORD5);');
        Observer.Expect('AIH+DN', 'DN.B(ORD6);AIH.B(ORD6);DN.A(ORD6);AIH.A(ORD6);');
        Observer.Expect('ANH+DI', 'DI.B(ORD7);ANH.B(ORD7);DI.A(ORD7);ANH.A(ORD7);');
        Observer.Expect('ANH+DN', 'DN.B(ORD8);ANH.B(ORD8);DN.A(ORD8);ANH.A(ORD8);');
        Observer.Expect('all six', 'DI.B(ORD9);DN.B(ORD9);AIL.B(ORD9);ANL.B(ORD9);AIH.B(ORD9);ANH.B(ORD9);DI.A(ORD9);DN.A(ORD9);AIL.A(ORD9);ANL.A(ORD9);AIH.A(ORD9);ANH.A(ORD9);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_CrossApp_SameEvent_Order_Stored()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        OrderPairs(Method, Observer);
        CleanMethods();
        Observer.Expect('AIL+DI', 'DI.B(ORD1);AIL.B(ORD1);DI.A(ORD1);AIL.A(ORD1);');
        Observer.Expect('AIL+DN', 'DN.B(ORD2);AIL.B(ORD2);DN.A(ORD2);AIL.A(ORD2);');
        Observer.Expect('ANL+DI', 'DI.B(ORD3);ANL.B(ORD3);DI.A(ORD3);ANL.A(ORD3);');
        Observer.Expect('ANL+DN', 'DN.B(ORD4);ANL.B(ORD4);DN.A(ORD4);ANL.A(ORD4);');
        Observer.Expect('AIH+DI', 'DI.B(ORD5);AIH.B(ORD5);DI.A(ORD5);AIH.A(ORD5);');
        Observer.Expect('AIH+DN', 'DN.B(ORD6);AIH.B(ORD6);DN.A(ORD6);AIH.A(ORD6);');
        Observer.Expect('ANH+DI', 'DI.B(ORD7);ANH.B(ORD7);DI.A(ORD7);ANH.A(ORD7);');
        Observer.Expect('ANH+DN', 'DN.B(ORD8);ANH.B(ORD8);DN.A(ORD8);ANH.A(ORD8);');
        Observer.Expect('all six', 'DI.B(ORD9);DN.B(ORD9);AIL.B(ORD9);ANL.B(ORD9);AIH.B(ORD9);ANH.B(ORD9);DI.A(ORD9);DN.A(ORD9);AIL.A(ORD9);ANL.A(ORD9);AIH.A(ORD9);ANH.A(ORD9);');
        Observer.Verify();
    end;

    // Subscriber attribute with SkipOnMissingLicense = true and SkipOnMissingPermission = true, on OnBeforeModifyEvent, by id and by name,
    // in the app under test (ASI, ASN) and in the dependency app (DSI, DSN).
    local procedure SkipFlags(var Method: Record "Transport Method"; var Observer: Codeunit "Probe Observer")
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        Method.Code := 'SKP1';
        Method.Insert(false);
        L.Start('ASI,ASN,DSI,DSN');
        Method.Description := 'd1';
        Method.Modify(true);
        Observer.Observe('modify true', L.Take());
        Method.Modify(false);
        Observer.Observe('modify false', L.Take());
        L.Stop();
        Method.Delete(false);
    end;

    [Test]
    procedure MsTable_SkipFlagsTrue_Temporary()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        SkipFlags(Method, Observer);
        Observer.Expect('modify true', 'DSI.BeforeModify(SKP1,Yes);DSN.BeforeModify(SKP1,Yes);ASI.BeforeModify(SKP1,Yes);ASN.BeforeModify(SKP1,Yes);');
        Observer.Expect('modify false', 'DSI.BeforeModify(SKP1,No);DSN.BeforeModify(SKP1,No);ASI.BeforeModify(SKP1,No);ASN.BeforeModify(SKP1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_SkipFlagsTrue_Stored()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        SkipFlags(Method, Observer);
        CleanMethods();
        Observer.Expect('modify true', 'DSI.BeforeModify(SKP1,Yes);DSN.BeforeModify(SKP1,Yes);ASI.BeforeModify(SKP1,Yes);ASN.BeforeModify(SKP1,Yes);');
        Observer.Expect('modify false', 'DSI.BeforeModify(SKP1,No);DSN.BeforeModify(SKP1,No);ASI.BeforeModify(SKP1,No);ASN.BeforeModify(SKP1,No);');
        Observer.Verify();
    end;

    // The other events with SkipOnMissingLicense = true and SkipOnMissingPermission = true: the six subscribers per form of both apps in one log.
    local procedure SkipOtherEvents(var Method: Record "Transport Method"; var Observer: Codeunit "Probe Observer")
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        L.Start('AEI,AEN,DEI,DEN');
        Method.Code := 'SKP1';
        Method.Insert(true);
        Observer.Observe('insert true', L.Take());
        Method.Code := 'SKP2';
        Method.Insert(false);
        Observer.Observe('insert false', L.Take());
        Method.Validate(Description, 'd1');
        Observer.Observe('validate', L.Take());
        Method.Modify(true);
        Observer.Observe('modify true', L.Take());
        Method.Modify(false);
        Observer.Observe('modify false', L.Take());
        Method.Delete(true);
        Observer.Observe('delete true', L.Take());
        Method.Code := 'SKP1';
        Method.Delete(false);
        Observer.Observe('delete false', L.Take());
        L.Stop();
    end;

    [Test]
    procedure MsTable_SkipFlagsTrue_OtherEvents_Temporary()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        SkipOtherEvents(Method, Observer);
        Observer.Expect('insert true', 'DEI.BeforeInsert(SKP1,Yes);DEN.BeforeInsert(SKP1,Yes);AEI.BeforeInsert(SKP1,Yes);AEN.BeforeInsert(SKP1,Yes);DEI.AfterInsert(SKP1,Yes);DEN.AfterInsert(SKP1,Yes);AEI.AfterInsert(SKP1,Yes);AEN.AfterInsert(SKP1,Yes);');
        Observer.Expect('insert false', 'DEI.BeforeInsert(SKP2,No);DEN.BeforeInsert(SKP2,No);AEI.BeforeInsert(SKP2,No);AEN.BeforeInsert(SKP2,No);DEI.AfterInsert(SKP2,No);DEN.AfterInsert(SKP2,No);AEI.AfterInsert(SKP2,No);AEN.AfterInsert(SKP2,No);');
        Observer.Expect('validate', 'DEI.AfterValidate(SKP2,d1);DEN.AfterValidate(SKP2,d1);AEI.AfterValidate(SKP2,d1);AEN.AfterValidate(SKP2,d1);');
        Observer.Expect('modify true', 'DEI.AfterModify(SKP2,Yes);DEN.AfterModify(SKP2,Yes);AEI.AfterModify(SKP2,Yes);AEN.AfterModify(SKP2,Yes);');
        Observer.Expect('modify false', 'DEI.AfterModify(SKP2,No);DEN.AfterModify(SKP2,No);AEI.AfterModify(SKP2,No);AEN.AfterModify(SKP2,No);');
        Observer.Expect('delete true', 'DEI.BeforeDelete(SKP2,Yes);DEN.BeforeDelete(SKP2,Yes);AEI.BeforeDelete(SKP2,Yes);AEN.BeforeDelete(SKP2,Yes);DEI.AfterDelete(SKP2,Yes);DEN.AfterDelete(SKP2,Yes);AEI.AfterDelete(SKP2,Yes);AEN.AfterDelete(SKP2,Yes);');
        Observer.Expect('delete false', 'DEI.BeforeDelete(SKP1,No);DEN.BeforeDelete(SKP1,No);AEI.BeforeDelete(SKP1,No);AEN.BeforeDelete(SKP1,No);DEI.AfterDelete(SKP1,No);DEN.AfterDelete(SKP1,No);AEI.AfterDelete(SKP1,No);AEN.AfterDelete(SKP1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_SkipFlagsTrue_OtherEvents_Stored()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        SkipOtherEvents(Method, Observer);
        CleanMethods();
        Observer.Expect('insert true', 'DEI.BeforeInsert(SKP1,Yes);DEN.BeforeInsert(SKP1,Yes);AEI.BeforeInsert(SKP1,Yes);AEN.BeforeInsert(SKP1,Yes);DEI.AfterInsert(SKP1,Yes);DEN.AfterInsert(SKP1,Yes);AEI.AfterInsert(SKP1,Yes);AEN.AfterInsert(SKP1,Yes);');
        Observer.Expect('insert false', 'DEI.BeforeInsert(SKP2,No);DEN.BeforeInsert(SKP2,No);AEI.BeforeInsert(SKP2,No);AEN.BeforeInsert(SKP2,No);DEI.AfterInsert(SKP2,No);DEN.AfterInsert(SKP2,No);AEI.AfterInsert(SKP2,No);AEN.AfterInsert(SKP2,No);');
        Observer.Expect('validate', 'DEI.AfterValidate(SKP2,d1);DEN.AfterValidate(SKP2,d1);AEI.AfterValidate(SKP2,d1);AEN.AfterValidate(SKP2,d1);');
        Observer.Expect('modify true', 'DEI.AfterModify(SKP2,Yes);DEN.AfterModify(SKP2,Yes);AEI.AfterModify(SKP2,Yes);AEN.AfterModify(SKP2,Yes);');
        Observer.Expect('modify false', 'DEI.AfterModify(SKP2,No);DEN.AfterModify(SKP2,No);AEI.AfterModify(SKP2,No);AEN.AfterModify(SKP2,No);');
        Observer.Expect('delete true', 'DEI.BeforeDelete(SKP2,Yes);DEN.BeforeDelete(SKP2,Yes);AEI.BeforeDelete(SKP2,Yes);AEN.BeforeDelete(SKP2,Yes);DEI.AfterDelete(SKP2,Yes);DEN.AfterDelete(SKP2,Yes);AEI.AfterDelete(SKP2,Yes);AEN.AfterDelete(SKP2,Yes);');
        Observer.Expect('delete false', 'DEI.BeforeDelete(SKP1,No);DEN.BeforeDelete(SKP1,No);AEI.BeforeDelete(SKP1,No);AEN.BeforeDelete(SKP1,No);DEI.AfterDelete(SKP1,No);DEN.AfterDelete(SKP1,No);AEI.AfterDelete(SKP1,No);AEN.AfterDelete(SKP1,No);');
        Observer.Verify();
    end;

    // Mixed flags on OnBeforeModify: SkipOnMissingLicense, SkipOnMissingPermission = true, false (T) and false, true (F).
    local procedure SkipMixed(var Method: Record "Transport Method"; var Observer: Codeunit "Probe Observer")
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        Method.Code := 'SKP1';
        Method.Insert(false);
        L.Start('ATFI,ATFN,AFTI,AFTN,DTFI,DTFN,DFTI,DFTN');
        Method.Description := 'd1';
        Method.Modify(true);
        Observer.Observe('modify true', L.Take());
        Method.Modify(false);
        Observer.Observe('modify false', L.Take());
        L.Stop();
        Method.Delete(false);
    end;

    [Test]
    procedure MsTable_SkipFlagsMixed_BeforeModify_Temporary()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        SkipMixed(Method, Observer);
        Observer.Expect('modify true', 'DFTI.BeforeModify(SKP1,Yes);DFTN.BeforeModify(SKP1,Yes);DTFI.BeforeModify(SKP1,Yes);DTFN.BeforeModify(SKP1,Yes);AFTI.BeforeModify(SKP1,Yes);AFTN.BeforeModify(SKP1,Yes);ATFI.BeforeModify(SKP1,Yes);ATFN.BeforeModify(SKP1,Yes);');
        Observer.Expect('modify false', 'DFTI.BeforeModify(SKP1,No);DFTN.BeforeModify(SKP1,No);DTFI.BeforeModify(SKP1,No);DTFN.BeforeModify(SKP1,No);AFTI.BeforeModify(SKP1,No);AFTN.BeforeModify(SKP1,No);ATFI.BeforeModify(SKP1,No);ATFN.BeforeModify(SKP1,No);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_SkipFlagsMixed_BeforeModify_Stored()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        SkipMixed(Method, Observer);
        CleanMethods();
        Observer.Expect('modify true', 'DFTI.BeforeModify(SKP1,Yes);DFTN.BeforeModify(SKP1,Yes);DTFI.BeforeModify(SKP1,Yes);DTFN.BeforeModify(SKP1,Yes);AFTI.BeforeModify(SKP1,Yes);AFTN.BeforeModify(SKP1,Yes);ATFI.BeforeModify(SKP1,Yes);ATFN.BeforeModify(SKP1,Yes);');
        Observer.Expect('modify false', 'DFTI.BeforeModify(SKP1,No);DFTN.BeforeModify(SKP1,No);DTFI.BeforeModify(SKP1,No);DTFN.BeforeModify(SKP1,No);AFTI.BeforeModify(SKP1,No);AFTN.BeforeModify(SKP1,No);ATFI.BeforeModify(SKP1,No);ATFN.BeforeModify(SKP1,No);');
        Observer.Verify();
    end;

    // Order on three more events (OnAfterValidateEvent of Description, OnAfterModifyEvent, OnAfterDeleteEvent): app subscribers by id/name with codeunit
    // ids below (OIL, ONL) and above (OIH, ONH) the dependency's, dependency by id (XI) and name (XN), one shared log.
    local procedure OrderPairs2(var Method: Record "Transport Method"; var Observer: Codeunit "Probe Observer")
    var
        L: Codeunit "LT SBI XB Ord Log";
        AppCodes: List of [Text];
        DepCodes: List of [Text];
        AppCode: Text;
        DepCode: Text;
        n: Integer;
    begin
        AppCodes.Add('OIL');
        AppCodes.Add('ONL');
        AppCodes.Add('OIH');
        AppCodes.Add('ONH');
        DepCodes.Add('XI');
        DepCodes.Add('XN');
        foreach AppCode in AppCodes do
            foreach DepCode in DepCodes do begin
                n += 1;
                OrderOne(Method, Observer, AppCode + ',' + DepCode, AppCode + '+' + DepCode, 'ORD1' + Format(n));
            end;
        OrderOne(Method, Observer, 'OIL,ONL,OIH,ONH,XI,XN', 'all six', 'ORD19');
        L.Stop();
    end;

    local procedure OrderOne(var Method: Record "Transport Method"; var Observer: Codeunit "Probe Observer"; Codes: Text; ObsName: Text; MethodCode: Code[20])
    var
        L: Codeunit "LT SBI XB Ord Log";
    begin
        Method.Code := MethodCode;
        Method.Insert(false);
        L.Start(Codes);
        Method.Validate(Description, 'd1');
        Observer.Observe(ObsName + ' validate', L.Take());
        Method.Modify(false);
        Observer.Observe(ObsName + ' modify', L.Take());
        Method.Delete(false);
        Observer.Observe(ObsName + ' delete', L.Take());
        L.Stop();
    end;

    [Test]
    procedure MsTable_CrossApp_OtherEvents_Order_Temporary()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        OrderPairs2(Method, Observer);
        Observer.Expect('OIL+XI validate', 'XI.V(ORD11);OIL.V(ORD11);');
        Observer.Expect('OIL+XI modify', 'XI.M(ORD11);OIL.M(ORD11);');
        Observer.Expect('OIL+XI delete', 'XI.D(ORD11);OIL.D(ORD11);');
        Observer.Expect('OIL+XN validate', 'XN.V(ORD12);OIL.V(ORD12);');
        Observer.Expect('OIL+XN modify', 'XN.M(ORD12);OIL.M(ORD12);');
        Observer.Expect('OIL+XN delete', 'XN.D(ORD12);OIL.D(ORD12);');
        Observer.Expect('ONL+XI validate', 'XI.V(ORD13);ONL.V(ORD13);');
        Observer.Expect('ONL+XI modify', 'XI.M(ORD13);ONL.M(ORD13);');
        Observer.Expect('ONL+XI delete', 'XI.D(ORD13);ONL.D(ORD13);');
        Observer.Expect('ONL+XN validate', 'XN.V(ORD14);ONL.V(ORD14);');
        Observer.Expect('ONL+XN modify', 'XN.M(ORD14);ONL.M(ORD14);');
        Observer.Expect('ONL+XN delete', 'XN.D(ORD14);ONL.D(ORD14);');
        Observer.Expect('OIH+XI validate', 'XI.V(ORD15);OIH.V(ORD15);');
        Observer.Expect('OIH+XI modify', 'XI.M(ORD15);OIH.M(ORD15);');
        Observer.Expect('OIH+XI delete', 'XI.D(ORD15);OIH.D(ORD15);');
        Observer.Expect('OIH+XN validate', 'XN.V(ORD16);OIH.V(ORD16);');
        Observer.Expect('OIH+XN modify', 'XN.M(ORD16);OIH.M(ORD16);');
        Observer.Expect('OIH+XN delete', 'XN.D(ORD16);OIH.D(ORD16);');
        Observer.Expect('ONH+XI validate', 'XI.V(ORD17);ONH.V(ORD17);');
        Observer.Expect('ONH+XI modify', 'XI.M(ORD17);ONH.M(ORD17);');
        Observer.Expect('ONH+XI delete', 'XI.D(ORD17);ONH.D(ORD17);');
        Observer.Expect('ONH+XN validate', 'XN.V(ORD18);ONH.V(ORD18);');
        Observer.Expect('ONH+XN modify', 'XN.M(ORD18);ONH.M(ORD18);');
        Observer.Expect('ONH+XN delete', 'XN.D(ORD18);ONH.D(ORD18);');
        Observer.Expect('all six validate', 'XI.V(ORD19);XN.V(ORD19);OIL.V(ORD19);ONL.V(ORD19);OIH.V(ORD19);ONH.V(ORD19);');
        Observer.Expect('all six modify', 'XI.M(ORD19);XN.M(ORD19);OIL.M(ORD19);ONL.M(ORD19);OIH.M(ORD19);ONH.M(ORD19);');
        Observer.Expect('all six delete', 'XI.D(ORD19);XN.D(ORD19);OIL.D(ORD19);ONL.D(ORD19);OIH.D(ORD19);ONH.D(ORD19);');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_CrossApp_OtherEvents_Order_Stored()
    var
        Method: Record "Transport Method";
        Observer: Codeunit "Probe Observer";
    begin
        CleanMethods();
        OrderPairs2(Method, Observer);
        CleanMethods();
        Observer.Expect('OIL+XI validate', 'XI.V(ORD11);OIL.V(ORD11);');
        Observer.Expect('OIL+XI modify', 'XI.M(ORD11);OIL.M(ORD11);');
        Observer.Expect('OIL+XI delete', 'XI.D(ORD11);OIL.D(ORD11);');
        Observer.Expect('OIL+XN validate', 'XN.V(ORD12);OIL.V(ORD12);');
        Observer.Expect('OIL+XN modify', 'XN.M(ORD12);OIL.M(ORD12);');
        Observer.Expect('OIL+XN delete', 'XN.D(ORD12);OIL.D(ORD12);');
        Observer.Expect('ONL+XI validate', 'XI.V(ORD13);ONL.V(ORD13);');
        Observer.Expect('ONL+XI modify', 'XI.M(ORD13);ONL.M(ORD13);');
        Observer.Expect('ONL+XI delete', 'XI.D(ORD13);ONL.D(ORD13);');
        Observer.Expect('ONL+XN validate', 'XN.V(ORD14);ONL.V(ORD14);');
        Observer.Expect('ONL+XN modify', 'XN.M(ORD14);ONL.M(ORD14);');
        Observer.Expect('ONL+XN delete', 'XN.D(ORD14);ONL.D(ORD14);');
        Observer.Expect('OIH+XI validate', 'XI.V(ORD15);OIH.V(ORD15);');
        Observer.Expect('OIH+XI modify', 'XI.M(ORD15);OIH.M(ORD15);');
        Observer.Expect('OIH+XI delete', 'XI.D(ORD15);OIH.D(ORD15);');
        Observer.Expect('OIH+XN validate', 'XN.V(ORD16);OIH.V(ORD16);');
        Observer.Expect('OIH+XN modify', 'XN.M(ORD16);OIH.M(ORD16);');
        Observer.Expect('OIH+XN delete', 'XN.D(ORD16);OIH.D(ORD16);');
        Observer.Expect('ONH+XI validate', 'XI.V(ORD17);ONH.V(ORD17);');
        Observer.Expect('ONH+XI modify', 'XI.M(ORD17);ONH.M(ORD17);');
        Observer.Expect('ONH+XI delete', 'XI.D(ORD17);ONH.D(ORD17);');
        Observer.Expect('ONH+XN validate', 'XN.V(ORD18);ONH.V(ORD18);');
        Observer.Expect('ONH+XN modify', 'XN.M(ORD18);ONH.M(ORD18);');
        Observer.Expect('ONH+XN delete', 'XN.D(ORD18);ONH.D(ORD18);');
        Observer.Expect('all six validate', 'XI.V(ORD19);XN.V(ORD19);OIL.V(ORD19);ONL.V(ORD19);OIH.V(ORD19);ONH.V(ORD19);');
        Observer.Expect('all six modify', 'XI.M(ORD19);XN.M(ORD19);OIL.M(ORD19);ONL.M(ORD19);OIH.M(ORD19);ONH.M(ORD19);');
        Observer.Expect('all six delete', 'XI.D(ORD19);XN.D(ORD19);OIL.D(ORD19);ONL.D(ORD19);OIH.D(ORD19);ONH.D(ORD19);');
        Observer.Verify();
    end;
}
