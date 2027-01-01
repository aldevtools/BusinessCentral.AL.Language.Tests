// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT OC Row" (TranslatedOptionCaptionRowDa.al), "LT OC Base" (AL Language XApp C)
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5; this pull request run measures the corpus form on 27.5, 28.5 and 29.0.
// Facts: GetFilter and GetFilters of filters set by SetRange, SetFilter placeholders and FieldRef, and SetFilter argument forms,
//   under 1030 and 1033, for an own field, an OptionCaption with fewer, more or blank entries, none, a field modified or added by an
//   extension of the table's app, and the same three on a table of another app. The asserted values are the record of each case.
// BC versions: 27+

codeunit 78966 "LT OC Filters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure OptionFilter_OwnField_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Flt.SetRange(P, 1);
        Observer.Observe('P_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('P_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1..%2', Row.P, Row.P);
        Observer.Observe('P_1030.two_placeholders', Flt.GetFilter(P));
        Observer.Observe('P_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(P, V);
        Observer.Observe('P_1030.setrange_variant', Flt.GetFilter(P));
        RR.Field(10).SetRange(FR.Value);
        Observer.Observe('P_1030.fieldref_getfilter', RR.Field(10).GetFilter());
        Observer.Observe('P_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('P_1030.getfilter', 'da P Posted');
        Observer.Expect('P_1030.getfilters', 'da P Field: da P Posted');
        Observer.Expect('P_1030.two_placeholders', 'da P Posted..da P Posted');
        Observer.Expect('P_1030.two_placeholders_getfilters', 'da P Field: da P Posted..da P Posted');
        Observer.Expect('P_1030.setrange_variant', 'da P Posted');
        Observer.Expect('P_1030.fieldref_getfilter', 'da P Posted');
        Observer.Expect('P_1030.recordref_getfilters', 'da P Field: da P Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_OwnField_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Flt.SetRange(P, 1);
        Observer.Observe('P_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('P_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1..%2', Row.P, Row.P);
        Observer.Observe('P_1033.two_placeholders', Flt.GetFilter(P));
        Observer.Observe('P_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(P, V);
        Observer.Observe('P_1033.setrange_variant', Flt.GetFilter(P));
        RR.Field(10).SetRange(FR.Value);
        Observer.Observe('P_1033.fieldref_getfilter', RR.Field(10).GetFilter());
        Observer.Observe('P_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('P_1033.getfilter', 'en P Posted');
        Observer.Expect('P_1033.getfilters', 'en P Field: en P Posted');
        Observer.Expect('P_1033.two_placeholders', 'en P Posted..en P Posted');
        Observer.Expect('P_1033.two_placeholders_getfilters', 'en P Field: en P Posted..en P Posted');
        Observer.Expect('P_1033.setrange_variant', 'en P Posted');
        Observer.Expect('P_1033.fieldref_getfilter', 'en P Posted');
        Observer.Expect('P_1033.recordref_getfilters', 'en P Field: en P Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_FewerEntries_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.F := 2;
        RR.GetTable(Row);
        FR := RR.Field(11);
        Flt.SetRange(F, 2);
        Observer.Observe('F_1030.getfilter', Flt.GetFilter(F));
        Observer.Observe('F_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(F, '%1..%2', Row.F, Row.F);
        Observer.Observe('F_1030.two_placeholders', Flt.GetFilter(F));
        Observer.Observe('F_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(F, V);
        Observer.Observe('F_1030.setrange_variant', Flt.GetFilter(F));
        RR.Field(11).SetRange(FR.Value);
        Observer.Observe('F_1030.fieldref_getfilter', RR.Field(11).GetFilter());
        Observer.Observe('F_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('F_1030.getfilter', 'Closed');
        Observer.Expect('F_1030.getfilters', 'da F Field: Closed');
        Observer.Expect('F_1030.two_placeholders', 'Closed..Closed');
        Observer.Expect('F_1030.two_placeholders_getfilters', 'da F Field: Closed..Closed');
        Observer.Expect('F_1030.setrange_variant', 'Closed');
        Observer.Expect('F_1030.fieldref_getfilter', 'Closed');
        Observer.Expect('F_1030.recordref_getfilters', 'da F Field: Closed');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_FewerEntries_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.F := 2;
        RR.GetTable(Row);
        FR := RR.Field(11);
        Flt.SetRange(F, 2);
        Observer.Observe('F_1033.getfilter', Flt.GetFilter(F));
        Observer.Observe('F_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(F, '%1..%2', Row.F, Row.F);
        Observer.Observe('F_1033.two_placeholders', Flt.GetFilter(F));
        Observer.Observe('F_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(F, V);
        Observer.Observe('F_1033.setrange_variant', Flt.GetFilter(F));
        RR.Field(11).SetRange(FR.Value);
        Observer.Observe('F_1033.fieldref_getfilter', RR.Field(11).GetFilter());
        Observer.Observe('F_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('F_1033.getfilter', 'Closed');
        Observer.Expect('F_1033.getfilters', 'en F Field: Closed');
        Observer.Expect('F_1033.two_placeholders', 'Closed..Closed');
        Observer.Expect('F_1033.two_placeholders_getfilters', 'en F Field: Closed..Closed');
        Observer.Expect('F_1033.setrange_variant', 'Closed');
        Observer.Expect('F_1033.fieldref_getfilter', 'Closed');
        Observer.Expect('F_1033.recordref_getfilters', 'en F Field: Closed');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_MoreEntries_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Mo := 1;
        RR.GetTable(Row);
        FR := RR.Field(12);
        Flt.SetRange(Mo, 1);
        Observer.Observe('Mo_1030.getfilter', Flt.GetFilter(Mo));
        Observer.Observe('Mo_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(Mo, '%1..%2', Row.Mo, Row.Mo);
        Observer.Observe('Mo_1030.two_placeholders', Flt.GetFilter(Mo));
        Observer.Observe('Mo_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(Mo, V);
        Observer.Observe('Mo_1030.setrange_variant', Flt.GetFilter(Mo));
        RR.Field(12).SetRange(FR.Value);
        Observer.Observe('Mo_1030.fieldref_getfilter', RR.Field(12).GetFilter());
        Observer.Observe('Mo_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('Mo_1030.getfilter', 'da Mo B');
        Observer.Expect('Mo_1030.getfilters', 'da Mo Field: da Mo B');
        Observer.Expect('Mo_1030.two_placeholders', 'da Mo B..da Mo B');
        Observer.Expect('Mo_1030.two_placeholders_getfilters', 'da Mo Field: da Mo B..da Mo B');
        Observer.Expect('Mo_1030.setrange_variant', 'da Mo B');
        Observer.Expect('Mo_1030.fieldref_getfilter', 'da Mo B');
        Observer.Expect('Mo_1030.recordref_getfilters', 'da Mo Field: da Mo B');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_MoreEntries_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Mo := 1;
        RR.GetTable(Row);
        FR := RR.Field(12);
        Flt.SetRange(Mo, 1);
        Observer.Observe('Mo_1033.getfilter', Flt.GetFilter(Mo));
        Observer.Observe('Mo_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(Mo, '%1..%2', Row.Mo, Row.Mo);
        Observer.Observe('Mo_1033.two_placeholders', Flt.GetFilter(Mo));
        Observer.Observe('Mo_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(Mo, V);
        Observer.Observe('Mo_1033.setrange_variant', Flt.GetFilter(Mo));
        RR.Field(12).SetRange(FR.Value);
        Observer.Observe('Mo_1033.fieldref_getfilter', RR.Field(12).GetFilter());
        Observer.Observe('Mo_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('Mo_1033.getfilter', 'en Mo B');
        Observer.Expect('Mo_1033.getfilters', 'en Mo Field: en Mo B');
        Observer.Expect('Mo_1033.two_placeholders', 'en Mo B..en Mo B');
        Observer.Expect('Mo_1033.two_placeholders_getfilters', 'en Mo Field: en Mo B..en Mo B');
        Observer.Expect('Mo_1033.setrange_variant', 'en Mo B');
        Observer.Expect('Mo_1033.fieldref_getfilter', 'en Mo B');
        Observer.Expect('Mo_1033.recordref_getfilters', 'en Mo Field: en Mo B');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_BlankEntry_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.B := 1;
        RR.GetTable(Row);
        FR := RR.Field(13);
        Flt.SetRange(B, 1);
        Observer.Observe('B_1030.getfilter', Flt.GetFilter(B));
        Observer.Observe('B_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(B, '%1..%2', Row.B, Row.B);
        Observer.Observe('B_1030.two_placeholders', Flt.GetFilter(B));
        Observer.Observe('B_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(B, V);
        Observer.Observe('B_1030.setrange_variant', Flt.GetFilter(B));
        RR.Field(13).SetRange(FR.Value);
        Observer.Observe('B_1030.fieldref_getfilter', RR.Field(13).GetFilter());
        Observer.Observe('B_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('B_1030.getfilter', 'Posted');
        Observer.Expect('B_1030.getfilters', 'da B Field: Posted');
        Observer.Expect('B_1030.two_placeholders', 'Posted..Posted');
        Observer.Expect('B_1030.two_placeholders_getfilters', 'da B Field: Posted..Posted');
        Observer.Expect('B_1030.setrange_variant', 'Posted');
        Observer.Expect('B_1030.fieldref_getfilter', 'Posted');
        Observer.Expect('B_1030.recordref_getfilters', 'da B Field: Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_BlankEntry_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.B := 1;
        RR.GetTable(Row);
        FR := RR.Field(13);
        Flt.SetRange(B, 1);
        Observer.Observe('B_1033.getfilter', Flt.GetFilter(B));
        Observer.Observe('B_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(B, '%1..%2', Row.B, Row.B);
        Observer.Observe('B_1033.two_placeholders', Flt.GetFilter(B));
        Observer.Observe('B_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(B, V);
        Observer.Observe('B_1033.setrange_variant', Flt.GetFilter(B));
        RR.Field(13).SetRange(FR.Value);
        Observer.Observe('B_1033.fieldref_getfilter', RR.Field(13).GetFilter());
        Observer.Observe('B_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('B_1033.getfilter', 'Posted');
        Observer.Expect('B_1033.getfilters', 'en B Field: Posted');
        Observer.Expect('B_1033.two_placeholders', 'Posted..Posted');
        Observer.Expect('B_1033.two_placeholders_getfilters', 'en B Field: Posted..Posted');
        Observer.Expect('B_1033.setrange_variant', 'Posted');
        Observer.Expect('B_1033.fieldref_getfilter', 'Posted');
        Observer.Expect('B_1033.recordref_getfilters', 'en B Field: Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_NoOptionCaption_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.No := 1;
        RR.GetTable(Row);
        FR := RR.Field(14);
        Flt.SetRange(No, 1);
        Observer.Observe('No_1030.getfilter', Flt.GetFilter(No));
        Observer.Observe('No_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(No, '%1..%2', Row.No, Row.No);
        Observer.Observe('No_1030.two_placeholders', Flt.GetFilter(No));
        Observer.Observe('No_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(No, V);
        Observer.Observe('No_1030.setrange_variant', Flt.GetFilter(No));
        RR.Field(14).SetRange(FR.Value);
        Observer.Observe('No_1030.fieldref_getfilter', RR.Field(14).GetFilter());
        Observer.Observe('No_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('No_1030.getfilter', 'Posted');
        Observer.Expect('No_1030.getfilters', 'da No Field: Posted');
        Observer.Expect('No_1030.two_placeholders', 'Posted..Posted');
        Observer.Expect('No_1030.two_placeholders_getfilters', 'da No Field: Posted..Posted');
        Observer.Expect('No_1030.setrange_variant', 'Posted');
        Observer.Expect('No_1030.fieldref_getfilter', 'Posted');
        Observer.Expect('No_1030.recordref_getfilters', 'da No Field: Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_NoOptionCaption_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.No := 1;
        RR.GetTable(Row);
        FR := RR.Field(14);
        Flt.SetRange(No, 1);
        Observer.Observe('No_1033.getfilter', Flt.GetFilter(No));
        Observer.Observe('No_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(No, '%1..%2', Row.No, Row.No);
        Observer.Observe('No_1033.two_placeholders', Flt.GetFilter(No));
        Observer.Observe('No_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(No, V);
        Observer.Observe('No_1033.setrange_variant', Flt.GetFilter(No));
        RR.Field(14).SetRange(FR.Value);
        Observer.Observe('No_1033.fieldref_getfilter', RR.Field(14).GetFilter());
        Observer.Observe('No_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('No_1033.getfilter', 'Posted');
        Observer.Expect('No_1033.getfilters', 'en No Field: Posted');
        Observer.Expect('No_1033.two_placeholders', 'Posted..Posted');
        Observer.Expect('No_1033.two_placeholders_getfilters', 'en No Field: Posted..Posted');
        Observer.Expect('No_1033.setrange_variant', 'Posted');
        Observer.Expect('No_1033.fieldref_getfilter', 'Posted');
        Observer.Expect('No_1033.recordref_getfilters', 'en No Field: Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ModifiedOwnApp_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Flt.SetRange(Md, 1);
        Observer.Observe('Md_1030.getfilter', Flt.GetFilter(Md));
        Observer.Observe('Md_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(Md, '%1..%2', Row.Md, Row.Md);
        Observer.Observe('Md_1030.two_placeholders', Flt.GetFilter(Md));
        Observer.Observe('Md_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(Md, V);
        Observer.Observe('Md_1030.setrange_variant', Flt.GetFilter(Md));
        RR.Field(15).SetRange(FR.Value);
        Observer.Observe('Md_1030.fieldref_getfilter', RR.Field(15).GetFilter());
        Observer.Observe('Md_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('Md_1030.getfilter', 'da MdMod Posted');
        Observer.Expect('Md_1030.getfilters', 'da Md Field: da MdMod Posted');
        Observer.Expect('Md_1030.two_placeholders', 'da MdMod Posted..da MdMod Posted');
        Observer.Expect('Md_1030.two_placeholders_getfilters', 'da Md Field: da MdMod Posted..da MdMod Posted');
        Observer.Expect('Md_1030.setrange_variant', 'da MdMod Posted');
        Observer.Expect('Md_1030.fieldref_getfilter', 'da MdMod Posted');
        Observer.Expect('Md_1030.recordref_getfilters', 'da Md Field: da MdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ModifiedOwnApp_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Flt.SetRange(Md, 1);
        Observer.Observe('Md_1033.getfilter', Flt.GetFilter(Md));
        Observer.Observe('Md_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(Md, '%1..%2', Row.Md, Row.Md);
        Observer.Observe('Md_1033.two_placeholders', Flt.GetFilter(Md));
        Observer.Observe('Md_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(Md, V);
        Observer.Observe('Md_1033.setrange_variant', Flt.GetFilter(Md));
        RR.Field(15).SetRange(FR.Value);
        Observer.Observe('Md_1033.fieldref_getfilter', RR.Field(15).GetFilter());
        Observer.Observe('Md_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('Md_1033.getfilter', 'en MdMod Posted');
        Observer.Expect('Md_1033.getfilters', 'en Md Field: en MdMod Posted');
        Observer.Expect('Md_1033.two_placeholders', 'en MdMod Posted..en MdMod Posted');
        Observer.Expect('Md_1033.two_placeholders_getfilters', 'en Md Field: en MdMod Posted..en MdMod Posted');
        Observer.Expect('Md_1033.setrange_variant', 'en MdMod Posted');
        Observer.Expect('Md_1033.fieldref_getfilter', 'en MdMod Posted');
        Observer.Expect('Md_1033.recordref_getfilters', 'en Md Field: en MdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ExtensionFieldOwnApp_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.XP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83076);
        Flt.SetRange(XP, 1);
        Observer.Observe('XP_1030.getfilter', Flt.GetFilter(XP));
        Observer.Observe('XP_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(XP, '%1..%2', Row.XP, Row.XP);
        Observer.Observe('XP_1030.two_placeholders', Flt.GetFilter(XP));
        Observer.Observe('XP_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(XP, V);
        Observer.Observe('XP_1030.setrange_variant', Flt.GetFilter(XP));
        RR.Field(83076).SetRange(FR.Value);
        Observer.Observe('XP_1030.fieldref_getfilter', RR.Field(83076).GetFilter());
        Observer.Observe('XP_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('XP_1030.getfilter', 'da XP Posted');
        Observer.Expect('XP_1030.getfilters', 'da XP Field: da XP Posted');
        Observer.Expect('XP_1030.two_placeholders', 'da XP Posted..da XP Posted');
        Observer.Expect('XP_1030.two_placeholders_getfilters', 'da XP Field: da XP Posted..da XP Posted');
        Observer.Expect('XP_1030.setrange_variant', 'da XP Posted');
        Observer.Expect('XP_1030.fieldref_getfilter', 'da XP Posted');
        Observer.Expect('XP_1030.recordref_getfilters', 'da XP Field: da XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ExtensionFieldOwnApp_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.XP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83076);
        Flt.SetRange(XP, 1);
        Observer.Observe('XP_1033.getfilter', Flt.GetFilter(XP));
        Observer.Observe('XP_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(XP, '%1..%2', Row.XP, Row.XP);
        Observer.Observe('XP_1033.two_placeholders', Flt.GetFilter(XP));
        Observer.Observe('XP_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(XP, V);
        Observer.Observe('XP_1033.setrange_variant', Flt.GetFilter(XP));
        RR.Field(83076).SetRange(FR.Value);
        Observer.Observe('XP_1033.fieldref_getfilter', RR.Field(83076).GetFilter());
        Observer.Observe('XP_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('XP_1033.getfilter', 'en XP Posted');
        Observer.Expect('XP_1033.getfilters', 'en XP Field: en XP Posted');
        Observer.Expect('XP_1033.two_placeholders', 'en XP Posted..en XP Posted');
        Observer.Expect('XP_1033.two_placeholders_getfilters', 'en XP Field: en XP Posted..en XP Posted');
        Observer.Expect('XP_1033.setrange_variant', 'en XP Posted');
        Observer.Expect('XP_1033.fieldref_getfilter', 'en XP Posted');
        Observer.Expect('XP_1033.recordref_getfilters', 'en XP Field: en XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_OtherAppField_Danish()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Flt.SetRange(P, 1);
        Observer.Observe('NP_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('NP_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1..%2', Row.P, Row.P);
        Observer.Observe('NP_1030.two_placeholders', Flt.GetFilter(P));
        Observer.Observe('NP_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(P, V);
        Observer.Observe('NP_1030.setrange_variant', Flt.GetFilter(P));
        RR.Field(10).SetRange(FR.Value);
        Observer.Observe('NP_1030.fieldref_getfilter', RR.Field(10).GetFilter());
        Observer.Observe('NP_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('NP_1030.getfilter', 'NP Posted');
        Observer.Expect('NP_1030.getfilters', 'NP Field: NP Posted');
        Observer.Expect('NP_1030.two_placeholders', 'NP Posted..NP Posted');
        Observer.Expect('NP_1030.two_placeholders_getfilters', 'NP Field: NP Posted..NP Posted');
        Observer.Expect('NP_1030.setrange_variant', 'NP Posted');
        Observer.Expect('NP_1030.fieldref_getfilter', 'NP Posted');
        Observer.Expect('NP_1030.recordref_getfilters', 'NP Field: NP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_OtherAppField_English()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Flt.SetRange(P, 1);
        Observer.Observe('NP_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('NP_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1..%2', Row.P, Row.P);
        Observer.Observe('NP_1033.two_placeholders', Flt.GetFilter(P));
        Observer.Observe('NP_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(P, V);
        Observer.Observe('NP_1033.setrange_variant', Flt.GetFilter(P));
        RR.Field(10).SetRange(FR.Value);
        Observer.Observe('NP_1033.fieldref_getfilter', RR.Field(10).GetFilter());
        Observer.Observe('NP_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('NP_1033.getfilter', 'NP Posted');
        Observer.Expect('NP_1033.getfilters', 'NP Field: NP Posted');
        Observer.Expect('NP_1033.two_placeholders', 'NP Posted..NP Posted');
        Observer.Expect('NP_1033.two_placeholders_getfilters', 'NP Field: NP Posted..NP Posted');
        Observer.Expect('NP_1033.setrange_variant', 'NP Posted');
        Observer.Expect('NP_1033.fieldref_getfilter', 'NP Posted');
        Observer.Expect('NP_1033.recordref_getfilters', 'NP Field: NP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ModifiedByOtherApp_Danish()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Flt.SetRange(Md, 1);
        Observer.Observe('NMd_1030.getfilter', Flt.GetFilter(Md));
        Observer.Observe('NMd_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(Md, '%1..%2', Row.Md, Row.Md);
        Observer.Observe('NMd_1030.two_placeholders', Flt.GetFilter(Md));
        Observer.Observe('NMd_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(Md, V);
        Observer.Observe('NMd_1030.setrange_variant', Flt.GetFilter(Md));
        RR.Field(15).SetRange(FR.Value);
        Observer.Observe('NMd_1030.fieldref_getfilter', RR.Field(15).GetFilter());
        Observer.Observe('NMd_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('NMd_1030.getfilter', 'da NMdMod Posted');
        Observer.Expect('NMd_1030.getfilters', 'NMd Field: da NMdMod Posted');
        Observer.Expect('NMd_1030.two_placeholders', 'da NMdMod Posted..da NMdMod Posted');
        Observer.Expect('NMd_1030.two_placeholders_getfilters', 'NMd Field: da NMdMod Posted..da NMdMod Posted');
        Observer.Expect('NMd_1030.setrange_variant', 'da NMdMod Posted');
        Observer.Expect('NMd_1030.fieldref_getfilter', 'da NMdMod Posted');
        Observer.Expect('NMd_1030.recordref_getfilters', 'NMd Field: da NMdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ModifiedByOtherApp_English()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Flt.SetRange(Md, 1);
        Observer.Observe('NMd_1033.getfilter', Flt.GetFilter(Md));
        Observer.Observe('NMd_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(Md, '%1..%2', Row.Md, Row.Md);
        Observer.Observe('NMd_1033.two_placeholders', Flt.GetFilter(Md));
        Observer.Observe('NMd_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(Md, V);
        Observer.Observe('NMd_1033.setrange_variant', Flt.GetFilter(Md));
        RR.Field(15).SetRange(FR.Value);
        Observer.Observe('NMd_1033.fieldref_getfilter', RR.Field(15).GetFilter());
        Observer.Observe('NMd_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('NMd_1033.getfilter', 'en NMdMod Posted');
        Observer.Expect('NMd_1033.getfilters', 'NMd Field: en NMdMod Posted');
        Observer.Expect('NMd_1033.two_placeholders', 'en NMdMod Posted..en NMdMod Posted');
        Observer.Expect('NMd_1033.two_placeholders_getfilters', 'NMd Field: en NMdMod Posted..en NMdMod Posted');
        Observer.Expect('NMd_1033.setrange_variant', 'en NMdMod Posted');
        Observer.Expect('NMd_1033.fieldref_getfilter', 'en NMdMod Posted');
        Observer.Expect('NMd_1033.recordref_getfilters', 'NMd Field: en NMdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ExtensionFieldOtherApp_Danish()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.YP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83077);
        Flt.SetRange(YP, 1);
        Observer.Observe('YP_1030.getfilter', Flt.GetFilter(YP));
        Observer.Observe('YP_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(YP, '%1..%2', Row.YP, Row.YP);
        Observer.Observe('YP_1030.two_placeholders', Flt.GetFilter(YP));
        Observer.Observe('YP_1030.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(YP, V);
        Observer.Observe('YP_1030.setrange_variant', Flt.GetFilter(YP));
        RR.Field(83077).SetRange(FR.Value);
        Observer.Observe('YP_1030.fieldref_getfilter', RR.Field(83077).GetFilter());
        Observer.Observe('YP_1030.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('YP_1030.getfilter', 'da YP Posted');
        Observer.Expect('YP_1030.getfilters', 'da YP Field: da YP Posted');
        Observer.Expect('YP_1030.two_placeholders', 'da YP Posted..da YP Posted');
        Observer.Expect('YP_1030.two_placeholders_getfilters', 'da YP Field: da YP Posted..da YP Posted');
        Observer.Expect('YP_1030.setrange_variant', 'da YP Posted');
        Observer.Expect('YP_1030.fieldref_getfilter', 'da YP Posted');
        Observer.Expect('YP_1030.recordref_getfilters', 'da YP Field: da YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_ExtensionFieldOtherApp_English()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.YP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83077);
        Flt.SetRange(YP, 1);
        Observer.Observe('YP_1033.getfilter', Flt.GetFilter(YP));
        Observer.Observe('YP_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(YP, '%1..%2', Row.YP, Row.YP);
        Observer.Observe('YP_1033.two_placeholders', Flt.GetFilter(YP));
        Observer.Observe('YP_1033.two_placeholders_getfilters', Flt.GetFilters());
        Flt.Reset();
        V := FR.Value;
        Flt.SetRange(YP, V);
        Observer.Observe('YP_1033.setrange_variant', Flt.GetFilter(YP));
        RR.Field(83077).SetRange(FR.Value);
        Observer.Observe('YP_1033.fieldref_getfilter', RR.Field(83077).GetFilter());
        Observer.Observe('YP_1033.recordref_getfilters', RR.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('YP_1033.getfilter', 'en YP Posted');
        Observer.Expect('YP_1033.getfilters', 'en YP Field: en YP Posted');
        Observer.Expect('YP_1033.two_placeholders', 'en YP Posted..en YP Posted');
        Observer.Expect('YP_1033.two_placeholders_getfilters', 'en YP Field: en YP Posted..en YP Posted');
        Observer.Expect('YP_1033.setrange_variant', 'en YP Posted');
        Observer.Expect('YP_1033.fieldref_getfilter', 'en YP Posted');
        Observer.Expect('YP_1033.recordref_getfilters', 'en YP Field: en YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_SetFilterForms_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Flt.Reset();
        Flt.SetFilter(P, '%1..%1', Row.P::Posted);
        Observer.Observe('same_twice_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('same_twice_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1..Posted', Row.P::Posted);
        Observer.Observe('to_member_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('to_member_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, 'Posted..%1', Row.P::Posted);
        Observer.Observe('from_member_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('from_member_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, 'Posted..Posted', Row.P::Posted);
        Observer.Observe('written_unused_argument_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('written_unused_argument_1030.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1', Row.P::Posted);
        Observer.Observe('one_placeholder_1030.getfilter', Flt.GetFilter(P));
        Observer.Observe('one_placeholder_1030.getfilters', Flt.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('same_twice_1030.getfilter', 'da P Posted..da P Posted');
        Observer.Expect('same_twice_1030.getfilters', 'da P Field: da P Posted..da P Posted');
        Observer.Expect('to_member_1030.getfilter', 'da P Posted..da P Posted');
        Observer.Expect('to_member_1030.getfilters', 'da P Field: da P Posted..da P Posted');
        Observer.Expect('from_member_1030.getfilter', 'da P Posted..da P Posted');
        Observer.Expect('from_member_1030.getfilters', 'da P Field: da P Posted..da P Posted');
        Observer.Expect('written_unused_argument_1030.getfilter', 'da P Posted..da P Posted');
        Observer.Expect('written_unused_argument_1030.getfilters', 'da P Field: da P Posted..da P Posted');
        Observer.Expect('one_placeholder_1030.getfilter', 'da P Posted');
        Observer.Expect('one_placeholder_1030.getfilters', 'da P Field: da P Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionFilter_SetFilterForms_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Flt.Reset();
        Flt.SetFilter(P, '%1..%1', Row.P::Posted);
        Observer.Observe('same_twice_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('same_twice_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1..Posted', Row.P::Posted);
        Observer.Observe('to_member_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('to_member_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, 'Posted..%1', Row.P::Posted);
        Observer.Observe('from_member_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('from_member_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, 'Posted..Posted', Row.P::Posted);
        Observer.Observe('written_unused_argument_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('written_unused_argument_1033.getfilters', Flt.GetFilters());
        Flt.Reset();
        Flt.SetFilter(P, '%1', Row.P::Posted);
        Observer.Observe('one_placeholder_1033.getfilter', Flt.GetFilter(P));
        Observer.Observe('one_placeholder_1033.getfilters', Flt.GetFilters());
        GlobalLanguage(Original);
        Observer.Expect('same_twice_1033.getfilter', 'en P Posted..en P Posted');
        Observer.Expect('same_twice_1033.getfilters', 'en P Field: en P Posted..en P Posted');
        Observer.Expect('to_member_1033.getfilter', 'en P Posted..en P Posted');
        Observer.Expect('to_member_1033.getfilters', 'en P Field: en P Posted..en P Posted');
        Observer.Expect('from_member_1033.getfilter', 'en P Posted..en P Posted');
        Observer.Expect('from_member_1033.getfilters', 'en P Field: en P Posted..en P Posted');
        Observer.Expect('written_unused_argument_1033.getfilter', 'en P Posted..en P Posted');
        Observer.Expect('written_unused_argument_1033.getfilters', 'en P Field: en P Posted..en P Posted');
        Observer.Expect('one_placeholder_1033.getfilter', 'en P Posted');
        Observer.Expect('one_placeholder_1033.getfilters', 'en P Field: en P Posted');
        Observer.Verify();
    end;
}
