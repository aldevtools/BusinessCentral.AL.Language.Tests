// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects: table 83481, codeunits 83542-83544 and 83600
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: a Label a Variant holds is read as its text by a condition, into an Integer, RecordRef or RecordId, and by `T in [V]` and
// `case T of V`; into a Record the error names the TextConstant. A subscriber's write to a `var` Variant stays when it then fails.
// A global Variant and the `var` parameter it is passed to are one variable. A Variant on the left of `in` or `case` raises.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

table 83481 "LVR Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 83542 "LVR Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnWrite(How: Integer; var V: Variant)
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure OnWriteIsolated(How: Integer; var V: Variant)
    begin
    end;

    procedure State(V: Variant): Text
    begin
        exit(Kind(V) + '|' + Format(V));
    end;

    procedure Kind(V: Variant): Text
    begin
        if V.IsTextConstant() then
            exit('TextConstant');
        if V.IsText() then
            exit('Text');
        if V.IsInteger() then
            exit('Integer');
        exit('other');
    end;

    procedure ChangeAndCall(var V: Variant; Main: Codeunit "LVR Alias"): Text
    begin
        V := 'new';
        exit(Main.GlobalState());
    end;
}

codeunit 83543 "LVR Subscriber"
{
    var
        PlainLbl: Label 'abc';
        EnuTxt: TextConst ENU = 'abc';

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LVR Publisher", OnWrite, '', false, false)]
    local procedure HandleWrite(How: Integer; var V: Variant)
    begin
        Write(How, V);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LVR Publisher", OnWriteIsolated, '', false, false)]
    local procedure HandleWriteIsolated(How: Integer; var V: Variant)
    begin
        Write(How, V);
    end;

    local procedure Write(How: Integer; var V: Variant)
    var
        T: Text;
    begin
        T := 'abc';
        case How of
            1:
                V := PlainLbl;
            2:
                V := T;
            3:
                V := EnuTxt;
        end;
        Error('stop');
    end;
}

codeunit 83544 "LVR Alias"
{
    var
        Pub: Codeunit "LVR Publisher";
        PlainLbl: Label 'abc';
        EnuTxt: TextConst ENU = 'abc';
        G: Variant;

    procedure Start(How: Integer)
    begin
        case How of
            0:
                Clear(G);
            1:
                G := PlainLbl;
            2:
                G := 5;
            3:
                G := EnuTxt;
        end;
    end;

    procedure GlobalState(): Text
    begin
        exit(Pub.State(G));
    end;

    procedure WriteParameterText(): Text
    begin
        exit(ParameterText(G));
    end;

    procedure WriteGlobalText(): Text
    begin
        exit(GlobalText(G));
    end;

    procedure WriteParameterLabel(): Text
    begin
        exit(ParameterLabel(G));
    end;

    procedure WriteGlobalLabel(): Text
    begin
        exit(GlobalLabel(G));
    end;

    procedure WriteInOtherCodeunit(This: Codeunit "LVR Alias"): Text
    begin
        exit(Pub.ChangeAndCall(G, This));
    end;

    local procedure ParameterText(var V: Variant): Text
    begin
        V := 'new';
        exit(Pub.State(G));
    end;

    local procedure GlobalText(var V: Variant): Text
    begin
        G := 'new';
        exit(Pub.State(V));
    end;

    local procedure ParameterLabel(var V: Variant): Text
    begin
        V := PlainLbl;
        exit(Pub.State(G));
    end;

    local procedure GlobalLabel(var V: Variant): Text
    begin
        G := PlainLbl;
        exit(Pub.State(V));
    end;
}

