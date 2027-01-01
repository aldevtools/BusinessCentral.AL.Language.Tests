// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own objects 82860-82864 (LT DK ...), Translations/AL Language Coverage Tests.da-DK.xlf
// Probe: from al-runner issues 10063 to 10068 (outside reporter, measured on BC 28.4 with a da-DK translation file). Each test reads the same cells under
//   GlobalLanguage 1030 (Danish, translated) and 1033 (English, source texts); the language is restored at the end of the test:
//   - captions: FieldCaption, TableCaption, RecordRef.Caption and FieldRef.Caption of a field without a Caption property (the translation file has a unit
//     for it), with a Caption, an Option field and an Enum field;
//   - Option field: Format(field), Format(FieldRef.Value), Format(Variant := FieldRef.Value), Format(Variant := field) in formats 0, 1, 2 and 9, and
//     FieldRef.OptionCaption;
//   - Labels with MaxLength: a translation longer than MaxLength (by 3 and by 1), exactly MaxLength, shorter, and an untranslated label;
//   - CaptionML fields (no Caption) in an app that ships a da-DK file without a unit for them: CaptionML with ENU and DAN, with ENU only, with DEU only;
//   - Enum field: FieldRef.OptionCaption, GetEnumValueCaption(n) and GetEnumValueCaptionFromOrdinalValue(n) with n in and out of range;
//   - Evaluate into an Option field with the source caption, the member name, the translated caption, an ordinal, another case and a Danish caption of
//     another member: result and the field's ordinal.
// Facts: see the Expect lines. Measured on BC 27.5, 28.5 and 29.0 (standalone app, same results on all three). The da-DK file has no unit for the CaptionML fields.
// BC versions: 27+ (tested by the corpus CI matrix)

enum 82860 "LT DK Kind"
{
    Extensible = true;

    value(0; Low) { Caption = 'Low Cap'; }
    value(1; High) { Caption = 'High Cap'; }
}

