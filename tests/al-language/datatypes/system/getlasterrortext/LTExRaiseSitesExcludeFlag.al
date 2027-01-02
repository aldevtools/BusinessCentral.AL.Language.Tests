// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 76145, 76146 and codeunit 76147
// Probe: al-runner issue 10599. Measured on BC 27.5, 28.5 and 29.0 (Linux container).
// Facts: GetLastErrorText(true), GetLastErrorText(false) and GetLastErrorCode after runtime errors, caught by asserterror and
// by a TryFunction. The flag leaves the text as it is for NotInitialized (OutStream, InStream, FieldRef, KeyRef), Conversion
// (JsonToken.As*, JsonValue.As*), IndexOutOfBounds (JsonArray, AL array, FieldIndex, KeyIndex), FieldNotFound and
// RenameArgument. It answers the not-classified text for DB:Ok of CalcFields on a normal field, and replaces the values by
// <redacted> for OutsidePermittedRange, StringLengthExceeded and Evaluate:Format. RecordRef.Rename is a write, so a
// TryFunction cannot hold it (no TryFunction form of the Rename cells). Field(0), FieldIndex(0) and AsBoolean of the number 5
// raise nothing.
// BC versions: 27, 28, 29 (RecRefRename_text_for_integer differs on 27)

// local object: the raising calls need their own normal, FlowField and composite-key fields
table 76145 "LT EXS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; Qty; Integer) { }
        field(5; "Flow Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT EXS Pair");
        }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

table 76146 "LT EXS Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; No; Integer) { }
    }

    keys { key(PK; Code, No) { Clustered = true; } }
}

