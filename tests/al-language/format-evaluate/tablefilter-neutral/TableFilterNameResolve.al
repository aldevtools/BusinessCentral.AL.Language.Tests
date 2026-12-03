// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 82920-82932, helper codeunit 82933, test codeunit 82934.
// Probe: (AL Runner issue 10179) how Evaluate into a TableFilter field resolves the table part and the field part of the text:
// table by name, by caption (name with an affix, caption without), by caption in another language, by number; a name of one
// table that is the caption of another; two tables that share a prefix or a caption; double and single quotes, case, spaces;
// field by name, by caption, by caption in the session language, by number, by prefix; exact name against a caption of another
// field; the error texts and codes when nothing matches, with return value and as a statement, and what the field holds after a
// failed Evaluate; Format and Format(.., 0, 9) of the result; FieldRef.Value := Text into a TableFilter field.
// The table names in the texts start with "TNR " so that no other table of the app or of Microsoft's apps shares a prefix.
// FACTS

table 82920 "TNR Doc XYZ"
{
    CaptionML = ENU = 'TNR Doc', DEU = 'TNR Beleg';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Document Type"; Integer) { }
        field(3; "Amount XYZ"; Decimal) { CaptionML = ENU = 'Amount', DEU = 'Betrag'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82921 "TNR Holder"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flt; TableFilter) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 82922 "TNR Alpha"
{
    Caption = 'TNR Beta';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "A Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82923 "TNR Beta"
{
    Caption = 'TNR Gamma';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "B Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82924 "TNR Fields"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { Caption = 'Price'; }
        field(3; Price; Integer) { Caption = 'Cost'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82925 "TNR Prefix Long"
{
    Caption = 'TNR Other';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82926 "TNR Dup One"
{
    Caption = 'TNR Dup';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "One Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82927 "TNR Dup Two"
{
    Caption = 'TNR Dup';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Two Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82928 "TNR Ord B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } field(2; "B Field"; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82929 "TNR Ord A"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } field(2; "A Field"; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82930 "TNR Ex Long"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } field(2; "Long Field"; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82931 "TNR Ex"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } field(2; "Short Field"; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 82932 "TNR FOrd"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Rate Two"; Integer) { }
        field(3; Rate; Integer) { }
        field(4; "Mix B"; Integer) { }
        field(5; "Mix A"; Integer) { }
        field(6; "Cap Holder"; Integer) { Caption = 'Zeta Cap'; }
        field(7; "Zeta Name Long"; Integer) { }
        field(8; "Exact Cap"; Integer) { Caption = 'Lambda'; }
        field(9; "Lambda Long"; Integer) { }
        field(10; "Omega Long"; Integer) { }
        field(11; "Exact Omega"; Integer) { Caption = 'Omega'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 82933 "TNR Eval"
{
    procedure Ret(Value: Text): Text
    var
        H: Record "TNR Holder";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := Evaluate(H.Flt, Value);
        exit(Format(Ok) + '|[' + Format(H.Flt) + ']|' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure Ret9(Value: Text): Text
    var
        H: Record "TNR Holder";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := Evaluate(H.Flt, Value, 9);
        exit(Format(Ok) + '|[' + Format(H.Flt) + ']|[' + Format(H.Flt, 0, 9) + ']|' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure Bare(Value: Text): Text
    begin
        ClearLastError();
        asserterror BareInner(Value);
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure BareInner(Value: Text)
    var
        H: Record "TNR Holder";
    begin
        Evaluate(H.Flt, Value);
        Error('noerror:[%1]', Format(H.Flt));
    end;

    procedure ViaFieldRef(Value: Text): Text
    begin
        ClearLastError();
        asserterror FieldRefInner(Value);
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure FieldRefInner(Value: Text)
    var
        H: Record "TNR Holder";
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.GetTable(H);
        FR := RR.Field(2);
        FR.Value := Value;
        Error('noerror:[%1]', Format(FR.Value));
    end;

    // A field that holds a valid filter, then a failing Evaluate with return value: what the field holds after.
    procedure KeepAfterFail(Value: Text): Text
    var
        H: Record "TNR Holder";
        Ok: Boolean;
    begin
        Evaluate(H.Flt, 'TNR Doc XYZ: No.=KEEP');
        Ok := Evaluate(H.Flt, Value);
        exit(Format(Ok) + '|[' + Format(H.Flt) + ']');
    end;
}

codeunit 82934 "TNR Name Resolve Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        E: Codeunit "TNR Eval";

    [Test]
    procedure TableName_Caption_Number()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('name', E.Ret('TNR Doc XYZ: No.=A'));
        Observer.Observe('caption', E.Ret('TNR Doc: No.=A'));
        Observer.Observe('caption_document_type', E.Ret('TNR Doc: Document Type=5'));
        Observer.Observe('caption_deu_in_enu', E.Ret('TNR Beleg: No.=A'));
        Observer.Observe('number', E.Ret('82920: No.=A'));
        Observer.Observe('number_space', E.Ret('82920 : No.=A'));
        Observer.Observe('name_prefix_is_caption', E.Ret('TNR Doc XY: No.=A'));
        Observer.Observe('name_prefix_other', E.Ret('TNR Prefix: No.=A'));
        Observer.Observe('caption_other', E.Ret('TNR Other: No.=A'));
        Observer.Observe('name_long_full', E.Ret('TNR Prefix Long: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure TableName_Collisions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('beta_name_vs_caption', E.Ret('TNR Beta: No.=A'));
        Observer.Observe('beta_field_b', E.Ret('TNR Beta: B Only=1'));
        Observer.Observe('beta_field_a', E.Ret('TNR Beta: A Only=1'));
        Observer.Observe('alpha_name', E.Ret('TNR Alpha: A Only=1'));
        Observer.Observe('gamma_caption', E.Ret('TNR Gamma: B Only=1'));
        Observer.Observe('dup_caption', E.Ret('TNR Dup: No.=A'));
        Observer.Observe('dup_one_name', E.Ret('TNR Dup One: One Only=1'));
        Observer.Finish();
    end;

    [Test]
    procedure TableName_Quotes_Case_Spaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dq_name', E.Ret('"TNR Doc XYZ": No.=A'));
        Observer.Observe('dq_caption', E.Ret('"TNR Doc": No.=A'));
        Observer.Observe('sq_name', E.Ret('''TNR Doc XYZ'': No.=A'));
        Observer.Observe('lower_name', E.Ret('tnr doc xyz: No.=A'));
        Observer.Observe('upper_name', E.Ret('TNR DOC XYZ: No.=A'));
        Observer.Observe('lower_caption', E.Ret('tnr doc: No.=A'));
        Observer.Observe('space_before_colon', E.Ret('TNR Doc XYZ : No.=A'));
        Observer.Observe('two_spaces_before_colon', E.Ret('TNR Doc XYZ  : No.=A'));
        Observer.Observe('leading_space', E.Ret(' TNR Doc XYZ: No.=A'));
        Observer.Observe('trailing_after_value', E.Ret('TNR Doc XYZ: No.=A  '));
        Observer.Observe('caption_space_before_colon', E.Ret('TNR Doc : No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure FieldName_Caption_Forms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('f_name', E.Ret('TNR Doc XYZ: Amount XYZ=5'));
        Observer.Observe('f_caption', E.Ret('TNR Doc XYZ: Amount=5'));
        Observer.Observe('f_caption_lower', E.Ret('TNR Doc XYZ: amount=5'));
        Observer.Observe('f_name_lower', E.Ret('TNR Doc XYZ: amount xyz=5'));
        Observer.Observe('f_dq_caption', E.Ret('TNR Doc XYZ: "Amount"=5'));
        Observer.Observe('f_dq_name', E.Ret('TNR Doc XYZ: "Amount XYZ"=5'));
        Observer.Observe('f_number', E.Ret('TNR Doc XYZ: 3=5'));
        Observer.Observe('f_prefix', E.Ret('TNR Doc XYZ: Amount XY=5'));
        Observer.Observe('f_deu_caption_in_enu', E.Ret('TNR Doc XYZ: Betrag=5'));
        Observer.Observe('f_space_before_eq', E.Ret('TNR Doc XYZ: Amount =5'));
        Observer.Observe('f_space_after_eq', E.Ret('TNR Doc XYZ: Amount= 5'));
        Observer.Observe('f_dq_no_dot', E.Ret('TNR Doc XYZ: "No."=A'));
        Observer.Finish();
    end;

    [Test]
    procedure FieldName_Collisions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('price', E.Ret('TNR Fields: Price=5'));
        Observer.Observe('cost', E.Ret('TNR Fields: Cost=5'));
        Observer.Observe('qty', E.Ret('TNR Fields: Qty=5'));
        Observer.Observe('dq_price', E.Ret('TNR Fields: "Price"=5'));
        Observer.Observe('price_and_qty', E.Ret('TNR Fields: Qty=1,Price=2'));
        Observer.Finish();
    end;

    [Test]
    procedure Format9_And_FieldRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('r9_name', E.Ret9('TNR Doc XYZ: Amount=5'));
        Observer.Observe('r9_caption', E.Ret9('TNR Doc: Amount=5'));
        Observer.Observe('r9_number', E.Ret9('82920: Amount=5'));
        Observer.Observe('fr_name', E.ViaFieldRef('TNR Doc XYZ: Amount=5'));
        Observer.Observe('fr_caption', E.ViaFieldRef('TNR Doc: Amount=5'));
        Observer.Observe('fr_number', E.ViaFieldRef('82920: 3=5'));
        Observer.Observe('fr_unknown', E.ViaFieldRef('TNR Nope: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure NoMatch_RetUnknownName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ret_unknown', E.Ret('TNR Nope: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure NoMatch_BareUnknownName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('bare_unknown', E.Bare('TNR Nope: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure NoMatch_RetUnknownNumber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ret_unknown_number', E.Ret('99499: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure NoMatch_BareUnknownNumber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('bare_unknown_number', E.Bare('99499: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure NoMatch_FieldAndKeep()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('bare_prefix', E.Bare('TNR Doc: Document Type=5'));
        Observer.Observe('ret_unknown_field', E.Ret('TNR Doc XYZ: Nope=1'));
        Observer.Observe('bare_unknown_field', E.Bare('TNR Doc XYZ: Nope=1'));
        Observer.Observe('keep_after_unknown_field', E.KeepAfterFail('TNR Doc XYZ: Nope=1'));
        Observer.Observe('keep_after_unknown_table', E.KeepAfterFail('TNR Nope: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure TableName_PrefixOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ord_prefix_two', E.Ret('TNR Ord: No.=A'));
        Observer.Observe('ex_exact_vs_prefix', E.Ret('TNR Ex: No.=A'));
        Observer.Observe('ex_long_full', E.Ret('TNR Ex Long: No.=A'));
        Observer.Observe('mid_word_prefix', E.Ret('TNR Do: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure TableName_NotPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('substring', E.Ret('Doc XYZ: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure TableName_LongerThanName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('longer', E.Ret('TNR Doc XYZX: No.=A'));
        Observer.Finish();
    end;

    [Test]
    procedure FieldName_PrefixOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rate_exact_vs_prefix', E.Ret('TNR FOrd: Rate=1'));
        Observer.Observe('ra_prefix', E.Ret('TNR FOrd: Ra=1'));
        Observer.Observe('mix_prefix_two', E.Ret('TNR FOrd: Mix=1'));
        Observer.Observe('zeta_caption_vs_name_prefix', E.Ret('TNR FOrd: Zeta=1'));
        Observer.Observe('zeta_cap_exact_caption', E.Ret('TNR FOrd: Zeta Cap=1'));
        Observer.Observe('zeta_ca_caption_prefix', E.Ret('TNR FOrd: Zeta Ca=1'));
        Observer.Observe('lambda_exact_caption_vs_name_prefix', E.Ret('TNR FOrd: Lambda=1'));
        Observer.Observe('cap_holder_name', E.Ret('TNR FOrd: Cap Holder=1'));
        Observer.Observe('omega_exact_caption_vs_lower_name_prefix', E.Ret('TNR FOrd: Omega=1'));
        Observer.Finish();
    end;

    [Test]
    procedure FieldName_NotPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('substring', E.Ret('TNR FOrd: ate Two=1'));
        Observer.Finish();
    end;

    [Test]
    procedure Language_Deu()
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        Observer.Observe('old', Format(Old));
        GlobalLanguage(1031);
        Observer.Observe('now', Format(GlobalLanguage()));
        Observer.Observe('deu_caption', E.Ret('TNR Beleg: No.=A'));
        Observer.Observe('enu_caption', E.Ret('TNR Doc: No.=A'));
        Observer.Observe('name', E.Ret('TNR Doc XYZ: Amount XYZ=5'));
        Observer.Observe('f_deu_caption', E.Ret('TNR Doc XYZ: Betrag=5'));
        Observer.Observe('f_enu_caption', E.Ret('TNR Doc XYZ: Amount=5'));
        Observer.Observe('unknown_field', E.Ret('TNR Doc XYZ: Nope=1'));
        GlobalLanguage(Old);
        Observer.Finish();
    end;
}
