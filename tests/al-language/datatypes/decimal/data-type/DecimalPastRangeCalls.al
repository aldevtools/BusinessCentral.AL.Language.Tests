// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/decimal/decimal-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Parent (60004), Probe Observer (69160), ALTFixtureCleanup
// Area: a Decimal variable past the range of a Decimal field, -999,999,999,999,999.99 .. 999,999,999,999,999.99, given to a call that
//   formats it or puts it into a filter: Format with a format number or a format string, StrSubstNo, Error, Message, Confirm, ToText,
//   FieldError, TestField, the filter of a Decimal field and every reader of it, a number past the range written in a filter or view text, and
//   JsonValue.AsDecimal of a text. Each cell runs with 10,000,000,000,000,000, its negative, 999,999,999,999,999.995 and the end of the range.
//   A cell ends with `range <value>` for "The value of Decimal parameter  is outside of the permitted range ...", with another error as
//   `<code>: <text>`, or with the text it read.
//   Skipped: page controls and queries (other readers than AL code on a record), a filter of an Integer, BigInteger, Text or Code field.
// BC versions: 27, 28, 29 by CI
codeunit 85378 "DEC PastRange Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Observer: Codeunit "Probe Observer";
        Seen: Text;

    local procedure Initialize()
    begin
        FixtureCleanup.Initialize();
        Clear(Observer);
        Seen := '';
    end;

    /// Runs the cell with one value and ends with the text it read, or the error it raised.
    local procedure Outcome(Name: Text; D: Decimal): Text
    var
        ErrorText: Text;
    begin
        ClearLastError();
        asserterror Error('=%1', Perform(Name, D));
        ErrorText := GetLastErrorText();
        if StrPos(ErrorText, '=') = 1 then
            exit(CopyStr(ErrorText, 2));
        if StrPos(ErrorText, 'The value of Decimal parameter  is outside of the permitted range. The current value is: ') = 1 then
            exit('range ' + CopyStr(ErrorText, 90, StrPos(ErrorText, '. The permitted range is: ') - 90));
        // Its text quotes the format string and is asserted elsewhere.
        if GetLastErrorCode() = 'InvalidFormatString' then
            exit('InvalidFormatString');
        exit(GetLastErrorCode() + ': ' + ErrorText);
    end;

    /// The cell with the four values of the area.
    local procedure Values(Name: Text; Expected: Text)
    begin
        Observer.Observe(Name, Outcome(Name, 10000000000000000.0) + ' | ' + Outcome(Name, -10000000000000000.0) + ' | ' + Outcome(Name, 999999999999999.995) + ' | ' + Outcome(Name, 999999999999999.99));
        Observer.Expect(Name, Expected);
    end;

    /// The cell with 10,000,000,000,000,000 alone.
    local procedure One(Name: Text; Expected: Text)
    begin
        Observer.Observe(Name, Outcome(Name, 10000000000000000.0));
        Observer.Expect(Name, Expected);
    end;

    /// Three values raise, the end of the range reads `Shown`.
    local procedure Raises(Name: Text; Shown: Text)
    begin
        Values(Name, 'range 10,000,000,000,000,000 | range -10,000,000,000,000,000 | range 999,999,999,999,999.995 | ' + Shown);
    end;

    local procedure TwoRows(var Row: Record "ALT Universal")
    begin
        Row."Entry No." := 1;
        Row."Decimal Field" := 5;
        Row.Insert();
        Row."Entry No." := 2;
        Row.Insert();
    end;

    local procedure Perform(Name: Text; D: Decimal): Text
    begin
        case Name of
            'string [<Integer>]',
            'string [<Sign><Integer Thousand><Decimals>]',
            'string [<Decimals>]',
            'string [<Precision,2:2><Standard Format,0>]',
            'string [<Standard Format,1>]',
            'string [<Standard Format,5>]',
            'string [<Integer,20><Filler Character,*>]',
            'string [abc]',
            'string []',
            'string in a length',
            'string of a Variant',
            'invalid string',
            'invalid string after a standard format',
            'number 5',
            'number 10',
            'number 2',
            'rounds to whole',
            'ToText',
            'ToText invariant':
                exit(FormatCell(Name, D));
            'StrSubstNo',
            'StrSubstNo field width',
            'StrSubstNo second',
            'StrSubstNo Variant',
            'StrSubstNo Label',
            'StrSubstNo not named',
            'StrSubstNo no placeholder',
            'Error',
            'Error not named',
            'FieldError',
            'TestField',
            'Message',
            'Confirm':
                exit(TextCell(Name, D));
            'GetFilter',
            'GetFilter of a placeholder',
            'GetFilter of a range',
            'GetFilters',
            'GetView',
            'FieldRef.GetFilter',
            'RecordRef.GetFilters',
            'CopyFilter',
            'set only',
            'GetRangeMin',
            'GetRangeMax',
            'text of a list',
            'text of an and',
            'text of two fields',
            'text in group 2':
                exit(FilterTextCell(Name, D));
            'Count',
            'CountApprox',
            'IsEmpty',
            'FindFirst',
            'FindLast',
            'FindSet',
            'FindSet for update',
            'Find -',
            'Find +',
            'Find =><',
            'CalcSums',
            'DeleteAll',
            'ModifyAll',
            'RecordRef.Count',
            'Copy',
            'CopyFilters',
            'Find without argument',
            'Find =',
            'Get',
            'Modify',
            'Delete',
            'filter removed',
            'Next',
            'empty table',
            'filter group 2',
            'FlowField',
            'marked only, no mark',
            'marked only, one mark',
            'value of a list',
            'value of a range',
            'value of a reversed range',
            'value of two fields',
            'value of two fields in two groups':
                exit(ReadCell(Name, D));
            'temporary Count',
            'temporary FindSet',
            'temporary DeleteAll',
            'temporary FindFirst without a row':
                exit(TemporaryCell(Name, D));
            'SetFilter plain',
            'SetFilter greater',
            'SetFilter range',
            'SetFilter list',
            'SetFilter blanks',
            'SetFilter plus',
            'SetFilter just past',
            'SetFilter in range',
            'SetFilter temporary',
            'SetFilter FieldRef',
            'SetView FILTER',
            'SetView CONST',
            'SetView in range':
                exit(LiteralCell(Name, D));
            'view 1234.5',
            'view 1000',
            'view -1234567',
            'view 999.25',
            'view and filter':
                exit(ViewCell(Name, D));
            'text past',
            'text negative',
            'text just past',
            'text groups',
            'text plus and blanks',
            'text 18 digits',
            'text 19 decimals',
            'text largest',
            'text exponent',
            'text 30 digits',
            'GetDecimal of a text':
                exit(JsonCell(Name, D));
            'German Format',
            'German GetFilter':
                exit(LanguageCell(Name, D));
        end;
    end;

    local procedure FormatCell(Name: Text; D: Decimal): Text
    var
        Any: Variant;
    begin
        case Name of
            'string [<Integer>]':
                exit(Format(D, 0, '<Integer>'));
            'string [<Sign><Integer Thousand><Decimals>]':
                exit(Format(D, 0, '<Sign><Integer Thousand><Decimals>'));
            'string [<Decimals>]':
                exit(Format(D, 0, '<Decimals>'));
            'string [<Precision,2:2><Standard Format,0>]':
                exit(Format(D, 0, '<Precision,2:2><Standard Format,0>'));
            'string [<Standard Format,1>]':
                exit(Format(D, 0, '<Standard Format,1>'));
            'string [<Standard Format,5>]':
                exit(Format(D, 0, '<Standard Format,5>'));
            'string [<Integer,20><Filler Character,*>]':
                exit(Format(D, 0, '<Integer,20><Filler Character,*>'));
            'string [abc]':
                exit(Format(D, 0, 'abc'));
            'string []':
                exit(Format(D, 0, ''));
            'string in a length':
                exit(Format(D, 30, '<Sign><Integer Thousand><Decimals>'));
            'string of a Variant':
                begin
                    Any := D;
                    exit(Format(Any, 0, '<Integer>'));
                end;
            'invalid string':
                exit(Format(D, 0, '<Foo>'));
            'invalid string after a standard format':
                exit(Format(D, 0, '<Standard Format,0><Foo>'));
            'number 5':
                exit(Format(D, 0, 5));
            'number 10':
                exit(Format(D, 0, 10));
            'number 2':
                exit(Format(D, 0, 2));
            'rounds to whole':
                exit(Format(D, 0, '<Precision,0:0><Standard Format,0>'));
            'ToText':
                exit(D.ToText());
            'ToText invariant':
                exit(D.ToText(true));
        end;
    end;

    local procedure TextCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal";
        Any: Variant;
        ValueLbl: Label 'v %1', Comment = '%1 = a number';
    begin
        case Name of
            'StrSubstNo':
                exit(StrSubstNo('%1', D));
            'StrSubstNo field width':
                exit(StrSubstNo('#1#####', D));
            'StrSubstNo second':
                exit(StrSubstNo('%1 %2', 'a', D));
            'StrSubstNo Variant':
                begin
                    Any := D;
                    exit(StrSubstNo('%1', Any));
                end;
            'StrSubstNo Label':
                exit(StrSubstNo(ValueLbl, D));
            'StrSubstNo not named':
                exit(StrSubstNo('%1', 1, D));
            'StrSubstNo no placeholder':
                exit(StrSubstNo('x', D));
            'Error':
                Error('e %1', D);
            'Error not named':
                Error('e', D);
            'FieldError':
                begin
                    Row."Decimal Field" := 5;
                    Row.FieldError("Decimal Field", StrSubstNo('%1', D));
                end;
            'TestField':
                begin
                    Row."Decimal Field" := 5;
                    Row.TestField("Decimal Field", D);
                end;
            'Message':
                begin
                    Message('m %1', D);
                    exit(Seen);
                end;
            'Confirm':
                if Confirm('c %1', true, D) then exit(Seen);
        end;
    end;

    local procedure FilterTextCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal";
        Other: Record "ALT Universal";
        Ref: RecordRef;
        Field: FieldRef;
    begin
        case Name of
            'GetFilter':
                begin
                    Row.SetRange("Decimal Field", D);
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'GetFilter of a placeholder':
                begin
                    Row.SetFilter("Decimal Field", '>%1', D);
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'GetFilter of a range':
                begin
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'GetFilters':
                begin
                    Row.SetRange("Decimal Field", D);
                    exit(Row.GetFilters());
                end;
            'GetView':
                begin
                    Row.SetFilter("Decimal Field", '<>%1', D);
                    exit(Row.GetView());
                end;
            'FieldRef.GetFilter':
                begin
                    Ref.GetTable(Row);
                    Field := Ref.Field(Row.FieldNo("Decimal Field"));
                    Field.SetRange(D);
                    exit(Field.GetFilter());
                end;
            'RecordRef.GetFilters':
                begin
                    Row.SetRange("Decimal Field", D);
                    Ref.GetTable(Row);
                    exit(Ref.GetFilters());
                end;
            'CopyFilter':
                begin
                    Row.SetRange("Decimal Field", D);
                    Row.CopyFilter("Decimal Field", Other."Decimal Field");
                    exit(Other.GetFilter("Decimal Field"));
                end;
            'set only':
                begin
                    Row.SetRange("Decimal Field", D);
                    exit(Format(Row.HasFilter()));
                end;
            'GetRangeMin':
                begin
                    Row.SetRange("Decimal Field", D);
                    exit(Format(Row.GetRangeMin("Decimal Field") = D));
                end;
            'GetRangeMax':
                begin
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.GetRangeMax("Decimal Field") >= D));
                end;
            'text of a list':
                begin
                    Row.SetFilter("Decimal Field", '5|%1|%2', D, -2 * D);
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'text of an and':
                begin
                    Row.SetFilter("Decimal Field", '<=%1&>=%2', D, -2 * D);
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'text of two fields':
                begin
                    Row.SetRange("Amount Field", D);
                    Row.SetRange("Decimal Field", -2 * D);
                    exit(Row.GetFilters());
                end;
            'text in group 2':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange("Decimal Field", D);
                    Row.FilterGroup(0);
                    exit(Row.GetFilters());
                end;
        end;
    end;

    local procedure ReadCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal";
        Other: Record "ALT Universal";
        Parent: Record "ALT Parent";
        Ref: RecordRef;
    begin
        case Name of
            'Count':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Count()));
                end;
            'CountApprox':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.CountApprox() >= 0));
                end;
            'IsEmpty':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.IsEmpty()));
                end;
            'FindFirst':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.FindFirst()));
                end;
            'FindLast':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.FindLast()));
                end;
            'FindSet':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.FindSet()));
                end;
            'FindSet for update':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.FindSet(true)));
                end;
            'Find -':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Find('-')));
                end;
            'Find +':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Find('+')));
                end;
            'Find =><':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Find('=><')));
                end;
            'CalcSums':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.CalcSums("Decimal Field");
                    exit(Format(Row."Decimal Field"));
                end;
            'DeleteAll':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.DeleteAll();
                    exit('ok');
                end;
            'ModifyAll':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.ModifyAll("Integer Field", 3);
                    exit('ok');
                end;
            'RecordRef.Count':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Ref.GetTable(Row);
                    exit(Format(Ref.Count()));
                end;
            'Copy':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Other.Copy(Row);
                    exit(Format(Other.Count()));
                end;
            'CopyFilters':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Other.CopyFilters(Row);
                    exit(Format(Other.Count()));
                end;
            'Find without argument':
                begin
                    TwoRows(Row);
                    Row.SetFilter("Decimal Field", '<>%1', D);
                    exit(Format(Row.Find()));
                end;
            'Find =':
                begin
                    TwoRows(Row);
                    Row.SetFilter("Decimal Field", '<>%1', D);
                    exit(Format(Row.Find('=')));
                end;
            'Get':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Get(1)));
                end;
            'Modify':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.Modify();
                    exit('ok');
                end;
            'Delete':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.Delete();
                    exit('ok');
                end;
            'filter removed':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.SetRange("Decimal Field");
                    exit(Format(Row.Count()));
                end;
            'Next':
                begin
                    TwoRows(Row);
                    Row.FindSet();
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Next()));
                end;
            'empty table':
                begin
                    Row.SetRange("Decimal Field", 0, D);
                    exit(Format(Row.Count()));
                end;
            'filter group 2':
                begin
                    TwoRows(Row);
                    Row.FilterGroup(2);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.FilterGroup(0);
                    exit(Format(Row.Count()));
                end;
            'FlowField':
                begin
                    Parent.SetRange("Child Amount", 0, D);
                    exit(Format(Parent.Count()));
                end;
            'marked only, no mark':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.MarkedOnly(true);
                    exit(Format(Row.Count()));
                end;
            'marked only, one mark':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", 0, D);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                    exit(Format(Row.Count()));
                end;
            'value of a list':
                begin
                    TwoRows(Row);
                    Row.SetFilter("Decimal Field", '%1|%2', D, -2 * D);
                    exit(Format(Row.Count()));
                end;
            'value of a range':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", -2 * D, D);
                    exit(Format(Row.Count()));
                end;
            'value of a reversed range':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", D, -2 * D);
                    exit(Format(Row.Count()));
                end;
            'value of two fields':
                begin
                    TwoRows(Row);
                    Row.SetRange("Amount Field", D);
                    Row.SetRange("Decimal Field", -2 * D);
                    exit(Format(Row.Count()));
                end;
            'value of two fields in two groups':
                begin
                    TwoRows(Row);
                    Row.FilterGroup(2);
                    Row.SetRange("Decimal Field", -2 * D);
                    Row.FilterGroup(0);
                    Row.SetRange("Amount Field", D);
                    exit(Format(Row.Count()));
                end;
        end;
    end;

    local procedure TemporaryCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal" temporary;
    begin
        case Name of
            'temporary Count':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", -D, D);
                    exit(Format(Row.Count()));
                end;
            'temporary FindSet':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", -D, D);
                    exit(Format(Row.FindSet()));
                end;
            'temporary DeleteAll':
                begin
                    TwoRows(Row);
                    Row.SetRange("Decimal Field", -D, D);
                    Row.DeleteAll();
                    exit('ok');
                end;
            'temporary FindFirst without a row':
                begin
                    Row.SetRange("Decimal Field", D);
                    Row.FindFirst();
                end;
        end;
    end;

    local procedure LiteralCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal";
        Temp: Record "ALT Universal" temporary;
        Ref: RecordRef;
        Field: FieldRef;
    begin
        case Name of
            'SetFilter plain':
                begin
                    Row.SetFilter("Decimal Field", '10000000000000000');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter greater':
                begin
                    Row.SetFilter("Decimal Field", '>10000000000000000');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter range':
                begin
                    Row.SetFilter("Decimal Field", '1..10000000000000000');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter list':
                begin
                    Row.SetFilter("Decimal Field", '5|10000000000000000');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter blanks':
                begin
                    Row.SetFilter("Decimal Field", ' > 10000000000000000 ');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter plus':
                begin
                    Row.SetFilter("Decimal Field", '+10000000000000000');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter just past':
                begin
                    Row.SetFilter("Decimal Field", '999999999999999.995');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter in range':
                begin
                    Row.SetFilter("Decimal Field", '999999999999999.99');
                    exit(Row.GetFilter("Decimal Field"));
                end;
            'SetFilter temporary':
                begin
                    Temp.SetFilter("Decimal Field", '10000000000000000');
                    exit('set');
                end;
            'SetFilter FieldRef':
                begin
                    Ref.GetTable(Row);
                    Field := Ref.Field(Row.FieldNo("Decimal Field"));
                    Field.SetFilter('10000000000000000');
                    exit('set');
                end;
            'SetView FILTER':
                begin
                    Row.SetView('WHERE(Decimal Field=FILTER(>10000000000000000))');
                    exit('set');
                end;
            'SetView CONST':
                begin
                    Row.SetView('WHERE(Decimal Field=CONST(10000000000000000))');
                    exit('set');
                end;
            'SetView in range':
                begin
                    Row.SetView('WHERE(Decimal Field=FILTER(>999999999999999.99))');
                    exit(Row.GetFilters());
                end;
        end;
    end;

    local procedure ViewCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal";
    begin
        case Name of
            'view 1234.5':
                begin
                    Row.SetRange("Decimal Field", 1234.5);
                    exit(Row.GetView(true));
                end;
            'view 1000':
                begin
                    Row.SetRange("Decimal Field", 1000);
                    exit(Row.GetView(false));
                end;
            'view -1234567':
                begin
                    Row.SetRange("Decimal Field", -1234567);
                    exit(Row.GetView(true));
                end;
            'view 999.25':
                begin
                    Row.SetRange("Decimal Field", 999.25);
                    exit(Row.GetView(true));
                end;
            'view and filter':
                begin
                    Row.SetRange("Decimal Field", 1234.5);
                    exit(Row.GetFilter("Decimal Field"));
                end;
        end;
    end;

    local procedure JsonCell(Name: Text; D: Decimal): Text
    var
        Json: JsonValue;
        Obj: JsonObject;
    begin
        case Name of
            'text past':
                begin
                    Json.SetValue('10000000000000000');
                    exit(Written(Json.AsDecimal()));
                end;
            'text negative':
                begin
                    Json.SetValue('-10000000000000000');
                    exit(Written(Json.AsDecimal()));
                end;
            'text just past':
                begin
                    Json.SetValue('999999999999999.995');
                    exit(Written(Json.AsDecimal()));
                end;
            'text groups':
                begin
                    Json.SetValue('1,234,567,890,123,456.5');
                    exit(Written(Json.AsDecimal()));
                end;
            'text plus and blanks':
                begin
                    Json.SetValue(' +10000000000000000 ');
                    exit(Written(Json.AsDecimal()));
                end;
            'text 18 digits':
                begin
                    Json.SetValue('1234567890123456.789012');
                    exit(Written(Json.AsDecimal()));
                end;
            'text 19 decimals':
                begin
                    Json.SetValue('0.1234567890123456789');
                    exit(Written(Json.AsDecimal()));
                end;
            'text largest':
                begin
                    Json.SetValue('79228162514264337593543950335');
                    exit(Written(Json.AsDecimal()));
                end;
            'text exponent':
                begin
                    Json.SetValue('1E20');
                    exit(Written(Json.AsDecimal()));
                end;
            'text 30 digits':
                begin
                    Json.SetValue('123456789012345678901234567890');
                    exit(Written(Json.AsDecimal()));
                end;
            'GetDecimal of a text':
                begin
                    Obj.ReadFrom('{"a":"10000000000000000"}');
                    exit(Written(Obj.GetDecimal('a')));
                end;
        end;
    end;

    local procedure LanguageCell(Name: Text; D: Decimal): Text
    var
        Row: Record "ALT Universal";
    begin
        case Name of
            'German Format':
                begin
                    GlobalLanguage(1031);
                    exit(Format(D, 0, '<Integer>'));
                end;
            'German GetFilter':
                begin
                    Row.SetRange("Decimal Field", D);
                    GlobalLanguage(1031);
                    exit(Row.GetFilter("Decimal Field"));
                end;
        end;
    end;

    local procedure Written(Value: Decimal): Text
    var
        Json: JsonValue;
    begin
        // The digits of any value: Format raises past the range.
        Json.SetValue(Value);
        exit(Json.AsText());
    end;

    /// The cell gives `Expected` with each of the four values.
    local procedure Same(Name: Text; Expected: Text)
    begin
        Values(Name, Expected + ' | ' + Expected + ' | ' + Expected + ' | ' + Expected);
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Seen := Text;
    end;

    [ConfirmHandler]
    procedure ConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Seen := Question;
        Reply := true;
    end;

    [Test]
    // CLAIM: Format with any format string raises the range error for a value past the range, also for a string that shows no digit of it, with a length and for a Variant.
    procedure Format_PastRange_AnyFormatString_RaisesTheRangeError()
    begin
        Initialize();

        Raises('string [<Integer>]', '999999999999999');
        Raises('string [<Sign><Integer Thousand><Decimals>]', '999,999,999,999,999.99');
        Raises('string [<Decimals>]', '.99');
        Raises('string [<Precision,2:2><Standard Format,0>]', '999,999,999,999,999.99');
        Raises('string [<Standard Format,1>]', '999999999999999.99');
        Raises('string [<Integer,20><Filler Character,*>]', '*****999999999999999');
        Raises('string [abc]', 'abc');
        Raises('string []', '');
        Values('string [<Standard Format,5>]', 'range 10,000,000,000,000,000 | range -10,000,000,000,000,000 | range 999,999,999,999,999.995 | InvalidStandardFormat: Standard format number 5 does not exist for the type ''Decimal''.');
        Raises('string in a length', '        999,999,999,999,999.99');
        Raises('string of a Variant', '999999999999999');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: an invalid format string and a format number a Decimal does not have raise their own error before the range is checked.
    procedure Format_PastRange_InvalidStringOrNumber_RaisesThatErrorFirst()
    begin
        Initialize();

        Same('invalid string', 'InvalidFormatString');
        Same('invalid string after a standard format', 'InvalidFormatString');
        Same('number 5', 'InvalidStandardFormat: Standard format number 5 does not exist for the type ''Decimal''.');
        Same('number 10', 'InvalidStandardFormat: Standard format number 10 does not exist for the type ''Decimal''.');
        Raises('number 2', '999999999999999.99');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: a value in the range that the format string rounds past it is shown; the range is checked before the rounding.
    procedure Format_InRange_RoundedPastTheRange_ShowsTheRoundedValue()
    begin
        Initialize();

        Raises('rounds to whole', '1,000,000,000,000,000');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: Decimal.ToText raises the range error, with and without the invariant form.
    procedure ToText_PastRange_RaisesTheRangeError()
    begin
        Initialize();

        Raises('ToText', '999,999,999,999,999.99');
        Raises('ToText invariant', '999999999999999.99');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: StrSubstNo raises the range error when a placeholder names the value; a value no placeholder names is not formatted.
    procedure StrSubstNo_PastRange_NamedByAPlaceholder_RaisesTheRangeError()
    begin
        Initialize();

        Raises('StrSubstNo', '999,999,999,999,999.99');
        Raises('StrSubstNo field width', '*******');
        Raises('StrSubstNo second', 'a 999,999,999,999,999.99');
        Raises('StrSubstNo Variant', '999,999,999,999,999.99');
        Raises('StrSubstNo Label', 'v 999,999,999,999,999.99');
        Same('StrSubstNo not named', '1');
        Same('StrSubstNo no placeholder', 'x');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: Error and FieldError raise the range error in place of their own text when that text holds the value.
    procedure Error_PastRange_RaisesTheRangeErrorInstead()
    begin
        Initialize();

        Raises('Error', 'Dialog: e 999,999,999,999,999.99');
        Same('Error not named', 'Dialog: e');
        Raises('FieldError', 'NCLCSRTS:TableErrorStr: Decimal Field 999,999,999,999,999.99 in ALT Universal Entry No.=''0''.');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: TestField raises the range error in place of its own text from BC 28 on; BC 27 shows the value without a format.
    procedure TestField_PastRange_RaisesTheRangeErrorFromBC28()
    begin
        Initialize();

