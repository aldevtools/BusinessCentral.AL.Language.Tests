// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-translations-overview
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); the objects 65021 and 65022 of tests/al-language-xapp-xliff-both, which ships a
//   de-DE, a de-AT, an sv-SE, an sv-FI and an en-US file.
// Area: the texts of an app under GlobalLanguage 2077, Swedish (Finland), a language that has no row in the virtual table Windows Language.
//   Every reader takes the sv-FI file, else the sv-SE file, else the en-US file, else the source; a unit with an outdated source or without
//   a translate attribute does not count. Eight mixes of units per reader: Every, FiOnly, SeOnly, UsOnly, FiOld, SeOld, SeNoAttr, NoUnit.
// Related: XliffSiblingCulture.al (1031, 3079 and 2055), XliffLockedLabel.al (Labels, also under 2077).
codeunit 69906 "LT XS Swedish Finland Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SwedishFinland_TableCaption_SvFiText()
    // CLAIM: TableCaption and RecordRef.Caption give the sv-FI text of the table
    var
        Observer: Codeunit "Probe Observer";
        Base: Record "LT XS Both Locale Base";
        Ref: RecordRef;
    begin
        GlobalLanguage(2077);
        Observer.Observe('TableCaption', Base.TableCaption());
        Ref.GetTable(Base);
        Observer.Observe('RecordRef', Ref.Caption());
        GlobalLanguage(1033);
        Observer.Expect('TableCaption', 'FI Base');
        Observer.Expect('RecordRef', 'FI Base');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_FieldCaption_SvFiElseSvSeElseEnUsElseSource()
    // CLAIM: FieldCaption gives the sv-FI text, else the sv-SE, else the en-US, else the source text
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Locale Row";
    begin
        GlobalLanguage(2077);
        Observer.Observe('Every', Row.FieldCaption("Every"));
        Observer.Observe('FiOnly', Row.FieldCaption("FiOnly"));
        Observer.Observe('SeOnly', Row.FieldCaption("SeOnly"));
        Observer.Observe('UsOnly', Row.FieldCaption("UsOnly"));
        Observer.Observe('FiOld', Row.FieldCaption("FiOld"));
        Observer.Observe('SeOld', Row.FieldCaption("SeOld"));
        Observer.Observe('SeNoAttr', Row.FieldCaption("SeNoAttr"));
        Observer.Observe('NoUnit', Row.FieldCaption("NoUnit"));
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every');
        Observer.Expect('FiOnly', 'FI FiOnly');
        Observer.Expect('SeOnly', 'SE SeOnly');
        Observer.Expect('UsOnly', 'US UsOnly');
        Observer.Expect('FiOld', 'SE FiOld');
        Observer.Expect('SeOld', 'US SeOld');
        Observer.Expect('SeNoAttr', 'S SeNoAttr');
        Observer.Expect('NoUnit', 'S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_FieldRefCaption_SvFiElseSvSeElseEnUsElseSource()
    // CLAIM: FieldRef.Caption gives the sv-FI text, else the sv-SE, else the en-US, else the source text
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Locale Row";
        Ref: RecordRef;
    begin
        GlobalLanguage(2077);
        Ref.GetTable(Row);
        Observer.Observe('Every', Ref.Field(Row.FieldNo("Every")).Caption());
        Observer.Observe('FiOnly', Ref.Field(Row.FieldNo("FiOnly")).Caption());
        Observer.Observe('SeOnly', Ref.Field(Row.FieldNo("SeOnly")).Caption());
        Observer.Observe('UsOnly', Ref.Field(Row.FieldNo("UsOnly")).Caption());
        Observer.Observe('FiOld', Ref.Field(Row.FieldNo("FiOld")).Caption());
        Observer.Observe('SeOld', Ref.Field(Row.FieldNo("SeOld")).Caption());
        Observer.Observe('SeNoAttr', Ref.Field(Row.FieldNo("SeNoAttr")).Caption());
        Observer.Observe('NoUnit', Ref.Field(Row.FieldNo("NoUnit")).Caption());
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every');
        Observer.Expect('FiOnly', 'FI FiOnly');
        Observer.Expect('SeOnly', 'SE SeOnly');
        Observer.Expect('UsOnly', 'US UsOnly');
        Observer.Expect('FiOld', 'SE FiOld');
        Observer.Expect('SeOld', 'US SeOld');
        Observer.Expect('SeNoAttr', 'S SeNoAttr');
        Observer.Expect('NoUnit', 'S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_GetFilters_ShowsTheFieldCaption()
    // CLAIM: GetFilters shows the field caption of the same files
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Locale Row";
    begin
        GlobalLanguage(2077);
        Row.Reset();
        Row.SetRange("Every", 1);
        Observer.Observe('Every', Row.GetFilters());
        Row.Reset();
        Row.SetRange("FiOnly", 1);
        Observer.Observe('FiOnly', Row.GetFilters());
        Row.Reset();
        Row.SetRange("SeOnly", 1);
        Observer.Observe('SeOnly', Row.GetFilters());
        Row.Reset();
        Row.SetRange("UsOnly", 1);
        Observer.Observe('UsOnly', Row.GetFilters());
        Row.Reset();
        Row.SetRange("FiOld", 1);
        Observer.Observe('FiOld', Row.GetFilters());
        Row.Reset();
        Row.SetRange("SeOld", 1);
        Observer.Observe('SeOld', Row.GetFilters());
        Row.Reset();
        Row.SetRange("SeNoAttr", 1);
        Observer.Observe('SeNoAttr', Row.GetFilters());
        Row.Reset();
        Row.SetRange("NoUnit", 1);
        Observer.Observe('NoUnit', Row.GetFilters());
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every: 1');
        Observer.Expect('FiOnly', 'FI FiOnly: 1');
        Observer.Expect('SeOnly', 'SE SeOnly: 1');
        Observer.Expect('UsOnly', 'US UsOnly: 1');
        Observer.Expect('FiOld', 'SE FiOld: 1');
        Observer.Expect('SeOld', 'US SeOld: 1');
        Observer.Expect('SeNoAttr', 'S SeNoAttr: 1');
        Observer.Expect('NoUnit', 'S NoUnit: 1');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_OptionValue_SvFiElseSvSeElseEnUsElseSource()
    // CLAIM: Format, StrSubstNo and FieldRef.OptionCaption of an Option field, and a filter on it, read the OptionCaption of the same files
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Locale Row";
        Ref: RecordRef;
    begin
        GlobalLanguage(2077);
        Row.Reset();
        Row."Every Kind" := Row."Every Kind"::Second;
        Row.SetRange("Every Kind", Row."Every Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('Every', Format(Row."Every Kind") + '|' + StrSubstNo('%1', Row."Every Kind") + '|' + Row.GetFilter("Every Kind") + '|' + Ref.Field(Row.FieldNo("Every Kind")).OptionCaption());
        Row.Reset();
        Row."FiOnly Kind" := Row."FiOnly Kind"::Second;
        Row.SetRange("FiOnly Kind", Row."FiOnly Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('FiOnly', Format(Row."FiOnly Kind") + '|' + StrSubstNo('%1', Row."FiOnly Kind") + '|' + Row.GetFilter("FiOnly Kind") + '|' + Ref.Field(Row.FieldNo("FiOnly Kind")).OptionCaption());
        Row.Reset();
        Row."SeOnly Kind" := Row."SeOnly Kind"::Second;
        Row.SetRange("SeOnly Kind", Row."SeOnly Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('SeOnly', Format(Row."SeOnly Kind") + '|' + StrSubstNo('%1', Row."SeOnly Kind") + '|' + Row.GetFilter("SeOnly Kind") + '|' + Ref.Field(Row.FieldNo("SeOnly Kind")).OptionCaption());
        Row.Reset();
        Row."UsOnly Kind" := Row."UsOnly Kind"::Second;
        Row.SetRange("UsOnly Kind", Row."UsOnly Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('UsOnly', Format(Row."UsOnly Kind") + '|' + StrSubstNo('%1', Row."UsOnly Kind") + '|' + Row.GetFilter("UsOnly Kind") + '|' + Ref.Field(Row.FieldNo("UsOnly Kind")).OptionCaption());
        Row.Reset();
        Row."FiOld Kind" := Row."FiOld Kind"::Second;
        Row.SetRange("FiOld Kind", Row."FiOld Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('FiOld', Format(Row."FiOld Kind") + '|' + StrSubstNo('%1', Row."FiOld Kind") + '|' + Row.GetFilter("FiOld Kind") + '|' + Ref.Field(Row.FieldNo("FiOld Kind")).OptionCaption());
        Row.Reset();
        Row."SeOld Kind" := Row."SeOld Kind"::Second;
        Row.SetRange("SeOld Kind", Row."SeOld Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('SeOld', Format(Row."SeOld Kind") + '|' + StrSubstNo('%1', Row."SeOld Kind") + '|' + Row.GetFilter("SeOld Kind") + '|' + Ref.Field(Row.FieldNo("SeOld Kind")).OptionCaption());
        Row.Reset();
        Row."SeNoAttr Kind" := Row."SeNoAttr Kind"::Second;
        Row.SetRange("SeNoAttr Kind", Row."SeNoAttr Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('SeNoAttr', Format(Row."SeNoAttr Kind") + '|' + StrSubstNo('%1', Row."SeNoAttr Kind") + '|' + Row.GetFilter("SeNoAttr Kind") + '|' + Ref.Field(Row.FieldNo("SeNoAttr Kind")).OptionCaption());
        Row.Reset();
        Row."NoUnit Kind" := Row."NoUnit Kind"::Second;
        Row.SetRange("NoUnit Kind", Row."NoUnit Kind"::First);
        Ref.GetTable(Row);
        Observer.Observe('NoUnit', Format(Row."NoUnit Kind") + '|' + StrSubstNo('%1', Row."NoUnit Kind") + '|' + Row.GetFilter("NoUnit Kind") + '|' + Ref.Field(Row.FieldNo("NoUnit Kind")).OptionCaption());
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every second|FI Every second|FI Every first|FI Every first,FI Every second');
        Observer.Expect('FiOnly', 'FI FiOnly second|FI FiOnly second|FI FiOnly first|FI FiOnly first,FI FiOnly second');
        Observer.Expect('SeOnly', 'SE SeOnly second|SE SeOnly second|SE SeOnly first|SE SeOnly first,SE SeOnly second');
        Observer.Expect('UsOnly', 'US UsOnly second|US UsOnly second|US UsOnly first|US UsOnly first,US UsOnly second');
        Observer.Expect('FiOld', 'SE FiOld second|SE FiOld second|SE FiOld first|SE FiOld first,SE FiOld second');
        Observer.Expect('SeOld', 'US SeOld second|US SeOld second|US SeOld first|US SeOld first,US SeOld second');
        Observer.Expect('SeNoAttr', 'S SeNoAttr second|S SeNoAttr second|S SeNoAttr first|S SeNoAttr first,S SeNoAttr second');
        Observer.Expect('NoUnit', 'S NoUnit second|S NoUnit second|S NoUnit first|S NoUnit first,S NoUnit second');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_EnumValue_SvFiElseSvSeElseEnUsElseSource()
    // CLAIM: Format and StrSubstNo of an Enum value read the value caption of the same files
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XS Both Locale Kind";
    begin
        GlobalLanguage(2077);
        Kind := Kind::"Every";
        Observer.Observe('Every', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"FiOnly";
        Observer.Observe('FiOnly', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"SeOnly";
        Observer.Observe('SeOnly', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"UsOnly";
        Observer.Observe('UsOnly', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"FiOld";
        Observer.Observe('FiOld', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"SeOld";
        Observer.Observe('SeOld', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"SeNoAttr";
        Observer.Observe('SeNoAttr', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        Kind := Kind::"NoUnit";
        Observer.Observe('NoUnit', Format(Kind) + '|' + StrSubstNo('%1', Kind));
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every|FI Every');
        Observer.Expect('FiOnly', 'FI FiOnly|FI FiOnly');
        Observer.Expect('SeOnly', 'SE SeOnly|SE SeOnly');
        Observer.Expect('UsOnly', 'US UsOnly|US UsOnly');
        Observer.Expect('FiOld', 'SE FiOld|SE FiOld');
        Observer.Expect('SeOld', 'US SeOld|US SeOld');
        Observer.Expect('SeNoAttr', 'S SeNoAttr|S SeNoAttr');
        Observer.Expect('NoUnit', 'S NoUnit|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_EvaluateEnum_TakesTheTranslatedCaptionOnly()
    // CLAIM: Evaluate into an Enum takes the caption of the language and rejects the source caption of a value that has a translation
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XS Both Locale Kind";
    begin
        GlobalLanguage(2077);
        Observer.Observe('Every', Format(Evaluate(Kind, 'FI Every'), 0, 9) + '|' + Format(Evaluate(Kind, 'S Every'), 0, 9));
        Observer.Observe('FiOnly', Format(Evaluate(Kind, 'FI FiOnly'), 0, 9) + '|' + Format(Evaluate(Kind, 'S FiOnly'), 0, 9));
        Observer.Observe('SeOnly', Format(Evaluate(Kind, 'SE SeOnly'), 0, 9) + '|' + Format(Evaluate(Kind, 'S SeOnly'), 0, 9));
        Observer.Observe('UsOnly', Format(Evaluate(Kind, 'US UsOnly'), 0, 9) + '|' + Format(Evaluate(Kind, 'S UsOnly'), 0, 9));
        Observer.Observe('FiOld', Format(Evaluate(Kind, 'SE FiOld'), 0, 9) + '|' + Format(Evaluate(Kind, 'S FiOld'), 0, 9));
        Observer.Observe('SeOld', Format(Evaluate(Kind, 'US SeOld'), 0, 9) + '|' + Format(Evaluate(Kind, 'S SeOld'), 0, 9));
        Observer.Observe('SeNoAttr', Format(Evaluate(Kind, 'S SeNoAttr'), 0, 9) + '|' + Format(Evaluate(Kind, 'S SeNoAttr'), 0, 9));
        Observer.Observe('NoUnit', Format(Evaluate(Kind, 'S NoUnit'), 0, 9) + '|' + Format(Evaluate(Kind, 'S NoUnit'), 0, 9));
        GlobalLanguage(1033);
        Observer.Expect('Every', 'true|false');
        Observer.Expect('FiOnly', 'true|false');
        Observer.Expect('SeOnly', 'true|false');
        Observer.Expect('UsOnly', 'true|false');
        Observer.Expect('FiOld', 'true|false');
        Observer.Expect('SeOld', 'true|false');
        Observer.Expect('SeNoAttr', 'true|true');
        Observer.Expect('NoUnit', 'true|true');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_ControlCaption_SvFiElseSvSeElseEnUsElseSource()
    // CLAIM: the caption of a page control, its own and that of its source field, reads the same files
    var
        Observer: Codeunit "Probe Observer";
        LocaleCard: TestPage "LT XS Both Locale Card";
    begin
        GlobalLanguage(2077);
        LocaleCard.OpenView();
        Observer.Observe('Every', LocaleCard."Every".Caption() + '|' + LocaleCard."Every Own".Caption());
        Observer.Observe('FiOnly', LocaleCard."FiOnly".Caption() + '|' + LocaleCard."FiOnly Own".Caption());
        Observer.Observe('SeOnly', LocaleCard."SeOnly".Caption() + '|' + LocaleCard."SeOnly Own".Caption());
        Observer.Observe('UsOnly', LocaleCard."UsOnly".Caption() + '|' + LocaleCard."UsOnly Own".Caption());
        Observer.Observe('FiOld', LocaleCard."FiOld".Caption() + '|' + LocaleCard."FiOld Own".Caption());
        Observer.Observe('SeOld', LocaleCard."SeOld".Caption() + '|' + LocaleCard."SeOld Own".Caption());
        Observer.Observe('SeNoAttr', LocaleCard."SeNoAttr".Caption() + '|' + LocaleCard."SeNoAttr Own".Caption());
        Observer.Observe('NoUnit', LocaleCard."NoUnit".Caption() + '|' + LocaleCard."NoUnit Own".Caption());
        LocaleCard.Close();
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every|FI Every Own');
        Observer.Expect('FiOnly', 'FI FiOnly|FI FiOnly Own');
        Observer.Expect('SeOnly', 'SE SeOnly|SE SeOnly Own');
        Observer.Expect('UsOnly', 'US UsOnly|US UsOnly Own');
        Observer.Expect('FiOld', 'SE FiOld|SE FiOld Own');
        Observer.Expect('SeOld', 'US SeOld|US SeOld Own');
        Observer.Expect('SeNoAttr', 'S SeNoAttr|S SeNoAttr Own');
        Observer.Expect('NoUnit', 'S NoUnit|S NoUnit Own');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_QueryColumnCaption_SvFiElseSvSeElseEnUsElseSource()
    // CLAIM: Query.ColumnCaption gives the caption of the column's field from the same files
    var
        Observer: Codeunit "Probe Observer";
        LocaleQuery: Query "LT XS Both Locale Query";
    begin
        GlobalLanguage(2077);
        Observer.Observe('Every', LocaleQuery.ColumnCaption(EveryColumn));
        Observer.Observe('FiOnly', LocaleQuery.ColumnCaption(FiOnlyColumn));
        Observer.Observe('SeOnly', LocaleQuery.ColumnCaption(SeOnlyColumn));
        Observer.Observe('UsOnly', LocaleQuery.ColumnCaption(UsOnlyColumn));
        Observer.Observe('FiOld', LocaleQuery.ColumnCaption(FiOldColumn));
        Observer.Observe('SeOld', LocaleQuery.ColumnCaption(SeOldColumn));
        Observer.Observe('SeNoAttr', LocaleQuery.ColumnCaption(SeNoAttrColumn));
        Observer.Observe('NoUnit', LocaleQuery.ColumnCaption(NoUnitColumn));
        GlobalLanguage(1033);
        Observer.Expect('Every', 'FI Every');
        Observer.Expect('FiOnly', 'FI FiOnly');
        Observer.Expect('SeOnly', 'SE SeOnly');
        Observer.Expect('UsOnly', 'US UsOnly');
        Observer.Expect('FiOld', 'SE FiOld');
        Observer.Expect('SeOld', 'US SeOld');
        Observer.Expect('SeNoAttr', 'S SeNoAttr');
        Observer.Expect('NoUnit', 'S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_EvaluateEnumStatement_SetsTheValue()
    // CLAIM: Evaluate as a statement sets the value that the translated caption or the value name names
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XS Both Locale Kind";
    begin
        GlobalLanguage(2077);
        Evaluate(Kind, 'FI FiOnly');
        Observer.Observe('Caption', Format(Kind.AsInteger()));
        Evaluate(Kind, 'SeOnly');
        Observer.Observe('Name', Format(Kind.AsInteger()));
        GlobalLanguage(1033);
        Observer.Expect('Caption', Format("LT XS Both Locale Kind"::FiOnly.AsInteger()));
        Observer.Expect('Name', Format("LT XS Both Locale Kind"::SeOnly.AsInteger()));
        Observer.Verify();
    end;

    [Test]
    procedure SwedishFinland_EvaluateEnumWithoutUnits_ReadsTheSourceCaptions()
    // CLAIM: for an Enum that no file translates, Evaluate takes the source caption, keeps an ordinal no value has, and lists the source
    //   captions in its error
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XS Both Locale Plain Kind";
    begin
        GlobalLanguage(2077);
        Evaluate(Kind, 'S Second');
        Observer.Observe('Caption', Format(Kind.AsInteger()));
        Evaluate(Kind, '99');
        Observer.Observe('Ordinal', Format(Kind.AsInteger()));
        Observer.Observe('Rejected', Format(Evaluate(Kind, 'Bogus'), 0, 9));
        asserterror Evaluate(Kind, 'Bogus');
        Observer.Observe('Error', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('Caption', '1');
        Observer.Expect('Ordinal', '99');
        Observer.Expect('Rejected', 'false');
        Observer.Expect('Error', '''Bogus'' is not an option. The existing options are: S First,S Second');
        Observer.Verify();
    end;
}
