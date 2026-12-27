// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe (al-runner issue 8475, runner pull request 10708): Evaluate into a Time of a text that mixes letters and digits, with the session language
//   set to en-US (1033) and WorkDate set to 2031-08-19, both put back (letters and missing parts of a date come from WorkDate or Today). The reporter's sentence 'Claims must be made within 14 days' and pieces of it; letters before, after and between
//   digit groups; letters that BC may read as date words or formula letters (t, w, c, d, m, y, q, today) next to digits; letters with the
//   separators - / : . and blank; texts of a valid form with a letter added. Each text is observed four ways, named <text>|ret, |stm, |ret9, |stm9:
//   ret = the Boolean-return form (the return value, then the variable written with Format(V, 0, 9); the variable starts as 040506T),
//   stm = the statement form (result unused, inside a TryFunction: ok and the value, or the error text, the error code and the variable),
//   ret9 and stm9 = the same two with format number 9.
// Existing pins this file does not repeat: datatypes/system/evaluate/EvalLastError.al (x, garbage), datatypes/datetime/data-type/EvalShortUsDate.al (US short dates).
// BC versions: 27.5, 28.5, 29.0

codeunit 74479 "LT Eval Mixed Time"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryEval(Txt: Text; var V: Time)
    begin
        Evaluate(V, Txt);
    end;

    [TryFunction]
    local procedure TryEval9(Txt: Text; var V: Time)
    begin
        Evaluate(V, Txt, 9);
    end;

    // The value in the xml format; a part that is today's date (the text t or today) is shown as <Today>, so the run date does not matter.
    local procedure Fmt(V: Time): Text
    begin
        if Abs(V - Time()) < 60000 then
            exit('<Now>');
        exit(Format(V, 0, 9));
    end;

    local procedure ErrTail(): Text
    begin
        exit('err:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Ret(Txt: Text): Text
    var
        V: Time;
        Ok: Boolean;
    begin
        V := 040506T;
        Ok := Evaluate(V, Txt);
        exit(Format(Ok) + '|' + Fmt(V));
    end;

    local procedure Ret9(Txt: Text): Text
    var
        V: Time;
        Ok: Boolean;
    begin
        V := 040506T;
        Ok := Evaluate(V, Txt, 9);
        exit(Format(Ok) + '|' + Fmt(V));
    end;

    local procedure Stm(Txt: Text): Text
    var
        V: Time;
    begin
        V := 040506T;
        ClearLastError();
        if TryEval(Txt, V) then
            exit('ok|' + Fmt(V));
        exit(ErrTail() + '|' + Fmt(V));
    end;

    local procedure Stm9(Txt: Text): Text
    var
        V: Time;
    begin
        V := 040506T;
        ClearLastError();
        if TryEval9(Txt, V) then
            exit('ok|' + Fmt(V));
        exit(ErrTail() + '|' + Fmt(V));
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Txt: Text)
    begin
        Observer.Observe(Txt + '|ret', Ret(Txt));
        Observer.Observe(Txt + '|stm', Stm(Txt));
        Observer.Observe(Txt + '|ret9', Ret9(Txt));
        Observer.Observe(Txt + '|stm9', Stm9(Txt));
    end;

    [Test]
    procedure Time_ReporterSentence()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'Claims must be made within 14 days');
        Cell(Observer, 'Claims must be made within 14');
        Cell(Observer, '14 days');
        Cell(Observer, 'days 14');
        Cell(Observer, 'within 14 days');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('Claims must be made within 14 days|ret', 'No|04:05:06');
        Observer.Expect('Claims must be made within 14 days|stm', 'err:The value "Claims must be made within 14 days" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Claims must be made within 14 days|ret9', 'No|04:05:06');
        Observer.Expect('Claims must be made within 14 days|stm9', 'err:The value "Claims must be made within 14 days" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Claims must be made within 14|ret', 'No|04:05:06');
        Observer.Expect('Claims must be made within 14|stm', 'err:The value "Claims must be made within 14" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Claims must be made within 14|ret9', 'No|04:05:06');
        Observer.Expect('Claims must be made within 14|stm9', 'err:The value "Claims must be made within 14" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('14 days|ret', 'No|04:05:06');
        Observer.Expect('14 days|stm', 'err:The value "14 days" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('14 days|ret9', 'No|04:05:06');
        Observer.Expect('14 days|stm9', 'err:The value "14 days" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('days 14|ret', 'No|04:05:06');
        Observer.Expect('days 14|stm', 'err:The value "days 14" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('days 14|ret9', 'No|04:05:06');
        Observer.Expect('days 14|stm9', 'err:The value "days 14" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('within 14 days|ret', 'No|04:05:06');
        Observer.Expect('within 14 days|stm', 'err:The value "within 14 days" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('within 14 days|ret9', 'No|04:05:06');
        Observer.Expect('within 14 days|stm9', 'err:The value "within 14 days" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_LettersBeforeDigits()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'a12');
        Cell(Observer, 'a1');
        Cell(Observer, 'ab12');
        Cell(Observer, 'abc123');
        Cell(Observer, 'a1230');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('a12|ret', 'No|04:05:06');
        Observer.Expect('a12|stm', 'err:The value "a12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a12|ret9', 'No|04:05:06');
        Observer.Expect('a12|stm9', 'err:The value "a12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a1|ret', 'No|04:05:06');
        Observer.Expect('a1|stm', 'err:The value "a1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a1|ret9', 'No|04:05:06');
        Observer.Expect('a1|stm9', 'err:The value "a1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab12|ret', 'No|04:05:06');
        Observer.Expect('ab12|stm', 'err:The value "ab12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab12|ret9', 'No|04:05:06');
        Observer.Expect('ab12|stm9', 'err:The value "ab12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('abc123|ret', 'No|04:05:06');
        Observer.Expect('abc123|stm', 'err:The value "abc123" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('abc123|ret9', 'No|04:05:06');
        Observer.Expect('abc123|stm9', 'err:The value "abc123" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a1230|ret', 'No|04:05:06');
        Observer.Expect('a1230|stm', 'err:The value "a1230" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a1230|ret9', 'No|04:05:06');
        Observer.Expect('a1230|stm9', 'err:The value "a1230" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_DigitsBeforeLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12a');
        Cell(Observer, '1a');
        Cell(Observer, '12ab');
        Cell(Observer, '123abc');
        Cell(Observer, '1230a');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12a|ret', 'Yes|00:00:00');
        Observer.Expect('12a|stm', 'ok|00:00:00');
        Observer.Expect('12a|ret9', 'No|04:05:06');
        Observer.Expect('12a|stm9', 'err:The value "12a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1a|ret', 'Yes|01:00:00');
        Observer.Expect('1a|stm', 'ok|01:00:00');
        Observer.Expect('1a|ret9', 'No|04:05:06');
        Observer.Expect('1a|stm9', 'err:The value "1a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12ab|ret', 'No|04:05:06');
        Observer.Expect('12ab|stm', 'err:The value "12ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12ab|ret9', 'No|04:05:06');
        Observer.Expect('12ab|stm9', 'err:The value "12ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('123abc|ret', 'No|04:05:06');
        Observer.Expect('123abc|stm', 'err:The value "123abc" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('123abc|ret9', 'No|04:05:06');
        Observer.Expect('123abc|stm9', 'err:The value "123abc" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1230a|ret', 'Yes|00:30:00');
        Observer.Expect('1230a|stm', 'ok|00:30:00');
        Observer.Expect('1230a|ret9', 'No|04:05:06');
        Observer.Expect('1230a|stm9', 'err:The value "1230a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_LettersBetweenDigits()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '1a2');
        Cell(Observer, '12ab34');
        Cell(Observer, '1a2b3');
        Cell(Observer, '12a34');
        Cell(Observer, '1ab2');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('1a2|ret', 'Yes|01:02:00');
        Observer.Expect('1a2|stm', 'ok|01:02:00');
        Observer.Expect('1a2|ret9', 'No|04:05:06');
        Observer.Expect('1a2|stm9', 'err:The value "1a2" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12ab34|ret', 'Yes|12:34:00');
        Observer.Expect('12ab34|stm', 'ok|12:34:00');
        Observer.Expect('12ab34|ret9', 'No|04:05:06');
        Observer.Expect('12ab34|stm9', 'err:The value "12ab34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1a2b3|ret', 'Yes|01:02:03');
        Observer.Expect('1a2b3|stm', 'ok|01:02:03');
        Observer.Expect('1a2b3|ret9', 'No|04:05:06');
        Observer.Expect('1a2b3|stm9', 'err:The value "1a2b3" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12a34|ret', 'Yes|12:34:00');
        Observer.Expect('12a34|stm', 'ok|12:34:00');
        Observer.Expect('12a34|ret9', 'No|04:05:06');
        Observer.Expect('12a34|stm9', 'err:The value "12a34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1ab2|ret', 'Yes|01:02:00');
        Observer.Expect('1ab2|stm', 'ok|01:02:00');
        Observer.Expect('1ab2|ret9', 'No|04:05:06');
        Observer.Expect('1ab2|stm9', 'err:The value "1ab2" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_TodayWords()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 't');
        Cell(Observer, 'T');
        Cell(Observer, 'today');
        Cell(Observer, 'TODAY');
        Cell(Observer, 't1');
        Cell(Observer, '1t');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('t|ret', 'Yes|<Now>');
        Observer.Expect('t|stm', 'ok|<Now>');
        Observer.Expect('t|ret9', 'No|04:05:06');
        Observer.Expect('t|stm9', 'err:The value "t" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('T|ret', 'Yes|<Now>');
        Observer.Expect('T|stm', 'ok|<Now>');
        Observer.Expect('T|ret9', 'No|04:05:06');
        Observer.Expect('T|stm9', 'err:The value "T" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('today|ret', 'No|04:05:06');
        Observer.Expect('today|stm', 'err:The value "today" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('today|ret9', 'No|04:05:06');
        Observer.Expect('today|stm9', 'err:The value "today" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('TODAY|ret', 'No|04:05:06');
        Observer.Expect('TODAY|stm', 'err:The value "TODAY" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('TODAY|ret9', 'No|04:05:06');
        Observer.Expect('TODAY|stm9', 'err:The value "TODAY" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('t1|ret', 'No|04:05:06');
        Observer.Expect('t1|stm', 'err:The value "t1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('t1|ret9', 'No|04:05:06');
        Observer.Expect('t1|stm9', 'err:The value "t1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1t|ret', 'No|04:05:06');
        Observer.Expect('1t|stm', 'err:The value "1t" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1t|ret9', 'No|04:05:06');
        Observer.Expect('1t|stm9', 'err:The value "1t" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_TodayWordsDigits()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'today1');
        Cell(Observer, '1today');
        Cell(Observer, 'today12');
        Cell(Observer, '12today');
        Cell(Observer, 'tt');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('today1|ret', 'No|04:05:06');
        Observer.Expect('today1|stm', 'err:The value "today1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('today1|ret9', 'No|04:05:06');
        Observer.Expect('today1|stm9', 'err:The value "today1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1today|ret', 'No|04:05:06');
        Observer.Expect('1today|stm', 'err:The value "1today" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1today|ret9', 'No|04:05:06');
        Observer.Expect('1today|stm9', 'err:The value "1today" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('today12|ret', 'No|04:05:06');
        Observer.Expect('today12|stm', 'err:The value "today12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('today12|ret9', 'No|04:05:06');
        Observer.Expect('today12|stm9', 'err:The value "today12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12today|ret', 'No|04:05:06');
        Observer.Expect('12today|stm', 'err:The value "12today" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12today|ret9', 'No|04:05:06');
        Observer.Expect('12today|stm9', 'err:The value "12today" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('tt|ret', 'No|04:05:06');
        Observer.Expect('tt|stm', 'err:The value "tt" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('tt|ret9', 'No|04:05:06');
        Observer.Expect('tt|stm9', 'err:The value "tt" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersW()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'w');
        Cell(Observer, 'W');
        Cell(Observer, 'w1');
        Cell(Observer, '1w');
        Cell(Observer, 'w12');
        Cell(Observer, '12w');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('w|ret', 'No|04:05:06');
        Observer.Expect('w|stm', 'err:The value "w" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('w|ret9', 'No|04:05:06');
        Observer.Expect('w|stm9', 'err:The value "w" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('W|ret', 'No|04:05:06');
        Observer.Expect('W|stm', 'err:The value "W" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('W|ret9', 'No|04:05:06');
        Observer.Expect('W|stm9', 'err:The value "W" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('w1|ret', 'No|04:05:06');
        Observer.Expect('w1|stm', 'err:The value "w1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('w1|ret9', 'No|04:05:06');
        Observer.Expect('w1|stm9', 'err:The value "w1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1w|ret', 'No|04:05:06');
        Observer.Expect('1w|stm', 'err:The value "1w" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1w|ret9', 'No|04:05:06');
        Observer.Expect('1w|stm9', 'err:The value "1w" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('w12|ret', 'No|04:05:06');
        Observer.Expect('w12|stm', 'err:The value "w12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('w12|ret9', 'No|04:05:06');
        Observer.Expect('w12|stm9', 'err:The value "w12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12w|ret', 'No|04:05:06');
        Observer.Expect('12w|stm', 'err:The value "12w" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12w|ret9', 'No|04:05:06');
        Observer.Expect('12w|stm9', 'err:The value "12w" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersC()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'c');
        Cell(Observer, 'c1');
        Cell(Observer, '1c');
        Cell(Observer, 'cm');
        Cell(Observer, 'cm1');
        Cell(Observer, '1cm');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('c|ret', 'No|04:05:06');
        Observer.Expect('c|stm', 'err:The value "c" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('c|ret9', 'No|04:05:06');
        Observer.Expect('c|stm9', 'err:The value "c" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('c1|ret', 'No|04:05:06');
        Observer.Expect('c1|stm', 'err:The value "c1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('c1|ret9', 'No|04:05:06');
        Observer.Expect('c1|stm9', 'err:The value "c1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1c|ret', 'No|04:05:06');
        Observer.Expect('1c|stm', 'err:The value "1c" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1c|ret9', 'No|04:05:06');
        Observer.Expect('1c|stm9', 'err:The value "1c" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cm|ret', 'No|04:05:06');
        Observer.Expect('cm|stm', 'err:The value "cm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cm|ret9', 'No|04:05:06');
        Observer.Expect('cm|stm9', 'err:The value "cm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cm1|ret', 'No|04:05:06');
        Observer.Expect('cm1|stm', 'err:The value "cm1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cm1|ret9', 'No|04:05:06');
        Observer.Expect('cm1|stm9', 'err:The value "cm1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1cm|ret', 'No|04:05:06');
        Observer.Expect('1cm|stm', 'err:The value "1cm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1cm|ret9', 'No|04:05:06');
        Observer.Expect('1cm|stm9', 'err:The value "1cm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersCQY()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'cq');
        Cell(Observer, 'cy');
        Cell(Observer, 'cw');
        Cell(Observer, 'cd');
        Cell(Observer, 'wd');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('cq|ret', 'No|04:05:06');
        Observer.Expect('cq|stm', 'err:The value "cq" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cq|ret9', 'No|04:05:06');
        Observer.Expect('cq|stm9', 'err:The value "cq" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cy|ret', 'No|04:05:06');
        Observer.Expect('cy|stm', 'err:The value "cy" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cy|ret9', 'No|04:05:06');
        Observer.Expect('cy|stm9', 'err:The value "cy" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cw|ret', 'No|04:05:06');
        Observer.Expect('cw|stm', 'err:The value "cw" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cw|ret9', 'No|04:05:06');
        Observer.Expect('cw|stm9', 'err:The value "cw" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cd|ret', 'No|04:05:06');
        Observer.Expect('cd|stm', 'err:The value "cd" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('cd|ret9', 'No|04:05:06');
        Observer.Expect('cd|stm9', 'err:The value "cd" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('wd|ret', 'No|04:05:06');
        Observer.Expect('wd|stm', 'err:The value "wd" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('wd|ret9', 'No|04:05:06');
        Observer.Expect('wd|stm9', 'err:The value "wd" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersD()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'd');
        Cell(Observer, 'D');
        Cell(Observer, 'd1');
        Cell(Observer, '1d');
        Cell(Observer, 'd12');
        Cell(Observer, '12d');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('d|ret', 'No|04:05:06');
        Observer.Expect('d|stm', 'err:The value "d" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('d|ret9', 'No|04:05:06');
        Observer.Expect('d|stm9', 'err:The value "d" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('D|ret', 'No|04:05:06');
        Observer.Expect('D|stm', 'err:The value "D" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('D|ret9', 'No|04:05:06');
        Observer.Expect('D|stm9', 'err:The value "D" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('d1|ret', 'No|04:05:06');
        Observer.Expect('d1|stm', 'err:The value "d1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('d1|ret9', 'No|04:05:06');
        Observer.Expect('d1|stm9', 'err:The value "d1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1d|ret', 'No|04:05:06');
        Observer.Expect('1d|stm', 'err:The value "1d" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1d|ret9', 'No|04:05:06');
        Observer.Expect('1d|stm9', 'err:The value "1d" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('d12|ret', 'No|04:05:06');
        Observer.Expect('d12|stm', 'err:The value "d12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('d12|ret9', 'No|04:05:06');
        Observer.Expect('d12|stm9', 'err:The value "d12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12d|ret', 'No|04:05:06');
        Observer.Expect('12d|stm', 'err:The value "12d" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12d|ret9', 'No|04:05:06');
        Observer.Expect('12d|stm9', 'err:The value "12d" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersM()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'm');
        Cell(Observer, 'M');
        Cell(Observer, 'm1');
        Cell(Observer, '1m');
        Cell(Observer, 'm12');
        Cell(Observer, '12m');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('m|ret', 'No|04:05:06');
        Observer.Expect('m|stm', 'err:The value "m" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('m|ret9', 'No|04:05:06');
        Observer.Expect('m|stm9', 'err:The value "m" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('M|ret', 'No|04:05:06');
        Observer.Expect('M|stm', 'err:The value "M" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('M|ret9', 'No|04:05:06');
        Observer.Expect('M|stm9', 'err:The value "M" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('m1|ret', 'No|04:05:06');
        Observer.Expect('m1|stm', 'err:The value "m1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('m1|ret9', 'No|04:05:06');
        Observer.Expect('m1|stm9', 'err:The value "m1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1m|ret', 'No|04:05:06');
        Observer.Expect('1m|stm', 'err:The value "1m" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1m|ret9', 'No|04:05:06');
        Observer.Expect('1m|stm9', 'err:The value "1m" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('m12|ret', 'No|04:05:06');
        Observer.Expect('m12|stm', 'err:The value "m12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('m12|ret9', 'No|04:05:06');
        Observer.Expect('m12|stm9', 'err:The value "m12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12m|ret', 'No|04:05:06');
        Observer.Expect('12m|stm', 'err:The value "12m" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12m|ret9', 'No|04:05:06');
        Observer.Expect('12m|stm9', 'err:The value "12m" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersY()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'y');
        Cell(Observer, 'Y');
        Cell(Observer, 'y1');
        Cell(Observer, '1y');
        Cell(Observer, 'y12');
        Cell(Observer, '12y');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('y|ret', 'No|04:05:06');
        Observer.Expect('y|stm', 'err:The value "y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('y|ret9', 'No|04:05:06');
        Observer.Expect('y|stm9', 'err:The value "y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Y|ret', 'No|04:05:06');
        Observer.Expect('Y|stm', 'err:The value "Y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Y|ret9', 'No|04:05:06');
        Observer.Expect('Y|stm9', 'err:The value "Y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('y1|ret', 'No|04:05:06');
        Observer.Expect('y1|stm', 'err:The value "y1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('y1|ret9', 'No|04:05:06');
        Observer.Expect('y1|stm9', 'err:The value "y1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1y|ret', 'No|04:05:06');
        Observer.Expect('1y|stm', 'err:The value "1y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1y|ret9', 'No|04:05:06');
        Observer.Expect('1y|stm9', 'err:The value "1y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('y12|ret', 'No|04:05:06');
        Observer.Expect('y12|stm', 'err:The value "y12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('y12|ret9', 'No|04:05:06');
        Observer.Expect('y12|stm9', 'err:The value "y12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12y|ret', 'No|04:05:06');
        Observer.Expect('12y|stm', 'err:The value "12y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12y|ret9', 'No|04:05:06');
        Observer.Expect('12y|stm9', 'err:The value "12y" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_FormulaLettersQ()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'q');
        Cell(Observer, 'Q');
        Cell(Observer, 'q1');
        Cell(Observer, '1q');
        Cell(Observer, 'q12');
        Cell(Observer, '12q');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('q|ret', 'No|04:05:06');
        Observer.Expect('q|stm', 'err:The value "q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('q|ret9', 'No|04:05:06');
        Observer.Expect('q|stm9', 'err:The value "q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Q|ret', 'No|04:05:06');
        Observer.Expect('Q|stm', 'err:The value "Q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('Q|ret9', 'No|04:05:06');
        Observer.Expect('Q|stm9', 'err:The value "Q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('q1|ret', 'No|04:05:06');
        Observer.Expect('q1|stm', 'err:The value "q1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('q1|ret9', 'No|04:05:06');
        Observer.Expect('q1|stm9', 'err:The value "q1" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1q|ret', 'No|04:05:06');
        Observer.Expect('1q|stm', 'err:The value "1q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('1q|ret9', 'No|04:05:06');
        Observer.Expect('1q|stm9', 'err:The value "1q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('q12|ret', 'No|04:05:06');
        Observer.Expect('q12|stm', 'err:The value "q12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('q12|ret9', 'No|04:05:06');
        Observer.Expect('q12|stm9', 'err:The value "q12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12q|ret', 'No|04:05:06');
        Observer.Expect('12q|stm', 'err:The value "12q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12q|ret9', 'No|04:05:06');
        Observer.Expect('12q|stm9', 'err:The value "12q" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_SeparatorsDash()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12-ab-34');
        Cell(Observer, 'ab-12-34');
        Cell(Observer, '12-34-ab');
        Cell(Observer, '12-a-34');
        Cell(Observer, 'a-1-20');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12-ab-34|ret', 'Yes|12:34:00');
        Observer.Expect('12-ab-34|stm', 'ok|12:34:00');
        Observer.Expect('12-ab-34|ret9', 'No|04:05:06');
        Observer.Expect('12-ab-34|stm9', 'err:The value "12-ab-34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab-12-34|ret', 'No|04:05:06');
        Observer.Expect('ab-12-34|stm', 'err:The value "ab-12-34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab-12-34|ret9', 'No|04:05:06');
        Observer.Expect('ab-12-34|stm9', 'err:The value "ab-12-34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12-34-ab|ret', 'No|04:05:06');
        Observer.Expect('12-34-ab|stm', 'err:The value "12-34-ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12-34-ab|ret9', 'No|04:05:06');
        Observer.Expect('12-34-ab|stm9', 'err:The value "12-34-ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12-a-34|ret', 'Yes|12:34:00');
        Observer.Expect('12-a-34|stm', 'ok|12:34:00');
        Observer.Expect('12-a-34|ret9', 'No|04:05:06');
        Observer.Expect('12-a-34|stm9', 'err:The value "12-a-34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a-1-20|ret', 'No|04:05:06');
        Observer.Expect('a-1-20|stm', 'err:The value "a-1-20" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a-1-20|ret9', 'No|04:05:06');
        Observer.Expect('a-1-20|stm9', 'err:The value "a-1-20" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_SeparatorsSlash()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12/a/2037');
        Cell(Observer, 'a/12/2037');
        Cell(Observer, '12/11/a');
        Cell(Observer, '12/a/11');
        Cell(Observer, 'ab/cd/ef');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12/a/2037|ret', 'Yes|12:20:37');
        Observer.Expect('12/a/2037|stm', 'ok|12:20:37');
        Observer.Expect('12/a/2037|ret9', 'No|04:05:06');
        Observer.Expect('12/a/2037|stm9', 'err:The value "12/a/2037" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a/12/2037|ret', 'No|04:05:06');
        Observer.Expect('a/12/2037|stm', 'err:The value "a/12/2037" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a/12/2037|ret9', 'No|04:05:06');
        Observer.Expect('a/12/2037|stm9', 'err:The value "a/12/2037" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12/11/a|ret', 'No|04:05:06');
        Observer.Expect('12/11/a|stm', 'err:The value "12/11/a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12/11/a|ret9', 'No|04:05:06');
        Observer.Expect('12/11/a|stm9', 'err:The value "12/11/a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12/a/11|ret', 'Yes|12:11:00');
        Observer.Expect('12/a/11|stm', 'ok|12:11:00');
        Observer.Expect('12/a/11|ret9', 'No|04:05:06');
        Observer.Expect('12/a/11|stm9', 'err:The value "12/a/11" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab/cd/ef|ret', 'No|04:05:06');
        Observer.Expect('ab/cd/ef|stm', 'err:The value "ab/cd/ef" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab/cd/ef|ret9', 'No|04:05:06');
        Observer.Expect('ab/cd/ef|stm9', 'err:The value "ab/cd/ef" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_SeparatorsColonDotBlank()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12:ab');
        Cell(Observer, 'ab:12');
        Cell(Observer, '12:ab:34');
        Cell(Observer, '12:34:ab');
        Cell(Observer, '12:3a');
        Cell(Observer, 'a:b');
        Cell(Observer, '12.ab.34');
        Cell(Observer, '12 ab 34');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12:ab|ret', 'No|04:05:06');
        Observer.Expect('12:ab|stm', 'err:The value "12:ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:ab|ret9', 'No|04:05:06');
        Observer.Expect('12:ab|stm9', 'err:The value "12:ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab:12|ret', 'No|04:05:06');
        Observer.Expect('ab:12|stm', 'err:The value "ab:12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('ab:12|ret9', 'No|04:05:06');
        Observer.Expect('ab:12|stm9', 'err:The value "ab:12" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:ab:34|ret', 'Yes|12:34:00');
        Observer.Expect('12:ab:34|stm', 'ok|12:34:00');
        Observer.Expect('12:ab:34|ret9', 'No|04:05:06');
        Observer.Expect('12:ab:34|stm9', 'err:The value "12:ab:34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:34:ab|ret', 'No|04:05:06');
        Observer.Expect('12:34:ab|stm', 'err:The value "12:34:ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:34:ab|ret9', 'No|04:05:06');
        Observer.Expect('12:34:ab|stm9', 'err:The value "12:34:ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:3a|ret', 'Yes|00:03:00');
        Observer.Expect('12:3a|stm', 'ok|00:03:00');
        Observer.Expect('12:3a|ret9', 'No|04:05:06');
        Observer.Expect('12:3a|stm9', 'err:The value "12:3a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a:b|ret', 'No|04:05:06');
        Observer.Expect('a:b|stm', 'err:The value "a:b" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a:b|ret9', 'No|04:05:06');
        Observer.Expect('a:b|stm9', 'err:The value "a:b" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12.ab.34|ret', 'Yes|12:34:00');
        Observer.Expect('12.ab.34|stm', 'ok|12:34:00');
        Observer.Expect('12.ab.34|ret9', 'No|04:05:06');
        Observer.Expect('12.ab.34|stm9', 'err:The value "12.ab.34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12 ab 34|ret', 'Yes|12:34:00');
        Observer.Expect('12 ab 34|stm', 'ok|12:34:00');
        Observer.Expect('12 ab 34|ret9', 'No|04:05:06');
        Observer.Expect('12 ab 34|stm9', 'err:The value "12 ab 34" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_ValidTimeWithLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12:30a');
        Cell(Observer, 'a12:30');
        Cell(Observer, '12:30 ab');
        Cell(Observer, '12:30 x');
        Cell(Observer, 'x 12:30');
        Cell(Observer, '12:30:45a');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12:30a|ret', 'Yes|00:30:00');
        Observer.Expect('12:30a|stm', 'ok|00:30:00');
        Observer.Expect('12:30a|ret9', 'No|04:05:06');
        Observer.Expect('12:30a|stm9', 'err:The value "12:30a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a12:30|ret', 'No|04:05:06');
        Observer.Expect('a12:30|stm', 'err:The value "a12:30" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('a12:30|ret9', 'No|04:05:06');
        Observer.Expect('a12:30|stm9', 'err:The value "a12:30" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 ab|ret', 'No|04:05:06');
        Observer.Expect('12:30 ab|stm', 'err:The value "12:30 ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 ab|ret9', 'No|04:05:06');
        Observer.Expect('12:30 ab|stm9', 'err:The value "12:30 ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 x|ret', 'No|04:05:06');
        Observer.Expect('12:30 x|stm', 'err:The value "12:30 x" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 x|ret9', 'No|04:05:06');
        Observer.Expect('12:30 x|stm9', 'err:The value "12:30 x" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('x 12:30|ret', 'No|04:05:06');
        Observer.Expect('x 12:30|stm', 'err:The value "x 12:30" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('x 12:30|ret9', 'No|04:05:06');
        Observer.Expect('x 12:30|stm9', 'err:The value "x 12:30" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30:45a|ret', 'Yes|00:30:45');
        Observer.Expect('12:30:45a|stm', 'ok|00:30:45');
        Observer.Expect('12:30:45a|ret9', 'No|04:05:06');
        Observer.Expect('12:30:45a|stm9', 'err:The value "12:30:45a" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_AmPmNeighbors()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12:30 am');
        Cell(Observer, '12:30 AM');
        Cell(Observer, '12:30 pm');
        Cell(Observer, '12:30 p');
        Cell(Observer, '12:30 xm');
        Cell(Observer, '12:30am');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12:30 am|ret', 'Yes|00:30:00');
        Observer.Expect('12:30 am|stm', 'ok|00:30:00');
        Observer.Expect('12:30 am|ret9', 'No|04:05:06');
        Observer.Expect('12:30 am|stm9', 'err:The value "12:30 am" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 AM|ret', 'Yes|00:30:00');
        Observer.Expect('12:30 AM|stm', 'ok|00:30:00');
        Observer.Expect('12:30 AM|ret9', 'No|04:05:06');
        Observer.Expect('12:30 AM|stm9', 'err:The value "12:30 AM" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 pm|ret', 'Yes|12:30:00');
        Observer.Expect('12:30 pm|stm', 'ok|12:30:00');
        Observer.Expect('12:30 pm|ret9', 'No|04:05:06');
        Observer.Expect('12:30 pm|stm9', 'err:The value "12:30 pm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 p|ret', 'Yes|12:30:00');
        Observer.Expect('12:30 p|stm', 'ok|12:30:00');
        Observer.Expect('12:30 p|ret9', 'No|04:05:06');
        Observer.Expect('12:30 p|stm9', 'err:The value "12:30 p" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 xm|ret', 'No|04:05:06');
        Observer.Expect('12:30 xm|stm', 'err:The value "12:30 xm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30 xm|ret9', 'No|04:05:06');
        Observer.Expect('12:30 xm|stm9', 'err:The value "12:30 xm" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30am|ret', 'Yes|00:30:00');
        Observer.Expect('12:30am|stm', 'ok|00:30:00');
        Observer.Expect('12:30am|ret9', 'No|04:05:06');
        Observer.Expect('12:30am|stm9', 'err:The value "12:30am" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Verify();
    end;








    [Test]
    procedure Time_XmlTimeWithLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12:30:45x');
        Cell(Observer, 'x12:30:45');
        Cell(Observer, '12:30:ab');
        Cell(Observer, '12:ab:45');
        Cell(Observer, '12:30:45Z');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12:30:45x|ret', 'No|04:05:06');
        Observer.Expect('12:30:45x|stm', 'err:The value "12:30:45x" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30:45x|ret9', 'No|04:05:06');
        Observer.Expect('12:30:45x|stm9', 'err:The value "12:30:45x" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('x12:30:45|ret', 'No|04:05:06');
        Observer.Expect('x12:30:45|stm', 'err:The value "x12:30:45" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('x12:30:45|ret9', 'No|04:05:06');
        Observer.Expect('x12:30:45|stm9', 'err:The value "x12:30:45" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30:ab|ret', 'No|04:05:06');
        Observer.Expect('12:30:ab|stm', 'err:The value "12:30:ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30:ab|ret9', 'No|04:05:06');
        Observer.Expect('12:30:ab|stm9', 'err:The value "12:30:ab" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:ab:45|ret', 'Yes|12:45:00');
        Observer.Expect('12:ab:45|stm', 'ok|12:45:00');
        Observer.Expect('12:ab:45|ret9', 'No|04:05:06');
        Observer.Expect('12:ab:45|stm9', 'err:The value "12:ab:45" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30:45Z|ret', 'No|04:05:06');
        Observer.Expect('12:30:45Z|stm', 'err:The value "12:30:45Z" can''t be evaluated into type Time.|Evaluate|04:05:06');
        Observer.Expect('12:30:45Z|ret9', 'Yes|12:30:45');
        Observer.Expect('12:30:45Z|stm9', 'ok|12:30:45');
        Observer.Verify();
    end;







}
