// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 75147-75155 (LT OBC ...)
// Probe: from al-runner issues 8354, 8355 and 8356 (outside reporter, measured on BC 28.4 and 29.0). Evaluate of a blank text into an Option field whose
//   OptionCaption has blank entries, of an ordinal past the members or a negative one into an Option field with an OptionCaption, and of a blank text into an
//   Enum whose member has a name and a blank Caption. The pinned blank members are named " " (P131EvalOption.al, FMOptionBlankField.al) or are the first
//   member named None (EvalNamedBlankCaption.al); this file measures the other blank shapes:
//   - Option fields: members "" with caption '' (the reporter's field, members in the middle), a first member "" with caption '', a member "" with a caption
//     that is not blank, a member " " with caption '', a named member with caption '' and with caption ' ' in the middle, a member "" with caption ' ';
//   - Option field Alpha,Beta with OptionCaption 'Alpha,Beta': '2', '99', '-1', '+2', '2147483647', '2147483648', and with the result unused;
//   - Enums: a last member named Blank with Caption '' (the reporter's enum), a middle member named None with Caption ' ', two members with blank captions,
//     a middle member with Caption '' in an extensible enum, and an Enum field of the reporter's enum.
//   Each blank cell reads '', ' ', two blanks and a TAB, with the result used, and '' with the result unused. The start value is the last member, so a kept
//   value shows.
// Facts: see the Expect lines (measured by the corpus CI matrix).
// BC versions: 27+ (tested by the corpus CI matrix)

table 75147 "LT OBC Option Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Reporter; Option)
        {
            OptionMembers = First,Second,Third,,,Skip;
            OptionCaption = 'First one,Second one,Third one,,,Skip it';
        }
        field(3; FirstEmpty; Option)
        {
            OptionMembers = "",A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(4; EmptyNamedCap; Option)
        {
            OptionMembers = "",A,B;
            OptionCaption = 'Blank0,A cap,B cap';
        }
        field(5; SpaceEmptyCap; Option)
        {
            OptionMembers = " ",A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(6; NamedEmptyCap; Option)
        {
            OptionMembers = None,A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(7; NamedSpaceCapMid; Option)
        {
            OptionMembers = A,None,B;
            OptionCaption = 'A cap, ,B cap';
        }
        field(8; EmptySpaceCapMid; Option)
        {
            OptionMembers = A,"",B;
            OptionCaption = 'A cap, ,B cap';
        }
        field(9; Pair; Option)
        {
            OptionMembers = Alpha,Beta;
            OptionCaption = 'Alpha,Beta';
        }
        field(10; Kind; Enum "LT OBC Enum Last") { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

enum 75148 "LT OBC Enum Last"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(5; Beta) { Caption = 'Beta cap'; }
    value(10; Blank) { Caption = ''; }
}

enum 75149 "LT OBC Enum Space Mid"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; None) { Caption = ' '; }
    value(2; Beta) { Caption = 'Beta cap'; }
}

enum 75150 "LT OBC Enum Two Blank"
{
    Extensible = false;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(1; N1) { Caption = ''; }
    value(2; N2) { Caption = ' '; }
    value(3; Beta) { Caption = 'Beta cap'; }
}

enum 75151 "LT OBC Enum Empty Mid"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha cap'; }
    value(3; Blank) { Caption = ''; }
    value(7; Beta) { Caption = 'Beta cap'; }
}

