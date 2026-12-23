// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe (al-runner issue 8475, runner pull request 10708): Evaluate into a DateTime of a text that mixes letters and digits, with the session language
//   set to en-US (1033) and WorkDate set to 2031-08-19, both put back (letters and missing parts of a date come from WorkDate or Today). The reporter's sentence 'Claims must be made within 14 days' and pieces of it; letters before, after and between
//   digit groups; letters that BC may read as date words or formula letters (t, w, c, d, m, y, q, today) next to digits; letters with the
//   separators - / : . and blank; texts of a valid form with a letter added. Each text is observed four ways, named <text>|ret, |stm, |ret9, |stm9:
//   ret = the Boolean-return form (the return value, then the variable written with Format(V, 0, 9); the variable starts as CreateDateTime(20010302D, 040506T)),
//   stm = the statement form (result unused, inside a TryFunction: ok and the value, or the error text, the error code and the variable),
//   ret9 and stm9 = the same two with format number 9.
// Existing pins this file does not repeat: datatypes/system/evaluate/EvalLastError.al (x, garbage), datatypes/datetime/data-type/EvalShortUsDate.al (US short dates).
// BC versions: 27.5, 28.5, 29.0

codeunit 74480 "LT Eval Mixed DateTime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryEval(Txt: Text; var V: DateTime)
    begin
        Evaluate(V, Txt);
    end;

    [TryFunction]
    local procedure TryEval9(Txt: Text; var V: DateTime)
    begin
        Evaluate(V, Txt, 9);
    end;

    // The value in the xml format; a part that is today's date (the text t or today) is shown as <Today>, so the run date does not matter.
    local procedure Fmt(V: DateTime): Text
    begin
        exit(Format(V, 0, 9).Replace(Format(Today(), 0, 9), '<Today>'));
    end;

    local procedure ErrTail(): Text
    begin
        exit('err:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Ret(Txt: Text): Text
    var
        V: DateTime;
        Ok: Boolean;
    begin
        V := CreateDateTime(20010302D, 040506T);
        Ok := Evaluate(V, Txt);
        exit(Format(Ok) + '|' + Fmt(V));
    end;

    local procedure Ret9(Txt: Text): Text
    var
        V: DateTime;
        Ok: Boolean;
    begin
        V := CreateDateTime(20010302D, 040506T);
        Ok := Evaluate(V, Txt, 9);
        exit(Format(Ok) + '|' + Fmt(V));
    end;

    local procedure Stm(Txt: Text): Text
    var
        V: DateTime;
    begin
        V := CreateDateTime(20010302D, 040506T);
        ClearLastError();
        if TryEval(Txt, V) then
            exit('ok|' + Fmt(V));
        exit(ErrTail() + '|' + Fmt(V));
    end;

    local procedure Stm9(Txt: Text): Text
    var
        V: DateTime;
    begin
        V := CreateDateTime(20010302D, 040506T);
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
    procedure DateTime_ReporterSentence()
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
        Observer.Expect('Claims must be made within 14 days|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14 days|stm', 'err:The value "Claims must be made within 14 days" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14 days|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14 days|stm9', 'err:The value "Claims must be made within 14 days" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14|stm', 'err:The value "Claims must be made within 14" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Claims must be made within 14|stm9', 'err:The value "Claims must be made within 14" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('14 days|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('14 days|stm', 'err:The value "14 days" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('14 days|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('14 days|stm9', 'err:The value "14 days" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('days 14|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('days 14|stm', 'err:The value "days 14" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('days 14|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('days 14|stm9', 'err:The value "days 14" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('within 14 days|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('within 14 days|stm', 'err:The value "within 14 days" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('within 14 days|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('within 14 days|stm9', 'err:The value "within 14 days" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_LettersBeforeDigits()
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
        Cell(Observer, 'a2037');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('a12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a12|stm', 'err:The value "a12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a12|stm9', 'err:The value "a12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a1|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a1|stm', 'err:The value "a1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a1|stm9', 'err:The value "a1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab12|stm', 'err:The value "ab12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab12|stm9', 'err:The value "ab12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('abc123|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('abc123|stm', 'err:The value "abc123" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('abc123|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('abc123|stm9', 'err:The value "abc123" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a2037|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a2037|stm', 'err:The value "a2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a2037|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a2037|stm9', 'err:The value "a2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_DigitsBeforeLetters()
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
        Cell(Observer, '2037a');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12a|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12a|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12a|stm9', 'err:The value "12a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1a|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1a|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1a|stm9', 'err:The value "1a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12ab|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12ab|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12ab|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12ab|stm9', 'err:The value "12ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('123abc|ret', 'Yes|2031-12-03T00:00:00Z');
        Observer.Expect('123abc|stm', 'ok|2031-12-03T00:00:00Z');
        Observer.Expect('123abc|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('123abc|stm9', 'err:The value "123abc" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037a|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037a|stm', 'err:The value "2037a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037a|stm9', 'err:The value "2037a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_LettersBetweenDigits()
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
        Observer.Expect('1a2|ret', 'Yes|2031-01-02T00:00:00Z');
        Observer.Expect('1a2|stm', 'ok|2031-01-02T00:00:00Z');
        Observer.Expect('1a2|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1a2|stm9', 'err:The value "1a2" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12ab34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12ab34|stm', 'err:The value "12ab34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12ab34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12ab34|stm9', 'err:The value "12ab34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1a2b3|ret', 'Yes|2003-01-02T00:00:00Z');
        Observer.Expect('1a2b3|stm', 'ok|2003-01-02T00:00:00Z');
        Observer.Expect('1a2b3|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1a2b3|stm9', 'err:The value "1a2b3" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12a34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12a34|stm', 'err:The value "12a34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12a34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12a34|stm9', 'err:The value "12a34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1ab2|ret', 'Yes|2031-01-02T00:00:00Z');
        Observer.Expect('1ab2|stm', 'ok|2031-01-02T00:00:00Z');
        Observer.Expect('1ab2|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1ab2|stm9', 'err:The value "1ab2" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_TodayWords()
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
        Observer.Expect('t|ret', 'Yes|<Today>T00:00:00Z');
        Observer.Expect('t|stm', 'ok|<Today>T00:00:00Z');
        Observer.Expect('t|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('t|stm9', 'err:The value "t" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('T|ret', 'Yes|<Today>T00:00:00Z');
        Observer.Expect('T|stm', 'ok|<Today>T00:00:00Z');
        Observer.Expect('T|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('T|stm9', 'err:The value "T" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('today|ret', 'Yes|<Today>T00:00:00Z');
        Observer.Expect('today|stm', 'ok|<Today>T00:00:00Z');
        Observer.Expect('today|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('today|stm9', 'err:The value "today" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('TODAY|ret', 'Yes|<Today>T00:00:00Z');
        Observer.Expect('TODAY|stm', 'ok|<Today>T00:00:00Z');
        Observer.Expect('TODAY|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('TODAY|stm9', 'err:The value "TODAY" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('t1|ret', 'Yes|2030-12-31T00:00:00Z');
        Observer.Expect('t1|stm', 'ok|2030-12-31T00:00:00Z');
        Observer.Expect('t1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('t1|stm9', 'err:The value "t1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1t|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1t|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1t|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1t|stm9', 'err:The value "1t" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_TodayWordsDigits()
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
        Observer.Expect('today1|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('today1|stm', 'err:The value "today1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('today1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('today1|stm9', 'err:The value "today1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1today|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1today|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1today|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1today|stm9', 'err:The value "1today" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('today12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('today12|stm', 'err:The value "today12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('today12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('today12|stm9', 'err:The value "today12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12today|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12today|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12today|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12today|stm9', 'err:The value "12today" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tt|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tt|stm', 'err:The value "tt" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tt|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tt|stm9', 'err:The value "tt" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersW()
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
        Observer.Expect('w|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('w|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('w|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('w|stm9', 'err:The value "w" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('W|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('W|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('W|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('W|stm9', 'err:The value "W" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('w1|ret', 'Yes|2031-01-01T00:00:00Z');
        Observer.Expect('w1|stm', 'ok|2031-01-01T00:00:00Z');
        Observer.Expect('w1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('w1|stm9', 'err:The value "w1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1w|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1w|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1w|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1w|stm9', 'err:The value "1w" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('w12|ret', 'Yes|2031-03-19T00:00:00Z');
        Observer.Expect('w12|stm', 'ok|2031-03-19T00:00:00Z');
        Observer.Expect('w12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('w12|stm9', 'err:The value "w12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12w|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12w|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12w|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12w|stm9', 'err:The value "12w" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersC()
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
        Observer.Expect('c|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('c|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('c|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('c|stm9', 'err:The value "c" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('c1|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('c1|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('c1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('c1|stm9', 'err:The value "c1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1c|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1c|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1c|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1c|stm9', 'err:The value "1c" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cm|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cm|stm', 'err:The value "cm" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cm|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cm|stm9', 'err:The value "cm" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cm1|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cm1|stm', 'err:The value "cm1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cm1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cm1|stm9', 'err:The value "cm1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1cm|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1cm|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1cm|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1cm|stm9', 'err:The value "1cm" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersCQY()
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
        Observer.Expect('cq|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cq|stm', 'err:The value "cq" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cq|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cq|stm9', 'err:The value "cq" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cy|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cy|stm', 'err:The value "cy" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cy|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cy|stm9', 'err:The value "cy" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cw|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cw|stm', 'err:The value "cw" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cw|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cw|stm9', 'err:The value "cw" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cd|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cd|stm', 'err:The value "cd" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('cd|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('cd|stm9', 'err:The value "cd" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('wd|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('wd|stm', 'err:The value "wd" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('wd|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('wd|stm9', 'err:The value "wd" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersD()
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
        Observer.Expect('d|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('d|stm', 'err:The value "d" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('d|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('d|stm9', 'err:The value "d" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('D|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('D|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('D|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('D|stm9', 'err:The value "D" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('d1|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('d1|stm', 'err:The value "d1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('d1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('d1|stm9', 'err:The value "d1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1d|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1d|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1d|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1d|stm9', 'err:The value "1d" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('d12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('d12|stm', 'err:The value "d12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('d12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('d12|stm9', 'err:The value "d12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12d|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12d|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12d|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12d|stm9', 'err:The value "12d" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersM()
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
        Observer.Expect('m|ret', 'Yes|2031-08-18T00:00:00Z');
        Observer.Expect('m|stm', 'ok|2031-08-18T00:00:00Z');
        Observer.Expect('m|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('m|stm9', 'err:The value "m" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('M|ret', 'Yes|2031-08-18T00:00:00Z');
        Observer.Expect('M|stm', 'ok|2031-08-18T00:00:00Z');
        Observer.Expect('M|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('M|stm9', 'err:The value "M" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('m1|ret', 'Yes|2030-12-30T00:00:00Z');
        Observer.Expect('m1|stm', 'ok|2030-12-30T00:00:00Z');
        Observer.Expect('m1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('m1|stm9', 'err:The value "m1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1m|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1m|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1m|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1m|stm9', 'err:The value "1m" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('m12|ret', 'Yes|2031-03-17T00:00:00Z');
        Observer.Expect('m12|stm', 'ok|2031-03-17T00:00:00Z');
        Observer.Expect('m12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('m12|stm9', 'err:The value "m12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12m|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12m|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12m|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12m|stm9', 'err:The value "12m" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersY()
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
        Observer.Expect('y|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('y|stm', 'err:The value "y" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('y|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('y|stm9', 'err:The value "y" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Y|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Y|stm', 'err:The value "Y" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Y|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Y|stm9', 'err:The value "Y" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('y1|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('y1|stm', 'err:The value "y1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('y1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('y1|stm9', 'err:The value "y1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1y|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1y|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1y|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1y|stm9', 'err:The value "1y" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('y12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('y12|stm', 'err:The value "y12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('y12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('y12|stm9', 'err:The value "y12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12y|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12y|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12y|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12y|stm9', 'err:The value "12y" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_FormulaLettersQ()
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
        Observer.Expect('q|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('q|stm', 'err:The value "q" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('q|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('q|stm9', 'err:The value "q" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Q|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Q|stm', 'err:The value "Q" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('Q|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('Q|stm9', 'err:The value "Q" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('q1|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('q1|stm', 'err:The value "q1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('q1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('q1|stm9', 'err:The value "q1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1q|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1q|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1q|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1q|stm9', 'err:The value "1q" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('q12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('q12|stm', 'err:The value "q12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('q12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('q12|stm9', 'err:The value "q12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12q|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12q|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12q|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12q|stm9', 'err:The value "12q" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_SeparatorsDash()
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
        Cell(Observer, '12-a-2037');
        Cell(Observer, 'a-1-2037');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12-ab-34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12-ab-34|stm', 'err:The value "12-ab-34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12-ab-34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12-ab-34|stm9', 'err:The value "12-ab-34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab-12-34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab-12-34|stm', 'err:The value "ab-12-34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab-12-34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab-12-34|stm9', 'err:The value "ab-12-34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12-34-ab|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12-34-ab|stm', 'err:The value "12-34-ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12-34-ab|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12-34-ab|stm9', 'err:The value "12-34-ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12-a-2037|ret', 'Yes|2037-12-20T00:00:00Z');
        Observer.Expect('12-a-2037|stm', 'ok|2037-12-20T00:00:00Z');
        Observer.Expect('12-a-2037|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12-a-2037|stm9', 'err:The value "12-a-2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a-1-2037|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a-1-2037|stm', 'err:The value "a-1-2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a-1-2037|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a-1-2037|stm9', 'err:The value "a-1-2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_SeparatorsSlash()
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
        Observer.Expect('12/a/2037|ret', 'Yes|2037-12-20T00:00:00Z');
        Observer.Expect('12/a/2037|stm', 'ok|2037-12-20T00:00:00Z');
        Observer.Expect('12/a/2037|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/a/2037|stm9', 'err:The value "12/a/2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a/12/2037|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a/12/2037|stm', 'err:The value "a/12/2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a/12/2037|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a/12/2037|stm9', 'err:The value "a/12/2037" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/a|ret', 'Yes|2031-12-11T00:00:00Z');
        Observer.Expect('12/11/a|stm', 'ok|2031-12-11T00:00:00Z');
        Observer.Expect('12/11/a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/a|stm9', 'err:The value "12/11/a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/a/11|ret', 'Yes|2031-12-11T00:00:00Z');
        Observer.Expect('12/a/11|stm', 'ok|2031-12-11T00:00:00Z');
        Observer.Expect('12/a/11|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/a/11|stm9', 'err:The value "12/a/11" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab/cd/ef|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab/cd/ef|stm', 'err:The value "ab/cd/ef" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab/cd/ef|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab/cd/ef|stm9', 'err:The value "ab/cd/ef" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_SeparatorsColonDotBlank()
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
        Cell(Observer, '12.ab.34');
        Cell(Observer, '12 ab 34');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12:ab|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12:ab|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12:ab|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12:ab|stm9', 'err:The value "12:ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab:12|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab:12|stm', 'err:The value "ab:12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab:12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab:12|stm9', 'err:The value "ab:12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12:ab:34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12:ab:34|stm', 'err:The value "12:ab:34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12:ab:34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12:ab:34|stm9', 'err:The value "12:ab:34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12.ab.34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12.ab.34|stm', 'err:The value "12.ab.34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12.ab.34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12.ab.34|stm9', 'err:The value "12.ab.34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12 ab 34|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12 ab 34|stm', 'err:The value "12 ab 34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12 ab 34|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12 ab 34|stm9', 'err:The value "12 ab 34" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_ValidDateTimeWithLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12/11/2037 10:00a');
        Cell(Observer, 'a12/11/2037 10:00');
        Cell(Observer, '12/11/2037 a10:00');
        Cell(Observer, '12/11/2037 10:a');
        Cell(Observer, '12/11/2037 ab');
        Cell(Observer, 'ab 12/11/2037 10:00');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12/11/2037 10:00a|ret', 'Yes|2037-12-11T10:00:00Z');
        Observer.Expect('12/11/2037 10:00a|stm', 'ok|2037-12-11T10:00:00Z');
        Observer.Expect('12/11/2037 10:00a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00a|stm9', 'err:The value "12/11/2037 10:00a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a12/11/2037 10:00|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a12/11/2037 10:00|stm', 'err:The date is not valid.|DateInvalid|2001-03-02T04:05:06Z');
        Observer.Expect('a12/11/2037 10:00|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a12/11/2037 10:00|stm9', 'err:The value "a12/11/2037 10:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 a10:00|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 a10:00|stm', 'err:The date is not valid.|DateInvalid|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 a10:00|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 a10:00|stm9', 'err:The value "12/11/2037 a10:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:a|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:a|stm', 'err:The value "12/11/2037 10:a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:a|stm9', 'err:The value "12/11/2037 10:a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 ab|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 ab|stm', 'err:The value "12/11/2037 ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 ab|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 ab|stm9', 'err:The value "12/11/2037 ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab 12/11/2037 10:00|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab 12/11/2037 10:00|stm', 'err:The value "ab 12/11/2037 10:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('ab 12/11/2037 10:00|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('ab 12/11/2037 10:00|stm9', 'err:The value "ab 12/11/2037 10:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_ValidDateTimeAmPmNeighbors()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12/11/2037 10:00 AM');
        Cell(Observer, '12/11/2037 10:00 xm');
        Cell(Observer, '12/11/2037 10:00 ab');
        Cell(Observer, '12/11/2037 10:ab:30');
        Cell(Observer, '12/11/2037x10:00');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12/11/2037 10:00 AM|ret', 'Yes|2037-12-11T10:00:00Z');
        Observer.Expect('12/11/2037 10:00 AM|stm', 'ok|2037-12-11T10:00:00Z');
        Observer.Expect('12/11/2037 10:00 AM|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 AM|stm9', 'err:The value "12/11/2037 10:00 AM" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 xm|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 xm|stm', 'err:The value "12/11/2037 10:00 xm" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 xm|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 xm|stm9', 'err:The value "12/11/2037 10:00 xm" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 ab|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 ab|stm', 'err:The value "12/11/2037 10:00 ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 ab|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:00 ab|stm9', 'err:The value "12/11/2037 10:00 ab" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:ab:30|ret', 'Yes|2037-12-11T10:30:00Z');
        Observer.Expect('12/11/2037 10:ab:30|stm', 'ok|2037-12-11T10:30:00Z');
        Observer.Expect('12/11/2037 10:ab:30|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037 10:ab:30|stm9', 'err:The value "12/11/2037 10:ab:30" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037x10:00|ret', 'Yes|2037-12-11T00:00:00Z');
        Observer.Expect('12/11/2037x10:00|stm', 'ok|2037-12-11T00:00:00Z');
        Observer.Expect('12/11/2037x10:00|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12/11/2037x10:00|stm9', 'err:The value "12/11/2037x10:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_XmlDateTimeWithLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '2037-12-11T10:00:00x');
        Cell(Observer, 'x2037-12-11T10:00:00Z');
        Cell(Observer, '2037-12-11Tab:00:00');
        Cell(Observer, '2037-12-11T10:00:00Zx');
        Cell(Observer, '2037-12-aaT10:00:00');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('2037-12-11T10:00:00x|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00x|stm', 'err:The value "2037-12-11T10:00:00x" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00x|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00x|stm9', 'err:The value "2037-12-11T10:00:00x" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('x2037-12-11T10:00:00Z|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('x2037-12-11T10:00:00Z|stm', 'err:The value "x2037-12-11T10:00:00Z" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('x2037-12-11T10:00:00Z|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('x2037-12-11T10:00:00Z|stm9', 'err:The value "x2037-12-11T10:00:00Z" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11Tab:00:00|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11Tab:00:00|stm', 'err:The value "2037-12-11Tab:00:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11Tab:00:00|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11Tab:00:00|stm9', 'err:The value "2037-12-11Tab:00:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00Zx|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00Zx|stm', 'err:The value "2037-12-11T10:00:00Zx" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00Zx|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-11T10:00:00Zx|stm9', 'err:The value "2037-12-11T10:00:00Zx" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-aaT10:00:00|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-aaT10:00:00|stm', 'err:The value "2037-12-aaT10:00:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-aaT10:00:00|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('2037-12-aaT10:00:00|stm9', 'err:The value "2037-12-aaT10:00:00" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_WeekdayLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'mo');
        Cell(Observer, 'tu');
        Cell(Observer, 'we');
        Cell(Observer, 'th');
        Cell(Observer, 'fr');
        Cell(Observer, 'sa');
        Cell(Observer, 'su');
        Cell(Observer, 'f');
        Cell(Observer, 's');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('mo|ret', 'Yes|2031-08-18T00:00:00Z');
        Observer.Expect('mo|stm', 'ok|2031-08-18T00:00:00Z');
        Observer.Expect('mo|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('mo|stm9', 'err:The value "mo" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tu|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('tu|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('tu|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tu|stm9', 'err:The value "tu" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('we|ret', 'Yes|2031-08-20T00:00:00Z');
        Observer.Expect('we|stm', 'ok|2031-08-20T00:00:00Z');
        Observer.Expect('we|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('we|stm9', 'err:The value "we" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('th|ret', 'Yes|2031-08-21T00:00:00Z');
        Observer.Expect('th|stm', 'ok|2031-08-21T00:00:00Z');
        Observer.Expect('th|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('th|stm9', 'err:The value "th" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('fr|ret', 'Yes|2031-08-22T00:00:00Z');
        Observer.Expect('fr|stm', 'ok|2031-08-22T00:00:00Z');
        Observer.Expect('fr|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('fr|stm9', 'err:The value "fr" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('sa|ret', 'Yes|2031-08-23T00:00:00Z');
        Observer.Expect('sa|stm', 'ok|2031-08-23T00:00:00Z');
        Observer.Expect('sa|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('sa|stm9', 'err:The value "sa" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('su|ret', 'Yes|2031-08-24T00:00:00Z');
        Observer.Expect('su|stm', 'ok|2031-08-24T00:00:00Z');
        Observer.Expect('su|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('su|stm9', 'err:The value "su" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('f|ret', 'Yes|2031-08-22T00:00:00Z');
        Observer.Expect('f|stm', 'ok|2031-08-22T00:00:00Z');
        Observer.Expect('f|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('f|stm9', 'err:The value "f" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('s|ret', 'Yes|2031-08-24T00:00:00Z');
        Observer.Expect('s|stm', 'ok|2031-08-24T00:00:00Z');
        Observer.Expect('s|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('s|stm9', 'err:The value "s" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_WeekdayWords()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'mon');
        Cell(Observer, 'monday');
        Cell(Observer, 'tue');
        Cell(Observer, 'tuesday');
        Cell(Observer, 'wed');
        Cell(Observer, 'wednesday');
        Cell(Observer, 'thu');
        Cell(Observer, 'thursday');
        Cell(Observer, 'fri');
        Cell(Observer, 'friday');
        Cell(Observer, 'sat');
        Cell(Observer, 'saturday');
        Cell(Observer, 'sun');
        Cell(Observer, 'sunday');
        Cell(Observer, 'e');
        Cell(Observer, 'h');
        Cell(Observer, 'r');
        Cell(Observer, 'u');
        Cell(Observer, 'a');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('mon|ret', 'Yes|2031-08-18T00:00:00Z');
        Observer.Expect('mon|stm', 'ok|2031-08-18T00:00:00Z');
        Observer.Expect('mon|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('mon|stm9', 'err:The value "mon" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('monday|ret', 'Yes|2031-08-18T00:00:00Z');
        Observer.Expect('monday|stm', 'ok|2031-08-18T00:00:00Z');
        Observer.Expect('monday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('monday|stm9', 'err:The value "monday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tue|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('tue|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('tue|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tue|stm9', 'err:The value "tue" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tuesday|ret', 'Yes|2031-08-19T00:00:00Z');
        Observer.Expect('tuesday|stm', 'ok|2031-08-19T00:00:00Z');
        Observer.Expect('tuesday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tuesday|stm9', 'err:The value "tuesday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('wed|ret', 'Yes|2031-08-20T00:00:00Z');
        Observer.Expect('wed|stm', 'ok|2031-08-20T00:00:00Z');
        Observer.Expect('wed|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('wed|stm9', 'err:The value "wed" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('wednesday|ret', 'Yes|2031-08-20T00:00:00Z');
        Observer.Expect('wednesday|stm', 'ok|2031-08-20T00:00:00Z');
        Observer.Expect('wednesday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('wednesday|stm9', 'err:The value "wednesday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('thu|ret', 'Yes|2031-08-21T00:00:00Z');
        Observer.Expect('thu|stm', 'ok|2031-08-21T00:00:00Z');
        Observer.Expect('thu|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('thu|stm9', 'err:The value "thu" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('thursday|ret', 'Yes|2031-08-21T00:00:00Z');
        Observer.Expect('thursday|stm', 'ok|2031-08-21T00:00:00Z');
        Observer.Expect('thursday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('thursday|stm9', 'err:The value "thursday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('fri|ret', 'Yes|2031-08-22T00:00:00Z');
        Observer.Expect('fri|stm', 'ok|2031-08-22T00:00:00Z');
        Observer.Expect('fri|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('fri|stm9', 'err:The value "fri" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('friday|ret', 'Yes|2031-08-22T00:00:00Z');
        Observer.Expect('friday|stm', 'ok|2031-08-22T00:00:00Z');
        Observer.Expect('friday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('friday|stm9', 'err:The value "friday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('sat|ret', 'Yes|2031-08-23T00:00:00Z');
        Observer.Expect('sat|stm', 'ok|2031-08-23T00:00:00Z');
        Observer.Expect('sat|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('sat|stm9', 'err:The value "sat" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('saturday|ret', 'Yes|2031-08-23T00:00:00Z');
        Observer.Expect('saturday|stm', 'ok|2031-08-23T00:00:00Z');
        Observer.Expect('saturday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('saturday|stm9', 'err:The value "saturday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('sun|ret', 'Yes|2031-08-24T00:00:00Z');
        Observer.Expect('sun|stm', 'ok|2031-08-24T00:00:00Z');
        Observer.Expect('sun|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('sun|stm9', 'err:The value "sun" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('sunday|ret', 'Yes|2031-08-24T00:00:00Z');
        Observer.Expect('sunday|stm', 'ok|2031-08-24T00:00:00Z');
        Observer.Expect('sunday|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('sunday|stm9', 'err:The value "sunday" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('e|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('e|stm', 'err:The value "e" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('e|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('e|stm9', 'err:The value "e" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('h|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('h|stm', 'err:The value "h" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('h|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('h|stm9', 'err:The value "h" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('r|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('r|stm', 'err:The value "r" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('r|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('r|stm9', 'err:The value "r" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('u|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('u|stm', 'err:The value "u" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('u|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('u|stm9', 'err:The value "u" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a|ret', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a|stm', 'err:The value "a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('a|stm9', 'err:The value "a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_WeekdayLettersDigits()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, 'mo1');
        Cell(Observer, 'tu12');
        Cell(Observer, 'we3');
        Cell(Observer, '1th');
        Cell(Observer, '12fr');
        Cell(Observer, 'sa1');
        Cell(Observer, 'su1');
        Cell(Observer, 'f1');
        Cell(Observer, 's1');
        Cell(Observer, 'th1');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('mo1|ret', 'Yes|2030-12-30T00:00:00Z');
        Observer.Expect('mo1|stm', 'ok|2030-12-30T00:00:00Z');
        Observer.Expect('mo1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('mo1|stm9', 'err:The value "mo1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tu12|ret', 'Yes|2031-03-18T00:00:00Z');
        Observer.Expect('tu12|stm', 'ok|2031-03-18T00:00:00Z');
        Observer.Expect('tu12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tu12|stm9', 'err:The value "tu12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('we3|ret', 'Yes|2031-01-15T00:00:00Z');
        Observer.Expect('we3|stm', 'ok|2031-01-15T00:00:00Z');
        Observer.Expect('we3|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('we3|stm9', 'err:The value "we3" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1th|ret', 'Yes|2031-08-01T00:00:00Z');
        Observer.Expect('1th|stm', 'ok|2031-08-01T00:00:00Z');
        Observer.Expect('1th|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1th|stm9', 'err:The value "1th" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12fr|ret', 'Yes|2031-08-12T00:00:00Z');
        Observer.Expect('12fr|stm', 'ok|2031-08-12T00:00:00Z');
        Observer.Expect('12fr|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12fr|stm9', 'err:The value "12fr" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('sa1|ret', 'Yes|2031-01-04T00:00:00Z');
        Observer.Expect('sa1|stm', 'ok|2031-01-04T00:00:00Z');
        Observer.Expect('sa1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('sa1|stm9', 'err:The value "sa1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('su1|ret', 'Yes|2031-01-05T00:00:00Z');
        Observer.Expect('su1|stm', 'ok|2031-01-05T00:00:00Z');
        Observer.Expect('su1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('su1|stm9', 'err:The value "su1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('f1|ret', 'Yes|2031-01-03T00:00:00Z');
        Observer.Expect('f1|stm', 'ok|2031-01-03T00:00:00Z');
        Observer.Expect('f1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('f1|stm9', 'err:The value "f1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('s1|ret', 'Yes|2031-01-05T00:00:00Z');
        Observer.Expect('s1|stm', 'ok|2031-01-05T00:00:00Z');
        Observer.Expect('s1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('s1|stm9', 'err:The value "s1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('th1|ret', 'Yes|2031-01-02T00:00:00Z');
        Observer.Expect('th1|stm', 'ok|2031-01-02T00:00:00Z');
        Observer.Expect('th1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('th1|stm9', 'err:The value "th1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;








    [Test]
    procedure DateTime_SecondWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20290228D);
        Cell(Observer, 'w');
        Cell(Observer, 'm');
        Cell(Observer, 'tu');
        Cell(Observer, 'f');
        Cell(Observer, 's');
        Cell(Observer, '12a');
        Cell(Observer, '1a2');
        Cell(Observer, 'm1');
        Cell(Observer, 'm12');
        Cell(Observer, 'c');
        Cell(Observer, 'D');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('w|ret', 'Yes|2029-02-28T00:00:00Z');
        Observer.Expect('w|stm', 'ok|2029-02-28T00:00:00Z');
        Observer.Expect('w|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('w|stm9', 'err:The value "w" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('m|ret', 'Yes|2029-02-26T00:00:00Z');
        Observer.Expect('m|stm', 'ok|2029-02-26T00:00:00Z');
        Observer.Expect('m|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('m|stm9', 'err:The value "m" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('tu|ret', 'Yes|2029-02-27T00:00:00Z');
        Observer.Expect('tu|stm', 'ok|2029-02-27T00:00:00Z');
        Observer.Expect('tu|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('tu|stm9', 'err:The value "tu" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('f|ret', 'Yes|2029-03-02T00:00:00Z');
        Observer.Expect('f|stm', 'ok|2029-03-02T00:00:00Z');
        Observer.Expect('f|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('f|stm9', 'err:The value "f" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('s|ret', 'Yes|2029-03-04T00:00:00Z');
        Observer.Expect('s|stm', 'ok|2029-03-04T00:00:00Z');
        Observer.Expect('s|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('s|stm9', 'err:The value "s" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('12a|ret', 'Yes|2029-02-12T00:00:00Z');
        Observer.Expect('12a|stm', 'ok|2029-02-12T00:00:00Z');
        Observer.Expect('12a|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('12a|stm9', 'err:The value "12a" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('1a2|ret', 'Yes|2029-01-02T00:00:00Z');
        Observer.Expect('1a2|stm', 'ok|2029-01-02T00:00:00Z');
        Observer.Expect('1a2|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('1a2|stm9', 'err:The value "1a2" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('m1|ret', 'Yes|2029-01-01T00:00:00Z');
        Observer.Expect('m1|stm', 'ok|2029-01-01T00:00:00Z');
        Observer.Expect('m1|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('m1|stm9', 'err:The value "m1" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('m12|ret', 'Yes|2029-03-19T00:00:00Z');
        Observer.Expect('m12|stm', 'ok|2029-03-19T00:00:00Z');
        Observer.Expect('m12|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('m12|stm9', 'err:The value "m12" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('c|ret', 'Yes|2029-02-28T00:00:00Z');
        Observer.Expect('c|stm', 'ok|2029-02-28T00:00:00Z');
        Observer.Expect('c|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('c|stm9', 'err:The value "c" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Expect('D|ret', 'Yes|2029-02-28T00:00:00Z');
        Observer.Expect('D|stm', 'ok|2029-02-28T00:00:00Z');
        Observer.Expect('D|ret9', 'No|2001-03-02T04:05:06Z');
        Observer.Expect('D|stm9', 'err:The value "D" can''t be evaluated into type DateTime.|Evaluate|2001-03-02T04:05:06Z');
        Observer.Verify();
    end;







}
