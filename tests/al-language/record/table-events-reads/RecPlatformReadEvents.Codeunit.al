// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-virtual-tables
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Shape 03 (its two fields are read through the Field table); codeunits 69965-69966
// Reads of the platform tables Integer, Date, Field and Record Link through a Record variable and through a RecordRef, with
//   subscribers to the ten table events of each table (al-runner issue 12241). Each test also writes the table (a temporary
//   record for Integer, Date and Field; a row of its own for Record Link), which shows that the subscribers are bound.

// local object: manual subscribers, so that no other test sees them
codeunit 69965 "REC Platform Read Events"
{
    EventSubscriberInstance = Manual;

    var
        Raised: Text;

    procedure Reset()
    begin
        Raised := '';
    end;

    procedure Log(): Text
    begin
        exit(Raised);
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnBeforeInsertEvent', '', false, false)]
    local procedure Integer_OnBeforeInsertEvent()
    begin
        Raised += 'Integer.OnBeforeInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnBeforeModifyEvent', '', false, false)]
    local procedure Integer_OnBeforeModifyEvent()
    begin
        Raised += 'Integer.OnBeforeModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure Integer_OnBeforeDeleteEvent()
    begin
        Raised += 'Integer.OnBeforeDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnBeforeRenameEvent', '', false, false)]
    local procedure Integer_OnBeforeRenameEvent()
    begin
        Raised += 'Integer.OnBeforeRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnBeforeValidateEvent', 'Number', false, false)]
    local procedure Integer_OnBeforeValidateEvent()
    begin
        Raised += 'Integer.OnBeforeValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnAfterInsertEvent', '', false, false)]
    local procedure Integer_OnAfterInsertEvent()
    begin
        Raised += 'Integer.OnAfterInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnAfterModifyEvent', '', false, false)]
    local procedure Integer_OnAfterModifyEvent()
    begin
        Raised += 'Integer.OnAfterModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnAfterDeleteEvent', '', false, false)]
    local procedure Integer_OnAfterDeleteEvent()
    begin
        Raised += 'Integer.OnAfterDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnAfterRenameEvent', '', false, false)]
    local procedure Integer_OnAfterRenameEvent()
    begin
        Raised += 'Integer.OnAfterRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Integer, 'OnAfterValidateEvent', 'Number', false, false)]
    local procedure Integer_OnAfterValidateEvent()
    begin
        Raised += 'Integer.OnAfterValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnBeforeInsertEvent', '', false, false)]
    local procedure Date_OnBeforeInsertEvent()
    begin
        Raised += 'Date.OnBeforeInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnBeforeModifyEvent', '', false, false)]
    local procedure Date_OnBeforeModifyEvent()
    begin
        Raised += 'Date.OnBeforeModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure Date_OnBeforeDeleteEvent()
    begin
        Raised += 'Date.OnBeforeDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnBeforeRenameEvent', '', false, false)]
    local procedure Date_OnBeforeRenameEvent()
    begin
        Raised += 'Date.OnBeforeRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnBeforeValidateEvent', 'Period Start', false, false)]
    local procedure Date_OnBeforeValidateEvent()
    begin
        Raised += 'Date.OnBeforeValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnAfterInsertEvent', '', false, false)]
    local procedure Date_OnAfterInsertEvent()
    begin
        Raised += 'Date.OnAfterInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnAfterModifyEvent', '', false, false)]
    local procedure Date_OnAfterModifyEvent()
    begin
        Raised += 'Date.OnAfterModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnAfterDeleteEvent', '', false, false)]
    local procedure Date_OnAfterDeleteEvent()
    begin
        Raised += 'Date.OnAfterDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnAfterRenameEvent', '', false, false)]
    local procedure Date_OnAfterRenameEvent()
    begin
        Raised += 'Date.OnAfterRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Date, 'OnAfterValidateEvent', 'Period Start', false, false)]
    local procedure Date_OnAfterValidateEvent()
    begin
        Raised += 'Date.OnAfterValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnBeforeInsertEvent', '', false, false)]
    local procedure Field_OnBeforeInsertEvent()
    begin
        Raised += 'Field.OnBeforeInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnBeforeModifyEvent', '', false, false)]
    local procedure Field_OnBeforeModifyEvent()
    begin
        Raised += 'Field.OnBeforeModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure Field_OnBeforeDeleteEvent()
    begin
        Raised += 'Field.OnBeforeDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnBeforeRenameEvent', '', false, false)]
    local procedure Field_OnBeforeRenameEvent()
    begin
        Raised += 'Field.OnBeforeRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnBeforeValidateEvent', 'FieldName', false, false)]
    local procedure Field_OnBeforeValidateEvent()
    begin
        Raised += 'Field.OnBeforeValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnAfterInsertEvent', '', false, false)]
    local procedure Field_OnAfterInsertEvent()
    begin
        Raised += 'Field.OnAfterInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnAfterModifyEvent', '', false, false)]
    local procedure Field_OnAfterModifyEvent()
    begin
        Raised += 'Field.OnAfterModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnAfterDeleteEvent', '', false, false)]
    local procedure Field_OnAfterDeleteEvent()
    begin
        Raised += 'Field.OnAfterDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnAfterRenameEvent', '', false, false)]
    local procedure Field_OnAfterRenameEvent()
    begin
        Raised += 'Field.OnAfterRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::Field, 'OnAfterValidateEvent', 'FieldName', false, false)]
    local procedure Field_OnAfterValidateEvent()
    begin
        Raised += 'Field.OnAfterValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RecordLink_OnBeforeInsertEvent()
    begin
        Raised += 'RecordLink.OnBeforeInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnBeforeModifyEvent', '', false, false)]
    local procedure RecordLink_OnBeforeModifyEvent()
    begin
        Raised += 'RecordLink.OnBeforeModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure RecordLink_OnBeforeDeleteEvent()
    begin
        Raised += 'RecordLink.OnBeforeDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RecordLink_OnBeforeRenameEvent()
    begin
        Raised += 'RecordLink.OnBeforeRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnBeforeValidateEvent', 'URL1', false, false)]
    local procedure RecordLink_OnBeforeValidateEvent()
    begin
        Raised += 'RecordLink.OnBeforeValidate;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnAfterInsertEvent', '', false, false)]
    local procedure RecordLink_OnAfterInsertEvent()
    begin
        Raised += 'RecordLink.OnAfterInsert;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnAfterModifyEvent', '', false, false)]
    local procedure RecordLink_OnAfterModifyEvent()
    begin
        Raised += 'RecordLink.OnAfterModify;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnAfterDeleteEvent', '', false, false)]
    local procedure RecordLink_OnAfterDeleteEvent()
    begin
        Raised += 'RecordLink.OnAfterDelete;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnAfterRenameEvent', '', false, false)]
    local procedure RecordLink_OnAfterRenameEvent()
    begin
        Raised += 'RecordLink.OnAfterRename;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Record Link", 'OnAfterValidateEvent', 'URL1', false, false)]
    local procedure RecordLink_OnAfterValidateEvent()
    begin
        Raised += 'RecordLink.OnAfterValidate;';
    end;

}

