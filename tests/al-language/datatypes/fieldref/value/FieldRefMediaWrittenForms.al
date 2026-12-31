// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: self-contained table 77650, codeunit 77651
// Probe: runner issue 10540 (review of its fix). How a Text reaches a Media or MediaSet field through a FieldRef: from a Variant, a Code
//        inside a Variant, the value of another FieldRef, a literal, a Label and a procedure result; whether FieldRef.Validate runs
//        OnValidate; and what "Tenant Media Set" shows for the media id of a single Media field.
// Facts: a Text or Code inside a Variant raises Evaluate:Argument (value assignment, Value method call and Validate), also for the zero
//        GUID text and the empty text; a Code shows in upper case. BC 27.5 refuses the same cases with the code Argument
//        and the text 'Invalid Conversion. Source: NavVariant, Destination: NavMedia.' (NavMediaSet). A Text written any other way is accepted. FieldRef.Validate of the zero
//        GUID text runs OnValidate, a text that is no GUID raises InvalidGuidFormat before it. A media id is no "Tenant Media Set" ID.
//        A Variant written inside the OnValidate of an outer Text or Variant write raises the same way (Nested_*).
// Measured: BC 28.5 (a standalone app); the corpus CI legs run BC 27, 28 and 29.
// BC versions: 27, 28, 29

