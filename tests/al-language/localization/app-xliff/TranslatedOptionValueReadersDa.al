// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT DK Row (82861) and LT DK Kind (82860) of TranslatedCaptionsDa.al, Translations/AL Language Coverage Tests.da-DK.xlf
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app, same results on BC 27.5, 28.5 and 29.0.
// Facts: every reader of the value of a translated Option field (FieldRef.Value, and a Variant holding it) gives the caption of the
//   language that is current when the value is READ AS TEXT, not when it was taken from the field (switch per reader: TranslatedOptionSwitchDa.al): StrSubstNo, format tokens, Message,
//   Error, a Text parameter, filters, TestField error text, writes into Text and Code fields. Ordinal for <Number>, Integer and
//   an Option variable (its own member name). A constant Row.Opt::Posted in a Variant gives the ordinal. Text := Variant raises
//   TypeConversion. An Enum field value behaves the same for Format, StrSubstNo and a later language change.
// BC versions: 27+

codeunit 78949 "LT DK Value Readers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Seen := Message;
    end;

    local procedure Posted(var RR: RecordRef)
    var
        Row: Record "LT DK Row";
    begin
        Row.Init();
        Row.Opt := Row.Opt::Posted;
        Row.St := Row.St::High;
        RR.GetTable(Row);
    end;

    local procedure TakeText(T: Text): Text
    begin
        exit(T);
    end;

    [TryFunction]
    local procedure TryText(V: Variant; var T: Text)
    begin
        T := V;
    end;

    [TryFunction]
    local procedure TryCodeValue(V: Variant; var C: Code[20])
    begin
        C := V;
    end;

    [TryFunction]
    local procedure TryInteger(V: Variant; var I: Integer)
    begin
        I := V;
    end;

    [TryFunction]
    local procedure TryOption(V: Variant; var T: Text)
    var
        O: Option Draft,Posted;
    begin
        O := V;
        T := Format(O);
    end;

    local procedure Readers(P: Text)
    var
        Row: Record "LT DK Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        T: Text;
        C: Code[20];
        I: Integer;
    begin
        Posted(RR);
        FR := RR.Field(3);
        V := FR.Value;
        W := Row.Opt::Posted;
        Observer.Observe(P + 'strsubstno_fieldref', StrSubstNo('%1', FR.Value));
        Observer.Observe(P + 'strsubstno_variant', StrSubstNo('%1', V));
        Observer.Observe(P + 'strsubstno_variant_of_constant', StrSubstNo('%1', W));
        Observer.Observe(P + 'strsubstno_fieldref_hash', StrSubstNo('#1##########', V));
        Observer.Observe(P + 'format_text_token', Format(V, 0, '<Text>'));
        Observer.Observe(P + 'format_number_token', Format(V, 0, '<Number>'));
        Observer.Observe(P + 'format_standard_string', Format(V, 0, '<Standard Format,0>'));
        Observer.Observe(P + 'format_length10', Format(V, 10));
        if TryText(V, T) then
            Observer.Observe(P + 'assign_text', T)
        else
            Observer.ObserveError(P + 'assign_text_error');
        if TryCodeValue(V, C) then
            Observer.Observe(P + 'assign_code', C)
        else
            Observer.ObserveError(P + 'assign_code_error');
        if TryInteger(V, I) then
            Observer.Observe(P + 'assign_integer', Format(I))
        else
            Observer.ObserveError(P + 'assign_integer_error');
        if TryOption(V, T) then
            Observer.Observe(P + 'assign_option_variable', T)
        else
            Observer.ObserveError(P + 'assign_option_variable_error');
        Observer.Observe(P + 'text_parameter', TakeText(FR.Value));
    end;

    [Test]
    procedure ReadersDanish()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Readers('da_');
        GlobalLanguage(Original);
        Observer.Expect('da_strsubstno_fieldref', 'Bogført');
        Observer.Expect('da_strsubstno_variant', 'Bogført');
        Observer.Expect('da_strsubstno_variant_of_constant', '1');
        Observer.Expect('da_strsubstno_fieldref_hash', 'Bogført     ');
        Observer.Expect('da_format_text_token', 'Bogført');
        Observer.Expect('da_format_number_token', '1');
        Observer.Expect('da_format_standard_string', 'Bogført');
        Observer.Expect('da_format_length10', 'Bogført   ');
        Observer.Expect('da_assign_text_error|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_assign_text_error|code', 'TypeConversion');
        Observer.Expect('da_assign_code_error|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('da_assign_code_error|code', 'TypeConversion');
        Observer.Expect('da_assign_integer', '1');
        Observer.Expect('da_assign_option_variable', 'Posted');
        Observer.Expect('da_text_parameter', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure ReadersEnglish()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Readers('en_');
        GlobalLanguage(Original);
        Observer.Expect('en_strsubstno_fieldref', 'Posted Cap');
        Observer.Expect('en_strsubstno_variant', 'Posted Cap');
        Observer.Expect('en_strsubstno_variant_of_constant', '1');
        Observer.Expect('en_strsubstno_fieldref_hash', 'Posted Cap  ');
        Observer.Expect('en_format_text_token', 'Posted Cap');
        Observer.Expect('en_format_number_token', '1');
        Observer.Expect('en_format_standard_string', 'Posted Cap');
        Observer.Expect('en_format_length10', 'Posted Cap');
        Observer.Expect('en_assign_text_error|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_assign_text_error|code', 'TypeConversion');
        Observer.Expect('en_assign_code_error|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('en_assign_code_error|code', 'TypeConversion');
        Observer.Expect('en_assign_integer', '1');
        Observer.Expect('en_assign_option_variable', 'Posted');
        Observer.Expect('en_text_parameter', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure MessageAndError()
    var
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Posted(RR);
        V := RR.Field(3).Value;
        Message('%1', RR.Field(3).Value);
        Observer.Observe('message_fieldref', Seen);
        Message(Format(V));
        Observer.Observe('message_format', Seen);
        asserterror Error('%1', RR.Field(3).Value);
        Observer.ObserveError('error_fieldref');
        asserterror Error('%1', V);
        Observer.ObserveError('error_variant');
        GlobalLanguage(Original);
        Observer.Expect('message_fieldref', 'Bogført');
        Observer.Expect('message_format', 'Bogført');
        Observer.Expect('error_fieldref|text', 'Bogført');
        Observer.Expect('error_fieldref|code', 'Dialog');
        Observer.Expect('error_variant|text', 'Bogført');
        Observer.Expect('error_variant|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LanguageSwitchAfterRead()
    var
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Posted(RR);
        GlobalLanguage(1033);
        V := RR.Field(3).Value;
        GlobalLanguage(1030);
        Observer.Observe('read1033_format1030', Format(V));
        V := RR.Field(3).Value;
        GlobalLanguage(1033);
        Observer.Observe('read1030_format1033', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('read1033_format1030', 'Bogført');
        Observer.Expect('read1030_format1033', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRowAndWrites()
    var
        Row: Record "LT DK Row";
        Other: Record "LT DK Row";
        RR: RecordRef;
        RR2: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Row.DeleteAll();
        Row.K := 1;
        Row.Opt := Row.Opt::Posted;
        Row.Insert();
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        RR.Open(Database::"LT DK Row");
        RR.FindFirst();
        V := RR.Field(3).Value;
        Observer.Observe('stored_format', Format(V));
        Observer.Observe('stored_strsubstno', StrSubstNo('%1', RR.Field(3).Value));
        Other.Init();
        RR2.GetTable(Other);
        FR := RR2.Field(4);
        FR.Value := V;
        Observer.Observe('write_into_text_field', Format(FR.Value));
        FR := RR2.Field(2);
        FR.Value := V;
        Observer.Observe('write_into_code_field', Format(FR.Value));
        FR := RR2.Field(1);
        FR.Value := V;
        Observer.Observe('write_into_integer_field', Format(FR.Value));
        FR := RR2.Field(3);
        FR.Value := V;
        Observer.Observe('write_into_option_field', Format(FR.Value) + '|' + Format(FR.Value, 0, 2));
        GlobalLanguage(Original);
        Observer.Expect('stored_format', 'Bogført');
        Observer.Expect('stored_strsubstno', 'Bogført');
        Observer.Expect('write_into_text_field', 'Bogført');
        Observer.Expect('write_into_code_field', 'BOGFØRT');
        Observer.Expect('write_into_integer_field', '1');
        Observer.Expect('write_into_option_field', 'Bogført|1');
        Observer.Verify();
    end;

    [Test]
    procedure Filters()
    var
        Row: Record "LT DK Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Posted(RR);
        V := RR.Field(3).Value;
        FR := RR.Field(3);
        FR.SetRange(V);
        Observer.Observe('fieldref_setrange', FR.GetFilter());
        FR.SetRange();
        FR.SetFilter('%1', V);
        Observer.Observe('fieldref_setfilter', FR.GetFilter());
        Row.SetRange(Opt, V);
        Observer.Observe('record_setrange', Row.GetFilter(Opt));
        Observer.Observe('record_getfilters', Row.GetFilters());
        Row.Reset();
        Row.SetFilter(Opt, '%1', V);
        Observer.Observe('record_setfilter', Row.GetFilter(Opt));
        Row.Reset();
        Row.SetFilter(NoCap, '%1', V);
        Observer.Observe('setfilter_on_code_field', Row.GetFilter(NoCap));
        GlobalLanguage(Original);
        Observer.Expect('fieldref_setrange', 'Bogført');
        Observer.Expect('fieldref_setfilter', 'Bogført');
        Observer.Expect('record_setrange', 'Bogført');
        Observer.Expect('record_getfilters', 'Valgfelt: Bogført');
        Observer.Expect('record_setfilter', 'Bogført');
        Observer.Expect('setfilter_on_code_field', 'BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldWithValue()
    var
        Row: Record "LT DK Row";
        RR: RecordRef;
        Draft: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Posted(RR);
        V := RR.Field(3).Value;
        Row.Init();
        Draft.GetTable(Row);
        FR := Draft.Field(3);
        asserterror FR.TestField(V);
        Observer.ObserveError('testfield_value');
        GlobalLanguage(Original);
        Observer.Expect('testfield_value|text', 'Valgfelt skal være lig med ''Bogført''  i TC Række: Nøgle=0. Den aktuelle værdi er ''Kladde''.');
        Observer.Expect('testfield_value|code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFieldValue()
    var
        RR: RecordRef;
        V: Variant;
        Original: Integer;
        T: Text;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Posted(RR);
        V := RR.Field(7).Value;
        Observer.Observe('enum_format', Format(RR.Field(7).Value));
        Observer.Observe('enum_format_variant', Format(V));
        Observer.Observe('enum_strsubstno', StrSubstNo('%1', V));
        if TryText(V, T) then
            Observer.Observe('enum_assign_text', T)
        else
            Observer.ObserveError('enum_assign_text_error');
        GlobalLanguage(1033);
        Observer.Observe('enum_read1030_format1033', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('enum_format', 'Høj');
        Observer.Expect('enum_format_variant', 'Høj');
        Observer.Expect('enum_strsubstno', 'Høj');
        Observer.Expect('enum_assign_text_error|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('enum_assign_text_error|code', 'TypeConversion');
        Observer.Expect('enum_read1030_format1033', 'High Cap');
        Observer.Verify();
    end;
}
