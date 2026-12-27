// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe (al-runner issue 8475, runner pull request 10708): Evaluate into a Date of a text that mixes letters and digits, with the session language
//   set to en-US (1033) and WorkDate set to 2031-08-19, both put back (letters and missing parts of a date come from WorkDate or Today). The reporter's sentence 'Claims must be made within 14 days' and pieces of it; letters before, after and between
//   digit groups; letters that BC may read as date words or formula letters (t, w, c, d, m, y, q, today) next to digits; letters with the
//   separators - / : . and blank; texts of a valid form with a letter added. Each text is observed four ways, named <text>|ret, |stm, |ret9, |stm9:
//   ret = the Boolean-return form (the return value, then the variable written with Format(V, 0, 9); the variable starts as 20010302D),
//   stm = the statement form (result unused, inside a TryFunction: ok and the value, or the error text, the error code and the variable),
//   ret9 and stm9 = the same two with format number 9.
// Existing pins this file does not repeat: datatypes/system/evaluate/EvalLastError.al (x, garbage), datatypes/datetime/data-type/EvalShortUsDate.al (US short dates).
// BC versions: 27.5, 28.5, 29.0

codeunit 74502 "LT Eval Mixed Date"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryEval(Txt: Text; var V: Date)
    begin
        Evaluate(V, Txt);
    end;

    [TryFunction]
    local procedure TryEval9(Txt: Text; var V: Date)
    begin
        Evaluate(V, Txt, 9);
    end;

    // The value in the xml format; a part that is today's date (the text t or today) is shown as <Today>, so the run date does not matter.
    local procedure Fmt(V: Date): Text
    begin
        exit(Format(V, 0, 9).Replace(Format(Today(), 0, 9), '<Today>'));
    end;

    local procedure ErrTail(): Text
    begin
        exit('err:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Ret(Txt: Text): Text
    var
        V: Date;
        Ok: Boolean;
    begin
        V := 20010302D;
        Ok := Evaluate(V, Txt);
        exit(Format(Ok) + '|' + Fmt(V));
    end;

    local procedure Ret9(Txt: Text): Text
    var
        V: Date;
        Ok: Boolean;
    begin
        V := 20010302D;
        Ok := Evaluate(V, Txt, 9);
        exit(Format(Ok) + '|' + Fmt(V));
    end;

    local procedure Stm(Txt: Text): Text
    var
        V: Date;
    begin
        V := 20010302D;
        ClearLastError();
        if TryEval(Txt, V) then
            exit('ok|' + Fmt(V));
        exit(ErrTail() + '|' + Fmt(V));
    end;

    local procedure Stm9(Txt: Text): Text
    var
        V: Date;
    begin
        V := 20010302D;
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
    procedure Date_ReporterSentence()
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
        Observer.Expect('Claims must be made within 14 days|ret', 'No|2001-03-02');
        Observer.Expect('Claims must be made within 14 days|stm', 'err:The format of the Date ''Claims must be made within 14 days'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Claims must be made within 14 days|ret9', 'No|2001-03-02');
        Observer.Expect('Claims must be made within 14 days|stm9', 'err:The format of the Date ''Claims must be made within 14 days'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Claims must be made within 14|ret', 'No|2001-03-02');
        Observer.Expect('Claims must be made within 14|stm', 'err:The format of the Date ''Claims must be made within 14'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Claims must be made within 14|ret9', 'No|2001-03-02');
        Observer.Expect('Claims must be made within 14|stm9', 'err:The format of the Date ''Claims must be made within 14'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('14 days|ret', 'Yes|2031-08-14');
        Observer.Expect('14 days|stm', 'ok|2031-08-14');
        Observer.Expect('14 days|ret9', 'No|2001-03-02');
        Observer.Expect('14 days|stm9', 'err:The format of the Date ''14 days'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('days 14|ret', 'No|2001-03-02');
        Observer.Expect('days 14|stm', 'err:The format of the Date ''days 14'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('days 14|ret9', 'No|2001-03-02');
        Observer.Expect('days 14|stm9', 'err:The format of the Date ''days 14'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('within 14 days|ret', 'No|2001-03-02');
        Observer.Expect('within 14 days|stm', 'err:The format of the Date ''within 14 days'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('within 14 days|ret9', 'No|2001-03-02');
        Observer.Expect('within 14 days|stm9', 'err:The format of the Date ''within 14 days'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_LettersBeforeDigits()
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
        Observer.Expect('a12|ret', 'No|2001-03-02');
        Observer.Expect('a12|stm', 'err:The format of the Date ''a12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a12|ret9', 'No|2001-03-02');
        Observer.Expect('a12|stm9', 'err:The format of the Date ''a12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a1|ret', 'No|2001-03-02');
        Observer.Expect('a1|stm', 'err:The format of the Date ''a1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a1|ret9', 'No|2001-03-02');
        Observer.Expect('a1|stm9', 'err:The format of the Date ''a1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab12|ret', 'No|2001-03-02');
        Observer.Expect('ab12|stm', 'err:The format of the Date ''ab12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab12|ret9', 'No|2001-03-02');
        Observer.Expect('ab12|stm9', 'err:The format of the Date ''ab12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('abc123|ret', 'No|2001-03-02');
        Observer.Expect('abc123|stm', 'err:The format of the Date ''abc123'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('abc123|ret9', 'No|2001-03-02');
        Observer.Expect('abc123|stm9', 'err:The format of the Date ''abc123'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a2037|ret', 'No|2001-03-02');
        Observer.Expect('a2037|stm', 'err:The format of the Date ''a2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a2037|ret9', 'No|2001-03-02');
        Observer.Expect('a2037|stm9', 'err:The format of the Date ''a2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_DigitsBeforeLetters()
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
        Observer.Expect('12a|ret', 'Yes|2031-08-12');
        Observer.Expect('12a|stm', 'ok|2031-08-12');
        Observer.Expect('12a|ret9', 'No|2001-03-02');
        Observer.Expect('12a|stm9', 'err:The format of the Date ''12a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1a|ret', 'Yes|2031-08-01');
        Observer.Expect('1a|stm', 'ok|2031-08-01');
        Observer.Expect('1a|ret9', 'No|2001-03-02');
        Observer.Expect('1a|stm9', 'err:The format of the Date ''1a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12ab|ret', 'Yes|2031-08-12');
        Observer.Expect('12ab|stm', 'ok|2031-08-12');
        Observer.Expect('12ab|ret9', 'No|2001-03-02');
        Observer.Expect('12ab|stm9', 'err:The format of the Date ''12ab'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('123abc|ret', 'Yes|2031-12-03');
        Observer.Expect('123abc|stm', 'ok|2031-12-03');
        Observer.Expect('123abc|ret9', 'No|2001-03-02');
        Observer.Expect('123abc|stm9', 'err:The format of the Date ''123abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037a|ret', 'No|2001-03-02');
        Observer.Expect('2037a|stm', 'err:The format of the Date ''2037a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037a|ret9', 'No|2001-03-02');
        Observer.Expect('2037a|stm9', 'err:The format of the Date ''2037a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_LettersBetweenDigits()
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
        Observer.Expect('1a2|ret', 'Yes|2031-01-02');
        Observer.Expect('1a2|stm', 'ok|2031-01-02');
        Observer.Expect('1a2|ret9', 'No|2001-03-02');
        Observer.Expect('1a2|stm9', 'err:The format of the Date ''1a2'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12ab34|ret', 'No|2001-03-02');
        Observer.Expect('12ab34|stm', 'err:The format of the Date ''12ab34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12ab34|ret9', 'No|2001-03-02');
        Observer.Expect('12ab34|stm9', 'err:The format of the Date ''12ab34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1a2b3|ret', 'Yes|2003-01-02');
        Observer.Expect('1a2b3|stm', 'ok|2003-01-02');
        Observer.Expect('1a2b3|ret9', 'No|2001-03-02');
        Observer.Expect('1a2b3|stm9', 'err:The format of the Date ''1a2b3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12a34|ret', 'No|2001-03-02');
        Observer.Expect('12a34|stm', 'err:The format of the Date ''12a34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12a34|ret9', 'No|2001-03-02');
        Observer.Expect('12a34|stm9', 'err:The format of the Date ''12a34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1ab2|ret', 'Yes|2031-01-02');
        Observer.Expect('1ab2|stm', 'ok|2031-01-02');
        Observer.Expect('1ab2|ret9', 'No|2001-03-02');
        Observer.Expect('1ab2|stm9', 'err:The format of the Date ''1ab2'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_TodayWords()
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
        Observer.Expect('t|ret', 'Yes|<Today>');
        Observer.Expect('t|stm', 'ok|<Today>');
        Observer.Expect('t|ret9', 'No|2001-03-02');
        Observer.Expect('t|stm9', 'err:The format of the Date ''t'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('T|ret', 'Yes|<Today>');
        Observer.Expect('T|stm', 'ok|<Today>');
        Observer.Expect('T|ret9', 'No|2001-03-02');
        Observer.Expect('T|stm9', 'err:The format of the Date ''T'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('today|ret', 'Yes|<Today>');
        Observer.Expect('today|stm', 'ok|<Today>');
        Observer.Expect('today|ret9', 'No|2001-03-02');
        Observer.Expect('today|stm9', 'err:The format of the Date ''today'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('TODAY|ret', 'Yes|<Today>');
        Observer.Expect('TODAY|stm', 'ok|<Today>');
        Observer.Expect('TODAY|ret9', 'No|2001-03-02');
        Observer.Expect('TODAY|stm9', 'err:The format of the Date ''TODAY'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('t1|ret', 'Yes|2030-12-31');
        Observer.Expect('t1|stm', 'ok|2030-12-31');
        Observer.Expect('t1|ret9', 'No|2001-03-02');
        Observer.Expect('t1|stm9', 'err:The format of the Date ''t1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1t|ret', 'Yes|2031-08-01');
        Observer.Expect('1t|stm', 'ok|2031-08-01');
        Observer.Expect('1t|ret9', 'No|2001-03-02');
        Observer.Expect('1t|stm9', 'err:The format of the Date ''1t'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_TodayWordsDigits()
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
        Observer.Expect('today1|ret', 'No|2001-03-02');
        Observer.Expect('today1|stm', 'err:The format of the Date ''today1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('today1|ret9', 'No|2001-03-02');
        Observer.Expect('today1|stm9', 'err:The format of the Date ''today1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1today|ret', 'Yes|2031-08-01');
        Observer.Expect('1today|stm', 'ok|2031-08-01');
        Observer.Expect('1today|ret9', 'No|2001-03-02');
        Observer.Expect('1today|stm9', 'err:The format of the Date ''1today'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('today12|ret', 'No|2001-03-02');
        Observer.Expect('today12|stm', 'err:The format of the Date ''today12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('today12|ret9', 'No|2001-03-02');
        Observer.Expect('today12|stm9', 'err:The format of the Date ''today12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12today|ret', 'Yes|2031-08-12');
        Observer.Expect('12today|stm', 'ok|2031-08-12');
        Observer.Expect('12today|ret9', 'No|2001-03-02');
        Observer.Expect('12today|stm9', 'err:The format of the Date ''12today'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tt|ret', 'No|2001-03-02');
        Observer.Expect('tt|stm', 'err:The format of the Date ''tt'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tt|ret9', 'No|2001-03-02');
        Observer.Expect('tt|stm9', 'err:The format of the Date ''tt'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersW()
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
        Observer.Expect('w|ret', 'Yes|2031-08-19');
        Observer.Expect('w|stm', 'ok|2031-08-19');
        Observer.Expect('w|ret9', 'No|2001-03-02');
        Observer.Expect('w|stm9', 'err:The format of the Date ''w'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('W|ret', 'Yes|2031-08-19');
        Observer.Expect('W|stm', 'ok|2031-08-19');
        Observer.Expect('W|ret9', 'No|2001-03-02');
        Observer.Expect('W|stm9', 'err:The format of the Date ''W'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('w1|ret', 'Yes|2031-01-01');
        Observer.Expect('w1|stm', 'ok|2031-01-01');
        Observer.Expect('w1|ret9', 'No|2001-03-02');
        Observer.Expect('w1|stm9', 'err:The format of the Date ''w1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1w|ret', 'Yes|2031-08-01');
        Observer.Expect('1w|stm', 'ok|2031-08-01');
        Observer.Expect('1w|ret9', 'No|2001-03-02');
        Observer.Expect('1w|stm9', 'err:The format of the Date ''1w'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('w12|ret', 'Yes|2031-03-19');
        Observer.Expect('w12|stm', 'ok|2031-03-19');
        Observer.Expect('w12|ret9', 'No|2001-03-02');
        Observer.Expect('w12|stm9', 'err:The format of the Date ''w12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12w|ret', 'Yes|2031-08-12');
        Observer.Expect('12w|stm', 'ok|2031-08-12');
        Observer.Expect('12w|ret9', 'No|2001-03-02');
        Observer.Expect('12w|stm9', 'err:The format of the Date ''12w'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersC()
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
        Observer.Expect('c|ret', 'Yes|2031-08-19');
        Observer.Expect('c|stm', 'ok|2031-08-19');
        Observer.Expect('c|ret9', 'No|2001-03-02');
        Observer.Expect('c|stm9', 'err:The format of the Date ''c'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('c1|ret', 'Yes|2031-08-01');
        Observer.Expect('c1|stm', 'ok|2031-08-01');
        Observer.Expect('c1|ret9', 'No|2001-03-02');
        Observer.Expect('c1|stm9', 'err:The format of the Date ''c1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1c|ret', 'Yes|2031-08-01');
        Observer.Expect('1c|stm', 'ok|2031-08-01');
        Observer.Expect('1c|ret9', 'No|2001-03-02');
        Observer.Expect('1c|stm9', 'err:The format of the Date ''1c'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cm|ret', 'No|2001-03-02');
        Observer.Expect('cm|stm', 'err:The format of the Date ''cm'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cm|ret9', 'No|2001-03-02');
        Observer.Expect('cm|stm9', 'err:The format of the Date ''cm'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cm1|ret', 'No|2001-03-02');
        Observer.Expect('cm1|stm', 'err:The format of the Date ''cm1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cm1|ret9', 'No|2001-03-02');
        Observer.Expect('cm1|stm9', 'err:The format of the Date ''cm1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1cm|ret', 'Yes|2031-08-01');
        Observer.Expect('1cm|stm', 'ok|2031-08-01');
        Observer.Expect('1cm|ret9', 'No|2001-03-02');
        Observer.Expect('1cm|stm9', 'err:The format of the Date ''1cm'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersCQY()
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
        Observer.Expect('cq|ret', 'No|2001-03-02');
        Observer.Expect('cq|stm', 'err:The format of the Date ''cq'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cq|ret9', 'No|2001-03-02');
        Observer.Expect('cq|stm9', 'err:The format of the Date ''cq'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cy|ret', 'No|2001-03-02');
        Observer.Expect('cy|stm', 'err:The format of the Date ''cy'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cy|ret9', 'No|2001-03-02');
        Observer.Expect('cy|stm9', 'err:The format of the Date ''cy'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cw|ret', 'No|2001-03-02');
        Observer.Expect('cw|stm', 'err:The format of the Date ''cw'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cw|ret9', 'No|2001-03-02');
        Observer.Expect('cw|stm9', 'err:The format of the Date ''cw'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cd|ret', 'No|2001-03-02');
        Observer.Expect('cd|stm', 'err:The format of the Date ''cd'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('cd|ret9', 'No|2001-03-02');
        Observer.Expect('cd|stm9', 'err:The format of the Date ''cd'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('wd|ret', 'No|2001-03-02');
        Observer.Expect('wd|stm', 'err:The format of the Date ''wd'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('wd|ret9', 'No|2001-03-02');
        Observer.Expect('wd|stm9', 'err:The format of the Date ''wd'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersD()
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
        Observer.Expect('d|ret', 'No|2001-03-02');
        Observer.Expect('d|stm', 'err:The format of the Date ''d'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('d|ret9', 'No|2001-03-02');
        Observer.Expect('d|stm9', 'err:The format of the Date ''d'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('D|ret', 'Yes|2031-08-19');
        Observer.Expect('D|stm', 'ok|2031-08-19');
        Observer.Expect('D|ret9', 'No|2001-03-02');
        Observer.Expect('D|stm9', 'err:The format of the Date ''D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('d1|ret', 'No|2001-03-02');
        Observer.Expect('d1|stm', 'err:The format of the Date ''d1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('d1|ret9', 'No|2001-03-02');
        Observer.Expect('d1|stm9', 'err:The format of the Date ''d1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1d|ret', 'Yes|2031-08-01');
        Observer.Expect('1d|stm', 'ok|2031-08-01');
        Observer.Expect('1d|ret9', 'No|2001-03-02');
        Observer.Expect('1d|stm9', 'err:The format of the Date ''1d'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('d12|ret', 'No|2001-03-02');
        Observer.Expect('d12|stm', 'err:The format of the Date ''d12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('d12|ret9', 'No|2001-03-02');
        Observer.Expect('d12|stm9', 'err:The format of the Date ''d12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12d|ret', 'Yes|2031-08-12');
        Observer.Expect('12d|stm', 'ok|2031-08-12');
        Observer.Expect('12d|ret9', 'No|2001-03-02');
        Observer.Expect('12d|stm9', 'err:The format of the Date ''12d'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersM()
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
        Observer.Expect('m|ret', 'Yes|2031-08-18');
        Observer.Expect('m|stm', 'ok|2031-08-18');
        Observer.Expect('m|ret9', 'No|2001-03-02');
        Observer.Expect('m|stm9', 'err:The format of the Date ''m'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('M|ret', 'Yes|2031-08-18');
        Observer.Expect('M|stm', 'ok|2031-08-18');
        Observer.Expect('M|ret9', 'No|2001-03-02');
        Observer.Expect('M|stm9', 'err:The format of the Date ''M'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('m1|ret', 'Yes|2030-12-30');
        Observer.Expect('m1|stm', 'ok|2030-12-30');
        Observer.Expect('m1|ret9', 'No|2001-03-02');
        Observer.Expect('m1|stm9', 'err:The format of the Date ''m1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1m|ret', 'Yes|2031-08-01');
        Observer.Expect('1m|stm', 'ok|2031-08-01');
        Observer.Expect('1m|ret9', 'No|2001-03-02');
        Observer.Expect('1m|stm9', 'err:The format of the Date ''1m'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('m12|ret', 'Yes|2031-03-17');
        Observer.Expect('m12|stm', 'ok|2031-03-17');
        Observer.Expect('m12|ret9', 'No|2001-03-02');
        Observer.Expect('m12|stm9', 'err:The format of the Date ''m12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12m|ret', 'Yes|2031-08-12');
        Observer.Expect('12m|stm', 'ok|2031-08-12');
        Observer.Expect('12m|ret9', 'No|2001-03-02');
        Observer.Expect('12m|stm9', 'err:The format of the Date ''12m'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersY()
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
        Observer.Expect('y|ret', 'No|2001-03-02');
        Observer.Expect('y|stm', 'err:The format of the Date ''y'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('y|ret9', 'No|2001-03-02');
        Observer.Expect('y|stm9', 'err:The format of the Date ''y'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Y|ret', 'No|2001-03-02');
        Observer.Expect('Y|stm', 'err:The format of the Date ''Y'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Y|ret9', 'No|2001-03-02');
        Observer.Expect('Y|stm9', 'err:The format of the Date ''Y'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('y1|ret', 'No|2001-03-02');
        Observer.Expect('y1|stm', 'err:The format of the Date ''y1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('y1|ret9', 'No|2001-03-02');
        Observer.Expect('y1|stm9', 'err:The format of the Date ''y1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1y|ret', 'Yes|2031-08-01');
        Observer.Expect('1y|stm', 'ok|2031-08-01');
        Observer.Expect('1y|ret9', 'No|2001-03-02');
        Observer.Expect('1y|stm9', 'err:The format of the Date ''1y'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('y12|ret', 'No|2001-03-02');
        Observer.Expect('y12|stm', 'err:The format of the Date ''y12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('y12|ret9', 'No|2001-03-02');
        Observer.Expect('y12|stm9', 'err:The format of the Date ''y12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12y|ret', 'Yes|2031-08-12');
        Observer.Expect('12y|stm', 'ok|2031-08-12');
        Observer.Expect('12y|ret9', 'No|2001-03-02');
        Observer.Expect('12y|stm9', 'err:The format of the Date ''12y'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_FormulaLettersQ()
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
        Observer.Expect('q|ret', 'No|2001-03-02');
        Observer.Expect('q|stm', 'err:The format of the Date ''q'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('q|ret9', 'No|2001-03-02');
        Observer.Expect('q|stm9', 'err:The format of the Date ''q'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Q|ret', 'No|2001-03-02');
        Observer.Expect('Q|stm', 'err:The format of the Date ''Q'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('Q|ret9', 'No|2001-03-02');
        Observer.Expect('Q|stm9', 'err:The format of the Date ''Q'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('q1|ret', 'No|2001-03-02');
        Observer.Expect('q1|stm', 'err:The format of the Date ''q1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('q1|ret9', 'No|2001-03-02');
        Observer.Expect('q1|stm9', 'err:The format of the Date ''q1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1q|ret', 'Yes|2031-08-01');
        Observer.Expect('1q|stm', 'ok|2031-08-01');
        Observer.Expect('1q|ret9', 'No|2001-03-02');
        Observer.Expect('1q|stm9', 'err:The format of the Date ''1q'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('q12|ret', 'No|2001-03-02');
        Observer.Expect('q12|stm', 'err:The format of the Date ''q12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('q12|ret9', 'No|2001-03-02');
        Observer.Expect('q12|stm9', 'err:The format of the Date ''q12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12q|ret', 'Yes|2031-08-12');
        Observer.Expect('12q|stm', 'ok|2031-08-12');
        Observer.Expect('12q|ret9', 'No|2001-03-02');
        Observer.Expect('12q|stm9', 'err:The format of the Date ''12q'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_SeparatorsDash()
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
        Observer.Expect('12-ab-34|ret', 'No|2001-03-02');
        Observer.Expect('12-ab-34|stm', 'err:The format of the Date ''12-ab-34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12-ab-34|ret9', 'No|2001-03-02');
        Observer.Expect('12-ab-34|stm9', 'err:The format of the Date ''12-ab-34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab-12-34|ret', 'No|2001-03-02');
        Observer.Expect('ab-12-34|stm', 'err:The format of the Date ''ab-12-34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab-12-34|ret9', 'No|2001-03-02');
        Observer.Expect('ab-12-34|stm9', 'err:The format of the Date ''ab-12-34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12-34-ab|ret', 'No|2001-03-02');
        Observer.Expect('12-34-ab|stm', 'err:The format of the Date ''12-34-ab'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12-34-ab|ret9', 'No|2001-03-02');
        Observer.Expect('12-34-ab|stm9', 'err:The format of the Date ''12-34-ab'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12-a-2037|ret', 'Yes|2037-12-20');
        Observer.Expect('12-a-2037|stm', 'ok|2037-12-20');
        Observer.Expect('12-a-2037|ret9', 'No|2001-03-02');
        Observer.Expect('12-a-2037|stm9', 'err:The format of the Date ''12-a-2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a-1-2037|ret', 'No|2001-03-02');
        Observer.Expect('a-1-2037|stm', 'err:The format of the Date ''a-1-2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a-1-2037|ret9', 'No|2001-03-02');
        Observer.Expect('a-1-2037|stm9', 'err:The format of the Date ''a-1-2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_SeparatorsSlash()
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
        Observer.Expect('12/a/2037|ret', 'Yes|2037-12-20');
        Observer.Expect('12/a/2037|stm', 'ok|2037-12-20');
        Observer.Expect('12/a/2037|ret9', 'No|2001-03-02');
        Observer.Expect('12/a/2037|stm9', 'err:The format of the Date ''12/a/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a/12/2037|ret', 'No|2001-03-02');
        Observer.Expect('a/12/2037|stm', 'err:The format of the Date ''a/12/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a/12/2037|ret9', 'No|2001-03-02');
        Observer.Expect('a/12/2037|stm9', 'err:The format of the Date ''a/12/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12/11/a|ret', 'Yes|2031-12-11');
        Observer.Expect('12/11/a|stm', 'ok|2031-12-11');
        Observer.Expect('12/11/a|ret9', 'No|2001-03-02');
        Observer.Expect('12/11/a|stm9', 'err:The format of the Date ''12/11/a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12/a/11|ret', 'Yes|2031-12-11');
        Observer.Expect('12/a/11|stm', 'ok|2031-12-11');
        Observer.Expect('12/a/11|ret9', 'No|2001-03-02');
        Observer.Expect('12/a/11|stm9', 'err:The format of the Date ''12/a/11'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab/cd/ef|ret', 'No|2001-03-02');
        Observer.Expect('ab/cd/ef|stm', 'err:The format of the Date ''ab/cd/ef'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab/cd/ef|ret9', 'No|2001-03-02');
        Observer.Expect('ab/cd/ef|stm9', 'err:The format of the Date ''ab/cd/ef'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_SeparatorsColonDotBlank()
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
        Cell(Observer, '12.ab.34');
        Cell(Observer, '12 ab 34');
        Cell(Observer, '12.11.a');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12:ab|ret', 'Yes|2031-08-12');
        Observer.Expect('12:ab|stm', 'ok|2031-08-12');
        Observer.Expect('12:ab|ret9', 'No|2001-03-02');
        Observer.Expect('12:ab|stm9', 'err:The format of the Date ''12:ab'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab:12|ret', 'No|2001-03-02');
        Observer.Expect('ab:12|stm', 'err:The format of the Date ''ab:12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('ab:12|ret9', 'No|2001-03-02');
        Observer.Expect('ab:12|stm9', 'err:The format of the Date ''ab:12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12.ab.34|ret', 'No|2001-03-02');
        Observer.Expect('12.ab.34|stm', 'err:The format of the Date ''12.ab.34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12.ab.34|ret9', 'No|2001-03-02');
        Observer.Expect('12.ab.34|stm9', 'err:The format of the Date ''12.ab.34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12 ab 34|ret', 'No|2001-03-02');
        Observer.Expect('12 ab 34|stm', 'err:The format of the Date ''12 ab 34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12 ab 34|ret9', 'No|2001-03-02');
        Observer.Expect('12 ab 34|stm9', 'err:The format of the Date ''12 ab 34'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12.11.a|ret', 'Yes|2031-12-11');
        Observer.Expect('12.11.a|stm', 'ok|2031-12-11');
        Observer.Expect('12.11.a|ret9', 'No|2001-03-02');
        Observer.Expect('12.11.a|stm9', 'err:The format of the Date ''12.11.a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_ValidDateWithLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '12/11/2037a');
        Cell(Observer, 'a12/11/2037');
        Cell(Observer, '12/11/2037 x');
        Cell(Observer, 'x 12/11/2037');
        Cell(Observer, '12/11/20a26');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('12/11/2037a|ret', 'Yes|2037-12-11');
        Observer.Expect('12/11/2037a|stm', 'ok|2037-12-11');
        Observer.Expect('12/11/2037a|ret9', 'No|2001-03-02');
        Observer.Expect('12/11/2037a|stm9', 'err:The format of the Date ''12/11/2037a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a12/11/2037|ret', 'No|2001-03-02');
        Observer.Expect('a12/11/2037|stm', 'err:The format of the Date ''a12/11/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a12/11/2037|ret9', 'No|2001-03-02');
        Observer.Expect('a12/11/2037|stm9', 'err:The format of the Date ''a12/11/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12/11/2037 x|ret', 'Yes|2037-12-11');
        Observer.Expect('12/11/2037 x|stm', 'ok|2037-12-11');
        Observer.Expect('12/11/2037 x|ret9', 'No|2001-03-02');
        Observer.Expect('12/11/2037 x|stm9', 'err:The format of the Date ''12/11/2037 x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('x 12/11/2037|ret', 'No|2001-03-02');
        Observer.Expect('x 12/11/2037|stm', 'err:The format of the Date ''x 12/11/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('x 12/11/2037|ret9', 'No|2001-03-02');
        Observer.Expect('x 12/11/2037|stm9', 'err:The format of the Date ''x 12/11/2037'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12/11/20a26|ret', 'Yes|2020-12-11');
        Observer.Expect('12/11/20a26|stm', 'ok|2020-12-11');
        Observer.Expect('12/11/20a26|ret9', 'No|2001-03-02');
        Observer.Expect('12/11/20a26|stm9', 'err:The format of the Date ''12/11/20a26'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_XmlDateWithLetters()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        OldWorkDate: Date;
    begin
        OldLanguage := GlobalLanguage();
        OldWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(20310819D);
        Cell(Observer, '2037-12-11x');
        Cell(Observer, 'x2037-12-11');
        Cell(Observer, '2037-12-aa');
        Cell(Observer, '2037-ab-11');
        Cell(Observer, '2037-12-11 x');
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLanguage);
        Observer.Expect('2037-12-11x|ret', 'No|2001-03-02');
        Observer.Expect('2037-12-11x|stm', 'err:The format of the Date ''2037-12-11x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-12-11x|ret9', 'No|2001-03-02');
        Observer.Expect('2037-12-11x|stm9', 'err:The format of the Date ''2037-12-11x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('x2037-12-11|ret', 'No|2001-03-02');
        Observer.Expect('x2037-12-11|stm', 'err:The format of the Date ''x2037-12-11'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('x2037-12-11|ret9', 'No|2001-03-02');
        Observer.Expect('x2037-12-11|stm9', 'err:The format of the Date ''x2037-12-11'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-12-aa|ret', 'No|2001-03-02');
        Observer.Expect('2037-12-aa|stm', 'err:The format of the Date ''2037-12-aa'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-12-aa|ret9', 'No|2001-03-02');
        Observer.Expect('2037-12-aa|stm9', 'err:The format of the Date ''2037-12-aa'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-ab-11|ret', 'No|2001-03-02');
        Observer.Expect('2037-ab-11|stm', 'err:The format of the Date ''2037-ab-11'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-ab-11|ret9', 'No|2001-03-02');
        Observer.Expect('2037-ab-11|stm9', 'err:The format of the Date ''2037-ab-11'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-12-11 x|ret', 'No|2001-03-02');
        Observer.Expect('2037-12-11 x|stm', 'err:The format of the Date ''2037-12-11 x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('2037-12-11 x|ret9', 'No|2001-03-02');
        Observer.Expect('2037-12-11 x|stm9', 'err:The format of the Date ''2037-12-11 x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_WeekdayLetters()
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
        Observer.Expect('mo|ret', 'Yes|2031-08-18');
        Observer.Expect('mo|stm', 'ok|2031-08-18');
        Observer.Expect('mo|ret9', 'No|2001-03-02');
        Observer.Expect('mo|stm9', 'err:The format of the Date ''mo'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tu|ret', 'Yes|2031-08-19');
        Observer.Expect('tu|stm', 'ok|2031-08-19');
        Observer.Expect('tu|ret9', 'No|2001-03-02');
        Observer.Expect('tu|stm9', 'err:The format of the Date ''tu'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('we|ret', 'Yes|2031-08-20');
        Observer.Expect('we|stm', 'ok|2031-08-20');
        Observer.Expect('we|ret9', 'No|2001-03-02');
        Observer.Expect('we|stm9', 'err:The format of the Date ''we'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('th|ret', 'Yes|2031-08-21');
        Observer.Expect('th|stm', 'ok|2031-08-21');
        Observer.Expect('th|ret9', 'No|2001-03-02');
        Observer.Expect('th|stm9', 'err:The format of the Date ''th'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('fr|ret', 'Yes|2031-08-22');
        Observer.Expect('fr|stm', 'ok|2031-08-22');
        Observer.Expect('fr|ret9', 'No|2001-03-02');
        Observer.Expect('fr|stm9', 'err:The format of the Date ''fr'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('sa|ret', 'Yes|2031-08-23');
        Observer.Expect('sa|stm', 'ok|2031-08-23');
        Observer.Expect('sa|ret9', 'No|2001-03-02');
        Observer.Expect('sa|stm9', 'err:The format of the Date ''sa'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('su|ret', 'Yes|2031-08-24');
        Observer.Expect('su|stm', 'ok|2031-08-24');
        Observer.Expect('su|ret9', 'No|2001-03-02');
        Observer.Expect('su|stm9', 'err:The format of the Date ''su'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('f|ret', 'Yes|2031-08-22');
        Observer.Expect('f|stm', 'ok|2031-08-22');
        Observer.Expect('f|ret9', 'No|2001-03-02');
        Observer.Expect('f|stm9', 'err:The format of the Date ''f'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('s|ret', 'Yes|2031-08-24');
        Observer.Expect('s|stm', 'ok|2031-08-24');
        Observer.Expect('s|ret9', 'No|2001-03-02');
        Observer.Expect('s|stm9', 'err:The format of the Date ''s'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_WeekdayWords()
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
        Observer.Expect('mon|ret', 'Yes|2031-08-18');
        Observer.Expect('mon|stm', 'ok|2031-08-18');
        Observer.Expect('mon|ret9', 'No|2001-03-02');
        Observer.Expect('mon|stm9', 'err:The format of the Date ''mon'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('monday|ret', 'Yes|2031-08-18');
        Observer.Expect('monday|stm', 'ok|2031-08-18');
        Observer.Expect('monday|ret9', 'No|2001-03-02');
        Observer.Expect('monday|stm9', 'err:The format of the Date ''monday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tue|ret', 'Yes|2031-08-19');
        Observer.Expect('tue|stm', 'ok|2031-08-19');
        Observer.Expect('tue|ret9', 'No|2001-03-02');
        Observer.Expect('tue|stm9', 'err:The format of the Date ''tue'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tuesday|ret', 'Yes|2031-08-19');
        Observer.Expect('tuesday|stm', 'ok|2031-08-19');
        Observer.Expect('tuesday|ret9', 'No|2001-03-02');
        Observer.Expect('tuesday|stm9', 'err:The format of the Date ''tuesday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('wed|ret', 'Yes|2031-08-20');
        Observer.Expect('wed|stm', 'ok|2031-08-20');
        Observer.Expect('wed|ret9', 'No|2001-03-02');
        Observer.Expect('wed|stm9', 'err:The format of the Date ''wed'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('wednesday|ret', 'Yes|2031-08-20');
        Observer.Expect('wednesday|stm', 'ok|2031-08-20');
        Observer.Expect('wednesday|ret9', 'No|2001-03-02');
        Observer.Expect('wednesday|stm9', 'err:The format of the Date ''wednesday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('thu|ret', 'Yes|2031-08-21');
        Observer.Expect('thu|stm', 'ok|2031-08-21');
        Observer.Expect('thu|ret9', 'No|2001-03-02');
        Observer.Expect('thu|stm9', 'err:The format of the Date ''thu'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('thursday|ret', 'Yes|2031-08-21');
        Observer.Expect('thursday|stm', 'ok|2031-08-21');
        Observer.Expect('thursday|ret9', 'No|2001-03-02');
        Observer.Expect('thursday|stm9', 'err:The format of the Date ''thursday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('fri|ret', 'Yes|2031-08-22');
        Observer.Expect('fri|stm', 'ok|2031-08-22');
        Observer.Expect('fri|ret9', 'No|2001-03-02');
        Observer.Expect('fri|stm9', 'err:The format of the Date ''fri'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('friday|ret', 'Yes|2031-08-22');
        Observer.Expect('friday|stm', 'ok|2031-08-22');
        Observer.Expect('friday|ret9', 'No|2001-03-02');
        Observer.Expect('friday|stm9', 'err:The format of the Date ''friday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('sat|ret', 'Yes|2031-08-23');
        Observer.Expect('sat|stm', 'ok|2031-08-23');
        Observer.Expect('sat|ret9', 'No|2001-03-02');
        Observer.Expect('sat|stm9', 'err:The format of the Date ''sat'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('saturday|ret', 'Yes|2031-08-23');
        Observer.Expect('saturday|stm', 'ok|2031-08-23');
        Observer.Expect('saturday|ret9', 'No|2001-03-02');
        Observer.Expect('saturday|stm9', 'err:The format of the Date ''saturday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('sun|ret', 'Yes|2031-08-24');
        Observer.Expect('sun|stm', 'ok|2031-08-24');
        Observer.Expect('sun|ret9', 'No|2001-03-02');
        Observer.Expect('sun|stm9', 'err:The format of the Date ''sun'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('sunday|ret', 'Yes|2031-08-24');
        Observer.Expect('sunday|stm', 'ok|2031-08-24');
        Observer.Expect('sunday|ret9', 'No|2001-03-02');
        Observer.Expect('sunday|stm9', 'err:The format of the Date ''sunday'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('e|ret', 'No|2001-03-02');
        Observer.Expect('e|stm', 'err:The format of the Date ''e'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('e|ret9', 'No|2001-03-02');
        Observer.Expect('e|stm9', 'err:The format of the Date ''e'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('h|ret', 'No|2001-03-02');
        Observer.Expect('h|stm', 'err:The format of the Date ''h'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('h|ret9', 'No|2001-03-02');
        Observer.Expect('h|stm9', 'err:The format of the Date ''h'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('r|ret', 'No|2001-03-02');
        Observer.Expect('r|stm', 'err:The format of the Date ''r'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('r|ret9', 'No|2001-03-02');
        Observer.Expect('r|stm9', 'err:The format of the Date ''r'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('u|ret', 'No|2001-03-02');
        Observer.Expect('u|stm', 'err:The format of the Date ''u'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('u|ret9', 'No|2001-03-02');
        Observer.Expect('u|stm9', 'err:The format of the Date ''u'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a|ret', 'No|2001-03-02');
        Observer.Expect('a|stm', 'err:The format of the Date ''a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('a|ret9', 'No|2001-03-02');
        Observer.Expect('a|stm9', 'err:The format of the Date ''a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_WeekdayLettersDigits()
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
        Observer.Expect('mo1|ret', 'Yes|2030-12-30');
        Observer.Expect('mo1|stm', 'ok|2030-12-30');
        Observer.Expect('mo1|ret9', 'No|2001-03-02');
        Observer.Expect('mo1|stm9', 'err:The format of the Date ''mo1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tu12|ret', 'Yes|2031-03-18');
        Observer.Expect('tu12|stm', 'ok|2031-03-18');
        Observer.Expect('tu12|ret9', 'No|2001-03-02');
        Observer.Expect('tu12|stm9', 'err:The format of the Date ''tu12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('we3|ret', 'Yes|2031-01-15');
        Observer.Expect('we3|stm', 'ok|2031-01-15');
        Observer.Expect('we3|ret9', 'No|2001-03-02');
        Observer.Expect('we3|stm9', 'err:The format of the Date ''we3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1th|ret', 'Yes|2031-08-01');
        Observer.Expect('1th|stm', 'ok|2031-08-01');
        Observer.Expect('1th|ret9', 'No|2001-03-02');
        Observer.Expect('1th|stm9', 'err:The format of the Date ''1th'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12fr|ret', 'Yes|2031-08-12');
        Observer.Expect('12fr|stm', 'ok|2031-08-12');
        Observer.Expect('12fr|ret9', 'No|2001-03-02');
        Observer.Expect('12fr|stm9', 'err:The format of the Date ''12fr'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('sa1|ret', 'Yes|2031-01-04');
        Observer.Expect('sa1|stm', 'ok|2031-01-04');
        Observer.Expect('sa1|ret9', 'No|2001-03-02');
        Observer.Expect('sa1|stm9', 'err:The format of the Date ''sa1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('su1|ret', 'Yes|2031-01-05');
        Observer.Expect('su1|stm', 'ok|2031-01-05');
        Observer.Expect('su1|ret9', 'No|2001-03-02');
        Observer.Expect('su1|stm9', 'err:The format of the Date ''su1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('f1|ret', 'Yes|2031-01-03');
        Observer.Expect('f1|stm', 'ok|2031-01-03');
        Observer.Expect('f1|ret9', 'No|2001-03-02');
        Observer.Expect('f1|stm9', 'err:The format of the Date ''f1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('s1|ret', 'Yes|2031-01-05');
        Observer.Expect('s1|stm', 'ok|2031-01-05');
        Observer.Expect('s1|ret9', 'No|2001-03-02');
        Observer.Expect('s1|stm9', 'err:The format of the Date ''s1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('th1|ret', 'Yes|2031-01-02');
        Observer.Expect('th1|stm', 'ok|2031-01-02');
        Observer.Expect('th1|ret9', 'No|2001-03-02');
        Observer.Expect('th1|stm9', 'err:The format of the Date ''th1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;








    [Test]
    procedure Date_SecondWorkDate()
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
        Observer.Expect('w|ret', 'Yes|2029-02-28');
        Observer.Expect('w|stm', 'ok|2029-02-28');
        Observer.Expect('w|ret9', 'No|2001-03-02');
        Observer.Expect('w|stm9', 'err:The format of the Date ''w'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('m|ret', 'Yes|2029-02-26');
        Observer.Expect('m|stm', 'ok|2029-02-26');
        Observer.Expect('m|ret9', 'No|2001-03-02');
        Observer.Expect('m|stm9', 'err:The format of the Date ''m'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('tu|ret', 'Yes|2029-02-27');
        Observer.Expect('tu|stm', 'ok|2029-02-27');
        Observer.Expect('tu|ret9', 'No|2001-03-02');
        Observer.Expect('tu|stm9', 'err:The format of the Date ''tu'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('f|ret', 'Yes|2029-03-02');
        Observer.Expect('f|stm', 'ok|2029-03-02');
        Observer.Expect('f|ret9', 'No|2001-03-02');
        Observer.Expect('f|stm9', 'err:The format of the Date ''f'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('s|ret', 'Yes|2029-03-04');
        Observer.Expect('s|stm', 'ok|2029-03-04');
        Observer.Expect('s|ret9', 'No|2001-03-02');
        Observer.Expect('s|stm9', 'err:The format of the Date ''s'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('12a|ret', 'Yes|2029-02-12');
        Observer.Expect('12a|stm', 'ok|2029-02-12');
        Observer.Expect('12a|ret9', 'No|2001-03-02');
        Observer.Expect('12a|stm9', 'err:The format of the Date ''12a'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('1a2|ret', 'Yes|2029-01-02');
        Observer.Expect('1a2|stm', 'ok|2029-01-02');
        Observer.Expect('1a2|ret9', 'No|2001-03-02');
        Observer.Expect('1a2|stm9', 'err:The format of the Date ''1a2'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('m1|ret', 'Yes|2029-01-01');
        Observer.Expect('m1|stm', 'ok|2029-01-01');
        Observer.Expect('m1|ret9', 'No|2001-03-02');
        Observer.Expect('m1|stm9', 'err:The format of the Date ''m1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('m12|ret', 'Yes|2029-03-19');
        Observer.Expect('m12|stm', 'ok|2029-03-19');
        Observer.Expect('m12|ret9', 'No|2001-03-02');
        Observer.Expect('m12|stm9', 'err:The format of the Date ''m12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('c|ret', 'Yes|2029-02-28');
        Observer.Expect('c|stm', 'ok|2029-02-28');
        Observer.Expect('c|ret9', 'No|2001-03-02');
        Observer.Expect('c|stm9', 'err:The format of the Date ''c'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Expect('D|ret', 'Yes|2029-02-28');
        Observer.Expect('D|stm', 'ok|2029-02-28');
        Observer.Expect('D|ret9', 'No|2001-03-02');
        Observer.Expect('D|stm9', 'err:The format of the Date ''D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|2001-03-02');
        Observer.Verify();
    end;







}
