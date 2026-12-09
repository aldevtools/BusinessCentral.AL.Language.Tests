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
    [EventSubscriber(ObjectType::Table, 3, 'OnBeforeInsertEvent', '', false, false)]
    local procedure A_BeforeInsertId(var Rec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('A_BeforeInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Payment Terms", 'OnBeforeInsertEvent', '', false, false)]
    local procedure B_BeforeInsertName(var Rec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('B_BeforeInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Payment Terms", 'OnAfterInsertEvent', '', false, false)]
    local procedure C_AfterInsertName(var Rec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('C_AfterInsertName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 3, 'OnAfterInsertEvent', '', false, false)]
    local procedure D_AfterInsertId(var Rec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('D_AfterInsertId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 3, 'OnAfterModifyEvent', '', false, false)]
    local procedure E_AfterModifyId(var Rec: Record "Payment Terms"; var xRec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('E_AfterModifyId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Payment Terms", 'OnAfterModifyEvent', '', false, false)]
    local procedure F_AfterModifyName(var Rec: Record "Payment Terms"; var xRec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('F_AfterModifyName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Payment Terms", 'OnAfterDeleteEvent', '', false, false)]
    local procedure G_AfterDeleteName(var Rec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('G_AfterDeleteName(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 3, 'OnAfterDeleteEvent', '', false, false)]
    local procedure H_AfterDeleteId(var Rec: Record "Payment Terms"; RunTrigger: Boolean)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('H_AfterDeleteId(' + Format(Rec.Code) + ',' + Format(RunTrigger) + ')');
    end;

    [EventSubscriber(ObjectType::Table, 3, 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure I_AfterValidateId(var Rec: Record "Payment Terms"; var xRec: Record "Payment Terms"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('I_AfterValidateId(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Payment Terms", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure J_AfterValidateName(var Rec: Record "Payment Terms"; var xRec: Record "Payment Terms"; CurrFieldNo: Integer)
    var
        L: Codeunit "LT SBI MS Log";
    begin
        L.Add('J_AfterValidateName(' + Format(Rec.Code) + ',' + Rec.Description + ')');
    end;

}

codeunit 76278 "LT SBI MS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure MsTable_AppUnderTest_ByIdAndName_Events()
    var
        Method: Record "Payment Terms" temporary;
        L: Codeunit "LT SBI MS Log";
        Observer: Codeunit "Probe Observer";
    begin
        L.Start();
        Method.Code := 'SBI1';
        Method.Insert(true);
        Observer.Observe('insert true', L.Take());
        Method.Code := 'SBI2';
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
        Method.Code := 'SBI1';
        Method.Delete(false);
        Observer.Observe('delete false', L.Take());
        L.Stop();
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
    procedure MsTable_DependencyApp_ByIdAndName_Events()
    var
        Method: Record "Payment Terms" temporary;
        L: Codeunit "LT SBI XB Log";
        Observer: Codeunit "Probe Observer";
    begin
        L.Start();
        Method.Code := 'SBI1';
        Method.Insert(true);
        Observer.Observe('insert true', L.Take());
        Method.Code := 'SBI2';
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
        Method.Code := 'SBI1';
        Method.Delete(false);
        Observer.Observe('delete false', L.Take());
        L.Stop();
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
        Row.Delete(true);
        Observer.Observe('delete true', L.Take());
        L.Stop();
        Observer.Expect('insert true', 'A_BeforeInsertId(1,Yes);B_BeforeInsertName(1,Yes);C_AfterInsertName(1,Yes);D_AfterInsertId(1,Yes);');
        Observer.Expect('insert false', 'A_BeforeInsertId(2,No);B_BeforeInsertName(2,No);C_AfterInsertName(2,No);D_AfterInsertId(2,No);');
        Observer.Expect('validate', 'I_AfterValidateId(2,n1);J_AfterValidateName(2,n1);');
        Observer.Expect('modify true', 'E_AfterModifyId(2,Yes);F_AfterModifyName(2,Yes);');
        Observer.Expect('delete true', 'G_AfterDeleteName(2,Yes);H_AfterDeleteId(2,Yes);');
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
        Row.Validate(Name, 'n1');
        Observer.Observe('validate', L.Take());
        Row.Modify(true);
        Observer.Observe('modify true', L.Take());
        Row.Delete(true);
        Observer.Observe('delete true', L.Take());
        L.Stop();
        Row.DeleteAll();
        Observer.Expect('insert true', 'A_BeforeInsertId(1,Yes);B_BeforeInsertName(1,Yes);C_AfterInsertName(1,Yes);D_AfterInsertId(1,Yes);');
        Observer.Expect('validate', 'I_AfterValidateId(1,n1);J_AfterValidateName(1,n1);');
        Observer.Expect('modify true', 'E_AfterModifyId(1,Yes);F_AfterModifyName(1,Yes);');
        Observer.Expect('delete true', 'G_AfterDeleteName(1,Yes);H_AfterDeleteId(1,Yes);');
        Observer.Verify();
    end;
}
