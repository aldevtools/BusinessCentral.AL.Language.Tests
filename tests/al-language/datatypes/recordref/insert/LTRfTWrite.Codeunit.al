// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 73022 "LT RfT Write"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Insert_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Rec: Record "LT RfT Data";
    begin
        Helper.Reset();
        RecRef.Open(73001);
        RecRef.Field(1).Value := 'A1';
        RecRef.Field(2).Value := 'hello';
        Observer.Observe('insert', Format(RecRef.Insert()));
        Observer.Observe('count', Format(RecRef.Count()));
        Rec.Get('A1');
        Observer.Observe('txt', Rec.Txt);
        RecRef.Init();
        RecRef.Field(1).Value := 'A2';
        Observer.Observe('insert_true', Format(RecRef.Insert(true)));
        RecRef.Init();
        RecRef.Field(1).Value := 'A3';
        Observer.Observe('insert_false', Format(RecRef.Insert(false)));
        RecRef.Init();
        RecRef.Field(1).Value := 'A4';
        Observer.Observe('insert_false_false', Format(RecRef.Insert(false, false)));
        Observer.Observe('count_after', Format(RecRef.Count()));
        Observer.Expect('insert', 'Yes');
        Observer.Expect('count', '1');
        Observer.Expect('txt', 'hello');
        Observer.Expect('insert_true', 'Yes');
        Observer.Expect('insert_false', 'Yes');
        Observer.Expect('insert_false_false', 'Yes');
        Observer.Expect('count_after', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Duplicate_Error()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Reset();
        RecRef.Open(73001);
        RecRef.Field(1).Value := 'A1';
        RecRef.Insert();
        asserterror RecRef.Insert();
        Observer.ObserveError('duplicate');
        Observer.Expect('duplicate|text', 'The record in table RfT Data Caption already exists. Identification fields and values: Code Caption=''A1''');
        Observer.Expect('duplicate|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Blank_PK_And_Trigger()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Reset();
        RecRef.Open(73001);
        Observer.Observe('insert_blank', Format(RecRef.Insert()));
        Observer.Observe('count', Format(RecRef.Count()));
        Observer.Expect('insert_blank', 'Yes');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Temporary_Duplicate()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RecRef.Open(73001, true);
        RecRef.Field(1).Value := 'T1';
        RecRef.Insert();
        asserterror RecRef.Insert();
        Observer.ObserveError('temp_duplicate');
        Observer.Expect('temp_duplicate|text', 'The record in table RfT Data Caption already exists. Identification fields and values: Code Caption=''T1''');
        Observer.Expect('temp_duplicate|code', 'DB:RecordExists');
        Observer.Verify();
    end;
}
