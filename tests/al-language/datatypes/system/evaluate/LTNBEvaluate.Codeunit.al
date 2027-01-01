// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97273-97278 (LT NB ...)
// Probe: from al-runner issue 6924 (waldo, test ParseMetaTagChangeType): the first member of an enum is NAMED (None) and its caption is blank, not named " " (that shape is pinned in
//   EvalLanguageBoolean.al, WA_BlankEnum1/2/3). The test writes Format(member) into a JSON text and reads it back with Evaluate under another GlobalLanguage, and Evaluate accepts
//   the text on BC. Four shapes, each under GlobalLanguage 1034, 2067 and 1033: an Enum with value(0; None) { Caption = ' '; }, one with CaptionML = ENU = ' ', ESP = ' ', NLB = ' ',
//   one with value(0; None) { Caption = ''; }, and an Option field with OptionMembers = None,First,Second and OptionCaption = ' ,First cap,Second cap'. For each: Format of the
//   first member (and with format 9 and 2), a JSON text round trip of it, and Evaluate of that text, of an empty text, one and two blanks, the member name, the captions and the
//   ordinal. The start value is Second, so a value that is kept shows.
// Facts: see the Expect lines (measured by the corpus CI matrix).
// BC versions: 27+ (tested by the corpus CI matrix)

enum 97273 "LT NB Caption Space Enum"
{
    Extensible = true;

    value(0; None) { Caption = ' '; }
    value(1; First) { Caption = 'First cap'; }
    value(2; Second) { Caption = 'Second cap'; }
}

enum 97274 "LT NB CaptionML Space Enum"
{
    Extensible = true;

    value(0; None) { CaptionML = ENU = ' ', ESP = ' ', NLB = ' '; }
    value(1; First) { CaptionML = ENU = 'First cap', ESP = 'Primero', NLB = 'Eerste BE'; }
    value(2; Second) { CaptionML = ENU = 'Second cap', ESP = 'Segundo', NLB = 'Tweede BE'; }
}

enum 97275 "LT NB Caption Empty Enum"
{
    Extensible = true;

    value(0; None) { Caption = ''; }
    value(1; First) { Caption = 'First cap'; }
    value(2; Second) { Caption = 'Second cap'; }
}