table 77650 "LT FMW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Txt; Text[100]) { }
        field(5; Cd; Code[50]) { }
        field(6; Src; Blob) { }
        field(8; Nest; Text[100])
        {
            trigger OnValidate()
            var
                RecRef: RecordRef;
                FR: FieldRef;
                V: Variant;
            begin
                V := '{00000000-0000-0000-0000-000000000000}';
                RecRef.GetTable(Rec);
                FR := RecRef.Field(2);
                if NestAssigns then
                    FR.Validate := V
                else
                    FR.Validate(V);
            end;
        }
        field(9; NestAssigns; Boolean) { }
        field(7; Trig; Media)
        {
            trigger OnValidate()
            begin
                Txt := 'validated';
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 77651 "LT FMW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Zero(): Text
    begin
        exit('{00000000-0000-0000-0000-000000000000}');
    end;

    local procedure NewRow(var Row: Record "LT FMW Row" temporary; var RecRef: RecordRef; var FR: FieldRef; FieldNo: Integer)
    begin
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        RecRef.GetTable(Row);
        FR := RecRef.Field(FieldNo);
    end;

    // An outer FieldRef.Validate of a Text field, written as a Text or as a Variant, whose OnValidate writes a Variant into a Media field.
    local procedure AssertNested(OuterVariant: Boolean; InnerAssigns: Boolean)
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        T: Text;
        V: Variant;
    begin
        Row.Init();
        Row.Id := 1;
        Row.NestAssigns := InnerAssigns;
        Row.Insert();
        RecRef.GetTable(Row);
        FR := RecRef.Field(8);
        T := 'x';
        V := T;
        if OuterVariant then
            asserterror FR.Validate(V)
        else
            asserterror FR.Validate(T);
        AssertEvaluate(Zero(), 'Media');
    end;

    [Test]
    procedure Nested_TextOuter_ValidateCall_Variant()
    begin
        AssertNested(false, false);
    end;

    [Test]
    procedure Nested_TextOuter_ValidateAssign_Variant()
    begin
        AssertNested(false, true);
    end;

    [Test]
    procedure Nested_VariantOuter_ValidateCall_Variant()
    begin
        AssertNested(true, false);
    end;

    [Test]
    procedure Nested_VariantOuter_ValidateAssign_Variant()
    begin
        AssertNested(true, true);
    end;

    local procedure AssertEvaluate(Input: Text; TypeName: Text)
    begin
#if BC28PLUS
        Assert.AreEqual('Evaluate:Argument', GetLastErrorCode(), 'code');
        Assert.AreEqual('The value "' + Input + '" can''t be evaluated into type ' + TypeName + '.', GetLastErrorText(), 'text');
#else
        Assert.AreEqual('Argument', GetLastErrorCode(), 'code');
        Assert.AreEqual('Invalid Conversion. Source: NavVariant, Destination: Nav' + TypeName + '.', GetLastErrorText(), 'text');
#endif
    end;

    [Test]
    procedure Variant_Text_ValueAssign_Media()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        NewRow(Row, RecRef, FR, 2);
        V := Zero();
        asserterror FR.Value := V;
        AssertEvaluate(Zero(), 'Media');
    end;

    [Test]
    procedure Variant_Text_ValueCall_MediaSet()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        NewRow(Row, RecRef, FR, 3);
        V := 'abc';
        asserterror FR.Value(V);
        AssertEvaluate('abc', 'MediaSet');
    end;

    [Test]
    procedure Variant_EmptyText_Validate_Media()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        NewRow(Row, RecRef, FR, 2);
        V := '';
        asserterror FR.Validate(V);
        AssertEvaluate('', 'Media');
    end;

    [Test]
    procedure Variant_Code_ValueAssign_Media()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        V: Variant;
        C: Code[50];
    begin
        NewRow(Row, RecRef, FR, 2);
        C := 'abc';
        V := C;
        asserterror FR.Value := V;
        AssertEvaluate('ABC', 'Media');
    end;

    [Test]
    procedure FieldRefValueOfText_Media()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        Src: FieldRef;
    begin
        NewRow(Row, RecRef, FR, 2);
        Src := RecRef.Field(4);
        Src.Value := Zero();
        FR.Value := Src.Value;
        RecRef.SetTable(Row);
        Assert.IsTrue(IsNullGuid(Row.Pic.MediaId()), 'field');
    end;

    [Test]
    procedure LiteralLabelAndReturn_Media()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
        ZeroLbl: Label '{00000000-0000-0000-0000-000000000000}', Locked = true;
    begin
        NewRow(Row, RecRef, FR, 2);
        FR.Value := '{00000000-0000-0000-0000-000000000000}';
        FR.Validate(ZeroLbl);
        FR.Value(Zero());
        RecRef.SetTable(Row);
        Assert.IsTrue(IsNullGuid(Row.Pic.MediaId()), 'field');
    end;

    [Test]
    procedure Text_Validate_RunsOnValidate()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
    begin
        NewRow(Row, RecRef, FR, 7);
        FR.Validate(Zero());
        RecRef.SetTable(Row);
        Assert.AreEqual('validated', Row.Txt, 'OnValidate');
    end;

    [Test]
    procedure NoGuidText_Validate_RaisesBeforeOnValidate()
    var
        Row: Record "LT FMW Row" temporary;
        RecRef: RecordRef;
        FR: FieldRef;
    begin
        NewRow(Row, RecRef, FR, 7);
        asserterror FR.Validate('abc');
        Assert.AreEqual('InvalidGuidFormat', GetLastErrorCode(), 'code');
        RecRef.SetTable(Row);
        Assert.AreEqual('', Row.Txt, 'OnValidate ran');
    end;

    [Test]
    procedure TenantMediaSet_NewId_MarkedOnly()
    var
        TenantMediaSet: Record "Tenant Media Set";
    begin
        TenantMediaSet.SetRange(ID, CreateGuid());
        TenantMediaSet.MarkedOnly(true);
        Assert.IsTrue(TenantMediaSet.IsEmpty(), 'row');
    end;

    [Test]
    procedure TenantMediaSet_MediaId_NoRow()
    var
        Row: Record "LT FMW Row" temporary;
        TenantMediaSet: Record "Tenant Media Set";
        Outs: OutStream;
        Ins: InStream;
    begin
        Row.Src.CreateOutStream(Outs);
        Outs.WriteText('content');
        Row.Src.CreateInStream(Ins);
        Row.Pic.ImportStream(Ins, 'd');
        TenantMediaSet.SetRange(ID, Row.Pic.MediaId());
        Assert.IsFalse(TenantMediaSet.FindFirst(), 'row');
        Assert.AreEqual(0, TenantMediaSet.Count(), 'count');
    end;
}
