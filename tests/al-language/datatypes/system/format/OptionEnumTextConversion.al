// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own objects 82820-82827 (LT OT ...)
// Probe: from al-runner issues 10054, 10055, 10056 and 10058 (outside reporter, measured on BC 28.4). Option and Enum values converted to text:
//   - Format of a Variant that holds an Option field value (blank first member, OptionCaption, no OptionCaption), an Option variable, an Enum field,
//     an Enum variable, the Value of a FieldRef and a Variant parameter: formats 0, 1, 2 and 9, and the Variant's IsOption / IsInteger flags;
//   - Format(Option or Enum, Length, '<Number>'), '<Number,5>', '<Number,2>', '<Text>', '<Standard Format,2>' and a Length, for an Option field, a Variant, a
//     FieldRef value, an Enum variable, an Enum field and an enum extension value;
//   - FieldRef.Validate(Text) and FieldRef.Value := Text on an Option field (member name, caption, ordinal text, other case, blank, unknown, ordinal out of
//     range) and on an Enum field, caught with a TryFunction: result and error text;
//   - SetFilter by member name, caption, ordinal and a combination on an Option field with a blank first member, on one without OptionCaption and on an
//     Enum field, for the Record and for the FieldRef, with the filter text GetFilter gives back and the row count.
// Facts: see the Expect lines. Measured on BC 27.5, 28.5 and 29.0 (standalone app); BC 27 raises a different error for FieldRef.Validate(Text) and FieldRef.Value := Text on an Option field (guarded by #if BC28PLUS).
// BC versions: 27+ (tested by the corpus CI matrix)

enum 82820 "LT OT Kind"
{
    Extensible = true;

    value(0; First) { Caption = 'First Cap'; }
    value(7; Seventh) { Caption = 'Seventh Cap'; }
    value(9; Nine) { }
}

enumextension 82821 "LT OT Kind Ext" extends "LT OT Kind"
{
    value(82822; Extra) { Caption = 'Extra Cap'; }
}