codeunit 76147 "LT EXS Raise Sites"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Forms(Name: Text)
    begin
        Observer.Observe(Name + '_true', GetLastErrorText(true));
        Observer.Observe(Name + '_false', GetLastErrorText(false));
        Observer.Observe(Name + '_code', GetLastErrorCode());
        ClearLastError();
    end;

    local procedure Tok(Source: Text) T: JsonToken
    begin
        T.ReadFrom(Source);
    end;

    local procedure Two() Arr: JsonArray
    begin
        Arr.Add(1);
        Arr.Add(2);
    end;

    local procedure Three(): Integer
    begin
        exit(3);
    end;

    local procedure Opened(var Ref: RecordRef): RecordRef
    begin
        Ref.Open(Database::"LT EXS Row");
        exit(Ref);
    end;

    local procedure FRefOf(var Ref: RecordRef; No: Integer): FieldRef
    begin
        Ref.Open(Database::"LT EXS Row");
        exit(Ref.Field(No));
    end;

    local procedure Seed()
    var
        Row: Record "LT EXS Row";
        Pair: Record "LT EXS Pair";
    begin
        Row.DeleteAll();
        Row.Code := 'A';
        Row.Insert();
        Pair.DeleteAll();
        Pair.Code := 'A';
        Pair.No := 1;
        Pair.Insert();
        Commit();
    end;

    local procedure Existing(var Ref: RecordRef): RecordRef
    var
        Row: Record "LT EXS Row";
    begin
        Row.Get('A');
        Ref.GetTable(Row);
        exit(Ref);
    end;

    local procedure ExistingPair(var Ref: RecordRef): RecordRef
    var
        Pair: Record "LT EXS Pair";
    begin
        Pair.Get('A', 1);
        Ref.GetTable(Pair);
        exit(Ref);
    end;

    local procedure ExistingTemp(var Ref: RecordRef): RecordRef
    var
        TempRow: Record "LT EXS Row" temporary;
    begin
        Ref.Open(Database::"LT EXS Row", true);
        Ref.Field(1).Value := 'A';
        Ref.Insert();
        exit(Ref);
    end;

    local procedure OpenedTemp(var Ref: RecordRef): RecordRef
    begin
        Ref.Open(Database::"LT EXS Row", true);
        exit(Ref);
    end;

    local procedure RaiseCalcFieldsNormal(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'record_decimal':
                Row.CalcFields(Amount);
            'record_integer':
                Row.CalcFields(Qty);
            'record_text':
                Row.CalcFields(Name);
            'flow_then_normal':
                Row.CalcFields("Flow Count", Amount);
            'fieldref_calcfield':
                FRefOf(Ref, 3).CalcField();
        end;
    end;

    [TryFunction]
    local procedure TryCalcFieldsNormal(Cell: Text)
    begin
        RaiseCalcFieldsNormal(Cell);
    end;

    local procedure RaiseOutStreamUncreated(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'writetext':
                OutS.WriteText('x');
            'writetext_noarg':
                OutS.WriteText();
            'write_integer':
                OutS.Write(5);
            'write_text':
                OutS.Write('x');
        end;
    end;

    [TryFunction]
    local procedure TryOutStreamUncreated(Cell: Text)
    begin
        RaiseOutStreamUncreated(Cell);
    end;

    local procedure RaiseInStreamUncreated(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'readtext':
                InS.ReadText(Txt);
            'read_integer':
                InS.Read(Int);
            'copystream':
                CopyStream(OutS, InS);
        end;
    end;

    [TryFunction]
    local procedure TryInStreamUncreated(Cell: Text)
    begin
        RaiseInStreamUncreated(Cell);
    end;

    local procedure RaiseFieldRefUninit(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'name':
                Txt := FRef.Name();
            'value':
                Txt := Format(FRef.Value());
            'keyref_fieldcount':
                Int := KRef.FieldCount();
        end;
    end;

    [TryFunction]
    local procedure TryFieldRefUninit(Cell: Text)
    begin
        RaiseFieldRefUninit(Cell);
    end;

    local procedure RaiseJsonTokenAs(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'value_asobject':
                Obj := Tok('5').AsObject();
            'value_asarray':
                Arr := Tok('5').AsArray();
            'object_asvalue':
                JVal := Tok('{}').AsValue();
            'array_asobject':
                Obj := Tok('[]').AsObject();
            'object_asarray':
                Arr := Tok('{}').AsArray();
            'array_asvalue':
                JVal := Tok('[]').AsValue();
        end;
    end;

    [TryFunction]
    local procedure TryJsonTokenAs(Cell: Text)
    begin
        RaiseJsonTokenAs(Cell);
    end;

    local procedure RaiseJsonValueAs(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'text_asinteger':
                Int := Tok('"abc"').AsValue().AsInteger();
            'number_asboolean':
                Flag := Tok('5').AsValue().AsBoolean();
            'text_asdate':
                Dt := Tok('"abc"').AsValue().AsDate();
            'text_asboolean':
                Flag := Tok('"abc"').AsValue().AsBoolean();
            'text_asdecimal':
                Dec := Tok('"abc"').AsValue().AsDecimal();
            'null_asinteger':
                Int := Tok('null').AsValue().AsInteger();
        end;
    end;

    [TryFunction]
    local procedure TryJsonValueAs(Cell: Text)
    begin
        RaiseJsonValueAs(Cell);
    end;

    local procedure RaiseJsonArrayIndex(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'get_empty':
                Arr.Get(3, T);
            'get_negative':
                Arr.Get(-1, T);
            'get_past_end':
                Two().Get(2, T);
            'removeat_empty':
                Arr.RemoveAt(0);
            'set_empty':
                Arr.Set(0, 1);
            'insert_past_end':
                Arr.Insert(3, 1);
        end;
    end;

    [TryFunction]
    local procedure TryJsonArrayIndex(Cell: Text)
    begin
        RaiseJsonArrayIndex(Cell);
    end;

    local procedure RaiseArrayIndex(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'read_high':
                Int := Ints[Three() + 1];
            'write_high':
                Ints[Three() + 1] := 1;
            'read_zero':
                Int := Ints[Three() - 3];
            'text_index_zero':
                Txt := Format(Word[Three() - 3]);
        end;
    end;

    [TryFunction]
    local procedure TryArrayIndex(Cell: Text)
    begin
        RaiseArrayIndex(Cell);
    end;

    local procedure RaiseRecRefFieldNotFound(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'field_999':
                FRef := Opened(Ref).Field(999);
            'field_0':
                FRef := Opened(Ref).Field(0);
            'field_negative':
                FRef := Opened(Ref).Field(-1);
            'fieldindex_999':
                FRef := Opened(Ref).FieldIndex(999);
            'fieldindex_0':
                FRef := Opened(Ref).FieldIndex(0);
            'keyindex_99':
                KRef := Opened(Ref).KeyIndex(99);
            'field_999_temporary':
                FRef := OpenedTemp(Ref).Field(999);
        end;
    end;

    [TryFunction]
    local procedure TryRecRefFieldNotFound(Cell: Text)
    begin
        RaiseRecRefFieldNotFound(Cell);
    end;

    local procedure RaiseRecRefRename(Cell: Text)
    var
        Row: Record "LT EXS Row";
        Ref: RecordRef;
        FRef: FieldRef;
        KRef: KeyRef;
        OutS: OutStream;
        InS: InStream;
        Obj: JsonObject;
        Arr: JsonArray;
        JVal: JsonValue;
        T: JsonToken;
        Ints: array[3] of Integer;
        Txt: Text;
        Int: Integer;
        Flag: Boolean;
        Dt: Date;
        Dec: Decimal;
        Word: Text[10];
    begin
        Word := 'abc';
        case Cell of
            'too_many':
                Existing(Ref).Rename('B', 2);
            'two_too_many':
                Existing(Ref).Rename('B', 2, 3);
            'composite_too_many':
                ExistingPair(Ref).Rename('B', 2, 3);
            'temporary_too_many':
                ExistingTemp(Ref).Rename('B', 2);
            'too_long':
                Existing(Ref).Rename('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
            'text_for_integer':
                ExistingPair(Ref).Rename('B', 'x');
        end;
    end;

    [TryFunction]
    local procedure TryRecRefRename(Cell: Text)
    begin
        RaiseRecRefRename(Cell);
    end;

    [Test]
    procedure CalcFieldsNormal_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseCalcFieldsNormal('record_decimal');
        Forms('record_decimal');
        asserterror RaiseCalcFieldsNormal('record_integer');
        Forms('record_integer');
        asserterror RaiseCalcFieldsNormal('record_text');
        Forms('record_text');
        asserterror RaiseCalcFieldsNormal('flow_then_normal');
        Forms('flow_then_normal');
        asserterror RaiseCalcFieldsNormal('fieldref_calcfield');
        Forms('fieldref_calcfield');
        Observer.Expect('record_decimal_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('record_decimal_false', 'The Amount field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('record_decimal_code', 'DB:Ok');
        Observer.Expect('record_integer_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('record_integer_false', 'The Qty field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('record_integer_code', 'DB:Ok');
        Observer.Expect('record_text_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('record_text_false', 'The Name field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('record_text_code', 'DB:Ok');
        Observer.Expect('flow_then_normal_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('flow_then_normal_false', 'The Amount field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('flow_then_normal_code', 'DB:Ok');
        Observer.Expect('fieldref_calcfield_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('fieldref_calcfield_false', 'The Amount field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('fieldref_calcfield_code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsNormal_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('record_decimal_tryok', Format(TryCalcFieldsNormal('record_decimal'), 0, 9));
        Forms('record_decimal');
        ClearLastError();
        Observer.Observe('record_integer_tryok', Format(TryCalcFieldsNormal('record_integer'), 0, 9));
        Forms('record_integer');
        ClearLastError();
        Observer.Observe('record_text_tryok', Format(TryCalcFieldsNormal('record_text'), 0, 9));
        Forms('record_text');
        ClearLastError();
        Observer.Observe('flow_then_normal_tryok', Format(TryCalcFieldsNormal('flow_then_normal'), 0, 9));
        Forms('flow_then_normal');
        ClearLastError();
        Observer.Observe('fieldref_calcfield_tryok', Format(TryCalcFieldsNormal('fieldref_calcfield'), 0, 9));
        Forms('fieldref_calcfield');
        Observer.Expect('record_decimal_tryok', 'false');
        Observer.Expect('record_decimal_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('record_decimal_false', 'The Amount field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('record_decimal_code', 'DB:Ok');
        Observer.Expect('record_integer_tryok', 'false');
        Observer.Expect('record_integer_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('record_integer_false', 'The Qty field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('record_integer_code', 'DB:Ok');
        Observer.Expect('record_text_tryok', 'false');
        Observer.Expect('record_text_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('record_text_false', 'The Name field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('record_text_code', 'DB:Ok');
        Observer.Expect('flow_then_normal_tryok', 'false');
        Observer.Expect('flow_then_normal_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('flow_then_normal_false', 'The Amount field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('flow_then_normal_code', 'DB:Ok');
        Observer.Expect('fieldref_calcfield_tryok', 'false');
        Observer.Expect('fieldref_calcfield_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('fieldref_calcfield_false', 'The Amount field in the LT EXS Row table must be a FlowField.');
        Observer.Expect('fieldref_calcfield_code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure OutStreamUncreated_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseOutStreamUncreated('writetext');
        Forms('writetext');
        asserterror RaiseOutStreamUncreated('writetext_noarg');
        Forms('writetext_noarg');
        asserterror RaiseOutStreamUncreated('write_integer');
        Forms('write_integer');
        asserterror RaiseOutStreamUncreated('write_text');
        Forms('write_text');
        Observer.Expect('writetext_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_code', 'NotInitialized');
        Observer.Expect('writetext_noarg_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_noarg_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_noarg_code', 'NotInitialized');
        Observer.Expect('write_integer_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_integer_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_integer_code', 'NotInitialized');
        Observer.Expect('write_text_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_text_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_text_code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure OutStreamUncreated_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('writetext_tryok', Format(TryOutStreamUncreated('writetext'), 0, 9));
        Forms('writetext');
        ClearLastError();
        Observer.Observe('writetext_noarg_tryok', Format(TryOutStreamUncreated('writetext_noarg'), 0, 9));
        Forms('writetext_noarg');
        ClearLastError();
        Observer.Observe('write_integer_tryok', Format(TryOutStreamUncreated('write_integer'), 0, 9));
        Forms('write_integer');
        ClearLastError();
        Observer.Observe('write_text_tryok', Format(TryOutStreamUncreated('write_text'), 0, 9));
        Forms('write_text');
        Observer.Expect('writetext_tryok', 'false');
        Observer.Expect('writetext_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_code', 'NotInitialized');
        Observer.Expect('writetext_noarg_tryok', 'false');
        Observer.Expect('writetext_noarg_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_noarg_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('writetext_noarg_code', 'NotInitialized');
        Observer.Expect('write_integer_tryok', 'false');
        Observer.Expect('write_integer_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_integer_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_integer_code', 'NotInitialized');
        Observer.Expect('write_text_tryok', 'false');
        Observer.Expect('write_text_true', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_text_false', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Observer.Expect('write_text_code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamUncreated_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseInStreamUncreated('readtext');
        Forms('readtext');
        asserterror RaiseInStreamUncreated('read_integer');
        Forms('read_integer');
        asserterror RaiseInStreamUncreated('copystream');
        Forms('copystream');
        Observer.Expect('readtext_true', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('readtext_false', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('readtext_code', 'NotInitialized');
        Observer.Expect('read_integer_true', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('read_integer_false', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('read_integer_code', 'NotInitialized');
        Observer.Expect('copystream_true', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('copystream_false', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('copystream_code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamUncreated_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('readtext_tryok', Format(TryInStreamUncreated('readtext'), 0, 9));
        Forms('readtext');
        ClearLastError();
        Observer.Observe('read_integer_tryok', Format(TryInStreamUncreated('read_integer'), 0, 9));
        Forms('read_integer');
        ClearLastError();
        Observer.Observe('copystream_tryok', Format(TryInStreamUncreated('copystream'), 0, 9));
        Forms('copystream');
        Observer.Expect('readtext_tryok', 'false');
        Observer.Expect('readtext_true', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('readtext_false', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('readtext_code', 'NotInitialized');
        Observer.Expect('read_integer_tryok', 'false');
        Observer.Expect('read_integer_true', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('read_integer_false', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('read_integer_code', 'NotInitialized');
        Observer.Expect('copystream_tryok', 'false');
        Observer.Expect('copystream_true', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('copystream_false', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('copystream_code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefUninit_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseFieldRefUninit('name');
        Forms('name');
        asserterror RaiseFieldRefUninit('value');
        Forms('value');
        asserterror RaiseFieldRefUninit('keyref_fieldcount');
        Forms('keyref_fieldcount');
        Observer.Expect('name_true', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('name_false', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('name_code', 'NotInitialized');
        Observer.Expect('value_true', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('value_false', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('value_code', 'NotInitialized');
        Observer.Expect('keyref_fieldcount_true', 'Microsoft.Dynamics.Nav.Runtime.NavKeyRef variable not initialized.');
        Observer.Expect('keyref_fieldcount_false', 'Microsoft.Dynamics.Nav.Runtime.NavKeyRef variable not initialized.');
        Observer.Expect('keyref_fieldcount_code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefUninit_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('name_tryok', Format(TryFieldRefUninit('name'), 0, 9));
        Forms('name');
        ClearLastError();
        Observer.Observe('value_tryok', Format(TryFieldRefUninit('value'), 0, 9));
        Forms('value');
        ClearLastError();
        Observer.Observe('keyref_fieldcount_tryok', Format(TryFieldRefUninit('keyref_fieldcount'), 0, 9));
        Forms('keyref_fieldcount');
        Observer.Expect('name_tryok', 'false');
        Observer.Expect('name_true', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('name_false', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('name_code', 'NotInitialized');
        Observer.Expect('value_tryok', 'false');
        Observer.Expect('value_true', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('value_false', 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.');
        Observer.Expect('value_code', 'NotInitialized');
        Observer.Expect('keyref_fieldcount_tryok', 'false');
        Observer.Expect('keyref_fieldcount_true', 'Microsoft.Dynamics.Nav.Runtime.NavKeyRef variable not initialized.');
        Observer.Expect('keyref_fieldcount_false', 'Microsoft.Dynamics.Nav.Runtime.NavKeyRef variable not initialized.');
        Observer.Expect('keyref_fieldcount_code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure JsonTokenAs_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseJsonTokenAs('value_asobject');
        Forms('value_asobject');
        asserterror RaiseJsonTokenAs('value_asarray');
        Forms('value_asarray');
        asserterror RaiseJsonTokenAs('object_asvalue');
        Forms('object_asvalue');
        asserterror RaiseJsonTokenAs('array_asobject');
        Forms('array_asobject');
        asserterror RaiseJsonTokenAs('object_asarray');
        Forms('object_asarray');
        asserterror RaiseJsonTokenAs('array_asvalue');
        Forms('array_asvalue');
        Observer.Expect('value_asobject_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('value_asobject_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('value_asobject_code', 'Conversion');
        Observer.Expect('value_asarray_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('value_asarray_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('value_asarray_code', 'Conversion');
        Observer.Expect('object_asvalue_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('object_asvalue_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('object_asvalue_code', 'Conversion');
        Observer.Expect('array_asobject_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('array_asobject_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('array_asobject_code', 'Conversion');
        Observer.Expect('object_asarray_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('object_asarray_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('object_asarray_code', 'Conversion');
        Observer.Expect('array_asvalue_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('array_asvalue_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('array_asvalue_code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonTokenAs_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('value_asobject_tryok', Format(TryJsonTokenAs('value_asobject'), 0, 9));
        Forms('value_asobject');
        ClearLastError();
        Observer.Observe('value_asarray_tryok', Format(TryJsonTokenAs('value_asarray'), 0, 9));
        Forms('value_asarray');
        ClearLastError();
        Observer.Observe('object_asvalue_tryok', Format(TryJsonTokenAs('object_asvalue'), 0, 9));
        Forms('object_asvalue');
        ClearLastError();
        Observer.Observe('array_asobject_tryok', Format(TryJsonTokenAs('array_asobject'), 0, 9));
        Forms('array_asobject');
        ClearLastError();
        Observer.Observe('object_asarray_tryok', Format(TryJsonTokenAs('object_asarray'), 0, 9));
        Forms('object_asarray');
        ClearLastError();
        Observer.Observe('array_asvalue_tryok', Format(TryJsonTokenAs('array_asvalue'), 0, 9));
        Forms('array_asvalue');
        Observer.Expect('value_asobject_tryok', 'false');
        Observer.Expect('value_asobject_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('value_asobject_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('value_asobject_code', 'Conversion');
        Observer.Expect('value_asarray_tryok', 'false');
        Observer.Expect('value_asarray_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('value_asarray_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('value_asarray_code', 'Conversion');
        Observer.Expect('object_asvalue_tryok', 'false');
        Observer.Expect('object_asvalue_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('object_asvalue_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('object_asvalue_code', 'Conversion');
        Observer.Expect('array_asobject_tryok', 'false');
        Observer.Expect('array_asobject_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('array_asobject_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonObject.');
        Observer.Expect('array_asobject_code', 'Conversion');
        Observer.Expect('object_asarray_tryok', 'false');
        Observer.Expect('object_asarray_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('object_asarray_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonArray.');
        Observer.Expect('object_asarray_code', 'Conversion');
        Observer.Expect('array_asvalue_tryok', 'false');
        Observer.Expect('array_asvalue_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('array_asvalue_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.');
        Observer.Expect('array_asvalue_code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValueAs_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseJsonValueAs('text_asinteger');
        Forms('text_asinteger');
        asserterror RaiseJsonValueAs('text_asdate');
        Forms('text_asdate');
        asserterror RaiseJsonValueAs('text_asboolean');
        Forms('text_asboolean');
        asserterror RaiseJsonValueAs('text_asdecimal');
        Forms('text_asdecimal');
        asserterror RaiseJsonValueAs('null_asinteger');
        Forms('null_asinteger');
        Observer.Expect('text_asinteger_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('text_asinteger_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('text_asinteger_code', 'Conversion');
        Observer.Expect('text_asdate_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Observer.Expect('text_asdate_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Observer.Expect('text_asdate_code', 'Conversion');
        Observer.Expect('text_asboolean_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.');
        Observer.Expect('text_asboolean_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.');
        Observer.Expect('text_asboolean_code', 'Conversion');
        Observer.Expect('text_asdecimal_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.');
        Observer.Expect('text_asdecimal_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.');
        Observer.Expect('text_asdecimal_code', 'Conversion');
        Observer.Expect('null_asinteger_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('null_asinteger_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('null_asinteger_code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValueAs_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('text_asinteger_tryok', Format(TryJsonValueAs('text_asinteger'), 0, 9));
        Forms('text_asinteger');
        ClearLastError();
        Observer.Observe('number_asboolean_tryok', Format(TryJsonValueAs('number_asboolean'), 0, 9));
        Forms('number_asboolean');
        ClearLastError();
        Observer.Observe('text_asdate_tryok', Format(TryJsonValueAs('text_asdate'), 0, 9));
        Forms('text_asdate');
        ClearLastError();
        Observer.Observe('text_asboolean_tryok', Format(TryJsonValueAs('text_asboolean'), 0, 9));
        Forms('text_asboolean');
        ClearLastError();
        Observer.Observe('text_asdecimal_tryok', Format(TryJsonValueAs('text_asdecimal'), 0, 9));
        Forms('text_asdecimal');
        ClearLastError();
        Observer.Observe('null_asinteger_tryok', Format(TryJsonValueAs('null_asinteger'), 0, 9));
        Forms('null_asinteger');
        Observer.Expect('text_asinteger_tryok', 'false');
        Observer.Expect('text_asinteger_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('text_asinteger_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('text_asinteger_code', 'Conversion');
        Observer.Expect('number_asboolean_tryok', 'true');
        Observer.Expect('number_asboolean_true', '');
        Observer.Expect('number_asboolean_false', '');
        Observer.Expect('number_asboolean_code', '');
        Observer.Expect('text_asdate_tryok', 'false');
        Observer.Expect('text_asdate_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Observer.Expect('text_asdate_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Observer.Expect('text_asdate_code', 'Conversion');
        Observer.Expect('text_asboolean_tryok', 'false');
        Observer.Expect('text_asboolean_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.');
        Observer.Expect('text_asboolean_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.');
        Observer.Expect('text_asboolean_code', 'Conversion');
        Observer.Expect('text_asdecimal_tryok', 'false');
        Observer.Expect('text_asdecimal_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.');
        Observer.Expect('text_asdecimal_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.');
        Observer.Expect('text_asdecimal_code', 'Conversion');
        Observer.Expect('null_asinteger_tryok', 'false');
        Observer.Expect('null_asinteger_true', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('null_asinteger_false', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
        Observer.Expect('null_asinteger_code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArrayIndex_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseJsonArrayIndex('get_empty');
        Forms('get_empty');
        asserterror RaiseJsonArrayIndex('get_negative');
        Forms('get_negative');
        asserterror RaiseJsonArrayIndex('get_past_end');
        Forms('get_past_end');
        asserterror RaiseJsonArrayIndex('removeat_empty');
        Forms('removeat_empty');
        asserterror RaiseJsonArrayIndex('set_empty');
        Forms('set_empty');
        asserterror RaiseJsonArrayIndex('insert_past_end');
        Forms('insert_past_end');
        Observer.Expect('get_empty_true', 'Index out of bounds.');
        Observer.Expect('get_empty_false', 'Index out of bounds.');
        Observer.Expect('get_empty_code', 'IndexOutOfBounds');
        Observer.Expect('get_negative_true', 'Index out of bounds.');
        Observer.Expect('get_negative_false', 'Index out of bounds.');
        Observer.Expect('get_negative_code', 'IndexOutOfBounds');
        Observer.Expect('get_past_end_true', 'Index out of bounds.');
        Observer.Expect('get_past_end_false', 'Index out of bounds.');
        Observer.Expect('get_past_end_code', 'IndexOutOfBounds');
        Observer.Expect('removeat_empty_true', 'Index out of bounds.');
        Observer.Expect('removeat_empty_false', 'Index out of bounds.');
        Observer.Expect('removeat_empty_code', 'IndexOutOfBounds');
        Observer.Expect('set_empty_true', 'Index out of bounds.');
        Observer.Expect('set_empty_false', 'Index out of bounds.');
        Observer.Expect('set_empty_code', 'IndexOutOfBounds');
        Observer.Expect('insert_past_end_true', 'Index out of bounds.');
        Observer.Expect('insert_past_end_false', 'Index out of bounds.');
        Observer.Expect('insert_past_end_code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArrayIndex_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('get_empty_tryok', Format(TryJsonArrayIndex('get_empty'), 0, 9));
        Forms('get_empty');
        ClearLastError();
        Observer.Observe('get_negative_tryok', Format(TryJsonArrayIndex('get_negative'), 0, 9));
        Forms('get_negative');
        ClearLastError();
        Observer.Observe('get_past_end_tryok', Format(TryJsonArrayIndex('get_past_end'), 0, 9));
        Forms('get_past_end');
        ClearLastError();
        Observer.Observe('removeat_empty_tryok', Format(TryJsonArrayIndex('removeat_empty'), 0, 9));
        Forms('removeat_empty');
        ClearLastError();
        Observer.Observe('set_empty_tryok', Format(TryJsonArrayIndex('set_empty'), 0, 9));
        Forms('set_empty');
        ClearLastError();
        Observer.Observe('insert_past_end_tryok', Format(TryJsonArrayIndex('insert_past_end'), 0, 9));
        Forms('insert_past_end');
        Observer.Expect('get_empty_tryok', 'false');
        Observer.Expect('get_empty_true', 'Index out of bounds.');
        Observer.Expect('get_empty_false', 'Index out of bounds.');
        Observer.Expect('get_empty_code', 'IndexOutOfBounds');
        Observer.Expect('get_negative_tryok', 'false');
        Observer.Expect('get_negative_true', 'Index out of bounds.');
        Observer.Expect('get_negative_false', 'Index out of bounds.');
        Observer.Expect('get_negative_code', 'IndexOutOfBounds');
        Observer.Expect('get_past_end_tryok', 'false');
        Observer.Expect('get_past_end_true', 'Index out of bounds.');
        Observer.Expect('get_past_end_false', 'Index out of bounds.');
        Observer.Expect('get_past_end_code', 'IndexOutOfBounds');
        Observer.Expect('removeat_empty_tryok', 'false');
        Observer.Expect('removeat_empty_true', 'Index out of bounds.');
        Observer.Expect('removeat_empty_false', 'Index out of bounds.');
        Observer.Expect('removeat_empty_code', 'IndexOutOfBounds');
        Observer.Expect('set_empty_tryok', 'false');
        Observer.Expect('set_empty_true', 'Index out of bounds.');
        Observer.Expect('set_empty_false', 'Index out of bounds.');
        Observer.Expect('set_empty_code', 'IndexOutOfBounds');
        Observer.Expect('insert_past_end_tryok', 'false');
        Observer.Expect('insert_past_end_true', 'Index out of bounds.');
        Observer.Expect('insert_past_end_false', 'Index out of bounds.');
        Observer.Expect('insert_past_end_code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIndex_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseArrayIndex('read_high');
        Forms('read_high');
        asserterror RaiseArrayIndex('write_high');
        Forms('write_high');
        asserterror RaiseArrayIndex('read_zero');
        Forms('read_zero');
        asserterror RaiseArrayIndex('text_index_zero');
        Forms('text_index_zero');
        Observer.Expect('read_high_true', 'Index out of bounds.');
        Observer.Expect('read_high_false', 'Index out of bounds.');
        Observer.Expect('read_high_code', 'IndexOutOfBounds');
        Observer.Expect('write_high_true', 'Index out of bounds.');
        Observer.Expect('write_high_false', 'Index out of bounds.');
        Observer.Expect('write_high_code', 'IndexOutOfBounds');
        Observer.Expect('read_zero_true', 'Index out of bounds.');
        Observer.Expect('read_zero_false', 'Index out of bounds.');
        Observer.Expect('read_zero_code', 'IndexOutOfBounds');
        Observer.Expect('text_index_zero_true', 'The value of INDEXING parameter 1 is outside of the permitted range. The current value is: <redacted>. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('text_index_zero_false', 'The value of INDEXING parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('text_index_zero_code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayIndex_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('read_high_tryok', Format(TryArrayIndex('read_high'), 0, 9));
        Forms('read_high');
        ClearLastError();
        Observer.Observe('write_high_tryok', Format(TryArrayIndex('write_high'), 0, 9));
        Forms('write_high');
        ClearLastError();
        Observer.Observe('read_zero_tryok', Format(TryArrayIndex('read_zero'), 0, 9));
        Forms('read_zero');
        ClearLastError();
        Observer.Observe('text_index_zero_tryok', Format(TryArrayIndex('text_index_zero'), 0, 9));
        Forms('text_index_zero');
        Observer.Expect('read_high_tryok', 'false');
        Observer.Expect('read_high_true', 'Index out of bounds.');
        Observer.Expect('read_high_false', 'Index out of bounds.');
        Observer.Expect('read_high_code', 'IndexOutOfBounds');
        Observer.Expect('write_high_tryok', 'false');
        Observer.Expect('write_high_true', 'Index out of bounds.');
        Observer.Expect('write_high_false', 'Index out of bounds.');
        Observer.Expect('write_high_code', 'IndexOutOfBounds');
        Observer.Expect('read_zero_tryok', 'false');
        Observer.Expect('read_zero_true', 'Index out of bounds.');
        Observer.Expect('read_zero_false', 'Index out of bounds.');
        Observer.Expect('read_zero_code', 'IndexOutOfBounds');
        Observer.Expect('text_index_zero_tryok', 'false');
        Observer.Expect('text_index_zero_true', 'The value of INDEXING parameter 1 is outside of the permitted range. The current value is: <redacted>. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('text_index_zero_false', 'The value of INDEXING parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('text_index_zero_code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefFieldNotFound_AssertError()
    begin
        Clear(Observer);
        asserterror RaiseRecRefFieldNotFound('field_999');
        Forms('field_999');
        asserterror RaiseRecRefFieldNotFound('field_negative');
        Forms('field_negative');
        asserterror RaiseRecRefFieldNotFound('fieldindex_999');
        Forms('fieldindex_999');
        asserterror RaiseRecRefFieldNotFound('keyindex_99');
        Forms('keyindex_99');
        asserterror RaiseRecRefFieldNotFound('field_999_temporary');
        Forms('field_999_temporary');
        Observer.Expect('field_999_true', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_false', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_code', 'FieldNotFound');
        Observer.Expect('field_negative_true', 'The supplied field number ''-1'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_negative_false', 'The supplied field number ''-1'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_negative_code', 'FieldNotFound');
        Observer.Expect('fieldindex_999_true', 'Index out of bounds.');
        Observer.Expect('fieldindex_999_false', 'Index out of bounds.');
        Observer.Expect('fieldindex_999_code', 'IndexOutOfBounds');
        Observer.Expect('keyindex_99_true', 'Index out of bounds.');
        Observer.Expect('keyindex_99_false', 'Index out of bounds.');
        Observer.Expect('keyindex_99_code', 'IndexOutOfBounds');
        Observer.Expect('field_999_temporary_true', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_temporary_false', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_temporary_code', 'FieldNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefFieldNotFound_TryFunction()
    begin
        Clear(Observer);
        ClearLastError();
        Observer.Observe('field_999_tryok', Format(TryRecRefFieldNotFound('field_999'), 0, 9));
        Forms('field_999');
        ClearLastError();
        Observer.Observe('field_0_tryok', Format(TryRecRefFieldNotFound('field_0'), 0, 9));
        Forms('field_0');
        ClearLastError();
        Observer.Observe('field_negative_tryok', Format(TryRecRefFieldNotFound('field_negative'), 0, 9));
        Forms('field_negative');
        ClearLastError();
        Observer.Observe('fieldindex_999_tryok', Format(TryRecRefFieldNotFound('fieldindex_999'), 0, 9));
        Forms('fieldindex_999');
        ClearLastError();
        Observer.Observe('fieldindex_0_tryok', Format(TryRecRefFieldNotFound('fieldindex_0'), 0, 9));
        Forms('fieldindex_0');
        ClearLastError();
        Observer.Observe('keyindex_99_tryok', Format(TryRecRefFieldNotFound('keyindex_99'), 0, 9));
        Forms('keyindex_99');
        ClearLastError();
        Observer.Observe('field_999_temporary_tryok', Format(TryRecRefFieldNotFound('field_999_temporary'), 0, 9));
        Forms('field_999_temporary');
        Observer.Expect('field_999_tryok', 'false');
        Observer.Expect('field_999_true', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_false', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_code', 'FieldNotFound');
        Observer.Expect('field_0_tryok', 'true');
        Observer.Expect('field_0_true', '');
        Observer.Expect('field_0_false', '');
        Observer.Expect('field_0_code', '');
        Observer.Expect('field_negative_tryok', 'false');
        Observer.Expect('field_negative_true', 'The supplied field number ''-1'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_negative_false', 'The supplied field number ''-1'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_negative_code', 'FieldNotFound');
        Observer.Expect('fieldindex_999_tryok', 'false');
        Observer.Expect('fieldindex_999_true', 'Index out of bounds.');
        Observer.Expect('fieldindex_999_false', 'Index out of bounds.');
        Observer.Expect('fieldindex_999_code', 'IndexOutOfBounds');
        Observer.Expect('fieldindex_0_tryok', 'true');
        Observer.Expect('fieldindex_0_true', '');
        Observer.Expect('fieldindex_0_false', '');
        Observer.Expect('fieldindex_0_code', '');
        Observer.Expect('keyindex_99_tryok', 'false');
        Observer.Expect('keyindex_99_true', 'Index out of bounds.');
        Observer.Expect('keyindex_99_false', 'Index out of bounds.');
        Observer.Expect('keyindex_99_code', 'IndexOutOfBounds');
        Observer.Expect('field_999_temporary_tryok', 'false');
        Observer.Expect('field_999_temporary_true', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_temporary_false', 'The supplied field number ''999'' cannot be found in the ''LT EXS Row'' table.');
        Observer.Expect('field_999_temporary_code', 'FieldNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefRename_too_many()
    begin
        Clear(Observer);
        Seed();
        asserterror RaiseRecRefRename('too_many');
        Forms('too_many');
        Observer.Expect('too_many_true', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('too_many_false', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('too_many_code', 'RenameArgument');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefRename_two_too_many()
    begin
        Clear(Observer);
        Seed();
        asserterror RaiseRecRefRename('two_too_many');
        Forms('two_too_many');
        Observer.Expect('two_too_many_true', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('two_too_many_false', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('two_too_many_code', 'RenameArgument');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefRename_composite_too_many()
    begin
        Clear(Observer);
        Seed();
        asserterror RaiseRecRefRename('composite_too_many');
        Forms('composite_too_many');
        Observer.Expect('composite_too_many_true', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('composite_too_many_false', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('composite_too_many_code', 'RenameArgument');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefRename_temporary_too_many()
    begin
        Clear(Observer);
        Seed();
        asserterror RaiseRecRefRename('temporary_too_many');
        Forms('temporary_too_many');
        Observer.Expect('temporary_too_many_true', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('temporary_too_many_false', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('temporary_too_many_code', 'RenameArgument');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefRename_too_long()
    begin
        Clear(Observer);
        Seed();
        asserterror RaiseRecRefRename('too_long');
        Forms('too_long');
        Observer.Expect('too_long_true', 'The length of the string is 26, but it must be less than or equal to 20 characters. Value: <redacted>');
        Observer.Expect('too_long_false', 'The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ');
        Observer.Expect('too_long_code', 'StringLengthExceeded');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefRename_text_for_integer()
    begin
        Clear(Observer);
        Seed();
        asserterror RaiseRecRefRename('text_for_integer');
        Forms('text_for_integer');
#if BC28PLUS
        Observer.Expect('text_for_integer_true', 'The value "<redacted>" can''t be evaluated into type Integer.');
        Observer.Expect('text_for_integer_false', 'The value "x" can''t be evaluated into type Integer.');
        Observer.Expect('text_for_integer_code', 'Evaluate:Format');
#else
        // BC 27 cannot convert a text into an Integer key field at all
        Observer.Expect('text_for_integer_true', 'The type NavInteger is unknown.');
        Observer.Expect('text_for_integer_false', 'The type NavInteger is unknown.');
        Observer.Expect('text_for_integer_code', 'NotSupportedType');
#endif
        Observer.Verify();
    end;
}
