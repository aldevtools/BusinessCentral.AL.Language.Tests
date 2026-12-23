// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT DK Row (82861) of TranslatedCaptionsDa.al, Translations/AL Language Coverage Tests.da-DK.xlf
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5; this pull request run measures the corpus form on 27.5, 28.5 and 29.0.
// Facts: a Variant taken from a translated Option field (FieldRef.Value or the field) under da-DK and used under en-US, and the
//   reverse. StrSubstNo, Message, Error, Format, FieldRef.TestField, Validate into the Text and Code fields and FieldRef.Value :=
//   give the caption of the language current at use. Text, Code and field := Variant, a Text or Code parameter and FieldError
//   raise TypeConversion. A filter on the Text or Code field keeps the caption of the language current when the filter was SET,
//   whichever language was current when the Variant was taken. StrMenu takes a Variant holding text.
// BC versions: 27+

codeunit 78961 "LT DK Value Switch"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;

    [Test]
    [HandlerFunctions('Msg')]
    procedure SwitchRead_TakenDanish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('strsubstno', false, 'da_fr_strsubstno', 1030, 1033);
        Cell('strsubstno', true, 'da_ro_strsubstno', 1030, 1033);
        Cell('message', false, 'da_fr_message', 1030, 1033);
        Cell('message', true, 'da_ro_message', 1030, 1033);
        Cell('error', false, 'da_fr_error', 1030, 1033);
        Cell('error', true, 'da_ro_error', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_strsubstno', 'Posted Cap');
        Observer.Expect('da_ro_strsubstno', 'Posted Cap');
        Observer.Expect('da_fr_message', 'Posted Cap');
        Observer.Expect('da_ro_message', 'Posted Cap');
        Observer.Expect('da_fr_error|text', 'Posted Cap');
        Observer.Expect('da_fr_error|code', 'Dialog');
        Observer.Expect('da_ro_error|text', 'Posted Cap');
        Observer.Expect('da_ro_error|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenDanish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('format', false, 'da_fr_format', 1030, 1033);
        Cell('format', true, 'da_ro_format', 1030, 1033);
        Cell('text_param', false, 'da_fr_text_param', 1030, 1033);
        Cell('text_param', true, 'da_ro_text_param', 1030, 1033);
        Cell('code_param', false, 'da_fr_code_param', 1030, 1033);
        Cell('code_param', true, 'da_ro_code_param', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_format', 'Posted Cap');
        Observer.Expect('da_ro_format', 'Posted Cap');
        Observer.Expect('da_fr_text_param|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_fr_text_param|code', 'TypeConversion');
        Observer.Expect('da_ro_text_param|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_ro_text_param|code', 'TypeConversion');
        Observer.Expect('da_fr_code_param|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('da_fr_code_param|code', 'TypeConversion');
        Observer.Expect('da_ro_code_param|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('da_ro_code_param|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenDanish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_testfield', false, 'da_fr_fr_testfield', 1030, 1033);
        Cell('fr_testfield', true, 'da_ro_fr_testfield', 1030, 1033);
        Cell('rec_fielderror', false, 'da_fr_rec_fielderror', 1030, 1033);
        Cell('rec_fielderror', true, 'da_ro_rec_fielderror', 1030, 1033);
        Cell('fr_fielderror', false, 'da_fr_fr_fielderror', 1030, 1033);
        Cell('fr_fielderror', true, 'da_ro_fr_fielderror', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_fr_testfield|text', 'Opt must be equal to ''Posted Cap''  in TC Row Cap: TC Key Cap=0. Current value is ''Draft Cap''.');
        Observer.Expect('da_fr_fr_testfield|code', 'TestField');
        Observer.Expect('da_ro_fr_testfield|text', 'Opt must be equal to ''Posted Cap''  in TC Row Cap: TC Key Cap=0. Current value is ''Draft Cap''.');
        Observer.Expect('da_ro_fr_testfield|code', 'TestField');
        Observer.Expect('da_fr_rec_fielderror|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_fr_rec_fielderror|code', 'TypeConversion');
        Observer.Expect('da_ro_rec_fielderror|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_ro_rec_fielderror|code', 'TypeConversion');
        Observer.Expect('da_fr_fr_fielderror|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_fr_fr_fielderror|code', 'TypeConversion');
        Observer.Expect('da_ro_fr_fielderror|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_ro_fr_fielderror|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenDanish_4()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('assign_text', false, 'da_fr_assign_text', 1030, 1033);
        Cell('assign_text', true, 'da_ro_assign_text', 1030, 1033);
        Cell('assign_code', false, 'da_fr_assign_code', 1030, 1033);
        Cell('assign_code', true, 'da_ro_assign_code', 1030, 1033);
        Cell('textfield_assign', false, 'da_fr_textfield_assign', 1030, 1033);
        Cell('textfield_assign', true, 'da_ro_textfield_assign', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_assign_text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_fr_assign_text|code', 'TypeConversion');
        Observer.Expect('da_ro_assign_text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_ro_assign_text|code', 'TypeConversion');
        Observer.Expect('da_fr_assign_code|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('da_fr_assign_code|code', 'TypeConversion');
        Observer.Expect('da_ro_assign_code|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('da_ro_assign_code|code', 'TypeConversion');
        Observer.Expect('da_fr_textfield_assign|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_fr_textfield_assign|code', 'TypeConversion');
        Observer.Expect('da_ro_textfield_assign|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('da_ro_textfield_assign|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenDanish_5()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('codefield_assign', false, 'da_fr_codefield_assign', 1030, 1033);
        Cell('codefield_assign', true, 'da_ro_codefield_assign', 1030, 1033);
        Cell('validate_text', false, 'da_fr_validate_text', 1030, 1033);
        Cell('validate_text', true, 'da_ro_validate_text', 1030, 1033);
        Cell('validate_code', false, 'da_fr_validate_code', 1030, 1033);
        Cell('validate_code', true, 'da_ro_validate_code', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_codefield_assign|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('da_fr_codefield_assign|code', 'TypeConversion');
        Observer.Expect('da_ro_codefield_assign|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.');
        Observer.Expect('da_ro_codefield_assign|code', 'TypeConversion');
        Observer.Expect('da_fr_validate_text', 'Posted Cap');
        Observer.Expect('da_ro_validate_text', 'Posted Cap');
        Observer.Expect('da_fr_validate_code', 'POSTED CAP');
        Observer.Expect('da_ro_validate_code', 'POSTED CAP');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenDanish_6()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_validate_text', false, 'da_fr_fr_validate_text', 1030, 1033);
        Cell('fr_validate_text', true, 'da_ro_fr_validate_text', 1030, 1033);
        Cell('fr_validate_code', false, 'da_fr_fr_validate_code', 1030, 1033);
        Cell('fr_validate_code', true, 'da_ro_fr_validate_code', 1030, 1033);
        Cell('fr_value_text', false, 'da_fr_fr_value_text', 1030, 1033);
        Cell('fr_value_text', true, 'da_ro_fr_value_text', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_fr_validate_text', 'Posted Cap');
        Observer.Expect('da_ro_fr_validate_text', 'Posted Cap');
        Observer.Expect('da_fr_fr_validate_code', 'POSTED CAP');
        Observer.Expect('da_ro_fr_validate_code', 'POSTED CAP');
        Observer.Expect('da_fr_fr_value_text', 'Posted Cap');
        Observer.Expect('da_ro_fr_value_text', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenDanish_7()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_value_code', false, 'da_fr_fr_value_code', 1030, 1033);
        Cell('fr_value_code', true, 'da_ro_fr_value_code', 1030, 1033);
        Cell('held_fieldref', false, 'da_fr_held_fieldref', 1030, 1033);
        Cell('held_testfield', false, 'da_fr_held_testfield', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_fr_value_code', 'POSTED CAP');
        Observer.Expect('da_ro_fr_value_code', 'POSTED CAP');
        Observer.Expect('da_fr_held_fieldref', 'Posted Cap');
        Observer.Expect('da_fr_held_testfield|text', 'Opt must be equal to ''Posted Cap''  in TC Row Cap: TC Key Cap=0. Current value is ''Draft Cap''.');
        Observer.Expect('da_fr_held_testfield|code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_text_setrange_v', false, 'da_fr_sw_text_setrange_v', 1030, 1033);
        Cell('sw_text_setrange_v', true, 'da_ro_sw_text_setrange_v', 1030, 1033);
        Cell('late_text_setrange_v', false, 'da_fr_late_text_setrange_v', 1030, 1033);
        Cell('late_text_setrange_v', true, 'da_ro_late_text_setrange_v', 1030, 1033);
        Cell('sw_text_setfilter_v', false, 'da_fr_sw_text_setfilter_v', 1030, 1033);
        Cell('sw_text_setfilter_v', true, 'da_ro_sw_text_setfilter_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_sw_text_setrange_v', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_ro_sw_text_setrange_v', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_fr_late_text_setrange_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_ro_late_text_setrange_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_fr_sw_text_setfilter_v', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_ro_sw_text_setfilter_v', 'Bogført # ML Field: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('late_text_setfilter_v', false, 'da_fr_late_text_setfilter_v', 1030, 1033);
        Cell('late_text_setfilter_v', true, 'da_ro_late_text_setfilter_v', 1030, 1033);
        Cell('sw_text_setrange_frvalue', false, 'da_fr_sw_text_setrange_frvalue', 1030, 1033);
        Cell('late_text_setrange_frvalue', false, 'da_fr_late_text_setrange_frvalue', 1030, 1033);
        Cell('sw_text_setfilter_frvalue', false, 'da_fr_sw_text_setfilter_frvalue', 1030, 1033);
        Cell('late_text_setfilter_frvalue', false, 'da_fr_late_text_setfilter_frvalue', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_late_text_setfilter_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_ro_late_text_setfilter_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_fr_sw_text_setrange_frvalue', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_fr_late_text_setrange_frvalue', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_fr_sw_text_setfilter_frvalue', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_fr_late_text_setfilter_frvalue', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_text_fr_setrange_v', false, 'da_fr_sw_text_fr_setrange_v', 1030, 1033);
        Cell('sw_text_fr_setrange_v', true, 'da_ro_sw_text_fr_setrange_v', 1030, 1033);
        Cell('late_text_fr_setrange_v', false, 'da_fr_late_text_fr_setrange_v', 1030, 1033);
        Cell('late_text_fr_setrange_v', true, 'da_ro_late_text_fr_setrange_v', 1030, 1033);
        Cell('sw_text_fr_setfilter_v', false, 'da_fr_sw_text_fr_setfilter_v', 1030, 1033);
        Cell('sw_text_fr_setfilter_v', true, 'da_ro_sw_text_fr_setfilter_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_sw_text_fr_setrange_v', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_ro_sw_text_fr_setrange_v', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_fr_late_text_fr_setrange_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_ro_late_text_fr_setrange_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_fr_sw_text_fr_setfilter_v', 'Bogført # ML Field: Bogført');
        Observer.Expect('da_ro_sw_text_fr_setfilter_v', 'Bogført # ML Field: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_4()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('late_text_fr_setfilter_v', false, 'da_fr_late_text_fr_setfilter_v', 1030, 1033);
        Cell('late_text_fr_setfilter_v', true, 'da_ro_late_text_fr_setfilter_v', 1030, 1033);
        Cell('sw_code_setrange_v', false, 'da_fr_sw_code_setrange_v', 1030, 1033);
        Cell('sw_code_setrange_v', true, 'da_ro_sw_code_setrange_v', 1030, 1033);
        Cell('late_code_setrange_v', false, 'da_fr_late_code_setrange_v', 1030, 1033);
        Cell('late_code_setrange_v', true, 'da_ro_late_code_setrange_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_late_text_fr_setfilter_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_ro_late_text_fr_setfilter_v', 'Posted Cap # ML Field: Posted Cap | Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('da_fr_sw_code_setrange_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_ro_sw_code_setrange_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_fr_late_code_setrange_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('da_ro_late_code_setrange_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_5()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_code_setfilter_v', false, 'da_fr_sw_code_setfilter_v', 1030, 1033);
        Cell('sw_code_setfilter_v', true, 'da_ro_sw_code_setfilter_v', 1030, 1033);
        Cell('late_code_setfilter_v', false, 'da_fr_late_code_setfilter_v', 1030, 1033);
        Cell('late_code_setfilter_v', true, 'da_ro_late_code_setfilter_v', 1030, 1033);
        Cell('sw_code_setrange_frvalue', false, 'da_fr_sw_code_setrange_frvalue', 1030, 1033);
        Cell('late_code_setrange_frvalue', false, 'da_fr_late_code_setrange_frvalue', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_sw_code_setfilter_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_ro_sw_code_setfilter_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_fr_late_code_setfilter_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('da_ro_late_code_setfilter_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('da_fr_sw_code_setrange_frvalue', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_fr_late_code_setrange_frvalue', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_6()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_code_setfilter_frvalue', false, 'da_fr_sw_code_setfilter_frvalue', 1030, 1033);
        Cell('late_code_setfilter_frvalue', false, 'da_fr_late_code_setfilter_frvalue', 1030, 1033);
        Cell('sw_code_fr_setrange_v', false, 'da_fr_sw_code_fr_setrange_v', 1030, 1033);
        Cell('sw_code_fr_setrange_v', true, 'da_ro_sw_code_fr_setrange_v', 1030, 1033);
        Cell('late_code_fr_setrange_v', false, 'da_fr_late_code_fr_setrange_v', 1030, 1033);
        Cell('late_code_fr_setrange_v', true, 'da_ro_late_code_fr_setrange_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_sw_code_setfilter_frvalue', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_fr_late_code_setfilter_frvalue', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('da_fr_sw_code_fr_setrange_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_ro_sw_code_fr_setrange_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_fr_late_code_fr_setrange_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('da_ro_late_code_fr_setrange_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenDanish_7()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_code_fr_setfilter_v', false, 'da_fr_sw_code_fr_setfilter_v', 1030, 1033);
        Cell('sw_code_fr_setfilter_v', true, 'da_ro_sw_code_fr_setfilter_v', 1030, 1033);
        Cell('late_code_fr_setfilter_v', false, 'da_fr_late_code_fr_setfilter_v', 1030, 1033);
        Cell('late_code_fr_setfilter_v', true, 'da_ro_late_code_fr_setfilter_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_sw_code_fr_setfilter_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_ro_sw_code_fr_setfilter_v', 'BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('da_fr_late_code_fr_setfilter_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('da_ro_late_code_fr_setfilter_v', 'POSTED CAP # NoCap: POSTED CAP | POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure SwitchRead_TakenEnglish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('strsubstno', false, 'en_fr_strsubstno', 1033, 1030);
        Cell('strsubstno', true, 'en_ro_strsubstno', 1033, 1030);
        Cell('message', false, 'en_fr_message', 1033, 1030);
        Cell('message', true, 'en_ro_message', 1033, 1030);
        Cell('error', false, 'en_fr_error', 1033, 1030);
        Cell('error', true, 'en_ro_error', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_strsubstno', 'Bogført');
        Observer.Expect('en_ro_strsubstno', 'Bogført');
        Observer.Expect('en_fr_message', 'Bogført');
        Observer.Expect('en_ro_message', 'Bogført');
        Observer.Expect('en_fr_error|text', 'Bogført');
        Observer.Expect('en_fr_error|code', 'Dialog');
        Observer.Expect('en_ro_error|text', 'Bogført');
        Observer.Expect('en_ro_error|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenEnglish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('format', false, 'en_fr_format', 1033, 1030);
        Cell('format', true, 'en_ro_format', 1033, 1030);
        Cell('text_param', false, 'en_fr_text_param', 1033, 1030);
        Cell('text_param', true, 'en_ro_text_param', 1033, 1030);
        Cell('code_param', false, 'en_fr_code_param', 1033, 1030);
        Cell('code_param', true, 'en_ro_code_param', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_format', 'Bogført');
        Observer.Expect('en_ro_format', 'Bogført');
        Observer.Expect('en_fr_text_param|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_fr_text_param|code', 'TypeConversion');
        Observer.Expect('en_ro_text_param|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_ro_text_param|code', 'TypeConversion');
        Observer.Expect('en_fr_code_param|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('en_fr_code_param|code', 'TypeConversion');
        Observer.Expect('en_ro_code_param|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('en_ro_code_param|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenEnglish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_testfield', false, 'en_fr_fr_testfield', 1033, 1030);
        Cell('fr_testfield', true, 'en_ro_fr_testfield', 1033, 1030);
        Cell('rec_fielderror', false, 'en_fr_rec_fielderror', 1033, 1030);
        Cell('rec_fielderror', true, 'en_ro_rec_fielderror', 1033, 1030);
        Cell('fr_fielderror', false, 'en_fr_fr_fielderror', 1033, 1030);
        Cell('fr_fielderror', true, 'en_ro_fr_fielderror', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_fr_testfield|text', 'Valgfelt skal være lig med ''Bogført''  i TC Række: Nøgle=0. Den aktuelle værdi er ''Kladde''.');
        Observer.Expect('en_fr_fr_testfield|code', 'TestField');
        Observer.Expect('en_ro_fr_testfield|text', 'Valgfelt skal være lig med ''Bogført''  i TC Række: Nøgle=0. Den aktuelle værdi er ''Kladde''.');
        Observer.Expect('en_ro_fr_testfield|code', 'TestField');
        Observer.Expect('en_fr_rec_fielderror|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_fr_rec_fielderror|code', 'TypeConversion');
        Observer.Expect('en_ro_rec_fielderror|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_ro_rec_fielderror|code', 'TypeConversion');
        Observer.Expect('en_fr_fr_fielderror|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_fr_fr_fielderror|code', 'TypeConversion');
        Observer.Expect('en_ro_fr_fielderror|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_ro_fr_fielderror|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenEnglish_4()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('assign_text', false, 'en_fr_assign_text', 1033, 1030);
        Cell('assign_text', true, 'en_ro_assign_text', 1033, 1030);
        Cell('assign_code', false, 'en_fr_assign_code', 1033, 1030);
        Cell('assign_code', true, 'en_ro_assign_code', 1033, 1030);
        Cell('textfield_assign', false, 'en_fr_textfield_assign', 1033, 1030);
        Cell('textfield_assign', true, 'en_ro_textfield_assign', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_assign_text|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_fr_assign_text|code', 'TypeConversion');
        Observer.Expect('en_ro_assign_text|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_ro_assign_text|code', 'TypeConversion');
        Observer.Expect('en_fr_assign_code|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('en_fr_assign_code|code', 'TypeConversion');
        Observer.Expect('en_ro_assign_code|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('en_ro_assign_code|code', 'TypeConversion');
        Observer.Expect('en_fr_textfield_assign|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_fr_textfield_assign|code', 'TypeConversion');
        Observer.Expect('en_ro_textfield_assign|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('en_ro_textfield_assign|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenEnglish_5()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('codefield_assign', false, 'en_fr_codefield_assign', 1033, 1030);
        Cell('codefield_assign', true, 'en_ro_codefield_assign', 1033, 1030);
        Cell('validate_text', false, 'en_fr_validate_text', 1033, 1030);
        Cell('validate_text', true, 'en_ro_validate_text', 1033, 1030);
        Cell('validate_code', false, 'en_fr_validate_code', 1033, 1030);
        Cell('validate_code', true, 'en_ro_validate_code', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_codefield_assign|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('en_fr_codefield_assign|code', 'TypeConversion');
        Observer.Expect('en_ro_codefield_assign|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.');
        Observer.Expect('en_ro_codefield_assign|code', 'TypeConversion');
        Observer.Expect('en_fr_validate_text', 'Bogført');
        Observer.Expect('en_ro_validate_text', 'Bogført');
        Observer.Expect('en_fr_validate_code', 'BOGFØRT');
        Observer.Expect('en_ro_validate_code', 'BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenEnglish_6()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_validate_text', false, 'en_fr_fr_validate_text', 1033, 1030);
        Cell('fr_validate_text', true, 'en_ro_fr_validate_text', 1033, 1030);
        Cell('fr_validate_code', false, 'en_fr_fr_validate_code', 1033, 1030);
        Cell('fr_validate_code', true, 'en_ro_fr_validate_code', 1033, 1030);
        Cell('fr_value_text', false, 'en_fr_fr_value_text', 1033, 1030);
        Cell('fr_value_text', true, 'en_ro_fr_value_text', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_fr_validate_text', 'Bogført');
        Observer.Expect('en_ro_fr_validate_text', 'Bogført');
        Observer.Expect('en_fr_fr_validate_code', 'BOGFØRT');
        Observer.Expect('en_ro_fr_validate_code', 'BOGFØRT');
        Observer.Expect('en_fr_fr_value_text', 'Bogført');
        Observer.Expect('en_ro_fr_value_text', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchRead_TakenEnglish_7()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_value_code', false, 'en_fr_fr_value_code', 1033, 1030);
        Cell('fr_value_code', true, 'en_ro_fr_value_code', 1033, 1030);
        Cell('held_fieldref', false, 'en_fr_held_fieldref', 1033, 1030);
        Cell('held_testfield', false, 'en_fr_held_testfield', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_fr_value_code', 'BOGFØRT');
        Observer.Expect('en_ro_fr_value_code', 'BOGFØRT');
        Observer.Expect('en_fr_held_fieldref', 'Bogført');
        Observer.Expect('en_fr_held_testfield|text', 'Valgfelt skal være lig med ''Bogført''  i TC Række: Nøgle=0. Den aktuelle værdi er ''Kladde''.');
        Observer.Expect('en_fr_held_testfield|code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_text_setrange_v', false, 'en_fr_sw_text_setrange_v', 1033, 1030);
        Cell('sw_text_setrange_v', true, 'en_ro_sw_text_setrange_v', 1033, 1030);
        Cell('late_text_setrange_v', false, 'en_fr_late_text_setrange_v', 1033, 1030);
        Cell('late_text_setrange_v', true, 'en_ro_late_text_setrange_v', 1033, 1030);
        Cell('sw_text_setfilter_v', false, 'en_fr_sw_text_setfilter_v', 1033, 1030);
        Cell('sw_text_setfilter_v', true, 'en_ro_sw_text_setfilter_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_sw_text_setrange_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_ro_sw_text_setrange_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_fr_late_text_setrange_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_ro_late_text_setrange_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_fr_sw_text_setfilter_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_ro_sw_text_setfilter_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('late_text_setfilter_v', false, 'en_fr_late_text_setfilter_v', 1033, 1030);
        Cell('late_text_setfilter_v', true, 'en_ro_late_text_setfilter_v', 1033, 1030);
        Cell('sw_text_setrange_frvalue', false, 'en_fr_sw_text_setrange_frvalue', 1033, 1030);
        Cell('late_text_setrange_frvalue', false, 'en_fr_late_text_setrange_frvalue', 1033, 1030);
        Cell('sw_text_setfilter_frvalue', false, 'en_fr_sw_text_setfilter_frvalue', 1033, 1030);
        Cell('late_text_setfilter_frvalue', false, 'en_fr_late_text_setfilter_frvalue', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_late_text_setfilter_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_ro_late_text_setfilter_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_fr_sw_text_setrange_frvalue', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_fr_late_text_setrange_frvalue', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_fr_sw_text_setfilter_frvalue', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_fr_late_text_setfilter_frvalue', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_text_fr_setrange_v', false, 'en_fr_sw_text_fr_setrange_v', 1033, 1030);
        Cell('sw_text_fr_setrange_v', true, 'en_ro_sw_text_fr_setrange_v', 1033, 1030);
        Cell('late_text_fr_setrange_v', false, 'en_fr_late_text_fr_setrange_v', 1033, 1030);
        Cell('late_text_fr_setrange_v', true, 'en_ro_late_text_fr_setrange_v', 1033, 1030);
        Cell('sw_text_fr_setfilter_v', false, 'en_fr_sw_text_fr_setfilter_v', 1033, 1030);
        Cell('sw_text_fr_setfilter_v', true, 'en_ro_sw_text_fr_setfilter_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_sw_text_fr_setrange_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_ro_sw_text_fr_setrange_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_fr_late_text_fr_setrange_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_ro_late_text_fr_setrange_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_fr_sw_text_fr_setfilter_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Expect('en_ro_sw_text_fr_setfilter_v', 'Posted Cap # ML Felt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_4()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('late_text_fr_setfilter_v', false, 'en_fr_late_text_fr_setfilter_v', 1033, 1030);
        Cell('late_text_fr_setfilter_v', true, 'en_ro_late_text_fr_setfilter_v', 1033, 1030);
        Cell('sw_code_setrange_v', false, 'en_fr_sw_code_setrange_v', 1033, 1030);
        Cell('sw_code_setrange_v', true, 'en_ro_sw_code_setrange_v', 1033, 1030);
        Cell('late_code_setrange_v', false, 'en_fr_late_code_setrange_v', 1033, 1030);
        Cell('late_code_setrange_v', true, 'en_ro_late_code_setrange_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_late_text_fr_setfilter_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_ro_late_text_fr_setfilter_v', 'Bogført # ML Felt: Bogført | Bogført # ML Field: Bogført');
        Observer.Expect('en_fr_sw_code_setrange_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_ro_sw_code_setrange_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_fr_late_code_setrange_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('en_ro_late_code_setrange_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_5()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_code_setfilter_v', false, 'en_fr_sw_code_setfilter_v', 1033, 1030);
        Cell('sw_code_setfilter_v', true, 'en_ro_sw_code_setfilter_v', 1033, 1030);
        Cell('late_code_setfilter_v', false, 'en_fr_late_code_setfilter_v', 1033, 1030);
        Cell('late_code_setfilter_v', true, 'en_ro_late_code_setfilter_v', 1033, 1030);
        Cell('sw_code_setrange_frvalue', false, 'en_fr_sw_code_setrange_frvalue', 1033, 1030);
        Cell('late_code_setrange_frvalue', false, 'en_fr_late_code_setrange_frvalue', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_sw_code_setfilter_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_ro_sw_code_setfilter_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_fr_late_code_setfilter_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('en_ro_late_code_setfilter_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('en_fr_sw_code_setrange_frvalue', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_fr_late_code_setrange_frvalue', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_6()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_code_setfilter_frvalue', false, 'en_fr_sw_code_setfilter_frvalue', 1033, 1030);
        Cell('late_code_setfilter_frvalue', false, 'en_fr_late_code_setfilter_frvalue', 1033, 1030);
        Cell('sw_code_fr_setrange_v', false, 'en_fr_sw_code_fr_setrange_v', 1033, 1030);
        Cell('sw_code_fr_setrange_v', true, 'en_ro_sw_code_fr_setrange_v', 1033, 1030);
        Cell('late_code_fr_setrange_v', false, 'en_fr_late_code_fr_setrange_v', 1033, 1030);
        Cell('late_code_fr_setrange_v', true, 'en_ro_late_code_fr_setrange_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_sw_code_setfilter_frvalue', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_fr_late_code_setfilter_frvalue', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('en_fr_sw_code_fr_setrange_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_ro_sw_code_fr_setrange_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_fr_late_code_fr_setrange_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('en_ro_late_code_fr_setrange_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    procedure SwitchFilter_TakenEnglish_7()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_code_fr_setfilter_v', false, 'en_fr_sw_code_fr_setfilter_v', 1033, 1030);
        Cell('sw_code_fr_setfilter_v', true, 'en_ro_sw_code_fr_setfilter_v', 1033, 1030);
        Cell('late_code_fr_setfilter_v', false, 'en_fr_late_code_fr_setfilter_v', 1033, 1030);
        Cell('late_code_fr_setfilter_v', true, 'en_ro_late_code_fr_setfilter_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_sw_code_fr_setfilter_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_ro_sw_code_fr_setfilter_v', 'POSTED CAP # UdenTekst: POSTED CAP');
        Observer.Expect('en_fr_late_code_fr_setfilter_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Expect('en_ro_late_code_fr_setfilter_v', 'BOGFØRT # UdenTekst: BOGFØRT | BOGFØRT # NoCap: BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Menu')]
    procedure StrMenu_TextVariant_Danish()
    var
        W: Variant;
        Choice: Integer;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        W := 'Alpha,Beta';
        Seen := '<no handler>';
        Choice := StrMenu(W);
        Observer.Observe('da_strmenu_text_v_choice', Format(Choice));
        Observer.Observe('da_strmenu_text_v_options', Seen);
        GlobalLanguage(Original);
        Observer.Expect('da_strmenu_text_v_choice', '2');
        Observer.Expect('da_strmenu_text_v_options', 'Alpha,Beta');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Menu')]
    procedure StrMenu_TextVariant_English()
    var
        W: Variant;
        Choice: Integer;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        W := 'Alpha,Beta';
        Seen := '<no handler>';
        Choice := StrMenu(W);
        Observer.Observe('en_strmenu_text_v_choice', Format(Choice));
        Observer.Observe('en_strmenu_text_v_options', Seen);
        GlobalLanguage(Original);
        Observer.Expect('en_strmenu_text_v_choice', '2');
        Observer.Expect('en_strmenu_text_v_options', 'Alpha,Beta');
        Observer.Verify();
    end;

    local procedure Cell(Name: Text; FromRow: Boolean; ObservedName: Text; Lang: Integer; Other: Integer)
    var
        R: Text;
    begin
        GlobalLanguage(Lang);
        if Run(Name, FromRow, Lang, Other, R) then
            Observer.Observe(ObservedName, R)
        else
            Observer.ObserveError(ObservedName);
    end;

    // The Variant is taken under Lang (from FieldRef.Value, or from the field itself) and used under Other.
    [TryFunction]
    local procedure Run(Name: Text; FromRow: Boolean; Lang: Integer; Other: Integer; var R: Text)
    var
        Row: Record "LT DK Row";
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        V: Variant;
        T: Text;
        C: Code[20];
    begin
        Row.Init();
        Row.Opt := Row.Opt::Posted;
        RR.GetTable(Row);
        FR := RR.Field(3);
        if FromRow then
            V := Row.Opt
        else
            V := FR.Value;
        Row.Reset();
        case Name of
            'strsubstno':
                begin
                    GlobalLanguage(Other);
                    R := StrSubstNo('%1', V);
                end;
            'message':
                begin
                    GlobalLanguage(Other);
                    Seen := '<no handler>';
                    Message('%1', V);
                    R := Seen;
                end;
            'error':
                begin
                    GlobalLanguage(Other);
                    Error('%1', V);
                end;
            'format':
                begin
                    GlobalLanguage(Other);
                    R := Format(V);
                end;
            'text_param':
                begin
                    GlobalLanguage(Other);
                    R := TakeText(V);
                end;
            'code_param':
                begin
                    GlobalLanguage(Other);
                    R := TakeCode(V);
                end;
            'fr_testfield':
                begin
                    GlobalLanguage(Other);
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    FR.TestField(V);
                    R := 'passed';
                end;
            'rec_fielderror':
                begin
                    GlobalLanguage(Other);
                    Row.FieldError(Opt, V);
                    R := 'passed';
                end;
            'fr_fielderror':
                begin
                    GlobalLanguage(Other);
                    FR.FieldError(V);
                    R := 'passed';
                end;
            'assign_text':
                begin
                    GlobalLanguage(Other);
                    T := V;
                    R := T;
                end;
            'assign_code':
                begin
                    GlobalLanguage(Other);
                    C := V;
                    R := C;
                end;
            'textfield_assign':
                begin
                    GlobalLanguage(Other);
                    Row.MLField := V;
                    R := Row.MLField;
                end;
            'codefield_assign':
                begin
                    GlobalLanguage(Other);
                    Row.NoCap := V;
                    R := Row.NoCap;
                end;
            'validate_text':
                begin
                    GlobalLanguage(Other);
                    Row.Validate(MLField, V);
                    R := Row.MLField;
                end;
            'validate_code':
                begin
                    GlobalLanguage(Other);
                    Row.Validate(NoCap, V);
                    R := Row.NoCap;
                end;
            'fr_validate_text':
                begin
                    GlobalLanguage(Other);
                    FR2 := RR.Field(4);
                    FR2.Validate(V);
                    R := Format(FR2.Value);
                end;
            'fr_validate_code':
                begin
                    GlobalLanguage(Other);
                    FR2 := RR.Field(2);
                    FR2.Validate(V);
                    R := Format(FR2.Value);
                end;
            'fr_value_text':
                begin
                    GlobalLanguage(Other);
                    FR2 := RR.Field(4);
                    FR2.Value := V;
                    R := Format(FR2.Value);
                end;
            'fr_value_code':
                begin
                    GlobalLanguage(Other);
                    FR2 := RR.Field(2);
                    FR2.Value := V;
                    R := Format(FR2.Value);
                end;
            'held_fieldref':
                begin
                    GlobalLanguage(Other);
                    R := StrSubstNo('%1', FR.Value);
                end;
            'held_testfield':
                begin
                    GlobalLanguage(Other);
                    Row.Opt := Row.Opt::Draft;
                    Row.TestField(Opt, FR.Value);
                    R := 'passed';
                end;
            'sw_text_setrange_v':
                begin
                    Row.SetRange(MLField, V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'late_text_setrange_v':
                begin
                    GlobalLanguage(Other);
                    Row.SetRange(MLField, V);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'sw_text_setfilter_v':
                begin
                    Row.SetFilter(MLField, '%1', V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'late_text_setfilter_v':
                begin
                    GlobalLanguage(Other);
                    Row.SetFilter(MLField, '%1', V);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'sw_text_setrange_frvalue':
                begin
                    Row.SetRange(MLField, FR.Value);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'late_text_setrange_frvalue':
                begin
                    GlobalLanguage(Other);
                    Row.SetRange(MLField, FR.Value);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'sw_text_setfilter_frvalue':
                begin
                    Row.SetFilter(MLField, '%1', FR.Value);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'late_text_setfilter_frvalue':
                begin
                    GlobalLanguage(Other);
                    Row.SetFilter(MLField, '%1', FR.Value);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'sw_text_fr_setrange_v':
                begin
                    FR2 := RR.Field(4);
                    FR2.SetRange(V);
                    GlobalLanguage(Other);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'late_text_fr_setrange_v':
                begin
                    FR2 := RR.Field(4);
                    GlobalLanguage(Other);
                    FR2.SetRange(V);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'sw_text_fr_setfilter_v':
                begin
                    FR2 := RR.Field(4);
                    FR2.SetFilter('%1', V);
                    GlobalLanguage(Other);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'late_text_fr_setfilter_v':
                begin
                    FR2 := RR.Field(4);
                    GlobalLanguage(Other);
                    FR2.SetFilter('%1', V);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'sw_code_setrange_v':
                begin
                    Row.SetRange(NoCap, V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'late_code_setrange_v':
                begin
                    GlobalLanguage(Other);
                    Row.SetRange(NoCap, V);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'sw_code_setfilter_v':
                begin
                    Row.SetFilter(NoCap, '%1', V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'late_code_setfilter_v':
                begin
                    GlobalLanguage(Other);
                    Row.SetFilter(NoCap, '%1', V);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'sw_code_setrange_frvalue':
                begin
                    Row.SetRange(NoCap, FR.Value);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'late_code_setrange_frvalue':
                begin
                    GlobalLanguage(Other);
                    Row.SetRange(NoCap, FR.Value);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'sw_code_setfilter_frvalue':
                begin
                    Row.SetFilter(NoCap, '%1', FR.Value);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'late_code_setfilter_frvalue':
                begin
                    GlobalLanguage(Other);
                    Row.SetFilter(NoCap, '%1', FR.Value);
                    R := Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + Row.GetFilter(NoCap) + ' # ' + Row.GetFilters();
                end;
            'sw_code_fr_setrange_v':
                begin
                    FR2 := RR.Field(2);
                    FR2.SetRange(V);
                    GlobalLanguage(Other);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'late_code_fr_setrange_v':
                begin
                    FR2 := RR.Field(2);
                    GlobalLanguage(Other);
                    FR2.SetRange(V);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'sw_code_fr_setfilter_v':
                begin
                    FR2 := RR.Field(2);
                    FR2.SetFilter('%1', V);
                    GlobalLanguage(Other);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'late_code_fr_setfilter_v':
                begin
                    FR2 := RR.Field(2);
                    GlobalLanguage(Other);
                    FR2.SetFilter('%1', V);
                    R := FR2.GetFilter() + ' # ' + RR.GetFilters();
                    GlobalLanguage(Lang);
                    R := R + ' | ' + FR2.GetFilter() + ' # ' + RR.GetFilters();
                end;
        end;
    end;

    local procedure TakeText(T: Text): Text
    begin
        exit(T);
    end;

    local procedure TakeCode(C: Code[20]): Text
    begin
        exit(C);
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Seen := Message;
    end;

    [StrMenuHandler]
    procedure Menu(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Seen := Options;
        Choice := 2;
    end;
}