#if BC28PLUS // BC 27 writes the compared value into the text as it is kept, BC 28 formats it.
        Raises('TestField', 'TestField: Decimal Field must be equal to ''999,999,999,999,999.99''  in ALT Universal: Entry No.=0. Current value is ''5''.');
#else
        One('TestField', 'TestField: Decimal Field must be equal to ''10000000000000000.0''  in ALT Universal: Entry No.=0. Current value is ''5''.');
#endif

        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MessageHandler')]
    // CLAIM: Message raises the range error and its handler does not run.
    procedure Message_PastRange_RaisesBeforeTheHandler()
    begin
        Initialize();

        Raises('Message', 'm 999,999,999,999,999.99');

        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    // CLAIM: Confirm does not fill its placeholders before the handler, so a value past the range raises nothing.
    procedure Confirm_PastRange_ShowsTheTextAsWritten()
    begin
        Initialize();

        Same('Confirm', 'c %1');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: a filter takes a value past the range without an error; reading its text raises the range error.
    procedure Filter_PastRange_ReadingItsText_RaisesTheRangeError()
    begin
        Initialize();

        Raises('GetFilter', '999,999,999,999,999.99');
        Raises('GetFilter of a placeholder', '>999,999,999,999,999.99');
        Raises('GetFilter of a range', '0..999,999,999,999,999.99');
        Raises('GetFilters', 'Decimal Field: 999,999,999,999,999.99');
        One('GetView', 'range 10,000,000,000,000,000');
        Raises('FieldRef.GetFilter', '999,999,999,999,999.99');
        Raises('RecordRef.GetFilters', 'Decimal Field: 999,999,999,999,999.99');
        Raises('CopyFilter', '999,999,999,999,999.99');
        Same('set only', 'Yes');
        Same('GetRangeMin', 'Yes');
        Values('GetRangeMax', 'Yes | Yes | Yes | Yes');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: with two values past the range the error names the one the text shows first; a filter in another filter group is not read.
    procedure Filter_PastRange_TwoValues_TheTextNamesTheFirstShown()
    begin
        Initialize();

        One('text of a list', 'range 10,000,000,000,000,000');
        One('text of an and', 'range 10,000,000,000,000,000');
        One('text of two fields', 'range -20,000,000,000,000,000');
        One('text in group 2', '');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: every method that reads the rows of a stored table through a filter with a value past the range raises the range error, used or not, also on an empty table, in another filter group, for a FlowField and for marked rows.
    procedure StoredRows_FilterPastRange_EveryReadThroughTheFilter_RaisesTheRangeError()
    begin
        Initialize();

        Raises('Count', '2');
        Raises('CountApprox', 'Yes');
        Raises('IsEmpty', 'No');
        Raises('FindFirst', 'Yes');
        Raises('FindLast', 'Yes');
        Raises('FindSet', 'Yes');
        Raises('FindSet for update', 'Yes');
        Raises('Find -', 'Yes');
        Raises('Find +', 'Yes');
        Raises('Find =><', 'Yes');
        Raises('CalcSums', '10');
        Raises('DeleteAll', 'ok');
        Raises('ModifyAll', 'ok');
        Raises('RecordRef.Count', '2');
        Raises('Copy', '2');
        Raises('CopyFilters', '2');
        Raises('Next', '1');
        Raises('empty table', '0');
        Raises('filter group 2', '2');
        Raises('FlowField', '0');
        Raises('marked only, one mark', '1');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: methods that find a row by its key or write the current row raise nothing, and neither does a count of marked rows without a mark.
    procedure StoredRows_FilterPastRange_OtherMethods_RaiseNothing()
    begin
        Initialize();

        Same('Find without argument', 'Yes');
        Same('Find =', 'Yes');
        Same('Get', 'Yes');
        Same('Modify', 'ok');
        Same('Delete', 'ok');
        Same('filter removed', '2');
        Same('marked only, no mark', '0');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: with two values past the range a read names the lowest value of a list, the first end of a range, and of two fields the one with the lower number, also across filter groups.
    procedure StoredRows_TwoValuesPastRange_WhichOneIsNamed()
    begin
        Initialize();

        One('value of a list', 'range -20,000,000,000,000,000');
        One('value of a range', 'range -20,000,000,000,000,000');
        One('value of a reversed range', 'range 10,000,000,000,000,000');
        One('value of two fields', 'range -20,000,000,000,000,000');
        One('value of two fields in two groups', 'range -20,000,000,000,000,000');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: a temporary record is read through such a filter without an error; only the error text of a Find that meets no row, which lists the filter, raises the range error.
    procedure TemporaryRows_FilterPastRange_ReadsRaiseNothing()
    begin
        Initialize();

        One('temporary Count', '2');
        One('temporary FindSet', 'Yes');
        One('temporary DeleteAll', 'ok');
        Raises('temporary FindFirst without a row', 'DB:NothingInsideFilter: There is no ALT Universal within the filter.\\Filters: Decimal Field: 999,999,999,999,999.99');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: a number past the range written in the filter text raises the filter error at SetFilter, which names the number as it is written.
    procedure SetFilter_NumberPastRangeInTheText_RaisesTheFilterError()
    begin
        Initialize();

        One('SetFilter plain', 'Filter:CSide: The filter "10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter greater', 'Filter:CSide: The filter ">10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter range', 'Filter:CSide: The filter "1..10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter list', 'Filter:CSide: The filter "5|10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter blanks', 'Filter:CSide: The filter " > 10000000000000000 " is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter plus', 'Filter:CSide: The filter "+10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "+10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter just past', 'Filter:CSide: The filter "999999999999999.995" is not valid for the Decimal Field field on the ALT Universal table. The value "999999999999999.995" can''t be evaluated into type Decimal.');
        One('SetFilter in range', '999,999,999,999,999.99');
        One('SetFilter temporary', 'Filter:CSide: The filter "10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetFilter FieldRef', 'Filter:CSide: The filter "10000000000000000" is not valid for the Decimal Field field on the ALT Universal table. The value "10000000000000000" can''t be evaluated into type Decimal.');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: a number past the range in a view raises at SetView.
    procedure SetView_NumberPastRangeInTheText_RaisesTheEvaluateError()
    begin
        Initialize();

        One('SetView FILTER', 'InvalidFilterExpression:Evaluate: The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetView CONST', 'Evaluate: The value "10000000000000000" can''t be evaluated into type Decimal.');
        One('SetView in range', 'Decimal Field: >999,999,999,999,999.99');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: GetView writes a Decimal without thousands separators, GetFilter with them.
    procedure GetView_DecimalFilter_WrittenWithoutThousandsSeparators()
    begin
        Initialize();

        One('view 1234.5', 'VERSION(1) SORTING(Entry No.) WHERE(Decimal Field=FILTER(1234.5))');
        One('view 1000', 'VERSION(1) SORTING(Field1) WHERE(Field5=1(1000))');
        One('view -1234567', 'VERSION(1) SORTING(Entry No.) WHERE(Decimal Field=FILTER(-1234567))');
        One('view 999.25', 'VERSION(1) SORTING(Entry No.) WHERE(Decimal Field=FILTER(999.25))');
        One('view and filter', '1,234.5');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: AsDecimal of a text checks no range: it returns the value with 18 digits. An exponent or more digits than a Decimal holds raises the conversion error.
    procedure JsonValue_AsDecimal_TextPastRange_ReturnsTheValue()
    begin
        Initialize();

        One('text past', '10000000000000000');
        One('text negative', '-10000000000000000');
        One('text just past', '999999999999999.995');
        One('text groups', '1234567890123456.5');
        One('text plus and blanks', '10000000000000000');
        One('text 18 digits', '1234567890123456.79');
        One('text 19 decimals', '0.123456789012345679');
        One('text largest', '79228162514264337500000000000');
        One('text exponent', 'Conversion: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.');
        One('text 30 digits', 'Conversion: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.');
        One('GetDecimal of a text', '10000000000000000');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: the range error of these calls is in the global language.
    procedure PastRange_GermanSession_TheErrorIsGerman()
    var
        Language: Integer;
    begin
        Initialize();
        Language := GlobalLanguage();

        One('German Format', 'OutsidePermittedRange: Der Wert des Decimal-Parameters  liegt außerhalb des zulässigen Bereichs. Der aktuelle Wert ist: 10,000,000,000,000,000. Der zulässige Bereich ist: -999,999,999,999,999.99 bis 999,999,999,999,999.99.');
        One('German GetFilter', 'OutsidePermittedRange: Der Wert des Decimal-Parameters  liegt außerhalb des zulässigen Bereichs. Der aktuelle Wert ist: 10,000,000,000,000,000. Der zulässige Bereich ist: -999,999,999,999,999.99 bis 999,999,999,999,999.99.');
        GlobalLanguage(Language);

        Observer.Verify();
    end;
}
