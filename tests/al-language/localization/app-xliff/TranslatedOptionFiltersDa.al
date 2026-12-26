// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT DK Row (82861) of TranslatedCaptionsDa.al, Translations/AL Language Coverage Tests.da-DK.xlf
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5; CI also measured 27.5 and 29.0, same results.
// Facts: GetFilter and GetFilters on an Option field show the captions of the language that is current when they are called,
//   however the filter was set (constant, integer, field value, FieldRef.Value, Variant, string) and on Record or FieldRef. A
//   string filter takes member names and the captions of the current language. A filter on a Code or Text field keeps the text
//   the value had when the filter was set (language switch: TranslatedOptionSwitchDa.al).
// BC versions: 27+

codeunit 78950 "LT DK Value Filters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure OptionFilter_GetFilter_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setrange_const', 'da_rec_setrange_const', 1030, 1033);
        Cell('rec_setrange_int', 'da_rec_setrange_int', 1030, 1033);
        Cell('rec_setrange_rowfield', 'da_rec_setrange_rowfield', 1030, 1033);
        Cell('rec_setrange_v', 'da_rec_setrange_v', 1030, 1033);
        Cell('rec_setrange_frvalue', 'da_rec_setrange_frvalue', 1030, 1033);
        Cell('rec_setfilter_const', 'da_rec_setfilter_const', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_rec_setrange_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setrange_int', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setrange_rowfield', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setrange_frvalue', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setfilter_const', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setfilter_int', 'da_rec_setfilter_int', 1030, 1033);
        Cell('rec_setfilter_v', 'da_rec_setfilter_v', 1030, 1033);
        Cell('rec_setfilter_str_name', 'da_rec_setfilter_str_name', 1030, 1033);
        Cell('rec_setfilter_str_cap', 'da_rec_setfilter_str_cap', 1030, 1033);
        Cell('rec_setfilter_str_da', 'da_rec_setfilter_str_da', 1030, 1033);
        Cell('rec_setfilter_str_ord', 'da_rec_setfilter_str_ord', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_rec_setfilter_int', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setfilter_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setfilter_str_name', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setfilter_str_cap|text', 'Filteret "Posted Cap" er ikke gyldigt for feltet Valgfelt i tabellen TC Række. ''Posted Cap'' er ikke en indstilling. De tilgængelige indstillinger er: Kladde,Bogført');
        Observer.Expect('da_rec_setfilter_str_cap|code', 'Filter:CSide');
        Observer.Expect('da_rec_setfilter_str_da', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setfilter_str_ord', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setfilter_ne_const', 'da_rec_setfilter_ne_const', 1030, 1033);
        Cell('rec_setfilter_or_const', 'da_rec_setfilter_or_const', 1030, 1033);
        Cell('rec_setfilter_or_v_const', 'da_rec_setfilter_or_v_const', 1030, 1033);
        Cell('rec_setrange_pair_const', 'da_rec_setrange_pair_const', 1030, 1033);
        Cell('rec_setrange_pair_v', 'da_rec_setrange_pair_v', 1030, 1033);
        Cell('rec_setfilter_range_const', 'da_rec_setfilter_range_const', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_rec_setfilter_ne_const', '<>Bogført # Valgfelt: <>Bogført');
        Observer.Expect('da_rec_setfilter_or_const', 'Kladde|Bogført # Valgfelt: Kladde|Bogført');
        Observer.Expect('da_rec_setfilter_or_v_const', 'Kladde|Bogført # Valgfelt: Kladde|Bogført');
        Observer.Expect('da_rec_setrange_pair_const', 'Kladde..Bogført # Valgfelt: Kladde..Bogført');
        Observer.Expect('da_rec_setrange_pair_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_rec_setfilter_range_const', 'Kladde..Bogført # Valgfelt: Kladde..Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_4()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setfilter_range_v', 'da_rec_setfilter_range_v', 1030, 1033);
        Cell('fr_setrange_const', 'da_fr_setrange_const', 1030, 1033);
        Cell('fr_setrange_int', 'da_fr_setrange_int', 1030, 1033);
        Cell('fr_setrange_rowfield', 'da_fr_setrange_rowfield', 1030, 1033);
        Cell('fr_setrange_v', 'da_fr_setrange_v', 1030, 1033);
        Cell('fr_setrange_frvalue', 'da_fr_setrange_frvalue', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_rec_setfilter_range_v', 'Bogført..Bogført # Valgfelt: Bogført..Bogført');
        Observer.Expect('da_fr_setrange_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setrange_int', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setrange_rowfield', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setrange_frvalue', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_5()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_setfilter_const', 'da_fr_setfilter_const', 1030, 1033);
        Cell('fr_setfilter_int', 'da_fr_setfilter_int', 1030, 1033);
        Cell('fr_setfilter_v', 'da_fr_setfilter_v', 1030, 1033);
        Cell('fr_setfilter_str_name', 'da_fr_setfilter_str_name', 1030, 1033);
        Cell('fr_setfilter_str_da', 'da_fr_setfilter_str_da', 1030, 1033);
        Cell('fr_setrange_pair_const', 'da_fr_setrange_pair_const', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_setfilter_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setfilter_int', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setfilter_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setfilter_str_name', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setfilter_str_da', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setrange_pair_const', 'Kladde..Bogført # Valgfelt: Kladde..Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_6()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_setrange_pair_v', 'da_fr_setrange_pair_v', 1030, 1033);
        Cell('fr_setfilter_range_const', 'da_fr_setfilter_range_const', 1030, 1033);
        Cell('fr_setfilter_range_v', 'da_fr_setfilter_range_v', 1030, 1033);
        Cell('cross_recconst_frread', 'da_cross_recconst_frread', 1030, 1033);
        Cell('cross_recv_frread', 'da_cross_recv_frread', 1030, 1033);
        Cell('cross_frconst_recread', 'da_cross_frconst_recread', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_fr_setrange_pair_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_fr_setfilter_range_const', 'Kladde..Bogført # Valgfelt: Kladde..Bogført');
        Observer.Expect('da_fr_setfilter_range_v', 'Bogført..Bogført # Valgfelt: Bogført..Bogført');
        Observer.Expect('da_cross_recconst_frread', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_cross_recv_frread', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_cross_frconst_recread', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_7()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('cross_frv_recread', 'da_cross_frv_recread', 1030, 1033);
        Cell('code_setrange_v', 'da_code_setrange_v', 1030, 1033);
        Cell('text_setrange_v', 'da_text_setrange_v', 1030, 1033);
        Cell('text_setfilter_v', 'da_text_setfilter_v', 1030, 1033);
        Cell('text_setrange_frvalue', 'da_text_setrange_frvalue', 1030, 1033);
        Cell('text_fr_setrange_v', 'da_text_fr_setrange_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_cross_frv_recread', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_code_setrange_v', 'BOGFØRT');
        Observer.Expect('da_text_setrange_v', 'Bogført # ML Felt: Bogført');
        Observer.Expect('da_text_setfilter_v', 'Bogført');
        Observer.Expect('da_text_setrange_frvalue', 'Bogført');
        Observer.Expect('da_text_fr_setrange_v', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_Danish_8()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('text_fr_setfilter_v', 'da_text_fr_setfilter_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_text_fr_setfilter_v', 'Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setrange_const', 'en_rec_setrange_const', 1033, 1030);
        Cell('rec_setrange_int', 'en_rec_setrange_int', 1033, 1030);
        Cell('rec_setrange_rowfield', 'en_rec_setrange_rowfield', 1033, 1030);
        Cell('rec_setrange_v', 'en_rec_setrange_v', 1033, 1030);
        Cell('rec_setrange_frvalue', 'en_rec_setrange_frvalue', 1033, 1030);
        Cell('rec_setfilter_const', 'en_rec_setfilter_const', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_rec_setrange_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setrange_int', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setrange_rowfield', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setrange_frvalue', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setfilter_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setfilter_int', 'en_rec_setfilter_int', 1033, 1030);
        Cell('rec_setfilter_v', 'en_rec_setfilter_v', 1033, 1030);
        Cell('rec_setfilter_str_name', 'en_rec_setfilter_str_name', 1033, 1030);
        Cell('rec_setfilter_str_cap', 'en_rec_setfilter_str_cap', 1033, 1030);
        Cell('rec_setfilter_str_da', 'en_rec_setfilter_str_da', 1033, 1030);
        Cell('rec_setfilter_str_ord', 'en_rec_setfilter_str_ord', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_rec_setfilter_int', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setfilter_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setfilter_str_name', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setfilter_str_cap', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setfilter_str_da|text', 'The filter "Bogført" is not valid for the Opt field on the TC Row Cap table. ''Bogført'' is not an option. The existing options are: Draft Cap,Posted Cap');
        Observer.Expect('en_rec_setfilter_str_da|code', 'Filter:CSide');
        Observer.Expect('en_rec_setfilter_str_ord', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setfilter_ne_const', 'en_rec_setfilter_ne_const', 1033, 1030);
        Cell('rec_setfilter_or_const', 'en_rec_setfilter_or_const', 1033, 1030);
        Cell('rec_setfilter_or_v_const', 'en_rec_setfilter_or_v_const', 1033, 1030);
        Cell('rec_setrange_pair_const', 'en_rec_setrange_pair_const', 1033, 1030);
        Cell('rec_setrange_pair_v', 'en_rec_setrange_pair_v', 1033, 1030);
        Cell('rec_setfilter_range_const', 'en_rec_setfilter_range_const', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_rec_setfilter_ne_const', '<>Posted Cap # Opt: <>Posted Cap');
        Observer.Expect('en_rec_setfilter_or_const', 'Draft Cap|Posted Cap # Opt: Draft Cap|Posted Cap');
        Observer.Expect('en_rec_setfilter_or_v_const', 'Draft Cap|Posted Cap # Opt: Draft Cap|Posted Cap');
        Observer.Expect('en_rec_setrange_pair_const', 'Draft Cap..Posted Cap # Opt: Draft Cap..Posted Cap');
        Observer.Expect('en_rec_setrange_pair_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_rec_setfilter_range_const', 'Draft Cap..Posted Cap # Opt: Draft Cap..Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_4()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('rec_setfilter_range_v', 'en_rec_setfilter_range_v', 1033, 1030);
        Cell('fr_setrange_const', 'en_fr_setrange_const', 1033, 1030);
        Cell('fr_setrange_int', 'en_fr_setrange_int', 1033, 1030);
        Cell('fr_setrange_rowfield', 'en_fr_setrange_rowfield', 1033, 1030);
        Cell('fr_setrange_v', 'en_fr_setrange_v', 1033, 1030);
        Cell('fr_setrange_frvalue', 'en_fr_setrange_frvalue', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_rec_setfilter_range_v', 'Posted Cap..Posted Cap # Opt: Posted Cap..Posted Cap');
        Observer.Expect('en_fr_setrange_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setrange_int', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setrange_rowfield', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setrange_frvalue', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_5()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_setfilter_const', 'en_fr_setfilter_const', 1033, 1030);
        Cell('fr_setfilter_int', 'en_fr_setfilter_int', 1033, 1030);
        Cell('fr_setfilter_v', 'en_fr_setfilter_v', 1033, 1030);
        Cell('fr_setfilter_str_name', 'en_fr_setfilter_str_name', 1033, 1030);
        Cell('fr_setfilter_str_da', 'en_fr_setfilter_str_da', 1033, 1030);
        Cell('fr_setrange_pair_const', 'en_fr_setrange_pair_const', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_setfilter_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setfilter_int', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setfilter_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setfilter_str_name', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setfilter_str_da|text', 'The filter "Bogført" is not valid for the Opt field on the TC Row Cap table. ''Bogført'' is not an option. The existing options are: Draft Cap,Posted Cap');
        Observer.Expect('en_fr_setfilter_str_da|code', 'Filter:CSide');
        Observer.Expect('en_fr_setrange_pair_const', 'Draft Cap..Posted Cap # Opt: Draft Cap..Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_6()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('fr_setrange_pair_v', 'en_fr_setrange_pair_v', 1033, 1030);
        Cell('fr_setfilter_range_const', 'en_fr_setfilter_range_const', 1033, 1030);
        Cell('fr_setfilter_range_v', 'en_fr_setfilter_range_v', 1033, 1030);
        Cell('cross_recconst_frread', 'en_cross_recconst_frread', 1033, 1030);
        Cell('cross_recv_frread', 'en_cross_recv_frread', 1033, 1030);
        Cell('cross_frconst_recread', 'en_cross_frconst_recread', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_fr_setrange_pair_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_fr_setfilter_range_const', 'Draft Cap..Posted Cap # Opt: Draft Cap..Posted Cap');
        Observer.Expect('en_fr_setfilter_range_v', 'Posted Cap..Posted Cap # Opt: Posted Cap..Posted Cap');
        Observer.Expect('en_cross_recconst_frread', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_cross_recv_frread', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_cross_frconst_recread', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_7()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('cross_frv_recread', 'en_cross_frv_recread', 1033, 1030);
        Cell('code_setrange_v', 'en_code_setrange_v', 1033, 1030);
        Cell('text_setrange_v', 'en_text_setrange_v', 1033, 1030);
        Cell('text_setfilter_v', 'en_text_setfilter_v', 1033, 1030);
        Cell('text_setrange_frvalue', 'en_text_setrange_frvalue', 1033, 1030);
        Cell('text_fr_setrange_v', 'en_text_fr_setrange_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_cross_frv_recread', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_code_setrange_v', 'POSTED CAP');
        Observer.Expect('en_text_setrange_v', 'Posted Cap # ML Field: Posted Cap');
        Observer.Expect('en_text_setfilter_v', 'Posted Cap');
        Observer.Expect('en_text_setrange_frvalue', 'Posted Cap');
        Observer.Expect('en_text_fr_setrange_v', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_GetFilter_English_8()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('text_fr_setfilter_v', 'en_text_fr_setfilter_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_text_fr_setfilter_v', 'Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ReadInOtherLanguage_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_rec_setrange_const', 'da_sw_rec_setrange_const', 1030, 1033);
        Cell('sw_rec_setrange_int', 'da_sw_rec_setrange_int', 1030, 1033);
        Cell('sw_rec_setrange_v', 'da_sw_rec_setrange_v', 1030, 1033);
        Cell('sw_rec_setfilter_const', 'da_sw_rec_setfilter_const', 1030, 1033);
        Cell('sw_rec_setfilter_v', 'da_sw_rec_setfilter_v', 1030, 1033);
        Cell('sw_rec_setfilter_str_name', 'da_sw_rec_setfilter_str_name', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_sw_rec_setrange_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_rec_setrange_int', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_rec_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_rec_setfilter_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_rec_setfilter_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_rec_setfilter_str_name', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ReadInOtherLanguage_Danish_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_rec_setfilter_str_ord', 'da_sw_rec_setfilter_str_ord', 1030, 1033);
        Cell('sw_fr_setrange_const', 'da_sw_fr_setrange_const', 1030, 1033);
        Cell('sw_fr_setrange_v', 'da_sw_fr_setrange_v', 1030, 1033);
        Cell('sw_fr_setfilter_const', 'da_sw_fr_setfilter_const', 1030, 1033);
        Cell('sw_fr_setfilter_v', 'da_sw_fr_setfilter_v', 1030, 1033);
        Cell('takenOther_rec_setrange_v', 'da_takenOther_rec_setrange_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_sw_rec_setfilter_str_ord', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_fr_setrange_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_fr_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_fr_setfilter_const', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_sw_fr_setfilter_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('da_takenOther_rec_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ReadInOtherLanguage_Danish_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('takenOther_fr_setrange_v', 'da_takenOther_fr_setrange_v', 1030, 1033);
        Cell('takenOther_setfilter_text', 'da_takenOther_setfilter_text', 1030, 1033);
        Cell('sw_code_setfilter_v', 'da_sw_code_setfilter_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_takenOther_fr_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('da_takenOther_setfilter_text', 'Bogført');
        Observer.Expect('da_sw_code_setfilter_v', 'BOGFØRT');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ReadInOtherLanguage_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_rec_setrange_const', 'en_sw_rec_setrange_const', 1033, 1030);
        Cell('sw_rec_setrange_int', 'en_sw_rec_setrange_int', 1033, 1030);
        Cell('sw_rec_setrange_v', 'en_sw_rec_setrange_v', 1033, 1030);
        Cell('sw_rec_setfilter_const', 'en_sw_rec_setfilter_const', 1033, 1030);
        Cell('sw_rec_setfilter_v', 'en_sw_rec_setfilter_v', 1033, 1030);
        Cell('sw_rec_setfilter_str_name', 'en_sw_rec_setfilter_str_name', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_sw_rec_setrange_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_rec_setrange_int', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_rec_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_rec_setfilter_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_rec_setfilter_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_rec_setfilter_str_name', 'Bogført # Valgfelt: Bogført');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ReadInOtherLanguage_English_2()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('sw_rec_setfilter_str_ord', 'en_sw_rec_setfilter_str_ord', 1033, 1030);
        Cell('sw_fr_setrange_const', 'en_sw_fr_setrange_const', 1033, 1030);
        Cell('sw_fr_setrange_v', 'en_sw_fr_setrange_v', 1033, 1030);
        Cell('sw_fr_setfilter_const', 'en_sw_fr_setfilter_const', 1033, 1030);
        Cell('sw_fr_setfilter_v', 'en_sw_fr_setfilter_v', 1033, 1030);
        Cell('takenOther_rec_setrange_v', 'en_takenOther_rec_setrange_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_sw_rec_setfilter_str_ord', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_fr_setrange_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_fr_setrange_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_fr_setfilter_const', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_sw_fr_setfilter_v', 'Bogført # Valgfelt: Bogført');
        Observer.Expect('en_takenOther_rec_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ReadInOtherLanguage_English_3()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('takenOther_fr_setrange_v', 'en_takenOther_fr_setrange_v', 1033, 1030);
        Cell('takenOther_setfilter_text', 'en_takenOther_setfilter_text', 1033, 1030);
        Cell('sw_code_setfilter_v', 'en_sw_code_setfilter_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_takenOther_fr_setrange_v', 'Posted Cap # Opt: Posted Cap');
        Observer.Expect('en_takenOther_setfilter_text', 'Posted Cap');
        Observer.Expect('en_sw_code_setfilter_v', 'POSTED CAP');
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
    begin
        Row.Init();
        Row.Opt := Row.Opt::Posted;
        RR.GetTable(Row);
        FR := RR.Field(3);
        V := FR.Value;
        Row.Reset();
        case Name of
            'rec_setrange_const':
                begin
                    Row.SetRange(Opt, Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setrange_int':
                begin
                    Row.SetRange(Opt, 1);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setrange_rowfield':
                begin
                    Row.SetRange(Opt, Row.Opt);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setrange_v':
                begin
                    Row.SetRange(Opt, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setrange_frvalue':
                begin
                    Row.SetRange(Opt, FR.Value);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_const':
                begin
                    Row.SetFilter(Opt, '%1', Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_int':
                begin
                    Row.SetFilter(Opt, '%1', 1);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_v':
                begin
                    Row.SetFilter(Opt, '%1', V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_str_name':
                begin
                    Row.SetFilter(Opt, 'Posted');
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_str_cap':
                begin
                    Row.SetFilter(Opt, 'Posted Cap');
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_str_da':
                begin
                    Row.SetFilter(Opt, 'Bogført');
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_str_ord':
                begin
                    Row.SetFilter(Opt, '1');
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_ne_const':
                begin
                    Row.SetFilter(Opt, '<>%1', Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_or_const':
                begin
                    Row.SetFilter(Opt, '%1|%2', Row.Opt::Draft, Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_or_v_const':
                begin
                    Row.SetFilter(Opt, '%1|%2', Row.Opt::Draft, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setrange_pair_const':
                begin
                    Row.SetRange(Opt, Row.Opt::Draft, Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setrange_pair_v':
                begin
                    Row.SetRange(Opt, V, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_range_const':
                begin
                    Row.SetFilter(Opt, '%1..%2', Row.Opt::Draft, Row.Opt::Posted);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'rec_setfilter_range_v':
                begin
                    Row.SetFilter(Opt, '%1..%2', V, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'fr_setrange_const':
                begin
                    FR.SetRange(Row.Opt::Posted);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setrange_int':
                begin
                    FR.SetRange(1);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setrange_rowfield':
                begin
                    Row.Opt := Row.Opt::Posted;
                    FR.SetRange(Row.Opt);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setrange_v':
                begin
                    FR.SetRange(V);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setrange_frvalue':
                begin
                    FR.SetRange(FR.Value);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_const':
                begin
                    FR.SetFilter('%1', Row.Opt::Posted);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_int':
                begin
                    FR.SetFilter('%1', 1);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_v':
                begin
                    FR.SetFilter('%1', V);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_str_name':
                begin
                    FR.SetFilter('Posted');
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_str_da':
                begin
                    FR.SetFilter('Bogført');
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setrange_pair_const':
                begin
                    FR.SetRange(Row.Opt::Draft, Row.Opt::Posted);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setrange_pair_v':
                begin
                    FR.SetRange(V, V);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_range_const':
                begin
                    FR.SetFilter('%1..%2', Row.Opt::Draft, Row.Opt::Posted);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'fr_setfilter_range_v':
                begin
                    FR.SetFilter('%1..%2', V, V);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'cross_recconst_frread':
                begin
                    Row.SetRange(Opt, Row.Opt::Posted);
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'cross_recv_frread':
                begin
                    Row.SetRange(Opt, V);
                    RR.GetTable(Row);
                    FR := RR.Field(3);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'cross_frconst_recread':
                begin
                    FR.SetRange(1);
                    RR.SetTable(Row);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'cross_frv_recread':
                begin
                    FR.SetRange(V);
                    RR.SetTable(Row);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'code_setrange_v':
                begin
                    Row.SetRange(NoCap, V);
                    R := Row.GetFilter(NoCap);
                end;
            'text_setrange_v':
                begin
                    Row.SetRange(MLField, V);
                    R := Row.GetFilter(MLField) + ' # ' + Row.GetFilters();
                end;
            'text_setfilter_v':
                begin
                    Row.SetFilter(MLField, '%1', V);
                    R := Row.GetFilter(MLField);
                end;
            'text_setrange_frvalue':
                begin
                    Row.SetRange(MLField, FR.Value);
                    R := Row.GetFilter(MLField);
                end;
            'text_fr_setrange_v':
                begin
                    FR2 := RR.Field(4);
                    FR2.SetRange(V);
                    R := FR2.GetFilter();
                end;
            'text_fr_setfilter_v':
                begin
                    FR2 := RR.Field(4);
                    FR2.SetFilter('%1', V);
                    R := FR2.GetFilter();
                end;
            'sw_rec_setrange_const':
                begin
                    Row.SetRange(Opt, Row.Opt::Posted);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_rec_setrange_int':
                begin
                    Row.SetRange(Opt, 1);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_rec_setrange_v':
                begin
                    Row.SetRange(Opt, V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_rec_setfilter_const':
                begin
                    Row.SetFilter(Opt, '%1', Row.Opt::Posted);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_rec_setfilter_v':
                begin
                    Row.SetFilter(Opt, '%1', V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_rec_setfilter_str_name':
                begin
                    Row.SetFilter(Opt, 'Posted');
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_rec_setfilter_str_ord':
                begin
                    Row.SetFilter(Opt, '1');
                    GlobalLanguage(Other);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'sw_fr_setrange_const':
                begin
                    FR.SetRange(Row.Opt::Posted);
                    GlobalLanguage(Other);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'sw_fr_setrange_v':
                begin
                    FR.SetRange(V);
                    GlobalLanguage(Other);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'sw_fr_setfilter_const':
                begin
                    FR.SetFilter('%1', Row.Opt::Posted);
                    GlobalLanguage(Other);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'sw_fr_setfilter_v':
                begin
                    FR.SetFilter('%1', V);
                    GlobalLanguage(Other);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'takenOther_rec_setrange_v':
                begin
                    GlobalLanguage(Other);
                    V := FR.Value;
                    GlobalLanguage(Lang);
                    Row.SetRange(Opt, V);
                    R := Row.GetFilter(Opt) + ' # ' + Row.GetFilters();
                end;
            'takenOther_fr_setrange_v':
                begin
                    GlobalLanguage(Other);
                    V := FR.Value;
                    GlobalLanguage(Lang);
                    FR.SetRange(V);
                    R := FR.GetFilter() + ' # ' + RR.GetFilters();
                end;
            'takenOther_setfilter_text':
                begin
                    GlobalLanguage(Other);
                    V := FR.Value;
                    GlobalLanguage(Lang);
                    Row.SetFilter(MLField, '%1', V);
                    R := Row.GetFilter(MLField);
                end;
            'sw_code_setfilter_v':
                begin
                    Row.SetFilter(NoCap, '%1', V);
                    GlobalLanguage(Other);
                    R := Row.GetFilter(NoCap);
                end;
        end;
    end;
}