table 97276 "LT NB Option Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option)
        {
            OptionMembers = None,First,Second;
            OptionCaption = ' ,First cap,Second cap';
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 97277 "LT NB Evaluate"
{
    Subtype = Test;

    local procedure Words(Blank: Text): List of [Text]
    var
        WordList: List of [Text];
    begin
        WordList.Add(Blank);
        WordList.AddRange('', ' ', '  ', 'None', 'none', 'First', 'Primero', 'First cap', 'Eerste BE', '0');
        exit(WordList);
    end;

    local procedure Roundtrip(Text: Text): Text
    var
        Obj: JsonObject;
        Tok: JsonToken;
    begin
        Obj.Add('Type', Text);
        Obj.Get('Type', Tok);
        exit(Tok.AsValue().AsText());
    end;

    local procedure NB_Space(var Observer: Codeunit "Probe Observer"; Lang: Integer)
    var
        E: Enum "LT NB Caption Space Enum";
        Blank: Enum "LT NB Caption Space Enum";
        Word: Text;
        Ok: Boolean;
    begin
        GlobalLanguage(Lang);
        Observer.Observe('Format blank', '[' + Format(Blank) + ']');
        Observer.Observe('Format blank 0 9', '[' + Format(Blank, 0, 9) + ']');
        Observer.Observe('Format blank 0 2', '[' + Format(Blank, 0, 2) + ']');
        foreach Word in Words(Roundtrip(Format(Blank))) do begin
            E := E::Second;
            ClearLastError();
            Ok := Evaluate(E, Word);
            if Ok then
                Observer.Observe('Evaluate [' + Word + ']', 'ok|' + Format(E, 0, 2) + '|[' + Format(E) + ']')
            else begin
                Observer.Observe('Evaluate [' + Word + ']', 'rejected|' + Format(E, 0, 2));
                Observer.ObserveError('Evaluate [' + Word + ']');
            end;
        end;
        E := E::Second;
        Ok := Evaluate(E, Format(Blank), 9);
        Observer.Observe('Evaluate format 9 of blank', Format(Ok) + '|' + Format(E, 0, 2));
        E := E::Second;
        Evaluate(E, Roundtrip(Format(Blank)));
        Observer.Observe('Evaluate statement of the round trip', Format(E, 0, 2));
        GlobalLanguage(1033);
    end;

    local procedure NB_CaptionML(var Observer: Codeunit "Probe Observer"; Lang: Integer)
    var
        E: Enum "LT NB CaptionML Space Enum";
        Blank: Enum "LT NB CaptionML Space Enum";
        Word: Text;
        Ok: Boolean;
    begin
        GlobalLanguage(Lang);
        Observer.Observe('Format blank', '[' + Format(Blank) + ']');
        Observer.Observe('Format blank 0 9', '[' + Format(Blank, 0, 9) + ']');
        Observer.Observe('Format blank 0 2', '[' + Format(Blank, 0, 2) + ']');
        foreach Word in Words(Roundtrip(Format(Blank))) do begin
            E := E::Second;
            ClearLastError();
            Ok := Evaluate(E, Word);
            if Ok then
                Observer.Observe('Evaluate [' + Word + ']', 'ok|' + Format(E, 0, 2) + '|[' + Format(E) + ']')
            else begin
                Observer.Observe('Evaluate [' + Word + ']', 'rejected|' + Format(E, 0, 2));
                Observer.ObserveError('Evaluate [' + Word + ']');
            end;
        end;
        E := E::Second;
        Ok := Evaluate(E, Format(Blank), 9);
        Observer.Observe('Evaluate format 9 of blank', Format(Ok) + '|' + Format(E, 0, 2));
        E := E::Second;
        Evaluate(E, Roundtrip(Format(Blank)));
        Observer.Observe('Evaluate statement of the round trip', Format(E, 0, 2));
        GlobalLanguage(1033);
    end;

    local procedure NB_Empty(var Observer: Codeunit "Probe Observer"; Lang: Integer)
    var
        E: Enum "LT NB Caption Empty Enum";
        Blank: Enum "LT NB Caption Empty Enum";
        Word: Text;
        Ok: Boolean;
    begin
        GlobalLanguage(Lang);
        Observer.Observe('Format blank', '[' + Format(Blank) + ']');
        Observer.Observe('Format blank 0 9', '[' + Format(Blank, 0, 9) + ']');
        Observer.Observe('Format blank 0 2', '[' + Format(Blank, 0, 2) + ']');
        foreach Word in Words(Roundtrip(Format(Blank))) do begin
            E := E::Second;
            ClearLastError();
            Ok := Evaluate(E, Word);
            if Ok then
                Observer.Observe('Evaluate [' + Word + ']', 'ok|' + Format(E, 0, 2) + '|[' + Format(E) + ']')
            else begin
                Observer.Observe('Evaluate [' + Word + ']', 'rejected|' + Format(E, 0, 2));
                Observer.ObserveError('Evaluate [' + Word + ']');
            end;
        end;
        E := E::Second;
        Ok := Evaluate(E, Format(Blank), 9);
        Observer.Observe('Evaluate format 9 of blank', Format(Ok) + '|' + Format(E, 0, 2));
        GlobalLanguage(1033);
    end;

    local procedure NB_Option(var Observer: Codeunit "Probe Observer"; Lang: Integer)
    var
        Row: Record "LT NB Option Row" temporary;
        Blank: Record "LT NB Option Row" temporary;
        Word: Text;
        Ok: Boolean;
    begin
        GlobalLanguage(Lang);
        Observer.Observe('Format blank', '[' + Format(Blank.Kind) + ']');
        Observer.Observe('Format blank 0 9', '[' + Format(Blank.Kind, 0, 9) + ']');
        Observer.Observe('Format blank 0 2', '[' + Format(Blank.Kind, 0, 2) + ']');
        foreach Word in Words(Roundtrip(Format(Blank.Kind))) do begin
            Row.Kind := Row.Kind::Second;
            ClearLastError();
            Ok := Evaluate(Row.Kind, Word);
            if Ok then
                Observer.Observe('Evaluate [' + Word + ']', 'ok|' + Format(Row.Kind, 0, 2) + '|[' + Format(Row.Kind) + ']')
            else begin
                Observer.Observe('Evaluate [' + Word + ']', 'rejected|' + Format(Row.Kind, 0, 2));
                Observer.ObserveError('Evaluate [' + Word + ']');
            end;
        end;
        Row.Kind := Row.Kind::Second;
        Ok := Evaluate(Row.Kind, Format(Blank.Kind), 9);
        Observer.Observe('Evaluate format 9 of blank', Format(Ok) + '|' + Format(Row.Kind, 0, 2));
        GlobalLanguage(1033);
    end;

    [Test]
    procedure NB_Space_ES_1034()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Space(Observer, 1034);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Sí|0');
        Observer.Expect('Evaluate statement of the round trip', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Space_NLB_2067()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Space(Observer, 2067);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Ja|0');
        Observer.Expect('Evaluate statement of the round trip', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Space_ENU_1033()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Space(Observer, 1033);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Yes|0');
        Observer.Expect('Evaluate statement of the round trip', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_CaptionML_ES_1034()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_CaptionML(Observer, 1034);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[Primero]');
        Observer.Expect('Evaluate [Primero]', 'ok|1|[Primero]');
        Observer.Expect('Evaluate [First cap]', 'rejected|2');
        Observer.Expect('Evaluate [First cap]|text', '');
        Observer.Expect('Evaluate [First cap]|code', '');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Sí|0');
        Observer.Expect('Evaluate statement of the round trip', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_CaptionML_NLB_2067()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_CaptionML(Observer, 2067);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[Eerste BE]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'rejected|2');
        Observer.Expect('Evaluate [First cap]|text', '');
        Observer.Expect('Evaluate [First cap]|code', '');
        Observer.Expect('Evaluate [Eerste BE]', 'ok|1|[Eerste BE]');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Ja|0');
        Observer.Expect('Evaluate statement of the round trip', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_CaptionML_ENU_1033()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_CaptionML(Observer, 1033);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Yes|0');
        Observer.Expect('Evaluate statement of the round trip', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Empty_ES_1034()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Empty(Observer, 1034);
        Observer.Expect('Format blank', '[0]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [0]', 'ok|0|[0]');
        Observer.Expect('Evaluate []', 'ok|0|[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[0]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[0]');
        Observer.Expect('Evaluate [None]', 'ok|0|[0]');
        Observer.Expect('Evaluate [none]', 'ok|0|[0]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[0]');
        Observer.Expect('Evaluate format 9 of blank', 'Sí|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Empty_NLB_2067()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Empty(Observer, 2067);
        Observer.Expect('Format blank', '[0]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [0]', 'ok|0|[0]');
        Observer.Expect('Evaluate []', 'ok|0|[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[0]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[0]');
        Observer.Expect('Evaluate [None]', 'ok|0|[0]');
        Observer.Expect('Evaluate [none]', 'ok|0|[0]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[0]');
        Observer.Expect('Evaluate format 9 of blank', 'Ja|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Empty_ENU_1033()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Empty(Observer, 1033);
        Observer.Expect('Format blank', '[0]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [0]', 'ok|0|[0]');
        Observer.Expect('Evaluate []', 'ok|0|[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[0]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[0]');
        Observer.Expect('Evaluate [None]', 'ok|0|[0]');
        Observer.Expect('Evaluate [none]', 'ok|0|[0]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[0]');
        Observer.Expect('Evaluate format 9 of blank', 'Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Option_ES_1034()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Option(Observer, 1034);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Sí|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Option_NLB_2067()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Option(Observer, 2067);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Ja|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_Option_ENU_1033()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NB_Option(Observer, 1033);
        Observer.Expect('Format blank', '[ ]');
        Observer.Expect('Format blank 0 9', '[0]');
        Observer.Expect('Format blank 0 2', '[0]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate []', 'ok|0|[ ]');
        Observer.Expect('Evaluate [ ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [  ]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [None]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [none]', 'ok|0|[ ]');
        Observer.Expect('Evaluate [First]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Primero]', 'rejected|2');
        Observer.Expect('Evaluate [Primero]|text', '');
        Observer.Expect('Evaluate [Primero]|code', '');
        Observer.Expect('Evaluate [First cap]', 'ok|1|[First cap]');
        Observer.Expect('Evaluate [Eerste BE]', 'rejected|2');
        Observer.Expect('Evaluate [Eerste BE]|text', '');
        Observer.Expect('Evaluate [Eerste BE]|code', '');
        Observer.Expect('Evaluate [0]', 'ok|0|[ ]');
        Observer.Expect('Evaluate format 9 of blank', 'Yes|0');
        Observer.Verify();
    end;

    // ---- Evaluate of a blank text by kind of target ----
    // Area: Evaluate of a blank text into an Enum that has a named member with a blank Caption, for each kind of target: a variable, a parameter, a named return value, an
    //   array element and a record field. The tests above use a local variable; "LT OBC Evaluate" has an Enum field, but not ' ' with the result unused.
    // Matrix: target (10 kinds) x Enum (Caption ' ' on the first member, '' on the first member, ' ' on a middle member) x text ('', ' ', two blanks, a TAB) x result used or unused.
    // From al-runner issue 6924: a partner suite evaluates the text ' ' with the result unused into a field and into a named return value.
    // The start value is the last member, so a kept value shows. GlobalLanguage is 1033.

    local procedure SpaceFirstValueParameterUsed(E: Enum "LT NB Caption Space Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceFirstVarParameterUsed(var E: Enum "LT NB Caption Space Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceFirstReturnUsed(Word: Text; var Ok: Boolean) E: Enum "LT NB Caption Space Enum"
    begin
        E := E::Second;
        Ok := Evaluate(E, Word);
    end;

    local procedure SpaceFirstVarRecordUsed(var Row: Record "LT NB Enum Target Row"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(Row.SpaceFirst, Word);
        Ord := Row.SpaceFirst.AsInteger();
    end;

    local procedure SpaceFirstUsed(Target: Text; Word: Text; var Ord: Integer) Ok: Boolean
    var
        Row: Record "LT NB Enum Target Row" temporary;
        E: Enum "LT NB Caption Space Enum";
        Arr: array[2] of Enum "LT NB Caption Space Enum";
    begin
        case Target of
            'LocalVariable':
                begin
                    E := "LT NB Caption Space Enum"::Second;
                    Ok := Evaluate(E, Word);
                    Ord := E.AsInteger();
                end;
            'GlobalVariable':
                begin
                    GlobalSpaceFirst := "LT NB Caption Space Enum"::Second;
                    Ok := Evaluate(GlobalSpaceFirst, Word);
                    Ord := GlobalSpaceFirst.AsInteger();
                end;
            'ValueParameter':
                begin
                    E := E::Second;
                    Ok := SpaceFirstValueParameterUsed(E, Word, Ord);
                end;
            'VarParameter':
                begin
                    E := E::Second;
                    Ok := SpaceFirstVarParameterUsed(E, Word, Ord);
                    Ord := E.AsInteger();
                end;
            'NamedReturnValue':
                begin
                    Ord := SpaceFirstReturnUsed(Word, Ok).AsInteger();
                end;
            'ArrayElement':
                begin
                    Arr[2] := "LT NB Caption Space Enum"::Second;
                    Ok := Evaluate(Arr[2], Word);
                    Ord := Arr[2].AsInteger();
                end;
            'LocalRecordField':
                begin
                    Row.SpaceFirst := "LT NB Caption Space Enum"::Second;
                    Ok := Evaluate(Row.SpaceFirst, Word);
                    Ord := Row.SpaceFirst.AsInteger();
                end;
            'GlobalRecordField':
                begin
                    GlobalRow.SpaceFirst := "LT NB Caption Space Enum"::Second;
                    Ok := Evaluate(GlobalRow.SpaceFirst, Word);
                    Ord := GlobalRow.SpaceFirst.AsInteger();
                end;
            'VarRecordParameterField':
                begin
                    Row.SpaceFirst := Row.SpaceFirst::Second;
                    Ok := SpaceFirstVarRecordUsed(Row, Word, Ord);
                end;
            'OwnFieldInTable':
                begin
                    Row.SpaceFirst := Row.SpaceFirst::Second;
                    Ok := Row.EvaluateSpaceFirstUsed(Word);
                    Ord := Row.SpaceFirst.AsInteger();
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    local procedure SpaceFirstValueParameterStatement(E: Enum "LT NB Caption Space Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceFirstVarParameterStatement(var E: Enum "LT NB Caption Space Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceFirstReturnStatement(Word: Text; var Ok: Boolean) E: Enum "LT NB Caption Space Enum"
    begin
        E := E::Second;
        Evaluate(E, Word);
    end;

    local procedure SpaceFirstVarRecordStatement(var Row: Record "LT NB Enum Target Row"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(Row.SpaceFirst, Word);
        Ord := Row.SpaceFirst.AsInteger();
    end;

    [TryFunction]
    local procedure SpaceFirstStatement(Target: Text; Word: Text; var Ord: Integer)
    var
        Row: Record "LT NB Enum Target Row" temporary;
        E: Enum "LT NB Caption Space Enum";
        Arr: array[2] of Enum "LT NB Caption Space Enum";
        Unused: Boolean;
    begin
        case Target of
            'LocalVariable':
                begin
                    E := "LT NB Caption Space Enum"::Second;
                    Evaluate(E, Word);
                    Ord := E.AsInteger();
                end;
            'GlobalVariable':
                begin
                    GlobalSpaceFirst := "LT NB Caption Space Enum"::Second;
                    Evaluate(GlobalSpaceFirst, Word);
                    Ord := GlobalSpaceFirst.AsInteger();
                end;
            'ValueParameter':
                begin
                    E := E::Second;
                    SpaceFirstValueParameterStatement(E, Word, Ord);
                end;
            'VarParameter':
                begin
                    E := E::Second;
                    SpaceFirstVarParameterStatement(E, Word, Ord);
                    Ord := E.AsInteger();
                end;
            'NamedReturnValue':
                begin
                    Ord := SpaceFirstReturnStatement(Word, Unused).AsInteger();
                end;
            'ArrayElement':
                begin
                    Arr[2] := "LT NB Caption Space Enum"::Second;
                    Evaluate(Arr[2], Word);
                    Ord := Arr[2].AsInteger();
                end;
            'LocalRecordField':
                begin
                    Row.SpaceFirst := "LT NB Caption Space Enum"::Second;
                    Evaluate(Row.SpaceFirst, Word);
                    Ord := Row.SpaceFirst.AsInteger();
                end;
            'GlobalRecordField':
                begin
                    GlobalRow.SpaceFirst := "LT NB Caption Space Enum"::Second;
                    Evaluate(GlobalRow.SpaceFirst, Word);
                    Ord := GlobalRow.SpaceFirst.AsInteger();
                end;
            'VarRecordParameterField':
                begin
                    Row.SpaceFirst := Row.SpaceFirst::Second;
                    SpaceFirstVarRecordStatement(Row, Word, Ord);
                end;
            'OwnFieldInTable':
                begin
                    Row.SpaceFirst := Row.SpaceFirst::Second;
                    Row.EvaluateSpaceFirstStatement(Word);
                    Ord := Row.SpaceFirst.AsInteger();
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    local procedure ObserveSpaceFirst(var Observer: Codeunit "Probe Observer"; Target: Text)
    var
        Names: List of [Text];
        Words: List of [Text];
        Tab: Text[1];
        Ord: Integer;
        i: Integer;
    begin
        GlobalLanguage(1033);
        Tab[1] := 9;
        Names.AddRange('empty', 'space', 'two spaces', 'tab');
        Words.AddRange('', ' ', '  ', Tab);
        for i := 1 to Words.Count() do begin
            Ord := -1;
            if SpaceFirstUsed(Target, Words.Get(i), Ord) then
                Observer.Observe(Names.Get(i), 'ok|' + Format(Ord))
            else
                Observer.Observe(Names.Get(i), 'rejected|' + Format(Ord));
            Ord := -1;
            ClearLastError();
            if SpaceFirstStatement(Target, Words.Get(i), Ord) then
                Observer.Observe('statement ' + Names.Get(i), 'no error|' + Format(Ord))
            else
                Observer.ObserveError('statement ' + Names.Get(i));
        end;
    end;

    local procedure EmptyFirstValueParameterUsed(E: Enum "LT NB Caption Empty Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure EmptyFirstVarParameterUsed(var E: Enum "LT NB Caption Empty Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure EmptyFirstReturnUsed(Word: Text; var Ok: Boolean) E: Enum "LT NB Caption Empty Enum"
    begin
        E := E::Second;
        Ok := Evaluate(E, Word);
    end;

    local procedure EmptyFirstVarRecordUsed(var Row: Record "LT NB Enum Target Row"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(Row.EmptyFirst, Word);
        Ord := Row.EmptyFirst.AsInteger();
    end;

    local procedure EmptyFirstUsed(Target: Text; Word: Text; var Ord: Integer) Ok: Boolean
    var
        Row: Record "LT NB Enum Target Row" temporary;
        E: Enum "LT NB Caption Empty Enum";
        Arr: array[2] of Enum "LT NB Caption Empty Enum";
    begin
        case Target of
            'LocalVariable':
                begin
                    E := "LT NB Caption Empty Enum"::Second;
                    Ok := Evaluate(E, Word);
                    Ord := E.AsInteger();
                end;
            'GlobalVariable':
                begin
                    GlobalEmptyFirst := "LT NB Caption Empty Enum"::Second;
                    Ok := Evaluate(GlobalEmptyFirst, Word);
                    Ord := GlobalEmptyFirst.AsInteger();
                end;
            'ValueParameter':
                begin
                    E := E::Second;
                    Ok := EmptyFirstValueParameterUsed(E, Word, Ord);
                end;
            'VarParameter':
                begin
                    E := E::Second;
                    Ok := EmptyFirstVarParameterUsed(E, Word, Ord);
                    Ord := E.AsInteger();
                end;
            'NamedReturnValue':
                begin
                    Ord := EmptyFirstReturnUsed(Word, Ok).AsInteger();
                end;
            'ArrayElement':
                begin
                    Arr[2] := "LT NB Caption Empty Enum"::Second;
                    Ok := Evaluate(Arr[2], Word);
                    Ord := Arr[2].AsInteger();
                end;
            'LocalRecordField':
                begin
                    Row.EmptyFirst := "LT NB Caption Empty Enum"::Second;
                    Ok := Evaluate(Row.EmptyFirst, Word);
                    Ord := Row.EmptyFirst.AsInteger();
                end;
            'GlobalRecordField':
                begin
                    GlobalRow.EmptyFirst := "LT NB Caption Empty Enum"::Second;
                    Ok := Evaluate(GlobalRow.EmptyFirst, Word);
                    Ord := GlobalRow.EmptyFirst.AsInteger();
                end;
            'VarRecordParameterField':
                begin
                    Row.EmptyFirst := Row.EmptyFirst::Second;
                    Ok := EmptyFirstVarRecordUsed(Row, Word, Ord);
                end;
            'OwnFieldInTable':
                begin
                    Row.EmptyFirst := Row.EmptyFirst::Second;
                    Ok := Row.EvaluateEmptyFirstUsed(Word);
                    Ord := Row.EmptyFirst.AsInteger();
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    local procedure EmptyFirstValueParameterStatement(E: Enum "LT NB Caption Empty Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure EmptyFirstVarParameterStatement(var E: Enum "LT NB Caption Empty Enum"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure EmptyFirstReturnStatement(Word: Text; var Ok: Boolean) E: Enum "LT NB Caption Empty Enum"
    begin
        E := E::Second;
        Evaluate(E, Word);
    end;

    local procedure EmptyFirstVarRecordStatement(var Row: Record "LT NB Enum Target Row"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(Row.EmptyFirst, Word);
        Ord := Row.EmptyFirst.AsInteger();
    end;

    [TryFunction]
    local procedure EmptyFirstStatement(Target: Text; Word: Text; var Ord: Integer)
    var
        Row: Record "LT NB Enum Target Row" temporary;
        E: Enum "LT NB Caption Empty Enum";
        Arr: array[2] of Enum "LT NB Caption Empty Enum";
        Unused: Boolean;
    begin
        case Target of
            'LocalVariable':
                begin
                    E := "LT NB Caption Empty Enum"::Second;
                    Evaluate(E, Word);
                    Ord := E.AsInteger();
                end;
            'GlobalVariable':
                begin
                    GlobalEmptyFirst := "LT NB Caption Empty Enum"::Second;
                    Evaluate(GlobalEmptyFirst, Word);
                    Ord := GlobalEmptyFirst.AsInteger();
                end;
            'ValueParameter':
                begin
                    E := E::Second;
                    EmptyFirstValueParameterStatement(E, Word, Ord);
                end;
            'VarParameter':
                begin
                    E := E::Second;
                    EmptyFirstVarParameterStatement(E, Word, Ord);
                    Ord := E.AsInteger();
                end;
            'NamedReturnValue':
                begin
                    Ord := EmptyFirstReturnStatement(Word, Unused).AsInteger();
                end;
            'ArrayElement':
                begin
                    Arr[2] := "LT NB Caption Empty Enum"::Second;
                    Evaluate(Arr[2], Word);
                    Ord := Arr[2].AsInteger();
                end;
            'LocalRecordField':
                begin
                    Row.EmptyFirst := "LT NB Caption Empty Enum"::Second;
                    Evaluate(Row.EmptyFirst, Word);
                    Ord := Row.EmptyFirst.AsInteger();
                end;
            'GlobalRecordField':
                begin
                    GlobalRow.EmptyFirst := "LT NB Caption Empty Enum"::Second;
                    Evaluate(GlobalRow.EmptyFirst, Word);
                    Ord := GlobalRow.EmptyFirst.AsInteger();
                end;
            'VarRecordParameterField':
                begin
                    Row.EmptyFirst := Row.EmptyFirst::Second;
                    EmptyFirstVarRecordStatement(Row, Word, Ord);
                end;
            'OwnFieldInTable':
                begin
                    Row.EmptyFirst := Row.EmptyFirst::Second;
                    Row.EvaluateEmptyFirstStatement(Word);
                    Ord := Row.EmptyFirst.AsInteger();
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    local procedure ObserveEmptyFirst(var Observer: Codeunit "Probe Observer"; Target: Text)
    var
        Names: List of [Text];
        Words: List of [Text];
        Tab: Text[1];
        Ord: Integer;
        i: Integer;
    begin
        GlobalLanguage(1033);
        Tab[1] := 9;
        Names.AddRange('empty', 'space', 'two spaces', 'tab');
        Words.AddRange('', ' ', '  ', Tab);
        for i := 1 to Words.Count() do begin
            Ord := -1;
            if EmptyFirstUsed(Target, Words.Get(i), Ord) then
                Observer.Observe(Names.Get(i), 'ok|' + Format(Ord))
            else
                Observer.Observe(Names.Get(i), 'rejected|' + Format(Ord));
            Ord := -1;
            ClearLastError();
            if EmptyFirstStatement(Target, Words.Get(i), Ord) then
                Observer.Observe('statement ' + Names.Get(i), 'no error|' + Format(Ord))
            else
                Observer.ObserveError('statement ' + Names.Get(i));
        end;
    end;

    local procedure SpaceMidValueParameterUsed(E: Enum "LT OBC Enum Space Mid"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceMidVarParameterUsed(var E: Enum "LT OBC Enum Space Mid"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceMidReturnUsed(Word: Text; var Ok: Boolean) E: Enum "LT OBC Enum Space Mid"
    begin
        E := E::Beta;
        Ok := Evaluate(E, Word);
    end;

    local procedure SpaceMidVarRecordUsed(var Row: Record "LT NB Enum Target Row"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Ok := Evaluate(Row.SpaceMid, Word);
        Ord := Row.SpaceMid.AsInteger();
    end;

    local procedure SpaceMidUsed(Target: Text; Word: Text; var Ord: Integer) Ok: Boolean
    var
        Row: Record "LT NB Enum Target Row" temporary;
        E: Enum "LT OBC Enum Space Mid";
        Arr: array[2] of Enum "LT OBC Enum Space Mid";
    begin
        case Target of
            'LocalVariable':
                begin
                    E := "LT OBC Enum Space Mid"::Beta;
                    Ok := Evaluate(E, Word);
                    Ord := E.AsInteger();
                end;
            'GlobalVariable':
                begin
                    GlobalSpaceMid := "LT OBC Enum Space Mid"::Beta;
                    Ok := Evaluate(GlobalSpaceMid, Word);
                    Ord := GlobalSpaceMid.AsInteger();
                end;
            'ValueParameter':
                begin
                    E := E::Beta;
                    Ok := SpaceMidValueParameterUsed(E, Word, Ord);
                end;
            'VarParameter':
                begin
                    E := E::Beta;
                    Ok := SpaceMidVarParameterUsed(E, Word, Ord);
                    Ord := E.AsInteger();
                end;
            'NamedReturnValue':
                begin
                    Ord := SpaceMidReturnUsed(Word, Ok).AsInteger();
                end;
            'ArrayElement':
                begin
                    Arr[2] := "LT OBC Enum Space Mid"::Beta;
                    Ok := Evaluate(Arr[2], Word);
                    Ord := Arr[2].AsInteger();
                end;
            'LocalRecordField':
                begin
                    Row.SpaceMid := "LT OBC Enum Space Mid"::Beta;
                    Ok := Evaluate(Row.SpaceMid, Word);
                    Ord := Row.SpaceMid.AsInteger();
                end;
            'GlobalRecordField':
                begin
                    GlobalRow.SpaceMid := "LT OBC Enum Space Mid"::Beta;
                    Ok := Evaluate(GlobalRow.SpaceMid, Word);
                    Ord := GlobalRow.SpaceMid.AsInteger();
                end;
            'VarRecordParameterField':
                begin
                    Row.SpaceMid := Row.SpaceMid::Beta;
                    Ok := SpaceMidVarRecordUsed(Row, Word, Ord);
                end;
            'OwnFieldInTable':
                begin
                    Row.SpaceMid := Row.SpaceMid::Beta;
                    Ok := Row.EvaluateSpaceMidUsed(Word);
                    Ord := Row.SpaceMid.AsInteger();
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    local procedure SpaceMidValueParameterStatement(E: Enum "LT OBC Enum Space Mid"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceMidVarParameterStatement(var E: Enum "LT OBC Enum Space Mid"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(E, Word);
        Ord := E.AsInteger();
    end;

    local procedure SpaceMidReturnStatement(Word: Text; var Ok: Boolean) E: Enum "LT OBC Enum Space Mid"
    begin
        E := E::Beta;
        Evaluate(E, Word);
    end;

    local procedure SpaceMidVarRecordStatement(var Row: Record "LT NB Enum Target Row"; Word: Text; var Ord: Integer) Ok: Boolean
    begin
        Evaluate(Row.SpaceMid, Word);
        Ord := Row.SpaceMid.AsInteger();
    end;

    [TryFunction]
    local procedure SpaceMidStatement(Target: Text; Word: Text; var Ord: Integer)
    var
        Row: Record "LT NB Enum Target Row" temporary;
        E: Enum "LT OBC Enum Space Mid";
        Arr: array[2] of Enum "LT OBC Enum Space Mid";
        Unused: Boolean;
    begin
        case Target of
            'LocalVariable':
                begin
                    E := "LT OBC Enum Space Mid"::Beta;
                    Evaluate(E, Word);
                    Ord := E.AsInteger();
                end;
            'GlobalVariable':
                begin
                    GlobalSpaceMid := "LT OBC Enum Space Mid"::Beta;
                    Evaluate(GlobalSpaceMid, Word);
                    Ord := GlobalSpaceMid.AsInteger();
                end;
            'ValueParameter':
                begin
                    E := E::Beta;
                    SpaceMidValueParameterStatement(E, Word, Ord);
                end;
            'VarParameter':
                begin
                    E := E::Beta;
                    SpaceMidVarParameterStatement(E, Word, Ord);
                    Ord := E.AsInteger();
                end;
            'NamedReturnValue':
                begin
                    Ord := SpaceMidReturnStatement(Word, Unused).AsInteger();
                end;
            'ArrayElement':
                begin
                    Arr[2] := "LT OBC Enum Space Mid"::Beta;
                    Evaluate(Arr[2], Word);
                    Ord := Arr[2].AsInteger();
                end;
            'LocalRecordField':
                begin
                    Row.SpaceMid := "LT OBC Enum Space Mid"::Beta;
                    Evaluate(Row.SpaceMid, Word);
                    Ord := Row.SpaceMid.AsInteger();
                end;
            'GlobalRecordField':
                begin
                    GlobalRow.SpaceMid := "LT OBC Enum Space Mid"::Beta;
                    Evaluate(GlobalRow.SpaceMid, Word);
                    Ord := GlobalRow.SpaceMid.AsInteger();
                end;
            'VarRecordParameterField':
                begin
                    Row.SpaceMid := Row.SpaceMid::Beta;
                    SpaceMidVarRecordStatement(Row, Word, Ord);
                end;
            'OwnFieldInTable':
                begin
                    Row.SpaceMid := Row.SpaceMid::Beta;
                    Row.EvaluateSpaceMidStatement(Word);
                    Ord := Row.SpaceMid.AsInteger();
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    local procedure ObserveSpaceMid(var Observer: Codeunit "Probe Observer"; Target: Text)
    var
        Names: List of [Text];
        Words: List of [Text];
        Tab: Text[1];
        Ord: Integer;
        i: Integer;
    begin
        GlobalLanguage(1033);
        Tab[1] := 9;
        Names.AddRange('empty', 'space', 'two spaces', 'tab');
        Words.AddRange('', ' ', '  ', Tab);
        for i := 1 to Words.Count() do begin
            Ord := -1;
            if SpaceMidUsed(Target, Words.Get(i), Ord) then
                Observer.Observe(Names.Get(i), 'ok|' + Format(Ord))
            else
                Observer.Observe(Names.Get(i), 'rejected|' + Format(Ord));
            Ord := -1;
            ClearLastError();
            if SpaceMidStatement(Target, Words.Get(i), Ord) then
                Observer.Observe('statement ' + Names.Get(i), 'no error|' + Format(Ord))
            else
                Observer.ObserveError('statement ' + Names.Get(i));
        end;
    end;

    [Test]
    procedure NB_BlankInto_LocalVariable_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a local variable gives the member None when the first member None has the Caption ' ', with the result used or not.
    // Control for the other targets, so the full row is repeated here: NB_Space_ENU_1033 pins the empty text, one blank and two blanks with the result used.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'LocalVariable');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_GlobalVariable_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a global variable gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'GlobalVariable');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_ValueParameter_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a parameter passed by value gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'ValueParameter');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_VarParameter_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a var parameter gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'VarParameter');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_NamedReturnValue_SpaceFirst()
    // CLAIM: Evaluate of a blank text into the named return value of the procedure gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'NamedReturnValue');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_ArrayElement_SpaceFirst()
    // CLAIM: Evaluate of a blank text into an element of an array gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'ArrayElement');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_LocalRecordField_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a field of a local record gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'LocalRecordField');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_GlobalRecordField_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a field of a global record gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'GlobalRecordField');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_VarRecordParameterField_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a field of a record passed as a var parameter gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'VarRecordParameterField');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_OwnFieldInTable_SpaceFirst()
    // CLAIM: Evaluate of a blank text into a field named without its record in a procedure of the table gives the member None when the first member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceFirst(Observer, 'OwnFieldInTable');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_LocalVariable_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a local variable gives the member None when the first member None has the Caption '', with the result used or not.
    // Control for the other targets, so the full row is repeated here: NB_Empty_ENU_1033 pins the empty text, one blank and two blanks with the result used.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'LocalVariable');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_GlobalVariable_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a global variable gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'GlobalVariable');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_ValueParameter_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a parameter passed by value gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'ValueParameter');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_VarParameter_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a var parameter gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'VarParameter');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_NamedReturnValue_EmptyFirst()
    // CLAIM: Evaluate of a blank text into the named return value of the procedure gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'NamedReturnValue');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_ArrayElement_EmptyFirst()
    // CLAIM: Evaluate of a blank text into an element of an array gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'ArrayElement');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_LocalRecordField_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a field of a local record gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'LocalRecordField');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_GlobalRecordField_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a field of a global record gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'GlobalRecordField');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_VarRecordParameterField_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a field of a record passed as a var parameter gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'VarRecordParameterField');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_OwnFieldInTable_EmptyFirst()
    // CLAIM: Evaluate of a blank text into a field named without its record in a procedure of the table gives the member None when the first member None has the Caption '', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveEmptyFirst(Observer, 'OwnFieldInTable');
        Observer.Expect('empty', 'ok|0');
        Observer.Expect('statement empty', 'no error|0');
        Observer.Expect('space', 'ok|0');
        Observer.Expect('statement space', 'no error|0');
        Observer.Expect('two spaces', 'ok|0');
        Observer.Expect('statement two spaces', 'no error|0');
        Observer.Expect('tab', 'ok|0');
        Observer.Expect('statement tab', 'no error|0');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_LocalVariable_SpaceMid()
    // CLAIM: Evaluate of a blank text into a local variable gives the member None when the middle member None has the Caption ' ', with the result used or not.
    // Control for the other targets, so the full row is repeated here: "LT OBC Evaluate".OBC_Enum_SpaceMid pins the four texts with the result used, and the empty text with the result unused.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'LocalVariable');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_GlobalVariable_SpaceMid()
    // CLAIM: Evaluate of a blank text into a global variable gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'GlobalVariable');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_ValueParameter_SpaceMid()
    // CLAIM: Evaluate of a blank text into a parameter passed by value gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'ValueParameter');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_VarParameter_SpaceMid()
    // CLAIM: Evaluate of a blank text into a var parameter gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'VarParameter');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_NamedReturnValue_SpaceMid()
    // CLAIM: Evaluate of a blank text into the named return value of the procedure gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'NamedReturnValue');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_ArrayElement_SpaceMid()
    // CLAIM: Evaluate of a blank text into an element of an array gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'ArrayElement');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_LocalRecordField_SpaceMid()
    // CLAIM: Evaluate of a blank text into a field of a local record gives the member None when the middle member None has the Caption ' ', with the result used or not.
    // Control for the other targets, so the full row is repeated here: "LT OBC Evaluate More".OBC_More_EnumFieldSpaceMid pins the four texts with the result used, and the empty text with the result unused.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'LocalRecordField');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_GlobalRecordField_SpaceMid()
    // CLAIM: Evaluate of a blank text into a field of a global record gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'GlobalRecordField');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_VarRecordParameterField_SpaceMid()
    // CLAIM: Evaluate of a blank text into a field of a record passed as a var parameter gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'VarRecordParameterField');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    [Test]
    procedure NB_BlankInto_OwnFieldInTable_SpaceMid()
    // CLAIM: Evaluate of a blank text into a field named without its record in a procedure of the table gives the member None when the middle member None has the Caption ' ', with the result used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSpaceMid(Observer, 'OwnFieldInTable');
        Observer.Expect('empty', 'ok|1');
        Observer.Expect('statement empty', 'no error|1');
        Observer.Expect('space', 'ok|1');
        Observer.Expect('statement space', 'no error|1');
        Observer.Expect('two spaces', 'ok|1');
        Observer.Expect('statement two spaces', 'no error|1');
        Observer.Expect('tab', 'ok|1');
        Observer.Expect('statement tab', 'no error|1');
        Observer.Verify();
    end;

    var
        GlobalRow: Record "LT NB Enum Target Row";
        GlobalSpaceFirst: Enum "LT NB Caption Space Enum";
        GlobalEmptyFirst: Enum "LT NB Caption Empty Enum";
        GlobalSpaceMid: Enum "LT OBC Enum Space Mid";
}

// local object: the tests need Enum fields of these Enums, and a table procedure that names its own field
table 97278 "LT NB Enum Target Row"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; SpaceFirst; Enum "LT NB Caption Space Enum") { }
        field(3; EmptyFirst; Enum "LT NB Caption Empty Enum") { }
        field(4; SpaceMid; Enum "LT OBC Enum Space Mid") { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    procedure EvaluateSpaceFirstUsed(Word: Text): Boolean
    begin
        exit(Evaluate(SpaceFirst, Word));
    end;

    procedure EvaluateSpaceFirstStatement(Word: Text)
    begin
        Evaluate(SpaceFirst, Word);
    end;

    procedure EvaluateEmptyFirstUsed(Word: Text): Boolean
    begin
        exit(Evaluate(EmptyFirst, Word));
    end;

    procedure EvaluateEmptyFirstStatement(Word: Text)
    begin
        Evaluate(EmptyFirst, Word);
    end;

    procedure EvaluateSpaceMidUsed(Word: Text): Boolean
    begin
        exit(Evaluate(SpaceMid, Word));
    end;

    procedure EvaluateSpaceMidStatement(Word: Text)
    begin
        Evaluate(SpaceMid, Word);
    end;
}
