// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-setfilter-method
// Scope: in-scope
// Fixtures used: Assert, ALTFixtureCleanup; own table 77484, helper codeunit 77485, test codeunit 77486
// local object: the table's own field definitions are under test (FlowField, FlowFilter, key and extension fields of the number types)
// Probe (AL Runner issue 9263): a text with a letter given to an Integer, BigInteger or Decimal field by FieldRef.SetRange,
//   FieldRef.SetFilter, Record.SetRange and Record.SetFilter. It continues LTFTNProbe.Codeunit.al (six texts, one kind of source, nine
//   calls, one kind of field and record) over the neighbors: 81 other texts, 17 sources of the value, four more filter texts, a second
//   value of another type, 14 kinds of field, table and filter group, an earlier filter, and three ways to catch the error.
//   Calls: range SetRange(X); range2 SetRange(X, X); f1 SetFilter('%1', X); ne '<>%1'; gt '>%1'; lt '<%1'; ge '>=%1'; le '<=%1';
//   from '%1..'; upto '..%1'; or '%1|%2'; to '%1..%2'; nand '<>%1&<>%2'.
//   Each test counts the calls that raise the expected error (text and code) and lists every other result, so an assertion
//   "<n> of <n>" covers every single call.
//   Measured on a local BC 28.5 (Linux, W1, en-US session) with a small standalone app. The CI of this pull request measures 27.5, 28.5 and 29.0.
// Facts: every such call raises 'The value "<text>" can't be evaluated into type <type>.' (Evaluate:Format; BC 27.5: 'The type
//   Nav<type> is unknown.', NotSupportedType), for the first value of the call, and the field keeps its earlier filter. One exception:
//   Record.SetFilter in filter group 6 raises nothing and sets no filter (not for a valid number either), while Record.SetRange and FieldRef raise there too.
// BC versions: 27, 28, 29 by CI
table 77484 "FRF Text Letter Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Int; Integer) { }
        field(3; Big; BigInteger) { }
        field(4; Dec; Decimal) { }
        field(5; KeyInt; Integer) { }
        field(6; Cod; Code[50]) { }
        field(7; Txt; Text[50]) { }
        field(8; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("FRF Text Letter Row"); }
        field(9; IntFlt; Integer) { FieldClass = FlowFilter; }
        field(10; DecFlt; Decimal) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; KeyInt) { }
    }
}

tableextension 77484 "FRF Text Letter Row Ext" extends "FRF Text Letter Row"
{
    fields
    {
        field(77490; ExtInt; Integer) { DataClassification = SystemMetadata; }
    }
}

