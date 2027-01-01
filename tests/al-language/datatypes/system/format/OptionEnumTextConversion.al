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
// Added for al-runner issue 10765:
//   - `<Number>` strings with a length, a second element or literal text, on negative ordinals and on a FieldRef value;
//   - a Variant of an Option field assigned, passed to a local procedure and passed to a codeunit, in every format, languages 1033, 1030, 1031;
//   - FieldRef.Validate(Text) and FieldRef.Value := Text of every member name and caption, exact and in other case, on Option fields with and
//     without OptionCaption, with and without a blank first member, and on an Enum field; two of them also under language 1031;
//   - SetFilter by caption, other case and name with caption in every filter form on Option fields and an Enum field, and by a text that
//     names no member. The tests of this list were measured on BC 27.5 and 28.5; 29.0 is covered by the CI of this repository.
//     They are full matrices, so some caption forms on the Option field are also in `FilterRecord_OptionBlankFirstMember`.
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
        field(5; Size; Option)
        {
            OptionMembers = Small,Medium,Large;
            OptionCaption = 'Small Cap,Medium Cap,Large Cap';
        }
        field(6; Bare; Option)
        {
            OptionMembers = Alpha,Beta,Gamma;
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

    procedure AllFormats(V: Variant): Text
    begin
        exit(Format(V) + '|' + Format(V, 0, 0) + '|' + Format(V, 0, 1) + '|' + Format(V, 0, 2) + '|' + Format(V, 0, 9) + '|' + Format(V, 0, '<Number>') + '|' + Format(V, 0, '<Number,5>')
            + '|' + Format(V, 0, '<Number,2>') + '|' + Format(V, 0, '<Text>') + '|' + Format(V, 0, '<Standard Format,2>') + '|' + Format(V, 5) + '|' + Format(V, 1) + '|' + Format(V, 5, 0)
            + '|' + Format(V, 5, '<Number>') + '|' + Format(V, 1, '<Number>'));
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
            5:
                Row.SetFilter(Size, Value);
            6:
                Row.SetFilter(Bare, Value);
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

    local procedure Initialize()
    var
        Row: Record "LT OT Row";
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
    end;

    local procedure Strings(var Observer: Codeunit "Probe Observer"; Tag: Text; V: Variant)
    begin
        OneString(Observer, Tag, V, 0, '<Number>');
        OneString(Observer, Tag, V, 0, '<Number,5>');
        OneString(Observer, Tag, V, 0, '<Number,1>');
        OneString(Observer, Tag, V, 0, '<Number,2>');
        OneString(Observer, Tag, V, 0, '<Number,10>');
        OneString(Observer, Tag, V, 0, '<Number,0>');
        OneString(Observer, Tag, V, 0, 'x<Number>');
        OneString(Observer, Tag, V, 0, '<Number>x');
        OneString(Observer, Tag, V, 0, '<Number> <Number,3>|');
        OneString(Observer, Tag, V, 0, '<Number><Number>');
        OneString(Observer, Tag, V, 5, '<Number>');
        OneString(Observer, Tag, V, 1, '<Number>');
        OneString(Observer, Tag, V, -5, '<Number>');
        OneString(Observer, Tag, V, -1, '<Number>');
        OneString(Observer, Tag, V, 3, '<Number,5>');
        OneString(Observer, Tag, V, 7, '<Number,5>');
        OneString(Observer, Tag, V, 3, 'x<Number>');
    end;

    local procedure OneString(var Observer: Codeunit "Probe Observer"; Tag: Text; V: Variant; Length: Integer; FormatString: Text)
    var
        Name: Text;
        Result: Text;
    begin
        Name := Tag + ' ' + Format(Length) + ' ' + FormatString;
        if TryString(V, Length, FormatString, Result) then
            Observer.Observe(Name, '[' + Result + ']')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryString(V: Variant; Length: Integer; FormatString: Text; var Result: Text)
    begin
        Result := Format(V, Length, FormatString);
    end;

    // The Variant as a parameter of a local procedure of the same codeunit.
    local procedure LocalFormats(V: Variant): Text
    begin
        exit(Format(V) + '|' + Format(V, 0, 0) + '|' + Format(V, 0, 1) + '|' + Format(V, 0, 2) + '|' + Format(V, 0, 9) + '|' + Format(V, 0, '<Number>') + '|' + Format(V, 0, '<Number,5>')
            + '|' + Format(V, 0, '<Number,2>') + '|' + Format(V, 0, '<Text>') + '|' + Format(V, 0, '<Standard Format,2>') + '|' + Format(V, 5) + '|' + Format(V, 1) + '|' + Format(V, 5, 0)
            + '|' + Format(V, 5, '<Number>') + '|' + Format(V, 1, '<Number>'));
    end;

    local procedure ThreePlaces(var Observer: Codeunit "Probe Observer"; Tag: Text; var Row: Record "LT OT Row")
    var
        V: Variant;
    begin
        V := Row.Opt;
        Observer.Observe(Tag + ' Opt assigned', LocalFormats(V));
        Observer.Observe(Tag + ' Opt local parameter', LocalFormats(Row.Opt));
        Observer.Observe(Tag + ' Opt codeunit parameter', Helper.AllFormats(Row.Opt));
        Observer.Observe(Tag + ' Plain local parameter', LocalFormats(Row.Plain));
        Observer.Observe(Tag + ' Plain codeunit parameter', Helper.AllFormats(Row.Plain));
        Observer.Observe(Tag + ' Size local parameter', LocalFormats(Row.Size));
        Observer.Observe(Tag + ' Size codeunit parameter', Helper.AllFormats(Row.Size));
    end;

    [Test]
    procedure Number_EveryString_Option()
    // CLAIM: Format of an Option field and variable with every `<Number>` string and length.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        O: Option Zero,One;
    begin
        Initialize();
        Row.Opt := Row.Opt::Closed;
        Strings(Observer, 'field', Row.Opt);
        O := O::One;
        Strings(Observer, 'variable', O);
        Observer.Expect('field 0 <Number>', '[2]');
        Observer.Expect('field 0 <Number,5>', '[2    ]');
        Observer.Expect('field 0 <Number,1>', '[2]');
        Observer.Expect('field 0 <Number,2>', '[2 ]');
        Observer.Expect('field 0 <Number,10>', '[2         ]');
        Observer.Expect('field 0 <Number,0>', '[2]');
        Observer.Expect('field 0 x<Number>', '[x2]');
        Observer.Expect('field 0 <Number>x', '[2x]');
        Observer.Expect('field 0 <Number> <Number,3>|', '[2 2  |]');
        Observer.Expect('field 0 <Number><Number>', '[22]');
        Observer.Expect('field 5 <Number>', '[2    ]');
        Observer.Expect('field 1 <Number>', '[2]');
        Observer.Expect('field -5 <Number>', '[2]');
        Observer.Expect('field -1 <Number>', '[2]');
        Observer.Expect('field 3 <Number,5>', '[2  ]');
        Observer.Expect('field 7 <Number,5>', '[2      ]');
        Observer.Expect('field 3 x<Number>', '[x2 ]');
        Observer.Expect('variable 0 <Number>', '[1]');
        Observer.Expect('variable 0 <Number,5>', '[1    ]');
        Observer.Expect('variable 0 <Number,1>', '[1]');
        Observer.Expect('variable 0 <Number,2>', '[1 ]');
        Observer.Expect('variable 0 <Number,10>', '[1         ]');
        Observer.Expect('variable 0 <Number,0>', '[1]');
        Observer.Expect('variable 0 x<Number>', '[x1]');
        Observer.Expect('variable 0 <Number>x', '[1x]');
        Observer.Expect('variable 0 <Number> <Number,3>|', '[1 1  |]');
        Observer.Expect('variable 0 <Number><Number>', '[11]');
        Observer.Expect('variable 5 <Number>', '[1    ]');
        Observer.Expect('variable 1 <Number>', '[1]');
        Observer.Expect('variable -5 <Number>', '[1]');
        Observer.Expect('variable -1 <Number>', '[1]');
        Observer.Expect('variable 3 <Number,5>', '[1  ]');
        Observer.Expect('variable 7 <Number,5>', '[1      ]');
        Observer.Expect('variable 3 x<Number>', '[x1 ]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_EveryString_NegativeOption()
    // CLAIM: Format of a negative Option value with every `<Number>` string and length.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        O: Option Zero,One;
    begin
        Initialize();
        Row.Opt := -1;
        Strings(Observer, 'field', Row.Opt);
        O := -12345;
        Strings(Observer, 'variable', O);
        Observer.Observe('direct', '[' + Format(O, 0, '<Number>') + ']');
        Observer.Observe('direct 2', '[' + Format(O, 0, '<Number,2>') + ']');
        Observer.Expect('field 0 <Number>', '[-1]');
        Observer.Expect('field 0 <Number,5>', '[-1   ]');
        Observer.Expect('field 0 <Number,1>', '[-]');
        Observer.Expect('field 0 <Number,2>', '[-1]');
        Observer.Expect('field 0 <Number,10>', '[-1        ]');
        Observer.Expect('field 0 <Number,0>', '[-1]');
        Observer.Expect('field 0 x<Number>', '[x-1]');
        Observer.Expect('field 0 <Number>x', '[-1x]');
        Observer.Expect('field 0 <Number> <Number,3>|', '[-1 -1 |]');
        Observer.Expect('field 0 <Number><Number>', '[-1-1]');
        Observer.Expect('field 5 <Number>', '[-1   ]');
        Observer.Expect('field 1 <Number>', '[-]');
        Observer.Expect('field -5 <Number>', '[-1]');
        Observer.Expect('field -1 <Number>', '[-]');
        Observer.Expect('field 3 <Number,5>', '[-1 ]');
        Observer.Expect('field 7 <Number,5>', '[-1     ]');
        Observer.Expect('field 3 x<Number>', '[x-1]');
        Observer.Expect('variable 0 <Number>', '[-12345]');
        Observer.Expect('variable 0 <Number,5>', '[-1234]');
        Observer.Expect('variable 0 <Number,1>', '[-]');
        Observer.Expect('variable 0 <Number,2>', '[-1]');
        Observer.Expect('variable 0 <Number,10>', '[-12345    ]');
        Observer.Expect('variable 0 <Number,0>', '[-12345]');
        Observer.Expect('variable 0 x<Number>', '[x-12345]');
        Observer.Expect('variable 0 <Number>x', '[-12345x]');
        Observer.Expect('variable 0 <Number> <Number,3>|', '[-12345 -12|]');
        Observer.Expect('variable 0 <Number><Number>', '[-12345-12345]');
        Observer.Expect('variable 5 <Number>', '[-1234]');
        Observer.Expect('variable 1 <Number>', '[-]');
        Observer.Expect('variable -5 <Number>', '[-1234]');
        Observer.Expect('variable -1 <Number>', '[-]');
        Observer.Expect('variable 3 <Number,5>', '[-12]');
        Observer.Expect('variable 7 <Number,5>', '[-1234  ]');
        Observer.Expect('variable 3 x<Number>', '[x-1]');
        Observer.Expect('direct', '[-12345]');
        Observer.Expect('direct 2', '[-1]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_EveryString_Enum()
    // CLAIM: Format of an Enum value with every `<Number>` string and length.
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT OT Kind";
    begin
        Initialize();
        E := E::Extra;
        Strings(Observer, 'enum', E);
        Observer.Expect('enum 0 <Number>', '[82822]');
        Observer.Expect('enum 0 <Number,5>', '[82822]');
        Observer.Expect('enum 0 <Number,1>', '[8]');
        Observer.Expect('enum 0 <Number,2>', '[82]');
        Observer.Expect('enum 0 <Number,10>', '[82822     ]');
        Observer.Expect('enum 0 <Number,0>', '[82822]');
        Observer.Expect('enum 0 x<Number>', '[x82822]');
        Observer.Expect('enum 0 <Number>x', '[82822x]');
        Observer.Expect('enum 0 <Number> <Number,3>|', '[82822 828|]');
        Observer.Expect('enum 0 <Number><Number>', '[8282282822]');
        Observer.Expect('enum 5 <Number>', '[82822]');
        Observer.Expect('enum 1 <Number>', '[8]');
        Observer.Expect('enum -5 <Number>', '[82822]');
        Observer.Expect('enum -1 <Number>', '[8]');
        Observer.Expect('enum 3 <Number,5>', '[828]');
        Observer.Expect('enum 7 <Number,5>', '[82822  ]');
        Observer.Expect('enum 3 x<Number>', '[x82]');
        Observer.Verify();
    end;

    [Test]
    procedure Number_NegativeOption_FieldRefValue()
    // CLAIM: Format of a FieldRef value that holds a negative ordinal, with `<Number>` strings.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        RR: RecordRef;
    begin
        Initialize();
        Row.Opt := -1;
        RR.GetTable(Row);
        Strings(Observer, 'fieldref', RR.Field(2).Value);
        Observer.Expect('fieldref 0 <Number>', '[-1]');
        Observer.Expect('fieldref 0 <Number,5>', '[-1   ]');
        Observer.Expect('fieldref 0 <Number,1>', '[-]');
        Observer.Expect('fieldref 0 <Number,2>', '[-1]');
        Observer.Expect('fieldref 0 <Number,10>', '[-1        ]');
        Observer.Expect('fieldref 0 <Number,0>', '[-1]');
        Observer.Expect('fieldref 0 x<Number>', '[x-1]');
        Observer.Expect('fieldref 0 <Number>x', '[-1x]');
        Observer.Expect('fieldref 0 <Number> <Number,3>|', '[-1 -1 |]');
        Observer.Expect('fieldref 0 <Number><Number>', '[-1-1]');
        Observer.Expect('fieldref 5 <Number>', '[-1   ]');
        Observer.Expect('fieldref 1 <Number>', '[-]');
        Observer.Expect('fieldref -5 <Number>', '[-1]');
        Observer.Expect('fieldref -1 <Number>', '[-]');
        Observer.Expect('fieldref 3 <Number,5>', '[-1 ]');
        Observer.Expect('fieldref 7 <Number,5>', '[-1     ]');
        Observer.Expect('fieldref 3 x<Number>', '[x-1]');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfOptionField_Places_Language1033()
    // CLAIM: a Variant of an Option field formats the same after an assignment, in a local and in a codeunit parameter, in an English session.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        Old: Integer;
    begin
        Initialize();
        Row.Opt := Row.Opt::Closed;
        Row.Plain := Row.Plain::Closed;
        Row.Size := Row.Size::Large;
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        ThreePlaces(Observer, 'member', Row);
        Row.Opt := 0;
        Row.Plain := 0;
        Row.Size := 0;
        ThreePlaces(Observer, 'first', Row);
        GlobalLanguage(Old);
        Observer.Expect('member Opt assigned', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Opt local parameter', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Opt codeunit parameter', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Plain local parameter', 'Closed|Closed|Closed|2|2|2|2    |2 |Closed|2|Close|C|Close|2    |2');
        Observer.Expect('member Plain codeunit parameter', 'Closed|Closed|Closed|2|2|2|2    |2 |Closed|2|Close|C|Close|2    |2');
        Observer.Expect('member Size local parameter', 'Large Cap|Large Cap|Large Cap|2|2|2|2    |2 |Large Cap|2|Large|L|Large|2    |2');
        Observer.Expect('member Size codeunit parameter', 'Large Cap|Large Cap|Large Cap|2|2|2|2    |2 |Large Cap|2|Large|L|Large|2    |2');
        Observer.Expect('first Opt assigned', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Opt local parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Opt codeunit parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Plain local parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Plain codeunit parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Size local parameter', 'Small Cap|Small Cap|Small Cap|0|0|0|0    |0 |Small Cap|0|Small|S|Small|0    |0');
        Observer.Expect('first Size codeunit parameter', 'Small Cap|Small Cap|Small Cap|0|0|0|0    |0 |Small Cap|0|Small|S|Small|0    |0');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfOptionField_Places_Language1030()
    // CLAIM: a Variant of an Option field formats the same after an assignment, in a local and in a codeunit parameter, in a Danish session.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        Old: Integer;
    begin
        Initialize();
        Row.Opt := Row.Opt::Closed;
        Row.Plain := Row.Plain::Closed;
        Row.Size := Row.Size::Large;
        Old := GlobalLanguage();
        GlobalLanguage(1030);
        ThreePlaces(Observer, 'member', Row);
        Row.Opt := 0;
        Row.Plain := 0;
        Row.Size := 0;
        ThreePlaces(Observer, 'first', Row);
        GlobalLanguage(Old);
        Observer.Expect('member Opt assigned', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Opt local parameter', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Opt codeunit parameter', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Plain local parameter', 'Closed|Closed|Closed|2|2|2|2    |2 |Closed|2|Close|C|Close|2    |2');
        Observer.Expect('member Plain codeunit parameter', 'Closed|Closed|Closed|2|2|2|2    |2 |Closed|2|Close|C|Close|2    |2');
        Observer.Expect('member Size local parameter', 'Large Cap|Large Cap|Large Cap|2|2|2|2    |2 |Large Cap|2|Large|L|Large|2    |2');
        Observer.Expect('member Size codeunit parameter', 'Large Cap|Large Cap|Large Cap|2|2|2|2    |2 |Large Cap|2|Large|L|Large|2    |2');
        Observer.Expect('first Opt assigned', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Opt local parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Opt codeunit parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Plain local parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Plain codeunit parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Size local parameter', 'Small Cap|Small Cap|Small Cap|0|0|0|0    |0 |Small Cap|0|Small|S|Small|0    |0');
        Observer.Expect('first Size codeunit parameter', 'Small Cap|Small Cap|Small Cap|0|0|0|0    |0 |Small Cap|0|Small|S|Small|0    |0');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfOptionField_Places_Language1031()
    // CLAIM: a Variant of an Option field formats the same after an assignment, in a local and in a codeunit parameter, in a German session.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT OT Row";
        Old: Integer;
    begin
        Initialize();
        Row.Opt := Row.Opt::Closed;
        Row.Plain := Row.Plain::Closed;
        Row.Size := Row.Size::Large;
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        ThreePlaces(Observer, 'member', Row);
        Row.Opt := 0;
        Row.Plain := 0;
        Row.Size := 0;
        ThreePlaces(Observer, 'first', Row);
        GlobalLanguage(Old);
        Observer.Expect('member Opt assigned', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Opt local parameter', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Opt codeunit parameter', 'Closed Cap|Closed Cap|Closed Cap|2|2|2|2    |2 |Closed Cap|2|Close|C|Close|2    |2');
        Observer.Expect('member Plain local parameter', 'Closed|Closed|Closed|2|2|2|2    |2 |Closed|2|Close|C|Close|2    |2');
        Observer.Expect('member Plain codeunit parameter', 'Closed|Closed|Closed|2|2|2|2    |2 |Closed|2|Close|C|Close|2    |2');
        Observer.Expect('member Size local parameter', 'Large Cap|Large Cap|Large Cap|2|2|2|2    |2 |Large Cap|2|Large|L|Large|2    |2');
        Observer.Expect('member Size codeunit parameter', 'Large Cap|Large Cap|Large Cap|2|2|2|2    |2 |Large Cap|2|Large|L|Large|2    |2');
        Observer.Expect('first Opt assigned', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Opt local parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Opt codeunit parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Plain local parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Plain codeunit parameter', ' | | |0|0|0|0    |0 | |0|     | |     |0    |0');
        Observer.Expect('first Size local parameter', 'Small Cap|Small Cap|Small Cap|0|0|0|0    |0 |Small Cap|0|Small|S|Small|0    |0');
        Observer.Expect('first Size codeunit parameter', 'Small Cap|Small Cap|Small Cap|0|0|0|0    |0 |Small Cap|0|Small|S|Small|0    |0');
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

    local procedure Initialize()
    var
        Row: Record "LT OT Row";
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
    end;

    local procedure EveryText(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; Assign: Boolean)
    var
        Row: Record "LT OT Row";
        RR: RecordRef;
        FR: FieldRef;
        Values: List of [Text];
        Value: Text;
        Unknown: Text;
        Result: Text;
        i: Integer;
    begin
        Prepare(Row);
        RR.GetTable(Row);
        FR := RR.Field(FieldNo);
        for i := 1 to FR.EnumValueCount() do begin
            Values.Add(FR.GetEnumValueName(i));
            Values.Add(FR.GetEnumValueCaption(i));
            Values.Add(LowerCase(FR.GetEnumValueName(i)));
            Values.Add(UpperCase(FR.GetEnumValueCaption(i)));
        end;
        Values.Add(' ');
        Values.Add('  ');
        Values.Add(' ' + FR.GetEnumValueName(2));
        Values.Add('-1');
        Values.Add('99');
        Unknown := Answer(FR, 'Nonsense', Assign);
        Observer.Observe('Nonsense', Unknown);
        i := 0;
        foreach Value in Values do begin
            i += 1;
            Result := Answer(FR, Value, Assign);
            if Result = Unknown.Replace('Nonsense', Value) then
                Result := 'rejected as Nonsense is';
            Observer.Observe(Format(i) + ' [' + Value + ']', Result);
        end;
    end;

    local procedure Answer(var FR: FieldRef; Value: Text; Assign: Boolean): Text
    var
        Ok: Boolean;
    begin
        ClearLastError();
        if Assign then
            Ok := Helper.TryAssignText(FR, Value)
        else
            Ok := Helper.TryValidateText(FR, Value);
        if Ok then
            exit('ok|' + Format(FR.Value) + '|' + Format(FR.Value, 0, 2));
        exit(GetLastErrorCode() + '|' + GetLastErrorText() + '|' + Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure ValidateText_EveryText_OptionCaption()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Option field with captions: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 2, false);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [ ]', 'rejected as Nonsense is');
        Observer.Expect('2 [ ]', 'rejected as Nonsense is');
        Observer.Expect('3 [ ]', 'rejected as Nonsense is');
        Observer.Expect('4 [ ]', 'rejected as Nonsense is');
        Observer.Expect('5 [Open]', 'rejected as Nonsense is');
        Observer.Expect('6 [Open Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [open]', 'rejected as Nonsense is');
        Observer.Expect('8 [OPEN CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('10 [Closed Cap]', 'rejected as Nonsense is');
        Observer.Expect('11 [closed]', 'rejected as Nonsense is');
        Observer.Expect('12 [CLOSED CAP]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Open]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EveryText_Enum()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Enum field: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 3, false);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [First]', 'rejected as Nonsense is');
        Observer.Expect('2 [First Cap]', 'rejected as Nonsense is');
        Observer.Expect('3 [first]', 'rejected as Nonsense is');
        Observer.Expect('4 [FIRST CAP]', 'rejected as Nonsense is');
        Observer.Expect('5 [Seventh]', 'rejected as Nonsense is');
        Observer.Expect('6 [Seventh Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [seventh]', 'rejected as Nonsense is');
        Observer.Expect('8 [SEVENTH CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Nine]', 'rejected as Nonsense is');
        Observer.Expect('10 [Nine]', 'rejected as Nonsense is');
        Observer.Expect('11 [nine]', 'rejected as Nonsense is');
        Observer.Expect('12 [NINE]', 'rejected as Nonsense is');
        Observer.Expect('13 [Extra]', 'rejected as Nonsense is');
        Observer.Expect('14 [Extra Cap]', 'rejected as Nonsense is');
        Observer.Expect('15 [extra]', 'rejected as Nonsense is');
        Observer.Expect('16 [EXTRA CAP]', 'rejected as Nonsense is');
        Observer.Expect('17 [ ]', 'rejected as Nonsense is');
        Observer.Expect('18 [  ]', 'rejected as Nonsense is');
        Observer.Expect('19 [ Seventh]', 'rejected as Nonsense is');
        Observer.Expect('20 [-1]', 'ok|-1|-1');
        Observer.Expect('21 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EveryText_NoOptionCaption()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Option field without captions: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 4, false);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [ ]', 'rejected as Nonsense is');
        Observer.Expect('2 [ ]', 'rejected as Nonsense is');
        Observer.Expect('3 [ ]', 'rejected as Nonsense is');
        Observer.Expect('4 [ ]', 'rejected as Nonsense is');
        Observer.Expect('5 [Open]', 'rejected as Nonsense is');
        Observer.Expect('6 [Open]', 'rejected as Nonsense is');
        Observer.Expect('7 [open]', 'rejected as Nonsense is');
        Observer.Expect('8 [OPEN]', 'rejected as Nonsense is');
        Observer.Expect('9 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('10 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('11 [closed]', 'rejected as Nonsense is');
        Observer.Expect('12 [CLOSED]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Open]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EveryText_OptionCaptionNoBlank()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Option field with captions and no blank first member: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 5, false);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [Small]', 'rejected as Nonsense is');
        Observer.Expect('2 [Small Cap]', 'rejected as Nonsense is');
        Observer.Expect('3 [small]', 'rejected as Nonsense is');
        Observer.Expect('4 [SMALL CAP]', 'rejected as Nonsense is');
        Observer.Expect('5 [Medium]', 'rejected as Nonsense is');
        Observer.Expect('6 [Medium Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [medium]', 'rejected as Nonsense is');
        Observer.Expect('8 [MEDIUM CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Large]', 'rejected as Nonsense is');
        Observer.Expect('10 [Large Cap]', 'rejected as Nonsense is');
        Observer.Expect('11 [large]', 'rejected as Nonsense is');
        Observer.Expect('12 [LARGE CAP]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Medium]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EveryText_NoOptionCaptionNoBlank()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Option field without captions and without a blank first member: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 6, false);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [Alpha]', 'rejected as Nonsense is');
        Observer.Expect('2 [Alpha]', 'rejected as Nonsense is');
        Observer.Expect('3 [alpha]', 'rejected as Nonsense is');
        Observer.Expect('4 [ALPHA]', 'rejected as Nonsense is');
        Observer.Expect('5 [Beta]', 'rejected as Nonsense is');
        Observer.Expect('6 [Beta]', 'rejected as Nonsense is');
        Observer.Expect('7 [beta]', 'rejected as Nonsense is');
        Observer.Expect('8 [BETA]', 'rejected as Nonsense is');
        Observer.Expect('9 [Gamma]', 'rejected as Nonsense is');
        Observer.Expect('10 [Gamma]', 'rejected as Nonsense is');
        Observer.Expect('11 [gamma]', 'rejected as Nonsense is');
        Observer.Expect('12 [GAMMA]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Beta]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure AssignText_EveryText_OptionCaption()
    // CLAIM: FieldRef.Value := with each member name, caption, other case, blank and number on an Option field with captions: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 2, true);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [ ]', 'rejected as Nonsense is');
        Observer.Expect('2 [ ]', 'rejected as Nonsense is');
        Observer.Expect('3 [ ]', 'rejected as Nonsense is');
        Observer.Expect('4 [ ]', 'rejected as Nonsense is');
        Observer.Expect('5 [Open]', 'rejected as Nonsense is');
        Observer.Expect('6 [Open Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [open]', 'rejected as Nonsense is');
        Observer.Expect('8 [OPEN CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('10 [Closed Cap]', 'rejected as Nonsense is');
        Observer.Expect('11 [closed]', 'rejected as Nonsense is');
        Observer.Expect('12 [CLOSED CAP]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Open]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure AssignText_EveryText_Enum()
    // CLAIM: FieldRef.Value := with each member name, caption, other case, blank and number on an Enum field: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 3, true);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [First]', 'rejected as Nonsense is');
        Observer.Expect('2 [First Cap]', 'rejected as Nonsense is');
        Observer.Expect('3 [first]', 'rejected as Nonsense is');
        Observer.Expect('4 [FIRST CAP]', 'rejected as Nonsense is');
        Observer.Expect('5 [Seventh]', 'rejected as Nonsense is');
        Observer.Expect('6 [Seventh Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [seventh]', 'rejected as Nonsense is');
        Observer.Expect('8 [SEVENTH CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Nine]', 'rejected as Nonsense is');
        Observer.Expect('10 [Nine]', 'rejected as Nonsense is');
        Observer.Expect('11 [nine]', 'rejected as Nonsense is');
        Observer.Expect('12 [NINE]', 'rejected as Nonsense is');
        Observer.Expect('13 [Extra]', 'rejected as Nonsense is');
        Observer.Expect('14 [Extra Cap]', 'rejected as Nonsense is');
        Observer.Expect('15 [extra]', 'rejected as Nonsense is');
        Observer.Expect('16 [EXTRA CAP]', 'rejected as Nonsense is');
        Observer.Expect('17 [ ]', 'rejected as Nonsense is');
        Observer.Expect('18 [  ]', 'rejected as Nonsense is');
        Observer.Expect('19 [ Seventh]', 'rejected as Nonsense is');
        Observer.Expect('20 [-1]', 'ok|-1|-1');
        Observer.Expect('21 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure AssignText_EveryText_NoOptionCaption()
    // CLAIM: FieldRef.Value := with each member name, caption, other case, blank and number on an Option field without captions: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 4, true);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [ ]', 'rejected as Nonsense is');
        Observer.Expect('2 [ ]', 'rejected as Nonsense is');
        Observer.Expect('3 [ ]', 'rejected as Nonsense is');
        Observer.Expect('4 [ ]', 'rejected as Nonsense is');
        Observer.Expect('5 [Open]', 'rejected as Nonsense is');
        Observer.Expect('6 [Open]', 'rejected as Nonsense is');
        Observer.Expect('7 [open]', 'rejected as Nonsense is');
        Observer.Expect('8 [OPEN]', 'rejected as Nonsense is');
        Observer.Expect('9 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('10 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('11 [closed]', 'rejected as Nonsense is');
        Observer.Expect('12 [CLOSED]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Open]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure AssignText_EveryText_OptionCaptionNoBlank()
    // CLAIM: FieldRef.Value := with each member name, caption, other case, blank and number on an Option field with captions and no blank first member: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 5, true);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [Small]', 'rejected as Nonsense is');
        Observer.Expect('2 [Small Cap]', 'rejected as Nonsense is');
        Observer.Expect('3 [small]', 'rejected as Nonsense is');
        Observer.Expect('4 [SMALL CAP]', 'rejected as Nonsense is');
        Observer.Expect('5 [Medium]', 'rejected as Nonsense is');
        Observer.Expect('6 [Medium Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [medium]', 'rejected as Nonsense is');
        Observer.Expect('8 [MEDIUM CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Large]', 'rejected as Nonsense is');
        Observer.Expect('10 [Large Cap]', 'rejected as Nonsense is');
        Observer.Expect('11 [large]', 'rejected as Nonsense is');
        Observer.Expect('12 [LARGE CAP]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Medium]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure AssignText_EveryText_NoOptionCaptionNoBlank()
    // CLAIM: FieldRef.Value := with each member name, caption, other case, blank and number on an Option field without captions and without a blank first member: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryText(Observer, 6, true);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|The value "Nonsense" can''t be evaluated into type Option.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|The type NavOption is unknown.|0');
#endif
        Observer.Expect('1 [Alpha]', 'rejected as Nonsense is');
        Observer.Expect('2 [Alpha]', 'rejected as Nonsense is');
        Observer.Expect('3 [alpha]', 'rejected as Nonsense is');
        Observer.Expect('4 [ALPHA]', 'rejected as Nonsense is');
        Observer.Expect('5 [Beta]', 'rejected as Nonsense is');
        Observer.Expect('6 [Beta]', 'rejected as Nonsense is');
        Observer.Expect('7 [beta]', 'rejected as Nonsense is');
        Observer.Expect('8 [BETA]', 'rejected as Nonsense is');
        Observer.Expect('9 [Gamma]', 'rejected as Nonsense is');
        Observer.Expect('10 [Gamma]', 'rejected as Nonsense is');
        Observer.Expect('11 [gamma]', 'rejected as Nonsense is');
        Observer.Expect('12 [GAMMA]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Beta]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EveryText_Language1031()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Option field with captions in a German session: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Initialize();
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        EveryText(Observer, 2, false);
        GlobalLanguage(Old);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|Der Wert „Nonsense“ kann nicht in Typ Option ausgewertet werden.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|Typ NavOption ist unbekannt.|0');
#endif
        Observer.Expect('1 [ ]', 'rejected as Nonsense is');
        Observer.Expect('2 [ ]', 'rejected as Nonsense is');
        Observer.Expect('3 [ ]', 'rejected as Nonsense is');
        Observer.Expect('4 [ ]', 'rejected as Nonsense is');
        Observer.Expect('5 [Open]', 'rejected as Nonsense is');
        Observer.Expect('6 [Open Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [open]', 'rejected as Nonsense is');
        Observer.Expect('8 [OPEN CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Closed]', 'rejected as Nonsense is');
        Observer.Expect('10 [Closed Cap]', 'rejected as Nonsense is');
        Observer.Expect('11 [closed]', 'rejected as Nonsense is');
        Observer.Expect('12 [CLOSED CAP]', 'rejected as Nonsense is');
        Observer.Expect('13 [ ]', 'rejected as Nonsense is');
        Observer.Expect('14 [  ]', 'rejected as Nonsense is');
        Observer.Expect('15 [ Open]', 'rejected as Nonsense is');
        Observer.Expect('16 [-1]', 'ok|-1|-1');
        Observer.Expect('17 [99]', 'ok|99|99');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateText_EveryText_Enum_Language1031()
    // CLAIM: FieldRef.Validate with each member name, caption, other case, blank and number on an Enum field in a German session: what it stores or raises.
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Initialize();
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        EveryText(Observer, 3, false);
        GlobalLanguage(Old);
#if BC28PLUS
        Observer.Expect('Nonsense', 'Evaluate:Format|Der Wert „Nonsense“ kann nicht in Typ Option ausgewertet werden.|0');
#else
        Observer.Expect('Nonsense', 'NotSupportedType|Typ NavOption ist unbekannt.|0');
#endif
        Observer.Expect('1 [First]', 'rejected as Nonsense is');
        Observer.Expect('2 [First Cap]', 'rejected as Nonsense is');
        Observer.Expect('3 [first]', 'rejected as Nonsense is');
        Observer.Expect('4 [FIRST CAP]', 'rejected as Nonsense is');
        Observer.Expect('5 [Seventh]', 'rejected as Nonsense is');
        Observer.Expect('6 [Seventh Cap]', 'rejected as Nonsense is');
        Observer.Expect('7 [seventh]', 'rejected as Nonsense is');
        Observer.Expect('8 [SEVENTH CAP]', 'rejected as Nonsense is');
        Observer.Expect('9 [Nine]', 'rejected as Nonsense is');
        Observer.Expect('10 [Nine]', 'rejected as Nonsense is');
        Observer.Expect('11 [nine]', 'rejected as Nonsense is');
        Observer.Expect('12 [NINE]', 'rejected as Nonsense is');
        Observer.Expect('13 [Extra]', 'rejected as Nonsense is');
        Observer.Expect('14 [Extra Cap]', 'rejected as Nonsense is');
        Observer.Expect('15 [extra]', 'rejected as Nonsense is');
        Observer.Expect('16 [EXTRA CAP]', 'rejected as Nonsense is');
        Observer.Expect('17 [ ]', 'rejected as Nonsense is');
        Observer.Expect('18 [  ]', 'rejected as Nonsense is');
        Observer.Expect('19 [ Seventh]', 'rejected as Nonsense is');
        Observer.Expect('20 [-1]', 'ok|-1|-1');
        Observer.Expect('21 [99]', 'ok|99|99');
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

    local procedure Initialize()
    var
        Row: Record "LT OT Row";
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
    end;

    local procedure PrepareAll()
    var
        Row: Record "LT OT Row";
    begin
        Prepare(Row);
        Row.FindSet();
        repeat
            Row.Size := Row.K - 1;
            Row.Bare := Row.K - 1;
            Row.Modify();
        until Row.Next() = 0;
    end;

    // A and B: the texts of the second and the third member.
    local procedure EveryFilter(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; A: Text; B: Text)
    begin
        PrepareAll();
        RecordAndFieldRef(Observer, FieldNo, B);
        RecordAndFieldRef(Observer, FieldNo, A + '|' + B);
        RecordAndFieldRef(Observer, FieldNo, A + ' | ' + B);
        RecordAndFieldRef(Observer, FieldNo, A + '..' + B);
        RecordAndFieldRef(Observer, FieldNo, A + ' .. ' + B);
        RecordAndFieldRef(Observer, FieldNo, A + '..');
        RecordAndFieldRef(Observer, FieldNo, '..' + A);
        RecordAndFieldRef(Observer, FieldNo, '<>' + B);
        RecordAndFieldRef(Observer, FieldNo, '<> ' + B);
        RecordAndFieldRef(Observer, FieldNo, '<>' + A + '&<>' + B);
        RecordAndFieldRef(Observer, FieldNo, '>' + A);
        RecordAndFieldRef(Observer, FieldNo, ' ' + B + ' ');
        RecordAndFieldRef(Observer, FieldNo, '''' + B + '''');
    end;

    local procedure EveryUnknown(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; A: Text; ByFieldRef: Boolean)
    begin
        PrepareAll();
        OneCaller(Observer, FieldNo, 'Nonsense', ByFieldRef);
        OneCaller(Observer, FieldNo, 'No Sense', ByFieldRef);
        OneCaller(Observer, FieldNo, '<>Nonsense', ByFieldRef);
        OneCaller(Observer, FieldNo, A + '|Nonsense', ByFieldRef);
        OneCaller(Observer, FieldNo, 'Nonsense..' + A, ByFieldRef);
        OneCaller(Observer, FieldNo, '-1', ByFieldRef);
        OneCaller(Observer, FieldNo, '9', ByFieldRef);
        OneCaller(Observer, FieldNo, ' ', ByFieldRef);
        OneCaller(Observer, FieldNo, ''' ''', ByFieldRef);
    end;

    local procedure OneCaller(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; Value: Text; ByFieldRef: Boolean)
    begin
        if ByFieldRef then
            FilterFieldRef(Observer, '[' + Value + ']', FieldNo, Value)
        else
            FilterRecord(Observer, '[' + Value + ']', FieldNo, Value);
    end;

    local procedure RecordAndFieldRef(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; Value: Text)
    begin
        FilterRecord(Observer, 'record [' + Value + ']', FieldNo, Value);
        FilterFieldRef(Observer, 'fieldref [' + Value + ']', FieldNo, Value);
    end;

    [Test]
    procedure Filter_EveryForm_OptionCaption_Captions()
    // CLAIM: SetFilter with its captions in every filter form on an Option field with captions: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 2, 'Open Cap', 'Closed Cap');
        Observer.Expect('record [Closed Cap]', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [Closed Cap]', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('record [Open Cap|Closed Cap]', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('fieldref [Open Cap|Closed Cap]', 'ok|count=2|filter=Open Cap|Closed Cap');
        Observer.Expect('record [Open Cap | Closed Cap]', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('fieldref [Open Cap | Closed Cap]', 'ok|count=2|filter=Open Cap|Closed Cap');
        Observer.Expect('record [Open Cap..Closed Cap]', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('fieldref [Open Cap..Closed Cap]', 'ok|count=2|filter=Open Cap..Closed Cap');
        Observer.Expect('record [Open Cap .. Closed Cap]', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('fieldref [Open Cap .. Closed Cap]', 'ok|count=2|filter=Open Cap..Closed Cap');
        Observer.Expect('record [Open Cap..]', 'ok|count=2|filter=Opt: Open Cap..');
        Observer.Expect('fieldref [Open Cap..]', 'ok|count=2|filter=Open Cap..');
        Observer.Expect('record [..Open Cap]', 'ok|count=2|filter=Opt: ..Open Cap');
        Observer.Expect('fieldref [..Open Cap]', 'ok|count=2|filter=..Open Cap');
        Observer.Expect('record [<>Closed Cap]', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('fieldref [<>Closed Cap]', 'ok|count=2|filter=<>Closed Cap');
        Observer.Expect('record [<> Closed Cap]', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('fieldref [<> Closed Cap]', 'ok|count=2|filter=<>Closed Cap');
        Observer.Expect('record [<>Open Cap&<>Closed Cap]', 'ok|count=1|filter=Opt: <>Open Cap&<>Closed Cap');
        Observer.Expect('fieldref [<>Open Cap&<>Closed Cap]', 'ok|count=1|filter=<>Open Cap&<>Closed Cap');
        Observer.Expect('record [>Open Cap]', 'ok|count=1|filter=Opt: >Open Cap');
        Observer.Expect('fieldref [>Open Cap]', 'ok|count=1|filter=>Open Cap');
        Observer.Expect('record [ Closed Cap ]', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [ Closed Cap ]', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('record [''Closed Cap'']', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [''Closed Cap'']', 'ok|count=1|filter=Closed Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_OptionCaption_OtherCase()
    // CLAIM: SetFilter with captions in other case in every filter form on an Option field with captions: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 2, 'open cap', 'CLOSED CAP');
        Observer.Expect('record [CLOSED CAP]', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [CLOSED CAP]', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('record [open cap|CLOSED CAP]', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('fieldref [open cap|CLOSED CAP]', 'ok|count=2|filter=Open Cap|Closed Cap');
        Observer.Expect('record [open cap | CLOSED CAP]', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('fieldref [open cap | CLOSED CAP]', 'ok|count=2|filter=Open Cap|Closed Cap');
        Observer.Expect('record [open cap..CLOSED CAP]', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('fieldref [open cap..CLOSED CAP]', 'ok|count=2|filter=Open Cap..Closed Cap');
        Observer.Expect('record [open cap .. CLOSED CAP]', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('fieldref [open cap .. CLOSED CAP]', 'ok|count=2|filter=Open Cap..Closed Cap');
        Observer.Expect('record [open cap..]', 'ok|count=2|filter=Opt: Open Cap..');
        Observer.Expect('fieldref [open cap..]', 'ok|count=2|filter=Open Cap..');
        Observer.Expect('record [..open cap]', 'ok|count=2|filter=Opt: ..Open Cap');
        Observer.Expect('fieldref [..open cap]', 'ok|count=2|filter=..Open Cap');
        Observer.Expect('record [<>CLOSED CAP]', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('fieldref [<>CLOSED CAP]', 'ok|count=2|filter=<>Closed Cap');
        Observer.Expect('record [<> CLOSED CAP]', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('fieldref [<> CLOSED CAP]', 'ok|count=2|filter=<>Closed Cap');
        Observer.Expect('record [<>open cap&<>CLOSED CAP]', 'ok|count=1|filter=Opt: <>Open Cap&<>Closed Cap');
        Observer.Expect('fieldref [<>open cap&<>CLOSED CAP]', 'ok|count=1|filter=<>Open Cap&<>Closed Cap');
        Observer.Expect('record [>open cap]', 'ok|count=1|filter=Opt: >Open Cap');
        Observer.Expect('fieldref [>open cap]', 'ok|count=1|filter=>Open Cap');
        Observer.Expect('record [ CLOSED CAP ]', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [ CLOSED CAP ]', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('record [''CLOSED CAP'']', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [''CLOSED CAP'']', 'ok|count=1|filter=Closed Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_OptionCaption_NameAndCaption()
    // CLAIM: SetFilter with a member name and a caption in every filter form on an Option field with captions: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 2, 'Open', 'Closed Cap');
        Observer.Expect('record [Closed Cap]', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [Closed Cap]', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('record [Open|Closed Cap]', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('fieldref [Open|Closed Cap]', 'ok|count=2|filter=Open Cap|Closed Cap');
        Observer.Expect('record [Open | Closed Cap]', 'ok|count=2|filter=Opt: Open Cap|Closed Cap');
        Observer.Expect('fieldref [Open | Closed Cap]', 'ok|count=2|filter=Open Cap|Closed Cap');
        Observer.Expect('record [Open..Closed Cap]', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('fieldref [Open..Closed Cap]', 'ok|count=2|filter=Open Cap..Closed Cap');
        Observer.Expect('record [Open .. Closed Cap]', 'ok|count=2|filter=Opt: Open Cap..Closed Cap');
        Observer.Expect('fieldref [Open .. Closed Cap]', 'ok|count=2|filter=Open Cap..Closed Cap');
        Observer.Expect('record [Open..]', 'ok|count=2|filter=Opt: Open Cap..');
        Observer.Expect('fieldref [Open..]', 'ok|count=2|filter=Open Cap..');
        Observer.Expect('record [..Open]', 'ok|count=2|filter=Opt: ..Open Cap');
        Observer.Expect('fieldref [..Open]', 'ok|count=2|filter=..Open Cap');
        Observer.Expect('record [<>Closed Cap]', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('fieldref [<>Closed Cap]', 'ok|count=2|filter=<>Closed Cap');
        Observer.Expect('record [<> Closed Cap]', 'ok|count=2|filter=Opt: <>Closed Cap');
        Observer.Expect('fieldref [<> Closed Cap]', 'ok|count=2|filter=<>Closed Cap');
        Observer.Expect('record [<>Open&<>Closed Cap]', 'ok|count=1|filter=Opt: <>Open Cap&<>Closed Cap');
        Observer.Expect('fieldref [<>Open&<>Closed Cap]', 'ok|count=1|filter=<>Open Cap&<>Closed Cap');
        Observer.Expect('record [>Open]', 'ok|count=1|filter=Opt: >Open Cap');
        Observer.Expect('fieldref [>Open]', 'ok|count=1|filter=>Open Cap');
        Observer.Expect('record [ Closed Cap ]', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [ Closed Cap ]', 'ok|count=1|filter=Closed Cap');
        Observer.Expect('record [''Closed Cap'']', 'ok|count=1|filter=Opt: Closed Cap');
        Observer.Expect('fieldref [''Closed Cap'']', 'ok|count=1|filter=Closed Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_Enum_Captions()
    // CLAIM: SetFilter with its captions in every filter form on an Enum field: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 3, 'Seventh Cap', 'Extra Cap');
        Observer.Expect('record [Extra Cap]', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [Extra Cap]', 'ok|count=1|filter=Extra Cap');
        Observer.Expect('record [Seventh Cap|Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap|Extra Cap');
        Observer.Expect('fieldref [Seventh Cap|Extra Cap]', 'ok|count=2|filter=Seventh Cap|Extra Cap');
        Observer.Expect('record [Seventh Cap | Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap|Extra Cap');
        Observer.Expect('fieldref [Seventh Cap | Extra Cap]', 'ok|count=2|filter=Seventh Cap|Extra Cap');
        Observer.Expect('record [Seventh Cap..Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap..Extra Cap');
        Observer.Expect('fieldref [Seventh Cap..Extra Cap]', 'ok|count=2|filter=Seventh Cap..Extra Cap');
        Observer.Expect('record [Seventh Cap .. Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap..Extra Cap');
        Observer.Expect('fieldref [Seventh Cap .. Extra Cap]', 'ok|count=2|filter=Seventh Cap..Extra Cap');
        Observer.Expect('record [Seventh Cap..]', 'ok|count=2|filter=Kind: Seventh Cap..');
        Observer.Expect('fieldref [Seventh Cap..]', 'ok|count=2|filter=Seventh Cap..');
        Observer.Expect('record [..Seventh Cap]', 'ok|count=2|filter=Kind: ..Seventh Cap');
        Observer.Expect('fieldref [..Seventh Cap]', 'ok|count=2|filter=..Seventh Cap');
        Observer.Expect('record [<>Extra Cap]', 'ok|count=2|filter=Kind: <>Extra Cap');
        Observer.Expect('fieldref [<>Extra Cap]', 'ok|count=2|filter=<>Extra Cap');
        Observer.Expect('record [<> Extra Cap]', 'ok|count=2|filter=Kind: <>Extra Cap');
        Observer.Expect('fieldref [<> Extra Cap]', 'ok|count=2|filter=<>Extra Cap');
        Observer.Expect('record [<>Seventh Cap&<>Extra Cap]', 'ok|count=1|filter=Kind: <>Seventh Cap&<>Extra Cap');
        Observer.Expect('fieldref [<>Seventh Cap&<>Extra Cap]', 'ok|count=1|filter=<>Seventh Cap&<>Extra Cap');
        Observer.Expect('record [>Seventh Cap]', 'ok|count=1|filter=Kind: >Seventh Cap');
        Observer.Expect('fieldref [>Seventh Cap]', 'ok|count=1|filter=>Seventh Cap');
        Observer.Expect('record [ Extra Cap ]', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [ Extra Cap ]', 'ok|count=1|filter=Extra Cap');
        Observer.Expect('record [''Extra Cap'']', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [''Extra Cap'']', 'ok|count=1|filter=Extra Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_Enum_OtherCase()
    // CLAIM: SetFilter with captions in other case in every filter form on an Enum field: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 3, 'seventh cap', 'EXTRA CAP');
        Observer.Expect('record [EXTRA CAP]', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [EXTRA CAP]', 'ok|count=1|filter=Extra Cap');
        Observer.Expect('record [seventh cap|EXTRA CAP]', 'ok|count=2|filter=Kind: Seventh Cap|Extra Cap');
        Observer.Expect('fieldref [seventh cap|EXTRA CAP]', 'ok|count=2|filter=Seventh Cap|Extra Cap');
        Observer.Expect('record [seventh cap | EXTRA CAP]', 'ok|count=2|filter=Kind: Seventh Cap|Extra Cap');
        Observer.Expect('fieldref [seventh cap | EXTRA CAP]', 'ok|count=2|filter=Seventh Cap|Extra Cap');
        Observer.Expect('record [seventh cap..EXTRA CAP]', 'ok|count=2|filter=Kind: Seventh Cap..Extra Cap');
        Observer.Expect('fieldref [seventh cap..EXTRA CAP]', 'ok|count=2|filter=Seventh Cap..Extra Cap');
        Observer.Expect('record [seventh cap .. EXTRA CAP]', 'ok|count=2|filter=Kind: Seventh Cap..Extra Cap');
        Observer.Expect('fieldref [seventh cap .. EXTRA CAP]', 'ok|count=2|filter=Seventh Cap..Extra Cap');
        Observer.Expect('record [seventh cap..]', 'ok|count=2|filter=Kind: Seventh Cap..');
        Observer.Expect('fieldref [seventh cap..]', 'ok|count=2|filter=Seventh Cap..');
        Observer.Expect('record [..seventh cap]', 'ok|count=2|filter=Kind: ..Seventh Cap');
        Observer.Expect('fieldref [..seventh cap]', 'ok|count=2|filter=..Seventh Cap');
        Observer.Expect('record [<>EXTRA CAP]', 'ok|count=2|filter=Kind: <>Extra Cap');
        Observer.Expect('fieldref [<>EXTRA CAP]', 'ok|count=2|filter=<>Extra Cap');
        Observer.Expect('record [<> EXTRA CAP]', 'ok|count=2|filter=Kind: <>Extra Cap');
        Observer.Expect('fieldref [<> EXTRA CAP]', 'ok|count=2|filter=<>Extra Cap');
        Observer.Expect('record [<>seventh cap&<>EXTRA CAP]', 'ok|count=1|filter=Kind: <>Seventh Cap&<>Extra Cap');
        Observer.Expect('fieldref [<>seventh cap&<>EXTRA CAP]', 'ok|count=1|filter=<>Seventh Cap&<>Extra Cap');
        Observer.Expect('record [>seventh cap]', 'ok|count=1|filter=Kind: >Seventh Cap');
        Observer.Expect('fieldref [>seventh cap]', 'ok|count=1|filter=>Seventh Cap');
        Observer.Expect('record [ EXTRA CAP ]', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [ EXTRA CAP ]', 'ok|count=1|filter=Extra Cap');
        Observer.Expect('record [''EXTRA CAP'']', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [''EXTRA CAP'']', 'ok|count=1|filter=Extra Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_Enum_NameAndCaption()
    // CLAIM: SetFilter with a member name and a caption in every filter form on an Enum field: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 3, 'Seventh', 'Extra Cap');
        Observer.Expect('record [Extra Cap]', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [Extra Cap]', 'ok|count=1|filter=Extra Cap');
        Observer.Expect('record [Seventh|Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap|Extra Cap');
        Observer.Expect('fieldref [Seventh|Extra Cap]', 'ok|count=2|filter=Seventh Cap|Extra Cap');
        Observer.Expect('record [Seventh | Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap|Extra Cap');
        Observer.Expect('fieldref [Seventh | Extra Cap]', 'ok|count=2|filter=Seventh Cap|Extra Cap');
        Observer.Expect('record [Seventh..Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap..Extra Cap');
        Observer.Expect('fieldref [Seventh..Extra Cap]', 'ok|count=2|filter=Seventh Cap..Extra Cap');
        Observer.Expect('record [Seventh .. Extra Cap]', 'ok|count=2|filter=Kind: Seventh Cap..Extra Cap');
        Observer.Expect('fieldref [Seventh .. Extra Cap]', 'ok|count=2|filter=Seventh Cap..Extra Cap');
        Observer.Expect('record [Seventh..]', 'ok|count=2|filter=Kind: Seventh Cap..');
        Observer.Expect('fieldref [Seventh..]', 'ok|count=2|filter=Seventh Cap..');
        Observer.Expect('record [..Seventh]', 'ok|count=2|filter=Kind: ..Seventh Cap');
        Observer.Expect('fieldref [..Seventh]', 'ok|count=2|filter=..Seventh Cap');
        Observer.Expect('record [<>Extra Cap]', 'ok|count=2|filter=Kind: <>Extra Cap');
        Observer.Expect('fieldref [<>Extra Cap]', 'ok|count=2|filter=<>Extra Cap');
        Observer.Expect('record [<> Extra Cap]', 'ok|count=2|filter=Kind: <>Extra Cap');
        Observer.Expect('fieldref [<> Extra Cap]', 'ok|count=2|filter=<>Extra Cap');
        Observer.Expect('record [<>Seventh&<>Extra Cap]', 'ok|count=1|filter=Kind: <>Seventh Cap&<>Extra Cap');
        Observer.Expect('fieldref [<>Seventh&<>Extra Cap]', 'ok|count=1|filter=<>Seventh Cap&<>Extra Cap');
        Observer.Expect('record [>Seventh]', 'ok|count=1|filter=Kind: >Seventh Cap');
        Observer.Expect('fieldref [>Seventh]', 'ok|count=1|filter=>Seventh Cap');
        Observer.Expect('record [ Extra Cap ]', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [ Extra Cap ]', 'ok|count=1|filter=Extra Cap');
        Observer.Expect('record [''Extra Cap'']', 'ok|count=1|filter=Kind: Extra Cap');
        Observer.Expect('fieldref [''Extra Cap'']', 'ok|count=1|filter=Extra Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_OptionCaptionNoBlank_Captions()
    // CLAIM: SetFilter with its captions in every filter form on an Option field with captions and no blank first member: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 5, 'Medium Cap', 'Large Cap');
        Observer.Expect('record [Large Cap]', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [Large Cap]', 'ok|count=1|filter=Large Cap');
        Observer.Expect('record [Medium Cap|Large Cap]', 'ok|count=2|filter=Size: Medium Cap|Large Cap');
        Observer.Expect('fieldref [Medium Cap|Large Cap]', 'ok|count=2|filter=Medium Cap|Large Cap');
        Observer.Expect('record [Medium Cap | Large Cap]', 'ok|count=2|filter=Size: Medium Cap|Large Cap');
        Observer.Expect('fieldref [Medium Cap | Large Cap]', 'ok|count=2|filter=Medium Cap|Large Cap');
        Observer.Expect('record [Medium Cap..Large Cap]', 'ok|count=2|filter=Size: Medium Cap..Large Cap');
        Observer.Expect('fieldref [Medium Cap..Large Cap]', 'ok|count=2|filter=Medium Cap..Large Cap');
        Observer.Expect('record [Medium Cap .. Large Cap]', 'ok|count=2|filter=Size: Medium Cap..Large Cap');
        Observer.Expect('fieldref [Medium Cap .. Large Cap]', 'ok|count=2|filter=Medium Cap..Large Cap');
        Observer.Expect('record [Medium Cap..]', 'ok|count=2|filter=Size: Medium Cap..');
        Observer.Expect('fieldref [Medium Cap..]', 'ok|count=2|filter=Medium Cap..');
        Observer.Expect('record [..Medium Cap]', 'ok|count=2|filter=Size: ..Medium Cap');
        Observer.Expect('fieldref [..Medium Cap]', 'ok|count=2|filter=..Medium Cap');
        Observer.Expect('record [<>Large Cap]', 'ok|count=2|filter=Size: <>Large Cap');
        Observer.Expect('fieldref [<>Large Cap]', 'ok|count=2|filter=<>Large Cap');
        Observer.Expect('record [<> Large Cap]', 'ok|count=2|filter=Size: <>Large Cap');
        Observer.Expect('fieldref [<> Large Cap]', 'ok|count=2|filter=<>Large Cap');
        Observer.Expect('record [<>Medium Cap&<>Large Cap]', 'ok|count=1|filter=Size: <>Medium Cap&<>Large Cap');
        Observer.Expect('fieldref [<>Medium Cap&<>Large Cap]', 'ok|count=1|filter=<>Medium Cap&<>Large Cap');
        Observer.Expect('record [>Medium Cap]', 'ok|count=1|filter=Size: >Medium Cap');
        Observer.Expect('fieldref [>Medium Cap]', 'ok|count=1|filter=>Medium Cap');
        Observer.Expect('record [ Large Cap ]', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [ Large Cap ]', 'ok|count=1|filter=Large Cap');
        Observer.Expect('record [''Large Cap'']', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [''Large Cap'']', 'ok|count=1|filter=Large Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_OptionCaptionNoBlank_OtherCase()
    // CLAIM: SetFilter with captions in other case in every filter form on an Option field with captions and no blank first member: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 5, 'medium cap', 'LARGE CAP');
        Observer.Expect('record [LARGE CAP]', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [LARGE CAP]', 'ok|count=1|filter=Large Cap');
        Observer.Expect('record [medium cap|LARGE CAP]', 'ok|count=2|filter=Size: Medium Cap|Large Cap');
        Observer.Expect('fieldref [medium cap|LARGE CAP]', 'ok|count=2|filter=Medium Cap|Large Cap');
        Observer.Expect('record [medium cap | LARGE CAP]', 'ok|count=2|filter=Size: Medium Cap|Large Cap');
        Observer.Expect('fieldref [medium cap | LARGE CAP]', 'ok|count=2|filter=Medium Cap|Large Cap');
        Observer.Expect('record [medium cap..LARGE CAP]', 'ok|count=2|filter=Size: Medium Cap..Large Cap');
        Observer.Expect('fieldref [medium cap..LARGE CAP]', 'ok|count=2|filter=Medium Cap..Large Cap');
        Observer.Expect('record [medium cap .. LARGE CAP]', 'ok|count=2|filter=Size: Medium Cap..Large Cap');
        Observer.Expect('fieldref [medium cap .. LARGE CAP]', 'ok|count=2|filter=Medium Cap..Large Cap');
        Observer.Expect('record [medium cap..]', 'ok|count=2|filter=Size: Medium Cap..');
        Observer.Expect('fieldref [medium cap..]', 'ok|count=2|filter=Medium Cap..');
        Observer.Expect('record [..medium cap]', 'ok|count=2|filter=Size: ..Medium Cap');
        Observer.Expect('fieldref [..medium cap]', 'ok|count=2|filter=..Medium Cap');
        Observer.Expect('record [<>LARGE CAP]', 'ok|count=2|filter=Size: <>Large Cap');
        Observer.Expect('fieldref [<>LARGE CAP]', 'ok|count=2|filter=<>Large Cap');
        Observer.Expect('record [<> LARGE CAP]', 'ok|count=2|filter=Size: <>Large Cap');
        Observer.Expect('fieldref [<> LARGE CAP]', 'ok|count=2|filter=<>Large Cap');
        Observer.Expect('record [<>medium cap&<>LARGE CAP]', 'ok|count=1|filter=Size: <>Medium Cap&<>Large Cap');
        Observer.Expect('fieldref [<>medium cap&<>LARGE CAP]', 'ok|count=1|filter=<>Medium Cap&<>Large Cap');
        Observer.Expect('record [>medium cap]', 'ok|count=1|filter=Size: >Medium Cap');
        Observer.Expect('fieldref [>medium cap]', 'ok|count=1|filter=>Medium Cap');
        Observer.Expect('record [ LARGE CAP ]', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [ LARGE CAP ]', 'ok|count=1|filter=Large Cap');
        Observer.Expect('record [''LARGE CAP'']', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [''LARGE CAP'']', 'ok|count=1|filter=Large Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_EveryForm_OptionCaptionNoBlank_NameAndCaption()
    // CLAIM: SetFilter with a member name and a caption in every filter form on an Option field with captions and no blank first member: Record and FieldRef keep the same rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryFilter(Observer, 5, 'Medium', 'Large Cap');
        Observer.Expect('record [Large Cap]', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [Large Cap]', 'ok|count=1|filter=Large Cap');
        Observer.Expect('record [Medium|Large Cap]', 'ok|count=2|filter=Size: Medium Cap|Large Cap');
        Observer.Expect('fieldref [Medium|Large Cap]', 'ok|count=2|filter=Medium Cap|Large Cap');
        Observer.Expect('record [Medium | Large Cap]', 'ok|count=2|filter=Size: Medium Cap|Large Cap');
        Observer.Expect('fieldref [Medium | Large Cap]', 'ok|count=2|filter=Medium Cap|Large Cap');
        Observer.Expect('record [Medium..Large Cap]', 'ok|count=2|filter=Size: Medium Cap..Large Cap');
        Observer.Expect('fieldref [Medium..Large Cap]', 'ok|count=2|filter=Medium Cap..Large Cap');
        Observer.Expect('record [Medium .. Large Cap]', 'ok|count=2|filter=Size: Medium Cap..Large Cap');
        Observer.Expect('fieldref [Medium .. Large Cap]', 'ok|count=2|filter=Medium Cap..Large Cap');
        Observer.Expect('record [Medium..]', 'ok|count=2|filter=Size: Medium Cap..');
        Observer.Expect('fieldref [Medium..]', 'ok|count=2|filter=Medium Cap..');
        Observer.Expect('record [..Medium]', 'ok|count=2|filter=Size: ..Medium Cap');
        Observer.Expect('fieldref [..Medium]', 'ok|count=2|filter=..Medium Cap');
        Observer.Expect('record [<>Large Cap]', 'ok|count=2|filter=Size: <>Large Cap');
        Observer.Expect('fieldref [<>Large Cap]', 'ok|count=2|filter=<>Large Cap');
        Observer.Expect('record [<> Large Cap]', 'ok|count=2|filter=Size: <>Large Cap');
        Observer.Expect('fieldref [<> Large Cap]', 'ok|count=2|filter=<>Large Cap');
        Observer.Expect('record [<>Medium&<>Large Cap]', 'ok|count=1|filter=Size: <>Medium Cap&<>Large Cap');
        Observer.Expect('fieldref [<>Medium&<>Large Cap]', 'ok|count=1|filter=<>Medium Cap&<>Large Cap');
        Observer.Expect('record [>Medium]', 'ok|count=1|filter=Size: >Medium Cap');
        Observer.Expect('fieldref [>Medium]', 'ok|count=1|filter=>Medium Cap');
        Observer.Expect('record [ Large Cap ]', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [ Large Cap ]', 'ok|count=1|filter=Large Cap');
        Observer.Expect('record [''Large Cap'']', 'ok|count=1|filter=Size: Large Cap');
        Observer.Expect('fieldref [''Large Cap'']', 'ok|count=1|filter=Large Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_OptionCaption_Record()
    // CLAIM: SetFilter on an Option field with captions by Record with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 2, 'Open Cap', false);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Opt field on the LT OT Row table. ''No Sense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Open Cap|Nonsense]|text', 'The filter "Open Cap|Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[Open Cap|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Open Cap]|text', 'The filter "Nonsense..Open Cap" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[Nonsense..Open Cap]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Opt field on the LT OT Row table. ''-1'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=Opt: 9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']', 'ok|count=1|filter=Opt: '' ''');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_OptionCaption_FieldRef()
    // CLAIM: SetFilter on an Option field with captions by FieldRef with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 2, 'Open Cap', true);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Opt field on the LT OT Row table. ''No Sense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Open Cap|Nonsense]|text', 'The filter "Open Cap|Nonsense" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[Open Cap|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Open Cap]|text', 'The filter "Nonsense..Open Cap" is not valid for the Opt field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[Nonsense..Open Cap]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Opt field on the LT OT Row table. ''-1'' is not an option. The existing options are:  ,Open Cap,Closed Cap');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']', 'ok|count=1|filter='' ''');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_Enum_Record()
    // CLAIM: SetFilter on an Enum field by Record with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 3, 'Seventh Cap', false);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Kind field on the LT OT Row table. ''No Sense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Seventh Cap|Nonsense]|text', 'The filter "Seventh Cap|Nonsense" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[Seventh Cap|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Seventh Cap]|text', 'The filter "Nonsense..Seventh Cap" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[Nonsense..Seventh Cap]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Kind field on the LT OT Row table. ''-1'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=Kind: Nine');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']|text', 'The filter "'' ''" is not valid for the Kind field on the LT OT Row table. '' '' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('['' '']|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_Enum_FieldRef()
    // CLAIM: SetFilter on an Enum field by FieldRef with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 3, 'Seventh Cap', true);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Kind field on the LT OT Row table. ''No Sense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Seventh Cap|Nonsense]|text', 'The filter "Seventh Cap|Nonsense" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[Seventh Cap|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Seventh Cap]|text', 'The filter "Nonsense..Seventh Cap" is not valid for the Kind field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[Nonsense..Seventh Cap]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Kind field on the LT OT Row table. ''-1'' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=Nine');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']|text', 'The filter "'' ''" is not valid for the Kind field on the LT OT Row table. '' '' is not an option. The existing options are: First Cap,Seventh Cap,Nine,Extra Cap');
        Observer.Expect('['' '']|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_NoOptionCaption_Record()
    // CLAIM: SetFilter on an Option field without captions by Record with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 4, 'Open', false);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Plain field on the LT OT Row table. ''No Sense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Open|Nonsense]|text', 'The filter "Open|Nonsense" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[Open|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Open]|text', 'The filter "Nonsense..Open" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[Nonsense..Open]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Plain field on the LT OT Row table. ''-1'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=Plain: 9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']', 'ok|count=1|filter=Plain: '' ''');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_NoOptionCaption_FieldRef()
    // CLAIM: SetFilter on an Option field without captions by FieldRef with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 4, 'Open', true);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Plain field on the LT OT Row table. ''No Sense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Open|Nonsense]|text', 'The filter "Open|Nonsense" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[Open|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Open]|text', 'The filter "Nonsense..Open" is not valid for the Plain field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[Nonsense..Open]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Plain field on the LT OT Row table. ''-1'' is not an option. The existing options are:  ,Open,Closed');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']', 'ok|count=1|filter='' ''');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_OptionCaptionNoBlank_Record()
    // CLAIM: SetFilter on an Option field with captions and no blank first member by Record with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 5, 'Medium Cap', false);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Size field on the LT OT Row table. ''No Sense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Medium Cap|Nonsense]|text', 'The filter "Medium Cap|Nonsense" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[Medium Cap|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Medium Cap]|text', 'The filter "Nonsense..Medium Cap" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[Nonsense..Medium Cap]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Size field on the LT OT Row table. ''-1'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=Size: 9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']|text', 'The filter "'' ''" is not valid for the Size field on the LT OT Row table. '' '' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('['' '']|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_OptionCaptionNoBlank_FieldRef()
    // CLAIM: SetFilter on an Option field with captions and no blank first member by FieldRef with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 5, 'Medium Cap', true);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Size field on the LT OT Row table. ''No Sense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Medium Cap|Nonsense]|text', 'The filter "Medium Cap|Nonsense" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[Medium Cap|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Medium Cap]|text', 'The filter "Nonsense..Medium Cap" is not valid for the Size field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[Nonsense..Medium Cap]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Size field on the LT OT Row table. ''-1'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']|text', 'The filter "'' ''" is not valid for the Size field on the LT OT Row table. '' '' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap');
        Observer.Expect('['' '']|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_NoOptionCaptionNoBlank_Record()
    // CLAIM: SetFilter on an Option field without captions and without a blank first member by Record with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 6, 'Beta', false);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Bare field on the LT OT Row table. ''No Sense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Beta|Nonsense]|text', 'The filter "Beta|Nonsense" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[Beta|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Beta]|text', 'The filter "Nonsense..Beta" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[Nonsense..Beta]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Bare field on the LT OT Row table. ''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=Bare: 9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']|text', 'The filter "'' ''" is not valid for the Bare field on the LT OT Row table. '' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('['' '']|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Unknown_NoOptionCaptionNoBlank_FieldRef()
    // CLAIM: SetFilter on an Option field without captions and without a blank first member by FieldRef with a text that names no member, a number or a blank: the error, or the rows it keeps.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EveryUnknown(Observer, 6, 'Beta', true);
        Observer.Expect('[Nonsense]|text', 'The filter "Nonsense" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[No Sense]|text', 'The filter "No Sense" is not valid for the Bare field on the LT OT Row table. ''No Sense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[No Sense]|code', 'Filter:CSide');
        Observer.Expect('[<>Nonsense]|text', 'The filter "<>Nonsense" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[<>Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Beta|Nonsense]|text', 'The filter "Beta|Nonsense" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[Beta|Nonsense]|code', 'Filter:CSide');
        Observer.Expect('[Nonsense..Beta]|text', 'The filter "Nonsense..Beta" is not valid for the Bare field on the LT OT Row table. ''Nonsense'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[Nonsense..Beta]|code', 'Filter:CSide');
        Observer.Expect('[-1]|text', 'The filter "-1" is not valid for the Bare field on the LT OT Row table. ''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('[-1]|code', 'Filter:CSide');
        Observer.Expect('[9]', 'ok|count=0|filter=9');
        Observer.Expect('[ ]', 'ok|count=3|filter=');
        Observer.Expect('['' '']|text', 'The filter "'' ''" is not valid for the Bare field on the LT OT Row table. '' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('['' '']|code', 'Filter:CSide');
        Observer.Verify();
    end;
}