codeunit 75152 "LT OBC Evaluate"
{
    Subtype = Test;

    local procedure Tab(): Text
    var
        T: Text[1];
    begin
        T[1] := 9;
        exit(T);
    end;

    // Evaluate into the Option field FieldNo of a row whose field starts at StartValue; ok|ordinal or rejected|ordinal.
    local procedure Opt(FieldNo: Integer; StartValue: Integer; Word: Text): Text
    var
        Row: Record "LT OBC Option Row" temporary;
        Ok: Boolean;
        Ord: Integer;
    begin
        case FieldNo of
            2:
                begin
                    Row.Reporter := StartValue;
                    Ok := Evaluate(Row.Reporter, Word);
                    Ord := Row.Reporter;
                end;
            3:
                begin
                    Row.FirstEmpty := StartValue;
                    Ok := Evaluate(Row.FirstEmpty, Word);
                    Ord := Row.FirstEmpty;
                end;
            4:
                begin
                    Row.EmptyNamedCap := StartValue;
                    Ok := Evaluate(Row.EmptyNamedCap, Word);
                    Ord := Row.EmptyNamedCap;
                end;
            5:
                begin
                    Row.SpaceEmptyCap := StartValue;
                    Ok := Evaluate(Row.SpaceEmptyCap, Word);
                    Ord := Row.SpaceEmptyCap;
                end;
            6:
                begin
                    Row.NamedEmptyCap := StartValue;
                    Ok := Evaluate(Row.NamedEmptyCap, Word);
                    Ord := Row.NamedEmptyCap;
                end;
            7:
                begin
                    Row.NamedSpaceCapMid := StartValue;
                    Ok := Evaluate(Row.NamedSpaceCapMid, Word);
                    Ord := Row.NamedSpaceCapMid;
                end;
            8:
                begin
                    Row.EmptySpaceCapMid := StartValue;
                    Ok := Evaluate(Row.EmptySpaceCapMid, Word);
                    Ord := Row.EmptySpaceCapMid;
                end;
            9:
                begin
                    Row.Pair := StartValue;
                    Ok := Evaluate(Row.Pair, Word);
                    Ord := Row.Pair;
                end;
        end;
        if Ok then
            exit('ok|' + Format(Ord));
        exit('rejected|' + Format(Ord));
    end;

    // The same with the result unused: the value after the call, or the error.
    [TryFunction]
    local procedure TryOptStatement(FieldNo: Integer; StartValue: Integer; Word: Text; var Ord: Integer)
    var
        Row: Record "LT OBC Option Row" temporary;
    begin
        case FieldNo of
            2:
                begin
                    Row.Reporter := StartValue;
                    Evaluate(Row.Reporter, Word);
                    Ord := Row.Reporter;
                end;
            3:
                begin
                    Row.FirstEmpty := StartValue;
                    Evaluate(Row.FirstEmpty, Word);
                    Ord := Row.FirstEmpty;
                end;
            4:
                begin
                    Row.EmptyNamedCap := StartValue;
                    Evaluate(Row.EmptyNamedCap, Word);
                    Ord := Row.EmptyNamedCap;
                end;
            5:
                begin
                    Row.SpaceEmptyCap := StartValue;
                    Evaluate(Row.SpaceEmptyCap, Word);
                    Ord := Row.SpaceEmptyCap;
                end;
            6:
                begin
                    Row.NamedEmptyCap := StartValue;
                    Evaluate(Row.NamedEmptyCap, Word);
                    Ord := Row.NamedEmptyCap;
                end;
            7:
                begin
                    Row.NamedSpaceCapMid := StartValue;
                    Evaluate(Row.NamedSpaceCapMid, Word);
                    Ord := Row.NamedSpaceCapMid;
                end;
            8:
                begin
                    Row.EmptySpaceCapMid := StartValue;
                    Evaluate(Row.EmptySpaceCapMid, Word);
                    Ord := Row.EmptySpaceCapMid;
                end;
            9:
                begin
                    Row.Pair := StartValue;
                    Evaluate(Row.Pair, Word);
                    Ord := Row.Pair;
                end;
        end;
    end;

    local procedure ObserveStatement(var Observer: Codeunit "Probe Observer"; Name: Text; FieldNo: Integer; StartValue: Integer; Word: Text)
    var
        Ord: Integer;
    begin
        ClearLastError();
        if TryOptStatement(FieldNo, StartValue, Word, Ord) then
            Observer.Observe(Name, 'no error|' + Format(Ord))
        else
            Observer.ObserveError(Name);
    end;

    local procedure ObserveBlanks(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; StartValue: Integer)
    begin
        Observer.Observe('empty', Opt(FieldNo, StartValue, ''));
        Observer.Observe('space', Opt(FieldNo, StartValue, ' '));
        Observer.Observe('two spaces', Opt(FieldNo, StartValue, '  '));
        Observer.Observe('tab', Opt(FieldNo, StartValue, Tab()));
        ObserveStatement(Observer, 'statement empty', FieldNo, StartValue, '');
    end;

    [Test]
    procedure OBC_Option_Reporter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = First,Second,Third,,,Skip; OptionCaption = 'First one,Second one,Third one,,,Skip it'
        ObserveBlanks(Observer, 2, 0);
        Observer.Observe('empty from Skip', Opt(2, 5, ''));
        Observer.Observe('Skip it', Opt(2, 0, 'Skip it'));
        Observer.Observe('3', Opt(2, 0, '3'));
        Observer.Expect('empty', 'rejected|0');
        Observer.Expect('space', 'rejected|0');
        Observer.Expect('two spaces', 'rejected|0');
        Observer.Expect('tab', 'rejected|0');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Expect('empty from Skip', 'rejected|5');
        Observer.Expect('Skip it', 'ok|5');
        Observer.Expect('3', 'ok|3');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_FirstEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = "",A,B; OptionCaption = ',A cap,B cap'
        ObserveBlanks(Observer, 3, 2);
        Observer.Expect('empty', 'rejected|2');
        Observer.Expect('space', 'rejected|2');
        Observer.Expect('two spaces', 'rejected|2');
        Observer.Expect('tab', 'rejected|2');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_EmptyNamedCap()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = "",A,B; OptionCaption = 'Blank0,A cap,B cap'
        ObserveBlanks(Observer, 4, 2);
        Observer.Observe('Blank0', Opt(4, 2, 'Blank0'));
        Observer.Expect('empty', 'rejected|2');
        Observer.Expect('space', 'rejected|2');
        Observer.Expect('two spaces', 'rejected|2');
        Observer.Expect('tab', 'rejected|2');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Expect('Blank0', 'ok|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_SpaceEmptyCap()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = " ",A,B; OptionCaption = ',A cap,B cap'
        ObserveBlanks(Observer, 5, 2);
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_NamedEmptyCap()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = None,A,B; OptionCaption = ',A cap,B cap'
        ObserveBlanks(Observer, 6, 2);
        Observer.Observe('None', Opt(6, 2, 'None'));
        Observer.Expect('empty', 'rejected|2');
        Observer.Expect('space', 'rejected|2');
        Observer.Expect('two spaces', 'rejected|2');
        Observer.Expect('tab', 'rejected|2');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Expect('None', 'ok|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_NamedSpaceCapMid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = A,None,B; OptionCaption = 'A cap, ,B cap'
        ObserveBlanks(Observer, 7, 2);
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_EmptySpaceCapMid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = A,"",B; OptionCaption = 'A cap, ,B cap'
        ObserveBlanks(Observer, 8, 2);
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Option_PairOrdinals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = Alpha,Beta; OptionCaption = 'Alpha,Beta'
        Observer.Observe('2', Opt(9, 0, '2'));
        Observer.Observe('99', Opt(9, 0, '99'));
        Observer.Observe('-1', Opt(9, 0, '-1'));
        Observer.Observe('-1 from Beta', Opt(9, 1, '-1'));
        Observer.Observe('+2', Opt(9, 0, '+2'));
        Observer.Observe('2147483647', Opt(9, 0, '2147483647'));
        Observer.Observe('2147483648', Opt(9, 0, '2147483648'));
        ObserveStatement(Observer, 'statement 99', 9, 0, '99');
        ObserveStatement(Observer, 'statement -1', 9, 1, '-1');
        Observer.Expect('2', 'ok|2');
        Observer.Expect('99', 'ok|99');
        Observer.Expect('-1', 'rejected|0');
        Observer.Expect('-1 from Beta', 'rejected|1');
        Observer.Expect('+2', 'ok|2');
        Observer.Expect('2147483647', 'ok|2147483647');
        Observer.Expect('2147483648', 'rejected|0');
        Observer.Expect('statement 99', 'no error|99');
        Observer.Expect('statement -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('statement -1|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    local procedure EnumLast(Word: Text): Text
    var
        E: Enum "LT OBC Enum Last";
    begin
        E := E::Beta;
        if Evaluate(E, Word) then
            exit('ok|' + Format(E.AsInteger()));
        exit('rejected|' + Format(E.AsInteger()));
    end;

    local procedure EnumSpaceMid(Word: Text): Text
    var
        E: Enum "LT OBC Enum Space Mid";
    begin
        E := E::Beta;
        if Evaluate(E, Word) then
            exit('ok|' + Format(E.AsInteger()));
        exit('rejected|' + Format(E.AsInteger()));
    end;

    local procedure EnumTwoBlank(Word: Text): Text
    var
        E: Enum "LT OBC Enum Two Blank";
    begin
        E := E::Beta;
        if Evaluate(E, Word) then
            exit('ok|' + Format(E.AsInteger()));
        exit('rejected|' + Format(E.AsInteger()));
    end;

    local procedure EnumEmptyMid(Word: Text): Text
    var
        E: Enum "LT OBC Enum Empty Mid";
    begin
        E := E::Beta;
        if Evaluate(E, Word) then
            exit('ok|' + Format(E.AsInteger()));
        exit('rejected|' + Format(E.AsInteger()));
    end;

    local procedure EnumField(Word: Text): Text
    var
        Row: Record "LT OBC Option Row" temporary;
    begin
        Row.Kind := Row.Kind::Beta;
        if Evaluate(Row.Kind, Word) then
            exit('ok|' + Format(Row.Kind.AsInteger()));
        exit('rejected|' + Format(Row.Kind.AsInteger()));
    end;

    [TryFunction]
    local procedure TryEnumStatement(Which: Integer; Word: Text; var Ord: Integer)
    var
        Last: Enum "LT OBC Enum Last";
        SpaceMid: Enum "LT OBC Enum Space Mid";
        TwoBlank: Enum "LT OBC Enum Two Blank";
        EmptyMid: Enum "LT OBC Enum Empty Mid";
        Row: Record "LT OBC Option Row" temporary;
    begin
        case Which of
            1:
                begin
                    Last := Last::Beta;
                    Evaluate(Last, Word);
                    Ord := Last.AsInteger();
                end;
            2:
                begin
                    SpaceMid := SpaceMid::Beta;
                    Evaluate(SpaceMid, Word);
                    Ord := SpaceMid.AsInteger();
                end;
            3:
                begin
                    TwoBlank := TwoBlank::Beta;
                    Evaluate(TwoBlank, Word);
                    Ord := TwoBlank.AsInteger();
                end;
            4:
                begin
                    EmptyMid := EmptyMid::Beta;
                    Evaluate(EmptyMid, Word);
                    Ord := EmptyMid.AsInteger();
                end;
            5:
                begin
                    Row.Kind := Row.Kind::Beta;
                    Evaluate(Row.Kind, Word);
                    Ord := Row.Kind.AsInteger();
                end;
        end;
    end;

    local procedure ObserveEnumStatement(var Observer: Codeunit "Probe Observer"; Which: Integer)
    var
        Ord: Integer;
    begin
        ClearLastError();
        if TryEnumStatement(Which, '', Ord) then
            Observer.Observe('statement empty', 'no error|' + Format(Ord))
        else
            Observer.ObserveError('statement empty');
    end;

    [Test]
    procedure OBC_Enum_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // value(0; Alpha) 'Alpha cap', value(5; Beta) 'Beta cap', value(10; Blank) { Caption = ''; }
        Observer.Observe('empty', EnumLast(''));
        Observer.Observe('space', EnumLast(' '));
        Observer.Observe('two spaces', EnumLast('  '));
        Observer.Observe('tab', EnumLast(Tab()));
        Observer.Observe('Blank', EnumLast('Blank'));
        ObserveEnumStatement(Observer, 1);
        Observer.Expect('empty', 'ok|10');
        Observer.Expect('space', 'ok|10');
        Observer.Expect('two spaces', 'ok|10');
        Observer.Expect('tab', 'ok|10');
        Observer.Expect('Blank', 'ok|10');
        Observer.Expect('statement empty', 'no error|10');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Enum_SpaceMid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // value(0; Alpha) 'Alpha cap', value(1; None) { Caption = ' '; }, value(2; Beta) 'Beta cap'
        Observer.Observe('empty', EnumSpaceMid(''));
        Observer.Observe('space', EnumSpaceMid(' '));
        Observer.Observe('two spaces', EnumSpaceMid('  '));
        Observer.Observe('tab', EnumSpaceMid(Tab()));
        ObserveEnumStatement(Observer, 2);
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Enum_TwoBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // value(0; Alpha), value(1; N1) { Caption = ''; }, value(2; N2) { Caption = ' '; }, value(3; Beta)
        Observer.Observe('empty', EnumTwoBlank(''));
        Observer.Observe('space', EnumTwoBlank(' '));
        Observer.Observe('two spaces', EnumTwoBlank('  '));
        Observer.Observe('tab', EnumTwoBlank(Tab()));
        ObserveEnumStatement(Observer, 3);
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Enum_EmptyMid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Extensible: value(0; Alpha), value(3; Blank) { Caption = ''; }, value(7; Beta)
        Observer.Observe('empty', EnumEmptyMid(''));
        Observer.Observe('space', EnumEmptyMid(' '));
        Observer.Observe('two spaces', EnumEmptyMid('  '));
        Observer.Observe('tab', EnumEmptyMid(Tab()));
        ObserveEnumStatement(Observer, 4);
        Observer.Expect('empty', 'ok|3');
        Observer.Expect('space', 'ok|3');
        Observer.Expect('two spaces', 'ok|3');
        Observer.Expect('tab', 'ok|3');
        Observer.Expect('statement empty', 'no error|3');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_Enum_Field()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // An Enum field of "LT OBC Enum Last"
        Observer.Observe('empty', EnumField(''));
        Observer.Observe('space', EnumField(' '));
        Observer.Observe('two spaces', EnumField('  '));
        Observer.Observe('tab', EnumField(Tab()));
        ObserveEnumStatement(Observer, 5);
        Observer.Expect('empty', 'ok|10');
        Observer.Expect('space', 'ok|10');
        Observer.Expect('two spaces', 'ok|10');
        Observer.Expect('tab', 'ok|10');
        Observer.Expect('statement empty', 'no error|10');
        Observer.Verify();
    end;
}

table 75154 "LT OBC Option Row 2"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; OneTwo; Option)
        {
            OptionMembers = One,Two;
            OptionCaption = 'One,Two';
        }
        field(3; AB; Option)
        {
            OptionMembers = A,B;
            OptionCaption = 'A,B';
        }
        field(4; Trio; Option)
        {
            OptionMembers = Alpha,Beta,Gamma;
            OptionCaption = 'Alpha,Beta,Gamma';
        }
        field(5; MixNoneEmpty; Option)
        {
            OptionMembers = None,"",B;
            OptionCaption = ',Blank1,B cap';
        }
        field(6; MixEmptyNone; Option)
        {
            OptionMembers = "",None,B;
            OptionCaption = ',,B cap';
        }
        field(7; NamedEmptyCap; Option)
        {
            OptionMembers = None,A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(8; NamedSpaceCapMid; Option)
        {
            OptionMembers = A,None,B;
            OptionCaption = 'A cap, ,B cap';
        }
        field(9; FirstEmpty; Option)
        {
            OptionMembers = "",A,B;
            OptionCaption = ',A cap,B cap';
        }
        field(10; Reporter; Option)
        {
            OptionMembers = First,Second,Third,,,Skip;
            OptionCaption = 'First one,Second one,Third one,,,Skip it';
        }
        field(11; ReporterML; Option)
        {
            OptionMembers = First,Second,Third,,,Skip;
            OptionCaptionML = ENU = 'First one,Second one,Third one,,,Skip it';
        }
        field(12; SpaceMidKind; Enum "LT OBC Enum Space Mid") { }
        field(13; TwoBlankKind; Enum "LT OBC Enum Two Blank") { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// The shapes the first codeunit leaves open: other Option fields whose OptionCaption repeats the member names, Option fields that mix
// kinds of blank members, a text that is not blank as a statement into fields with blank captions, an OptionCaptionML field, a FieldRef,
// and Enum fields of enums with a middle blank caption or two blank captions.
codeunit 75155 "LT OBC Evaluate More"
{
    Subtype = Test;

    local procedure Tab(): Text
    var
        T: Text[1];
    begin
        T[1] := 9;
        exit(T);
    end;

    // Evaluate into field FieldNo of a row whose field starts at StartValue; with Statement the result is unused. Ord: the value after the call.
    local procedure Eval(FieldNo: Integer; StartValue: Integer; Word: Text; Statement: Boolean; var Ord: Integer): Boolean
    var
        Row: Record "LT OBC Option Row 2" temporary;
        Ok: Boolean;
    begin
        case FieldNo of
            2:
                begin
                    Row.OneTwo := StartValue;
                    if Statement then Evaluate(Row.OneTwo, Word) else Ok := Evaluate(Row.OneTwo, Word);
                    Ord := Row.OneTwo;
                end;
            3:
                begin
                    Row.AB := StartValue;
                    if Statement then Evaluate(Row.AB, Word) else Ok := Evaluate(Row.AB, Word);
                    Ord := Row.AB;
                end;
            4:
                begin
                    Row.Trio := StartValue;
                    if Statement then Evaluate(Row.Trio, Word) else Ok := Evaluate(Row.Trio, Word);
                    Ord := Row.Trio;
                end;
            5:
                begin
                    Row.MixNoneEmpty := StartValue;
                    if Statement then Evaluate(Row.MixNoneEmpty, Word) else Ok := Evaluate(Row.MixNoneEmpty, Word);
                    Ord := Row.MixNoneEmpty;
                end;
            6:
                begin
                    Row.MixEmptyNone := StartValue;
                    if Statement then Evaluate(Row.MixEmptyNone, Word) else Ok := Evaluate(Row.MixEmptyNone, Word);
                    Ord := Row.MixEmptyNone;
                end;
            7:
                begin
                    Row.NamedEmptyCap := StartValue;
                    if Statement then Evaluate(Row.NamedEmptyCap, Word) else Ok := Evaluate(Row.NamedEmptyCap, Word);
                    Ord := Row.NamedEmptyCap;
                end;
            8:
                begin
                    Row.NamedSpaceCapMid := StartValue;
                    if Statement then Evaluate(Row.NamedSpaceCapMid, Word) else Ok := Evaluate(Row.NamedSpaceCapMid, Word);
                    Ord := Row.NamedSpaceCapMid;
                end;
            9:
                begin
                    Row.FirstEmpty := StartValue;
                    if Statement then Evaluate(Row.FirstEmpty, Word) else Ok := Evaluate(Row.FirstEmpty, Word);
                    Ord := Row.FirstEmpty;
                end;
            10:
                begin
                    Row.Reporter := StartValue;
                    if Statement then Evaluate(Row.Reporter, Word) else Ok := Evaluate(Row.Reporter, Word);
                    Ord := Row.Reporter;
                end;
            11:
                begin
                    Row.ReporterML := StartValue;
                    if Statement then Evaluate(Row.ReporterML, Word) else Ok := Evaluate(Row.ReporterML, Word);
                    Ord := Row.ReporterML;
                end;
            12:
                begin
                    Row.SpaceMidKind := Enum::"LT OBC Enum Space Mid".FromInteger(StartValue);
                    if Statement then Evaluate(Row.SpaceMidKind, Word) else Ok := Evaluate(Row.SpaceMidKind, Word);
                    Ord := Row.SpaceMidKind.AsInteger();
                end;
            13:
                begin
                    Row.TwoBlankKind := Enum::"LT OBC Enum Two Blank".FromInteger(StartValue);
                    if Statement then Evaluate(Row.TwoBlankKind, Word) else Ok := Evaluate(Row.TwoBlankKind, Word);
                    Ord := Row.TwoBlankKind.AsInteger();
                end;
        end;
        exit(Ok);
    end;

    local procedure Opt(FieldNo: Integer; StartValue: Integer; Word: Text): Text
    var
        Ord: Integer;
    begin
        if Eval(FieldNo, StartValue, Word, false, Ord) then
            exit('ok|' + Format(Ord));
        exit('rejected|' + Format(Ord));
    end;

    [TryFunction]
    local procedure TryStatement(FieldNo: Integer; StartValue: Integer; Word: Text; var Ord: Integer)
    begin
        Eval(FieldNo, StartValue, Word, true, Ord);
    end;

    local procedure ObserveStatement(var Observer: Codeunit "Probe Observer"; Name: Text; FieldNo: Integer; StartValue: Integer; Word: Text)
    var
        Ord: Integer;
    begin
        ClearLastError();
        if TryStatement(FieldNo, StartValue, Word, Ord) then
            Observer.Observe(Name, 'no error|' + Format(Ord))
        else
            Observer.ObserveError(Name);
    end;

    local procedure ObserveOrdinals(var Observer: Codeunit "Probe Observer"; FieldNo: Integer)
    begin
        Observer.Observe('2', Opt(FieldNo, 0, '2'));
        Observer.Observe('3', Opt(FieldNo, 0, '3'));
        Observer.Observe('99', Opt(FieldNo, 0, '99'));
        Observer.Observe('-1', Opt(FieldNo, 0, '-1'));
        Observer.Observe('-1 from 1', Opt(FieldNo, 1, '-1'));
        Observer.Observe('+2', Opt(FieldNo, 0, '+2'));
        Observer.Observe('2147483647', Opt(FieldNo, 0, '2147483647'));
        Observer.Observe('2147483648', Opt(FieldNo, 0, '2147483648'));
        ObserveStatement(Observer, 'statement 99', FieldNo, 0, '99');
        ObserveStatement(Observer, 'statement -1', FieldNo, 1, '-1');
    end;

    local procedure ObserveBlanks(var Observer: Codeunit "Probe Observer"; FieldNo: Integer; StartValue: Integer)
    begin
        Observer.Observe('empty', Opt(FieldNo, StartValue, ''));
        Observer.Observe('space', Opt(FieldNo, StartValue, ' '));
        Observer.Observe('two spaces', Opt(FieldNo, StartValue, '  '));
        Observer.Observe('tab', Opt(FieldNo, StartValue, Tab()));
        ObserveStatement(Observer, 'statement empty', FieldNo, StartValue, '');
    end;

    [Test]
    procedure OBC_More_OneTwoOrdinals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = One,Two; OptionCaption = 'One,Two'
        ObserveOrdinals(Observer, 2);
        Observer.Expect('2', 'ok|2');
        Observer.Expect('3', 'ok|3');
        Observer.Expect('99', 'ok|99');
        Observer.Expect('-1', 'rejected|0');
        Observer.Expect('-1 from 1', 'rejected|1');
        Observer.Expect('+2', 'ok|2');
        Observer.Expect('2147483647', 'ok|2147483647');
        Observer.Expect('2147483648', 'rejected|0');
        Observer.Expect('statement 99', 'no error|99');
        Observer.Expect('statement -1|text', '''-1'' is not an option. The existing options are: One,Two');
        Observer.Expect('statement -1|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_ABOrdinals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = A,B; OptionCaption = 'A,B'
        ObserveOrdinals(Observer, 3);
        Observer.Expect('2', 'ok|2');
        Observer.Expect('3', 'ok|3');
        Observer.Expect('99', 'ok|99');
        Observer.Expect('-1', 'rejected|0');
        Observer.Expect('-1 from 1', 'rejected|1');
        Observer.Expect('+2', 'ok|2');
        Observer.Expect('2147483647', 'ok|2147483647');
        Observer.Expect('2147483648', 'rejected|0');
        Observer.Expect('statement 99', 'no error|99');
        Observer.Expect('statement -1|text', '''-1'' is not an option. The existing options are: A,B');
        Observer.Expect('statement -1|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_TrioOrdinals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = Alpha,Beta,Gamma; OptionCaption = 'Alpha,Beta,Gamma'
        ObserveOrdinals(Observer, 4);
        Observer.Expect('2', 'ok|2');
        Observer.Expect('3', 'ok|3');
        Observer.Expect('99', 'ok|99');
        Observer.Expect('-1', 'rejected|0');
        Observer.Expect('-1 from 1', 'rejected|1');
        Observer.Expect('+2', 'ok|2');
        Observer.Expect('2147483647', 'ok|2147483647');
        Observer.Expect('2147483648', 'rejected|0');
        Observer.Expect('statement 99', 'no error|99');
        Observer.Expect('statement -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('statement -1|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_MixNoneEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = None,"",B; OptionCaption = ',Blank1,B cap'
        ObserveBlanks(Observer, 5, 2);
        Observer.Expect('empty', 'rejected|2');
        Observer.Expect('space', 'rejected|2');
        Observer.Expect('two spaces', 'rejected|2');
        Observer.Expect('tab', 'rejected|2');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_MixEmptyNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = "",None,B; OptionCaption = ',,B cap'
        ObserveBlanks(Observer, 6, 2);
        Observer.Expect('empty', 'rejected|2');
        Observer.Expect('space', 'rejected|2');
        Observer.Expect('two spaces', 'rejected|2');
        Observer.Expect('tab', 'rejected|2');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_TextStatements()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // A text that is not blank, as a statement, into fields with blank captions
        ObserveStatement(Observer, 'NamedEmptyCap xyz', 7, 2, 'xyz');
        ObserveStatement(Observer, 'NamedSpaceCapMid xyz', 8, 2, 'xyz');
        ObserveStatement(Observer, 'FirstEmpty xyz', 9, 2, 'xyz');
        ObserveStatement(Observer, 'Reporter xyz', 10, 0, 'xyz');
        ObserveStatement(Observer, 'MixEmptyNone xyz', 6, 2, 'xyz');
        Observer.Expect('NamedEmptyCap xyz|text', '''xyz'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('NamedEmptyCap xyz|code', 'InvalidOptionString');
        Observer.Expect('NamedSpaceCapMid xyz|text', '''xyz'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('NamedSpaceCapMid xyz|code', 'InvalidOptionString');
        Observer.Expect('FirstEmpty xyz|text', '''xyz'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('FirstEmpty xyz|code', 'InvalidOptionString');
        Observer.Expect('Reporter xyz|text', '''xyz'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('Reporter xyz|code', 'InvalidOptionString');
        Observer.Expect('MixEmptyNone xyz|text', '''xyz'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('MixEmptyNone xyz|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_ReporterCaptionML()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionMembers = First,Second,Third,,,Skip; OptionCaptionML = ENU = 'First one,Second one,Third one,,,Skip it'
        ObserveBlanks(Observer, 11, 0);
        Observer.Expect('empty', 'rejected|0');
        Observer.Expect('space', 'rejected|0');
        Observer.Expect('two spaces', 'rejected|0');
        Observer.Expect('tab', 'rejected|0');
        Observer.Expect('statement empty|text', ''''' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('statement empty|code', 'InvalidOptionString');
        Observer.Verify();
    end;

    local procedure ViaFieldRef(Word: Text): Text
    var
        Row: Record "LT OBC Option Row 2" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Ord: Integer;
        Ok: Boolean;
    begin
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(10);
        FldRef.Value := 0;
        Ok := Evaluate(FldRef, Word);
        Ord := FldRef.Value;
        if Ok then
            exit('ok|' + Format(Ord));
        exit('rejected|' + Format(Ord));
    end;

    [Test]
    procedure OBC_More_ReporterFieldRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Evaluate through a FieldRef into the Reporter field, from First
        Observer.Observe('empty', ViaFieldRef(''));
        Observer.Observe('space', ViaFieldRef(' '));
        Observer.Observe('two spaces', ViaFieldRef('  '));
        Observer.Observe('tab', ViaFieldRef(Tab()));
        Observer.Expect('empty', 'rejected|0');
        Observer.Expect('space', 'rejected|0');
        Observer.Expect('two spaces', 'rejected|0');
        Observer.Expect('tab', 'rejected|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_EnumFieldSpaceMid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // An Enum field of "LT OBC Enum Space Mid", from Beta
        ObserveBlanks(Observer, 12, 2);
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_More_EnumFieldTwoBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // An Enum field of "LT OBC Enum Two Blank", from Beta
        ObserveBlanks(Observer, 13, 3);
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Verify();
    end;

    // Evaluate into field FieldNo of "LT OBC Blank Member Row"; the kinds of its blank members are explained there.
    local procedure EvalBlankMember(FieldNo: Integer; StartValue: Integer; Word: Text; Statement: Boolean; var Ord: Integer): Boolean
    var
        Row: Record "LT OBC Blank Member Row" temporary;
        Ok: Boolean;
    begin
        case FieldNo of
            10:
                begin
                    Row.FirstEE := StartValue;
                    if Statement then Evaluate(Row.FirstEE, Word) else Ok := Evaluate(Row.FirstEE, Word);
                    Ord := Row.FirstEE;
                end;
            11:
                begin
                    Row.FirstES := StartValue;
                    if Statement then Evaluate(Row.FirstES, Word) else Ok := Evaluate(Row.FirstES, Word);
                    Ord := Row.FirstES;
                end;
            12:
                begin
                    Row.FirstEC := StartValue;
                    if Statement then Evaluate(Row.FirstEC, Word) else Ok := Evaluate(Row.FirstEC, Word);
                    Ord := Row.FirstEC;
                end;
            13:
                begin
                    Row.FirstSE := StartValue;
                    if Statement then Evaluate(Row.FirstSE, Word) else Ok := Evaluate(Row.FirstSE, Word);
                    Ord := Row.FirstSE;
                end;
            14:
                begin
                    Row.FirstSS := StartValue;
                    if Statement then Evaluate(Row.FirstSS, Word) else Ok := Evaluate(Row.FirstSS, Word);
                    Ord := Row.FirstSS;
                end;
            15:
                begin
                    Row.FirstSC := StartValue;
                    if Statement then Evaluate(Row.FirstSC, Word) else Ok := Evaluate(Row.FirstSC, Word);
                    Ord := Row.FirstSC;
                end;
            16:
                begin
                    Row.FirstNE := StartValue;
                    if Statement then Evaluate(Row.FirstNE, Word) else Ok := Evaluate(Row.FirstNE, Word);
                    Ord := Row.FirstNE;
                end;
            17:
                begin
                    Row.FirstNS := StartValue;
                    if Statement then Evaluate(Row.FirstNS, Word) else Ok := Evaluate(Row.FirstNS, Word);
                    Ord := Row.FirstNS;
                end;
            20:
                begin
                    Row.MidEE := StartValue;
                    if Statement then Evaluate(Row.MidEE, Word) else Ok := Evaluate(Row.MidEE, Word);
                    Ord := Row.MidEE;
                end;
            21:
                begin
                    Row.MidES := StartValue;
                    if Statement then Evaluate(Row.MidES, Word) else Ok := Evaluate(Row.MidES, Word);
                    Ord := Row.MidES;
                end;
            22:
                begin
                    Row.MidEC := StartValue;
                    if Statement then Evaluate(Row.MidEC, Word) else Ok := Evaluate(Row.MidEC, Word);
                    Ord := Row.MidEC;
                end;
            23:
                begin
                    Row.MidSE := StartValue;
                    if Statement then Evaluate(Row.MidSE, Word) else Ok := Evaluate(Row.MidSE, Word);
                    Ord := Row.MidSE;
                end;
            24:
                begin
                    Row.MidSS := StartValue;
                    if Statement then Evaluate(Row.MidSS, Word) else Ok := Evaluate(Row.MidSS, Word);
                    Ord := Row.MidSS;
                end;
            25:
                begin
                    Row.MidSC := StartValue;
                    if Statement then Evaluate(Row.MidSC, Word) else Ok := Evaluate(Row.MidSC, Word);
                    Ord := Row.MidSC;
                end;
            26:
                begin
                    Row.MidNE := StartValue;
                    if Statement then Evaluate(Row.MidNE, Word) else Ok := Evaluate(Row.MidNE, Word);
                    Ord := Row.MidNE;
                end;
            27:
                begin
                    Row.MidNS := StartValue;
                    if Statement then Evaluate(Row.MidNS, Word) else Ok := Evaluate(Row.MidNS, Word);
                    Ord := Row.MidNS;
                end;
            30:
                begin
                    Row.LastEE := StartValue;
                    if Statement then Evaluate(Row.LastEE, Word) else Ok := Evaluate(Row.LastEE, Word);
                    Ord := Row.LastEE;
                end;
            31:
                begin
                    Row.LastES := StartValue;
                    if Statement then Evaluate(Row.LastES, Word) else Ok := Evaluate(Row.LastES, Word);
                    Ord := Row.LastES;
                end;
            32:
                begin
                    Row.LastEC := StartValue;
                    if Statement then Evaluate(Row.LastEC, Word) else Ok := Evaluate(Row.LastEC, Word);
                    Ord := Row.LastEC;
                end;
            33:
                begin
                    Row.LastSE := StartValue;
                    if Statement then Evaluate(Row.LastSE, Word) else Ok := Evaluate(Row.LastSE, Word);
                    Ord := Row.LastSE;
                end;
            34:
                begin
                    Row.LastSS := StartValue;
                    if Statement then Evaluate(Row.LastSS, Word) else Ok := Evaluate(Row.LastSS, Word);
                    Ord := Row.LastSS;
                end;
            35:
                begin
                    Row.LastSC := StartValue;
                    if Statement then Evaluate(Row.LastSC, Word) else Ok := Evaluate(Row.LastSC, Word);
                    Ord := Row.LastSC;
                end;
            36:
                begin
                    Row.LastNE := StartValue;
                    if Statement then Evaluate(Row.LastNE, Word) else Ok := Evaluate(Row.LastNE, Word);
                    Ord := Row.LastNE;
                end;
            37:
                begin
                    Row.LastNS := StartValue;
                    if Statement then Evaluate(Row.LastNS, Word) else Ok := Evaluate(Row.LastNS, Word);
                    Ord := Row.LastNS;
                end;
            100:
                begin
                    Row.EEEE := StartValue;
                    if Statement then Evaluate(Row.EEEE, Word) else Ok := Evaluate(Row.EEEE, Word);
                    Ord := Row.EEEE;
                end;
            101:
                begin
                    Row.EEES := StartValue;
                    if Statement then Evaluate(Row.EEES, Word) else Ok := Evaluate(Row.EEES, Word);
                    Ord := Row.EEES;
                end;
            102:
                begin
                    Row.EEEC := StartValue;
                    if Statement then Evaluate(Row.EEEC, Word) else Ok := Evaluate(Row.EEEC, Word);
                    Ord := Row.EEEC;
                end;
            103:
                begin
                    Row.EESE := StartValue;
                    if Statement then Evaluate(Row.EESE, Word) else Ok := Evaluate(Row.EESE, Word);
                    Ord := Row.EESE;
                end;
            104:
                begin
                    Row.EESS := StartValue;
                    if Statement then Evaluate(Row.EESS, Word) else Ok := Evaluate(Row.EESS, Word);
                    Ord := Row.EESS;
                end;
            105:
                begin
                    Row.EESC := StartValue;
                    if Statement then Evaluate(Row.EESC, Word) else Ok := Evaluate(Row.EESC, Word);
                    Ord := Row.EESC;
                end;
            106:
                begin
                    Row.EENE := StartValue;
                    if Statement then Evaluate(Row.EENE, Word) else Ok := Evaluate(Row.EENE, Word);
                    Ord := Row.EENE;
                end;
            107:
                begin
                    Row.EENS := StartValue;
                    if Statement then Evaluate(Row.EENS, Word) else Ok := Evaluate(Row.EENS, Word);
                    Ord := Row.EENS;
                end;
            110:
                begin
                    Row.ESEE := StartValue;
                    if Statement then Evaluate(Row.ESEE, Word) else Ok := Evaluate(Row.ESEE, Word);
                    Ord := Row.ESEE;
                end;
            111:
                begin
                    Row.ESES := StartValue;
                    if Statement then Evaluate(Row.ESES, Word) else Ok := Evaluate(Row.ESES, Word);
                    Ord := Row.ESES;
                end;
            112:
                begin
                    Row.ESEC := StartValue;
                    if Statement then Evaluate(Row.ESEC, Word) else Ok := Evaluate(Row.ESEC, Word);
                    Ord := Row.ESEC;
                end;
            113:
                begin
                    Row.ESSE := StartValue;
                    if Statement then Evaluate(Row.ESSE, Word) else Ok := Evaluate(Row.ESSE, Word);
                    Ord := Row.ESSE;
                end;
            114:
                begin
                    Row.ESSS := StartValue;
                    if Statement then Evaluate(Row.ESSS, Word) else Ok := Evaluate(Row.ESSS, Word);
                    Ord := Row.ESSS;
                end;
            115:
                begin
                    Row.ESSC := StartValue;
                    if Statement then Evaluate(Row.ESSC, Word) else Ok := Evaluate(Row.ESSC, Word);
                    Ord := Row.ESSC;
                end;
            116:
                begin
                    Row.ESNE := StartValue;
                    if Statement then Evaluate(Row.ESNE, Word) else Ok := Evaluate(Row.ESNE, Word);
                    Ord := Row.ESNE;
                end;
            117:
                begin
                    Row.ESNS := StartValue;
                    if Statement then Evaluate(Row.ESNS, Word) else Ok := Evaluate(Row.ESNS, Word);
                    Ord := Row.ESNS;
                end;
            120:
                begin
                    Row.ECEE := StartValue;
                    if Statement then Evaluate(Row.ECEE, Word) else Ok := Evaluate(Row.ECEE, Word);
                    Ord := Row.ECEE;
                end;
            121:
                begin
                    Row.ECES := StartValue;
                    if Statement then Evaluate(Row.ECES, Word) else Ok := Evaluate(Row.ECES, Word);
                    Ord := Row.ECES;
                end;
            122:
                begin
                    Row.ECEC := StartValue;
                    if Statement then Evaluate(Row.ECEC, Word) else Ok := Evaluate(Row.ECEC, Word);
                    Ord := Row.ECEC;
                end;
            123:
                begin
                    Row.ECSE := StartValue;
                    if Statement then Evaluate(Row.ECSE, Word) else Ok := Evaluate(Row.ECSE, Word);
                    Ord := Row.ECSE;
                end;
            124:
                begin
                    Row.ECSS := StartValue;
                    if Statement then Evaluate(Row.ECSS, Word) else Ok := Evaluate(Row.ECSS, Word);
                    Ord := Row.ECSS;
                end;
            125:
                begin
                    Row.ECSC := StartValue;
                    if Statement then Evaluate(Row.ECSC, Word) else Ok := Evaluate(Row.ECSC, Word);
                    Ord := Row.ECSC;
                end;
            126:
                begin
                    Row.ECNE := StartValue;
                    if Statement then Evaluate(Row.ECNE, Word) else Ok := Evaluate(Row.ECNE, Word);
                    Ord := Row.ECNE;
                end;
            127:
                begin
                    Row.ECNS := StartValue;
                    if Statement then Evaluate(Row.ECNS, Word) else Ok := Evaluate(Row.ECNS, Word);
                    Ord := Row.ECNS;
                end;
            130:
                begin
                    Row.SEEE := StartValue;
                    if Statement then Evaluate(Row.SEEE, Word) else Ok := Evaluate(Row.SEEE, Word);
                    Ord := Row.SEEE;
                end;
            131:
                begin
                    Row.SEES := StartValue;
                    if Statement then Evaluate(Row.SEES, Word) else Ok := Evaluate(Row.SEES, Word);
                    Ord := Row.SEES;
                end;
            132:
                begin
                    Row.SEEC := StartValue;
                    if Statement then Evaluate(Row.SEEC, Word) else Ok := Evaluate(Row.SEEC, Word);
                    Ord := Row.SEEC;
                end;
            136:
                begin
                    Row.SENE := StartValue;
                    if Statement then Evaluate(Row.SENE, Word) else Ok := Evaluate(Row.SENE, Word);
                    Ord := Row.SENE;
                end;
            137:
                begin
                    Row.SENS := StartValue;
                    if Statement then Evaluate(Row.SENS, Word) else Ok := Evaluate(Row.SENS, Word);
                    Ord := Row.SENS;
                end;
            140:
                begin
                    Row.SSEE := StartValue;
                    if Statement then Evaluate(Row.SSEE, Word) else Ok := Evaluate(Row.SSEE, Word);
                    Ord := Row.SSEE;
                end;
            141:
                begin
                    Row.SSES := StartValue;
                    if Statement then Evaluate(Row.SSES, Word) else Ok := Evaluate(Row.SSES, Word);
                    Ord := Row.SSES;
                end;
            142:
                begin
                    Row.SSEC := StartValue;
                    if Statement then Evaluate(Row.SSEC, Word) else Ok := Evaluate(Row.SSEC, Word);
                    Ord := Row.SSEC;
                end;
            146:
                begin
                    Row.SSNE := StartValue;
                    if Statement then Evaluate(Row.SSNE, Word) else Ok := Evaluate(Row.SSNE, Word);
                    Ord := Row.SSNE;
                end;
            147:
                begin
                    Row.SSNS := StartValue;
                    if Statement then Evaluate(Row.SSNS, Word) else Ok := Evaluate(Row.SSNS, Word);
                    Ord := Row.SSNS;
                end;
            150:
                begin
                    Row.SCEE := StartValue;
                    if Statement then Evaluate(Row.SCEE, Word) else Ok := Evaluate(Row.SCEE, Word);
                    Ord := Row.SCEE;
                end;
            151:
                begin
                    Row.SCES := StartValue;
                    if Statement then Evaluate(Row.SCES, Word) else Ok := Evaluate(Row.SCES, Word);
                    Ord := Row.SCES;
                end;
            152:
                begin
                    Row.SCEC := StartValue;
                    if Statement then Evaluate(Row.SCEC, Word) else Ok := Evaluate(Row.SCEC, Word);
                    Ord := Row.SCEC;
                end;
            156:
                begin
                    Row.SCNE := StartValue;
                    if Statement then Evaluate(Row.SCNE, Word) else Ok := Evaluate(Row.SCNE, Word);
                    Ord := Row.SCNE;
                end;
            157:
                begin
                    Row.SCNS := StartValue;
                    if Statement then Evaluate(Row.SCNS, Word) else Ok := Evaluate(Row.SCNS, Word);
                    Ord := Row.SCNS;
                end;
            160:
                begin
                    Row.NEEE := StartValue;
                    if Statement then Evaluate(Row.NEEE, Word) else Ok := Evaluate(Row.NEEE, Word);
                    Ord := Row.NEEE;
                end;
            161:
                begin
                    Row.NEES := StartValue;
                    if Statement then Evaluate(Row.NEES, Word) else Ok := Evaluate(Row.NEES, Word);
                    Ord := Row.NEES;
                end;
            162:
                begin
                    Row.NEEC := StartValue;
                    if Statement then Evaluate(Row.NEEC, Word) else Ok := Evaluate(Row.NEEC, Word);
                    Ord := Row.NEEC;
                end;
            163:
                begin
                    Row.NESE := StartValue;
                    if Statement then Evaluate(Row.NESE, Word) else Ok := Evaluate(Row.NESE, Word);
                    Ord := Row.NESE;
                end;
            164:
                begin
                    Row.NESS := StartValue;
                    if Statement then Evaluate(Row.NESS, Word) else Ok := Evaluate(Row.NESS, Word);
                    Ord := Row.NESS;
                end;
            165:
                begin
                    Row.NESC := StartValue;
                    if Statement then Evaluate(Row.NESC, Word) else Ok := Evaluate(Row.NESC, Word);
                    Ord := Row.NESC;
                end;
            166:
                begin
                    Row.NENE := StartValue;
                    if Statement then Evaluate(Row.NENE, Word) else Ok := Evaluate(Row.NENE, Word);
                    Ord := Row.NENE;
                end;
            167:
                begin
                    Row.NENS := StartValue;
                    if Statement then Evaluate(Row.NENS, Word) else Ok := Evaluate(Row.NENS, Word);
                    Ord := Row.NENS;
                end;
            170:
                begin
                    Row.NSEE := StartValue;
                    if Statement then Evaluate(Row.NSEE, Word) else Ok := Evaluate(Row.NSEE, Word);
                    Ord := Row.NSEE;
                end;
            171:
                begin
                    Row.NSES := StartValue;
                    if Statement then Evaluate(Row.NSES, Word) else Ok := Evaluate(Row.NSES, Word);
                    Ord := Row.NSES;
                end;
            172:
                begin
                    Row.NSEC := StartValue;
                    if Statement then Evaluate(Row.NSEC, Word) else Ok := Evaluate(Row.NSEC, Word);
                    Ord := Row.NSEC;
                end;
            173:
                begin
                    Row.NSSE := StartValue;
                    if Statement then Evaluate(Row.NSSE, Word) else Ok := Evaluate(Row.NSSE, Word);
                    Ord := Row.NSSE;
                end;
            174:
                begin
                    Row.NSSS := StartValue;
                    if Statement then Evaluate(Row.NSSS, Word) else Ok := Evaluate(Row.NSSS, Word);
                    Ord := Row.NSSS;
                end;
            175:
                begin
                    Row.NSSC := StartValue;
                    if Statement then Evaluate(Row.NSSC, Word) else Ok := Evaluate(Row.NSSC, Word);
                    Ord := Row.NSSC;
                end;
            176:
                begin
                    Row.NSNE := StartValue;
                    if Statement then Evaluate(Row.NSNE, Word) else Ok := Evaluate(Row.NSNE, Word);
                    Ord := Row.NSNE;
                end;
            177:
                begin
                    Row.NSNS := StartValue;
                    if Statement then Evaluate(Row.NSNS, Word) else Ok := Evaluate(Row.NSNS, Word);
                    Ord := Row.NSNS;
                end;
            200:
                begin
                    Row.EEEEEE := StartValue;
                    if Statement then Evaluate(Row.EEEEEE, Word) else Ok := Evaluate(Row.EEEEEE, Word);
                    Ord := Row.EEEEEE;
                end;
            201:
                begin
                    Row.ECECEC := StartValue;
                    if Statement then Evaluate(Row.ECECEC, Word) else Ok := Evaluate(Row.ECECEC, Word);
                    Ord := Row.ECECEC;
                end;
            202:
                begin
                    Row.NENENE := StartValue;
                    if Statement then Evaluate(Row.NENENE, Word) else Ok := Evaluate(Row.NENENE, Word);
                    Ord := Row.NENENE;
                end;
            203:
                begin
                    Row.NSNSNS := StartValue;
                    if Statement then Evaluate(Row.NSNSNS, Word) else Ok := Evaluate(Row.NSNSNS, Word);
                    Ord := Row.NSNSNS;
                end;
            204:
                begin
                    Row.ECNENS := StartValue;
                    if Statement then Evaluate(Row.ECNENS, Word) else Ok := Evaluate(Row.ECNENS, Word);
                    Ord := Row.ECNENS;
                end;
            205:
                begin
                    Row.SCECES := StartValue;
                    if Statement then Evaluate(Row.SCECES, Word) else Ok := Evaluate(Row.SCECES, Word);
                    Ord := Row.SCECES;
                end;
            206:
                begin
                    Row.SCNEEC := StartValue;
                    if Statement then Evaluate(Row.SCNEEC, Word) else Ok := Evaluate(Row.SCNEEC, Word);
                    Ord := Row.SCNEEC;
                end;
            207:
                begin
                    Row.EEAEE := StartValue;
                    if Statement then Evaluate(Row.EEAEE, Word) else Ok := Evaluate(Row.EEAEE, Word);
                    Ord := Row.EEAEE;
                end;
            208:
                begin
                    Row.ECAEC := StartValue;
                    if Statement then Evaluate(Row.ECAEC, Word) else Ok := Evaluate(Row.ECAEC, Word);
                    Ord := Row.ECAEC;
                end;
            209:
                begin
                    Row.NEANE := StartValue;
                    if Statement then Evaluate(Row.NEANE, Word) else Ok := Evaluate(Row.NEANE, Word);
                    Ord := Row.NEANE;
                end;
            210:
                begin
                    Row.NSANS := StartValue;
                    if Statement then Evaluate(Row.NSANS, Word) else Ok := Evaluate(Row.NSANS, Word);
                    Ord := Row.NSANS;
                end;
        end;
        exit(Ok);
    end;

    [TryFunction]
    local procedure TryBlankMemberStatement(FieldNo: Integer; StartValue: Integer; var Ord: Integer)
    begin
        EvalBlankMember(FieldNo, StartValue, '', true, Ord);
    end;

    local procedure BlankMemberResult(FieldNo: Integer; StartValue: Integer; Word: Text): Text
    var
        Ord: Integer;
    begin
        if EvalBlankMember(FieldNo, StartValue, Word, false, Ord) then
            exit('ok|' + Format(Ord));
        exit('rejected|' + Format(Ord));
    end;

    // The results of '', ' ', two blanks and a TAB with the result used, and of '' as a statement.
    local procedure ObserveBlankMember(var Observer: Codeunit "Probe Observer"; Name: Text; FieldNo: Integer; StartValue: Integer)
    var
        Ord: Integer;
    begin
        Observer.Observe(Name, BlankMemberResult(FieldNo, StartValue, '') + '; ' + BlankMemberResult(FieldNo, StartValue, ' ') + '; ' +
            BlankMemberResult(FieldNo, StartValue, '  ') + '; ' + BlankMemberResult(FieldNo, StartValue, Tab()));
        ClearLastError();
        if TryBlankMemberStatement(FieldNo, StartValue, Ord) then
            Observer.Observe(Name + ' statement', 'no error|' + Format(Ord))
        else
            Observer.ObserveError(Name + ' statement');
    end;

    [Test]
    procedure OBC_BlankMember_OnlyFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // One such member, the first.
        ObserveBlankMember(Observer, 'First EE', 10, 2);
        ObserveBlankMember(Observer, 'First ES', 11, 2);
        ObserveBlankMember(Observer, 'First EC', 12, 2);
        ObserveBlankMember(Observer, 'First SE', 13, 2);
        ObserveBlankMember(Observer, 'First SS', 14, 2);
        ObserveBlankMember(Observer, 'First SC', 15, 2);
        ObserveBlankMember(Observer, 'First NE', 16, 2);
        ObserveBlankMember(Observer, 'First NS', 17, 2);
        Observer.Expect('First EE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('First EE statement|text', ''''' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('First EE statement|code', 'InvalidOptionString');
        Observer.Expect('First ES', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('First ES statement', 'no error|0');
        Observer.Expect('First EC', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('First EC statement|text', ''''' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('First EC statement|code', 'InvalidOptionString');
        Observer.Expect('First SE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('First SE statement', 'no error|0');
        Observer.Expect('First SS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('First SS statement', 'no error|0');
        Observer.Expect('First SC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('First SC statement', 'no error|0');
        Observer.Expect('First NE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('First NE statement|text', ''''' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('First NE statement|code', 'InvalidOptionString');
        Observer.Expect('First NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('First NS statement', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_OnlyMiddle()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // One such member, in the middle.
        ObserveBlankMember(Observer, 'Mid EE', 20, 2);
        ObserveBlankMember(Observer, 'Mid ES', 21, 2);
        ObserveBlankMember(Observer, 'Mid EC', 22, 2);
        ObserveBlankMember(Observer, 'Mid SE', 23, 2);
        ObserveBlankMember(Observer, 'Mid SS', 24, 2);
        ObserveBlankMember(Observer, 'Mid SC', 25, 2);
        ObserveBlankMember(Observer, 'Mid NE', 26, 2);
        ObserveBlankMember(Observer, 'Mid NS', 27, 2);
        Observer.Expect('Mid EE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('Mid EE statement|text', ''''' is not an option. The existing options are: A cap,,B cap');
        Observer.Expect('Mid EE statement|code', 'InvalidOptionString');
        Observer.Expect('Mid ES', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('Mid ES statement', 'no error|1');
        Observer.Expect('Mid EC', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('Mid EC statement|text', ''''' is not an option. The existing options are: A cap,Blank1,B cap');
        Observer.Expect('Mid EC statement|code', 'InvalidOptionString');
        Observer.Expect('Mid SE', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('Mid SE statement', 'no error|1');
        Observer.Expect('Mid SS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('Mid SS statement', 'no error|1');
        Observer.Expect('Mid SC', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('Mid SC statement', 'no error|1');
        Observer.Expect('Mid NE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('Mid NE statement|text', ''''' is not an option. The existing options are: A cap,None,B cap');
        Observer.Expect('Mid NE statement|code', 'InvalidOptionString');
        Observer.Expect('Mid NS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('Mid NS statement', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_OnlyLast()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // One such member, the last; the start value is the first member.
        ObserveBlankMember(Observer, 'Last EE', 30, 0);
        ObserveBlankMember(Observer, 'Last ES', 31, 0);
        ObserveBlankMember(Observer, 'Last EC', 32, 0);
        ObserveBlankMember(Observer, 'Last SE', 33, 0);
        ObserveBlankMember(Observer, 'Last SS', 34, 0);
        ObserveBlankMember(Observer, 'Last SC', 35, 0);
        ObserveBlankMember(Observer, 'Last NE', 36, 0);
        ObserveBlankMember(Observer, 'Last NS', 37, 0);
        Observer.Expect('Last EE', 'rejected|0; rejected|0; rejected|0; rejected|0');
        Observer.Expect('Last EE statement|text', ''''' is not an option. The existing options are: A cap,B cap,');
        Observer.Expect('Last EE statement|code', 'InvalidOptionString');
        Observer.Expect('Last ES', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('Last ES statement', 'no error|2');
        Observer.Expect('Last EC', 'rejected|0; rejected|0; rejected|0; rejected|0');
        Observer.Expect('Last EC statement|text', ''''' is not an option. The existing options are: A cap,B cap,Blank2');
        Observer.Expect('Last EC statement|code', 'InvalidOptionString');
        Observer.Expect('Last SE', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('Last SE statement', 'no error|2');
        Observer.Expect('Last SS', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('Last SS statement', 'no error|2');
        Observer.Expect('Last SC', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('Last SC statement', 'no error|2');
        Observer.Expect('Last NE', 'rejected|0; rejected|0; rejected|0; rejected|0');
        Observer.Expect('Last NE statement|text', ''''' is not an option. The existing options are: A cap,B cap,None');
        Observer.Expect('Last NE statement|code', 'InvalidOptionString');
        Observer.Expect('Last NS', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('Last NS statement', 'no error|2');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_EmptyNameEmptyCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: EE first, then each other kind.
        ObserveBlankMember(Observer, 'EE EE', 100, 2);
        ObserveBlankMember(Observer, 'EE ES', 101, 2);
        ObserveBlankMember(Observer, 'EE EC', 102, 2);
        ObserveBlankMember(Observer, 'EE SE', 103, 2);
        ObserveBlankMember(Observer, 'EE SS', 104, 2);
        ObserveBlankMember(Observer, 'EE SC', 105, 2);
        ObserveBlankMember(Observer, 'EE NE', 106, 2);
        ObserveBlankMember(Observer, 'EE NS', 107, 2);
        Observer.Expect('EE EE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('EE EE statement|text', ''''' is not an option. The existing options are: ,,B cap');
        Observer.Expect('EE EE statement|code', 'InvalidOptionString');
        Observer.Expect('EE ES', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EE ES statement', 'no error|1');
        Observer.Expect('EE EC', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('EE EC statement|text', ''''' is not an option. The existing options are: ,Blank1,B cap');
        Observer.Expect('EE EC statement|code', 'InvalidOptionString');
        Observer.Expect('EE SE', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EE SE statement', 'no error|1');
        Observer.Expect('EE SS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EE SS statement', 'no error|1');
        Observer.Expect('EE SC', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EE SC statement', 'no error|1');
        Observer.Expect('EE NE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('EE NE statement|text', ''''' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('EE NE statement|code', 'InvalidOptionString');
        Observer.Expect('EE NS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EE NS statement', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_EmptyNameBlankCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: ES first, then each other kind.
        ObserveBlankMember(Observer, 'ES EE', 110, 2);
        ObserveBlankMember(Observer, 'ES ES', 111, 2);
        ObserveBlankMember(Observer, 'ES EC', 112, 2);
        ObserveBlankMember(Observer, 'ES SE', 113, 2);
        ObserveBlankMember(Observer, 'ES SS', 114, 2);
        ObserveBlankMember(Observer, 'ES SC', 115, 2);
        ObserveBlankMember(Observer, 'ES NE', 116, 2);
        ObserveBlankMember(Observer, 'ES NS', 117, 2);
        Observer.Expect('ES EE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES EE statement', 'no error|0');
        Observer.Expect('ES ES', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES ES statement', 'no error|0');
        Observer.Expect('ES EC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES EC statement', 'no error|0');
        Observer.Expect('ES SE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES SE statement', 'no error|0');
        Observer.Expect('ES SS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES SS statement', 'no error|0');
        Observer.Expect('ES SC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES SC statement', 'no error|0');
        Observer.Expect('ES NE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES NE statement', 'no error|0');
        Observer.Expect('ES NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('ES NS statement', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_EmptyNameTextCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: EC first, then each other kind.
        ObserveBlankMember(Observer, 'EC EE', 120, 2);
        ObserveBlankMember(Observer, 'EC ES', 121, 2);
        ObserveBlankMember(Observer, 'EC EC', 122, 2);
        ObserveBlankMember(Observer, 'EC SE', 123, 2);
        ObserveBlankMember(Observer, 'EC SS', 124, 2);
        ObserveBlankMember(Observer, 'EC SC', 125, 2);
        ObserveBlankMember(Observer, 'EC NE', 126, 2);
        ObserveBlankMember(Observer, 'EC NS', 127, 2);
        Observer.Expect('EC EE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('EC EE statement|text', ''''' is not an option. The existing options are: Blank0,,B cap');
        Observer.Expect('EC EE statement|code', 'InvalidOptionString');
        Observer.Expect('EC ES', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EC ES statement', 'no error|1');
        Observer.Expect('EC EC', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('EC EC statement|text', ''''' is not an option. The existing options are: Blank0,Blank1,B cap');
        Observer.Expect('EC EC statement|code', 'InvalidOptionString');
        Observer.Expect('EC SE', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EC SE statement', 'no error|1');
        Observer.Expect('EC SS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EC SS statement', 'no error|1');
        Observer.Expect('EC SC', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EC SC statement', 'no error|1');
        Observer.Expect('EC NE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('EC NE statement|text', ''''' is not an option. The existing options are: Blank0,None,B cap');
        Observer.Expect('EC NE statement|code', 'InvalidOptionString');
        Observer.Expect('EC NS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('EC NS statement', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_BlankNameEmptyCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: SE first, then each other kind.
        ObserveBlankMember(Observer, 'SE EE', 130, 2);
        ObserveBlankMember(Observer, 'SE ES', 131, 2);
        ObserveBlankMember(Observer, 'SE EC', 132, 2);
        ObserveBlankMember(Observer, 'SE NE', 136, 2);
        ObserveBlankMember(Observer, 'SE NS', 137, 2);
        Observer.Expect('SE EE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SE EE statement', 'no error|0');
        Observer.Expect('SE ES', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SE ES statement', 'no error|0');
        Observer.Expect('SE EC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SE EC statement', 'no error|0');
        Observer.Expect('SE NE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SE NE statement', 'no error|0');
        Observer.Expect('SE NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SE NS statement', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_BlankNameBlankCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: SS first, then each other kind.
        ObserveBlankMember(Observer, 'SS EE', 140, 2);
        ObserveBlankMember(Observer, 'SS ES', 141, 2);
        ObserveBlankMember(Observer, 'SS EC', 142, 2);
        ObserveBlankMember(Observer, 'SS NE', 146, 2);
        ObserveBlankMember(Observer, 'SS NS', 147, 2);
        Observer.Expect('SS EE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SS EE statement', 'no error|0');
        Observer.Expect('SS ES', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SS ES statement', 'no error|0');
        Observer.Expect('SS EC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SS EC statement', 'no error|0');
        Observer.Expect('SS NE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SS NE statement', 'no error|0');
        Observer.Expect('SS NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SS NS statement', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_BlankNameTextCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: SC first, then each other kind.
        ObserveBlankMember(Observer, 'SC EE', 150, 2);
        ObserveBlankMember(Observer, 'SC ES', 151, 2);
        ObserveBlankMember(Observer, 'SC EC', 152, 2);
        ObserveBlankMember(Observer, 'SC NE', 156, 2);
        ObserveBlankMember(Observer, 'SC NS', 157, 2);
        Observer.Expect('SC EE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SC EE statement', 'no error|0');
        Observer.Expect('SC ES', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('SC ES statement', 'no error|1');
        Observer.Expect('SC EC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SC EC statement', 'no error|0');
        Observer.Expect('SC NE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SC NE statement', 'no error|0');
        Observer.Expect('SC NS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('SC NS statement', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_NamedEmptyCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: NE first, then each other kind.
        ObserveBlankMember(Observer, 'NE EE', 160, 2);
        ObserveBlankMember(Observer, 'NE ES', 161, 2);
        ObserveBlankMember(Observer, 'NE EC', 162, 2);
        ObserveBlankMember(Observer, 'NE SE', 163, 2);
        ObserveBlankMember(Observer, 'NE SS', 164, 2);
        ObserveBlankMember(Observer, 'NE SC', 165, 2);
        ObserveBlankMember(Observer, 'NE NE', 166, 2);
        ObserveBlankMember(Observer, 'NE NS', 167, 2);
        Observer.Expect('NE EE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('NE EE statement|text', ''''' is not an option. The existing options are: None,,B cap');
        Observer.Expect('NE EE statement|code', 'InvalidOptionString');
        Observer.Expect('NE ES', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('NE ES statement', 'no error|1');
        Observer.Expect('NE EC', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('NE EC statement|text', ''''' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('NE EC statement|code', 'InvalidOptionString');
        Observer.Expect('NE SE', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('NE SE statement', 'no error|1');
        Observer.Expect('NE SS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('NE SS statement', 'no error|1');
        Observer.Expect('NE SC', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('NE SC statement', 'no error|1');
        Observer.Expect('NE NE', 'rejected|2; rejected|2; rejected|2; rejected|2');
        Observer.Expect('NE NE statement|text', ''''' is not an option. The existing options are: None,Nil,B cap');
        Observer.Expect('NE NE statement|code', 'InvalidOptionString');
        Observer.Expect('NE NS', 'ok|1; ok|1; ok|1; ok|1');
        Observer.Expect('NE NS statement', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_NamedBlankCaption_ThenAnother()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members: NS first, then each other kind.
        ObserveBlankMember(Observer, 'NS EE', 170, 2);
        ObserveBlankMember(Observer, 'NS ES', 171, 2);
        ObserveBlankMember(Observer, 'NS EC', 172, 2);
        ObserveBlankMember(Observer, 'NS SE', 173, 2);
        ObserveBlankMember(Observer, 'NS SS', 174, 2);
        ObserveBlankMember(Observer, 'NS SC', 175, 2);
        ObserveBlankMember(Observer, 'NS NE', 176, 2);
        ObserveBlankMember(Observer, 'NS NS', 177, 2);
        Observer.Expect('NS EE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS EE statement', 'no error|0');
        Observer.Expect('NS ES', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS ES statement', 'no error|0');
        Observer.Expect('NS EC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS EC statement', 'no error|0');
        Observer.Expect('NS SE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS SE statement', 'no error|0');
        Observer.Expect('NS SS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS SS statement', 'no error|0');
        Observer.Expect('NS SC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS SC statement', 'no error|0');
        Observer.Expect('NS NE', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS NE statement', 'no error|0');
        Observer.Expect('NS NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS NS statement', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_ThreeInARow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Three such members.
        ObserveBlankMember(Observer, 'EE EE EE', 200, 3);
        ObserveBlankMember(Observer, 'EC EC EC', 201, 3);
        ObserveBlankMember(Observer, 'NE NE NE', 202, 3);
        ObserveBlankMember(Observer, 'NS NS NS', 203, 3);
        ObserveBlankMember(Observer, 'EC NE NS', 204, 3);
        ObserveBlankMember(Observer, 'SC EC ES', 205, 3);
        ObserveBlankMember(Observer, 'SC NE EC', 206, 3);
        Observer.Expect('EE EE EE', 'rejected|3; rejected|3; rejected|3; rejected|3');
        Observer.Expect('EE EE EE statement|text', ''''' is not an option. The existing options are: ,,,B cap');
        Observer.Expect('EE EE EE statement|code', 'InvalidOptionString');
        Observer.Expect('EC EC EC', 'rejected|3; rejected|3; rejected|3; rejected|3');
        Observer.Expect('EC EC EC statement|text', ''''' is not an option. The existing options are: Blank0,Blank1,Blank2,B cap');
        Observer.Expect('EC EC EC statement|code', 'InvalidOptionString');
        Observer.Expect('NE NE NE', 'rejected|3; rejected|3; rejected|3; rejected|3');
        Observer.Expect('NE NE NE statement|text', ''''' is not an option. The existing options are: None,Nil,Nada,B cap');
        Observer.Expect('NE NE NE statement|code', 'InvalidOptionString');
        Observer.Expect('NS NS NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS NS NS statement', 'no error|0');
        Observer.Expect('EC NE NS', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('EC NE NS statement', 'no error|2');
        Observer.Expect('SC EC ES', 'ok|2; ok|2; ok|2; ok|2');
        Observer.Expect('SC EC ES statement', 'no error|2');
        Observer.Expect('SC NE EC', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('SC NE EC statement', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_TwoApart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Two such members of one kind with another member between them.
        ObserveBlankMember(Observer, 'EE A EE', 207, 1);
        ObserveBlankMember(Observer, 'EC A EC', 208, 1);
        ObserveBlankMember(Observer, 'NE A NE', 209, 1);
        ObserveBlankMember(Observer, 'NS A NS', 210, 1);
        Observer.Expect('EE A EE', 'rejected|1; rejected|1; rejected|1; rejected|1');
        Observer.Expect('EE A EE statement|text', ''''' is not an option. The existing options are: ,A cap,');
        Observer.Expect('EE A EE statement|code', 'InvalidOptionString');
        Observer.Expect('EC A EC', 'rejected|1; rejected|1; rejected|1; rejected|1');
        Observer.Expect('EC A EC statement|text', ''''' is not an option. The existing options are: Blank0,A cap,Blank2');
        Observer.Expect('EC A EC statement|code', 'InvalidOptionString');
        Observer.Expect('NE A NE', 'rejected|1; rejected|1; rejected|1; rejected|1');
        Observer.Expect('NE A NE statement|text', ''''' is not an option. The existing options are: None,A cap,Nil');
        Observer.Expect('NE A NE statement|code', 'InvalidOptionString');
        Observer.Expect('NS A NS', 'ok|0; ok|0; ok|0; ok|0');
        Observer.Expect('NS A NS statement', 'no error|0');
        Observer.Verify();
    end;

    // Evaluate into field FieldNo of "LT OBC Blank Member ML Row"; the kinds of its blank members are explained there.
    local procedure EvalBlankMemberML(FieldNo: Integer; StartValue: Integer; Word: Text; Statement: Boolean; var Ord: Integer): Boolean
    var
        Row: Record "LT OBC Blank Member ML Row" temporary;
        Ok: Boolean;
    begin
        case FieldNo of
            10:
                begin
                    Row.FirstEE := StartValue;
                    if Statement then Evaluate(Row.FirstEE, Word) else Ok := Evaluate(Row.FirstEE, Word);
                    Ord := Row.FirstEE;
                end;
            11:
                begin
                    Row.FirstES := StartValue;
                    if Statement then Evaluate(Row.FirstES, Word) else Ok := Evaluate(Row.FirstES, Word);
                    Ord := Row.FirstES;
                end;
            12:
                begin
                    Row.FirstEC := StartValue;
                    if Statement then Evaluate(Row.FirstEC, Word) else Ok := Evaluate(Row.FirstEC, Word);
                    Ord := Row.FirstEC;
                end;
            13:
                begin
                    Row.FirstSE := StartValue;
                    if Statement then Evaluate(Row.FirstSE, Word) else Ok := Evaluate(Row.FirstSE, Word);
                    Ord := Row.FirstSE;
                end;
            14:
                begin
                    Row.FirstSS := StartValue;
                    if Statement then Evaluate(Row.FirstSS, Word) else Ok := Evaluate(Row.FirstSS, Word);
                    Ord := Row.FirstSS;
                end;
            15:
                begin
                    Row.FirstSC := StartValue;
                    if Statement then Evaluate(Row.FirstSC, Word) else Ok := Evaluate(Row.FirstSC, Word);
                    Ord := Row.FirstSC;
                end;
            16:
                begin
                    Row.FirstNE := StartValue;
                    if Statement then Evaluate(Row.FirstNE, Word) else Ok := Evaluate(Row.FirstNE, Word);
                    Ord := Row.FirstNE;
                end;
            17:
                begin
                    Row.FirstNS := StartValue;
                    if Statement then Evaluate(Row.FirstNS, Word) else Ok := Evaluate(Row.FirstNS, Word);
                    Ord := Row.FirstNS;
                end;
            20:
                begin
                    Row.MidEE := StartValue;
                    if Statement then Evaluate(Row.MidEE, Word) else Ok := Evaluate(Row.MidEE, Word);
                    Ord := Row.MidEE;
                end;
            21:
                begin
                    Row.MidES := StartValue;
                    if Statement then Evaluate(Row.MidES, Word) else Ok := Evaluate(Row.MidES, Word);
                    Ord := Row.MidES;
                end;
            22:
                begin
                    Row.MidEC := StartValue;
                    if Statement then Evaluate(Row.MidEC, Word) else Ok := Evaluate(Row.MidEC, Word);
                    Ord := Row.MidEC;
                end;
            23:
                begin
                    Row.MidSE := StartValue;
                    if Statement then Evaluate(Row.MidSE, Word) else Ok := Evaluate(Row.MidSE, Word);
                    Ord := Row.MidSE;
                end;
            24:
                begin
                    Row.MidSS := StartValue;
                    if Statement then Evaluate(Row.MidSS, Word) else Ok := Evaluate(Row.MidSS, Word);
                    Ord := Row.MidSS;
                end;
            25:
                begin
                    Row.MidSC := StartValue;
                    if Statement then Evaluate(Row.MidSC, Word) else Ok := Evaluate(Row.MidSC, Word);
                    Ord := Row.MidSC;
                end;
            26:
                begin
                    Row.MidNE := StartValue;
                    if Statement then Evaluate(Row.MidNE, Word) else Ok := Evaluate(Row.MidNE, Word);
                    Ord := Row.MidNE;
                end;
            27:
                begin
                    Row.MidNS := StartValue;
                    if Statement then Evaluate(Row.MidNS, Word) else Ok := Evaluate(Row.MidNS, Word);
                    Ord := Row.MidNS;
                end;
            30:
                begin
                    Row.LastEE := StartValue;
                    if Statement then Evaluate(Row.LastEE, Word) else Ok := Evaluate(Row.LastEE, Word);
                    Ord := Row.LastEE;
                end;
            31:
                begin
                    Row.LastES := StartValue;
                    if Statement then Evaluate(Row.LastES, Word) else Ok := Evaluate(Row.LastES, Word);
                    Ord := Row.LastES;
                end;
            32:
                begin
                    Row.LastEC := StartValue;
                    if Statement then Evaluate(Row.LastEC, Word) else Ok := Evaluate(Row.LastEC, Word);
                    Ord := Row.LastEC;
                end;
            33:
                begin
                    Row.LastSE := StartValue;
                    if Statement then Evaluate(Row.LastSE, Word) else Ok := Evaluate(Row.LastSE, Word);
                    Ord := Row.LastSE;
                end;
            34:
                begin
                    Row.LastSS := StartValue;
                    if Statement then Evaluate(Row.LastSS, Word) else Ok := Evaluate(Row.LastSS, Word);
                    Ord := Row.LastSS;
                end;
            35:
                begin
                    Row.LastSC := StartValue;
                    if Statement then Evaluate(Row.LastSC, Word) else Ok := Evaluate(Row.LastSC, Word);
                    Ord := Row.LastSC;
                end;
            36:
                begin
                    Row.LastNE := StartValue;
                    if Statement then Evaluate(Row.LastNE, Word) else Ok := Evaluate(Row.LastNE, Word);
                    Ord := Row.LastNE;
                end;
            37:
                begin
                    Row.LastNS := StartValue;
                    if Statement then Evaluate(Row.LastNS, Word) else Ok := Evaluate(Row.LastNS, Word);
                    Ord := Row.LastNS;
                end;
            100:
                begin
                    Row.EEEE := StartValue;
                    if Statement then Evaluate(Row.EEEE, Word) else Ok := Evaluate(Row.EEEE, Word);
                    Ord := Row.EEEE;
                end;
            101:
                begin
                    Row.EEES := StartValue;
                    if Statement then Evaluate(Row.EEES, Word) else Ok := Evaluate(Row.EEES, Word);
                    Ord := Row.EEES;
                end;
            102:
                begin
                    Row.EEEC := StartValue;
                    if Statement then Evaluate(Row.EEEC, Word) else Ok := Evaluate(Row.EEEC, Word);
                    Ord := Row.EEEC;
                end;
            103:
                begin
                    Row.EESE := StartValue;
                    if Statement then Evaluate(Row.EESE, Word) else Ok := Evaluate(Row.EESE, Word);
                    Ord := Row.EESE;
                end;
            104:
                begin
                    Row.EESS := StartValue;
                    if Statement then Evaluate(Row.EESS, Word) else Ok := Evaluate(Row.EESS, Word);
                    Ord := Row.EESS;
                end;
            105:
                begin
                    Row.EESC := StartValue;
                    if Statement then Evaluate(Row.EESC, Word) else Ok := Evaluate(Row.EESC, Word);
                    Ord := Row.EESC;
                end;
            106:
                begin
                    Row.EENE := StartValue;
                    if Statement then Evaluate(Row.EENE, Word) else Ok := Evaluate(Row.EENE, Word);
                    Ord := Row.EENE;
                end;
            107:
                begin
                    Row.EENS := StartValue;
                    if Statement then Evaluate(Row.EENS, Word) else Ok := Evaluate(Row.EENS, Word);
                    Ord := Row.EENS;
                end;
            110:
                begin
                    Row.ESEE := StartValue;
                    if Statement then Evaluate(Row.ESEE, Word) else Ok := Evaluate(Row.ESEE, Word);
                    Ord := Row.ESEE;
                end;
            111:
                begin
                    Row.ESES := StartValue;
                    if Statement then Evaluate(Row.ESES, Word) else Ok := Evaluate(Row.ESES, Word);
                    Ord := Row.ESES;
                end;
            112:
                begin
                    Row.ESEC := StartValue;
                    if Statement then Evaluate(Row.ESEC, Word) else Ok := Evaluate(Row.ESEC, Word);
                    Ord := Row.ESEC;
                end;
            113:
                begin
                    Row.ESSE := StartValue;
                    if Statement then Evaluate(Row.ESSE, Word) else Ok := Evaluate(Row.ESSE, Word);
                    Ord := Row.ESSE;
                end;
            114:
                begin
                    Row.ESSS := StartValue;
                    if Statement then Evaluate(Row.ESSS, Word) else Ok := Evaluate(Row.ESSS, Word);
                    Ord := Row.ESSS;
                end;
            115:
                begin
                    Row.ESSC := StartValue;
                    if Statement then Evaluate(Row.ESSC, Word) else Ok := Evaluate(Row.ESSC, Word);
                    Ord := Row.ESSC;
                end;
            116:
                begin
                    Row.ESNE := StartValue;
                    if Statement then Evaluate(Row.ESNE, Word) else Ok := Evaluate(Row.ESNE, Word);
                    Ord := Row.ESNE;
                end;
            117:
                begin
                    Row.ESNS := StartValue;
                    if Statement then Evaluate(Row.ESNS, Word) else Ok := Evaluate(Row.ESNS, Word);
                    Ord := Row.ESNS;
                end;
            120:
                begin
                    Row.ECEE := StartValue;
                    if Statement then Evaluate(Row.ECEE, Word) else Ok := Evaluate(Row.ECEE, Word);
                    Ord := Row.ECEE;
                end;
            121:
                begin
                    Row.ECES := StartValue;
                    if Statement then Evaluate(Row.ECES, Word) else Ok := Evaluate(Row.ECES, Word);
                    Ord := Row.ECES;
                end;
            122:
                begin
                    Row.ECEC := StartValue;
                    if Statement then Evaluate(Row.ECEC, Word) else Ok := Evaluate(Row.ECEC, Word);
                    Ord := Row.ECEC;
                end;
            123:
                begin
                    Row.ECSE := StartValue;
                    if Statement then Evaluate(Row.ECSE, Word) else Ok := Evaluate(Row.ECSE, Word);
                    Ord := Row.ECSE;
                end;
            124:
                begin
                    Row.ECSS := StartValue;
                    if Statement then Evaluate(Row.ECSS, Word) else Ok := Evaluate(Row.ECSS, Word);
                    Ord := Row.ECSS;
                end;
            125:
                begin
                    Row.ECSC := StartValue;
                    if Statement then Evaluate(Row.ECSC, Word) else Ok := Evaluate(Row.ECSC, Word);
                    Ord := Row.ECSC;
                end;
            126:
                begin
                    Row.ECNE := StartValue;
                    if Statement then Evaluate(Row.ECNE, Word) else Ok := Evaluate(Row.ECNE, Word);
                    Ord := Row.ECNE;
                end;
            127:
                begin
                    Row.ECNS := StartValue;
                    if Statement then Evaluate(Row.ECNS, Word) else Ok := Evaluate(Row.ECNS, Word);
                    Ord := Row.ECNS;
                end;
            130:
                begin
                    Row.SEEE := StartValue;
                    if Statement then Evaluate(Row.SEEE, Word) else Ok := Evaluate(Row.SEEE, Word);
                    Ord := Row.SEEE;
                end;
            131:
                begin
                    Row.SEES := StartValue;
                    if Statement then Evaluate(Row.SEES, Word) else Ok := Evaluate(Row.SEES, Word);
                    Ord := Row.SEES;
                end;
            132:
                begin
                    Row.SEEC := StartValue;
                    if Statement then Evaluate(Row.SEEC, Word) else Ok := Evaluate(Row.SEEC, Word);
                    Ord := Row.SEEC;
                end;
            136:
                begin
                    Row.SENE := StartValue;
                    if Statement then Evaluate(Row.SENE, Word) else Ok := Evaluate(Row.SENE, Word);
                    Ord := Row.SENE;
                end;
            137:
                begin
                    Row.SENS := StartValue;
                    if Statement then Evaluate(Row.SENS, Word) else Ok := Evaluate(Row.SENS, Word);
                    Ord := Row.SENS;
                end;
            140:
                begin
                    Row.SSEE := StartValue;
                    if Statement then Evaluate(Row.SSEE, Word) else Ok := Evaluate(Row.SSEE, Word);
                    Ord := Row.SSEE;
                end;
            141:
                begin
                    Row.SSES := StartValue;
                    if Statement then Evaluate(Row.SSES, Word) else Ok := Evaluate(Row.SSES, Word);
                    Ord := Row.SSES;
                end;
            142:
                begin
                    Row.SSEC := StartValue;
                    if Statement then Evaluate(Row.SSEC, Word) else Ok := Evaluate(Row.SSEC, Word);
                    Ord := Row.SSEC;
                end;
            146:
                begin
                    Row.SSNE := StartValue;
                    if Statement then Evaluate(Row.SSNE, Word) else Ok := Evaluate(Row.SSNE, Word);
                    Ord := Row.SSNE;
                end;
            147:
                begin
                    Row.SSNS := StartValue;
                    if Statement then Evaluate(Row.SSNS, Word) else Ok := Evaluate(Row.SSNS, Word);
                    Ord := Row.SSNS;
                end;
            150:
                begin
                    Row.SCEE := StartValue;
                    if Statement then Evaluate(Row.SCEE, Word) else Ok := Evaluate(Row.SCEE, Word);
                    Ord := Row.SCEE;
                end;
            151:
                begin
                    Row.SCES := StartValue;
                    if Statement then Evaluate(Row.SCES, Word) else Ok := Evaluate(Row.SCES, Word);
                    Ord := Row.SCES;
                end;
            152:
                begin
                    Row.SCEC := StartValue;
                    if Statement then Evaluate(Row.SCEC, Word) else Ok := Evaluate(Row.SCEC, Word);
                    Ord := Row.SCEC;
                end;
            156:
                begin
                    Row.SCNE := StartValue;
                    if Statement then Evaluate(Row.SCNE, Word) else Ok := Evaluate(Row.SCNE, Word);
                    Ord := Row.SCNE;
                end;
            157:
                begin
                    Row.SCNS := StartValue;
                    if Statement then Evaluate(Row.SCNS, Word) else Ok := Evaluate(Row.SCNS, Word);
                    Ord := Row.SCNS;
                end;
            160:
                begin
                    Row.NEEE := StartValue;
                    if Statement then Evaluate(Row.NEEE, Word) else Ok := Evaluate(Row.NEEE, Word);
                    Ord := Row.NEEE;
                end;
            161:
                begin
                    Row.NEES := StartValue;
                    if Statement then Evaluate(Row.NEES, Word) else Ok := Evaluate(Row.NEES, Word);
                    Ord := Row.NEES;
                end;
            162:
                begin
                    Row.NEEC := StartValue;
                    if Statement then Evaluate(Row.NEEC, Word) else Ok := Evaluate(Row.NEEC, Word);
                    Ord := Row.NEEC;
                end;
            163:
                begin
                    Row.NESE := StartValue;
                    if Statement then Evaluate(Row.NESE, Word) else Ok := Evaluate(Row.NESE, Word);
                    Ord := Row.NESE;
                end;
            164:
                begin
                    Row.NESS := StartValue;
                    if Statement then Evaluate(Row.NESS, Word) else Ok := Evaluate(Row.NESS, Word);
                    Ord := Row.NESS;
                end;
            165:
                begin
                    Row.NESC := StartValue;
                    if Statement then Evaluate(Row.NESC, Word) else Ok := Evaluate(Row.NESC, Word);
                    Ord := Row.NESC;
                end;
            166:
                begin
                    Row.NENE := StartValue;
                    if Statement then Evaluate(Row.NENE, Word) else Ok := Evaluate(Row.NENE, Word);
                    Ord := Row.NENE;
                end;
            167:
                begin
                    Row.NENS := StartValue;
                    if Statement then Evaluate(Row.NENS, Word) else Ok := Evaluate(Row.NENS, Word);
                    Ord := Row.NENS;
                end;
            170:
                begin
                    Row.NSEE := StartValue;
                    if Statement then Evaluate(Row.NSEE, Word) else Ok := Evaluate(Row.NSEE, Word);
                    Ord := Row.NSEE;
                end;
            171:
                begin
                    Row.NSES := StartValue;
                    if Statement then Evaluate(Row.NSES, Word) else Ok := Evaluate(Row.NSES, Word);
                    Ord := Row.NSES;
                end;
            172:
                begin
                    Row.NSEC := StartValue;
                    if Statement then Evaluate(Row.NSEC, Word) else Ok := Evaluate(Row.NSEC, Word);
                    Ord := Row.NSEC;
                end;
            173:
                begin
                    Row.NSSE := StartValue;
                    if Statement then Evaluate(Row.NSSE, Word) else Ok := Evaluate(Row.NSSE, Word);
                    Ord := Row.NSSE;
                end;
            174:
                begin
                    Row.NSSS := StartValue;
                    if Statement then Evaluate(Row.NSSS, Word) else Ok := Evaluate(Row.NSSS, Word);
                    Ord := Row.NSSS;
                end;
            175:
                begin
                    Row.NSSC := StartValue;
                    if Statement then Evaluate(Row.NSSC, Word) else Ok := Evaluate(Row.NSSC, Word);
                    Ord := Row.NSSC;
                end;
            176:
                begin
                    Row.NSNE := StartValue;
                    if Statement then Evaluate(Row.NSNE, Word) else Ok := Evaluate(Row.NSNE, Word);
                    Ord := Row.NSNE;
                end;
            177:
                begin
                    Row.NSNS := StartValue;
                    if Statement then Evaluate(Row.NSNS, Word) else Ok := Evaluate(Row.NSNS, Word);
                    Ord := Row.NSNS;
                end;
            200:
                begin
                    Row.EEEEEE := StartValue;
                    if Statement then Evaluate(Row.EEEEEE, Word) else Ok := Evaluate(Row.EEEEEE, Word);
                    Ord := Row.EEEEEE;
                end;
            201:
                begin
                    Row.ECECEC := StartValue;
                    if Statement then Evaluate(Row.ECECEC, Word) else Ok := Evaluate(Row.ECECEC, Word);
                    Ord := Row.ECECEC;
                end;
            202:
                begin
                    Row.NENENE := StartValue;
                    if Statement then Evaluate(Row.NENENE, Word) else Ok := Evaluate(Row.NENENE, Word);
                    Ord := Row.NENENE;
                end;
            203:
                begin
                    Row.NSNSNS := StartValue;
                    if Statement then Evaluate(Row.NSNSNS, Word) else Ok := Evaluate(Row.NSNSNS, Word);
                    Ord := Row.NSNSNS;
                end;
            204:
                begin
                    Row.ECNENS := StartValue;
                    if Statement then Evaluate(Row.ECNENS, Word) else Ok := Evaluate(Row.ECNENS, Word);
                    Ord := Row.ECNENS;
                end;
            205:
                begin
                    Row.SCECES := StartValue;
                    if Statement then Evaluate(Row.SCECES, Word) else Ok := Evaluate(Row.SCECES, Word);
                    Ord := Row.SCECES;
                end;
            206:
                begin
                    Row.SCNEEC := StartValue;
                    if Statement then Evaluate(Row.SCNEEC, Word) else Ok := Evaluate(Row.SCNEEC, Word);
                    Ord := Row.SCNEEC;
                end;
            207:
                begin
                    Row.EEAEE := StartValue;
                    if Statement then Evaluate(Row.EEAEE, Word) else Ok := Evaluate(Row.EEAEE, Word);
                    Ord := Row.EEAEE;
                end;
            208:
                begin
                    Row.ECAEC := StartValue;
                    if Statement then Evaluate(Row.ECAEC, Word) else Ok := Evaluate(Row.ECAEC, Word);
                    Ord := Row.ECAEC;
                end;
            209:
                begin
                    Row.NEANE := StartValue;
                    if Statement then Evaluate(Row.NEANE, Word) else Ok := Evaluate(Row.NEANE, Word);
                    Ord := Row.NEANE;
                end;
            210:
                begin
                    Row.NSANS := StartValue;
                    if Statement then Evaluate(Row.NSANS, Word) else Ok := Evaluate(Row.NSANS, Word);
                    Ord := Row.NSANS;
                end;
        end;
        exit(Ok);
    end;

    // Evaluate into field FieldNo of "LT OBC Number Row".
    local procedure EvalNumber(FieldNo: Integer; StartValue: Integer; Word: Text; Statement: Boolean; var Ord: Integer): Boolean
    var
        Row: Record "LT OBC Number Row" temporary;
        Ok: Boolean;
    begin
        case FieldNo of
            300:
                begin
                    Row.One := StartValue;
                    if Statement then Evaluate(Row.One, Word) else Ok := Evaluate(Row.One, Word);
                    Ord := Row.One;
                end;
            301:
                begin
                    Row.Two := StartValue;
                    if Statement then Evaluate(Row.Two, Word) else Ok := Evaluate(Row.Two, Word);
                    Ord := Row.Two;
                end;
            302:
                begin
                    Row.Three := StartValue;
                    if Statement then Evaluate(Row.Three, Word) else Ok := Evaluate(Row.Three, Word);
                    Ord := Row.Three;
                end;
            303:
                begin
                    Row.Four := StartValue;
                    if Statement then Evaluate(Row.Four, Word) else Ok := Evaluate(Row.Four, Word);
                    Ord := Row.Four;
                end;
            304:
                begin
                    Row.Five := StartValue;
                    if Statement then Evaluate(Row.Five, Word) else Ok := Evaluate(Row.Five, Word);
                    Ord := Row.Five;
                end;
            305:
                begin
                    Row.Twelve := StartValue;
                    if Statement then Evaluate(Row.Twelve, Word) else Ok := Evaluate(Row.Twelve, Word);
                    Ord := Row.Twelve;
                end;
            310:
                begin
                    Row.Digit := StartValue;
                    if Statement then Evaluate(Row.Digit, Word) else Ok := Evaluate(Row.Digit, Word);
                    Ord := Row.Digit;
                end;
            311:
                begin
                    Row.Words := StartValue;
                    if Statement then Evaluate(Row.Words, Word) else Ok := Evaluate(Row.Words, Word);
                    Ord := Row.Words;
                end;
            312:
                begin
                    Row.Marks := StartValue;
                    if Statement then Evaluate(Row.Marks, Word) else Ok := Evaluate(Row.Marks, Word);
                    Ord := Row.Marks;
                end;
            313:
                begin
                    Row.Lead := StartValue;
                    if Statement then Evaluate(Row.Lead, Word) else Ok := Evaluate(Row.Lead, Word);
                    Ord := Row.Lead;
                end;
            314:
                begin
                    Row.Umlaut := StartValue;
                    if Statement then Evaluate(Row.Umlaut, Word) else Ok := Evaluate(Row.Umlaut, Word);
                    Ord := Row.Umlaut;
                end;
            315:
                begin
                    Row.Numbers := StartValue;
                    if Statement then Evaluate(Row.Numbers, Word) else Ok := Evaluate(Row.Numbers, Word);
                    Ord := Row.Numbers;
                end;
            316:
                begin
                    Row.Numbers57 := StartValue;
                    if Statement then Evaluate(Row.Numbers57, Word) else Ok := Evaluate(Row.Numbers57, Word);
                    Ord := Row.Numbers57;
                end;
            317:
                begin
                    Row.DigitFirst := StartValue;
                    if Statement then Evaluate(Row.DigitFirst, Word) else Ok := Evaluate(Row.DigitFirst, Word);
                    Ord := Row.DigitFirst;
                end;
            318:
                begin
                    Row.EmptyFirst := StartValue;
                    if Statement then Evaluate(Row.EmptyFirst, Word) else Ok := Evaluate(Row.EmptyFirst, Word);
                    Ord := Row.EmptyFirst;
                end;
        end;
        exit(Ok);
    end;

    local procedure EvalBlankMemberFieldRef(FieldNo: Integer; StartValue: Integer; Word: Text; Statement: Boolean; var Ord: Integer): Boolean
    var
        Row: Record "LT OBC Blank Member Row" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
    begin
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(FieldNo);
        FldRef.Value := StartValue;
        if Statement then Evaluate(FldRef, Word) else Ok := Evaluate(FldRef, Word);
        Ord := FldRef.Value;
        exit(Ok);
    end;

    // Source 1: a field with an OptionCaption, 2: the same through a FieldRef, 3: the same field with an OptionCaptionML, 4: "LT OBC Number Row".
    local procedure EvalFrom(Source: Integer; FieldNo: Integer; StartValue: Integer; Word: Text; Statement: Boolean; var Ord: Integer): Boolean
    begin
        case Source of
            1:
                exit(EvalBlankMember(FieldNo, StartValue, Word, Statement, Ord));
            2:
                exit(EvalBlankMemberFieldRef(FieldNo, StartValue, Word, Statement, Ord));
            3:
                exit(EvalBlankMemberML(FieldNo, StartValue, Word, Statement, Ord));
            4:
                exit(EvalNumber(FieldNo, StartValue, Word, Statement, Ord));
        end;
    end;

    [TryFunction]
    local procedure TryStatementFrom(Source: Integer; FieldNo: Integer; StartValue: Integer; Word: Text; var Ord: Integer)
    begin
        EvalFrom(Source, FieldNo, StartValue, Word, true, Ord);
    end;

    local procedure ResultFrom(Source: Integer; FieldNo: Integer; StartValue: Integer; Word: Text): Text
    var
        Ord: Integer;
    begin
        if EvalFrom(Source, FieldNo, StartValue, Word, false, Ord) then
            exit('ok|' + Format(Ord, 0, 9));
        exit('rejected|' + Format(Ord, 0, 9));
    end;

    local procedure StatementFrom(Source: Integer; FieldNo: Integer; StartValue: Integer; Word: Text; WithErrorText: Boolean): Text
    var
        Ord: Integer;
    begin
        ClearLastError();
        if TryStatementFrom(Source, FieldNo, StartValue, Word, Ord) then
            exit('no error|' + Format(Ord, 0, 9));
        if WithErrorText then
            exit(GetLastErrorText() + '|' + GetLastErrorCode());
        exit(GetLastErrorCode());
    end;

    // The five blank cells of ObserveBlankMember in one text.
    local procedure BlankCells(Source: Integer; FieldNo: Integer): Text
    begin
        exit(ResultFrom(Source, FieldNo, 1, '') + '; ' + ResultFrom(Source, FieldNo, 1, ' ') + '; ' + ResultFrom(Source, FieldNo, 1, '  ') + '; ' +
            ResultFrom(Source, FieldNo, 1, Tab()) + '; ' + StatementFrom(Source, FieldNo, 1, '', true));
    end;

    // Every field of "LT OBC Blank Member Row": the number of fields read, and each field whose cells differ from the field named directly.
    local procedure ObserveAsDirect(var Observer: Codeunit "Probe Observer"; Source: Integer)
    var
        Row: Record "LT OBC Blank Member Row" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Differing: Text;
        Fields: Integer;
        i: Integer;
    begin
        RecRef.GetTable(Row);
        for i := 2 to RecRef.FieldCount() do begin
            FldRef := RecRef.FieldIndex(i);
            if FldRef.Number() < 2000000000 then begin
                Fields += 1;
                if BlankCells(Source, FldRef.Number()) <> BlankCells(1, FldRef.Number()) then
                    Differing += FldRef.Name() + ': ' + BlankCells(Source, FldRef.Number()) + '; ';
            end;
        end;
        Observer.Observe('fields', Format(Fields));
        Observer.Observe('differing', Differing);
    end;

    // The texts below into field FieldNo of "LT OBC Number Row", from 0: with the result used, as a statement, and the error text of '-1'.
    local procedure ObserveNumbers(var Observer: Codeunit "Probe Observer"; FieldNo: Integer)
    var
        Words: List of [Text];
        Word: Text;
        Used: Text;
        Unused: Text;
    begin
        Words.Add('0');
        Words.Add('1');
        Words.Add('2');
        Words.Add('3');
        Words.Add('4');
        Words.Add('5');
        Words.Add('7');
        Words.Add('12');
        Words.Add('13');
        Words.Add('99');
        Words.Add('100');
        Words.Add('+2');
        Words.Add('007');
        Words.Add(' 99 ');
        Words.Add('2147483647');
        Words.Add('2147483648');
        Words.Add('99999999999');
        Words.Add('-0');
        Words.Add('-1');
        Words.Add('-99');
        foreach Word in Words do begin
            if Used <> '' then begin
                Used += '; ';
                Unused += '; ';
            end;
            Used += ResultFrom(4, FieldNo, 0, Word);
            Unused += StatementFrom(4, FieldNo, 0, Word, false);
        end;
        Observer.Observe('used', Used);
        Observer.Observe('statement', Unused);
        Observer.Observe('statement -1', StatementFrom(4, FieldNo, 0, '-1', true));
    end;

    [Test]
    procedure OBC_BlankMember_ThroughFieldRef_ReadsAsNamedDirectly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Evaluate through a FieldRef
        ObserveAsDirect(Observer, 2);
        Observer.Expect('fields', '90');
        Observer.Expect('differing', '');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_BlankMember_OptionCaptionML_ReadsAsOptionCaption()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // The same members with OptionCaptionML = ENU
        ObserveAsDirect(Observer, 3);
        Observer.Expect('fields', '90');
        Observer.Expect('differing', '');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Red', the same as the member names
        ObserveNumbers(Observer, 300);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Red|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Two()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Red,Green', the same as the member names
        ObserveNumbers(Observer, 301);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Red,Green|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Three()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Red,Green,Blue', the same as the member names
        ObserveNumbers(Observer, 302);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Red,Green,Blue|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Four()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Red,Green,Blue,Gray', the same as the member names
        ObserveNumbers(Observer, 303);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Red,Green,Blue,Gray|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Five()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Red,Green,Blue,Gray,Black', the same as the member names
        ObserveNumbers(Observer, 304);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Red,Green,Blue,Gray,Black|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Twelve()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec', the same as the member names
        ObserveNumbers(Observer, 305);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Digit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'A1,B2', the same as the member names
        ObserveNumbers(Observer, 310);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: A1,B2|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Words()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Credit Memo,Sales Order', the same as the member names
        ObserveNumbers(Observer, 311);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Credit Memo,Sales Order|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Marks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Re-Open,On_Hold,G/L', the same as the member names
        ObserveNumbers(Observer, 312);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Re-Open,On_Hold,G/L|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Lead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = ' ,Invoice,Order', the same as the member names
        ObserveNumbers(Observer, 313);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are:  ,Invoice,Order|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Umlaut()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = 'Größe,Stück', the same as the member names
        ObserveNumbers(Observer, 314);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: Größe,Stück|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = '1,2', the same as the member names
        ObserveNumbers(Observer, 315);
        Observer.Expect('used', 'ok|0; ok|0; ok|1; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|0; no error|1; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: 1,2|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_Numbers57()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = '5,7', the same as the member names
        ObserveNumbers(Observer, 316);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|0; ok|1; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|0; no error|1; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: 5,7|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_DigitFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = '1st,2nd', the same as the member names
        ObserveNumbers(Observer, 317);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: 1st,2nd|InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure OBC_NumberCaptionsAreNames_EmptyFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // OptionCaption = ',A,B', the same as the member names
        ObserveNumbers(Observer, 318);
        Observer.Expect('used', 'ok|0; ok|1; ok|2; ok|3; ok|4; ok|5; ok|7; ok|12; ok|13; ok|99; ok|100; ok|2; ok|7; ok|99; ok|2147483647; rejected|0; rejected|0; ok|0; rejected|0; rejected|0');
        Observer.Expect('statement', 'no error|0; no error|1; no error|2; no error|3; no error|4; no error|5; no error|7; no error|12; no error|13; no error|99; no error|100; no error|2; no error|7; no error|99; no error|2147483647; InvalidOptionString; InvalidOptionString; no error|0; InvalidOptionString; InvalidOptionString');
        Observer.Expect('statement -1', '''-1'' is not an option. The existing options are: ,A,B|InvalidOptionString');
        Observer.Verify();
    end;
}

// Option fields whose members have a blank name or a blank caption, every kind at every position and every pair of kinds (al-runner issue 9468).
// Two letters name the kind of such a member. The first is its name: E "", S " ", N a name that is not blank. The second is its caption: E '', S ' ',
// C a caption that is not blank. "EE NS" is a first member "" with caption '' and a second member None with caption ' '. A is an ordinary member.
// BC gives: a blank text names the first member whose caption is ' ', where a member with the caption '' counts with its name; when there is none, the
// first member named " "; when there is none either, the text is rejected.
// Not here: a second member " " beside a first one and a second member written "" do not compile (AL0152); an empty entry (,,) stands for the second "".
// local object: the names and captions of its option members are under test
table 75161 "LT OBC Blank Member Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(10; FirstEE; Option) { OptionMembers = "",A,B; OptionCaption = ',A cap,B cap'; }
        field(11; FirstES; Option) { OptionMembers = "",A,B; OptionCaption = ' ,A cap,B cap'; }
        field(12; FirstEC; Option) { OptionMembers = "",A,B; OptionCaption = 'Blank0,A cap,B cap'; }
        field(13; FirstSE; Option) { OptionMembers = " ",A,B; OptionCaption = ',A cap,B cap'; }
        field(14; FirstSS; Option) { OptionMembers = " ",A,B; OptionCaption = ' ,A cap,B cap'; }
        field(15; FirstSC; Option) { OptionMembers = " ",A,B; OptionCaption = 'Blank0,A cap,B cap'; }
        field(16; FirstNE; Option) { OptionMembers = None,A,B; OptionCaption = ',A cap,B cap'; }
        field(17; FirstNS; Option) { OptionMembers = None,A,B; OptionCaption = ' ,A cap,B cap'; }
        field(20; MidEE; Option) { OptionMembers = A,"",B; OptionCaption = 'A cap,,B cap'; }
        field(21; MidES; Option) { OptionMembers = A,"",B; OptionCaption = 'A cap, ,B cap'; }
        field(22; MidEC; Option) { OptionMembers = A,"",B; OptionCaption = 'A cap,Blank1,B cap'; }
        field(23; MidSE; Option) { OptionMembers = A," ",B; OptionCaption = 'A cap,,B cap'; }
        field(24; MidSS; Option) { OptionMembers = A," ",B; OptionCaption = 'A cap, ,B cap'; }
        field(25; MidSC; Option) { OptionMembers = A," ",B; OptionCaption = 'A cap,Blank1,B cap'; }
        field(26; MidNE; Option) { OptionMembers = A,None,B; OptionCaption = 'A cap,,B cap'; }
        field(27; MidNS; Option) { OptionMembers = A,None,B; OptionCaption = 'A cap, ,B cap'; }
        field(30; LastEE; Option) { OptionMembers = A,B,""; OptionCaption = 'A cap,B cap,'; }
        field(31; LastES; Option) { OptionMembers = A,B,""; OptionCaption = 'A cap,B cap, '; }
        field(32; LastEC; Option) { OptionMembers = A,B,""; OptionCaption = 'A cap,B cap,Blank2'; }
        field(33; LastSE; Option) { OptionMembers = A,B," "; OptionCaption = 'A cap,B cap,'; }
        field(34; LastSS; Option) { OptionMembers = A,B," "; OptionCaption = 'A cap,B cap, '; }
        field(35; LastSC; Option) { OptionMembers = A,B," "; OptionCaption = 'A cap,B cap,Blank2'; }
        field(36; LastNE; Option) { OptionMembers = A,B,None; OptionCaption = 'A cap,B cap,'; }
        field(37; LastNS; Option) { OptionMembers = A,B,None; OptionCaption = 'A cap,B cap, '; }
        field(100; EEEE; Option) { OptionMembers = ,,B; OptionCaption = ',,B cap'; }
        field(101; EEES; Option) { OptionMembers = ,,B; OptionCaption = ', ,B cap'; }
        field(102; EEEC; Option) { OptionMembers = ,,B; OptionCaption = ',Blank1,B cap'; }
        field(103; EESE; Option) { OptionMembers = ""," ",B; OptionCaption = ',,B cap'; }
        field(104; EESS; Option) { OptionMembers = ""," ",B; OptionCaption = ', ,B cap'; }
        field(105; EESC; Option) { OptionMembers = ""," ",B; OptionCaption = ',Blank1,B cap'; }
        field(106; EENE; Option) { OptionMembers = "",None,B; OptionCaption = ',,B cap'; }
        field(107; EENS; Option) { OptionMembers = "",None,B; OptionCaption = ', ,B cap'; }
        field(110; ESEE; Option) { OptionMembers = ,,B; OptionCaption = ' ,,B cap'; }
        field(111; ESES; Option) { OptionMembers = ,,B; OptionCaption = ' , ,B cap'; }
        field(112; ESEC; Option) { OptionMembers = ,,B; OptionCaption = ' ,Blank1,B cap'; }
        field(113; ESSE; Option) { OptionMembers = ""," ",B; OptionCaption = ' ,,B cap'; }
        field(114; ESSS; Option) { OptionMembers = ""," ",B; OptionCaption = ' , ,B cap'; }
        field(115; ESSC; Option) { OptionMembers = ""," ",B; OptionCaption = ' ,Blank1,B cap'; }
        field(116; ESNE; Option) { OptionMembers = "",None,B; OptionCaption = ' ,,B cap'; }
        field(117; ESNS; Option) { OptionMembers = "",None,B; OptionCaption = ' , ,B cap'; }
        field(120; ECEE; Option) { OptionMembers = ,,B; OptionCaption = 'Blank0,,B cap'; }
        field(121; ECES; Option) { OptionMembers = ,,B; OptionCaption = 'Blank0, ,B cap'; }
        field(122; ECEC; Option) { OptionMembers = ,,B; OptionCaption = 'Blank0,Blank1,B cap'; }
        field(123; ECSE; Option) { OptionMembers = ""," ",B; OptionCaption = 'Blank0,,B cap'; }
        field(124; ECSS; Option) { OptionMembers = ""," ",B; OptionCaption = 'Blank0, ,B cap'; }
        field(125; ECSC; Option) { OptionMembers = ""," ",B; OptionCaption = 'Blank0,Blank1,B cap'; }
        field(126; ECNE; Option) { OptionMembers = "",None,B; OptionCaption = 'Blank0,,B cap'; }
        field(127; ECNS; Option) { OptionMembers = "",None,B; OptionCaption = 'Blank0, ,B cap'; }
        field(130; SEEE; Option) { OptionMembers = " ","",B; OptionCaption = ',,B cap'; }
        field(131; SEES; Option) { OptionMembers = " ","",B; OptionCaption = ', ,B cap'; }
        field(132; SEEC; Option) { OptionMembers = " ","",B; OptionCaption = ',Blank1,B cap'; }
        field(136; SENE; Option) { OptionMembers = " ",None,B; OptionCaption = ',,B cap'; }
        field(137; SENS; Option) { OptionMembers = " ",None,B; OptionCaption = ', ,B cap'; }
        field(140; SSEE; Option) { OptionMembers = " ","",B; OptionCaption = ' ,,B cap'; }
        field(141; SSES; Option) { OptionMembers = " ","",B; OptionCaption = ' , ,B cap'; }
        field(142; SSEC; Option) { OptionMembers = " ","",B; OptionCaption = ' ,Blank1,B cap'; }
        field(146; SSNE; Option) { OptionMembers = " ",None,B; OptionCaption = ' ,,B cap'; }
        field(147; SSNS; Option) { OptionMembers = " ",None,B; OptionCaption = ' , ,B cap'; }
        field(150; SCEE; Option) { OptionMembers = " ","",B; OptionCaption = 'Blank0,,B cap'; }
        field(151; SCES; Option) { OptionMembers = " ","",B; OptionCaption = 'Blank0, ,B cap'; }
        field(152; SCEC; Option) { OptionMembers = " ","",B; OptionCaption = 'Blank0,Blank1,B cap'; }
        field(156; SCNE; Option) { OptionMembers = " ",None,B; OptionCaption = 'Blank0,,B cap'; }
        field(157; SCNS; Option) { OptionMembers = " ",None,B; OptionCaption = 'Blank0, ,B cap'; }
        field(160; NEEE; Option) { OptionMembers = None,"",B; OptionCaption = ',,B cap'; }
        field(161; NEES; Option) { OptionMembers = None,"",B; OptionCaption = ', ,B cap'; }
        field(162; NEEC; Option) { OptionMembers = None,"",B; OptionCaption = ',Blank1,B cap'; }
        field(163; NESE; Option) { OptionMembers = None," ",B; OptionCaption = ',,B cap'; }
        field(164; NESS; Option) { OptionMembers = None," ",B; OptionCaption = ', ,B cap'; }
        field(165; NESC; Option) { OptionMembers = None," ",B; OptionCaption = ',Blank1,B cap'; }
        field(166; NENE; Option) { OptionMembers = None,Nil,B; OptionCaption = ',,B cap'; }
        field(167; NENS; Option) { OptionMembers = None,Nil,B; OptionCaption = ', ,B cap'; }
        field(170; NSEE; Option) { OptionMembers = None,"",B; OptionCaption = ' ,,B cap'; }
        field(171; NSES; Option) { OptionMembers = None,"",B; OptionCaption = ' , ,B cap'; }
        field(172; NSEC; Option) { OptionMembers = None,"",B; OptionCaption = ' ,Blank1,B cap'; }
        field(173; NSSE; Option) { OptionMembers = None," ",B; OptionCaption = ' ,,B cap'; }
        field(174; NSSS; Option) { OptionMembers = None," ",B; OptionCaption = ' , ,B cap'; }
        field(175; NSSC; Option) { OptionMembers = None," ",B; OptionCaption = ' ,Blank1,B cap'; }
        field(176; NSNE; Option) { OptionMembers = None,Nil,B; OptionCaption = ' ,,B cap'; }
        field(177; NSNS; Option) { OptionMembers = None,Nil,B; OptionCaption = ' , ,B cap'; }
        field(200; EEEEEE; Option) { OptionMembers = ,,,B; OptionCaption = ',,,B cap'; }
        field(201; ECECEC; Option) { OptionMembers = ,,,B; OptionCaption = 'Blank0,Blank1,Blank2,B cap'; }
        field(202; NENENE; Option) { OptionMembers = None,Nil,Nada,B; OptionCaption = ',,,B cap'; }
        field(203; NSNSNS; Option) { OptionMembers = None,Nil,Nada,B; OptionCaption = ' , , ,B cap'; }
        field(204; ECNENS; Option) { OptionMembers = "",None,Nil,B; OptionCaption = 'Blank0,, ,B cap'; }
        field(205; SCECES; Option) { OptionMembers = " ",,,B; OptionCaption = 'Blank0,Blank1, ,B cap'; }
        field(206; SCNEEC; Option) { OptionMembers = " ",None,"",B; OptionCaption = 'Blank0,,Blank2,B cap'; }
        field(207; EEAEE; Option) { OptionMembers = ,A,; OptionCaption = ',A cap,'; }
        field(208; ECAEC; Option) { OptionMembers = ,A,; OptionCaption = 'Blank0,A cap,Blank2'; }
        field(209; NEANE; Option) { OptionMembers = None,A,Nil; OptionCaption = ',A cap,'; }
        field(210; NSANS; Option) { OptionMembers = None,A,Nil; OptionCaption = ' ,A cap, '; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// The members of "LT OBC Blank Member Row" with an OptionCaptionML in place of the OptionCaption.
// local object: the names and captions of its option members are under test
table 95922 "LT OBC Blank Member ML Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(10; FirstEE; Option) { OptionMembers = "",A,B; OptionCaptionML = ENU = ',A cap,B cap'; }
        field(11; FirstES; Option) { OptionMembers = "",A,B; OptionCaptionML = ENU = ' ,A cap,B cap'; }
        field(12; FirstEC; Option) { OptionMembers = "",A,B; OptionCaptionML = ENU = 'Blank0,A cap,B cap'; }
        field(13; FirstSE; Option) { OptionMembers = " ",A,B; OptionCaptionML = ENU = ',A cap,B cap'; }
        field(14; FirstSS; Option) { OptionMembers = " ",A,B; OptionCaptionML = ENU = ' ,A cap,B cap'; }
        field(15; FirstSC; Option) { OptionMembers = " ",A,B; OptionCaptionML = ENU = 'Blank0,A cap,B cap'; }
        field(16; FirstNE; Option) { OptionMembers = None,A,B; OptionCaptionML = ENU = ',A cap,B cap'; }
        field(17; FirstNS; Option) { OptionMembers = None,A,B; OptionCaptionML = ENU = ' ,A cap,B cap'; }
        field(20; MidEE; Option) { OptionMembers = A,"",B; OptionCaptionML = ENU = 'A cap,,B cap'; }
        field(21; MidES; Option) { OptionMembers = A,"",B; OptionCaptionML = ENU = 'A cap, ,B cap'; }
        field(22; MidEC; Option) { OptionMembers = A,"",B; OptionCaptionML = ENU = 'A cap,Blank1,B cap'; }
        field(23; MidSE; Option) { OptionMembers = A," ",B; OptionCaptionML = ENU = 'A cap,,B cap'; }
        field(24; MidSS; Option) { OptionMembers = A," ",B; OptionCaptionML = ENU = 'A cap, ,B cap'; }
        field(25; MidSC; Option) { OptionMembers = A," ",B; OptionCaptionML = ENU = 'A cap,Blank1,B cap'; }
        field(26; MidNE; Option) { OptionMembers = A,None,B; OptionCaptionML = ENU = 'A cap,,B cap'; }
        field(27; MidNS; Option) { OptionMembers = A,None,B; OptionCaptionML = ENU = 'A cap, ,B cap'; }
        field(30; LastEE; Option) { OptionMembers = A,B,""; OptionCaptionML = ENU = 'A cap,B cap,'; }
        field(31; LastES; Option) { OptionMembers = A,B,""; OptionCaptionML = ENU = 'A cap,B cap, '; }
        field(32; LastEC; Option) { OptionMembers = A,B,""; OptionCaptionML = ENU = 'A cap,B cap,Blank2'; }
        field(33; LastSE; Option) { OptionMembers = A,B," "; OptionCaptionML = ENU = 'A cap,B cap,'; }
        field(34; LastSS; Option) { OptionMembers = A,B," "; OptionCaptionML = ENU = 'A cap,B cap, '; }
        field(35; LastSC; Option) { OptionMembers = A,B," "; OptionCaptionML = ENU = 'A cap,B cap,Blank2'; }
        field(36; LastNE; Option) { OptionMembers = A,B,None; OptionCaptionML = ENU = 'A cap,B cap,'; }
        field(37; LastNS; Option) { OptionMembers = A,B,None; OptionCaptionML = ENU = 'A cap,B cap, '; }
        field(100; EEEE; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = ',,B cap'; }
        field(101; EEES; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = ', ,B cap'; }
        field(102; EEEC; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = ',Blank1,B cap'; }
        field(103; EESE; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = ',,B cap'; }
        field(104; EESS; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = ', ,B cap'; }
        field(105; EESC; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = ',Blank1,B cap'; }
        field(106; EENE; Option) { OptionMembers = "",None,B; OptionCaptionML = ENU = ',,B cap'; }
        field(107; EENS; Option) { OptionMembers = "",None,B; OptionCaptionML = ENU = ', ,B cap'; }
        field(110; ESEE; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(111; ESES; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(112; ESEC; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = ' ,Blank1,B cap'; }
        field(113; ESSE; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(114; ESSS; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(115; ESSC; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = ' ,Blank1,B cap'; }
        field(116; ESNE; Option) { OptionMembers = "",None,B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(117; ESNS; Option) { OptionMembers = "",None,B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(120; ECEE; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = 'Blank0,,B cap'; }
        field(121; ECES; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = 'Blank0, ,B cap'; }
        field(122; ECEC; Option) { OptionMembers = ,,B; OptionCaptionML = ENU = 'Blank0,Blank1,B cap'; }
        field(123; ECSE; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = 'Blank0,,B cap'; }
        field(124; ECSS; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = 'Blank0, ,B cap'; }
        field(125; ECSC; Option) { OptionMembers = ""," ",B; OptionCaptionML = ENU = 'Blank0,Blank1,B cap'; }
        field(126; ECNE; Option) { OptionMembers = "",None,B; OptionCaptionML = ENU = 'Blank0,,B cap'; }
        field(127; ECNS; Option) { OptionMembers = "",None,B; OptionCaptionML = ENU = 'Blank0, ,B cap'; }
        field(130; SEEE; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = ',,B cap'; }
        field(131; SEES; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = ', ,B cap'; }
        field(132; SEEC; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = ',Blank1,B cap'; }
        field(136; SENE; Option) { OptionMembers = " ",None,B; OptionCaptionML = ENU = ',,B cap'; }
        field(137; SENS; Option) { OptionMembers = " ",None,B; OptionCaptionML = ENU = ', ,B cap'; }
        field(140; SSEE; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(141; SSES; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(142; SSEC; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = ' ,Blank1,B cap'; }
        field(146; SSNE; Option) { OptionMembers = " ",None,B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(147; SSNS; Option) { OptionMembers = " ",None,B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(150; SCEE; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = 'Blank0,,B cap'; }
        field(151; SCES; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = 'Blank0, ,B cap'; }
        field(152; SCEC; Option) { OptionMembers = " ","",B; OptionCaptionML = ENU = 'Blank0,Blank1,B cap'; }
        field(156; SCNE; Option) { OptionMembers = " ",None,B; OptionCaptionML = ENU = 'Blank0,,B cap'; }
        field(157; SCNS; Option) { OptionMembers = " ",None,B; OptionCaptionML = ENU = 'Blank0, ,B cap'; }
        field(160; NEEE; Option) { OptionMembers = None,"",B; OptionCaptionML = ENU = ',,B cap'; }
        field(161; NEES; Option) { OptionMembers = None,"",B; OptionCaptionML = ENU = ', ,B cap'; }
        field(162; NEEC; Option) { OptionMembers = None,"",B; OptionCaptionML = ENU = ',Blank1,B cap'; }
        field(163; NESE; Option) { OptionMembers = None," ",B; OptionCaptionML = ENU = ',,B cap'; }
        field(164; NESS; Option) { OptionMembers = None," ",B; OptionCaptionML = ENU = ', ,B cap'; }
        field(165; NESC; Option) { OptionMembers = None," ",B; OptionCaptionML = ENU = ',Blank1,B cap'; }
        field(166; NENE; Option) { OptionMembers = None,Nil,B; OptionCaptionML = ENU = ',,B cap'; }
        field(167; NENS; Option) { OptionMembers = None,Nil,B; OptionCaptionML = ENU = ', ,B cap'; }
        field(170; NSEE; Option) { OptionMembers = None,"",B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(171; NSES; Option) { OptionMembers = None,"",B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(172; NSEC; Option) { OptionMembers = None,"",B; OptionCaptionML = ENU = ' ,Blank1,B cap'; }
        field(173; NSSE; Option) { OptionMembers = None," ",B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(174; NSSS; Option) { OptionMembers = None," ",B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(175; NSSC; Option) { OptionMembers = None," ",B; OptionCaptionML = ENU = ' ,Blank1,B cap'; }
        field(176; NSNE; Option) { OptionMembers = None,Nil,B; OptionCaptionML = ENU = ' ,,B cap'; }
        field(177; NSNS; Option) { OptionMembers = None,Nil,B; OptionCaptionML = ENU = ' , ,B cap'; }
        field(200; EEEEEE; Option) { OptionMembers = ,,,B; OptionCaptionML = ENU = ',,,B cap'; }
        field(201; ECECEC; Option) { OptionMembers = ,,,B; OptionCaptionML = ENU = 'Blank0,Blank1,Blank2,B cap'; }
        field(202; NENENE; Option) { OptionMembers = None,Nil,Nada,B; OptionCaptionML = ENU = ',,,B cap'; }
        field(203; NSNSNS; Option) { OptionMembers = None,Nil,Nada,B; OptionCaptionML = ENU = ' , , ,B cap'; }
        field(204; ECNENS; Option) { OptionMembers = "",None,Nil,B; OptionCaptionML = ENU = 'Blank0,, ,B cap'; }
        field(205; SCECES; Option) { OptionMembers = " ",,,B; OptionCaptionML = ENU = 'Blank0,Blank1, ,B cap'; }
        field(206; SCNEEC; Option) { OptionMembers = " ",None,"",B; OptionCaptionML = ENU = 'Blank0,,Blank2,B cap'; }
        field(207; EEAEE; Option) { OptionMembers = ,A,; OptionCaptionML = ENU = ',A cap,'; }
        field(208; ECAEC; Option) { OptionMembers = ,A,; OptionCaptionML = ENU = 'Blank0,A cap,Blank2'; }
        field(209; NEANE; Option) { OptionMembers = None,A,Nil; OptionCaptionML = ENU = ',A cap,'; }
        field(210; NSANS; Option) { OptionMembers = None,A,Nil; OptionCaptionML = ENU = ' ,A cap, '; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// Option fields whose OptionCaption repeats the member names: one to twelve members, and names with digits, blanks, marks and letters outside ASCII.
// BC gives: a text that is a member name names that member, also when it is a number; any other integer from 0 to 2147483647 is stored as it is, however
// many members the field has; a negative or a larger number is rejected.
// local object: the names and captions of its option members are under test
table 95923 "LT OBC Number Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(300; One; Option) { OptionMembers = "Red"; OptionCaption = 'Red'; }
        field(301; Two; Option) { OptionMembers = "Red","Green"; OptionCaption = 'Red,Green'; }
        field(302; Three; Option) { OptionMembers = "Red","Green","Blue"; OptionCaption = 'Red,Green,Blue'; }
        field(303; Four; Option) { OptionMembers = "Red","Green","Blue","Gray"; OptionCaption = 'Red,Green,Blue,Gray'; }
        field(304; Five; Option) { OptionMembers = "Red","Green","Blue","Gray","Black"; OptionCaption = 'Red,Green,Blue,Gray,Black'; }
        field(305; Twelve; Option) { OptionMembers = "Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"; OptionCaption = 'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec'; }
        field(310; Digit; Option) { OptionMembers = "A1","B2"; OptionCaption = 'A1,B2'; }
        field(311; Words; Option) { OptionMembers = "Credit Memo","Sales Order"; OptionCaption = 'Credit Memo,Sales Order'; }
        field(312; Marks; Option) { OptionMembers = "Re-Open","On_Hold","G/L"; OptionCaption = 'Re-Open,On_Hold,G/L'; }
        field(313; Lead; Option) { OptionMembers = " ","Invoice","Order"; OptionCaption = ' ,Invoice,Order'; }
        field(314; Umlaut; Option) { OptionMembers = "Größe","Stück"; OptionCaption = 'Größe,Stück'; }
        field(315; Numbers; Option) { OptionMembers = "1","2"; OptionCaption = '1,2'; }
        field(316; Numbers57; Option) { OptionMembers = "5","7"; OptionCaption = '5,7'; }
        field(317; DigitFirst; Option) { OptionMembers = "1st","2nd"; OptionCaption = '1st,2nd'; }
        field(318; EmptyFirst; Option) { OptionMembers = "","A","B"; OptionCaption = ',A,B'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}