table 82823 "LT OT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Opt; Option)
        {
            OptionMembers = " ",Open,Closed;
            OptionCaption = ' ,Open Cap,Closed Cap';
        }
        field(3; Kind; Enum "LT OT Kind") { }
        field(4; Plain; Option)
        {
            OptionMembers = " ",Open,Closed;
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 82824 "LT OT Helper"
{
    procedure FormatsOf(var Observer: Codeunit "Probe Observer"; Tag: Text; V: Variant)
    begin
        Observer.Observe(Tag + '_f0', Format(V));
        Observer.Observe(Tag + '_f1', Format(V, 0, 1));
        Observer.Observe(Tag + '_f2', Format(V, 0, 2));
        Observer.Observe(Tag + '_f9', Format(V, 0, 9));
        Observer.Observe(Tag + '_flags', Format(V.IsOption) + '|' + Format(V.IsInteger));
    end;

    procedure NumbersOf(var Observer: Codeunit "Probe Observer"; Tag: Text; V: Variant)
    begin
        TryNumber(Observer, Tag + '_number', V, '<Number>');
        TryNumber(Observer, Tag + '_number5', V, '<Number,5>');
        TryNumber(Observer, Tag + '_number2', V, '<Number,2>');
        TryNumber(Observer, Tag + '_text', V, '<Text>');
        TryNumber(Observer, Tag + '_std2', V, '<Standard Format,2>');
        Observer.Observe(Tag + '_len5', '[' + Format(V, 5) + ']');
        Observer.Observe(Tag + '_len1', '[' + Format(V, 1) + ']');
        Observer.Observe(Tag + '_len5number', '[' + Format(V, 5, '<Number>') + ']');
        Observer.Observe(Tag + '_len1number', '[' + Format(V, 1, '<Number>') + ']');
    end;

    local procedure TryNumber(var Observer: Codeunit "Probe Observer"; Name: Text; V: Variant; FormatString: Text)
    begin
        if TryFormat(V, FormatString) then
            Observer.Observe(Name, '[' + Format(V, 0, FormatString) + ']')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryFormat(V: Variant; FormatString: Text)
    var
        Ignored: Text;
    begin
        Ignored := Format(V, 0, FormatString);
    end;

    [TryFunction]
    procedure TryValidateText(var FR: FieldRef; Value: Text)
    begin
        FR.Validate(Value);
    end;

    [TryFunction]
    procedure TryValidateInt(var FR: FieldRef; Value: Integer)
    begin
        FR.Validate(Value);
    end;

    [TryFunction]
    procedure TryAssignText(var FR: FieldRef; Value: Text)
    begin
        FR.Value := Value;
    end;

    [TryFunction]
    procedure TryFilterRecord(var Row: Record "LT OT Row"; FieldNo: Integer; Value: Text)
    begin
        case FieldNo of
            2:
                Row.SetFilter(Opt, Value);
            3:
                Row.SetFilter(Kind, Value);
            4:
                Row.SetFilter(Plain, Value);
        end;
    end;

    [TryFunction]
    procedure TryFilterFieldRef(var FR: FieldRef; Value: Text)
    begin
        FR.SetFilter(Value);
    end;
}

codeunit 82825 "LT OT Format Tests"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT OT Helper";

    local procedure Prepare(var Row: Record "LT OT Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row.K := 1;
    end;

    [Test]
    procedure VariantOfOptionField_Closed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        V: Variant;
    begin
        Prepare(Row);
        Row.Opt := Row.Opt::Closed;
        Observer.Observe('field_f0', Format(Row.Opt));
        Observer.Observe('field_f1', Format(Row.Opt, 0, 1));
        Observer.Observe('field_f2', Format(Row.Opt, 0, 2));
        Observer.Observe('field_f9', Format(Row.Opt, 0, 9));
        V := Row.Opt;
        Helper.FormatsOf(Observer, 'variant', V);
        Helper.FormatsOf(Observer, 'param', Row.Opt);
        Observer.Expect('field_f0', 'Closed Cap');
        Observer.Expect('field_f1', 'Closed Cap');
        Observer.Expect('field_f2', '2');
        Observer.Expect('field_f9', '2');
        Observer.Expect('variant_f0', 'Closed Cap');
        Observer.Expect('variant_f1', 'Closed Cap');
        Observer.Expect('variant_f2', '2');
        Observer.Expect('variant_f9', '2');
        Observer.Expect('variant_flags', 'Yes|No');
        Observer.Expect('param_f0', 'Closed Cap');
        Observer.Expect('param_f1', 'Closed Cap');
        Observer.Expect('param_f2', '2');
        Observer.Expect('param_f9', '2');
        Observer.Expect('param_flags', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfOptionField_BlankFirstMember()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        V: Variant;
    begin
        Prepare(Row);
        Observer.Observe('field_f0', '[' + Format(Row.Opt) + ']');
        V := Row.Opt;
        Helper.FormatsOf(Observer, 'variant', V);
        Row.Opt := Row.Opt::Open;
        V := Row.Opt;
        Helper.FormatsOf(Observer, 'open', V);
        Observer.Expect('field_f0', '[ ]');
        Observer.Expect('variant_f0', ' ');
        Observer.Expect('variant_f1', ' ');
        Observer.Expect('variant_f2', '0');
        Observer.Expect('variant_f9', '0');
        Observer.Expect('variant_flags', 'Yes|No');
        Observer.Expect('open_f0', 'Open Cap');
        Observer.Expect('open_f1', 'Open Cap');
        Observer.Expect('open_f2', '1');
        Observer.Expect('open_f9', '1');
        Observer.Expect('open_flags', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfOptionField_NoOptionCaption()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        V: Variant;
    begin
        Prepare(Row);
        Row.Plain := Row.Plain::Closed;
        Observer.Observe('field_f0', Format(Row.Plain));
        V := Row.Plain;
        Helper.FormatsOf(Observer, 'variant', V);
        Observer.Expect('field_f0', 'Closed');
        Observer.Expect('variant_f0', 'Closed');
        Observer.Expect('variant_f1', 'Closed');
        Observer.Expect('variant_f2', '2');
        Observer.Expect('variant_f9', '2');
        Observer.Expect('variant_flags', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfOptionVariable()
    var
        Observer: Codeunit "Probe Observer";
        Opt: Option " ",Open,Closed;
        V: Variant;
    begin
        Opt := Opt::Closed;
        Observer.Observe('var_f0', Format(Opt));
        V := Opt;
        Helper.FormatsOf(Observer, 'variant', V);
        Observer.Expect('var_f0', 'Closed');
        Observer.Expect('variant_f0', 'Closed');
        Observer.Expect('variant_f1', 'Closed');
        Observer.Expect('variant_f2', '2');
        Observer.Expect('variant_f9', '2');
        Observer.Expect('variant_flags', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfEnum()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        K: Enum "LT OT Kind";
        V: Variant;
    begin
        Prepare(Row);
        K := K::Seventh;
        V := K;
        Helper.FormatsOf(Observer, 'variable', V);
        Row.Kind := Row.Kind::Extra;
        V := Row.Kind;
        Helper.FormatsOf(Observer, 'field', V);
        Row.Kind := Row.Kind::Nine;
        V := Row.Kind;
        Helper.FormatsOf(Observer, 'nocaption', V);
        Observer.Expect('variable_f0', 'Seventh Cap');
        Observer.Expect('variable_f1', 'Seventh Cap');
        Observer.Expect('variable_f2', '7');
        Observer.Expect('variable_f9', '7');
        Observer.Expect('variable_flags', 'Yes|No');
        Observer.Expect('field_f0', 'Extra Cap');
        Observer.Expect('field_f1', 'Extra Cap');
        Observer.Expect('field_f2', '82822');
        Observer.Expect('field_f9', '82822');
        Observer.Expect('field_flags', 'Yes|No');
        Observer.Expect('nocaption_f0', 'Nine');
        Observer.Expect('nocaption_f1', 'Nine');
        Observer.Expect('nocaption_f2', '9');
        Observer.Expect('nocaption_f9', '9');
        Observer.Expect('nocaption_flags', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfFieldRefValue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
        V: Variant;
    begin
        Prepare(Row);
        Row.Opt := Row.Opt::Closed;
        Row.Plain := Row.Plain::Closed;
        Row.Kind := Row.Kind::Seventh;
        RR.GetTable(Row);
        Observer.Observe('opt_direct', Format(RR.Field(2).Value));
        V := RR.Field(2).Value;
        Helper.FormatsOf(Observer, 'opt', V);
        Helper.FormatsOf(Observer, 'optparam', RR.Field(2).Value);
        V := RR.Field(4).Value;
        Helper.FormatsOf(Observer, 'plain', V);
        V := RR.Field(3).Value;
        Helper.FormatsOf(Observer, 'kind', V);
        Observer.Expect('opt_direct', 'Closed Cap');
        Observer.Expect('opt_f0', 'Closed Cap');
        Observer.Expect('opt_f1', 'Closed Cap');
        Observer.Expect('opt_f2', '2');
        Observer.Expect('opt_f9', '2');
        Observer.Expect('opt_flags', 'Yes|No');
        Observer.Expect('optparam_f0', 'Closed Cap');
        Observer.Expect('optparam_f1', 'Closed Cap');
        Observer.Expect('optparam_f2', '2');
        Observer.Expect('optparam_f9', '2');
        Observer.Expect('optparam_flags', 'Yes|No');
        Observer.Expect('plain_f0', 'Closed');
        Observer.Expect('plain_f1', 'Closed');
        Observer.Expect('plain_f2', '2');
        Observer.Expect('plain_f9', '2');
        Observer.Expect('plain_flags', 'Yes|No');
        Observer.Expect('kind_f0', 'Seventh Cap');
        Observer.Expect('kind_f1', 'Seventh Cap');
        Observer.Expect('kind_f2', '7');
        Observer.Expect('kind_f9', '7');
        Observer.Expect('kind_flags', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure Number_OptionField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        V: Variant;
    begin
        Prepare(Row);
        Row.Opt := Row.Opt::Closed;
        Observer.Observe('field_number', Format(Row.Opt, 0, '<Number>'));
        Observer.Observe('field_number5', Format(Row.Opt, 0, '<Number,5>'));
        Observer.Observe('field_number2', Format(Row.Opt, 0, '<Number,2>'));
        Observer.Observe('field_text', Format(Row.Opt, 0, '<Text>'));
        Observer.Observe('field_std2', Format(Row.Opt, 0, '<Standard Format,2>'));
        Observer.Observe('field_len5', '[' + Format(Row.Opt, 5) + ']');
        Observer.Observe('field_len1', '[' + Format(Row.Opt, 1) + ']');
        Observer.Observe('field_len5number', '[' + Format(Row.Opt, 5, '<Number>') + ']');
        Observer.Observe('field_len1number', '[' + Format(Row.Opt, 1, '<Number>') + ']');
        V := Row.Opt;
        Helper.NumbersOf(Observer, 'variant', V);
        Observer.Expect('field_number', '2');
        Observer.Expect('field_number5', '2    ');
        Observer.Expect('field_number2', '2 ');
        Observer.Expect('field_text', 'Closed Cap');
        Observer.Expect('field_std2', '2');
        Observer.Expect('field_len5', '[Close]');
        Observer.Expect('field_len1', '[C]');
        Observer.Expect('field_len5number', '[2    ]');
        Observer.Expect('field_len1number', '[2]');
        Observer.Expect('variant_number', '[2]');
        Observer.Expect('variant_number5', '[2    ]');
        Observer.Expect('variant_number2', '[2 ]');
        Observer.Expect('variant_text', '[Closed Cap]');
        Observer.Expect('variant_std2', '[2]');
        Observer.Expect('variant_len5', '[Close]');
        Observer.Expect('variant_len1', '[C]');
        Observer.Expect('variant_len5number', '[2    ]');
        Observer.Expect('variant_len1number', '[2]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_OptionBlankAndPlain()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
    begin
        Prepare(Row);
        Observer.Observe('blank_number', '[' + Format(Row.Opt, 0, '<Number>') + ']');
        Observer.Observe('blank_number5', '[' + Format(Row.Opt, 0, '<Number,5>') + ']');
        Row.Opt := Row.Opt::Open;
        Observer.Observe('open_number', Format(Row.Opt, 0, '<Number>'));
        Row.Plain := Row.Plain::Closed;
        Observer.Observe('plain_number', Format(Row.Plain, 0, '<Number>'));
        Observer.Observe('plain_number5', Format(Row.Plain, 0, '<Number,5>'));
        Observer.Observe('plain_text', Format(Row.Plain, 0, '<Text>'));
        Observer.Expect('blank_number', '[0]');
        Observer.Expect('blank_number5', '[0    ]');
        Observer.Expect('open_number', '1');
        Observer.Expect('plain_number', '2');
        Observer.Expect('plain_number5', '2    ');
        Observer.Expect('plain_text', 'Closed');
        Observer.Verify();
    end;

    [Test]
    procedure Number_OptionVariable()
    var
        Observer: Codeunit "Probe Observer";
        Opt: Option " ",Open,Closed;
    begin
        Opt := Opt::Closed;
        Observer.Observe('var_number', Format(Opt, 0, '<Number>'));
        Observer.Observe('var_number5', Format(Opt, 0, '<Number,5>'));
        Observer.Observe('var_text', Format(Opt, 0, '<Text>'));
        Helper.NumbersOf(Observer, 'variant', Opt);
        Observer.Expect('var_number', '2');
        Observer.Expect('var_number5', '2    ');
        Observer.Expect('var_text', 'Closed');
        Observer.Expect('variant_number', '[2]');
        Observer.Expect('variant_number5', '[2    ]');
        Observer.Expect('variant_number2', '[2 ]');
        Observer.Expect('variant_text', '[Closed]');
        Observer.Expect('variant_std2', '[2]');
        Observer.Expect('variant_len5', '[Close]');
        Observer.Expect('variant_len1', '[C]');
        Observer.Expect('variant_len5number', '[2    ]');
        Observer.Expect('variant_len1number', '[2]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_OptionFieldRefValue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
    begin
        Prepare(Row);
        Row.Opt := Row.Opt::Closed;
        RR.GetTable(Row);
        Observer.Observe('fr_number', Format(RR.Field(2).Value, 0, '<Number>'));
        Observer.Observe('fr_number5', Format(RR.Field(2).Value, 0, '<Number,5>'));
        Observer.Observe('fr_text', Format(RR.Field(2).Value, 0, '<Text>'));
        Helper.NumbersOf(Observer, 'frparam', RR.Field(2).Value);
        Observer.Expect('fr_number', '2');
        Observer.Expect('fr_number5', '2    ');
        Observer.Expect('fr_text', 'Closed Cap');
        Observer.Expect('frparam_number', '[2]');
        Observer.Expect('frparam_number5', '[2    ]');
        Observer.Expect('frparam_number2', '[2 ]');
        Observer.Expect('frparam_text', '[Closed Cap]');
        Observer.Expect('frparam_std2', '[2]');
        Observer.Expect('frparam_len5', '[Close]');
        Observer.Expect('frparam_len1', '[C]');
        Observer.Expect('frparam_len5number', '[2    ]');
        Observer.Expect('frparam_len1number', '[2]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_EnumVariable()
    var
        Observer: Codeunit "Probe Observer";
        K: Enum "LT OT Kind";
    begin
        K := K::Seventh;
        Observer.Observe('seventh_number', Format(K, 0, '<Number>'));
        Observer.Observe('seventh_number5', Format(K, 0, '<Number,5>'));
        Observer.Observe('seventh_number2', Format(K, 0, '<Number,2>'));
        Observer.Observe('seventh_text', Format(K, 0, '<Text>'));
        Observer.Observe('seventh_std2', Format(K, 0, '<Standard Format,2>'));
        Observer.Observe('seventh_len5number', '[' + Format(K, 5, '<Number>') + ']');
        Observer.Observe('seventh_len1number', '[' + Format(K, 1, '<Number>') + ']');
        K := K::First;
        Observer.Observe('first_number', Format(K, 0, '<Number>'));
        K := K::Nine;
        Observer.Observe('nine_number', Format(K, 0, '<Number>'));
        Observer.Observe('nine_text', Format(K, 0, '<Text>'));
        Helper.NumbersOf(Observer, 'variant', K);
        Observer.Expect('seventh_number', '7');
        Observer.Expect('seventh_number5', '7    ');
        Observer.Expect('seventh_number2', '7 ');
        Observer.Expect('seventh_text', 'Seventh Cap');
        Observer.Expect('seventh_std2', '7');
        Observer.Expect('seventh_len5number', '[7    ]');
        Observer.Expect('seventh_len1number', '[7]');
        Observer.Expect('first_number', '0');
        Observer.Expect('nine_number', '9');
        Observer.Expect('nine_text', 'Nine');
        Observer.Expect('variant_number', '[9]');
        Observer.Expect('variant_number5', '[9    ]');
        Observer.Expect('variant_number2', '[9 ]');
        Observer.Expect('variant_text', '[Nine]');
        Observer.Expect('variant_std2', '[9]');
        Observer.Expect('variant_len5', '[Nine ]');
        Observer.Expect('variant_len1', '[N]');
        Observer.Expect('variant_len5number', '[9    ]');
        Observer.Expect('variant_len1number', '[9]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_EnumExtensionValue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        K: Enum "LT OT Kind";
        RR: RecordRef;
    begin
        K := K::Extra;
        Observer.Observe('var_number', Format(K, 0, '<Number>'));
        Observer.Observe('var_number5', Format(K, 0, '<Number,5>'));
        Observer.Observe('var_text', Format(K, 0, '<Text>'));
        Prepare(Row);
        Row.Kind := Row.Kind::Extra;
        Observer.Observe('field_number', Format(Row.Kind, 0, '<Number>'));
        Observer.Observe('field_number5', Format(Row.Kind, 0, '<Number,5>'));
        RR.GetTable(Row);
        Observer.Observe('fr_number', Format(RR.Field(3).Value, 0, '<Number>'));
        Observer.Observe('fr_text', Format(RR.Field(3).Value, 0, '<Text>'));
        Helper.NumbersOf(Observer, 'frparam', RR.Field(3).Value);
        Observer.Expect('var_number', '82822');
        Observer.Expect('var_number5', '82822');
        Observer.Expect('var_text', 'Extra Cap');
        Observer.Expect('field_number', '82822');
        Observer.Expect('field_number5', '82822');
        Observer.Expect('fr_number', '82822');
        Observer.Expect('fr_text', 'Extra Cap');
        Observer.Expect('frparam_number', '[82822]');
        Observer.Expect('frparam_number5', '[82822]');
        Observer.Expect('frparam_number2', '[82]');
        Observer.Expect('frparam_text', '[Extra Cap]');
        Observer.Expect('frparam_std2', '[82822]');
        Observer.Expect('frparam_len5', '[Extra]');
        Observer.Expect('frparam_len1', '[E]');
        Observer.Expect('frparam_len5number', '[82822]');
        Observer.Expect('frparam_len1number', '[8]');
        Observer.Verify();
    end;
}

codeunit 82826 "LT OT Validate Tests"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT OT Helper";

    local procedure Prepare(var Row: Record "LT OT Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row.K := 1;
        Row.Insert();
    end;

    local procedure ValidateText(var Observer: Codeunit "Probe Observer"; Name: Text; var FR: FieldRef; Value: Text)
    begin
        if Helper.TryValidateText(FR, Value) then
            Observer.Observe(Name, 'ok|' + Format(FR.Value) + '|' + Format(FR.Value, 0, 2))
        else
            Observer.ObserveError(Name);
    end;

    local procedure AssignText(var Observer: Codeunit "Probe Observer"; Name: Text; var FR: FieldRef; Value: Text)
    begin
        if Helper.TryAssignText(FR, Value) then
            Observer.Observe(Name, 'ok|' + Format(FR.Value) + '|' + Format(FR.Value, 0, 2))
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure ValidateText_OptionField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Prepare(Row);
        RR.GetTable(Row);
        FR := RR.Field(2);
        ValidateText(Observer, 'name', FR, 'Closed');
        ValidateText(Observer, 'caption', FR, 'Open Cap');
        ValidateText(Observer, 'ordinal', FR, '2');
        ValidateText(Observer, 'lowercase_name', FR, 'closed');
        ValidateText(Observer, 'lowercase_caption', FR, 'closed cap');
        ValidateText(Observer, 'unknown', FR, 'Nonsense');
        ValidateText(Observer, 'blank', FR, '');
        ValidateText(Observer, 'space', FR, ' ');
        ValidateText(Observer, 'out_of_range', FR, '99');
        ValidateText(Observer, 'negative', FR, '-1');
#if BC28PLUS
        Observer.Expect('name|text', 'The value "Closed" can''t be evaluated into type Option.');
#else
        Observer.Expect('name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('name|code', 'Evaluate:Format');
#else
        Observer.Expect('name|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('caption|text', 'The value "Open Cap" can''t be evaluated into type Option.');
#else
        Observer.Expect('caption|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('caption|code', 'Evaluate:Format');
#else
        Observer.Expect('caption|code', 'NotSupportedType');
#endif
        Observer.Expect('ordinal', 'ok|Closed Cap|2');
#if BC28PLUS
        Observer.Expect('lowercase_name|text', 'The value "closed" can''t be evaluated into type Option.');
#else
        Observer.Expect('lowercase_name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('lowercase_name|code', 'Evaluate:Format');
#else
        Observer.Expect('lowercase_name|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('lowercase_caption|text', 'The value "closed cap" can''t be evaluated into type Option.');
#else
        Observer.Expect('lowercase_caption|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('lowercase_caption|code', 'Evaluate:Format');
#else
        Observer.Expect('lowercase_caption|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('unknown|text', 'The value "Nonsense" can''t be evaluated into type Option.');
#else
        Observer.Expect('unknown|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('unknown|code', 'Evaluate:Format');
#else
        Observer.Expect('unknown|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('blank|text', 'The value "" can''t be evaluated into type Option.');
#else
        Observer.Expect('blank|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('blank|code', 'Evaluate:Format');
#else
        Observer.Expect('blank|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('space|text', 'The value " " can''t be evaluated into type Option.');
#else
        Observer.Expect('space|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('space|code', 'Evaluate:Format');
#else
        Observer.Expect('space|code', 'NotSupportedType');
#endif
        Observer.Expect('out_of_range', 'ok|99|99');
        Observer.Expect('negative', 'ok|-1|-1');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_OptionFieldNoCaption()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Prepare(Row);
        RR.GetTable(Row);
        FR := RR.Field(4);
        ValidateText(Observer, 'name', FR, 'Closed');
        ValidateText(Observer, 'ordinal', FR, '1');
        ValidateText(Observer, 'unknown', FR, 'Nonsense');
        ValidateText(Observer, 'blank', FR, '');
#if BC28PLUS
        Observer.Expect('name|text', 'The value "Closed" can''t be evaluated into type Option.');
#else
        Observer.Expect('name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('name|code', 'Evaluate:Format');
#else
        Observer.Expect('name|code', 'NotSupportedType');
#endif
        Observer.Expect('ordinal', 'ok|Open|1');
#if BC28PLUS
        Observer.Expect('unknown|text', 'The value "Nonsense" can''t be evaluated into type Option.');
#else
        Observer.Expect('unknown|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('unknown|code', 'Evaluate:Format');
#else
        Observer.Expect('unknown|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('blank|text', 'The value "" can''t be evaluated into type Option.');
#else
        Observer.Expect('blank|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('blank|code', 'Evaluate:Format');
#else
        Observer.Expect('blank|code', 'NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EnumField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Prepare(Row);
        RR.GetTable(Row);
        FR := RR.Field(3);
        ValidateText(Observer, 'name', FR, 'Seventh');
        ValidateText(Observer, 'caption', FR, 'Extra Cap');
        ValidateText(Observer, 'ordinal', FR, '7');
        ValidateText(Observer, 'extension_name', FR, 'Extra');
        ValidateText(Observer, 'unknown', FR, 'Nonsense');
        ValidateText(Observer, 'blank', FR, '');
#if BC28PLUS
        Observer.Expect('name|text', 'The value "Seventh" can''t be evaluated into type Option.');
#else
        Observer.Expect('name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('name|code', 'Evaluate:Format');
#else
        Observer.Expect('name|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('caption|text', 'The value "Extra Cap" can''t be evaluated into type Option.');
#else
        Observer.Expect('caption|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('caption|code', 'Evaluate:Format');
#else
        Observer.Expect('caption|code', 'NotSupportedType');
#endif
        Observer.Expect('ordinal', 'ok|Seventh Cap|7');
#if BC28PLUS
        Observer.Expect('extension_name|text', 'The value "Extra" can''t be evaluated into type Option.');
#else
        Observer.Expect('extension_name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('extension_name|code', 'Evaluate:Format');
#else
        Observer.Expect('extension_name|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('unknown|text', 'The value "Nonsense" can''t be evaluated into type Option.');
#else
        Observer.Expect('unknown|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('unknown|code', 'Evaluate:Format');
#else
        Observer.Expect('unknown|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('blank|text', 'The value "" can''t be evaluated into type Option.');
#else
        Observer.Expect('blank|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('blank|code', 'Evaluate:Format');
#else
        Observer.Expect('blank|code', 'NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AssignText_OptionAndEnumField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Prepare(Row);
        RR.GetTable(Row);
        FR := RR.Field(2);
        AssignText(Observer, 'opt_name', FR, 'Closed');
        AssignText(Observer, 'opt_caption', FR, 'Open Cap');
        AssignText(Observer, 'opt_ordinal', FR, '2');
        AssignText(Observer, 'opt_unknown', FR, 'Nonsense');
        FR := RR.Field(3);
        AssignText(Observer, 'enum_name', FR, 'Seventh');
        AssignText(Observer, 'enum_caption', FR, 'Extra Cap');
        AssignText(Observer, 'enum_unknown', FR, 'Nonsense');
#if BC28PLUS
        Observer.Expect('opt_name|text', 'The value "Closed" can''t be evaluated into type Option.');
#else
        Observer.Expect('opt_name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('opt_name|code', 'Evaluate:Format');
#else
        Observer.Expect('opt_name|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('opt_caption|text', 'The value "Open Cap" can''t be evaluated into type Option.');
#else
        Observer.Expect('opt_caption|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('opt_caption|code', 'Evaluate:Format');
#else
        Observer.Expect('opt_caption|code', 'NotSupportedType');
#endif
        Observer.Expect('opt_ordinal', 'ok|Closed Cap|2');
#if BC28PLUS
        Observer.Expect('opt_unknown|text', 'The value "Nonsense" can''t be evaluated into type Option.');
#else
        Observer.Expect('opt_unknown|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('opt_unknown|code', 'Evaluate:Format');
#else
        Observer.Expect('opt_unknown|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('enum_name|text', 'The value "Seventh" can''t be evaluated into type Option.');
#else
        Observer.Expect('enum_name|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('enum_name|code', 'Evaluate:Format');
#else
        Observer.Expect('enum_name|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('enum_caption|text', 'The value "Extra Cap" can''t be evaluated into type Option.');
#else
        Observer.Expect('enum_caption|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('enum_caption|code', 'Evaluate:Format');
#else
        Observer.Expect('enum_caption|code', 'NotSupportedType');
#endif
#if BC28PLUS
        Observer.Expect('enum_unknown|text', 'The value "Nonsense" can''t be evaluated into type Option.');
#else
        Observer.Expect('enum_unknown|text', 'The type NavOption is unknown.');
#endif
#if BC28PLUS
        Observer.Expect('enum_unknown|code', 'Evaluate:Format');
#else
        Observer.Expect('enum_unknown|code', 'NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValidateInteger_OptionField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Prepare(Row);
        RR.GetTable(Row);
        FR := RR.Field(2);
        if Helper.TryValidateInt(FR, 2) then
            Observer.Observe('two', 'ok|' + Format(FR.Value))
        else
            Observer.ObserveError('two');
        if Helper.TryValidateInt(FR, 99) then
            Observer.Observe('ninety_nine', 'ok|' + Format(FR.Value))
        else
            Observer.ObserveError('ninety_nine');
        FR.Value := 2;
        Observer.Observe('assigned_two', Format(FR.Value) + '|' + Format(FR.Value, 0, 2));
        Observer.Expect('two', 'ok|Closed Cap');
        Observer.Expect('ninety_nine', 'ok|99');
        Observer.Expect('assigned_two', 'Closed Cap|2');
        Observer.Verify();
    end;
}

codeunit 82827 "LT OT Filter Tests"
{
    Subtype = Test;

    var
        Helper: Codeunit "LT OT Helper";

    local procedure Prepare(var Row: Record "LT OT Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row.K := 1;
        Row.Opt := Row.Opt::" ";
        Row.Plain := Row.Plain::" ";
        Row.Kind := Row.Kind::First;
        Row.Insert();
        Row.K := 2;
        Row.Opt := Row.Opt::Open;
        Row.Plain := Row.Plain::Open;
        Row.Kind := Row.Kind::Seventh;
        Row.Insert();
        Row.K := 3;
        Row.Opt := Row.Opt::Closed;
        Row.Plain := Row.Plain::Closed;
        Row.Kind := Row.Kind::Extra;
        Row.Insert();
    end;

    local procedure FilterRecord(var Observer: Codeunit "Probe Observer"; Name: Text; FieldNo: Integer; Value: Text)
    var
        Row: Record "LT OT Row";
    begin
        if Helper.TryFilterRecord(Row, FieldNo, Value) then
            Observer.Observe(Name, 'ok|count=' + Format(Row.Count()) + '|filter=' + Row.GetFilters())
        else
            Observer.ObserveError(Name);
    end;

    local procedure FilterFieldRef(var Observer: Codeunit "Probe Observer"; Name: Text; FieldNo: Integer; Value: Text)
    var
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"LT OT Row");
        FR := RR.Field(FieldNo);
        if Helper.TryFilterFieldRef(FR, Value) then
            Observer.Observe(Name, 'ok|count=' + Format(RR.Count()) + '|filter=' + FR.GetFilter())
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure FilterRecord_OptionBlankFirstMember()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
    begin
        Prepare(Row);
        FilterRecord(Observer, 'caption', 2, 'Closed Cap');
        FilterRecord(Observer, 'open_caption', 2, 'Open Cap');
        FilterRecord(Observer, 'name', 2, 'Closed');
        FilterRecord(Observer, 'ordinal', 2, '2');
        FilterRecord(Observer, 'lowercase_caption', 2, 'closed cap');
        FilterRecord(Observer, 'caption_or_caption', 2, 'Open Cap|Closed Cap');
        FilterRecord(Observer, 'caption_range', 2, 'Open Cap..Closed Cap');
        FilterRecord(Observer, 'name_or_caption', 2, 'Open|Closed Cap');
        FilterRecord(Observer, 'not_caption', 2, '<>Closed Cap');
        FilterRecord(Observer, 'unknown', 2, 'Nonsense');
        FilterRecord(Observer, 'blank', 2, '');
        Observer.Expect('caption', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('open_caption', 'ok|count=1|filter=Opt: Open Cap');
        Observer.Expect('name', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('ordinal', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('lowercase_caption', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('caption_or_caption', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('caption_range', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('name_or_caption', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('not_caption', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('unknown|text', 'The filter "Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('unknown|code', 'Filter:CSide');
        Observer.Expect('blank', 'ok|count=3|filter=');
        Observer.Verify();
    end;

    [Test]
    procedure FilterRecord_OptionNoOptionCaptionAndEnum()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
    begin
        Prepare(Row);
        FilterRecord(Observer, 'plain_name', 4, 'Closed');
        FilterRecord(Observer, 'plain_ordinal', 4, '2');
        FilterRecord(Observer, 'plain_unknown', 4, 'Closed Cap');
        FilterRecord(Observer, 'enum_name', 3, 'Seventh');
        FilterRecord(Observer, 'enum_caption', 3, 'Seventh Cap');
        FilterRecord(Observer, 'enum_ordinal', 3, '7');
        FilterRecord(Observer, 'enum_extension_caption', 3, 'Extra Cap');
        Observer.Expect('plain_name', 'ok|count=1|filter=Plain: Closed');
        Observer.Expect('plain_ordinal', 'ok|count=1|filter=Plain: Closed');
        Observer.Expect('plain_unknown|text', 'The filter "Closed Cap" is not valid for the Plain field on the LT OT Row table. ''Closed Cap'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('plain_unknown|code', 'Filter:CSide');
        Observer.Expect('enum_name', 'ok|count=1|filter=Kind: Seventh Cap');
        Observer.Expect('enum_caption', 'ok|count=1|filter=Kind: Seventh Cap');
        Observer.Expect('enum_ordinal', 'ok|count=1|filter=Kind: Seventh Cap');
        Observer.Expect('enum_extension_caption', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Verify();
    end;

    [Test]
    procedure FilterFieldRef_OptionAndEnum()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
    begin
        Prepare(Row);
        FilterFieldRef(Observer, 'opt_caption', 2, 'Closed Cap');
        FilterFieldRef(Observer, 'opt_name', 2, 'Closed');
        FilterFieldRef(Observer, 'opt_ordinal', 2, '2');
        FilterFieldRef(Observer, 'opt_unknown', 2, 'Nonsense');
        FilterFieldRef(Observer, 'plain_name', 4, 'Closed');
        FilterFieldRef(Observer, 'enum_caption', 3, 'Seventh Cap');
        Observer.Expect('opt_caption', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('opt_name', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('opt_ordinal', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('opt_unknown|text', 'The filter "Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('opt_unknown|code', 'Filter:CSide');
        Observer.Expect('plain_name', 'ok|count=1|filter=Closed');
        Observer.Expect('enum_caption', 'ok|count=1|filter=Seventh Cap');
        Observer.Verify();
    end;
}