codeunit 83600 "BV2 Label Readers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Pub: Codeunit "LVR Publisher";
        Observer: Codeunit "Probe Observer";
        PlainLbl: Label 'abc';
        OtherLbl: Label 'old';
        TrueLbl: Label 'true';
        EnuTxt: TextConst ENU = 'abc';

    [Test]
    procedure Subscriber_AssertError()
    var
        V: Variant;
        Had: Integer;
        How: Integer;
    begin
        for Had := 0 to 6 do
            for How := 1 to 3 do begin
                Hold(V, Had);
                asserterror Pub.OnWrite(How, V);
                Observer.Observe('had' + Format(Had) + '_wrote' + Format(How), Pub.State(V));
                Observer.Expect('had' + Format(Had) + '_wrote' + Format(How), SelectStr(How, 'TextConstant|abc,Text|abc,TextConstant|abc'));
            end;
        Observer.Verify();
    end;

    [Test]
    procedure Subscriber_TryFunction()
    var
        V: Variant;
        Had: Integer;
        How: Integer;
        Ok: Boolean;
    begin
        for Had := 0 to 6 do
            for How := 1 to 3 do begin
                Hold(V, Had);
                Ok := TryWrite(How, V);
                Observer.Observe('had' + Format(Had) + '_wrote' + Format(How), Format(Ok) + '|' + Pub.State(V));
                Observer.Expect('had' + Format(Had) + '_wrote' + Format(How), 'No|' + SelectStr(How, 'TextConstant|abc,Text|abc,TextConstant|abc'));
            end;
        Observer.Verify();
    end;

    [Test]
    procedure Subscriber_Isolated()
    var
        V: Variant;
        Had: Integer;
        How: Integer;
    begin
        for Had := 0 to 6 do
            for How := 1 to 3 do begin
                Hold(V, Had);
                Pub.OnWriteIsolated(How, V);
                Observer.Observe('had' + Format(Had) + '_wrote' + Format(How), Pub.State(V));
                Observer.Expect('had' + Format(Had) + '_wrote' + Format(How), SelectStr(How, 'TextConstant|abc,Text|abc,TextConstant|abc'));
            end;
        Observer.Verify();
    end;

    [Test]
    procedure Alias_OwnProcedure()
    var
        A: Codeunit "LVR Alias";
        How: Integer;
    begin
        for How := 0 to 3 do begin
            A.Start(How);
            Observer.Observe('start' + Format(How) + '_paramText', A.WriteParameterText() + '/' + A.GlobalState());
            Observer.Expect('start' + Format(How) + '_paramText', 'Text|new/Text|new');
            A.Start(How);
            Observer.Observe('start' + Format(How) + '_globalText', A.WriteGlobalText() + '/' + A.GlobalState());
            Observer.Expect('start' + Format(How) + '_globalText', 'Text|new/Text|new');
            A.Start(How);
            Observer.Observe('start' + Format(How) + '_paramLabel', A.WriteParameterLabel() + '/' + A.GlobalState());
            Observer.Expect('start' + Format(How) + '_paramLabel', 'TextConstant|abc/TextConstant|abc');
            A.Start(How);
            Observer.Observe('start' + Format(How) + '_globalLabel', A.WriteGlobalLabel() + '/' + A.GlobalState());
            Observer.Expect('start' + Format(How) + '_globalLabel', 'TextConstant|abc/TextConstant|abc');
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Alias_OtherCodeunit()
    var
        A: Codeunit "LVR Alias";
        How: Integer;
    begin
        for How := 0 to 3 do begin
            A.Start(How);
            Observer.Observe('start' + Format(How), A.WriteInOtherCodeunit(A) + '/' + A.GlobalState());
            Observer.Expect('start' + Format(How), 'Text|new/Text|new');
        end;
        Observer.Verify();
    end;

    [Test]
    procedure Read_Condition()
    var
        V: Variant;
        T: Text;
    begin
        T := 'true';
        V := T;
        asserterror if V then Error('is true');
        Observer.ObserveError('text');
        V := TrueLbl;
        asserterror if V then Error('is true');
        Observer.ObserveError('label');
        Observer.Expect('text|text', 'The expression Variant cannot be type-converted to a Boolean value.');
        Observer.Expect('text|code', 'TypeConversion:Format');
        Observer.Expect('label|text', 'The expression Variant cannot be type-converted to a Boolean value.');
        Observer.Expect('label|code', 'TypeConversion:Format');
        Observer.Verify();
    end;

    [Test]
    procedure Read_IntoInteger()
    var
        V: Variant;
        T: Text;
        I: Integer;
    begin
        T := 'abc';
        V := T;
        asserterror I := V;
        Observer.Observe('text_true', GetLastErrorText(true));
        Observer.ObserveError('text');
        V := PlainLbl;
        asserterror I := V;
        Observer.Observe('label_true', GetLastErrorText(true));
        Observer.ObserveError('label');
        Observer.Expect('text_true', 'The expression Variant cannot be type-converted to a Integer value.');
        Observer.Expect('text|text', 'The expression Variant cannot be type-converted to a Integer value.');
        Observer.Expect('text|code', 'TypeConversion:Format');
        Observer.Expect('label_true', 'The expression Variant cannot be type-converted to a Integer value.');
        Observer.Expect('label|text', 'The expression Variant cannot be type-converted to a Integer value.');
        Observer.Expect('label|code', 'TypeConversion:Format');
        Observer.Verify();
    end;

    [Test]
    procedure Read_IntoRecord()
    var
        V: Variant;
        T: Text;
        Row: Record "LVR Row";
        Ref: RecordRef;
        Id: RecordId;
    begin
        T := 'abc';
        V := T;
        asserterror Row := V;
        Observer.ObserveError('text_record');
        asserterror Ref := V;
        Observer.ObserveError('text_recordref');
        asserterror Id := V;
        Observer.ObserveError('text_recordid');
        V := PlainLbl;
        asserterror Row := V;
        Observer.ObserveError('label_record');
        asserterror Ref := V;
        Observer.ObserveError('label_recordref');
        asserterror Id := V;
        Observer.ObserveError('label_recordid');
        Observer.Expect('text_record|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.');
        Observer.Expect('text_record|code', 'Conversion');
        Observer.Expect('text_recordref|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('text_recordref|code', 'TypeConversion');
        Observer.Expect('text_recordid|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordId value.');
        Observer.Expect('text_recordid|code', 'TypeConversion');
        Observer.Expect('label_record|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavTextConstant to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.');
        Observer.Expect('label_record|code', 'Conversion');
        Observer.Expect('label_recordref|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('label_recordref|code', 'TypeConversion');
        Observer.Expect('label_recordid|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordId value.');
        Observer.Expect('label_recordid|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Read_VariantIn()
    begin
        Cells(1, 'texts_');
        Cells(2, 'integers_');
        Cells(3, 'range_');
        Cells(4, 'variants_');
        ExpectCompareRaises('texts_');
        ExpectCompareRaises('integers_');
        ExpectCompareRaises('range_');
        ExpectCompareRaises('variants_');
        Observer.Verify();
    end;

    [Test]
    procedure Read_CaseVariant()
    begin
        Cells(6, 'text_');
        Cells(7, 'integer_');
        Cells(8, 'range_');
        Cells(9, 'variant_');
        ExpectCompareRaises('text_');
        ExpectCompareRaises('integer_');
        ExpectCompareRaises('range_');
        ExpectCompareRaises('variant_');
        Observer.Verify();
    end;

    [Test]
    procedure Read_TextInVariants()
    begin
        Cells(5, '');
        ExpectTextAgainstVariant();
        Observer.Verify();
    end;

    [Test]
    procedure Read_CaseOfVariant()
    begin
        Cells(10, '');
        ExpectTextAgainstVariant();
        Observer.Verify();
    end;

    // 0 empty, 1 Integer, 2 another Text, 3 the same Text, 4 the same Label, 5 another Label, 6 the TextConst
    local procedure Hold(var V: Variant; Had: Integer)
    var
        T: Text;
    begin
        Clear(V);
        case Had of
            1:
                V := 1;
            2:
                begin
                    T := 'old';
                    V := T;
                end;
            3:
                begin
                    T := 'abc';
                    V := T;
                end;
            4:
                V := PlainLbl;
            5:
                V := OtherLbl;
            6:
                V := EnuTxt;
        end;
    end;

    [TryFunction]
    local procedure TryWrite(How: Integer; var V: Variant)
    begin
        Pub.OnWrite(How, V);
    end;

    // 1 Label, 2 TextConst, 3 Text, 4 Code, 5 Integer, 6 Boolean, 7 empty
    local procedure HoldKind(var V: Variant; Kind: Integer)
    var
        T: Text;
        C: Code[10];
        I: Integer;
        B: Boolean;
    begin
        Clear(V);
        T := 'abc';
        C := 'ABC';
        I := 2;
        B := true;
        case Kind of
            1:
                V := PlainLbl;
            2:
                V := EnuTxt;
            3:
                V := T;
            4:
                V := C;
            5:
                V := I;
            6:
                V := B;
        end;
    end;

    local procedure KindName(Kind: Integer): Text
    begin
        exit(SelectStr(Kind, 'label,textconst,text,code,integer,boolean,empty'));
    end;

    [TryFunction]
    local procedure InList(V: Variant; var Seen: Text)
    begin
        if V in ['abc', 'def'] then
            Seen := 'yes'
        else
            Seen := 'no';
    end;

    [TryFunction]
    local procedure InIntegers(V: Variant; var Seen: Text)
    begin
        if V in [1, 2] then
            Seen := 'yes'
        else
            Seen := 'no';
    end;

    [TryFunction]
    local procedure InRange(V: Variant; var Seen: Text)
    begin
        if V in ['abb' .. 'abd'] then
            Seen := 'yes'
        else
            Seen := 'no';
    end;

    [TryFunction]
    local procedure InVariants(V: Variant; W: Variant; var Seen: Text)
    begin
        if V in [W] then
            Seen := 'yes'
        else
            Seen := 'no';
    end;

    [TryFunction]
    local procedure TextInVariants(T: Text; W: Variant; var Seen: Text)
    begin
        if T in [W] then
            Seen := 'yes'
        else
            Seen := 'no';
    end;

    [TryFunction]
    local procedure CaseOfText(V: Variant; var Seen: Text)
    begin
        case V of
            'abc':
                Seen := 'yes';
            else
                Seen := 'no';
        end;
    end;

    [TryFunction]
    local procedure CaseOfInteger(V: Variant; var Seen: Text)
    begin
        case V of
            2:
                Seen := 'yes';
            else
                Seen := 'no';
        end;
    end;

    [TryFunction]
    local procedure CaseOfRange(V: Variant; var Seen: Text)
    begin
        case V of
            'abb' .. 'abd':
                Seen := 'yes';
            else
                Seen := 'no';
        end;
    end;

    [TryFunction]
    local procedure CaseOfVariant(V: Variant; W: Variant; var Seen: Text)
    begin
        case V of
            W:
                Seen := 'yes';
            else
                Seen := 'no';
        end;
    end;

    [TryFunction]
    local procedure CaseTextOfVariant(T: Text; W: Variant; var Seen: Text)
    begin
        case T of
            W:
                Seen := 'yes';
            else
                Seen := 'no';
        end;
    end;

    local procedure Note(Name: Text; Ok: Boolean; Seen: Text)
    begin
        if Ok then
            Observer.Observe(Name, Seen)
        else
            Observer.Observe(Name, 'error ' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Cells(Which: Integer; Prefix: Text)
    var
        V: Variant;
        W: Variant;
        Seen: Text;
        Kind: Integer;
        Ok: Boolean;
    begin
        for Kind := 1 to 7 do begin
            HoldKind(V, Kind);
            HoldKind(W, 3);
            Seen := '';
            case Which of
                1:
                    Ok := InList(V, Seen);
                2:
                    Ok := InIntegers(V, Seen);
                3:
                    Ok := InRange(V, Seen);
                4:
                    Ok := InVariants(V, W, Seen);
                5:
                    Ok := TextInVariants('abc', V, Seen);
                6:
                    Ok := CaseOfText(V, Seen);
                7:
                    Ok := CaseOfInteger(V, Seen);
                8:
                    Ok := CaseOfRange(V, Seen);
                9:
                    Ok := CaseOfVariant(V, W, Seen);
                10:
                    Ok := CaseTextOfVariant('abc', V, Seen);
            end;
            Note(Prefix + KindName(Kind), Ok, Seen);
        end;
    end;

    local procedure ExpectCompareRaises(Prefix: Text)
    var
        Kind: Integer;
    begin
        for Kind := 1 to 7 do
            Observer.Expect(Prefix + KindName(Kind), 'error InvalidComparison|Unable to compare operands of type NavVariant with NavVariant.');
    end;

    local procedure ExpectTextAgainstVariant()
    var
        NotText: Text;
    begin
        NotText := 'error TypeConversion|The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.';
        Observer.Expect('label', 'yes');
        Observer.Expect('textconst', 'yes');
        Observer.Expect('text', 'yes');
        Observer.Expect('code', 'no');
        Observer.Expect('integer', NotText);
        Observer.Expect('boolean', NotText);
        Observer.Expect('empty', 'no');
    end;
}