codeunit 69966 "REC Platform Read Ev Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Record_Read_IntegerTable_RaisesNoTableEvent()
    // CLAIM: IsEmpty, Count, FindFirst, FindLast, Find('-'), FindSet, Next and Get on a Integer record raise none of the table's events; writing the table does.
    var
        Rec: Record Integer;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        BindSubscription(Events);

        Rec.SetRange(Number, 1, 3);
        Found := Format(Rec.IsEmpty(), 0, 9) + ' ' + Format(Rec.Count(), 0, 9) + ' ' + Format(Rec.FindFirst(), 0, 9) + ' ' +
          Format(Rec.FindLast(), 0, 9) + ' ' + Format(Rec.Find('-'), 0, 9);
        if Rec.FindSet() then
            repeat
                Rows += 1;
            until Rec.Next() = 0;
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Rec.Get(2), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteInteger();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);

        Observer.Expect('found', 'false 3 true true true 3 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'Integer.OnBeforeInsert;Integer.OnAfterInsert;Integer.OnBeforeModify;Integer.OnAfterModify;Integer.OnBeforeDelete;Integer.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Read_IntegerTable_RaisesNoTableEvent()
    // CLAIM: the same reads through a RecordRef, with a FieldRef value read and a Get by RecordId, raise none of the events of the Integer table; writing the table does.
    var
        Rec: Record Integer;
        Ref: RecordRef;
        Other: RecordRef;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        BindSubscription(Events);

        Rec.SetRange(Number, 1, 3);
        Ref.Open(Database::Integer);
        Ref.SetView(Rec.GetView());
        Found := Format(Ref.IsEmpty(), 0, 9) + ' ' + Format(Ref.Count(), 0, 9) + ' ' + Format(Ref.FindFirst(), 0, 9) + ' ' +
          Format(Ref.FindLast(), 0, 9) + ' ' + Format(Ref.Find('-'), 0, 9);
        if Ref.FindSet() then
            repeat
                if Format(Ref.FieldIndex(1).Value) <> '' then
                    Rows += 1;
            until Ref.Next() = 0;
        Ref.FindFirst();
        Other.Open(Ref.Number);
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Other.Get(Ref.RecordId), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteInteger();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);

        Observer.Expect('found', 'false 3 true true true 3 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'Integer.OnBeforeInsert;Integer.OnAfterInsert;Integer.OnBeforeModify;Integer.OnAfterModify;Integer.OnBeforeDelete;Integer.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Read_DateTable_RaisesNoTableEvent()
    // CLAIM: IsEmpty, Count, FindFirst, FindLast, Find('-'), FindSet, Next and Get on a Date record raise none of the table's events; writing the table does.
    var
        Rec: Record Date;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        BindSubscription(Events);

        Rec.SetRange("Period Type", Rec."Period Type"::Date);
        Rec.SetRange("Period Start", DMY2Date(1, 1, 2027), DMY2Date(3, 1, 2027));
        Found := Format(Rec.IsEmpty(), 0, 9) + ' ' + Format(Rec.Count(), 0, 9) + ' ' + Format(Rec.FindFirst(), 0, 9) + ' ' +
          Format(Rec.FindLast(), 0, 9) + ' ' + Format(Rec.Find('-'), 0, 9);
        if Rec.FindSet() then
            repeat
                Rows += 1;
            until Rec.Next() = 0;
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Rec.Get(Rec."Period Type"::Date, DMY2Date(2, 1, 2027)), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteDate();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);

        Observer.Expect('found', 'false 3 true true true 3 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'Date.OnBeforeInsert;Date.OnAfterInsert;Date.OnBeforeModify;Date.OnAfterModify;Date.OnBeforeDelete;Date.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Read_DateTable_RaisesNoTableEvent()
    // CLAIM: the same reads through a RecordRef, with a FieldRef value read and a Get by RecordId, raise none of the events of the Date table; writing the table does.
    var
        Rec: Record Date;
        Ref: RecordRef;
        Other: RecordRef;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        BindSubscription(Events);

        Rec.SetRange("Period Type", Rec."Period Type"::Date);
        Rec.SetRange("Period Start", DMY2Date(1, 1, 2027), DMY2Date(3, 1, 2027));
        Ref.Open(Database::Date);
        Ref.SetView(Rec.GetView());
        Found := Format(Ref.IsEmpty(), 0, 9) + ' ' + Format(Ref.Count(), 0, 9) + ' ' + Format(Ref.FindFirst(), 0, 9) + ' ' +
          Format(Ref.FindLast(), 0, 9) + ' ' + Format(Ref.Find('-'), 0, 9);
        if Ref.FindSet() then
            repeat
                if Format(Ref.FieldIndex(1).Value) <> '' then
                    Rows += 1;
            until Ref.Next() = 0;
        Ref.FindFirst();
        Other.Open(Ref.Number);
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Other.Get(Ref.RecordId), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteDate();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);

        Observer.Expect('found', 'false 3 true true true 3 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'Date.OnBeforeInsert;Date.OnAfterInsert;Date.OnBeforeModify;Date.OnAfterModify;Date.OnBeforeDelete;Date.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Read_FieldTable_RaisesNoTableEvent()
    // CLAIM: IsEmpty, Count, FindFirst, FindLast, Find('-'), FindSet, Next and Get on a Field record raise none of the table's events; writing the table does.
    var
        Rec: Record Field;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        BindSubscription(Events);

        Rec.SetRange(TableNo, Database::"ALT Shape 03");
        Rec.SetRange("No.", 1, 2);
        Found := Format(Rec.IsEmpty(), 0, 9) + ' ' + Format(Rec.Count(), 0, 9) + ' ' + Format(Rec.FindFirst(), 0, 9) + ' ' +
          Format(Rec.FindLast(), 0, 9) + ' ' + Format(Rec.Find('-'), 0, 9);
        if Rec.FindSet() then
            repeat
                Rows += 1;
            until Rec.Next() = 0;
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Rec.Get(Database::"ALT Shape 03", 2), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteField();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);

        Observer.Expect('found', 'false 2 true true true 2 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'Field.OnBeforeInsert;Field.OnAfterInsert;Field.OnBeforeModify;Field.OnAfterModify;Field.OnBeforeDelete;Field.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Read_FieldTable_RaisesNoTableEvent()
    // CLAIM: the same reads through a RecordRef, with a FieldRef value read and a Get by RecordId, raise none of the events of the Field table; writing the table does.
    var
        Rec: Record Field;
        Ref: RecordRef;
        Other: RecordRef;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        BindSubscription(Events);

        Rec.SetRange(TableNo, Database::"ALT Shape 03");
        Rec.SetRange("No.", 1, 2);
        Ref.Open(Database::Field);
        Ref.SetView(Rec.GetView());
        Found := Format(Ref.IsEmpty(), 0, 9) + ' ' + Format(Ref.Count(), 0, 9) + ' ' + Format(Ref.FindFirst(), 0, 9) + ' ' +
          Format(Ref.FindLast(), 0, 9) + ' ' + Format(Ref.Find('-'), 0, 9);
        if Ref.FindSet() then
            repeat
                if Format(Ref.FieldIndex(1).Value) <> '' then
                    Rows += 1;
            until Ref.Next() = 0;
        Ref.FindFirst();
        Other.Open(Ref.Number);
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Other.Get(Ref.RecordId), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteField();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);

        Observer.Expect('found', 'false 2 true true true 2 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'Field.OnBeforeInsert;Field.OnAfterInsert;Field.OnBeforeModify;Field.OnAfterModify;Field.OnBeforeDelete;Field.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Read_RecordLinkTable_RaisesNoTableEvent()
    // CLAIM: IsEmpty, Count, FindFirst, FindLast, Find('-'), FindSet, Next and Get on a RecordLink record raise none of the table's events; writing the table does.
    var
        Rec: Record "Record Link";
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        InsertOwnLink();
        BindSubscription(Events);

        Rec.SetRange(Description, Marker());
        Found := Format(Rec.IsEmpty(), 0, 9) + ' ' + Format(Rec.Count(), 0, 9) + ' ' + Format(Rec.FindFirst(), 0, 9) + ' ' +
          Format(Rec.FindLast(), 0, 9) + ' ' + Format(Rec.Find('-'), 0, 9);
        if Rec.FindSet() then
            repeat
                Rows += 1;
            until Rec.Next() = 0;
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Rec.Get(Rec."Link ID"), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteRecordLink();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);
        DeleteOwnLinks();

        Observer.Expect('found', 'false 1 true true true 1 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'RecordLink.OnBeforeInsert;RecordLink.OnAfterInsert;RecordLink.OnBeforeModify;RecordLink.OnAfterModify;RecordLink.OnBeforeDelete;RecordLink.OnAfterDelete;');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Read_RecordLinkTable_RaisesNoTableEvent()
    // CLAIM: the same reads through a RecordRef, with a FieldRef value read and a Get by RecordId, raise none of the events of the RecordLink table; writing the table does.
    var
        Rec: Record "Record Link";
        Ref: RecordRef;
        Other: RecordRef;
        Events: Codeunit "REC Platform Read Events";
        Observer: Codeunit "Probe Observer";
        Found: Text;
        Rows: Integer;
    begin
        Initialize();
        InsertOwnLink();
        BindSubscription(Events);

        Rec.SetRange(Description, Marker());
        Ref.Open(Database::"Record Link");
        Ref.SetView(Rec.GetView());
        Found := Format(Ref.IsEmpty(), 0, 9) + ' ' + Format(Ref.Count(), 0, 9) + ' ' + Format(Ref.FindFirst(), 0, 9) + ' ' +
          Format(Ref.FindLast(), 0, 9) + ' ' + Format(Ref.Find('-'), 0, 9);
        if Ref.FindSet() then
            repeat
                if Format(Ref.FieldIndex(1).Value) <> '' then
                    Rows += 1;
            until Ref.Next() = 0;
        Ref.FindFirst();
        Other.Open(Ref.Number);
        Found += ' ' + Format(Rows, 0, 9) + ' ' + Format(Other.Get(Ref.RecordId), 0, 9);
        Observer.Observe('found', Found);
        Observer.Observe('read events', Events.Log());
        Events.Reset();
        WriteRecordLink();
        Observer.Observe('write events', Events.Log());
        UnbindSubscription(Events);
        DeleteOwnLinks();

        Observer.Expect('found', 'false 1 true true true 1 true');
        Observer.Expect('read events', '');
        Observer.Expect('write events', 'RecordLink.OnBeforeInsert;RecordLink.OnAfterInsert;RecordLink.OnBeforeModify;RecordLink.OnAfterModify;RecordLink.OnBeforeDelete;RecordLink.OnAfterDelete;');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        DeleteOwnLinks();
    end;

    // The row the Record Link reads find; the test that inserts it deletes it again, so that no later test sees it.
    local procedure InsertOwnLink()
    var
        Link: Record "Record Link";
    begin
        Link."Link ID" := 0;
        Link.Description := Marker();
        Link.URL1 := 'https://example.invalid';
        Link.Insert();
    end;

    local procedure DeleteOwnLinks()
    var
        Link: Record "Record Link";
    begin
        Link.SetRange(Description, Marker());
        Link.DeleteAll();
    end;

    local procedure Marker(): Text[250]
    begin
        exit('REC Platform Read Ev Tests own link');
    end;

    // The rows of the platform table cannot be written: a temporary record of it takes the writes.
    local procedure WriteInteger()
    var
        TempRec: Record Integer temporary;
    begin
        TempRec.Init();
        TempRec.Insert();
        TempRec.Modify();
        TempRec.Delete();
    end;

    // The rows of the platform table cannot be written: a temporary record of it takes the writes.
    local procedure WriteDate()
    var
        TempRec: Record Date temporary;
    begin
        TempRec.Init();
        TempRec.Insert();
        TempRec.Modify();
        TempRec.Delete();
    end;

    // The rows of the platform table cannot be written: a temporary record of it takes the writes.
    local procedure WriteField()
    var
        TempRec: Record Field temporary;
    begin
        TempRec.Init();
        TempRec.Insert();
        TempRec.Modify();
        TempRec.Delete();
    end;

    local procedure WriteRecordLink()
    var
        Link: Record "Record Link";
    begin
        Link."Link ID" := 0;
        Link.Description := 'REC Platform Read Ev Tests written link';
        Link.URL1 := 'https://example.invalid';
        Link.Insert();
        Link.Modify();
        Link.Delete();
    end;
}
