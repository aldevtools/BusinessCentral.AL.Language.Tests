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
// Seen on BC on Linux (standalone app on 27.5, 28.5 and 29.0; this file on 29.0):
// the table part is matched against table NAMES only, never against a caption (not the session-language caption, not
// another language's caption). Order: an exact name (case-insensitive, double
// quotes and surrounding spaces ignored) wins, even over a table with a lower id whose name starts with the text; otherwise the
// table with the lowest id whose name STARTS with the text (also in the middle of a word: "TNR Do"). A table number works. So
// "TNR Doc" finds "TNR Doc XYZ" because it is a prefix of the name, and "TNR Beta" finds table "TNR Beta", not the table whose
// caption is "TNR Beta". Single quotes, a substring that is not a prefix, a text longer than the name and a caption that is no
// name prefix give "The value "<text>" can't be evaluated into type TableFilter." followed by "The metadata object Table -1 was
// not found." (Table <n> for an unknown number), code Evaluate:MetadataNotFound.
// The field part is matched against names and captions (session language): exact name, then exact caption, then the first field
// whose name starts with the text, then the first whose caption starts with it; a field number works. "First" is not the lowest
// field number: it is declaration order, normal fields before FlowFilter fields before FlowFields, base table fields before
// extension fields (see TableFilterNameResolveR1.al; the fields of this file are declared in number order). An unknown field
// gives "The supplied field number '<text>' cannot be found in the '<table caption, session language>' table.",
// code Evaluate:FieldNotFound.
// The error is raised by Evaluate itself; with a return value Evaluate gives false and the field keeps its previous value.
// Format and Format(.., 0, 9) write the table NAME and the field CAPTION of the session language. FieldRef.Value := Text into a
// TableFilter field fails for every text, also a valid one: on 28 and 29 "The value "<text>" can't be evaluated into type
// TableFilter." (Evaluate:Argument), on 27 "The supplied value is not valid." (Argument).
// Measured on 27.5, 28.5 and 29.0 (standalone app, BC on Linux): identical except the FieldRef error text. A one-letter prefix
// ("T") resolved to the Base Application table "Transaction Type"; that depends on Microsoft's tables, so it is not asserted.
// BC versions: 27+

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
        Observer.Expect('name', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('caption', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('caption_document_type', 'Yes|[TNR Doc XYZ: Document Type=5]||');
        Observer.Expect('caption_deu_in_enu', 'No|[]|The value "TNR Beleg: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('number', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('number_space', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('name_prefix_is_caption', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('name_prefix_other', 'Yes|[TNR Prefix Long: No.=A]||');
        Observer.Expect('caption_other', 'No|[]|The value "TNR Other: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('name_long_full', 'Yes|[TNR Prefix Long: No.=A]||');
        Observer.Verify();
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
        Observer.Expect('beta_name_vs_caption', 'Yes|[TNR Beta: No.=A]||');
        Observer.Expect('beta_field_b', 'Yes|[TNR Beta: B Only=1]||');
        Observer.Expect('beta_field_a', 'No|[]|The value "TNR Beta: A Only=1" can''t be evaluated into type TableFilter. The supplied field number ''A Only'' cannot be found in the ''TNR Gamma'' table.|Evaluate:FieldNotFound');
        Observer.Expect('alpha_name', 'Yes|[TNR Alpha: A Only=1]||');
        Observer.Expect('gamma_caption', 'No|[]|The value "TNR Gamma: B Only=1" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('dup_caption', 'Yes|[TNR Dup One: No.=A]||');
        Observer.Expect('dup_one_name', 'Yes|[TNR Dup One: One Only=1]||');
        Observer.Verify();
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
        Observer.Expect('dq_name', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('dq_caption', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('sq_name', 'No|[]|The value "''TNR Doc XYZ'': No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Expect('lower_name', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('upper_name', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('lower_caption', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('space_before_colon', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('two_spaces_before_colon', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('leading_space', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('trailing_after_value', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('caption_space_before_colon', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Verify();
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
        Observer.Expect('f_name', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_caption', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_caption_lower', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_name_lower', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_dq_caption', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_dq_name', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_number', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_prefix', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_deu_caption_in_enu', 'No|[]|The value "TNR Doc XYZ: Betrag=5" can''t be evaluated into type TableFilter. The supplied field number ''Betrag'' cannot be found in the ''TNR Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('f_space_before_eq', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_space_after_eq', 'Yes|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('f_dq_no_dot', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Verify();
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
        Observer.Expect('price', 'Yes|[TNR Fields: Cost=5]||');
        Observer.Expect('cost', 'Yes|[TNR Fields: Cost=5]||');
        Observer.Expect('qty', 'Yes|[TNR Fields: Price=5]||');
        Observer.Expect('dq_price', 'Yes|[TNR Fields: Cost=5]||');
        Observer.Expect('price_and_qty', 'Yes|[TNR Fields: Price=1,Cost=2]||');
        Observer.Verify();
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
        Observer.Expect('r9_name', 'Yes|[TNR Doc XYZ: Amount=5]|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('r9_caption', 'Yes|[TNR Doc XYZ: Amount=5]|[TNR Doc XYZ: Amount=5]||');
        Observer.Expect('r9_number', 'Yes|[TNR Doc XYZ: Amount=5]|[TNR Doc XYZ: Amount=5]||');
#if BC28PLUS
        Observer.Expect('fr_name', 'The value "TNR Doc XYZ: Amount=5" can''t be evaluated into type TableFilter.|Evaluate:Argument');
        Observer.Expect('fr_caption', 'The value "TNR Doc: Amount=5" can''t be evaluated into type TableFilter.|Evaluate:Argument');
        Observer.Expect('fr_number', 'The value "82920: 3=5" can''t be evaluated into type TableFilter.|Evaluate:Argument');
        Observer.Expect('fr_unknown', 'The value "TNR Nope: No.=A" can''t be evaluated into type TableFilter.|Evaluate:Argument');
#else
        Observer.Expect('fr_name', 'The supplied value is not valid.|Argument');
        Observer.Expect('fr_caption', 'The supplied value is not valid.|Argument');
        Observer.Expect('fr_number', 'The supplied value is not valid.|Argument');
        Observer.Expect('fr_unknown', 'The supplied value is not valid.|Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoMatch_RetUnknownName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ret_unknown', E.Ret('TNR Nope: No.=A'));
        Observer.Expect('ret_unknown', 'No|[]|The value "TNR Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure NoMatch_BareUnknownName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('bare_unknown', E.Bare('TNR Nope: No.=A'));
        Observer.Expect('bare_unknown', 'The value "TNR Nope: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure NoMatch_RetUnknownNumber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ret_unknown_number', E.Ret('99499: No.=A'));
        Observer.Expect('ret_unknown_number', 'No|[]|The value "99499: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure NoMatch_BareUnknownNumber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('bare_unknown_number', E.Bare('99499: No.=A'));
        Observer.Expect('bare_unknown_number', 'The value "99499: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table 99499 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99499 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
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
        Observer.Expect('bare_prefix', 'noerror:[TNR Doc XYZ: Document Type=5]|Dialog');
        Observer.Expect('ret_unknown_field', 'No|[]|The value "TNR Doc XYZ: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNR Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('bare_unknown_field', 'The value "TNR Doc XYZ: Nope=1" can''t be evaluated into type TableFilter. The supplied field number ''Nope'' cannot be found in the ''TNR Doc'' table.|Evaluate:FieldNotFound');
        Observer.Expect('keep_after_unknown_field', 'No|[TNR Doc XYZ: No.=KEEP]');
        Observer.Expect('keep_after_unknown_table', 'No|[TNR Doc XYZ: No.=KEEP]');
        Observer.Verify();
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
        Observer.Expect('ord_prefix_two', 'Yes|[TNR Ord B: No.=A]||');
        Observer.Expect('ex_exact_vs_prefix', 'Yes|[TNR Ex: No.=A]||');
        Observer.Expect('ex_long_full', 'Yes|[TNR Ex Long: No.=A]||');
        Observer.Expect('mid_word_prefix', 'Yes|[TNR Doc XYZ: No.=A]||');
        Observer.Verify();
    end;

    [Test]
    procedure TableName_NotPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('substring', E.Ret('Doc XYZ: No.=A'));
        Observer.Expect('substring', 'No|[]|The value "Doc XYZ: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure TableName_LongerThanName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('longer', E.Ret('TNR Doc XYZX: No.=A'));
        Observer.Expect('longer', 'No|[]|The value "TNR Doc XYZX: No.=A" can''t be evaluated into type TableFilter. \      The metadata object Table -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    |Evaluate:MetadataNotFound');
        Observer.Verify();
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
        Observer.Expect('rate_exact_vs_prefix', 'Yes|[TNR FOrd: Rate=1]||');
        Observer.Expect('ra_prefix', 'Yes|[TNR FOrd: Rate Two=1]||');
        Observer.Expect('mix_prefix_two', 'Yes|[TNR FOrd: Mix B=1]||');
        Observer.Expect('zeta_caption_vs_name_prefix', 'Yes|[TNR FOrd: Zeta Name Long=1]||');
        Observer.Expect('zeta_cap_exact_caption', 'Yes|[TNR FOrd: Zeta Cap=1]||');
        Observer.Expect('zeta_ca_caption_prefix', 'Yes|[TNR FOrd: Zeta Cap=1]||');
        Observer.Expect('lambda_exact_caption_vs_name_prefix', 'Yes|[TNR FOrd: Lambda=1]||');
        Observer.Expect('cap_holder_name', 'Yes|[TNR FOrd: Zeta Cap=1]||');
        Observer.Expect('omega_exact_caption_vs_lower_name_prefix', 'Yes|[TNR FOrd: Omega=1]||');
        Observer.Verify();
    end;

    [Test]
    procedure FieldName_NotPrefix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('substring', E.Ret('TNR FOrd: ate Two=1'));
        Observer.Expect('substring', 'No|[]|The value "TNR FOrd: ate Two=1" can''t be evaluated into type TableFilter. The supplied field number ''ate Two'' cannot be found in the ''TNR FOrd'' table.|Evaluate:FieldNotFound');
        Observer.Verify();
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
        Observer.Expect('old', '1033');
        Observer.Expect('now', '1031');
        Observer.Expect('deu_caption', 'Nein|[]|Der Wert "TNR Beleg: No.=A" kann nicht ausgewertet werden in den Typ TableFilter. \      Das Metadatenobjekt Table -1 wurde nicht gefunden.\      Die Anwendung ist möglicherweise nicht mit dem aktuellen Compiler kompatibel. Bitte heben Sie die Veröffentlichung der Anwendung, die das Anwendungsobjekt Table -1 enthält, auf, und veröffentlichen Sie sie erneut. \      Oder führen Sie ein technisches Upgrade der Anwendungsdatenbank mit gesetztem „Force“-Flag aus.\    |Evaluate:MetadataNotFound');
        Observer.Expect('enu_caption', 'Ja|[TNR Doc XYZ: No.=A]||');
        Observer.Expect('name', 'Ja|[TNR Doc XYZ: Betrag=5]||');
        Observer.Expect('f_deu_caption', 'Ja|[TNR Doc XYZ: Betrag=5]||');
        Observer.Expect('f_enu_caption', 'Ja|[TNR Doc XYZ: Betrag=5]||');
        Observer.Expect('unknown_field', 'Nein|[]|Der Wert "TNR Doc XYZ: Nope=1" kann nicht ausgewertet werden in den Typ TableFilter. Die angegebene Feldnummer ''Nope'' kann in der Tabelle ''TNR Beleg'' nicht gefunden werden.|Evaluate:FieldNotFound');
        Observer.Verify();
    end;
}
