// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT DK Row (82861) of TranslatedCaptionsDa.al, Translations/AL Language Coverage Tests.da-DK.xlf
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5; CI also measured 27.5 and 29.0, same results.
// Facts: FieldRef.Value turned into Text or Code gives the caption; Text field := Variant raises TypeConversion, Validate
//   converts it. FieldError and TestField name the caption. A field without a translation unit and a language without a
//   translation file give the source caption. Format with a length cuts the caption; an unused StrSubstNo argument is ignored.
// BC versions: 27+

codeunit 78953 "LT DK Value Conversions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure OptionValue_ToText_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('assign_text', 'da_assign_text', 1030, 1033);
        Cell('assign_code', 'da_assign_code', 1030, 1033);
        Cell('assign_text30', 'da_assign_text30', 1030, 1033);
        Cell('assign_text3', 'da_assign_text3', 1030, 1033);
        Cell('code_param', 'da_code_param', 1030, 1033);
        Cell('text30_param', 'da_text30_param', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_assign_text', 'Bogført');
        Observer.Expect('da_assign_code', 'BOGFØRT');
        Observer.Expect('da_assign_text30', 'Bogført');
        Observer.Expect('da_assign_text3|text', 'The length of the string is 7, but it must be less than or equal to 3 characters. Value: Bogført');
        Observer.Expect('da_assign_text3|code', 'StringLengthExceeded');
        Observer.Expect('da_code_param', 'BOGFØRT');
        Observer.Expect('da_text30_param', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_ToText_Danish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('text3_param', 'da_text3_param', 1030, 1033);
        Cell('textfield_assign_frvalue', 'da_textfield_assign_frvalue', 1030, 1033);
        Cell('textfield_assign_v', 'da_textfield_assign_v', 1030, 1033);
        Cell('rec_validate_text_frvalue', 'da_rec_validate_text_frvalue', 1030, 1033);
        Cell('rec_validate_text_v', 'da_rec_validate_text_v', 1030, 1033);
        Cell('fr_validate_text_frvalue', 'da_fr_validate_text_frvalue', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_text3_param|text', 'The length of the string is 7, but it must be less than or equal to 3 characters. Value: Bogført');
        Observer.Expect('da_text3_param|code', 'StringLengthExceeded');
        Observer.Expect('da_textfield_assign_frvalue', 'Bogført');
        Observer.Expect('da_textfield_assign_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_textfield_assign_v|code', 'TypeConversion');
        Observer.Expect('da_rec_validate_text_frvalue', 'Bogført');
        Observer.Expect('da_rec_validate_text_v', 'Bogført');
        Observer.Expect('da_fr_validate_text_frvalue', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_ToText_Danish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_validate_text_v', 'da_fr_validate_text_v', 1030, 1033);
        Cell('exit_frvalue', 'da_exit_frvalue', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_validate_text_v', 'Bogført');
        Observer.Expect('da_exit_frvalue', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_ToText_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('assign_text', 'en_assign_text', 1033, 1030);
        Cell('assign_code', 'en_assign_code', 1033, 1030);
        Cell('assign_text30', 'en_assign_text30', 1033, 1030);
        Cell('assign_text3', 'en_assign_text3', 1033, 1030);
        Cell('code_param', 'en_code_param', 1033, 1030);
        Cell('text30_param', 'en_text30_param', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_assign_text', 'Posted Cap');
        Observer.Expect('en_assign_code', 'POSTED CAP');
        Observer.Expect('en_assign_text30', 'Posted Cap');
        Observer.Expect('en_assign_text3|text', 'The length of the string is 10, but it must be less than or equal to 3 characters. Value: Posted Cap');
        Observer.Expect('en_assign_text3|code', 'StringLengthExceeded');
        Observer.Expect('en_code_param', 'POSTED CAP');
        Observer.Expect('en_text30_param', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_ToText_English_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('text3_param', 'en_text3_param', 1033, 1030);
        Cell('textfield_assign_frvalue', 'en_textfield_assign_frvalue', 1033, 1030);
        Cell('textfield_assign_v', 'en_textfield_assign_v', 1033, 1030);
        Cell('rec_validate_text_frvalue', 'en_rec_validate_text_frvalue', 1033, 1030);
        Cell('rec_validate_text_v', 'en_rec_validate_text_v', 1033, 1030);
        Cell('fr_validate_text_frvalue', 'en_fr_validate_text_frvalue', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_text3_param|text', 'The length of the string is 10, but it must be less than or equal to 3 characters. Value: Posted Cap');
        Observer.Expect('en_text3_param|code', 'StringLengthExceeded');
        Observer.Expect('en_textfield_assign_frvalue', 'Posted Cap');
        Observer.Expect('en_textfield_assign_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_textfield_assign_v|code', 'TypeConversion');
        Observer.Expect('en_rec_validate_text_frvalue', 'Posted Cap');
        Observer.Expect('en_rec_validate_text_v', 'Posted Cap');
        Observer.Expect('en_fr_validate_text_frvalue', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_ToText_English_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_validate_text_v', 'en_fr_validate_text_v', 1033, 1030);
        Cell('exit_frvalue', 'en_exit_frvalue', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_validate_text_v', 'Posted Cap');
        Observer.Expect('en_exit_frvalue', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FieldErrors_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_testfield_v', 'da_fr_testfield_v', 1030, 1033);
        Cell('testfield_frvalue', 'da_testfield_frvalue', 1030, 1033);
        Cell('testfield_frvalue_equal', 'da_testfield_frvalue_equal', 1030, 1033);
        Cell('fr_fielderror', 'da_fr_fielderror', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_testfield_v|text', 'Valgfelt skal være lig med ''Bogført''  i TC Række: Nøgle=0. Den aktuelle værdi er ''Kladde''.');
        Observer.Expect('da_fr_testfield_v|code', 'TestField');
        Observer.Expect('da_testfield_frvalue|text', 'Valgfelt skal være lig med ''Bogført''  i TC Række: Nøgle=0. Den aktuelle værdi er ''Kladde''.');
        Observer.Expect('da_testfield_frvalue|code', 'TestField');
        Observer.Expect('da_testfield_frvalue_equal', 'passed');
        Observer.Expect('da_fr_fielderror|text', 'Valgfelt må ikke være Bogført i TC Række Nøgle=''0''.');
        Observer.Expect('da_fr_fielderror|code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FieldErrors_Danish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_fielderror', 'da_rec_fielderror', 1030, 1033);
        Cell('fr_fielderror_text', 'da_fr_fielderror_text', 1030, 1033);
        Cell('rec_fielderror_text', 'da_rec_fielderror_text', 1030, 1033);
        Cell('fr_fielderror_v', 'da_fr_fielderror_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_rec_fielderror|text', 'Valgfelt må ikke være Bogført i TC Række Nøgle=''0''.');
        Observer.Expect('da_rec_fielderror|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('da_fr_fielderror_text|text', 'Valgfelt is bad i TC Række Nøgle=''0''.');
        Observer.Expect('da_fr_fielderror_text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('da_rec_fielderror_text|text', 'Valgfelt is bad i TC Række Nøgle=''0''.');
        Observer.Expect('da_rec_fielderror_text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('da_fr_fielderror_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_fr_fielderror_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FieldErrors_Danish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_fielderror_v', 'da_rec_fielderror_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_rec_fielderror_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_rec_fielderror_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FieldErrors_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_testfield_v', 'en_fr_testfield_v', 1033, 1030);
        Cell('testfield_frvalue', 'en_testfield_frvalue', 1033, 1030);
        Cell('testfield_frvalue_equal', 'en_testfield_frvalue_equal', 1033, 1030);
        Cell('fr_fielderror', 'en_fr_fielderror', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_testfield_v|text', 'Opt must be equal to ''Posted Cap''  in TC Row Cap: TC Key Cap=0. Current value is ''Draft Cap''.');
        Observer.Expect('en_fr_testfield_v|code', 'TestField');
        Observer.Expect('en_testfield_frvalue|text', 'Opt must be equal to ''Posted Cap''  in TC Row Cap: TC Key Cap=0. Current value is ''Draft Cap''.');
        Observer.Expect('en_testfield_frvalue|code', 'TestField');
        Observer.Expect('en_testfield_frvalue_equal', 'passed');
        Observer.Expect('en_fr_fielderror|text', 'Opt must not be Posted Cap in TC Row Cap TC Key Cap=''0''.');
        Observer.Expect('en_fr_fielderror|code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FieldErrors_English_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_fielderror', 'en_rec_fielderror', 1033, 1030);
        Cell('fr_fielderror_text', 'en_fr_fielderror_text', 1033, 1030);
        Cell('rec_fielderror_text', 'en_rec_fielderror_text', 1033, 1030);
        Cell('fr_fielderror_v', 'en_fr_fielderror_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_rec_fielderror|text', 'Opt must not be Posted Cap in TC Row Cap TC Key Cap=''0''.');
        Observer.Expect('en_rec_fielderror|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('en_fr_fielderror_text|text', 'Opt is bad in TC Row Cap TC Key Cap=''0''.');
        Observer.Expect('en_fr_fielderror_text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('en_rec_fielderror_text|text', 'Opt is bad in TC Row Cap TC Key Cap=''0''.');
        Observer.Expect('en_rec_fielderror_text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('en_fr_fielderror_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_fr_fielderror_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FieldErrors_English_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_fielderror_v', 'en_rec_fielderror_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_rec_fielderror_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_rec_fielderror_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FirstMember_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('first_format', 'da_first_format', 1030, 1033);
        Cell('first_strsubstno', 'da_first_strsubstno', 1030, 1033);
        Cell('first_text_param', 'da_first_text_param', 1030, 1033);
        Cell('first_assign_text', 'da_first_assign_text', 1030, 1033);
        Cell('first_rec_setrange_v', 'da_first_rec_setrange_v', 1030, 1033);
        Cell('first_rec_setrange_rowfield', 'da_first_rec_setrange_rowfield', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_first_format', 'Kladde');
        Observer.Expect('da_first_strsubstno', 'Kladde');
        Observer.Expect('da_first_text_param', 'Kladde');
        Observer.Expect('da_first_assign_text', 'Kladde');
        Observer.Expect('da_first_rec_setrange_v', 'Kladde # Valgfelt: Kladde');
        Observer.Expect('da_first_rec_setrange_rowfield', 'Kladde # Valgfelt: Kladde');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_FirstMember_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('first_format', 'en_first_format', 1033, 1030);
        Cell('first_strsubstno', 'en_first_strsubstno', 1033, 1030);
        Cell('first_text_param', 'en_first_text_param', 1033, 1030);
        Cell('first_assign_text', 'en_first_assign_text', 1033, 1030);
        Cell('first_rec_setrange_v', 'en_first_rec_setrange_v', 1033, 1030);
        Cell('first_rec_setrange_rowfield', 'en_first_rec_setrange_rowfield', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_first_format', 'Draft Cap');
        Observer.Expect('en_first_strsubstno', 'Draft Cap');
        Observer.Expect('en_first_text_param', 'Draft Cap');
        Observer.Expect('en_first_assign_text', 'Draft Cap');
        Observer.Expect('en_first_rec_setrange_v', 'Draft Cap # Opt: Draft Cap');
        Observer.Expect('en_first_rec_setrange_rowfield', 'Draft Cap # Opt: Draft Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoUnit_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nounit_format', 'da_nounit_format', 1030, 1033);
        Cell('nounit_strsubstno', 'da_nounit_strsubstno', 1030, 1033);
        Cell('nounit_text_param', 'da_nounit_text_param', 1030, 1033);
        Cell('nounit_assign_text', 'da_nounit_assign_text', 1030, 1033);
        Cell('nounit_value_opt_setrange_v', 'da_nounit_value_opt_setrange_v', 1030, 1033);
        Cell('nounit_opt_setrange_rowfield', 'da_nounit_opt_setrange_rowfield', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_nounit_format', 'Two Cap');
        Observer.Expect('da_nounit_strsubstno', 'Two Cap');
        Observer.Expect('da_nounit_text_param', 'Two Cap');
        Observer.Expect('da_nounit_assign_text', 'Two Cap');
        Observer.Expect('da_nounit_value_opt_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_nounit_opt_setrange_rowfield', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoUnit_Danish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nounit_rec_setrange_two', 'da_nounit_rec_setrange_two', 1030, 1033);
        Cell('nounit_rec_field_setrange_v', 'da_nounit_rec_field_setrange_v', 1030, 1033);
        Cell('nounit_rec_setfilter_two', 'da_nounit_rec_setfilter_two', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_nounit_rec_setrange_two', 'Two Cap # NoUnit: Two Cap');
        Observer.Expect('da_nounit_rec_field_setrange_v', 'Two Cap');
        Observer.Expect('da_nounit_rec_setfilter_two', 'Two Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoUnit_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nounit_format', 'en_nounit_format', 1033, 1030);
        Cell('nounit_strsubstno', 'en_nounit_strsubstno', 1033, 1030);
        Cell('nounit_text_param', 'en_nounit_text_param', 1033, 1030);
        Cell('nounit_assign_text', 'en_nounit_assign_text', 1033, 1030);
        Cell('nounit_value_opt_setrange_v', 'en_nounit_value_opt_setrange_v', 1033, 1030);
        Cell('nounit_opt_setrange_rowfield', 'en_nounit_opt_setrange_rowfield', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_nounit_format', 'Two Cap');
        Observer.Expect('en_nounit_strsubstno', 'Two Cap');
        Observer.Expect('en_nounit_text_param', 'Two Cap');
        Observer.Expect('en_nounit_assign_text', 'Two Cap');
        Observer.Expect('en_nounit_value_opt_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_nounit_opt_setrange_rowfield', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoUnit_English_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nounit_rec_setrange_two', 'en_nounit_rec_setrange_two', 1033, 1030);
        Cell('nounit_rec_field_setrange_v', 'en_nounit_rec_field_setrange_v', 1033, 1030);
        Cell('nounit_rec_setfilter_two', 'en_nounit_rec_setfilter_two', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_nounit_rec_setrange_two', 'Two Cap # NoUnit: Two Cap');
        Observer.Expect('en_nounit_rec_field_setrange_v', 'Two Cap');
        Observer.Expect('en_nounit_rec_setfilter_two', 'Two Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoFile_NoTranslationFile_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nofile_format', 'de_nofile_format', 1031, 1033);
        Cell('nofile_strsubstno', 'de_nofile_strsubstno', 1031, 1033);
        Cell('nofile_text_param', 'de_nofile_text_param', 1031, 1033);
        Cell('nofile_assign_text', 'de_nofile_assign_text', 1031, 1033);
        GlobalLanguage(Original);
        Observer.Expect('de_nofile_format', 'Posted Cap');
        Observer.Expect('de_nofile_strsubstno', 'Posted Cap');
        Observer.Expect('de_nofile_text_param', 'Posted Cap');
        Observer.Expect('de_nofile_assign_text', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoFile_NoTranslationFile_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nofile_rec_setrange_v', 'de_nofile_rec_setrange_v', 1031, 1033);
        Cell('nofile_rec_setrange_rowfield', 'de_nofile_rec_setrange_rowfield', 1031, 1033);
        Cell('nofile_rec_setrange_const', 'de_nofile_rec_setrange_const', 1031, 1033);
        Cell('nofile_fr_setrange_int', 'de_nofile_fr_setrange_int', 1031, 1033);
        GlobalLanguage(Original);
        Observer.Expect('de_nofile_rec_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('de_nofile_rec_setrange_rowfield', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('de_nofile_rec_setrange_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('de_nofile_fr_setrange_int', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_NoFile_NoTranslationFile_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('nofile_fr_setrange_v', 'de_nofile_fr_setrange_v', 1031, 1033);
        Cell('nofile_testfield_frvalue', 'de_nofile_testfield_frvalue', 1031, 1033);
        Cell('nofile_rec_fielderror', 'de_nofile_rec_fielderror', 1031, 1033);
        Cell('nofile_taken1030_format', 'de_nofile_taken1030_format', 1031, 1033);
        GlobalLanguage(Original);
        Observer.Expect('de_nofile_fr_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('de_nofile_testfield_frvalue|text', '''Opt'' muss in ''TC Row Cap'' gleich ''Posted Cap'' sein: ''TC Key Cap=0''. Der aktuelle Wert ist ''Draft Cap''.');
        Observer.Expect('de_nofile_testfield_frvalue|code', 'TestField');
        Observer.Expect('de_nofile_rec_fielderror|text', '''Opt'' darf in ''TC Row Cap'' nicht ''Posted Cap'' sein: ''TC Key Cap=''0''''');
        Observer.Expect('de_nofile_rec_fielderror|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('de_nofile_taken1030_format', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_Formatted_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('unused_none', 'da_unused_none', 1030, 1033);
        Cell('unused_second', 'da_unused_second', 1030, 1033);
        Cell('used_second', 'da_used_second', 1030, 1033);
        Cell('missing_placeholder', 'da_missing_placeholder', 1030, 1033);
        Cell('fmt_len5', 'da_fmt_len5', 1030, 1033);
        Cell('fmt_len20', 'da_fmt_len20', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_unused_none', 'abc');
        Observer.Expect('da_unused_second', 'x');
        Observer.Expect('da_used_second', 'Bogført');
        Observer.Expect('da_missing_placeholder', '%2');
        Observer.Expect('da_fmt_len5', 'Bogfø');
        Observer.Expect('da_fmt_len20', 'Bogført             ');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_Formatted_Danish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fmt_lenm5', 'da_fmt_lenm5', 1030, 1033);
        Cell('fmt_lenm20', 'da_fmt_lenm20', 1030, 1033);
        Cell('fmt_v_len5', 'da_fmt_v_len5', 1030, 1033);
        Cell('fmt_v_len20', 'da_fmt_v_len20', 1030, 1033);
        Cell('fmt_v_lenm5', 'da_fmt_v_lenm5', 1030, 1033);
        Cell('fmt_v_lenm20', 'da_fmt_v_lenm20', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fmt_lenm5', 'Bogfø');
        Observer.Expect('da_fmt_lenm20', 'Bogført');
        Observer.Expect('da_fmt_v_len5', 'Bogfø');
        Observer.Expect('da_fmt_v_len20', 'Bogført             ');
        Observer.Expect('da_fmt_v_lenm5', 'Bogfø');
        Observer.Expect('da_fmt_v_lenm20', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_Formatted_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('unused_none', 'en_unused_none', 1033, 1030);
        Cell('unused_second', 'en_unused_second', 1033, 1030);
        Cell('used_second', 'en_used_second', 1033, 1030);
        Cell('missing_placeholder', 'en_missing_placeholder', 1033, 1030);
        Cell('fmt_len5', 'en_fmt_len5', 1033, 1030);
        Cell('fmt_len20', 'en_fmt_len20', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_unused_none', 'abc');
        Observer.Expect('en_unused_second', 'x');
        Observer.Expect('en_used_second', 'Posted Cap');
        Observer.Expect('en_missing_placeholder', '%2');
        Observer.Expect('en_fmt_len5', 'Poste');
        Observer.Expect('en_fmt_len20', 'Posted Cap          ');
        Observer.Verify();
    end;

    [Test]
    procedure OptionValue_Formatted_English_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fmt_lenm5', 'en_fmt_lenm5', 1033, 1030);
        Cell('fmt_lenm20', 'en_fmt_lenm20', 1033, 1030);
        Cell('fmt_v_len5', 'en_fmt_v_len5', 1033, 1030);
        Cell('fmt_v_len20', 'en_fmt_v_len20', 1033, 1030);
        Cell('fmt_v_lenm5', 'en_fmt_v_lenm5', 1033, 1030);
        Cell('fmt_v_lenm20', 'en_fmt_v_lenm20', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fmt_lenm5', 'Poste');
        Observer.Expect('en_fmt_lenm20', 'Posted Cap');
        Observer.Expect('en_fmt_v_len5', 'Poste');
        Observer.Expect('en_fmt_v_len20', 'Posted Cap          ');
        Observer.Expect('en_fmt_v_lenm5', 'Poste');
        Observer.Expect('en_fmt_v_lenm20', 'Posted Cap');
        Observer.Verify();
    end;

    local procedure Cell(Name: Text; ObservedName: Text; Lang: Integer; Other: Integer)
    var
        R: Text;
    begin
        GlobalLanguage(Lang);
        if Run(Name, Lang, Other, R) then
            Observer.Observe(ObservedName, R)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure Run(Name: Text; Lang: Integer; Other: Integer; var R: Text)
    var
        Row: Record "LT DK Row";
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        V: Variant;
        T: Text;
        T30: Text[30];
        T3: Text[3];
        C: Code[20];
    begin
        Row.Init();
        Row.Opt := Row.Opt::Posted;
        RR.GetTable(Row);
        FR := RR.Field(3);
        V := FR.Value;
        Row.Reset();
        case Name of
            'assign_text':
                begin
                    T := FR.Value;
                    R := T;
                end;
            'assign_code':
                begin
                    C := FR.Value;
                    R := C;
                end;
            'assign_text30':
                begin
                    T30 := FR.Value;
                    R := T30;
                end;
            'assign_text3':
                begin
                    T3 := FR.Value;
                    R := T3;
                end;
            'code_param':
                begin
                    R := TakeCode(FR.Value);
                end;
            'text30_param':
                begin
                    R := TakeText30(FR.Value);
                end;
            'text3_param':
                begin
                    R := TakeText3(FR.Value);
                end;
            'textfield_assign_frvalue':
                begin
                    Row.MLField := FR.Value;
                    R := Row.MLField;
                end;
            'textfield_assign_v':
                begin
                    Row.MLField := V;
                    R := Row.MLField;
                end;
            'rec_validate_text_frvalue':
                begin
                    Row.Validate(MLField, FR.Value);
                    R := Row.MLField;
                end;
            'rec_validate_text_v':
                begin
                    Row.Validate(MLField, V);
                    R := Row.MLField;
                end;
            'fr_validate_text_frvalue':
                begin
                    FR2 := RR.Field(4);
                    FR2.Validate(FR.Value);
                    R := Format(FR2.Value);
                end;
            'fr_validate_text_v':
                begin
                    FR2 := RR.Field(4);
                    FR2.Validate(V);
                    R := Format(FR2.Value);
                end;
            'exit_frvalue':
                begin
                    R := ExitValue(FR);
                end;
            'fr_testfield_v':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    FR.TestField(V);
                    R := 'passed';
                end;
            'testfield_frvalue':
                begin
                    Row.Opt := Row.Opt::Draft;
                    Row.TestField(Opt, FR.Value);
                    R := 'passed';
                end;
            'testfield_frvalue_equal':
                begin
                    Row.Opt := Row.Opt::Posted;
                    Row.TestField(Opt, FR.Value);
                    R := 'passed';
                end;
            'fr_fielderror':
                begin
                    FR.FieldError();
                    R := 'passed';
                end;
            'rec_fielderror':
                begin
                    Row.Opt := Row.Opt::Posted;
                    Row.FieldError(Opt);
                    R := 'passed';
                end;
            'fr_fielderror_text':
                begin
                    FR.FieldError('is bad');
                    R := 'passed';
                end;
            'rec_fielderror_text':
                begin
                    Row.Opt := Row.Opt::Posted;
                    Row.FieldError(Opt, 'is bad');
                    R := 'passed';
                end;
            'fr_fielderror_v':
                begin
                    FR.FieldError(V);
                    R := 'passed';
                end;
            'rec_fielderror_v':
                begin
                    Row.FieldError(Opt, V);
                    R := 'passed';
                end;
            'first_format':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    V := FR.Value;
                    R := Format(V);
                end;
            'first_strsubstno':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    R := StrSubstNo('%1', FR.Value);
                end;
            'first_text_param':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    R := TakeText(FR.Value);
                end;
            'first_assign_text':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    T := FR.Value;
                    R := T;
                end;
            'first_rec_setrange_v':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    V := FR.Value;
                    Row.SetRange(Opt, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'first_rec_setrange_rowfield':
                begin
                    Row.Opt := Row.Opt::Draft;
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    Row.SetRange(Opt, Row.Opt);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'nounit_format':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    R := Format(V);
                end;
            'nounit_strsubstno':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    R := StrSubstNo('%1', FR.Value);
                end;
            'nounit_text_param':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    R := TakeText(FR.Value);
                end;
            'nounit_assign_text':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    T := FR.Value;
                    R := T;
                end;
            'nounit_value_opt_setrange_v':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    Row.SetRange(Opt, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'nounit_opt_setrange_rowfield':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    Row.SetRange(Opt, Row.Opt);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'nounit_rec_setrange_two':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    Row.SetRange(NoUnit, Row.NoUnit::Two);
                    R := Row.GetFilter(NoUnit) + ' # ' + Row.GetFilters();
                end;
            'nounit_rec_field_setrange_v':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    Row.SetRange(NoUnit, V);
                    R := Row.GetFilter(NoUnit);
                end;
            'nounit_rec_setfilter_two':
                begin
                    Row.NoUnit := Row.NoUnit::Two;
                    RR.GetTable(Row);
                    FR := RR.Field(8);
                    V := FR.Value;
                    Row.SetFilter(NoUnit, '%1', Row.NoUnit::Two);
                    R := Row.GetFilter(NoUnit);
                end;
            'nofile_format':
                begin
                    R := Format(V);
                end;
            'nofile_strsubstno':
                begin
                    R := StrSubstNo('%1', FR.Value);
                end;
            'nofile_text_param':
                begin
                    R := TakeText(FR.Value);
                end;
            'nofile_assign_text':
                begin
                    T := FR.Value;
                    R := T;
                end;
            'nofile_rec_setrange_v':
                begin
                    Row.SetRange(Opt, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'nofile_rec_setrange_rowfield':
                begin
                    Row.SetRange(Opt, Row.Opt);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'nofile_rec_setrange_const':
                begin
                    Row.SetRange(Opt, Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'nofile_fr_setrange_int':
                begin
                    FR.SetRange(1);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'nofile_fr_setrange_v':
                begin
                    FR.SetRange(V);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'nofile_testfield_frvalue':
                begin
                    Row.Opt := Row.Opt::Draft;
                    Row.TestField(Opt, FR.Value);
                    R := 'passed';
                end;
            'nofile_rec_fielderror':
                begin
                    Row.Opt := Row.Opt::Posted;
                    Row.FieldError(Opt);
                    R := 'passed';
                end;
            'nofile_taken1030_format':
                begin
                    GlobalLanguage(1030);
                    V := FR.Value;
                    GlobalLanguage(1031);
                    R := Format(V);
                end;
            'unused_none':
                begin
                    R := StrSubstNo('abc', FR.Value);
                end;
            'unused_second':
                begin
                    R := StrSubstNo('%1', 'x', FR.Value);
                end;
            'used_second':
                begin
                    R := StrSubstNo('%2', 'x', FR.Value);
                end;
            'missing_placeholder':
                begin
                    R := StrSubstNo('%2', FR.Value);
                end;
            'fmt_len5':
                begin
                    R := Format(FR.Value, 5);
                end;
            'fmt_len20':
                begin
                    R := Format(FR.Value, 20);
                end;
            'fmt_lenm5':
                begin
                    R := Format(FR.Value, -5);
                end;
            'fmt_lenm20':
                begin
                    R := Format(FR.Value, -20);
                end;
            'fmt_v_len5':
                begin
                    R := Format(V, 5);
                end;
            'fmt_v_len20':
                begin
                    R := Format(V, 20);
                end;
            'fmt_v_lenm5':
                begin
                    R := Format(V, -5);
                end;
            'fmt_v_lenm20':
                begin
                    R := Format(V, -20);
                end;
        end;
    end;

    local procedure TakeText(T: Text): Text
    begin
        exit(T);
    end;

    local procedure TakeText30(T: Text[30]): Text
    begin
        exit(T);
    end;

    local procedure TakeText3(T: Text[3]): Text
    begin
        exit(T);
    end;

    local procedure TakeCode(C: Code[20]): Text
    begin
        exit(C);
    end;

    local procedure ExitValue(FR: FieldRef): Text
    begin
        exit(FR.Value);
    end;
}
