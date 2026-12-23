// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT OC Row" (TranslatedOptionCaptionRowDa.al), "LT OC Base" (AL Language XApp C)
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5; this pull request run measures the corpus form on 27.5, 28.5 and 29.0.
// Facts: Format, StrSubstNo, a Variant parameter, Text := FieldRef.Value, SetRange on a Text field and FieldRef.OptionCaption,
//   under 1030, 1033 and 1036 (French: no translation file), for an own field, an OptionCaption with fewer, more or blank entries, none, a field modified or added by an
//   extension of the table's app, and the same three on a table of another app. The asserted values are the record of each case.
// BC versions: 27+

codeunit 78964 "LT OC Values"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure ParRow(var Observer: Codeunit "Probe Observer"; ObservedName: Text; V: Variant)
    begin
        Observer.Observe(ObservedName, Format(V) + '~' + StrSubstNo('%1', V));
    end;

    local procedure ParBase(var Observer: Codeunit "Probe Observer"; ObservedName: Text; V: Variant)
    begin
        Observer.Observe(ObservedName, Format(V) + '~' + StrSubstNo('%1', V));
    end;

    [Test]
    procedure OptionText_OwnField_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Observer.Observe('P_1030.rec', Format(Row.P) + '~' + StrSubstNo('%1', Row.P));
        Observer.Observe('P_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.P;
        Observer.Observe('P_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('P_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'P_1030.parameter', Row.P);
        S := FR.Value;
        Observer.Observe('P_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('P_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('P_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('P_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('P_1030.rec', 'da P Posted~da P Posted');
        Observer.Expect('P_1030.fieldref', 'da P Posted~da P Posted');
        Observer.Expect('P_1030.variant', 'da P Posted~da P Posted');
        Observer.Expect('P_1030.fieldref_variant', 'da P Posted~da P Posted');
        Observer.Expect('P_1030.parameter', 'da P Posted~da P Posted');
        Observer.Expect('P_1030.text', 'da P Posted');
        Observer.Expect('P_1030.text_setrange_variant', 'da P Posted');
        Observer.Expect('P_1030.text_setrange_fieldref', 'da P Posted');
        Observer.Expect('P_1030.fieldref_optioncaption', 'da P Draft,da P Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_OwnField_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Observer.Observe('P_1033.rec', Format(Row.P) + '~' + StrSubstNo('%1', Row.P));
        Observer.Observe('P_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.P;
        Observer.Observe('P_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('P_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'P_1033.parameter', Row.P);
        S := FR.Value;
        Observer.Observe('P_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('P_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('P_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('P_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('P_1033.rec', 'en P Posted~en P Posted');
        Observer.Expect('P_1033.fieldref', 'en P Posted~en P Posted');
        Observer.Expect('P_1033.variant', 'en P Posted~en P Posted');
        Observer.Expect('P_1033.fieldref_variant', 'en P Posted~en P Posted');
        Observer.Expect('P_1033.parameter', 'en P Posted~en P Posted');
        Observer.Expect('P_1033.text', 'en P Posted');
        Observer.Expect('P_1033.text_setrange_variant', 'en P Posted');
        Observer.Expect('P_1033.text_setrange_fieldref', 'en P Posted');
        Observer.Expect('P_1033.fieldref_optioncaption', 'en P Draft,en P Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_OwnField_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Observer.Observe('P_1036.rec', Format(Row.P) + '~' + StrSubstNo('%1', Row.P));
        Observer.Observe('P_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.P;
        Observer.Observe('P_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('P_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'P_1036.parameter', Row.P);
        S := FR.Value;
        Observer.Observe('P_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('P_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('P_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('P_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('P_1036.rec', 'en P Posted~en P Posted');
        Observer.Expect('P_1036.fieldref', 'en P Posted~en P Posted');
        Observer.Expect('P_1036.variant', 'en P Posted~en P Posted');
        Observer.Expect('P_1036.fieldref_variant', 'en P Posted~en P Posted');
        Observer.Expect('P_1036.parameter', 'en P Posted~en P Posted');
        Observer.Expect('P_1036.text', 'en P Posted');
        Observer.Expect('P_1036.text_setrange_variant', 'en P Posted');
        Observer.Expect('P_1036.text_setrange_fieldref', 'en P Posted');
        Observer.Expect('P_1036.fieldref_optioncaption', 'en P Draft,en P Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_FewerEntries_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.F := 2;
        RR.GetTable(Row);
        FR := RR.Field(11);
        Observer.Observe('F_1030.rec', Format(Row.F) + '~' + StrSubstNo('%1', Row.F));
        Observer.Observe('F_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.F;
        Observer.Observe('F_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('F_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'F_1030.parameter', Row.F);
        S := FR.Value;
        Observer.Observe('F_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('F_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('F_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('F_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('F_1030.rec', 'Closed~Closed');
        Observer.Expect('F_1030.fieldref', 'Closed~Closed');
        Observer.Expect('F_1030.variant', 'Closed~Closed');
        Observer.Expect('F_1030.fieldref_variant', 'Closed~Closed');
        Observer.Expect('F_1030.parameter', 'Closed~Closed');
        Observer.Expect('F_1030.text', 'Closed');
        Observer.Expect('F_1030.text_setrange_variant', 'Closed');
        Observer.Expect('F_1030.text_setrange_fieldref', 'Closed');
        Observer.Expect('F_1030.fieldref_optioncaption', 'da F Draft,da F Posted,Closed');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_FewerEntries_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.F := 2;
        RR.GetTable(Row);
        FR := RR.Field(11);
        Observer.Observe('F_1033.rec', Format(Row.F) + '~' + StrSubstNo('%1', Row.F));
        Observer.Observe('F_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.F;
        Observer.Observe('F_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('F_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'F_1033.parameter', Row.F);
        S := FR.Value;
        Observer.Observe('F_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('F_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('F_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('F_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('F_1033.rec', 'Closed~Closed');
        Observer.Expect('F_1033.fieldref', 'Closed~Closed');
        Observer.Expect('F_1033.variant', 'Closed~Closed');
        Observer.Expect('F_1033.fieldref_variant', 'Closed~Closed');
        Observer.Expect('F_1033.parameter', 'Closed~Closed');
        Observer.Expect('F_1033.text', 'Closed');
        Observer.Expect('F_1033.text_setrange_variant', 'Closed');
        Observer.Expect('F_1033.text_setrange_fieldref', 'Closed');
        Observer.Expect('F_1033.fieldref_optioncaption', 'en F Draft,en F Posted,Closed');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_FewerEntries_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.F := 2;
        RR.GetTable(Row);
        FR := RR.Field(11);
        Observer.Observe('F_1036.rec', Format(Row.F) + '~' + StrSubstNo('%1', Row.F));
        Observer.Observe('F_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.F;
        Observer.Observe('F_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('F_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'F_1036.parameter', Row.F);
        S := FR.Value;
        Observer.Observe('F_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('F_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('F_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('F_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('F_1036.rec', 'Closed~Closed');
        Observer.Expect('F_1036.fieldref', 'Closed~Closed');
        Observer.Expect('F_1036.variant', 'Closed~Closed');
        Observer.Expect('F_1036.fieldref_variant', 'Closed~Closed');
        Observer.Expect('F_1036.parameter', 'Closed~Closed');
        Observer.Expect('F_1036.text', 'Closed');
        Observer.Expect('F_1036.text_setrange_variant', 'Closed');
        Observer.Expect('F_1036.text_setrange_fieldref', 'Closed');
        Observer.Expect('F_1036.fieldref_optioncaption', 'en F Draft,en F Posted,Closed');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_MoreEntries_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Mo := 1;
        RR.GetTable(Row);
        FR := RR.Field(12);
        Observer.Observe('Mo_1030.rec', Format(Row.Mo) + '~' + StrSubstNo('%1', Row.Mo));
        Observer.Observe('Mo_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Mo;
        Observer.Observe('Mo_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('Mo_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'Mo_1030.parameter', Row.Mo);
        S := FR.Value;
        Observer.Observe('Mo_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('Mo_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('Mo_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('Mo_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('Mo_1030.rec', 'da Mo B~da Mo B');
        Observer.Expect('Mo_1030.fieldref', 'da Mo B~da Mo B');
        Observer.Expect('Mo_1030.variant', 'da Mo B~da Mo B');
        Observer.Expect('Mo_1030.fieldref_variant', 'da Mo B~da Mo B');
        Observer.Expect('Mo_1030.parameter', 'da Mo B~da Mo B');
        Observer.Expect('Mo_1030.text', 'da Mo B');
        Observer.Expect('Mo_1030.text_setrange_variant', 'da Mo B');
        Observer.Expect('Mo_1030.text_setrange_fieldref', 'da Mo B');
        Observer.Expect('Mo_1030.fieldref_optioncaption', 'da Mo A,da Mo B');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_MoreEntries_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Mo := 1;
        RR.GetTable(Row);
        FR := RR.Field(12);
        Observer.Observe('Mo_1033.rec', Format(Row.Mo) + '~' + StrSubstNo('%1', Row.Mo));
        Observer.Observe('Mo_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Mo;
        Observer.Observe('Mo_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('Mo_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'Mo_1033.parameter', Row.Mo);
        S := FR.Value;
        Observer.Observe('Mo_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('Mo_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('Mo_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('Mo_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('Mo_1033.rec', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1033.fieldref', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1033.variant', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1033.fieldref_variant', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1033.parameter', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1033.text', 'en Mo B');
        Observer.Expect('Mo_1033.text_setrange_variant', 'en Mo B');
        Observer.Expect('Mo_1033.text_setrange_fieldref', 'en Mo B');
        Observer.Expect('Mo_1033.fieldref_optioncaption', 'en Mo A,en Mo B');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_MoreEntries_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.Mo := 1;
        RR.GetTable(Row);
        FR := RR.Field(12);
        Observer.Observe('Mo_1036.rec', Format(Row.Mo) + '~' + StrSubstNo('%1', Row.Mo));
        Observer.Observe('Mo_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Mo;
        Observer.Observe('Mo_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('Mo_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'Mo_1036.parameter', Row.Mo);
        S := FR.Value;
        Observer.Observe('Mo_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('Mo_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('Mo_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('Mo_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('Mo_1036.rec', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1036.fieldref', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1036.variant', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1036.fieldref_variant', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1036.parameter', 'en Mo B~en Mo B');
        Observer.Expect('Mo_1036.text', 'en Mo B');
        Observer.Expect('Mo_1036.text_setrange_variant', 'en Mo B');
        Observer.Expect('Mo_1036.text_setrange_fieldref', 'en Mo B');
        Observer.Expect('Mo_1036.fieldref_optioncaption', 'en Mo A,en Mo B');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_BlankEntry_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.B := 1;
        RR.GetTable(Row);
        FR := RR.Field(13);
        Observer.Observe('B_1030.rec', Format(Row.B) + '~' + StrSubstNo('%1', Row.B));
        Observer.Observe('B_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.B;
        Observer.Observe('B_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('B_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'B_1030.parameter', Row.B);
        S := FR.Value;
        Observer.Observe('B_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('B_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('B_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('B_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('B_1030.rec', 'Posted~Posted');
        Observer.Expect('B_1030.fieldref', 'Posted~Posted');
        Observer.Expect('B_1030.variant', 'Posted~Posted');
        Observer.Expect('B_1030.fieldref_variant', 'Posted~Posted');
        Observer.Expect('B_1030.parameter', 'Posted~Posted');
        Observer.Expect('B_1030.text', 'Posted');
        Observer.Expect('B_1030.text_setrange_variant', 'Posted');
        Observer.Expect('B_1030.text_setrange_fieldref', 'Posted');
        Observer.Expect('B_1030.fieldref_optioncaption', 'da B Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_BlankEntry_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.B := 1;
        RR.GetTable(Row);
        FR := RR.Field(13);
        Observer.Observe('B_1033.rec', Format(Row.B) + '~' + StrSubstNo('%1', Row.B));
        Observer.Observe('B_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.B;
        Observer.Observe('B_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('B_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'B_1033.parameter', Row.B);
        S := FR.Value;
        Observer.Observe('B_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('B_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('B_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('B_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('B_1033.rec', 'Posted~Posted');
        Observer.Expect('B_1033.fieldref', 'Posted~Posted');
        Observer.Expect('B_1033.variant', 'Posted~Posted');
        Observer.Expect('B_1033.fieldref_variant', 'Posted~Posted');
        Observer.Expect('B_1033.parameter', 'Posted~Posted');
        Observer.Expect('B_1033.text', 'Posted');
        Observer.Expect('B_1033.text_setrange_variant', 'Posted');
        Observer.Expect('B_1033.text_setrange_fieldref', 'Posted');
        Observer.Expect('B_1033.fieldref_optioncaption', 'en B Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_BlankEntry_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.B := 1;
        RR.GetTable(Row);
        FR := RR.Field(13);
        Observer.Observe('B_1036.rec', Format(Row.B) + '~' + StrSubstNo('%1', Row.B));
        Observer.Observe('B_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.B;
        Observer.Observe('B_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('B_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'B_1036.parameter', Row.B);
        S := FR.Value;
        Observer.Observe('B_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('B_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('B_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('B_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('B_1036.rec', 'Posted~Posted');
        Observer.Expect('B_1036.fieldref', 'Posted~Posted');
        Observer.Expect('B_1036.variant', 'Posted~Posted');
        Observer.Expect('B_1036.fieldref_variant', 'Posted~Posted');
        Observer.Expect('B_1036.parameter', 'Posted~Posted');
        Observer.Expect('B_1036.text', 'Posted');
        Observer.Expect('B_1036.text_setrange_variant', 'Posted');
        Observer.Expect('B_1036.text_setrange_fieldref', 'Posted');
        Observer.Expect('B_1036.fieldref_optioncaption', 'en B Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_NoOptionCaption_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.No := 1;
        RR.GetTable(Row);
        FR := RR.Field(14);
        Observer.Observe('No_1030.rec', Format(Row.No) + '~' + StrSubstNo('%1', Row.No));
        Observer.Observe('No_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.No;
        Observer.Observe('No_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('No_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'No_1030.parameter', Row.No);
        S := FR.Value;
        Observer.Observe('No_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('No_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('No_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('No_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('No_1030.rec', 'Posted~Posted');
        Observer.Expect('No_1030.fieldref', 'Posted~Posted');
        Observer.Expect('No_1030.variant', 'Posted~Posted');
        Observer.Expect('No_1030.fieldref_variant', 'Posted~Posted');
        Observer.Expect('No_1030.parameter', 'Posted~Posted');
        Observer.Expect('No_1030.text', 'Posted');
        Observer.Expect('No_1030.text_setrange_variant', 'Posted');
        Observer.Expect('No_1030.text_setrange_fieldref', 'Posted');
        Observer.Expect('No_1030.fieldref_optioncaption', 'Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_NoOptionCaption_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.No := 1;
        RR.GetTable(Row);
        FR := RR.Field(14);
        Observer.Observe('No_1033.rec', Format(Row.No) + '~' + StrSubstNo('%1', Row.No));
        Observer.Observe('No_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.No;
        Observer.Observe('No_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('No_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'No_1033.parameter', Row.No);
        S := FR.Value;
        Observer.Observe('No_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('No_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('No_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('No_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('No_1033.rec', 'Posted~Posted');
        Observer.Expect('No_1033.fieldref', 'Posted~Posted');
        Observer.Expect('No_1033.variant', 'Posted~Posted');
        Observer.Expect('No_1033.fieldref_variant', 'Posted~Posted');
        Observer.Expect('No_1033.parameter', 'Posted~Posted');
        Observer.Expect('No_1033.text', 'Posted');
        Observer.Expect('No_1033.text_setrange_variant', 'Posted');
        Observer.Expect('No_1033.text_setrange_fieldref', 'Posted');
        Observer.Expect('No_1033.fieldref_optioncaption', 'Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_NoOptionCaption_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.No := 1;
        RR.GetTable(Row);
        FR := RR.Field(14);
        Observer.Observe('No_1036.rec', Format(Row.No) + '~' + StrSubstNo('%1', Row.No));
        Observer.Observe('No_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.No;
        Observer.Observe('No_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('No_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'No_1036.parameter', Row.No);
        S := FR.Value;
        Observer.Observe('No_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('No_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('No_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('No_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('No_1036.rec', 'Posted~Posted');
        Observer.Expect('No_1036.fieldref', 'Posted~Posted');
        Observer.Expect('No_1036.variant', 'Posted~Posted');
        Observer.Expect('No_1036.fieldref_variant', 'Posted~Posted');
        Observer.Expect('No_1036.parameter', 'Posted~Posted');
        Observer.Expect('No_1036.text', 'Posted');
        Observer.Expect('No_1036.text_setrange_variant', 'Posted');
        Observer.Expect('No_1036.text_setrange_fieldref', 'Posted');
        Observer.Expect('No_1036.fieldref_optioncaption', 'Draft,Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ModifiedOwnApp_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Observer.Observe('Md_1030.rec', Format(Row.Md) + '~' + StrSubstNo('%1', Row.Md));
        Observer.Observe('Md_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Md;
        Observer.Observe('Md_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('Md_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'Md_1030.parameter', Row.Md);
        S := FR.Value;
        Observer.Observe('Md_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('Md_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('Md_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('Md_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('Md_1030.rec', 'da MdMod Posted~da MdMod Posted');
        Observer.Expect('Md_1030.fieldref', 'da MdMod Posted~da MdMod Posted');
        Observer.Expect('Md_1030.variant', 'da MdMod Posted~da MdMod Posted');
        Observer.Expect('Md_1030.fieldref_variant', 'da MdMod Posted~da MdMod Posted');
        Observer.Expect('Md_1030.parameter', 'da MdMod Posted~da MdMod Posted');
        Observer.Expect('Md_1030.text', 'da MdMod Posted');
        Observer.Expect('Md_1030.text_setrange_variant', 'da MdMod Posted');
        Observer.Expect('Md_1030.text_setrange_fieldref', 'da MdMod Posted');
        Observer.Expect('Md_1030.fieldref_optioncaption', 'da MdMod Draft,da MdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ModifiedOwnApp_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Observer.Observe('Md_1033.rec', Format(Row.Md) + '~' + StrSubstNo('%1', Row.Md));
        Observer.Observe('Md_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Md;
        Observer.Observe('Md_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('Md_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'Md_1033.parameter', Row.Md);
        S := FR.Value;
        Observer.Observe('Md_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('Md_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('Md_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('Md_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('Md_1033.rec', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1033.fieldref', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1033.variant', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1033.fieldref_variant', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1033.parameter', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1033.text', 'en MdMod Posted');
        Observer.Expect('Md_1033.text_setrange_variant', 'en MdMod Posted');
        Observer.Expect('Md_1033.text_setrange_fieldref', 'en MdMod Posted');
        Observer.Expect('Md_1033.fieldref_optioncaption', 'en MdMod Draft,en MdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ModifiedOwnApp_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Observer.Observe('Md_1036.rec', Format(Row.Md) + '~' + StrSubstNo('%1', Row.Md));
        Observer.Observe('Md_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Md;
        Observer.Observe('Md_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('Md_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'Md_1036.parameter', Row.Md);
        S := FR.Value;
        Observer.Observe('Md_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('Md_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('Md_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('Md_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('Md_1036.rec', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1036.fieldref', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1036.variant', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1036.fieldref_variant', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1036.parameter', 'en MdMod Posted~en MdMod Posted');
        Observer.Expect('Md_1036.text', 'en MdMod Posted');
        Observer.Expect('Md_1036.text_setrange_variant', 'en MdMod Posted');
        Observer.Expect('Md_1036.text_setrange_fieldref', 'en MdMod Posted');
        Observer.Expect('Md_1036.fieldref_optioncaption', 'en MdMod Draft,en MdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ExtensionFieldOwnApp_Danish()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.XP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83076);
        Observer.Observe('XP_1030.rec', Format(Row.XP) + '~' + StrSubstNo('%1', Row.XP));
        Observer.Observe('XP_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.XP;
        Observer.Observe('XP_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('XP_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'XP_1030.parameter', Row.XP);
        S := FR.Value;
        Observer.Observe('XP_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('XP_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('XP_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('XP_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('XP_1030.rec', 'da XP Posted~da XP Posted');
        Observer.Expect('XP_1030.fieldref', 'da XP Posted~da XP Posted');
        Observer.Expect('XP_1030.variant', 'da XP Posted~da XP Posted');
        Observer.Expect('XP_1030.fieldref_variant', 'da XP Posted~da XP Posted');
        Observer.Expect('XP_1030.parameter', 'da XP Posted~da XP Posted');
        Observer.Expect('XP_1030.text', 'da XP Posted');
        Observer.Expect('XP_1030.text_setrange_variant', 'da XP Posted');
        Observer.Expect('XP_1030.text_setrange_fieldref', 'da XP Posted');
        Observer.Expect('XP_1030.fieldref_optioncaption', 'da XP Draft,da XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ExtensionFieldOwnApp_English()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.XP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83076);
        Observer.Observe('XP_1033.rec', Format(Row.XP) + '~' + StrSubstNo('%1', Row.XP));
        Observer.Observe('XP_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.XP;
        Observer.Observe('XP_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('XP_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'XP_1033.parameter', Row.XP);
        S := FR.Value;
        Observer.Observe('XP_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('XP_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('XP_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('XP_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('XP_1033.rec', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1033.fieldref', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1033.variant', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1033.fieldref_variant', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1033.parameter', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1033.text', 'en XP Posted');
        Observer.Expect('XP_1033.text_setrange_variant', 'en XP Posted');
        Observer.Expect('XP_1033.text_setrange_fieldref', 'en XP Posted');
        Observer.Expect('XP_1033.fieldref_optioncaption', 'en XP Draft,en XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ExtensionFieldOwnApp_French()
    var
        Row: Record "LT OC Row";
        Flt: Record "LT OC Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.XP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83076);
        Observer.Observe('XP_1036.rec', Format(Row.XP) + '~' + StrSubstNo('%1', Row.XP));
        Observer.Observe('XP_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.XP;
        Observer.Observe('XP_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('XP_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParRow(Observer, 'XP_1036.parameter', Row.XP);
        S := FR.Value;
        Observer.Observe('XP_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('XP_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('XP_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('XP_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('XP_1036.rec', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1036.fieldref', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1036.variant', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1036.fieldref_variant', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1036.parameter', 'en XP Posted~en XP Posted');
        Observer.Expect('XP_1036.text', 'en XP Posted');
        Observer.Expect('XP_1036.text_setrange_variant', 'en XP Posted');
        Observer.Expect('XP_1036.text_setrange_fieldref', 'en XP Posted');
        Observer.Expect('XP_1036.fieldref_optioncaption', 'en XP Draft,en XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_OtherAppField_Danish()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Observer.Observe('NP_1030.rec', Format(Row.P) + '~' + StrSubstNo('%1', Row.P));
        Observer.Observe('NP_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.P;
        Observer.Observe('NP_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('NP_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'NP_1030.parameter', Row.P);
        S := FR.Value;
        Observer.Observe('NP_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('NP_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('NP_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('NP_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('NP_1030.rec', 'NP Posted~NP Posted');
        Observer.Expect('NP_1030.fieldref', 'NP Posted~NP Posted');
        Observer.Expect('NP_1030.variant', 'NP Posted~NP Posted');
        Observer.Expect('NP_1030.fieldref_variant', 'NP Posted~NP Posted');
        Observer.Expect('NP_1030.parameter', 'NP Posted~NP Posted');
        Observer.Expect('NP_1030.text', 'NP Posted');
        Observer.Expect('NP_1030.text_setrange_variant', 'NP Posted');
        Observer.Expect('NP_1030.text_setrange_fieldref', 'NP Posted');
        Observer.Expect('NP_1030.fieldref_optioncaption', 'NP Draft,NP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_OtherAppField_English()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Observer.Observe('NP_1033.rec', Format(Row.P) + '~' + StrSubstNo('%1', Row.P));
        Observer.Observe('NP_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.P;
        Observer.Observe('NP_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('NP_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'NP_1033.parameter', Row.P);
        S := FR.Value;
        Observer.Observe('NP_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('NP_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('NP_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('NP_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('NP_1033.rec', 'NP Posted~NP Posted');
        Observer.Expect('NP_1033.fieldref', 'NP Posted~NP Posted');
        Observer.Expect('NP_1033.variant', 'NP Posted~NP Posted');
        Observer.Expect('NP_1033.fieldref_variant', 'NP Posted~NP Posted');
        Observer.Expect('NP_1033.parameter', 'NP Posted~NP Posted');
        Observer.Expect('NP_1033.text', 'NP Posted');
        Observer.Expect('NP_1033.text_setrange_variant', 'NP Posted');
        Observer.Expect('NP_1033.text_setrange_fieldref', 'NP Posted');
        Observer.Expect('NP_1033.fieldref_optioncaption', 'NP Draft,NP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_OtherAppField_French()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.P := 1;
        RR.GetTable(Row);
        FR := RR.Field(10);
        Observer.Observe('NP_1036.rec', Format(Row.P) + '~' + StrSubstNo('%1', Row.P));
        Observer.Observe('NP_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.P;
        Observer.Observe('NP_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('NP_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'NP_1036.parameter', Row.P);
        S := FR.Value;
        Observer.Observe('NP_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('NP_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('NP_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('NP_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('NP_1036.rec', 'NP Posted~NP Posted');
        Observer.Expect('NP_1036.fieldref', 'NP Posted~NP Posted');
        Observer.Expect('NP_1036.variant', 'NP Posted~NP Posted');
        Observer.Expect('NP_1036.fieldref_variant', 'NP Posted~NP Posted');
        Observer.Expect('NP_1036.parameter', 'NP Posted~NP Posted');
        Observer.Expect('NP_1036.text', 'NP Posted');
        Observer.Expect('NP_1036.text_setrange_variant', 'NP Posted');
        Observer.Expect('NP_1036.text_setrange_fieldref', 'NP Posted');
        Observer.Expect('NP_1036.fieldref_optioncaption', 'NP Draft,NP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ModifiedByOtherApp_Danish()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Observer.Observe('NMd_1030.rec', Format(Row.Md) + '~' + StrSubstNo('%1', Row.Md));
        Observer.Observe('NMd_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Md;
        Observer.Observe('NMd_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('NMd_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'NMd_1030.parameter', Row.Md);
        S := FR.Value;
        Observer.Observe('NMd_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('NMd_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('NMd_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('NMd_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('NMd_1030.rec', 'da NMdMod Posted~da NMdMod Posted');
        Observer.Expect('NMd_1030.fieldref', 'da NMdMod Posted~da NMdMod Posted');
        Observer.Expect('NMd_1030.variant', 'da NMdMod Posted~da NMdMod Posted');
        Observer.Expect('NMd_1030.fieldref_variant', 'da NMdMod Posted~da NMdMod Posted');
        Observer.Expect('NMd_1030.parameter', 'da NMdMod Posted~da NMdMod Posted');
        Observer.Expect('NMd_1030.text', 'da NMdMod Posted');
        Observer.Expect('NMd_1030.text_setrange_variant', 'da NMdMod Posted');
        Observer.Expect('NMd_1030.text_setrange_fieldref', 'da NMdMod Posted');
        Observer.Expect('NMd_1030.fieldref_optioncaption', 'da NMdMod Draft,da NMdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ModifiedByOtherApp_English()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Observer.Observe('NMd_1033.rec', Format(Row.Md) + '~' + StrSubstNo('%1', Row.Md));
        Observer.Observe('NMd_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Md;
        Observer.Observe('NMd_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('NMd_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'NMd_1033.parameter', Row.Md);
        S := FR.Value;
        Observer.Observe('NMd_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('NMd_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('NMd_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('NMd_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('NMd_1033.rec', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1033.fieldref', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1033.variant', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1033.fieldref_variant', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1033.parameter', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1033.text', 'en NMdMod Posted');
        Observer.Expect('NMd_1033.text_setrange_variant', 'en NMdMod Posted');
        Observer.Expect('NMd_1033.text_setrange_fieldref', 'en NMdMod Posted');
        Observer.Expect('NMd_1033.fieldref_optioncaption', 'en NMdMod Draft,en NMdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ModifiedByOtherApp_French()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.Md := 1;
        RR.GetTable(Row);
        FR := RR.Field(15);
        Observer.Observe('NMd_1036.rec', Format(Row.Md) + '~' + StrSubstNo('%1', Row.Md));
        Observer.Observe('NMd_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.Md;
        Observer.Observe('NMd_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('NMd_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'NMd_1036.parameter', Row.Md);
        S := FR.Value;
        Observer.Observe('NMd_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('NMd_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('NMd_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('NMd_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('NMd_1036.rec', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1036.fieldref', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1036.variant', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1036.fieldref_variant', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1036.parameter', 'en NMdMod Posted~en NMdMod Posted');
        Observer.Expect('NMd_1036.text', 'en NMdMod Posted');
        Observer.Expect('NMd_1036.text_setrange_variant', 'en NMdMod Posted');
        Observer.Expect('NMd_1036.text_setrange_fieldref', 'en NMdMod Posted');
        Observer.Expect('NMd_1036.fieldref_optioncaption', 'en NMdMod Draft,en NMdMod Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ExtensionFieldOtherApp_Danish()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.YP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83077);
        Observer.Observe('YP_1030.rec', Format(Row.YP) + '~' + StrSubstNo('%1', Row.YP));
        Observer.Observe('YP_1030.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.YP;
        Observer.Observe('YP_1030.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('YP_1030.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'YP_1030.parameter', Row.YP);
        S := FR.Value;
        Observer.Observe('YP_1030.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('YP_1030.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('YP_1030.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('YP_1030.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('YP_1030.rec', 'da YP Posted~da YP Posted');
        Observer.Expect('YP_1030.fieldref', 'da YP Posted~da YP Posted');
        Observer.Expect('YP_1030.variant', 'da YP Posted~da YP Posted');
        Observer.Expect('YP_1030.fieldref_variant', 'da YP Posted~da YP Posted');
        Observer.Expect('YP_1030.parameter', 'da YP Posted~da YP Posted');
        Observer.Expect('YP_1030.text', 'da YP Posted');
        Observer.Expect('YP_1030.text_setrange_variant', 'da YP Posted');
        Observer.Expect('YP_1030.text_setrange_fieldref', 'da YP Posted');
        Observer.Expect('YP_1030.fieldref_optioncaption', 'da YP Draft,da YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ExtensionFieldOtherApp_English()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.YP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83077);
        Observer.Observe('YP_1033.rec', Format(Row.YP) + '~' + StrSubstNo('%1', Row.YP));
        Observer.Observe('YP_1033.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.YP;
        Observer.Observe('YP_1033.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('YP_1033.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'YP_1033.parameter', Row.YP);
        S := FR.Value;
        Observer.Observe('YP_1033.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('YP_1033.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('YP_1033.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('YP_1033.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('YP_1033.rec', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1033.fieldref', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1033.variant', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1033.fieldref_variant', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1033.parameter', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1033.text', 'en YP Posted');
        Observer.Expect('YP_1033.text_setrange_variant', 'en YP Posted');
        Observer.Expect('YP_1033.text_setrange_fieldref', 'en YP Posted');
        Observer.Expect('YP_1033.fieldref_optioncaption', 'en YP Draft,en YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure OptionText_ExtensionFieldOtherApp_French()
    var
        Row: Record "LT OC Base";
        Flt: Record "LT OC Base";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        S: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        Row.Init();
        Row.YP := 1;
        RR.GetTable(Row);
        FR := RR.Field(83077);
        Observer.Observe('YP_1036.rec', Format(Row.YP) + '~' + StrSubstNo('%1', Row.YP));
        Observer.Observe('YP_1036.fieldref', Format(FR.Value) + '~' + StrSubstNo('%1', FR.Value));
        V := Row.YP;
        Observer.Observe('YP_1036.variant', Format(V) + '~' + StrSubstNo('%1', V));
        W := FR.Value;
        Observer.Observe('YP_1036.fieldref_variant', Format(W) + '~' + StrSubstNo('%1', W));
        ParBase(Observer, 'YP_1036.parameter', Row.YP);
        S := FR.Value;
        Observer.Observe('YP_1036.text', S);
        Flt.SetRange(Txt, V);
        Observer.Observe('YP_1036.text_setrange_variant', Flt.GetFilter(Txt));
        Flt.SetRange(Txt, FR.Value);
        Observer.Observe('YP_1036.text_setrange_fieldref', Flt.GetFilter(Txt));
        Observer.Observe('YP_1036.fieldref_optioncaption', FR.OptionCaption);
        GlobalLanguage(Original);
        Observer.Expect('YP_1036.rec', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1036.fieldref', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1036.variant', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1036.fieldref_variant', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1036.parameter', 'en YP Posted~en YP Posted');
        Observer.Expect('YP_1036.text', 'en YP Posted');
        Observer.Expect('YP_1036.text_setrange_variant', 'en YP Posted');
        Observer.Expect('YP_1036.text_setrange_fieldref', 'en YP Posted');
        Observer.Expect('YP_1036.fieldref_optioncaption', 'en YP Draft,en YP Posted');
        Observer.Verify();
    end;
}
