// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56678 "LT RfT Write General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Validate_Triggers()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Fld: FieldRef;
    begin
        Helper.Reset();
        RecRef.Open(73001);
        Fld := RecRef.Field(18);
        Fld.Value := 7;
        Observer.Observe('value_no_trigger', Format(RecRef.Field(2).Value));
        Fld.Validate(8);
        Observer.Observe('validate_value', Format(RecRef.Field(2).Value));
        Observer.Observe('validate_field', Format(Fld.Value));
        Fld.Validate();
        Observer.Observe('validate_noarg', Format(RecRef.Field(2).Value));
        Fld.Value := 9;
        Fld.Validate();
        Observer.Observe('validate_noarg_9', Format(RecRef.Field(2).Value));
        Observer.Expect('value_no_trigger', '');
        Observer.Expect('validate_value', 'validated 8');
        Observer.Expect('validate_field', '8');
        Observer.Expect('validate_noarg', 'validated 8');
        Observer.Expect('validate_noarg_9', 'validated 9');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Fld: FieldRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.Get(Rec_Id('D2'));
        Fld := RecRef.Field(2);
        Fld.TestField();
        Observer.Observe('testfield_nonblank', 'ok');
        Fld.TestField('Text 2');
        Observer.Observe('testfield_equal', 'ok');
        asserterror Fld.TestField('other');
        Observer.ObserveError('testfield_diff');
        Fld := RecRef.Field(5);
        asserterror Fld.TestField();
        Observer.ObserveError('testfield_bool_false');
        Fld := RecRef.Field(4);
        asserterror Fld.TestField(5);
        Observer.ObserveError('testfield_decimal');
        Fld := RecRef.Field(3);
        Fld.TestField(20);
        Observer.Observe('testfield_int_ok', 'ok');
        asserterror Fld.TestField(21);
        Observer.ObserveError('testfield_int_diff');
        Fld := RecRef.Field(9);
        asserterror Fld.TestField(2);
        Observer.ObserveError('testfield_option');
        Fld := RecRef.Field(10);
        asserterror Fld.TestField();
        Observer.ObserveError('testfield_enum_default');
        asserterror Fld.TestField(Enum::"LT RfT Color"::Blue);
        Observer.ObserveError('testfield_enum_blue');
        Fld := RecRef.Field(6);
        asserterror Fld.TestField(0D);
        Observer.ObserveError('testfield_date');
        Fld := RecRef.Field(7);
        asserterror Fld.TestField();
        Observer.ObserveError('testfield_time_blank');
        Observer.Expect('testfield_nonblank', 'ok');
        Observer.Expect('testfield_equal', 'ok');
        Observer.Expect('testfield_diff|text', 'Txt Caption must be equal to ''other''  in RfT Data Caption: Code Caption=D2. Current value is ''Text 2''.');
        Observer.Expect('testfield_diff|code', 'TestField');
        Observer.Expect('testfield_bool_false|text', 'Bool must have a value in RfT Data Caption: Code Caption=D2. It cannot be zero or empty.');
        Observer.Expect('testfield_bool_false|code', 'TestField');
        Observer.Expect('testfield_decimal|text', 'Dec must be equal to ''5''  in RfT Data Caption: Code Caption=D2. Current value is ''2.5''.');
        Observer.Expect('testfield_decimal|code', 'TestField');
        Observer.Expect('testfield_int_ok', 'ok');
        Observer.Expect('testfield_int_diff|text', 'Int must be equal to ''21''  in RfT Data Caption: Code Caption=D2. Current value is ''20''.');
        Observer.Expect('testfield_int_diff|code', 'TestField');
        Observer.Expect('testfield_option|text', 'Opt must be equal to ''Dritte''  in RfT Data Caption: Code Caption=D2. Current value is ''Zweite''.');
        Observer.Expect('testfield_option|code', 'TestField');
        Observer.Expect('testfield_enum_default|text', 'Col must not be Red in RfT Data Caption: Code Caption=D2');
        Observer.Expect('testfield_enum_default|code', 'TestField');
        Observer.Expect('testfield_enum_blue|text', 'Col must be equal to ''Blue Caption''  in RfT Data Caption: Code Caption=D2. Current value is ''Red''.');
        Observer.Expect('testfield_enum_blue|code', 'TestField');
        Observer.Expect('testfield_date|text', 'Dt must be equal to ''''  in RfT Data Caption: Code Caption=D2. Current value is ''01/02/20''.');
        Observer.Expect('testfield_date|code', 'TestField');
        Observer.Expect('testfield_time_blank|text', 'Tm must have a value in RfT Data Caption: Code Caption=D2. It cannot be zero or empty.');
        Observer.Expect('testfield_time_blank|code', 'TestField');
        Observer.Verify();
    end;

    local procedure Rec_Id(CodeValue: Code[20]): RecordId
    var
        Rec: Record "LT RfT Data";
    begin
        Rec.Code := CodeValue;
        exit(Rec.RecordId());
    end;

    [Test]
    procedure FieldError_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Fld: FieldRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.Get(Rec_Id('D2'));
        Fld := RecRef.Field(2);
        asserterror Fld.FieldError();
        Observer.ObserveError('fielderror');
        asserterror Fld.FieldError('custom text');
        Observer.ObserveError('fielderror_text');
        asserterror Fld.FieldError('');
        Observer.ObserveError('fielderror_empty');
        Fld := RecRef.Field(3);
        asserterror Fld.FieldError();
        Observer.ObserveError('fielderror_int');
        asserterror Fld.FieldError('msg');
        Observer.ObserveError('fielderror_int_text');
        Fld := RecRef.Field(9);
        asserterror Fld.FieldError('msg');
        Observer.ObserveError('fielderror_option');
        Fld := RecRef.Field(10);
        asserterror Fld.FieldError('msg');
        Observer.ObserveError('fielderror_enum');
        Observer.Expect('fielderror|text', 'Txt Caption must not be Text 2 in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('fielderror_text|text', 'Txt Caption custom text in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror_text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('fielderror_empty|text', 'Txt Caption must not be Text 2 in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror_empty|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('fielderror_int|text', 'Int must not be 20 in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror_int|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('fielderror_int_text|text', 'Int msg in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror_int_text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('fielderror_option|text', 'Opt msg in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror_option|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('fielderror_enum|text', 'Col msg in RfT Data Caption Code Caption=''D2''.');
        Observer.Expect('fielderror_enum|code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;
}
