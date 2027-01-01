// Format of an Option with the members of the system option FieldClass (Normal, FlowField, FlowFilter), and of
// options beside it: other member names, captions, an enum, other system member lists.
// A joined expected value reads: Format(V) | Format(V, 0, 1) | Format(V, 0, 2) | Format(V, 0, 9).
// <Text> and <Number> are asserted in tests of their own. Measured on BC 28.5.
// Not measured: the error text of a <Text> or <Number> that raises.
table 74169 "FormatOptionFieldClass Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; FC; Option) { OptionMembers = Normal,FlowField,FlowFilter; }
        field(3; Other; Option) { OptionMembers = Aa,Bb,Cc; }
        field(4; Cap; Option) { OptionMembers = Normal,FlowField,FlowFilter; OptionCaption = 'One,Two,Three'; }
        field(5; EmptyCap; Option) { OptionMembers = Normal,FlowField,FlowFilter; OptionCaption = ''; }
        field(6; FewCap; Option) { OptionMembers = Normal,FlowField,FlowFilter; OptionCaption = 'One'; }
        field(7; E; Enum "FormatOptionFieldClass Enum") { }
        field(8; Act; Option) { OptionMembers = OK,Cancel,LookupOK,LookupCancel,Yes,No,RunObject,RunSystem; }
        field(9; Iso; Option) { OptionMembers = Default,ReadUncommitted,ReadCommitted,RepeatableRead,UpdLock; }
        field(10; Obj; Option) { OptionMembers = TableData,Table,,Report,,Codeunit,XMLport,MenuSuite,Page,Query,System,FieldNumber; }
        field(11; Look; Option)
        {
            OptionMembers = Normal,FlowField,FlowFilter;
            FieldClass = FlowField;
            CalcFormula = lookup("FormatOptionFieldClass Row".FC where("No." = field("No.")));
        }
        field(12; Seen; Text[250]) { }
        field(13; Trig; Option)
        {
            OptionMembers = Normal,FlowField,FlowFilter;

            trigger OnValidate()
            begin
                Seen := Format(xRec.Trig, 0, 2) + ',' + Format(xRec.Trig, 0, 9) + ',' + Format(Trig, 0, 9);
            end;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

enum 74160 "FormatOptionFieldClass Enum"
{
    value(0; Normal) { }
    value(1; FlowField) { }
    value(2; FlowFilter) { }
}

codeunit 74168 "FormatOptionFieldClass Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure DirectFC()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('FlowField|FlowField|1|1', Format(Row.FC) + '|' + Format(Row.FC, 0, 1) + '|' + Format(Row.FC, 0, 2) + '|' + Format(Row.FC, 0, 9), 'FC');
    end;

    [Test]
    procedure DirectOther()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('Bb|Bb|1|1', Format(Row.Other) + '|' + Format(Row.Other, 0, 1) + '|' + Format(Row.Other, 0, 2) + '|' + Format(Row.Other, 0, 9), 'Other');
    end;

    [Test]
    procedure DirectCap()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('Two|Two|1|1', Format(Row.Cap) + '|' + Format(Row.Cap, 0, 1) + '|' + Format(Row.Cap, 0, 2) + '|' + Format(Row.Cap, 0, 9), 'Cap');
    end;

    [Test]
    procedure DirectEmptyCap()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('FlowField|FlowField|1|1', Format(Row.EmptyCap) + '|' + Format(Row.EmptyCap, 0, 1) + '|' + Format(Row.EmptyCap, 0, 2) + '|' + Format(Row.EmptyCap, 0, 9), 'EmptyCap');
    end;

    [Test]
    procedure DirectFewCap()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('FlowField|FlowField|1|1', Format(Row.FewCap) + '|' + Format(Row.FewCap, 0, 1) + '|' + Format(Row.FewCap, 0, 2) + '|' + Format(Row.FewCap, 0, 9), 'FewCap');
    end;

    [Test]
    procedure DirectE()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('FlowField|FlowField|1|1', Format(Row.E) + '|' + Format(Row.E, 0, 1) + '|' + Format(Row.E, 0, 2) + '|' + Format(Row.E, 0, 9), 'E');
    end;

    [Test]
    procedure DirectAct()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('Cancel|Cancel|1|1', Format(Row.Act) + '|' + Format(Row.Act, 0, 1) + '|' + Format(Row.Act, 0, 2) + '|' + Format(Row.Act, 0, 9), 'Act');
    end;

    [Test]
    procedure DirectIso()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('ReadUncommitted|ReadUncommitted|1|1', Format(Row.Iso) + '|' + Format(Row.Iso, 0, 1) + '|' + Format(Row.Iso, 0, 2) + '|' + Format(Row.Iso, 0, 9), 'Iso');
    end;

    [Test]
    procedure DirectObj()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('Table|Table|1|1', Format(Row.Obj) + '|' + Format(Row.Obj, 0, 1) + '|' + Format(Row.Obj, 0, 2) + '|' + Format(Row.Obj, 0, 9), 'Obj');
    end;

    [Test]
    procedure DirectFCTextElement()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('FlowField', Format(Row.FC, 0, '<Text>'), '<Text>');
    end;

    [Test]
    procedure DirectFCNumberElement()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('1', Format(Row.FC, 0, '<Number>'), '<Number>');
    end;

    [Test]
    procedure VariantFC()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.FC;
        Formats(Value, 'FlowField|FlowField|1|1');
    end;

    [Test]
    procedure VariantFCTextElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.FC;
        Element(Value, '<Text>', 'FlowField');
    end;

    [Test]
    procedure VariantFCNumberElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.FC;
        Element(Value, '<Number>', '1');
    end;

    [Test]
    procedure VariantOther()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Other;
        Formats(Value, 'Bb|Bb|1|1');
    end;

    [Test]
    procedure VariantOtherTextElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Other;
        Element(Value, '<Text>', 'Bb');
    end;

    [Test]
    procedure VariantOtherNumberElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Other;
        Element(Value, '<Number>', '1');
    end;

    [Test]
    procedure VariantAct()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Act;
        Formats(Value, 'Cancel|Cancel|1|1');
    end;

    [Test]
    procedure VariantActTextElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Act;
        Element(Value, '<Text>', 'Cancel');
    end;

    [Test]
    procedure VariantActNumberElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Act;
        Element(Value, '<Number>', '1');
    end;

    [Test]
    procedure VariantIso()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Iso;
        Formats(Value, 'ReadUncommitted|ReadUncommitted|1|1');
    end;

    [Test]
    procedure VariantIsoTextElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Iso;
        Element(Value, '<Text>', 'ReadUncommitted');
    end;

    [Test]
    procedure VariantIsoNumberElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        Value: Variant;
    begin
        InsertRow(Row);
        Value := Row.Iso;
        Element(Value, '<Number>', '1');
    end;

    [Test]
    procedure LocalVariable()
    var
        Loc: Option Normal,FlowField,FlowFilter;
    begin
        Loc := Loc::FlowField;
        Assert.AreEqual('FlowField|FlowField|1|1', Format(Loc) + '|' + Format(Loc, 0, 1) + '|' + Format(Loc, 0, 2) + '|' + Format(Loc, 0, 9), 'local');
    end;

    [Test]
    procedure LocalVariableInVariant()
    var
        Loc: Option Normal,FlowField,FlowFilter;
        Value: Variant;
    begin
        Loc := Loc::FlowField;
        Value := Loc;
        Formats(Value, 'FlowField|FlowField|1|1');
    end;

    [Test]
    procedure LocalVariableInVariantTextElement()
    var
        Loc: Option Normal,FlowField,FlowFilter;
        Value: Variant;
    begin
        Loc := Loc::FlowField;
        Value := Loc;
        Element(Value, '<Text>', 'FlowField');
    end;

    [Test]
    procedure LocalVariableInVariantNumberElement()
    var
        Loc: Option Normal,FlowField,FlowFilter;
        Value: Variant;
    begin
        Loc := Loc::FlowField;
        Value := Loc;
        Element(Value, '<Number>', '1');
    end;

    [Test]
    procedure TemporaryRecordField()
    var
        Row: Record "FormatOptionFieldClass Row";
        TempRow: Record "FormatOptionFieldClass Row" temporary;
    begin
        InsertRow(Row);
        TempRow := Row;
        TempRow.Insert();
        TempRow.FindFirst();
        Assert.AreEqual('1|1', Format(TempRow.FC, 0, 2) + '|' + Format(TempRow.FC, 0, 9), 'temporary');
    end;

    [Test]
    procedure FieldRefValue()
    var
        Row: Record "FormatOptionFieldClass Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        InsertRow(Row);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        Assert.AreEqual('FlowField|FlowField|1|1', Format(FldRef.Value) + '|' + Format(FldRef.Value, 0, 1) + '|' + Format(FldRef.Value, 0, 2) + '|' + Format(FldRef.Value, 0, 9), 'FieldRef.Value');
    end;

    [Test]
    procedure FieldRefValueInVariant()
    var
        Row: Record "FormatOptionFieldClass Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        InsertRow(Row);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        Value := FldRef.Value;
        Formats(Value, 'FlowField|FlowField|1|1');
    end;

    [Test]
    procedure FieldRefValueInVariantTextElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        InsertRow(Row);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        Value := FldRef.Value;
        Element(Value, '<Text>', 'FlowField');
    end;

    [Test]
    procedure FieldRefValueInVariantNumberElement()
    var
        Row: Record "FormatOptionFieldClass Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        InsertRow(Row);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        Value := FldRef.Value;
        Element(Value, '<Number>', '1');
    end;

    [Test]
    procedure FieldRefItself()
    var
        Row: Record "FormatOptionFieldClass Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        InsertRow(Row);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        Assert.AreEqual('FlowField|1|1', Format(FldRef) + '|' + Format(FldRef, 0, 2) + '|' + Format(FldRef, 0, 9), 'FieldRef');
    end;

    [Test]
    procedure FlowFieldAfterCalcFields()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        InsertRow(Row);
        Row.CalcFields(Look);
        Assert.AreEqual('FlowField|1|1', Format(Row.Look) + '|' + Format(Row.Look, 0, 2) + '|' + Format(Row.Look, 0, 9), 'FlowField');
    end;

    [Test]
    procedure OnValidateXRecAndRec()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        InsertRow(Row);
        Row.Validate(Trig, Row.Trig::FlowFilter);
        Assert.AreEqual('1,1,2', Row.Seen, 'xRec.Trig 2, xRec.Trig 9, Trig 9');
    end;

    [Test]
    procedure OptionParameter()
    var
        Row: Record "FormatOptionFieldClass Row";
    begin
        Fill(Row);
        Assert.AreEqual('1|1', ParamFormats(Row.FC), 'parameter');
    end;

    [Test]
    procedure FieldClassVariable()
    var
        Class: FieldClass;
    begin
        Class := Class::FlowField;
        Assert.AreEqual('FlowField|FlowField|FlowField|FlowField', Format(Class) + '|' + Format(Class, 0, 1) + '|' + Format(Class, 0, 2) + '|' + Format(Class, 0, 9), 'FieldClass');
    end;

    [Test]
    procedure FieldClassLiteral()
    begin
        Assert.AreEqual('FlowField|FlowField', Format(FieldClass::FlowField, 0, 2) + '|' + Format(FieldClass::FlowField, 0, 9), 'literal');
    end;

    [Test]
    procedure FieldClassInVariant()
    var
        Class: FieldClass;
        Value: Variant;
    begin
        Class := Class::FlowField;
        Value := Class;
        Formats(Value, 'FlowField|FlowField|FlowField|FlowField');
    end;

    [Test]
    procedure FieldClassInVariantTextElement()
    var
        Class: FieldClass;
        Value: Variant;
    begin
        Class := Class::FlowField;
        Value := Class;
        ElementRaises(Value, '<Text>');
    end;

    [Test]
    procedure FieldClassInVariantNumberElement()
    var
        Class: FieldClass;
        Value: Variant;
    begin
        Class := Class::FlowField;
        Value := Class;
        ElementRaises(Value, '<Number>');
    end;

    [Test]
    procedure FieldRefClass()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.Open(Database::"FormatOptionFieldClass Row");
        FldRef := RecRef.Field(11);
        Assert.AreEqual('FlowField|FlowField|FlowField', Format(FldRef.Class) + '|' + Format(FldRef.Class, 0, 2) + '|' + Format(FldRef.Class, 0, 9), 'Class');
    end;

    [Test]
    procedure FieldRefClassInVariant()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        RecRef.Open(Database::"FormatOptionFieldClass Row");
        FldRef := RecRef.Field(11);
        Value := FldRef.Class;
        Formats(Value, 'FlowField|FlowField|FlowField|FlowField');
    end;

    [Test]
    procedure FieldRefClassInVariantTextElement()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        RecRef.Open(Database::"FormatOptionFieldClass Row");
        FldRef := RecRef.Field(11);
        Value := FldRef.Class;
        ElementRaises(Value, '<Text>');
    end;

    [Test]
    procedure FieldRefClassInVariantNumberElement()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        RecRef.Open(Database::"FormatOptionFieldClass Row");
        FldRef := RecRef.Field(11);
        Value := FldRef.Class;
        ElementRaises(Value, '<Number>');
    end;

    [Test]
    procedure FieldClassParameter()
    var
        Class: FieldClass;
    begin
        Class := Class::FlowField;
        Assert.AreEqual('FlowField|FlowField', ClassParamFormats(Class), 'parameter');
    end;

    [Test]
    procedure FieldClassReturnValue()
    begin
        Assert.AreEqual('FlowFilter|FlowFilter', Format(ClassReturn(), 0, 2) + '|' + Format(ClassReturn(), 0, 9), 'return value');
    end;

    [Test]
    procedure FieldTableClassDirect()
    var
        FieldRow: Record Field;
    begin
        FieldRow.Get(Database::"FormatOptionFieldClass Row", 2);
        Assert.AreEqual('Normal|0|0', Format(FieldRow.Class) + '|' + Format(FieldRow.Class, 0, 2) + '|' + Format(FieldRow.Class, 0, 9), 'direct');
    end;

    [Test]
    procedure FieldTableClassInVariant()
    var
        FieldRow: Record Field;
        Value: Variant;
    begin
        FieldRow.Get(Database::"FormatOptionFieldClass Row", 2);
        Value := FieldRow.Class;
        ClassColumn(Value, 'Normal|0|0');
    end;

    [Test]
    procedure FieldTableClassAsParameter()
    var
        FieldRow: Record Field;
    begin
        FieldRow.Get(Database::"FormatOptionFieldClass Row", 2);
        ClassColumn(FieldRow.Class, 'Normal|0|0');
    end;

    [Test]
    procedure FieldTableClassFieldRef()
    var
        FieldRow: Record Field;
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        FieldRow.Get(Database::"FormatOptionFieldClass Row", 2);
        RecRef.GetTable(FieldRow);
        ClassColumn(RecRef.Field(FieldRow.FieldNo(Class)).Value, 'Normal|0|0');
    end;

    [Test]
    procedure FieldTableClassFieldRefInVar()
    var
        FieldRow: Record Field;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        FieldRow.Get(Database::"FormatOptionFieldClass Row", 2);
        RecRef.GetTable(FieldRow);
        Value := RecRef.Field(FieldRow.FieldNo(Class)).Value;
        ClassColumn(Value, 'Normal|0|0');
    end;

    local procedure ClassColumn(Value: Variant; Expected: Text)
    begin
        Assert.AreEqual(Expected, Format(Value) + '|' + Format(Value, 0, 2) + '|' + Format(Value, 0, 9), 'Field.Class');
    end;

    local procedure Fill(var Row: Record "FormatOptionFieldClass Row")
    begin
        Row."No." := 1;
        Row.FC := Row.FC::FlowField;
        Row.Other := Row.Other::Bb;
        Row.Cap := Row.Cap::FlowField;
        Row.EmptyCap := Row.EmptyCap::FlowField;
        Row.FewCap := Row.FewCap::FlowField;
        Row.E := Row.E::FlowField;
        Row.Act := Row.Act::Cancel;
        Row.Iso := Row.Iso::ReadUncommitted;
        Row.Obj := Row.Obj::Table;
        Row.Trig := Row.Trig::FlowField;
    end;

    local procedure InsertRow(var Row: Record "FormatOptionFieldClass Row")
    begin
        Row.DeleteAll();
        Fill(Row);
        Row.Insert();
    end;

    local procedure Formats(Value: Variant; Expected: Text)
    begin
        Assert.AreEqual(
          Expected,
          Format(Value) + '|' + Format(Value, 0, 1) + '|' + Format(Value, 0, 2) + '|' + Format(Value, 0, 9), 'formats');
    end;

    local procedure Element(Value: Variant; FormatString: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Format(Value, 0, FormatString), FormatString);
    end;

    local procedure ElementRaises(Value: Variant; FormatString: Text)
    var
        Result: Text;
    begin
        asserterror Result := Format(Value, 0, FormatString);
    end;

    local procedure ParamFormats(Value: Option Normal,FlowField,FlowFilter): Text
    begin
        exit(Format(Value, 0, 2) + '|' + Format(Value, 0, 9));
    end;

    local procedure ClassParamFormats(Value: FieldClass): Text
    begin
        exit(Format(Value, 0, 2) + '|' + Format(Value, 0, 9));
    end;

    local procedure ClassReturn(): FieldClass
    begin
        exit(FieldClass::FlowFilter);
    end;
}