codeunit 77485 "FRF Text Letter Calls"
{
    var
        Matching: Integer;
        Total: Integer;
        Other: Text;
        GlobalText: Text;
        GlobalCode: Code[50];
        LabelTok: Label 'ABC', Locked = true;

    procedure Forms() Result: List of [Text]
    begin
        Result.Add('range');
        Result.Add('ne');
        Result.Add('f1');
        Result.Add('gt');
        Result.Add('lt');
        Result.Add('ge');
        Result.Add('le');
        Result.Add('from');
        Result.Add('upto');
        Result.Add('range2');
        Result.Add('or');
        Result.Add('to');
        Result.Add('nand');
    end;

    procedure Sources() Result: List of [Text]
    begin
        Result.Add('LocalText');
        Result.Add('LocalCode');
        Result.Add('GlobalText');
        Result.Add('GlobalCode');
        Result.Add('ArrayElement');
        Result.Add('CodeField');
        Result.Add('TextField');
        Result.Add('FunctionResult');
        Result.Add('Expression');
        Result.Add('Literal');
        Result.Add('LabelValue');
        Result.Add('ValueOfCode');
        Result.Add('ValueOfText');
        Result.Add('VariantOfText');
        Result.Add('VariantOfCode');
        Result.Add('VariantOfValue');
        Result.Add('ListElement');
    end;

    local procedure Read(): Text
    begin
        exit(GlobalText);
    end;

    [TryFunction]
    procedure TryCode(var FR: FieldRef; Form: Text; X: Code[50])
    begin
        case Form of
            'range':
                FR.SetRange(X);
            'ne':
                FR.SetFilter('<>%1', X);
            'f1':
                FR.SetFilter('%1', X);
            'gt':
                FR.SetFilter('>%1', X);
            'lt':
                FR.SetFilter('<%1', X);
            'ge':
                FR.SetFilter('>=%1', X);
            'le':
                FR.SetFilter('<=%1', X);
            'from':
                FR.SetFilter('%1..', X);
            'upto':
                FR.SetFilter('..%1', X);
            'range2':
                FR.SetRange(X, X);
            'or':
                FR.SetFilter('%1|%2', X, X);
            'to':
                FR.SetFilter('%1..%2', X, X);
            'nand':
                FR.SetFilter('<>%1&<>%2', X, X);
        end;
    end;

    [TryFunction]
    procedure TryText(var FR: FieldRef; Form: Text; X: Text)
    begin
        case Form of
            'range':
                FR.SetRange(X);
            'ne':
                FR.SetFilter('<>%1', X);
            'f1':
                FR.SetFilter('%1', X);
            'gt':
                FR.SetFilter('>%1', X);
            'lt':
                FR.SetFilter('<%1', X);
            'ge':
                FR.SetFilter('>=%1', X);
            'le':
                FR.SetFilter('<=%1', X);
            'from':
                FR.SetFilter('%1..', X);
            'upto':
                FR.SetFilter('..%1', X);
            'range2':
                FR.SetRange(X, X);
            'or':
                FR.SetFilter('%1|%2', X, X);
            'to':
                FR.SetFilter('%1..%2', X, X);
            'nand':
                FR.SetFilter('<>%1&<>%2', X, X);
        end;
    end;

    [TryFunction]
    procedure TryVariant(var FR: FieldRef; Form: Text; X: Variant)
    begin
        case Form of
            'range':
                FR.SetRange(X);
            'ne':
                FR.SetFilter('<>%1', X);
            'f1':
                FR.SetFilter('%1', X);
            'gt':
                FR.SetFilter('>%1', X);
            'lt':
                FR.SetFilter('<%1', X);
            'ge':
                FR.SetFilter('>=%1', X);
            'le':
                FR.SetFilter('<=%1', X);
            'from':
                FR.SetFilter('%1..', X);
            'upto':
                FR.SetFilter('..%1', X);
            'range2':
                FR.SetRange(X, X);
            'or':
                FR.SetFilter('%1|%2', X, X);
            'to':
                FR.SetFilter('%1..%2', X, X);
            'nand':
                FR.SetFilter('<>%1&<>%2', X, X);
        end;
    end;

    [TryFunction]
    procedure FromLocalText(var FR: FieldRef; Form: Text; T: Text)
    var
        L: Text;
    begin
        L := T;
        case Form of
            'range':
                FR.SetRange(L);
            'ne':
                FR.SetFilter('<>%1', L);
            'f1':
                FR.SetFilter('%1', L);
            'gt':
                FR.SetFilter('>%1', L);
            'lt':
                FR.SetFilter('<%1', L);
            'ge':
                FR.SetFilter('>=%1', L);
            'le':
                FR.SetFilter('<=%1', L);
            'from':
                FR.SetFilter('%1..', L);
            'upto':
                FR.SetFilter('..%1', L);
            'range2':
                FR.SetRange(L, L);
            'or':
                FR.SetFilter('%1|%2', L, L);
            'to':
                FR.SetFilter('%1..%2', L, L);
            'nand':
                FR.SetFilter('<>%1&<>%2', L, L);
        end;
    end;

    [TryFunction]
    procedure FromLocalCode(var FR: FieldRef; Form: Text; T: Text)
    var
        L: Code[50];
    begin
        L := T;
        case Form of
            'range':
                FR.SetRange(L);
            'ne':
                FR.SetFilter('<>%1', L);
            'f1':
                FR.SetFilter('%1', L);
            'gt':
                FR.SetFilter('>%1', L);
            'lt':
                FR.SetFilter('<%1', L);
            'ge':
                FR.SetFilter('>=%1', L);
            'le':
                FR.SetFilter('<=%1', L);
            'from':
                FR.SetFilter('%1..', L);
            'upto':
                FR.SetFilter('..%1', L);
            'range2':
                FR.SetRange(L, L);
            'or':
                FR.SetFilter('%1|%2', L, L);
            'to':
                FR.SetFilter('%1..%2', L, L);
            'nand':
                FR.SetFilter('<>%1&<>%2', L, L);
        end;
    end;

    [TryFunction]
    procedure FromGlobalText(var FR: FieldRef; Form: Text; T: Text)
    begin
        GlobalText := T;
        case Form of
            'range':
                FR.SetRange(GlobalText);
            'ne':
                FR.SetFilter('<>%1', GlobalText);
            'f1':
                FR.SetFilter('%1', GlobalText);
            'gt':
                FR.SetFilter('>%1', GlobalText);
            'lt':
                FR.SetFilter('<%1', GlobalText);
            'ge':
                FR.SetFilter('>=%1', GlobalText);
            'le':
                FR.SetFilter('<=%1', GlobalText);
            'from':
                FR.SetFilter('%1..', GlobalText);
            'upto':
                FR.SetFilter('..%1', GlobalText);
            'range2':
                FR.SetRange(GlobalText, GlobalText);
            'or':
                FR.SetFilter('%1|%2', GlobalText, GlobalText);
            'to':
                FR.SetFilter('%1..%2', GlobalText, GlobalText);
            'nand':
                FR.SetFilter('<>%1&<>%2', GlobalText, GlobalText);
        end;
    end;

    [TryFunction]
    procedure FromGlobalCode(var FR: FieldRef; Form: Text; T: Text)
    begin
        GlobalCode := T;
        case Form of
            'range':
                FR.SetRange(GlobalCode);
            'ne':
                FR.SetFilter('<>%1', GlobalCode);
            'f1':
                FR.SetFilter('%1', GlobalCode);
            'gt':
                FR.SetFilter('>%1', GlobalCode);
            'lt':
                FR.SetFilter('<%1', GlobalCode);
            'ge':
                FR.SetFilter('>=%1', GlobalCode);
            'le':
                FR.SetFilter('<=%1', GlobalCode);
            'from':
                FR.SetFilter('%1..', GlobalCode);
            'upto':
                FR.SetFilter('..%1', GlobalCode);
            'range2':
                FR.SetRange(GlobalCode, GlobalCode);
            'or':
                FR.SetFilter('%1|%2', GlobalCode, GlobalCode);
            'to':
                FR.SetFilter('%1..%2', GlobalCode, GlobalCode);
            'nand':
                FR.SetFilter('<>%1&<>%2', GlobalCode, GlobalCode);
        end;
    end;

    [TryFunction]
    procedure FromArrayElement(var FR: FieldRef; Form: Text; T: Text)
    var
        A: array[2] of Text;
    begin
        A[2] := T;
        case Form of
            'range':
                FR.SetRange(A[2]);
            'ne':
                FR.SetFilter('<>%1', A[2]);
            'f1':
                FR.SetFilter('%1', A[2]);
            'gt':
                FR.SetFilter('>%1', A[2]);
            'lt':
                FR.SetFilter('<%1', A[2]);
            'ge':
                FR.SetFilter('>=%1', A[2]);
            'le':
                FR.SetFilter('<=%1', A[2]);
            'from':
                FR.SetFilter('%1..', A[2]);
            'upto':
                FR.SetFilter('..%1', A[2]);
            'range2':
                FR.SetRange(A[2], A[2]);
            'or':
                FR.SetFilter('%1|%2', A[2], A[2]);
            'to':
                FR.SetFilter('%1..%2', A[2], A[2]);
            'nand':
                FR.SetFilter('<>%1&<>%2', A[2], A[2]);
        end;
    end;

    [TryFunction]
    procedure FromCodeField(var FR: FieldRef; Form: Text; T: Text)
    var
        Row: Record "FRF Text Letter Row";
    begin
        Row.Cod := T;
        case Form of
            'range':
                FR.SetRange(Row.Cod);
            'ne':
                FR.SetFilter('<>%1', Row.Cod);
            'f1':
                FR.SetFilter('%1', Row.Cod);
            'gt':
                FR.SetFilter('>%1', Row.Cod);
            'lt':
                FR.SetFilter('<%1', Row.Cod);
            'ge':
                FR.SetFilter('>=%1', Row.Cod);
            'le':
                FR.SetFilter('<=%1', Row.Cod);
            'from':
                FR.SetFilter('%1..', Row.Cod);
            'upto':
                FR.SetFilter('..%1', Row.Cod);
            'range2':
                FR.SetRange(Row.Cod, Row.Cod);
            'or':
                FR.SetFilter('%1|%2', Row.Cod, Row.Cod);
            'to':
                FR.SetFilter('%1..%2', Row.Cod, Row.Cod);
            'nand':
                FR.SetFilter('<>%1&<>%2', Row.Cod, Row.Cod);
        end;
    end;

    [TryFunction]
    procedure FromTextField(var FR: FieldRef; Form: Text; T: Text)
    var
        Row: Record "FRF Text Letter Row";
    begin
        Row.Txt := T;
        case Form of
            'range':
                FR.SetRange(Row.Txt);
            'ne':
                FR.SetFilter('<>%1', Row.Txt);
            'f1':
                FR.SetFilter('%1', Row.Txt);
            'gt':
                FR.SetFilter('>%1', Row.Txt);
            'lt':
                FR.SetFilter('<%1', Row.Txt);
            'ge':
                FR.SetFilter('>=%1', Row.Txt);
            'le':
                FR.SetFilter('<=%1', Row.Txt);
            'from':
                FR.SetFilter('%1..', Row.Txt);
            'upto':
                FR.SetFilter('..%1', Row.Txt);
            'range2':
                FR.SetRange(Row.Txt, Row.Txt);
            'or':
                FR.SetFilter('%1|%2', Row.Txt, Row.Txt);
            'to':
                FR.SetFilter('%1..%2', Row.Txt, Row.Txt);
            'nand':
                FR.SetFilter('<>%1&<>%2', Row.Txt, Row.Txt);
        end;
    end;

    [TryFunction]
    procedure FromFunctionResult(var FR: FieldRef; Form: Text; T: Text)
    begin
        GlobalText := T;
        case Form of
            'range':
                FR.SetRange(Read());
            'ne':
                FR.SetFilter('<>%1', Read());
            'f1':
                FR.SetFilter('%1', Read());
            'gt':
                FR.SetFilter('>%1', Read());
            'lt':
                FR.SetFilter('<%1', Read());
            'ge':
                FR.SetFilter('>=%1', Read());
            'le':
                FR.SetFilter('<=%1', Read());
            'from':
                FR.SetFilter('%1..', Read());
            'upto':
                FR.SetFilter('..%1', Read());
            'range2':
                FR.SetRange(Read(), Read());
            'or':
                FR.SetFilter('%1|%2', Read(), Read());
            'to':
                FR.SetFilter('%1..%2', Read(), Read());
            'nand':
                FR.SetFilter('<>%1&<>%2', Read(), Read());
        end;
    end;

    [TryFunction]
    procedure FromExpression(var FR: FieldRef; Form: Text; T: Text)
    begin
        case Form of
            'range':
                FR.SetRange(CopyStr(T, 1, 1) + CopyStr(T, 2));
            'ne':
                FR.SetFilter('<>%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'f1':
                FR.SetFilter('%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'gt':
                FR.SetFilter('>%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'lt':
                FR.SetFilter('<%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'ge':
                FR.SetFilter('>=%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'le':
                FR.SetFilter('<=%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'from':
                FR.SetFilter('%1..', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'upto':
                FR.SetFilter('..%1', CopyStr(T, 1, 1) + CopyStr(T, 2));
            'range2':
                FR.SetRange(CopyStr(T, 1, 1) + CopyStr(T, 2), CopyStr(T, 1, 1) + CopyStr(T, 2));
            'or':
                FR.SetFilter('%1|%2', CopyStr(T, 1, 1) + CopyStr(T, 2), CopyStr(T, 1, 1) + CopyStr(T, 2));
            'to':
                FR.SetFilter('%1..%2', CopyStr(T, 1, 1) + CopyStr(T, 2), CopyStr(T, 1, 1) + CopyStr(T, 2));
            'nand':
                FR.SetFilter('<>%1&<>%2', CopyStr(T, 1, 1) + CopyStr(T, 2), CopyStr(T, 1, 1) + CopyStr(T, 2));
        end;
    end;

    [TryFunction]
    procedure FromLiteral(var FR: FieldRef; Form: Text; T: Text)
    begin
        case Form of
            'range':
                FR.SetRange('ABC');
            'ne':
                FR.SetFilter('<>%1', 'ABC');
            'f1':
                FR.SetFilter('%1', 'ABC');
            'gt':
                FR.SetFilter('>%1', 'ABC');
            'lt':
                FR.SetFilter('<%1', 'ABC');
            'ge':
                FR.SetFilter('>=%1', 'ABC');
            'le':
                FR.SetFilter('<=%1', 'ABC');
            'from':
                FR.SetFilter('%1..', 'ABC');
            'upto':
                FR.SetFilter('..%1', 'ABC');
            'range2':
                FR.SetRange('ABC', 'ABC');
            'or':
                FR.SetFilter('%1|%2', 'ABC', 'ABC');
            'to':
                FR.SetFilter('%1..%2', 'ABC', 'ABC');
            'nand':
                FR.SetFilter('<>%1&<>%2', 'ABC', 'ABC');
        end;
    end;

    [TryFunction]
    procedure FromLabelValue(var FR: FieldRef; Form: Text; T: Text)
    begin
        case Form of
            'range':
                FR.SetRange(LabelTok);
            'ne':
                FR.SetFilter('<>%1', LabelTok);
            'f1':
                FR.SetFilter('%1', LabelTok);
            'gt':
                FR.SetFilter('>%1', LabelTok);
            'lt':
                FR.SetFilter('<%1', LabelTok);
            'ge':
                FR.SetFilter('>=%1', LabelTok);
            'le':
                FR.SetFilter('<=%1', LabelTok);
            'from':
                FR.SetFilter('%1..', LabelTok);
            'upto':
                FR.SetFilter('..%1', LabelTok);
            'range2':
                FR.SetRange(LabelTok, LabelTok);
            'or':
                FR.SetFilter('%1|%2', LabelTok, LabelTok);
            'to':
                FR.SetFilter('%1..%2', LabelTok, LabelTok);
            'nand':
                FR.SetFilter('<>%1&<>%2', LabelTok, LabelTok);
        end;
    end;

    [TryFunction]
    procedure FromValueOfCode(var FR: FieldRef; Form: Text; T: Text)
    var
        Row: Record "FRF Text Letter Row";
        RR: RecordRef;
        V: FieldRef;
    begin
        Row.Cod := T;
        RR.GetTable(Row);
        V := RR.Field(6);
        case Form of
            'range':
                FR.SetRange(V.Value());
            'ne':
                FR.SetFilter('<>%1', V.Value());
            'f1':
                FR.SetFilter('%1', V.Value());
            'gt':
                FR.SetFilter('>%1', V.Value());
            'lt':
                FR.SetFilter('<%1', V.Value());
            'ge':
                FR.SetFilter('>=%1', V.Value());
            'le':
                FR.SetFilter('<=%1', V.Value());
            'from':
                FR.SetFilter('%1..', V.Value());
            'upto':
                FR.SetFilter('..%1', V.Value());
            'range2':
                FR.SetRange(V.Value(), V.Value());
            'or':
                FR.SetFilter('%1|%2', V.Value(), V.Value());
            'to':
                FR.SetFilter('%1..%2', V.Value(), V.Value());
            'nand':
                FR.SetFilter('<>%1&<>%2', V.Value(), V.Value());
        end;
    end;

    [TryFunction]
    procedure FromValueOfText(var FR: FieldRef; Form: Text; T: Text)
    var
        Row: Record "FRF Text Letter Row";
        RR: RecordRef;
        V: FieldRef;
    begin
        Row.Txt := T;
        RR.GetTable(Row);
        V := RR.Field(7);
        case Form of
            'range':
                FR.SetRange(V.Value());
            'ne':
                FR.SetFilter('<>%1', V.Value());
            'f1':
                FR.SetFilter('%1', V.Value());
            'gt':
                FR.SetFilter('>%1', V.Value());
            'lt':
                FR.SetFilter('<%1', V.Value());
            'ge':
                FR.SetFilter('>=%1', V.Value());
            'le':
                FR.SetFilter('<=%1', V.Value());
            'from':
                FR.SetFilter('%1..', V.Value());
            'upto':
                FR.SetFilter('..%1', V.Value());
            'range2':
                FR.SetRange(V.Value(), V.Value());
            'or':
                FR.SetFilter('%1|%2', V.Value(), V.Value());
            'to':
                FR.SetFilter('%1..%2', V.Value(), V.Value());
            'nand':
                FR.SetFilter('<>%1&<>%2', V.Value(), V.Value());
        end;
    end;

    [TryFunction]
    procedure FromVariantOfText(var FR: FieldRef; Form: Text; T: Text)
    var
        V: Variant;
    begin
        V := T;
        case Form of
            'range':
                FR.SetRange(V);
            'ne':
                FR.SetFilter('<>%1', V);
            'f1':
                FR.SetFilter('%1', V);
            'gt':
                FR.SetFilter('>%1', V);
            'lt':
                FR.SetFilter('<%1', V);
            'ge':
                FR.SetFilter('>=%1', V);
            'le':
                FR.SetFilter('<=%1', V);
            'from':
                FR.SetFilter('%1..', V);
            'upto':
                FR.SetFilter('..%1', V);
            'range2':
                FR.SetRange(V, V);
            'or':
                FR.SetFilter('%1|%2', V, V);
            'to':
                FR.SetFilter('%1..%2', V, V);
            'nand':
                FR.SetFilter('<>%1&<>%2', V, V);
        end;
    end;

    [TryFunction]
    procedure FromVariantOfCode(var FR: FieldRef; Form: Text; T: Text)
    var
        V: Variant;
        C: Code[50];
    begin
        C := T;
        V := C;
        case Form of
            'range':
                FR.SetRange(V);
            'ne':
                FR.SetFilter('<>%1', V);
            'f1':
                FR.SetFilter('%1', V);
            'gt':
                FR.SetFilter('>%1', V);
            'lt':
                FR.SetFilter('<%1', V);
            'ge':
                FR.SetFilter('>=%1', V);
            'le':
                FR.SetFilter('<=%1', V);
            'from':
                FR.SetFilter('%1..', V);
            'upto':
                FR.SetFilter('..%1', V);
            'range2':
                FR.SetRange(V, V);
            'or':
                FR.SetFilter('%1|%2', V, V);
            'to':
                FR.SetFilter('%1..%2', V, V);
            'nand':
                FR.SetFilter('<>%1&<>%2', V, V);
        end;
    end;

    [TryFunction]
    procedure FromVariantOfValue(var FR: FieldRef; Form: Text; T: Text)
    var
        V: Variant;
        Row: Record "FRF Text Letter Row";
        RR: RecordRef;
        F: FieldRef;
    begin
        Row.Cod := T;
        RR.GetTable(Row);
        F := RR.Field(6);
        V := F.Value();
        case Form of
            'range':
                FR.SetRange(V);
            'ne':
                FR.SetFilter('<>%1', V);
            'f1':
                FR.SetFilter('%1', V);
            'gt':
                FR.SetFilter('>%1', V);
            'lt':
                FR.SetFilter('<%1', V);
            'ge':
                FR.SetFilter('>=%1', V);
            'le':
                FR.SetFilter('<=%1', V);
            'from':
                FR.SetFilter('%1..', V);
            'upto':
                FR.SetFilter('..%1', V);
            'range2':
                FR.SetRange(V, V);
            'or':
                FR.SetFilter('%1|%2', V, V);
            'to':
                FR.SetFilter('%1..%2', V, V);
            'nand':
                FR.SetFilter('<>%1&<>%2', V, V);
        end;
    end;

    [TryFunction]
    procedure FromListElement(var FR: FieldRef; Form: Text; T: Text)
    var
        L: List of [Text];
    begin
        L.Add(T);
        case Form of
            'range':
                FR.SetRange(L.Get(1));
            'ne':
                FR.SetFilter('<>%1', L.Get(1));
            'f1':
                FR.SetFilter('%1', L.Get(1));
            'gt':
                FR.SetFilter('>%1', L.Get(1));
            'lt':
                FR.SetFilter('<%1', L.Get(1));
            'ge':
                FR.SetFilter('>=%1', L.Get(1));
            'le':
                FR.SetFilter('<=%1', L.Get(1));
            'from':
                FR.SetFilter('%1..', L.Get(1));
            'upto':
                FR.SetFilter('..%1', L.Get(1));
            'range2':
                FR.SetRange(L.Get(1), L.Get(1));
            'or':
                FR.SetFilter('%1|%2', L.Get(1), L.Get(1));
            'to':
                FR.SetFilter('%1..%2', L.Get(1), L.Get(1));
            'nand':
                FR.SetFilter('<>%1&<>%2', L.Get(1), L.Get(1));
        end;
    end;

    procedure TrySource(var FR: FieldRef; Source: Text; Form: Text; T: Text): Boolean
    begin
        case Source of
            'LocalText':
                exit(FromLocalText(FR, Form, T));
            'LocalCode':
                exit(FromLocalCode(FR, Form, T));
            'GlobalText':
                exit(FromGlobalText(FR, Form, T));
            'GlobalCode':
                exit(FromGlobalCode(FR, Form, T));
            'ArrayElement':
                exit(FromArrayElement(FR, Form, T));
            'CodeField':
                exit(FromCodeField(FR, Form, T));
            'TextField':
                exit(FromTextField(FR, Form, T));
            'FunctionResult':
                exit(FromFunctionResult(FR, Form, T));
            'Expression':
                exit(FromExpression(FR, Form, T));
            'Literal':
                exit(FromLiteral(FR, Form, T));
            'LabelValue':
                exit(FromLabelValue(FR, Form, T));
            'ValueOfCode':
                exit(FromValueOfCode(FR, Form, T));
            'ValueOfText':
                exit(FromValueOfText(FR, Form, T));
            'VariantOfText':
                exit(FromVariantOfText(FR, Form, T));
            'VariantOfCode':
                exit(FromVariantOfCode(FR, Form, T));
            'VariantOfValue':
                exit(FromVariantOfValue(FR, Form, T));
            'ListElement':
                exit(FromListElement(FR, Form, T));
        end;
    end;

    [TryFunction]
    procedure TrySecond(var FR: FieldRef; Second: Text; Form: Text; X: Code[50])
    var
        C2: Code[50];
        V: Variant;
    begin
        C2 := 'B2';
        V := 5;
        case Second + Form of
            'Coderange2':
                FR.SetRange(X, C2);
            'Codeor':
                FR.SetFilter('%1|%2', X, C2);
            'Codeto':
                FR.SetFilter('%1..%2', X, C2);
            'Codenand':
                FR.SetFilter('<>%1&<>%2', X, C2);
            'Integerrange2':
                FR.SetRange(X, 5);
            'Integeror':
                FR.SetFilter('%1|%2', X, 5);
            'Integerto':
                FR.SetFilter('%1..%2', X, 5);
            'Integernand':
                FR.SetFilter('<>%1&<>%2', X, 5);
            'Digitsrange2':
                FR.SetRange(X, '7');
            'Digitsor':
                FR.SetFilter('%1|%2', X, '7');
            'Digitsto':
                FR.SetFilter('%1..%2', X, '7');
            'Digitsnand':
                FR.SetFilter('<>%1&<>%2', X, '7');
            'Emptyrange2':
                FR.SetRange(X, '');
            'Emptyor':
                FR.SetFilter('%1|%2', X, '');
            'Emptyto':
                FR.SetFilter('%1..%2', X, '');
            'Emptynand':
                FR.SetFilter('<>%1&<>%2', X, '');
            'Variantrange2':
                FR.SetRange(X, V);
            'Variantor':
                FR.SetFilter('%1|%2', X, V);
            'Variantto':
                FR.SetFilter('%1..%2', X, V);
            'Variantnand':
                FR.SetFilter('<>%1&<>%2', X, V);
            'Decimalrange2':
                FR.SetRange(X, 2.5);
            'Decimalor':
                FR.SetFilter('%1|%2', X, 2.5);
            'Decimalto':
                FR.SetFilter('%1..%2', X, 2.5);
            'Decimalnand':
                FR.SetFilter('<>%1&<>%2', X, 2.5);
            'Booleanrange2':
                FR.SetRange(X, true);
            'Booleanor':
                FR.SetFilter('%1|%2', X, true);
            'Booleanto':
                FR.SetFilter('%1..%2', X, true);
            'Booleannand':
                FR.SetFilter('<>%1&<>%2', X, true);
        end;
    end;

    [TryFunction]
    procedure TryRecord(var Row: Record "FRF Text Letter Row"; FieldNo: Integer; Form: Text; X: Variant)
    begin
        case Format(FieldNo) + Form of
            '2range':
                Row.SetRange(Int, X);
            '2ne':
                Row.SetFilter(Int, '<>%1', X);
            '2f1':
                Row.SetFilter(Int, '%1', X);
            '2gt':
                Row.SetFilter(Int, '>%1', X);
            '2lt':
                Row.SetFilter(Int, '<%1', X);
            '2ge':
                Row.SetFilter(Int, '>=%1', X);
            '2le':
                Row.SetFilter(Int, '<=%1', X);
            '2from':
                Row.SetFilter(Int, '%1..', X);
            '2upto':
                Row.SetFilter(Int, '..%1', X);
            '2range2':
                Row.SetRange(Int, X, X);
            '2or':
                Row.SetFilter(Int, '%1|%2', X, X);
            '2to':
                Row.SetFilter(Int, '%1..%2', X, X);
            '2nand':
                Row.SetFilter(Int, '<>%1&<>%2', X, X);
            '3range':
                Row.SetRange(Big, X);
            '3ne':
                Row.SetFilter(Big, '<>%1', X);
            '3f1':
                Row.SetFilter(Big, '%1', X);
            '3gt':
                Row.SetFilter(Big, '>%1', X);
            '3lt':
                Row.SetFilter(Big, '<%1', X);
            '3ge':
                Row.SetFilter(Big, '>=%1', X);
            '3le':
                Row.SetFilter(Big, '<=%1', X);
            '3from':
                Row.SetFilter(Big, '%1..', X);
            '3upto':
                Row.SetFilter(Big, '..%1', X);
            '3range2':
                Row.SetRange(Big, X, X);
            '3or':
                Row.SetFilter(Big, '%1|%2', X, X);
            '3to':
                Row.SetFilter(Big, '%1..%2', X, X);
            '3nand':
                Row.SetFilter(Big, '<>%1&<>%2', X, X);
            '4range':
                Row.SetRange(Dec, X);
            '4ne':
                Row.SetFilter(Dec, '<>%1', X);
            '4f1':
                Row.SetFilter(Dec, '%1', X);
            '4gt':
                Row.SetFilter(Dec, '>%1', X);
            '4lt':
                Row.SetFilter(Dec, '<%1', X);
            '4ge':
                Row.SetFilter(Dec, '>=%1', X);
            '4le':
                Row.SetFilter(Dec, '<=%1', X);
            '4from':
                Row.SetFilter(Dec, '%1..', X);
            '4upto':
                Row.SetFilter(Dec, '..%1', X);
            '4range2':
                Row.SetRange(Dec, X, X);
            '4or':
                Row.SetFilter(Dec, '%1|%2', X, X);
            '4to':
                Row.SetFilter(Dec, '%1..%2', X, X);
            '4nand':
                Row.SetFilter(Dec, '<>%1&<>%2', X, X);
            '8range':
                Row.SetRange(Cnt, X);
            '8ne':
                Row.SetFilter(Cnt, '<>%1', X);
            '8f1':
                Row.SetFilter(Cnt, '%1', X);
            '8gt':
                Row.SetFilter(Cnt, '>%1', X);
            '8lt':
                Row.SetFilter(Cnt, '<%1', X);
            '8ge':
                Row.SetFilter(Cnt, '>=%1', X);
            '8le':
                Row.SetFilter(Cnt, '<=%1', X);
            '8from':
                Row.SetFilter(Cnt, '%1..', X);
            '8upto':
                Row.SetFilter(Cnt, '..%1', X);
            '8range2':
                Row.SetRange(Cnt, X, X);
            '8or':
                Row.SetFilter(Cnt, '%1|%2', X, X);
            '8to':
                Row.SetFilter(Cnt, '%1..%2', X, X);
            '8nand':
                Row.SetFilter(Cnt, '<>%1&<>%2', X, X);
            '9range':
                Row.SetRange(IntFlt, X);
            '9ne':
                Row.SetFilter(IntFlt, '<>%1', X);
            '9f1':
                Row.SetFilter(IntFlt, '%1', X);
            '9gt':
                Row.SetFilter(IntFlt, '>%1', X);
            '9lt':
                Row.SetFilter(IntFlt, '<%1', X);
            '9ge':
                Row.SetFilter(IntFlt, '>=%1', X);
            '9le':
                Row.SetFilter(IntFlt, '<=%1', X);
            '9from':
                Row.SetFilter(IntFlt, '%1..', X);
            '9upto':
                Row.SetFilter(IntFlt, '..%1', X);
            '9range2':
                Row.SetRange(IntFlt, X, X);
            '9or':
                Row.SetFilter(IntFlt, '%1|%2', X, X);
            '9to':
                Row.SetFilter(IntFlt, '%1..%2', X, X);
            '9nand':
                Row.SetFilter(IntFlt, '<>%1&<>%2', X, X);
        end;
    end;

    // Counts one call: the expected error of the text T on a field of the type TypeName, or any other result.
    procedure Count(Name: Text; T: Text; TypeName: Text; Ok: Boolean; FilterNow: Text; FilterBefore: Text)
    var
        Result: Text;
        ExpectedText: Text;
        ExpectedCode: Text;
    begin
#if BC28PLUS
        ExpectedText := StrSubstNo('The value "%1" can''t be evaluated into type %2.', T, TypeName);
        ExpectedCode := 'Evaluate:Format';
#else // BC 27.5 gives another text and code (LTFTNProbe.Codeunit.al)
        ExpectedText := StrSubstNo('The type Nav%1 is unknown.', TypeName);
        ExpectedCode := 'NotSupportedType';
#endif
        Total += 1;
        if Ok then
            Result := 'ok: ' + FilterNow
        else
            if (GetLastErrorText() <> ExpectedText) or (GetLastErrorCode() <> ExpectedCode) then
                Result := GetLastErrorText() + ' | ' + GetLastErrorCode()
            else
                if FilterNow <> FilterBefore then
                    Result := 'filter ' + FilterNow;
        ClearLastError();
        if Result = '' then
            Matching += 1
        else
            Other += Name + ': ' + Result + '; ';
    end;

    procedure Summary(): Text
    begin
        exit(StrSubstNo('%1 of %2 %3', Matching, Total, Other).TrimEnd(' '));
    end;
}

codeunit 77486 "FRF Text Letter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure Texts() Result: List of [Text]
    begin
        Result.Add('A');
        Result.Add('E');
        Result.Add('X');
        Result.Add('Z');
        Result.Add('a');
        Result.Add('e');
        Result.Add('B7');
        Result.Add('7B');
        Result.Add('E5');
        Result.Add('5E');
        Result.Add('1E5');
        Result.Add('1e5');
        Result.Add('1E+5');
        Result.Add('1E-5');
        Result.Add('1E0');
        Result.Add('2E10');
        Result.Add('12E3');
        Result.Add('1D5');
        Result.Add('1F');
        Result.Add('1L');
        Result.Add('1M');
        Result.Add('0X1F');
        Result.Add('0x1f');
        Result.Add('FF');
        Result.Add('BEEF');
        Result.Add('DEAD12');
        Result.Add('INF');
        Result.Add('NaN');
        Result.Add('Infinity');
        Result.Add('TRUE');
        Result.Add('false');
        Result.Add('Yes');
        Result.Add('No');
        Result.Add('NULL');
        Result.Add('TODAY');
        Result.Add('W');
        Result.Add('T');
        Result.Add('abc');
        Result.Add('Ab1');
        Result.Add('cust001');
        Result.Add('C00010');
        Result.Add('10000A');
        Result.Add('A10000');
        Result.Add('0A');
        Result.Add('A0');
        Result.Add('00A');
        Result.Add('1A1');
        Result.Add('A1A');
        Result.Add('9999999999A');
        Result.Add('A9999999999');
        Result.Add('11111111111111111111A');
        Result.Add('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
        Result.Add('ITEM-1');
        Result.Add('A-1');
        Result.Add('-A');
        Result.Add('+A');
        Result.Add('A 1');
        Result.Add('1 A');
        Result.Add('A.B');
        Result.Add('1.A');
        Result.Add('A.1');
        Result.Add('1,A');
        Result.Add('A_B');
        Result.Add('%1A');
        Result.Add('%A');
        Result.Add('A*');
        Result.Add('*A');
        Result.Add('?A');
        Result.Add('@A');
        Result.Add('A..B');
        Result.Add('A|B');
        Result.Add('A&B');
        Result.Add('<A');
        Result.Add('>5A');
        Result.Add('(A)');
        Result.Add('=A');
        Result.Add('$A');
        Result.Add('#A');
        Result.Add('A/B');
        Result.Add('1:A');
        Result.Add('"A"');
    end;

    // Every text in every call, as a Code, a Text and a Variant, on the Integer field.
    [Test]
    procedure Texts_Int()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        T: Text;
        Ok: Boolean;
        C: Code[50];
        V: Variant;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(2);
        foreach T in Texts() do
            foreach Form in Calls.Forms() do begin
                C := T;
                V := T;
                Ok := Calls.TryCode(FR, Form, C);
                Calls.Count(T + ' Code ' + Form, C, 'Integer', Ok, FR.GetFilter(), '');
                Ok := Calls.TryText(FR, Form, T);
                Calls.Count(T + ' Text ' + Form, T, 'Integer', Ok, FR.GetFilter(), '');
                Ok := Calls.TryVariant(FR, Form, V);
                Calls.Count(T + ' Variant ' + Form, T, 'Integer', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('3159 of 3159', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // Every text in every call, as a Code, a Text and a Variant, on the BigInteger field.
    [Test]
    procedure Texts_Big()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        T: Text;
        Ok: Boolean;
        C: Code[50];
        V: Variant;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(3);
        foreach T in Texts() do
            foreach Form in Calls.Forms() do begin
                C := T;
                V := T;
                Ok := Calls.TryCode(FR, Form, C);
                Calls.Count(T + ' Code ' + Form, C, 'BigInteger', Ok, FR.GetFilter(), '');
                Ok := Calls.TryText(FR, Form, T);
                Calls.Count(T + ' Text ' + Form, T, 'BigInteger', Ok, FR.GetFilter(), '');
                Ok := Calls.TryVariant(FR, Form, V);
                Calls.Count(T + ' Variant ' + Form, T, 'BigInteger', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('3159 of 3159', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // Every text in every call, as a Code, a Text and a Variant, on the Decimal field.
    [Test]
    procedure Texts_Dec()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        T: Text;
        Ok: Boolean;
        C: Code[50];
        V: Variant;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(4);
        foreach T in Texts() do
            foreach Form in Calls.Forms() do begin
                C := T;
                V := T;
                Ok := Calls.TryCode(FR, Form, C);
                Calls.Count(T + ' Code ' + Form, C, 'Decimal', Ok, FR.GetFilter(), '');
                Ok := Calls.TryText(FR, Form, T);
                Calls.Count(T + ' Text ' + Form, T, 'Decimal', Ok, FR.GetFilter(), '');
                Ok := Calls.TryVariant(FR, Form, V);
                Calls.Count(T + ' Variant ' + Form, T, 'Decimal', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('3159 of 3159', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // ABC from every source in every call on the Integer field.
    [Test]
    procedure Sources_Int()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        T: Text;
        Ok: Boolean;
        Source: Text;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(2);
        foreach Source in Calls.Sources() do
            foreach Form in Calls.Forms() do begin
                Ok := Calls.TrySource(FR, Source, Form, 'ABC');
                Calls.Count(Source + ' ' + Form, 'ABC', 'Integer', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('221 of 221', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // ABC from every source in every call on the BigInteger field.
    [Test]
    procedure Sources_Big()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        T: Text;
        Ok: Boolean;
        Source: Text;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(3);
        foreach Source in Calls.Sources() do
            foreach Form in Calls.Forms() do begin
                Ok := Calls.TrySource(FR, Source, Form, 'ABC');
                Calls.Count(Source + ' ' + Form, 'ABC', 'BigInteger', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('221 of 221', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // ABC from every source in every call on the Decimal field.
    [Test]
    procedure Sources_Dec()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        T: Text;
        Ok: Boolean;
        Source: Text;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(4);
        foreach Source in Calls.Sources() do
            foreach Form in Calls.Forms() do begin
                Ok := Calls.TrySource(FR, Source, Form, 'ABC');
                Calls.Count(Source + ' ' + Form, 'ABC', 'Decimal', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('221 of 221', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: Temporary.
    [Test]
    procedure State_Temporary()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row", true);
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FilterGroup1.
    [Test]
    procedure State_FilterGroup1()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        RR.FilterGroup(1);
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FilterGroup2.
    [Test]
    procedure State_FilterGroup2()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        RR.FilterGroup(2);
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FilterGroup6.
    [Test]
    procedure State_FilterGroup6()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        RR.FilterGroup(6);
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FilterGroupMinus1.
    [Test]
    procedure State_FilterGroupMinus1()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        RR.FilterGroup(-1);
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: PrimaryKey.
    [Test]
    procedure State_PrimaryKey()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(1);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: SecondaryKey.
    [Test]
    procedure State_SecondaryKey()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(5);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FlowField.
    [Test]
    procedure State_FlowField()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(8);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FlowFilterInteger.
    [Test]
    procedure State_FlowFilterInteger()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(9);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: FlowFilterDecimal.
    [Test]
    procedure State_FlowFilterDecimal()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(10);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Decimal', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Decimal', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Decimal', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: ExtensionField.
    [Test]
    procedure State_ExtensionField()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(77490);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: KeyRefField.
    [Test]
    procedure State_KeyRefField()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        KR: KeyRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: GetTable.
    [Test]
    procedure State_GetTable()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Row: Record "FRF Text Letter Row";
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.GetTable(Row);
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 as a Code, a Text and a Variant in every call: VirtualTable.
    [Test]
    procedure State_VirtualTable()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::Integer);
        FR := RR.Field(1);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryCode(FR, Form, 'AB1');
            Calls.Count('Code ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryText(FR, Form, 'AB1');
            Calls.Count('Text ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
            Ok := Calls.TryVariant(FR, Form, 'AB1');
            Calls.Count('Variant ' + Form, 'AB1', 'Integer', Ok, FR.GetFilter(), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // A1 as the first of two values, the second one of another type or text: the error names the first.
    [Test]
    procedure SecondValue_AnyType()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Second: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(2);
        foreach Second in 'Code|Integer|Digits|Empty|Variant|Decimal|Boolean'.Split('|') do
            foreach Form in 'range2|or|to|nand'.Split('|') do begin
                Ok := Calls.TrySecond(FR, Second, Form, 'A1');
                Calls.Count(Second + ' ' + Form, 'A1', 'Integer', Ok, FR.GetFilter(), '');
            end;
        Assert.AreEqual('28 of 28', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // The field keeps the filter it had.
    [Test]
    procedure EarlierFilter_Stays()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(2);
        foreach Form in Calls.Forms() do begin
            FR.SetFilter('3|4');
            Ok := Calls.TryCode(FR, Form, 'A1');
            Calls.Count(Form, 'A1', 'Integer', Ok, FR.GetFilter(), '3|4');
        end;
        Assert.AreEqual('13 of 13', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 in a Variant in every call of Record.SetRange and Record.SetFilter: Stored.
    [Test]
    procedure Record_Stored()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        Row: Record "FRF Text Letter Row";
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryRecord(Row, 2, Form, 'AB1');
            Calls.Count('Int ' + Form, 'AB1', 'Integer', Ok, Row.GetFilter(Int), '');
            Ok := Calls.TryRecord(Row, 3, Form, 'AB1');
            Calls.Count('Big ' + Form, 'AB1', 'BigInteger', Ok, Row.GetFilter(Big), '');
            Ok := Calls.TryRecord(Row, 4, Form, 'AB1');
            Calls.Count('Dec ' + Form, 'AB1', 'Decimal', Ok, Row.GetFilter(Dec), '');
            Ok := Calls.TryRecord(Row, 8, Form, 'AB1');
            Calls.Count('Cnt ' + Form, 'AB1', 'Integer', Ok, Row.GetFilter(Cnt), '');
            Ok := Calls.TryRecord(Row, 9, Form, 'AB1');
            Calls.Count('IntFlt ' + Form, 'AB1', 'Integer', Ok, Row.GetFilter(IntFlt), '');
        end;
        Assert.AreEqual('65 of 65', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 in a Variant in every call of Record.SetRange and Record.SetFilter: Temporary.
    [Test]
    procedure Record_Temporary()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        Row: Record "FRF Text Letter Row" temporary;
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryRecord(Row, 2, Form, 'AB1');
            Calls.Count('Int ' + Form, 'AB1', 'Integer', Ok, Row.GetFilter(Int), '');
            Ok := Calls.TryRecord(Row, 3, Form, 'AB1');
            Calls.Count('Big ' + Form, 'AB1', 'BigInteger', Ok, Row.GetFilter(Big), '');
            Ok := Calls.TryRecord(Row, 4, Form, 'AB1');
            Calls.Count('Dec ' + Form, 'AB1', 'Decimal', Ok, Row.GetFilter(Dec), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 in a Variant in every call of Record.SetRange and Record.SetFilter: FilterGroup1.
    [Test]
    procedure Record_FilterGroup1()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        Row: Record "FRF Text Letter Row";
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        Row.FilterGroup(1);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryRecord(Row, 2, Form, 'AB1');
            Calls.Count('Int ' + Form, 'AB1', 'Integer', Ok, Row.GetFilter(Int), '');
            Ok := Calls.TryRecord(Row, 3, Form, 'AB1');
            Calls.Count('Big ' + Form, 'AB1', 'BigInteger', Ok, Row.GetFilter(Big), '');
            Ok := Calls.TryRecord(Row, 4, Form, 'AB1');
            Calls.Count('Dec ' + Form, 'AB1', 'Decimal', Ok, Row.GetFilter(Dec), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // AB1 in a Variant in every call of Record.SetRange and Record.SetFilter: FilterGroup2.
    [Test]
    procedure Record_FilterGroup2()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        Row: Record "FRF Text Letter Row";
        Form: Text;
        Ok: Boolean;
    begin
        Initialize();
        Row.FilterGroup(2);
        foreach Form in Calls.Forms() do begin
            Ok := Calls.TryRecord(Row, 2, Form, 'AB1');
            Calls.Count('Int ' + Form, 'AB1', 'Integer', Ok, Row.GetFilter(Int), '');
            Ok := Calls.TryRecord(Row, 3, Form, 'AB1');
            Calls.Count('Big ' + Form, 'AB1', 'BigInteger', Ok, Row.GetFilter(Big), '');
            Ok := Calls.TryRecord(Row, 4, Form, 'AB1');
            Calls.Count('Dec ' + Form, 'AB1', 'Decimal', Ok, Row.GetFilter(Dec), '');
        end;
        Assert.AreEqual('39 of 39', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // The error reaches an asserterror.
    [Test]
    procedure AssertError_OneStatement()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        RR: RecordRef;
        FR: FieldRef;
        C: Code[50];
    begin
        Initialize();
        RR.Open(Database::"FRF Text Letter Row");
        FR := RR.Field(2);
        C := 'A1';
        asserterror FR.SetFilter('<>%1', C);
        Calls.Count('ne', 'A1', 'Integer', false, FR.GetFilter(), '');
        asserterror FR.SetRange(C);
        Calls.Count('range', 'A1', 'Integer', false, FR.GetFilter(), '');
        Assert.AreEqual('2 of 2', Calls.Summary(), 'calls that raise the error of their text');
    end;

    // Filter group 6: Record.SetFilter raises nothing and sets no filter, Record.SetRange raises.
    [Test]
    procedure Record_FilterGroup6_SetFilterRaisesNothing()
    var
        Calls: Codeunit "FRF Text Letter Calls";
        Row: Record "FRF Text Letter Row";
        Form: Text;
        Results: Text;
    begin
        Initialize();
        Row.FilterGroup(6);
        foreach Form in Calls.Forms() do begin
            if Calls.TryRecord(Row, 2, Form, 'AB1') then
                Results += Form + ' ok [' + Row.GetFilter(Int) + '];'
            else
                Results += Form + ' error;';
            ClearLastError();
        end;
        Assert.AreEqual('range error;ne ok [];f1 ok [];gt ok [];lt ok [];ge ok [];le ok [];from ok [];upto ok [];range2 error;or ok [];to ok [];nand ok [];', Results, 'results in filter group 6');
    end;

    [Test]
    procedure Record_FilterGroup6_OnlySetRangeFilters()
    // CLAIM: in filter group 6 Record.SetRange raises the same error for a text with a letter as in the other groups, with one value
    //   and with two, and sets a filter for a text that is a number. Record.SetFilter sets no filter there, for that text neither.
    var
        Calls: Codeunit "FRF Text Letter Calls";
        Row: Record "FRF Text Letter Row";
        Form: Text;
        Results: Text;
        Ok: Boolean;
    begin
        Initialize();
        Row.FilterGroup(6);
        foreach Form in 'range,range2'.Split(',') do begin
            Ok := Calls.TryRecord(Row, 2, Form, 'AB1');
            Calls.Count(Form, 'AB1', 'Integer', Ok, Row.GetFilter(Int), '');
        end;
        Assert.AreEqual('2 of 2', Calls.Summary(), 'the errors of SetRange in filter group 6');
        foreach Form in Calls.Forms() do begin
            Row.SetRange(Int);
            if Calls.TryRecord(Row, 2, Form, '7') then
                Results += Form + ' [' + Row.GetFilter(Int) + '];'
            else
                Results += Form + ' error;';
        end;
        Assert.AreEqual('range [7];ne [];f1 [];gt [];lt [];ge [];le [];from [];upto [];range2 [7];or [];to [];nand [];', Results, 'the filters of the text 7 in filter group 6');
    end;
}
