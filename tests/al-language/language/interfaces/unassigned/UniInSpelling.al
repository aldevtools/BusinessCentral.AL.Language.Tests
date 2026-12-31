// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures: UniFixtures.al, UniInSpellingNs.al, "Probe Observer"
// Claims: `in` names the second operand by its codeunit when the first element is of the left side's interface, however
// that interface is written, and `NavInterfaceHandle` when it extends it. A codeunit under a `<Standard Format,N>` format
// string is its object id, padded or cut to a length. The AL compiler rejects a first element of an interface that does
// not convert to the left side's (AL0122).

using ALLanguageTests.UniSpelling;

interface "LT UNI IBaseOne"
{
    procedure One(): Text;
}

interface "LT UNI IBaseTwo"
{
    procedure Two(): Text;
}

interface "LT UNI IBoth" extends "LT UNI IBaseOne", "LT UNI IBaseTwo"
{
}

codeunit 81728 "LT UNI Both" implements "LT UNI IBoth"
{
    procedure One(): Text
    begin
        exit('1');
    end;

    procedure Two(): Text
    begin
        exit('2');
    end;
}

codeunit 81727 "LT UNI In Spelling Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        A: Codeunit "LT UNI A";
        Both: Codeunit "LT UNI Both";
        Namespaced: Codeunit "LT UNI Namespaced";
        S: Interface "LT UNI IShape";
        LowerCase: Interface "lt uni ishape";
        Extended: Interface "LT UNI IExt";
        Short: Interface "LT UNI INamespaced";
        Qualified: Interface ALLanguageTests.UniSpelling."LT UNI INamespaced";
        BaseOne: Interface "LT UNI IBaseOne";
        BothBases: Interface "LT UNI IBoth";
        Shapes: array[1] of Interface "LT UNI IShape";
        Wide: array[1] of Interface "LT UNI IExt";
        ShapeList: List of [Interface "LT UNI IShape"];
        WideList: List of [Interface "LT UNI IExt"];
        VarIface, VarCu : Variant;
        Template: Text;
        Length: Integer;

    local procedure Setup()
    var
        C: Codeunit "LT UNI C";
    begin
        S := A;
        LowerCase := A;
        Extended := C;
        Short := Namespaced;
        Qualified := Namespaced;
        BaseOne := Both;
        BothBases := Both;
        Shapes[1] := A;
        Wide[1] := C;
        Clear(ShapeList);
        Clear(WideList);
        ShapeList.Add(S);
        WideList.Add(Extended);
        VarIface := S;
        VarCu := A;
    end;

    local procedure SameResult(): Interface "LT UNI ISHAPE"
    begin
        exit(A);
    end;

    local procedure ExtendedResult(): Interface "LT UNI IExt"
    var
        C: Codeunit "LT UNI C";
    begin
        exit(C);
    end;

    [TryFunction]
    local procedure TryIn(Which: Text)
    var
        R: Boolean;
    begin
        case Which of
            'case':
                R := S in [LowerCase];
            'caseLeft':
                R := LowerCase in [S];
            'qualified':
                R := Short in [Qualified];
            'short':
                R := Qualified in [Short];
            'result':
                R := S in [SameResult()];
            'resultExtended':
                R := S in [ExtendedResult()];
            'array':
                R := S in [Shapes[1]];
            'arrayExtended':
                R := S in [Wide[1]];
            'list':
                R := S in [ShapeList.Get(1)];
            'listExtended':
                R := S in [WideList.Get(1)];
            'twoBases':
                R := BaseOne in [BothBases];
        end;
    end;

    local procedure InCell(Which: Text; Left: Integer; Second: Text)
    begin
        ClearLastError();
        if TryIn(Which) then
            Observer.Observe(Which, 'no error')
        else
            Observer.ObserveError(Which);
        Observer.Expect(Which + '|text', StrSubstNo('Unable to compare operands of type Codeunit%1 with %2.', Left, Second));
        Observer.Expect(Which + '|code', 'InvalidComparison');
    end;

    [Test]
    procedure In_FirstElementInterfaces()
    var
        C: Codeunit "LT UNI C";
        Id: Text;
    begin
        Setup();
        Id := 'Codeunit76040';
        InCell('case', 76040, Id);
        InCell('caseLeft', 76040, Id);
        InCell('qualified', 81726, 'Codeunit81726');
        InCell('short', 81726, 'Codeunit81726');
        InCell('result', 76040, Id);
        InCell('resultExtended', 76040, 'NavInterfaceHandle');
        InCell('array', 76040, Id);
        InCell('arrayExtended', 76040, 'NavInterfaceHandle');
        InCell('list', 76040, Id);
        InCell('listExtended', 76040, 'NavInterfaceHandle');
        InCell('twoBases', 81728, 'NavInterfaceHandle');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryFormat(Source: Text; var Result: Text)
    begin
        case Source of
            'iface':
                Result := Format(S, Length, Template);
            'cu':
                Result := Format(A, Length, Template);
            'varIface':
                Result := Format(VarIface, Length, Template);
            'varCu':
                Result := Format(VarCu, Length, Template);
        end;
    end;

    local procedure FormatCell(Name: Text; NewLength: Integer; NewTemplate: Text; Expected: Text)
    var
        Sources: List of [Text];
        Source, Result : Text;
    begin
        Length := NewLength;
        Template := NewTemplate;
        Sources.Add('iface');
        Sources.Add('cu');
        Sources.Add('varIface');
        Sources.Add('varCu');
        foreach Source in Sources do begin
            ClearLastError();
            if TryFormat(Source, Result) then
                Observer.Observe(Name + '.' + Source, '[' + Result + ']')
            else
                Observer.ObserveError(Name + '.' + Source);
            Observer.Expect(Name + '.' + Source, '[' + Expected + ']');
        end;
    end;

    [Test]
    procedure FormatString_StandardFormat()
    begin
        Setup();
        FormatCell('s0', 0, '<Standard Format,0>', '76040');
        FormatCell('s1', 0, '<Standard Format,1>', '76040');
        FormatCell('s2', 0, '<Standard Format,2>', '76040');
        FormatCell('s9', 0, '<Standard Format,9>', '76040');
        FormatCell('s0l8', 8, '<Standard Format,0>', '76040   ');
        FormatCell('s1l8', 8, '<Standard Format,1>', '76040   ');
        FormatCell('s2l8', 8, '<Standard Format,2>', '76040   ');
        FormatCell('s9l8', 8, '<Standard Format,9>', '76040   ');
        FormatCell('s0l2', 2, '<Standard Format,0>', '76');
        FormatCell('s9l2', 2, '<Standard Format,9>', '76');
        FormatCell('around', 0, 'x<Standard Format,0>y', 'x76040y');
        FormatCell('twice', 0, '<Standard Format,0><Standard Format,9>', '7604076040');
        FormatCell('literal', 0, 'abc', 'abc');
        FormatCell('empty', 0, '', '');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_PaddedText()
    begin
        Setup();
        FormatCell('aroundl8', 8, 'x<Standard Format,0>y', 'x76040y ');
        FormatCell('emptyl8', 8, '', '        ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCode(NewTemplate: Text)
    var
        Result: Text;
    begin
        Result := Format(S, 0, NewTemplate);
    end;

    local procedure CodeCell(Name: Text; NewTemplate: Text; ExpectedText: Text; ExpectedCode: Text)
    begin
        ClearLastError();
        if TryCode(NewTemplate) then
            Observer.Observe(Name, 'no error')
        else
            Observer.ObserveError(Name);
        Observer.Expect(Name + '|text', ExpectedText);
        Observer.Expect(Name + '|code', ExpectedCode);
    end;

    [Test]
    procedure FormatString_OtherCodesRaise()
    begin
        Setup();
        CodeCell('s3', '<Standard Format,3>', 'Standard format number 3 does not exist for the type ''None''.', 'InvalidStandardFormat');
        CodeCell('text', '<Text>', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>', 'InvalidFormatString');
        CodeCell('integer', '<Integer>', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Integer>', 'InvalidFormatString');
        Observer.Verify();
    end;
}
