// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written on 2026-12-09 against a local BC 27.5.54899 service tier whose session culture and profile locale were
// de-DE; every literal asserted below is what that tier produced. The session culture comes from the container/service
// tier the corpus CI starts for this case (a de-DE leg), not from AL code; AL GlobalLanguage alone does not change it.
// Facts: the measured de-DE cells of Evaluate (Decimal, Date, Time, DateTime, Option), Format (Decimal, Date, Time,
// DateTime, Boolean, closing Date), a rejected Evaluate (the German Decimal text), StrSubstNo of a Decimal
// placeholder, and Decimal, Date, Integer, DateTime, Code, Guid, Option and Enum filter texts. Issue al-runner 10456.
// The observation-form tests at the end (De_Evaluate_Decimal_Malformed_Matrix, De_Boolean_Filter_Languages,
// De_Enum_Filter_Shapes, De_Format_String_Length7_Values, De_Boolean_And_View_Filter_Cells) end in Finish and
// await a BC run.
// BC versions: 27

codeunit 71603 "LT Session Culture De"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ev(Target: Text; Text: Text): Text
    var
        D: Decimal;
        Date: Date;
        T: Time;
        DT: DateTime;
        Ok: Boolean;
    begin
        case Target of
            'dec':
                begin
                    D := 0;
                    Ok := Evaluate(D, Text);
                    exit(Format(Ok) + '|' + Format(D));
                end;
            'date':
                begin
                    Ok := Evaluate(Date, Text);
                    exit(Format(Ok) + '|' + Format(Date));
                end;
            'time':
                begin
                    Ok := Evaluate(T, Text);
                    exit(Format(Ok) + '|' + Format(T));
                end;
            'dt':
                begin
                    Ok := Evaluate(DT, Text);
                    exit(Format(Ok) + '|' + Format(DT));
                end;
        end;
    end;

    [Test]
    procedure De_Evaluate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dec -0,5', Ev('dec', '-0,5'));
        Observer.Observe('dec 0,5', Ev('dec', '0,5'));
        Observer.Observe('dec 12,5', Ev('dec', '12,5'));
        Observer.Observe('dec 125', Ev('dec', '125'));
        Observer.Observe('dec 1.234,5', Ev('dec', '1.234,5'));
        Observer.Observe('dec 1,5e3', Ev('dec', '1,5e3'));
        Observer.Observe('dec +0,5', Ev('dec', '+0,5'));
        Observer.Observe('dec 0.5', Ev('dec', '0.5'));
        Observer.Observe('dec -0.5', Ev('dec', '-0.5'));
        Observer.Observe('date 31.12.2024', Ev('date', '31.12.2024'));
        Observer.Observe('date 31-12-2024', Ev('date', '31-12-2024'));
        Observer.Observe('date 2024-12-31', Ev('date', '2024-12-31'));
        Observer.Observe('date 12/31/2024', Ev('date', '12/31/2024'));
        Observer.Observe('date 31/12/2024', Ev('date', '31/12/2024'));
        Observer.Observe('time 09:05:07', Ev('time', '09:05:07'));
        Observer.Observe('time 9:5:7', Ev('time', '9:5:7'));
        Observer.Observe('time 090507', Ev('time', '090507'));
        Observer.Observe('dt 31.12.2024 09:05:07', Ev('dt', '31.12.2024 09:05:07'));
        Observer.Observe('dt 12/31/2024 09:05:07', Ev('dt', '12/31/2024 09:05:07'));
        Observer.Expect('dec -0,5', 'Ja|-0,5');
        Observer.Expect('dec 0,5', 'Ja|0,5');
        Observer.Expect('dec 12,5', 'Ja|12,5');
        Observer.Expect('dec 125', 'Ja|125');
        Observer.Expect('dec 1.234,5', 'Ja|1.234,5');
        Observer.Expect('dec 1,5e3', 'Ja|1.500');
        Observer.Expect('dec +0,5', 'Ja|0,5');
        Observer.Expect('dec 0.5', 'Ja|5');
        Observer.Expect('dec -0.5', 'Ja|-5');
        Observer.Expect('date 31.12.2024', 'Ja|31.12.24');
        Observer.Expect('date 31-12-2024', 'Ja|31.12.24');
        Observer.Expect('date 2024-12-31', 'Ja|31.12.24');
        Observer.Expect('date 12/31/2024', 'Ja|31.12.24');
        Observer.Expect('date 31/12/2024', 'Ja|31.12.24');
        Observer.Expect('time 09:05:07', 'Ja|09:05:07');
        Observer.Expect('time 9:5:7', 'Ja|09:05:07');
        Observer.Expect('time 090507', 'Ja|09:05:07');
        Observer.Expect('dt 31.12.2024 09:05:07', 'Ja|31.12.24 09:05');
        Observer.Expect('dt 12/31/2024 09:05:07', 'Ja|31.12.24 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure De_Format()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
        DT: DateTime;
    begin
        T := 090507T;
        DT := CreateDateTime(20240305D, T);
        Observer.Observe('dec f0', Format(1234.5));
        Observer.Observe('dec f0 neg', Format(-0.5));
        Observer.Observe('dec f0 places', Format(1234.5678));
        Observer.Observe('dec f2', Format(1234.5678, 0, 2));
        Observer.Observe('dec f9', Format(1234.5, 0, 9));
        Observer.Observe('dec len8', Format(1.5, 8));
        Observer.Observe('date f0', Format(20240305D));
        Observer.Observe('date f1', Format(20240305D, 0, 1));
        Observer.Observe('date f2', Format(20240305D, 0, 2));
        Observer.Observe('date f3', Format(20240305D, 0, 3));
        Observer.Observe('date f4', Format(20240305D, 0, 4));
        Observer.Observe('date f6', Format(20240305D, 0, 6));
        Observer.Observe('date f7', Format(20240305D, 0, 7));
        Observer.Observe('date f9', Format(20240305D, 0, 9));
        Observer.Observe('date len10', Format(20240305D, 10));
        Observer.Observe('time f0', Format(T));
        Observer.Observe('time f2', Format(T, 0, 2));
        Observer.Observe('time f9', Format(T, 0, 9));
        Observer.Observe('time len5', Format(T, 5));
        Observer.Observe('dt f0', Format(DT));
        Observer.Observe('dt f2', Format(DT, 0, 2));
        Observer.Observe('dt f9', Format(DT, 0, 9));
        Observer.Observe('bool true', Format(true));
        Observer.Observe('bool false', Format(false));
        Observer.Observe('closing', Format(ClosingDate(DMY2Date(5, 3, 2024))));
        Observer.Expect('dec f0', '1.234,5');
        Observer.Expect('dec f0 neg', '-0,5');
        Observer.Expect('dec f0 places', '1.234,5678');
        Observer.Expect('dec f2', '1234.5678');
        Observer.Expect('dec f9', '1234.5');
        Observer.Expect('dec len8', '     1,5');
        Observer.Expect('date f0', '05.03.24');
        Observer.Expect('date f1', '05.03.24');
        Observer.Expect('date f2', '050324D');
        Observer.Expect('date f3', '24.03.05');
        Observer.Expect('date f4', '5. März 2024');
        Observer.Expect('date f6', '240305');
        Observer.Expect('date f7', ' 5. Mrz 2024');
        Observer.Expect('date f9', '2024-03-05');
        Observer.Expect('date len10', '  05.03.24');
        Observer.Expect('time f0', '09:05:07');
        Observer.Expect('time f2', '090507T');
        Observer.Expect('time f9', '09:05:07');
        Observer.Expect('time len5', '09:05');
        Observer.Expect('dt f0', '05.03.24 09:05');
        Observer.Expect('dt f2', '05.03.24 09:05');
        Observer.Expect('dt f9', '2024-03-05T09:05:07Z');
        Observer.Expect('bool true', 'Ja');
        Observer.Expect('bool false', 'Nein');
        Observer.Expect('closing', 'U05.03.24');
        Observer.Verify();
    end;

    [Test]
    procedure De_Statement_Error_And_Substitution()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Ok: Boolean;
    begin
        D := 0;
        Ok := Evaluate(D, '1,5.5');
        Observer.Observe('eval error used', Format(Ok) + '|' + Format(D));
        Observer.Observe('subst', StrSubstNo('%1', 1.5));
        Observer.Expect('eval error used', 'Nein|0');
        Observer.Expect('subst', '1,5');
        Observer.Verify();
    end;

    // The extra measured cells of 2026-12-09 (Core under --culture de-DE): the format-string overload of an undefined
    // Date and of a Decimal, and the German Date/DateTime error texts.
    [Test]
    procedure De_Format_Strings_And_Errors()
    var
        Observer: Codeunit "Probe Observer";
        Date: Date;
        DateTime: DateTime;
        D: Decimal;
        Ok: Boolean;
    begin
        Observer.Observe('undef date len8 len', Format(StrLen(Format(0D, 8, '<day,2><month,2><year4>'))));
        Observer.Observe('undef date len0 len', Format(StrLen(Format(0D, 0, '<day,2><month,2><year4>'))));
        D := 13.5671;
        Observer.Observe('decimal precision', Format(D, 0, '<Precision,1:1><Sign><Integer,5><Filler Character,0><Decimals>'));
        Ok := Evaluate(Date, '00.00.0000');
        Observer.Observe('date error text', GetLastErrorText());
        Ok := Evaluate(DateTime, '00.00.0000 00:00:00');
        Observer.Observe('datetime error text', GetLastErrorText());
        Ok := Evaluate(Date, '00.00.0000 00:00:00');
        Observer.Observe('date time error text', GetLastErrorText());
        Observer.Observe('date codes day first', Format(01022001D, 0, '<Day,2><Month,2><Year><Closing>'));
        Observer.Observe('date codes closing first', Format(01022001D, 0, '<Closing><Year><Month,2><Day,2>'));
        Observer.Observe('bare integer', Format(2.5, 0, '<Precision,0:0><Sign><Integer><Decimals>'));
        Observer.Observe('precision then standard', Format(1.9, 0, '<Precision,0:0><Standard Format,0>'));
        Observer.Observe('unassigned date len0', Format(0D, 0, 0));
        Observer.Observe('unassigned date len8 len', Format(StrLen(Format(0D, 8, 0)), 0, 0));
        Observer.Observe('unassigned date len8 text', Format(0D, 8, 0));
        Observer.Observe('unassigned date std9', Format(0D, 0, 9));
        Observer.Observe('clock template', Format(000000T + 100, 0, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2>'));
        Observer.Observe('clock template end', Format(000000T + 86399999, 0, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2>'));
        Observer.Expect('undef date len8 len', '8');
        Observer.Expect('undef date len0 len', '0');
        Observer.Expect('decimal precision', '00013,6');
        Observer.Expect('date error text', 'Das Format Date „00.00.0000“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden.');
        Observer.Expect('datetime error text', 'Der Wert „00.00.0000 00:00:00“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('date time error text', 'Das Format Date „00.00.0000 00:00:00“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden.');
        Observer.Expect('date codes day first', '010201');
        Observer.Expect('date codes closing first', '010201');
        Observer.Expect('bare integer', '3');
        Observer.Expect('precision then standard', '2');
        Observer.Expect('unassigned date len0', '');
        Observer.Expect('unassigned date len8 len', '8');
        Observer.Expect('unassigned date len8 text', '        ');
        Observer.Expect('unassigned date std9', '');
        Observer.Expect('clock template', '00:00:00');
        Observer.Expect('clock template end', '23:59:59');
        Observer.Verify();
    end;

    // The culture-free filter cells of a Text and a Code field (2026-12-09): the stored text, no culture effect.
    [Test]
    procedure De_Text_Code_Filters()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT SC Probe Text";
        C: Record "LT SC Probe Code";
    begin
        T.SetFilter("Text Field", 'ABC|DE');
        Observer.Observe('text filter', T.GetFilter("Text Field"));
        T.SetRange("Text Field", 'ABC');
        Observer.Observe('text range', T.GetFilter("Text Field"));
        C.SetFilter("Code Field", 'ABC|DE');
        Observer.Observe('code filter', C.GetFilter("Code Field"));
        C.SetRange("Code Field", 'ABC');
        Observer.Observe('code range', C.GetFilter("Code Field"));
        C.SetRange("Guid Field", 'C0A1BDFA-0000-0000-0000-545553545553');
        Observer.Observe('guid range', C.GetFilter("Guid Field"));
        C.SetFilter("Option Field", 'System');
        Observer.Observe('option filter', C.GetFilter("Option Field"));
        C.SetRange("Option Field", 0);
        Observer.Observe('option range', C.GetFilter("Option Field"));
        Observer.Expect('text filter', 'ABC|DE');
        Observer.Expect('text range', 'ABC');
        Observer.Expect('code filter', 'ABC|DE');
        Observer.Expect('code range', 'ABC');
        Observer.Expect('guid range', '{C0A1BDFA-0000-0000-0000-545553545553}');
        Observer.Expect('option filter', 'System');
        Observer.Expect('option range', 'System');
        Observer.Verify();
    end;

    // The placeholder cells of 2026-12-09: Text placeholders and a Decimal placeholder.
    [Test]
    procedure De_Placeholders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('text placeholders', StrSubstNo('%1.%2', 'NS', 'Nop'));
        Observer.Observe('decimal placeholder', StrSubstNo('%1', 13.5671));
        Observer.Expect('text placeholders', 'NS.Nop');
        Observer.Expect('decimal placeholder', '13,5671');
        Observer.Verify();
    end;

    // The DateTime and Integer filter cells of 2026-12-09.
    [Test]
    procedure De_DateTime_And_Integer_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Dtm: Record "LT SC Probe DateTime";
        I: Record "LT SC Probe Integer";
    begin
        Dtm.SetRange("DateTime Field", CreateDateTime(01042026D, 000000T));
        Observer.Observe('dtm range', Dtm.GetFilter("DateTime Field"));
        Dtm.SetFilter("DateTime Field", '01.04.2026');
        Observer.Observe('dtm date alone', Dtm.GetFilter("DateTime Field"));
        Dtm.SetFilter("DateTime Field", '01.04.2026 12:00:00');
        Observer.Observe('dtm clock', Dtm.GetFilter("DateTime Field"));
        Dtm.SetFilter("DateTime Field", '01.04.2026..02.04.2026');
        Observer.Observe('dtm range days', Dtm.GetFilter("DateTime Field"));
        I.SetRange("Integer Field", 123);
        Observer.Observe('int range', I.GetFilter("Integer Field"));
        I.SetFilter("Integer Field", '123');
        Observer.Observe('int filter', I.GetFilter("Integer Field"));
        I.SetFilter("Integer Field", '-5');
        Observer.Observe('int negative', I.GetFilter("Integer Field"));
        Observer.Expect('dtm range', '01.04.26 00:00');
        Observer.Expect('dtm date alone', '01.04.26 00:00..01.04.26 23:59:59');
        Observer.Expect('dtm clock', '01.04.26 12:00');
        Observer.Expect('dtm range days', '01.04.26 00:00..02.04.26 23:59:59');
        Observer.Expect('int range', '123');
        Observer.Expect('int filter', '123');
        Observer.Expect('int negative', '-5');
        Observer.Verify();
    end;

    // The culture-free Format cells of 2026-12-09.
    [Test]
    procedure De_Format_Culture_Free()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('text', Format('abc'));
        Observer.Observe('integer f0', Format(1234));
        Observer.Observe('integer f9', Format(1234, 0, 9));
        Observer.Observe('guid', Format('11223344-5566-7788-99aa-bbccddeeff00', 0, 0));
        Observer.Expect('text', 'abc');
        Observer.Expect('integer f0', '1234');
        Observer.Expect('integer f9', '1234');
        Observer.Expect('guid', '{11223344-5566-7788-99AA-BBCCDDEEFF00}');
        Observer.Verify();
    end;

    // The culture-free Evaluate cells of 2026-12-09.
    [Test]
    procedure De_Evaluate_Culture_Free()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        I: Integer;
        B: BigInteger;
        G: Guid;
    begin
        if Evaluate(C, 'A') then
            Observer.Observe('char', Format(C));
        if Evaluate(I, '123') then
            Observer.Observe('integer', Format(I));
        if Evaluate(B, '123') then
            Observer.Observe('biginteger', Format(B));
        if Evaluate(G, '11223344-5566-7788-99aa-bbccddeeff00') then
            Observer.Observe('guid', Format(G));
        Observer.Expect('char', 'A');
        Observer.Expect('integer', '123');
        Observer.Expect('biginteger', '123');
        Observer.Expect('guid', '{11223344-5566-7788-99AA-BBCCDDEEFF00}');
        Observer.Verify();
    end;

    // The Date and Enum filter cells and the <Standard Format,0> cell of 2026-12-09.
    [Test]
    procedure De_Date_Enum_Filters_And_StandardZero()
    var
        Observer: Codeunit "Probe Observer";
        Dat: Record "LT SC Probe Date";
        EnumRec: Record "LT SC Probe Enum";
    begin
        Dat.SetRange("Date Field", 01042026D);
        Observer.Observe('date range', Dat.GetFilter("Date Field"));
        Dat.SetFilter("Date Field", '01.04.2026');
        Observer.Observe('date filter', Dat.GetFilter("Date Field"));
        Dat.SetFilter("Date Field", '01.04.2026..02.04.2026');
        Observer.Observe('date range days', Dat.GetFilter("Date Field"));
        EnumRec.SetFilter("Enum Field", 'System');
        Observer.Observe('enum filter', EnumRec.GetFilter("Enum Field"));
        Observer.Observe('standard zero bool', Format(true, 0, '<Standard Format,0>'));
        Observer.Observe('standard zero dec', Format(1234.5, 0, '<Standard Format,0>'));
        Observer.Expect('date range', '01.04.26');
        Observer.Expect('date filter', '01.04.26');
        Observer.Expect('date range days', '01.04.26..02.04.26');
        Observer.Expect('enum filter', 'System');
        Observer.Expect('standard zero bool', 'Ja');
        Observer.Expect('standard zero dec', '1.234,5');
        Observer.Verify();
    end;

    // The DateFormula cells of 2026-12-10 (probe app 51100, tests P27-P31): Evaluate of the bracketed formula, Format
    // standard 0 in language 1031.
    [Test]
    procedure De_Date_Formula_Format_Zero()
    var
        Observer: Codeunit "Probe Observer";
        DF: DateFormula;
    begin
        Evaluate(DF, '<6W>');
        Observer.Observe('df 6W', Format(DF));
        Evaluate(DF, '<14D>');
        Observer.Observe('df 14D', Format(DF));
        Evaluate(DF, '<3M>');
        Observer.Observe('df 3M', Format(DF));
        Evaluate(DF, '<10WD>');
        Observer.Observe('df 10WD', Format(DF));
        Evaluate(DF, '<2Q>');
        Observer.Observe('df 2Q', Format(DF));
        Evaluate(DF, '<4Y>');
        Observer.Observe('df 4Y', Format(DF));
        Evaluate(DF, '<1W>');
        Observer.Observe('df 1W', Format(DF));
        Evaluate(DF, '<0W>');
        Observer.Observe('df 0W', Format(DF));
        Evaluate(DF, '<3M+2D>');
        Observer.Observe('df 3M+2D', Format(DF));
        Evaluate(DF, '<CW>');
        Observer.Observe('df CW', Format(DF));
        Evaluate(DF, '<Q3>');
        Observer.Observe('df Q3', Format(DF));
        Evaluate(DF, '<CM+1M>');
        Observer.Observe('df CM+1M', Format(DF));
        Evaluate(DF, '<M3-15D>');
        Observer.Observe('df M3-15D', Format(DF));
        Evaluate(DF, '<+1W>');
        Observer.Observe('df +1W', Format(DF));
        Observer.Expect('df 6W', '6W');
        Observer.Expect('df 14D', '14T');
        Observer.Expect('df 3M', '3M');
        Observer.Expect('df 10WD', '10WT');
        Observer.Expect('df 2Q', '2Q');
        Observer.Expect('df 4Y', '4J');
        Observer.Expect('df 1W', '1W');
        Observer.Expect('df 0W', '0W');
        Observer.Expect('df 3M+2D', '3M+2T');
        Observer.Expect('df CW', 'LW');
        Observer.Expect('df Q3', 'Q3');
        Observer.Expect('df CM+1M', 'LM+1M');
        Observer.Expect('df M3-15D', 'M3-15T');
        Observer.Expect('df +1W', '+1W');
        Observer.Verify();
    end;

    local procedure OptionVar(Txt: Text): Text
    var
        O: Option " ",Draft,Active;
        Ok: Boolean;
    begin
        O := 2;
        Ok := Evaluate(O, Txt);
        exit(Format(Ok) + '|' + Format(O, 0, 9) + '/' + Format(O));
    end;

    local procedure OptionVarNoMatch(Txt: Text): Text
    var
        O: Option " ",Draft,Active;
        Ok: Boolean;
    begin
        O := 2;
        ClearLastError();
        Ok := Evaluate(O, Txt);
        exit(Format(Ok) + '|' + Format(O, 0, 9) + '/' + Format(O) + '|' + GetLastErrorText());
    end;

    local procedure OptionField(Txt: Text): Text
    var
        R: Record "LT SC Probe Option";
        Ok: Boolean;
    begin
        R."Option Field" := 2;
        Ok := Evaluate(R."Option Field", Txt);
        exit(Format(Ok) + '|' + Format(R."Option Field", 0, 9) + '/' + Format(R."Option Field"));
    end;

    local procedure OptionFieldRef(Txt: Text): Text
    var
        R: Record "LT SC Probe Option";
        RR: RecordRef;
        FR: FieldRef;
        Ok: Boolean;
    begin
        R."Option Field" := 2;
        RR.GetTable(R);
        FR := RR.Field(2);
        Ok := Evaluate(FR, Txt);
        exit(Format(Ok) + '|' + Format(R."Option Field", 0, 9) + '/' + Format(R."Option Field"));
    end;

    local procedure OptionFieldRefNoMatch(Txt: Text): Text
    var
        R: Record "LT SC Probe Option";
        RR: RecordRef;
        FR: FieldRef;
        Ok: Boolean;
    begin
        R."Option Field" := 2;
        RR.GetTable(R);
        FR := RR.Field(2);
        ClearLastError();
        Ok := Evaluate(FR, Txt);
        exit(Format(Ok) + '|' + Format(R."Option Field", 0, 9) + '/' + Format(R."Option Field") + '|' + GetLastErrorText());
    end;

    // The Option cells measured in a de-DE session (2026-12-12): into an Option variable and an Option FieldRef without
    // an OptionCaption, the texts '', ' ', names in any case, the ordinals 1 and 2 and a text that names nothing with
    // the result used.
    [Test]
    procedure De_Evaluate_Option_Variable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('opt var empty', OptionVar(''));
        Observer.Observe('opt var space', OptionVar(' '));
        Observer.Observe('opt var spaces', OptionVar('  '));
        Observer.Observe('opt var Draft', OptionVar('Draft'));
        Observer.Observe('opt var draft', OptionVar('draft'));
        Observer.Observe('opt var DRAFT', OptionVar('DRAFT'));
        Observer.Observe('opt var Active', OptionVar('Active'));
        Observer.Observe('opt var 1', OptionVar('1'));
        Observer.Observe('opt var 2', OptionVar('2'));
        Observer.Observe('opt var Nope', OptionVarNoMatch('Nope'));
        Observer.Expect('opt var empty', 'Ja|0/ ');
        Observer.Expect('opt var space', 'Ja|0/ ');
        Observer.Expect('opt var spaces', 'Ja|0/ ');
        Observer.Expect('opt var Draft', 'Ja|1/Draft');
        Observer.Expect('opt var draft', 'Ja|1/Draft');
        Observer.Expect('opt var DRAFT', 'Ja|1/Draft');
        Observer.Expect('opt var Active', 'Ja|2/Active');
        Observer.Expect('opt var 1', 'Ja|1/Draft');
        Observer.Expect('opt var 2', 'Ja|2/Active');
        Observer.Expect('opt var Nope', 'Nein|2/Active|');
        Observer.Verify();
    end;

    // The same cells into a directly named Option field without an OptionCaption.
    [Test]
    procedure De_Evaluate_Option_Field_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('opt field empty', OptionField(''));
        Observer.Observe('opt field space', OptionField(' '));
        Observer.Observe('opt field spaces', OptionField('  '));
        Observer.Observe('opt field Draft', OptionField('Draft'));
        Observer.Observe('opt field draft', OptionField('draft'));
        Observer.Observe('opt field DRAFT', OptionField('DRAFT'));
        Observer.Observe('opt field Active', OptionField('Active'));
        Observer.Observe('opt field 1', OptionField('1'));
        Observer.Observe('opt field 2', OptionField('2'));
        Observer.Expect('opt field empty', 'Ja|0/ ');
        Observer.Expect('opt field space', 'Ja|0/ ');
        Observer.Expect('opt field spaces', 'Ja|0/ ');
        Observer.Expect('opt field Draft', 'Ja|1/Draft');
        Observer.Expect('opt field draft', 'Ja|1/Draft');
        Observer.Expect('opt field DRAFT', 'Ja|1/Draft');
        Observer.Expect('opt field Active', 'Ja|2/Active');
        Observer.Expect('opt field 1', 'Ja|1/Draft');
        Observer.Expect('opt field 2', 'Ja|2/Active');
        Observer.Verify();
    end;

    // The same cells through a FieldRef of an Option field without an OptionCaption.
    [Test]
    procedure De_Evaluate_Option_FieldRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('opt ref empty', OptionFieldRef(''));
        Observer.Observe('opt ref space', OptionFieldRef(' '));
        Observer.Observe('opt ref spaces', OptionFieldRef('  '));
        Observer.Observe('opt ref Draft', OptionFieldRef('Draft'));
        Observer.Observe('opt ref draft', OptionFieldRef('draft'));
        Observer.Observe('opt ref DRAFT', OptionFieldRef('DRAFT'));
        Observer.Observe('opt ref Active', OptionFieldRef('Active'));
        Observer.Observe('opt ref 1', OptionFieldRef('1'));
        Observer.Observe('opt ref 2', OptionFieldRef('2'));
        Observer.Observe('opt ref Nope', OptionFieldRefNoMatch('Nope'));
        Observer.Expect('opt ref empty', 'Ja|0/ ');
        Observer.Expect('opt ref space', 'Ja|0/ ');
        Observer.Expect('opt ref spaces', 'Ja|0/ ');
        Observer.Expect('opt ref Draft', 'Ja|1/Draft');
        Observer.Expect('opt ref draft', 'Ja|1/Draft');
        Observer.Expect('opt ref DRAFT', 'Ja|1/Draft');
        Observer.Expect('opt ref Active', 'Ja|2/Active');
        Observer.Expect('opt ref 1', 'Ja|1/Draft');
        Observer.Expect('opt ref 2', 'Ja|2/Active');
        Observer.Expect('opt ref Nope', 'Nein|2/Active|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEvalStatement(var D: Decimal; Txt: Text)
    begin
        Evaluate(D, Txt);
    end;

    local procedure EvalOutcome(Txt: Text; Used: Boolean): Text
    var
        D: Decimal;
        Done: Boolean;
    begin
        D := 77;
        ClearLastError();
        if Used then
            Done := Evaluate(D, Txt)
        else
            Done := TryEvalStatement(D, Txt);
        exit(Format(Done) + '|' + Format(D) + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryDecimalFilter(var R: Record "LT SC Probe Filters"; Txt: Text)
    begin
        R.SetFilter(Dec, Txt);
    end;

    local procedure DecimalFilterOutcome(Txt: Text): Text
    var
        R: Record "LT SC Probe Filters";
    begin
        R.SetFilter(Dec, '>1');
        ClearLastError();
        if TryDecimalFilter(R, Txt) then
            exit('ok|' + R.GetFilter(Dec));
        exit('error|' + R.GetFilter(Dec) + '|' + GetLastErrorText());
    end;

    // Observation form: the malformed-Decimal matrix across the three digit-run widths, as a statement, with the
    // result used and in a Decimal SetFilter.
    [Test]
    procedure De_Evaluate_Decimal_Malformed_Matrix()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1,5.5 used', EvalOutcome('1,5.5', true));
        Observer.Observe('1,5.5 stmt', EvalOutcome('1,5.5', false));
        Observer.Observe('1,5.5 filter', DecimalFilterOutcome('1,5.5'));
        Observer.Observe('1,55.5 used', EvalOutcome('1,55.5', true));
        Observer.Observe('1,55.5 stmt', EvalOutcome('1,55.5', false));
        Observer.Observe('1,55.5 filter', DecimalFilterOutcome('1,55.5'));
        Observer.Observe('1,55555.5 used', EvalOutcome('1,55555.5', true));
        Observer.Observe('1,55555.5 stmt', EvalOutcome('1,55555.5', false));
        Observer.Observe('1,55555.5 filter', DecimalFilterOutcome('1,55555.5'));
        Observer.Observe('12,5.5 used', EvalOutcome('12,5.5', true));
        Observer.Observe('12,5.5 stmt', EvalOutcome('12,5.5', false));
        Observer.Observe('12,5.5 filter', DecimalFilterOutcome('12,5.5'));
        Observer.Observe('12345,5.5 used', EvalOutcome('12345,5.5', true));
        Observer.Observe('12345,5.5 stmt', EvalOutcome('12345,5.5', false));
        Observer.Observe('12345,5.5 filter', DecimalFilterOutcome('12345,5.5'));
        Observer.Observe('1,5.55 used', EvalOutcome('1,5.55', true));
        Observer.Observe('1,5.55 stmt', EvalOutcome('1,5.55', false));
        Observer.Observe('1,5.55 filter', DecimalFilterOutcome('1,5.55'));
        Observer.Observe('1,5.55555 used', EvalOutcome('1,5.55555', true));
        Observer.Observe('1,5.55555 stmt', EvalOutcome('1,5.55555', false));
        Observer.Observe('1,5.55555 filter', DecimalFilterOutcome('1,5.55555'));
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryBoolSet(var R: Record "LT SC Probe Filters"; Txt: Text)
    begin
        R.SetFilter(Flag, Txt);
    end;

    [TryFunction]
    local procedure TryBoolGetFilter(var R: Record "LT SC Probe Filters"; var Out: Text)
    begin
        Out := R.GetFilter(Flag);
    end;

    [TryFunction]
    local procedure TryBoolGetFilters(var R: Record "LT SC Probe Filters"; var Out: Text)
    begin
        Out := R.GetFilters();
    end;

    [TryFunction]
    local procedure TryBoolGetView(var R: Record "LT SC Probe Filters"; var Out: Text)
    begin
        Out := R.GetView();
    end;

    [TryFunction]
    local procedure TryBoolCopyFilters(var Src: Record "LT SC Probe Filters"; var Dst: Record "LT SC Probe Filters"; var Out: Text)
    begin
        Dst.CopyFilters(Src);
        Out := Dst.GetFilter(Flag);
    end;

    [TryFunction]
    local procedure TryBoolCopyFilter(var Src: Record "LT SC Probe Filters"; var Dst: Record "LT SC Probe Filters"; var Out: Text)
    begin
        Src.CopyFilter(Flag, Dst.Flag2);
        Out := Dst.GetFilter(Flag2);
    end;

    local procedure BoolSetOutcome(Lang: Integer; Txt: Text): Text
    var
        R: Record "LT SC Probe Filters";
        Out: Text;
    begin
        GlobalLanguage(Lang);
        ClearLastError();
        if not TryBoolSet(R, Txt) then begin
            Out := 'set error|' + GetLastErrorText();
            GlobalLanguage(1031);
            exit(Out);
        end;
        ClearLastError();
        if TryBoolGetFilter(R, Out) then
            Out := 'set ok|getfilter|' + Out
        else
            Out := 'set ok|getfilter error|' + GetLastErrorText();
        GlobalLanguage(1031);
        exit(Out);
    end;

    local procedure BoolChangedOutcome(Lang: Integer; Op: Text): Text
    var
        R: Record "LT SC Probe Filters";
        T: Record "LT SC Probe Filters";
        Out: Text;
        Done: Boolean;
    begin
        GlobalLanguage(1031);
        R.SetFilter(Flag, 'Ja');
        GlobalLanguage(Lang);
        ClearLastError();
        case Op of
            'getfilter':
                Done := TryBoolGetFilter(R, Out);
            'getfilters':
                Done := TryBoolGetFilters(R, Out);
            'getview':
                Done := TryBoolGetView(R, Out);
            'copyfilters':
                Done := TryBoolCopyFilters(R, T, Out);
            'copyfilter':
                Done := TryBoolCopyFilter(R, T, Out);
        end;
        if Done then
            Out := 'ok|' + Out
        else
            Out := 'error|' + GetLastErrorText();
        GlobalLanguage(1031);
        exit(Out);
    end;

    // Observation form: a Boolean filter after GlobalLanguage(1033) or GlobalLanguage(1036), on every route.
    [Test]
    procedure De_Boolean_Filter_Languages()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1033 set Yes', BoolSetOutcome(1033, 'Yes'));
        Observer.Observe('1036 set Oui', BoolSetOutcome(1036, 'Oui'));
        Observer.Observe('1033 getfilter', BoolChangedOutcome(1033, 'getfilter'));
        Observer.Observe('1033 getfilters', BoolChangedOutcome(1033, 'getfilters'));
        Observer.Observe('1033 getview', BoolChangedOutcome(1033, 'getview'));
        Observer.Observe('1033 copyfilters', BoolChangedOutcome(1033, 'copyfilters'));
        Observer.Observe('1033 copyfilter', BoolChangedOutcome(1033, 'copyfilter'));
        Observer.Observe('1036 getfilter', BoolChangedOutcome(1036, 'getfilter'));
        Observer.Observe('1036 getfilters', BoolChangedOutcome(1036, 'getfilters'));
        Observer.Observe('1036 copyfilters', BoolChangedOutcome(1036, 'copyfilters'));
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryEnumSetRange(var R: Record "LT SC Probe Filters"; var Out: Text)
    begin
        R.Kind := R.Kind::System;
        R.SetRange(Kind, R.Kind);
        Out := R.GetFilter(Kind);
    end;

    [TryFunction]
    local procedure TryEnumCopyFilter(var Src: Record "LT SC Probe Filters"; var Dst: Record "LT SC Probe Filters"; var Out: Text)
    begin
        Src.SetFilter(Kind, 'System');
        Src.SetFilter(Dec, '>20,5');
        Src.CopyFilter(Dec, Dst.Dec2);
        Out := Dst.GetFilter(Dec2);
    end;

    [TryFunction]
    local procedure TryEnumSetRecFilter(var R: Record "LT SC Probe Enum Key"; var Out: Text)
    begin
        R.Kind := R.Kind::System;
        R.SetRecFilter();
        Out := R.GetFilters();
    end;

    local procedure EnumOutcome(Wat: Integer): Text
    var
        R: Record "LT SC Probe Filters";
        T: Record "LT SC Probe Filters";
        K: Record "LT SC Probe Enum Key";
        Out: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case Wat of
            0:
                Done := TryEnumSetRange(R, Out);
            1:
                Done := TryEnumCopyFilter(R, T, Out);
            2:
                Done := TryEnumSetRecFilter(K, Out);
        end;
        if Done then
            exit('ok|' + Out);
        exit('error|' + GetLastErrorText());
    end;

    // Observation form: SetRange of a typed Enum value, CopyFilter of a Decimal field beside an Enum filter on the
    // source, and SetRecFilter on an Enum primary key.
    [Test]
    procedure De_Enum_Filter_Shapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('setrange enum typed', EnumOutcome(0));
        Observer.Observe('copyfilter dec with enum filter', EnumOutcome(1));
        Observer.Observe('setrecfilter enum key', EnumOutcome(2));
        Observer.Finish();
    end;

    // Observation form: the format-string shorthand `<@5,1@>` at length 7 for values that round to the same text.
    [Test]
    procedure De_Format_String_Length7_Values()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('13.6 len7', Format(13.6, 7, '<@5,1@>'));
        Observer.Observe('13.56 len7', Format(13.56, 7, '<@5,1@>'));
        Observer.Observe('13.5671 len7', Format(13.5671, 7, '<@5,1@>'));
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryBoolSetRange(var R: Record "LT SC Probe Filters"; var Out: Text)
    begin
        R.SetRange(Flag, true);
        Out := R.GetFilter(Flag);
    end;

    [TryFunction]
    local procedure TrySetViewBool(var R: Record "LT SC Probe Filters"; View: Text; var Out: Text)
    begin
        R.SetView(View);
        Out := R.GetFilter(Flag);
    end;

    [TryFunction]
    local procedure TrySetViewDec(var R: Record "LT SC Probe Filters"; View: Text; var Out: Text)
    begin
        R.SetView(View);
        Out := R.GetFilter(Dec);
    end;

    [TryFunction]
    local procedure TrySetViewInt(var R: Record "LT SC Probe Filters"; View: Text; var Out: Text)
    begin
        R.SetView(View);
        Out := R.GetFilter(No);
    end;

    [TryFunction]
    local procedure TryIntKeyRecFilter(var R: Record "LT SC Probe Filters"; NoValue: Integer; var Out: Text)
    begin
        R.No := NoValue;
        R.SetRecFilter();
        Out := R.GetFilters();
    end;

    [TryFunction]
    local procedure TryBoolKeyRecFilter(var R: Record "LT SC Probe Bool Key"; Value: Boolean; var Out: Text)
    begin
        R.Flag := Value;
        R.SetRecFilter();
        Out := R.GetFilters();
    end;

    [TryFunction]
    local procedure TrySetViewText(var R: Record "LT SC Probe Text"; View: Text; var Out: Text)
    begin
        R.SetView(View);
        Out := R.GetFilter("Text Field");
    end;

    [TryFunction]
    local procedure TryCopyFiltersText(var Src: Record "LT SC Probe Text"; var Dst: Record "LT SC Probe Text"; var Out: Text)
    begin
        Dst.CopyFilters(Src);
        Out := Dst.GetFilter("Text Field");
    end;

    [TryFunction]
    local procedure TrySetViewCode(var R: Record "LT SC Probe Code"; View: Text; var Out: Text)
    begin
        R.SetView(View);
        Out := R.GetFilter("Code Field");
    end;

    [TryFunction]
    local procedure TrySetViewOption(var R: Record "LT SC Probe Code"; View: Text; var Out: Text)
    begin
        R.SetView(View);
        Out := R.GetFilter("Option Field");
    end;

    [TryFunction]
    local procedure TryCopyFiltersCode(var Src: Record "LT SC Probe Code"; var Dst: Record "LT SC Probe Code"; var Out: Text)
    begin
        Dst.CopyFilters(Src);
        Out := Dst.GetFilter("Code Field");
    end;

    local procedure Bool1031Outcome(Op: Text): Text
    var
        R: Record "LT SC Probe Filters";
        T: Record "LT SC Probe Filters";
        V, Out: Text;
        Done: Boolean;
    begin
        GlobalLanguage(1031);
        ClearLastError();
        case Op of
            'setfilter Ja':
                begin
                    Done := TryBoolSet(R, 'Ja');
                    if Done then
                        Done := TryBoolGetFilter(R, Out);
                end;
            'setfilter Nein':
                begin
                    Done := TryBoolSet(R, 'Nein');
                    if Done then
                        Done := TryBoolGetFilter(R, Out);
                end;
            'setrange true':
                Done := TryBoolSetRange(R, Out);
            'getfilters':
                begin
                    R.SetFilter(Flag, 'Ja');
                    Done := TryBoolGetFilters(R, Out);
                end;
            'getview':
                begin
                    R.SetFilter(Flag, 'Ja');
                    Done := TryBoolGetView(R, Out);
                end;
            'setview':
                begin
                    R.SetFilter(Flag, 'Ja');
                    V := R.GetView();
                    Done := TrySetViewBool(R, V, Out);
                    if Done then
                        Out := 'view|' + V + '|getfilter|' + Out;
                end;
            'copyfilter':
                begin
                    R.SetFilter(Flag, 'Ja');
                    Done := TryBoolCopyFilter(R, T, Out);
                end;
            'copyfilters':
                begin
                    R.SetFilter(Flag, 'Ja');
                    Done := TryBoolCopyFilters(R, T, Out);
                end;
        end;
        if Done then
            exit('ok|' + Out);
        exit('error|' + GetLastErrorText());
    end;

    local procedure BoolKeyOutcome(Value: Boolean): Text
    var
        K: Record "LT SC Probe Bool Key";
        Out: Text;
    begin
        GlobalLanguage(1031);
        ClearLastError();
        if TryBoolKeyRecFilter(K, Value, Out) then
            exit('ok|' + Out);
        exit('error|' + GetLastErrorText());
    end;

    local procedure DecViewOutcome(Op: Text): Text
    var
        R: Record "LT SC Probe Filters";
        T: Record "LT SC Probe Filters";
        V, Out: Text;
        Done: Boolean;
    begin
        GlobalLanguage(1031);
        ClearLastError();
        R.SetFilter(Dec, '>20,5');
        case Op of
            'getfilters':
                Done := TryBoolGetFilters(R, Out);
            'getview':
                Done := TryBoolGetView(R, Out);
            'setview':
                begin
                    V := R.GetView();
                    Done := TrySetViewDec(R, V, Out);
                    if Done then
                        Out := 'view|' + V + '|getfilter|' + Out;
                end;
            'setview point':
                begin
                    R.Reset();
                    Done := TrySetViewDec(R, 'WHERE(Dec=FILTER(>20.5))', Out);
                end;
            'copyfilters':
                Done := TryBoolCopyFilters(R, T, Out);
            'copyfilter':
                Done := TryBoolCopyFilter(R, T, Out);
            'int getfilters':
                begin
                    R.Reset();
                    R.SetFilter(No, '1..5');
                    Done := TryBoolGetFilters(R, Out);
                end;
            'int getview':
                begin
                    R.Reset();
                    R.SetFilter(No, '1..5');
                    Done := TryBoolGetView(R, Out);
                end;
            'int setview':
                begin
                    R.Reset();
                    R.SetFilter(No, '1..5');
                    V := R.GetView();
                    Done := TrySetViewInt(R, V, Out);
                    if Done then
                        Out := 'view|' + V + '|getfilter|' + Out;
                end;
            'setrecfilter int key':
                Done := TryIntKeyRecFilter(R, 7, Out);
        end;
        if Done then
            exit('ok|' + Out);
        exit('error|' + GetLastErrorText());
    end;

    // Observation form: the served Boolean filter cells in language 1031 and the view, filter-list, copy and
    // SetRecFilter cells of the other served types (Decimal view text with a point).
    [Test]
    procedure De_Boolean_And_View_Filter_Cells()
    var
        Observer: Codeunit "Probe Observer";
        TX: Record "LT SC Probe Text";
        TX2: Record "LT SC Probe Text";
        C: Record "LT SC Probe Code";
        C2: Record "LT SC Probe Code";
        V, Out: Text;
    begin
        Observer.Observe('1031 bool setfilter Ja', Bool1031Outcome('setfilter Ja'));
        Observer.Observe('1031 bool setfilter Nein', Bool1031Outcome('setfilter Nein'));
        Observer.Observe('1031 bool setrange true', Bool1031Outcome('setrange true'));
        Observer.Observe('1031 bool getfilters', Bool1031Outcome('getfilters'));
        Observer.Observe('1031 bool getview', Bool1031Outcome('getview'));
        Observer.Observe('1031 bool setview', Bool1031Outcome('setview'));
        Observer.Observe('1031 bool copyfilter', Bool1031Outcome('copyfilter'));
        Observer.Observe('1031 bool copyfilters', Bool1031Outcome('copyfilters'));
        Observer.Observe('1031 bool setrecfilter true', BoolKeyOutcome(true));
        Observer.Observe('1031 bool setrecfilter false', BoolKeyOutcome(false));

        Observer.Observe('1031 dec getfilters', DecViewOutcome('getfilters'));
        Observer.Observe('1031 dec getview', DecViewOutcome('getview'));
        Observer.Observe('1031 dec setview', DecViewOutcome('setview'));
        Observer.Observe('1031 dec setview point', DecViewOutcome('setview point'));
        Observer.Observe('1031 dec copyfilters', DecViewOutcome('copyfilters'));
        Observer.Observe('1031 dec copyfilter', DecViewOutcome('copyfilter'));
        Observer.Observe('1031 int getfilters', DecViewOutcome('int getfilters'));
        Observer.Observe('1031 int getview', DecViewOutcome('int getview'));
        Observer.Observe('1031 int setview', DecViewOutcome('int setview'));
        Observer.Observe('1031 int setrecfilter key', DecViewOutcome('setrecfilter int key'));

        GlobalLanguage(1031);
        TX.SetFilter("Text Field", 'A*');
        Observer.Observe('1031 text getfilters', TX.GetFilters());
        Observer.Observe('1031 text getview', TX.GetView());
        V := TX.GetView();
        ClearLastError();
        if TrySetViewText(TX, V, Out) then
            Out := 'set ok|' + Out
        else
            Out := 'set error|' + GetLastErrorText();
        Observer.Observe('1031 text setview', Out);
        ClearLastError();
        if TryCopyFiltersText(TX, TX2, Out) then
            Out := 'copy ok|' + Out
        else
            Out := 'copy error|' + GetLastErrorText();
        Observer.Observe('1031 text copyfilters', Out);

        C.SetFilter("Code Field", 'B*');
        Observer.Observe('1031 code getfilters', C.GetFilters());
        Observer.Observe('1031 code getview', C.GetView());
        V := C.GetView();
        ClearLastError();
        if TrySetViewCode(C, V, Out) then
            Out := 'set ok|' + Out
        else
            Out := 'set error|' + GetLastErrorText();
        Observer.Observe('1031 code setview', Out);
        ClearLastError();
        if TryCopyFiltersCode(C, C2, Out) then
            Out := 'copy ok|' + Out
        else
            Out := 'copy error|' + GetLastErrorText();
        Observer.Observe('1031 code copyfilters', Out);
        C.Reset();
        C.SetRange("Guid Field", 'C0A1BDFA-0000-0000-0000-545553545553');
        Observer.Observe('1031 guid getfilters', C.GetFilters());
        Observer.Observe('1031 guid getview', C.GetView());
        C.Reset();
        C.SetFilter("Option Field", 'System');
        Observer.Observe('1031 option getfilters', C.GetFilters());
        Observer.Observe('1031 option getview', C.GetView());
        V := C.GetView();
        ClearLastError();
        if TrySetViewOption(C, V, Out) then
            Out := 'set ok|' + Out
        else
            Out := 'set error|' + GetLastErrorText();
        Observer.Observe('1031 option setview', Out);
        Observer.Finish();
    end;
}

// local object: the probe's typed fields; no shared fixture row carries Text, Code, Guid, Option, DateTime, Integer,
// Date and Enum fields together.
table 71604 "LT SC Probe Text"
{
    Caption = 'SC Probe Text';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Text Field"; Text[50]) { }
    }
}

// local object: the Code, Guid and Option filter cells.
table 71605 "LT SC Probe Code"
{
    Caption = 'SC Probe Code';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code Field"; Code[20]) { }
        field(2; "Guid Field"; Guid) { }
        field(3; "Option Field"; Option)
        {
            OptionMembers = System,User;
        }
    }
}

// local object: the DateTime filter cells.
table 71606 "LT SC Probe DateTime"
{
    Caption = 'SC Probe DateTime';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "DateTime Field"; DateTime) { }
    }
}

// local object: the Integer filter cells.
table 71607 "LT SC Probe Integer"
{
    Caption = 'SC Probe Integer';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Integer Field"; Integer) { }
    }
}

// local object: the Date filter cells.
table 71608 "LT SC Probe Date"
{
    Caption = 'SC Probe Date';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Date Field"; Date) { }
    }
}

// local object: the enum whose member name the Enum filter cell reads.
enum 71609 "LT SC Kind"
{
    Extensible = true;

    value(0; System) { Caption = 'System'; }
}

// local object: the Enum filter cell.
table 71614 "LT SC Probe Enum"
{
    Caption = 'SC Probe Enum';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Enum Field"; Enum "LT SC Kind") { }
    }
}


// local object: the Option Evaluate cells (variable, direct field and FieldRef without an OptionCaption).
table 71620 "LT SC Probe Option"
{
    Caption = 'SC Probe Option';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
        field(2; "Option Field"; Option)
        {
            OptionMembers = " ",Draft,Active;
        }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

// local object: the Decimal, Boolean and Enum filter shapes of the round-4 cells.
table 71664 "LT SC Probe Filters"
{
    Caption = 'SC Probe Filters';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
        field(2; Dec; Decimal) { }
        field(3; Dec2; Decimal) { }
        field(4; Flag; Boolean) { }
        field(5; Flag2; Boolean) { }
        field(6; Kind; Enum "LT SC Kind") { }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

// local object: the Enum primary key for the SetRecFilter cell.
table 71665 "LT SC Probe Enum Key"
{
    Caption = 'SC Probe Enum Key';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Enum "LT SC Kind") { }
        field(2; No; Integer) { }
    }

    keys
    {
        key(PK; Kind) { Clustered = true; }
    }
}

// local object: the Boolean primary key for the SetRecFilter cell.
table 71666 "LT SC Probe Bool Key"
{
    Caption = 'SC Probe Bool Key';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Flag) { Clustered = true; }
    }
}
