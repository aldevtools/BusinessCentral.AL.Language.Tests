// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures used: tests/al-language-xapp-b/SbiXbSubs.al (table 76272, log 76273, subscribers 76274 and 76275), the log and subscribers below
//   (76276, 76277), Probe Observer (69160).
// Probe (al-runner issue 10531, follow-up of issue 8470): is a subscriber that names its publisher by object id called for the events of a
//   Microsoft table (table 3 "Payment Terms", [EventSubscriber(ObjectType::Table, 3, ...)]), and is it called the same way as the subscriber
//   that names the table, in the app under test and in a dependency app (the cross-app fixture app B)? Events: OnBeforeInsertEvent,
//   OnAfterInsertEvent, OnAfterModifyEvent, OnAfterDeleteEvent and OnAfterValidateEvent of a field, on a temporary record (no Microsoft table
//   data is written). The same events of a table of the dependency app (76272) by id and by name. Order: the subscribers of one codeunit, one
//   by id and one by name per event, run in the alphabetical order of their method names (the form that sorts first alternates by event).
// Facts (BC 27, 28 and 29 gave the same): a subscriber written by object id is called for every event above exactly as the subscriber that
//   names the table, with the same record and the same RunTrigger: for table 3 "Payment Terms" in the app under test and in a
//   dependency app, for the temporary record and for the table 76272 of the dependency app (a temporary and a stored record alike). The events
//   are raised for Insert(false), Modify(false) and Delete(false) as well (RunTrigger is false then). The subscribers of one codeunit run in
//   the alphabetical order of their method names, whichever of the two forms each one uses.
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
        Observer.Finish();
    end;

    [Test]
    procedure MsTable_DependencyApp_Temporary_ByIdAndName_Events()
    var
        Method: Record "Transport Method" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        FiveEvents(Method, true, Observer);
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