table 82861 "LT DK Row"
{
    Caption = 'TC Row Cap';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { Caption = 'TC Key Cap'; }
        field(2; NoCap; Code[10]) { }
        field(3; Opt; Option)
        {
            OptionMembers = Draft,Posted;
            OptionCaption = 'Draft Cap,Posted Cap';
        }
        field(4; MLField; Text[20]) { CaptionML = ENU = 'ML Field', DAN = 'ML Felt'; }
        field(5; MLEnuOnly; Text[20]) { CaptionML = ENU = 'ML Enu Only'; }
        field(6; MLDeuOnly; Text[20]) { CaptionML = DEU = 'ML Nur Deutsch'; }
        field(7; St; Enum "LT DK Kind") { }
        field(8; NoUnit; Option)
        {
            OptionMembers = One,Two;
            OptionCaption = 'One Cap,Two Cap';
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 82862 "LT DK Labels"
{
    var
        CutLbl: Label 'Abc', MaxLength = 3;
        CutByOneLbl: Label 'Ov', MaxLength = 6;
        ExactLbl: Label 'Ed', MaxLength = 6;
        ShortLbl: Label 'Short', MaxLength = 10;
        PlainLbl: Label 'No unit here', MaxLength = 20;

    procedure Cut(): Text
    begin
        exit(CutLbl);
    end;

    procedure CutByOne(): Text
    begin
        exit(CutByOneLbl);
    end;

    procedure Exact(): Text
    begin
        exit(ExactLbl);
    end;

    procedure ShortText(): Text
    begin
        exit(ShortLbl);
    end;

    procedure Plain(): Text
    begin
        exit(PlainLbl);
    end;
}

codeunit 82863 "LT DK Helper"
{
    [TryFunction]
    procedure TryValueCaptionByIndex(var FR: FieldRef; Index: Integer; var Result: Text)
    begin
        Result := FR.GetEnumValueCaption(Index);
    end;

    [TryFunction]
    procedure TryValueCaptionByOrdinal(var FR: FieldRef; Ordinal: Integer; var Result: Text)
    begin
        Result := FR.GetEnumValueCaptionFromOrdinalValue(Ordinal);
    end;
}

codeunit 82864 "LT DK Tests"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT DK Helper";

    local procedure Prefix(Language: Integer): Text
    begin
        exit('l' + Format(Language) + '_');
    end;

    [Test]
    procedure FieldCaptions()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DK Row";
        RR: RecordRef;
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
        P: Text;
    begin
        Original := GlobalLanguage();
        Lang.Add(1030);
        Lang.Add(1033);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            P := Prefix(Language);
            RR.Open(Database::"LT DK Row");
            Observer.Observe(P + 'table_rec', Row.TableCaption());
            Observer.Observe(P + 'table_rr', RR.Caption());
            Observer.Observe(P + 'k_rec', Row.FieldCaption(K));
            Observer.Observe(P + 'nocap_rec', Row.FieldCaption(NoCap));
            Observer.Observe(P + 'opt_rec', Row.FieldCaption(Opt));
            Observer.Observe(P + 'st_rec', Row.FieldCaption(St));
            Observer.Observe(P + 'k_rr', RR.Field(1).Caption());
            Observer.Observe(P + 'nocap_rr', RR.Field(2).Caption());
            Observer.Observe(P + 'opt_rr', RR.Field(3).Caption());
            Observer.Observe(P + 'st_rr', RR.Field(7).Caption());
            Observer.Observe(P + 'nocap_name', RR.Field(2).Name());
            RR.Close();
        end;
        GlobalLanguage(Original);
        Observer.Expect('l1030_table_rec', 'TC Række');
        Observer.Expect('l1030_table_rr', 'TC Række');
        Observer.Expect('l1030_k_rec', 'Nøgle');
        Observer.Expect('l1030_nocap_rec', 'UdenTekst');
        Observer.Expect('l1030_opt_rec', 'Valgfelt');
        Observer.Expect('l1030_st_rec', 'Opregning');
        Observer.Expect('l1030_k_rr', 'Nøgle');
        Observer.Expect('l1030_nocap_rr', 'UdenTekst');
        Observer.Expect('l1030_opt_rr', 'Valgfelt');
        Observer.Expect('l1030_st_rr', 'Opregning');
        Observer.Expect('l1030_nocap_name', 'NoCap');
        Observer.Expect('l1033_table_rec', 'TC Row Cap');
        Observer.Expect('l1033_table_rr', 'TC Row Cap');
        Observer.Expect('l1033_k_rec', 'TC Key Cap');
        Observer.Expect('l1033_nocap_rec', 'NoCap');
        Observer.Expect('l1033_opt_rec', 'Opt');
        Observer.Expect('l1033_st_rec', 'St');
        Observer.Expect('l1033_k_rr', 'TC Key Cap');
        Observer.Expect('l1033_nocap_rr', 'NoCap');
        Observer.Expect('l1033_opt_rr', 'Opt');
        Observer.Expect('l1033_st_rr', 'St');
        Observer.Expect('l1033_nocap_name', 'NoCap');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFieldFormats()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DK Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
        P: Text;
    begin
        Original := GlobalLanguage();
        Lang.Add(1030);
        Lang.Add(1033);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            P := Prefix(Language);
            Row.Init();
            Row.Opt := Row.Opt::Posted;
            RR.GetTable(Row);
            Observer.Observe(P + 'field', Format(Row.Opt));
            Observer.Observe(P + 'field_f1', Format(Row.Opt, 0, 1));
            Observer.Observe(P + 'field_f2', Format(Row.Opt, 0, 2));
            Observer.Observe(P + 'field_f9', Format(Row.Opt, 0, 9));
            Observer.Observe(P + 'fieldref', Format(RR.Field(3).Value));
            Observer.Observe(P + 'fieldref_f1', Format(RR.Field(3).Value, 0, 1));
            Observer.Observe(P + 'fieldref_f2', Format(RR.Field(3).Value, 0, 2));
            Observer.Observe(P + 'fieldref_f9', Format(RR.Field(3).Value, 0, 9));
            V := RR.Field(3).Value;
            Observer.Observe(P + 'variant_of_fieldref', Format(V));
            Observer.Observe(P + 'variant_of_fieldref_f2', Format(V, 0, 2));
            Observer.Observe(P + 'variant_of_fieldref_f9', Format(V, 0, 9));
            Observer.Observe(P + 'variant_of_fieldref_flags', Format(V.IsOption, 0, 2) + '|' + Format(V.IsInteger, 0, 2));
            V := Row.Opt;
            Observer.Observe(P + 'variant_of_field', Format(V));
            Observer.Observe(P + 'variant_of_field_f2', Format(V, 0, 2));
            Observer.Observe(P + 'variant_of_field_f9', Format(V, 0, 9));
            Observer.Observe(P + 'optioncaption', RR.Field(3).OptionCaption());
            Observer.Observe(P + 'optionmembers', RR.Field(3).OptionMembers());
        end;
        GlobalLanguage(Original);
        Observer.Expect('l1030_field', 'Bogført');
        Observer.Expect('l1030_field_f1', 'Bogført');
        Observer.Expect('l1030_field_f2', '1');
        Observer.Expect('l1030_field_f9', '1');
        Observer.Expect('l1030_fieldref', 'Bogført');
        Observer.Expect('l1030_fieldref_f1', 'Bogført');
        Observer.Expect('l1030_fieldref_f2', '1');
        Observer.Expect('l1030_fieldref_f9', '1');
        Observer.Expect('l1030_variant_of_fieldref', 'Bogført');
        Observer.Expect('l1030_variant_of_fieldref_f2', '1');
        Observer.Expect('l1030_variant_of_fieldref_f9', '1');
        Observer.Expect('l1030_variant_of_fieldref_flags', '1|0');
        Observer.Expect('l1030_variant_of_field', 'Bogført');
        Observer.Expect('l1030_variant_of_field_f2', '1');
        Observer.Expect('l1030_variant_of_field_f9', '1');
        Observer.Expect('l1030_optioncaption', 'Kladde,Bogført');
        Observer.Expect('l1030_optionmembers', 'Draft,Posted');
        Observer.Expect('l1033_field', 'Posted Cap');
        Observer.Expect('l1033_field_f1', 'Posted Cap');
        Observer.Expect('l1033_field_f2', '1');
        Observer.Expect('l1033_field_f9', '1');
        Observer.Expect('l1033_fieldref', 'Posted Cap');
        Observer.Expect('l1033_fieldref_f1', 'Posted Cap');
        Observer.Expect('l1033_fieldref_f2', '1');
        Observer.Expect('l1033_fieldref_f9', '1');
        Observer.Expect('l1033_variant_of_fieldref', 'Posted Cap');
        Observer.Expect('l1033_variant_of_fieldref_f2', '1');
        Observer.Expect('l1033_variant_of_fieldref_f9', '1');
        Observer.Expect('l1033_variant_of_fieldref_flags', '1|0');
        Observer.Expect('l1033_variant_of_field', 'Posted Cap');
        Observer.Expect('l1033_variant_of_field_f2', '1');
        Observer.Expect('l1033_variant_of_field_f9', '1');
        Observer.Expect('l1033_optioncaption', 'Draft Cap,Posted Cap');
        Observer.Expect('l1033_optionmembers', 'Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure LabelsWithMaxLength()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT DK Labels";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
        P: Text;
    begin
        Original := GlobalLanguage();
        Lang.Add(1030);
        Lang.Add(1033);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            P := Prefix(Language);
            Observer.Observe(P + 'cut_by_three', Labels.Cut() + '|' + Format(StrLen(Labels.Cut())));
            Observer.Observe(P + 'cut_by_one', Labels.CutByOne() + '|' + Format(StrLen(Labels.CutByOne())));
            Observer.Observe(P + 'exact', Labels.Exact() + '|' + Format(StrLen(Labels.Exact())));
            Observer.Observe(P + 'short', Labels.ShortText() + '|' + Format(StrLen(Labels.ShortText())));
            Observer.Observe(P + 'untranslated', Labels.Plain() + '|' + Format(StrLen(Labels.Plain())));
        end;
        GlobalLanguage(Original);
        Observer.Expect('l1030_cut_by_three', 'Abc|3');
        Observer.Expect('l1030_cut_by_one', 'Mnopqr|6');
        Observer.Expect('l1030_exact', 'Stuvwx|6');
        Observer.Expect('l1030_short', 'Kort|4');
        Observer.Expect('l1030_untranslated', 'No unit here|12');
        Observer.Expect('l1033_cut_by_three', 'Abc|3');
        Observer.Expect('l1033_cut_by_one', 'Ov|2');
        Observer.Expect('l1033_exact', 'Ed|2');
        Observer.Expect('l1033_short', 'Short|5');
        Observer.Expect('l1033_untranslated', 'No unit here|12');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionMLBesideTranslationFile()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DK Row";
        RR: RecordRef;
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
        P: Text;
    begin
        Original := GlobalLanguage();
        Lang.Add(1030);
        Lang.Add(1033);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            P := Prefix(Language);
            RR.Open(Database::"LT DK Row");
            Observer.Observe(P + 'both_rec', Row.FieldCaption(MLField));
            Observer.Observe(P + 'both_rr', RR.Field(4).Caption());
            Observer.Observe(P + 'enu_only_rec', Row.FieldCaption(MLEnuOnly));
            Observer.Observe(P + 'enu_only_rr', RR.Field(5).Caption());
            Observer.Observe(P + 'deu_only_rec', Row.FieldCaption(MLDeuOnly));
            Observer.Observe(P + 'deu_only_rr', RR.Field(6).Caption());
            RR.Close();
        end;
        GlobalLanguage(Original);
        Observer.Expect('l1030_both_rec', 'ML Felt');
        Observer.Expect('l1030_both_rr', 'ML Felt');
        Observer.Expect('l1030_enu_only_rec', 'ML Enu Only');
        Observer.Expect('l1030_enu_only_rr', 'ML Enu Only');
        Observer.Expect('l1030_deu_only_rec', 'MLDeuOnly');
        Observer.Expect('l1030_deu_only_rr', 'MLDeuOnly');
        Observer.Expect('l1033_both_rec', 'ML Field');
        Observer.Expect('l1033_both_rr', 'ML Field');
        Observer.Expect('l1033_enu_only_rec', 'ML Enu Only');
        Observer.Expect('l1033_enu_only_rr', 'ML Enu Only');
        Observer.Expect('l1033_deu_only_rec', 'MLDeuOnly');
        Observer.Expect('l1033_deu_only_rr', 'MLDeuOnly');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFieldCaptions()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DK Row";
        RR: RecordRef;
        FR: FieldRef;
        K: Enum "LT DK Kind";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
        P: Text;
        Result: Text;
    begin
        Original := GlobalLanguage();
        Lang.Add(1030);
        Lang.Add(1033);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            P := Prefix(Language);
            RR.Open(Database::"LT DK Row");
            FR := RR.Field(7);
            K := K::High;
            Observer.Observe(P + 'format_enum', Format(K));
            Observer.Observe(P + 'optioncaption', FR.OptionCaption());
            Observer.Observe(P + 'by_index_2', FR.GetEnumValueCaption(2));
            Observer.Observe(P + 'by_index_1', FR.GetEnumValueCaption(1));
            Observer.Observe(P + 'by_ordinal_1', FR.GetEnumValueCaptionFromOrdinalValue(1));
            Observer.Observe(P + 'by_ordinal_0', FR.GetEnumValueCaptionFromOrdinalValue(0));
            if Helper.TryValueCaptionByIndex(FR, 3, Result) then
                Observer.Observe(P + 'by_index_3', 'ok|' + Result)
            else
                Observer.ObserveError(P + 'by_index_3');
            if Helper.TryValueCaptionByOrdinal(FR, 5, Result) then
                Observer.Observe(P + 'by_ordinal_5', 'ok|' + Result)
            else
                Observer.ObserveError(P + 'by_ordinal_5');
            RR.Close();
        end;
        GlobalLanguage(Original);
        Observer.Expect('l1030_format_enum', 'Høj');
        Observer.Expect('l1030_optioncaption', 'Lav,Høj');
        Observer.Expect('l1030_by_index_2', 'Høj');
        Observer.Expect('l1030_by_index_1', 'Lav');
        Observer.Expect('l1030_by_ordinal_1', 'Høj');
        Observer.Expect('l1030_by_ordinal_0', 'Lav');
        Observer.Expect('l1030_by_index_3', 'ok|');
        Observer.Expect('l1030_by_ordinal_5', 'ok|5');
        Observer.Expect('l1033_format_enum', 'High Cap');
        Observer.Expect('l1033_optioncaption', 'Low Cap,High Cap');
        Observer.Expect('l1033_by_index_2', 'High Cap');
        Observer.Expect('l1033_by_index_1', 'Low Cap');
        Observer.Expect('l1033_by_ordinal_1', 'High Cap');
        Observer.Expect('l1033_by_ordinal_0', 'Low Cap');
        Observer.Expect('l1033_by_index_3', 'ok|');
        Observer.Expect('l1033_by_ordinal_5', 'ok|5');
        Observer.Verify();
    end;

    local procedure EvaluateOption(var Observer: Codeunit "Probe Observer"; Name: Text; Text: Text)
    var
        Row: Record "LT DK Row";
        Ok: Boolean;
    begin
        Row.Opt := Row.Opt::Draft;
        Ok := Evaluate(Row.Opt, Text);
        Observer.Observe(Name, Format(Ok, 0, 2) + '|' + Format(Row.Opt, 0, 2));
    end;

    [Test]
    procedure EvaluateIntoOption()
    var
        Observer: Codeunit "Probe Observer";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
        P: Text;
    begin
        Original := GlobalLanguage();
        Lang.Add(1030);
        Lang.Add(1033);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            P := Prefix(Language);
            EvaluateOption(Observer, P + 'source_caption', 'Posted Cap');
            EvaluateOption(Observer, P + 'member_name', 'Posted');
            EvaluateOption(Observer, P + 'translated_caption', 'Bogført');
            EvaluateOption(Observer, P + 'ordinal', '1');
            EvaluateOption(Observer, P + 'lowercase_name', 'posted');
            EvaluateOption(Observer, P + 'lowercase_translated', 'bogført');
            EvaluateOption(Observer, P + 'translated_first', 'Kladde');
            EvaluateOption(Observer, P + 'source_caption_first', 'Draft Cap');
        end;
        GlobalLanguage(Original);
        Observer.Expect('l1030_source_caption', '0|0');
        Observer.Expect('l1030_member_name', '1|1');
        Observer.Expect('l1030_translated_caption', '1|1');
        Observer.Expect('l1030_ordinal', '1|1');
        Observer.Expect('l1030_lowercase_name', '1|1');
        Observer.Expect('l1030_lowercase_translated', '1|1');
        Observer.Expect('l1030_translated_first', '1|0');
        Observer.Expect('l1030_source_caption_first', '0|0');
        Observer.Expect('l1033_source_caption', '1|1');
        Observer.Expect('l1033_member_name', '1|1');
        Observer.Expect('l1033_translated_caption', '0|0');
        Observer.Expect('l1033_ordinal', '1|1');
        Observer.Expect('l1033_lowercase_name', '1|1');
        Observer.Expect('l1033_lowercase_translated', '0|0');
        Observer.Expect('l1033_translated_first', '0|0');
        Observer.Expect('l1033_source_caption_first', '1|0');
        Observer.Verify();
    end;
}
