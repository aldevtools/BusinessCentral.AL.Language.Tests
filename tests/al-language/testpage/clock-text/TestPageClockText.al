// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); the objects of TestPageClockTextObjects.al
// Area: clock texts given to TestPage SetValue on a Time and a DateTime control, on a card field, a page variable and a field in a part;
//   and a few of them written with FieldRef.Value and FieldRef.Validate (al-runner 12364). Session language 1033.
// Facts:
//   - A Time control reads 12.34, 12,34, 12;34, 12-34, 12 34, 1234, 123456, 9, 9 PM, 9PM, 9p, 0 AM, 12 AM, 00:00 and blanks around the time.
//     It refuses 930, 9:05 a.m., 13 PM, 24:00, 12:34., .12 and abc. A blank text clears the value.
//   - A DateTime control reads the same clock forms after a date. A clock text alone is refused: "The date is not valid." for 12:34 and
//     9.05 PM, the type error for 12.34 and 1234.
//   - The validate trigger sees the text's value with all its milliseconds. A table field is then stored rounded as SQL rounds it:
//     12:34:56.789 becomes 12:34:56.79 and 23:59:59.999 becomes 00:00:00. A page variable is not rounded and is not stored.
//   - Only the refusal of a card field ends with "(Select Refresh to discard errors)"; a page variable and a field in a part do not.
//   - FieldRef.Value and FieldRef.Validate do not read a clock text: they raise the conversion error of the BC version.
// Each observation is one cell: the refusal (empty when accepted), S = the stored value of the table field, V = what the validate trigger saw
// and C = the text of the control. A page variable stores nothing, so S stays the value the test put into the table.
// Not measured here: other session languages. List, repeater and request page controls are in TestPageClockRoute.al.
// Probe: written against BC 28.5; the values were observed on BC, never guessed.
// BC versions: 27.5+

codeunit 92346 "CTX TestPage Clock Text Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Route: Text;
        IsDT: Boolean;

    [TryFunction]
    local procedure TrySetRec(var P: TestPage "CTX Clock Card"; Txt: Text)
    begin
        if IsDT then
            P.DT.SetValue(Txt)
        else
            P.T.SetValue(Txt);
    end;

    [TryFunction]
    local procedure TrySetVar(var P: TestPage "CTX Clock Vars"; Txt: Text)
    begin
        if IsDT then
            P.GDT.SetValue(Txt)
        else
            P.GT.SetValue(Txt);
    end;

    [TryFunction]
    local procedure TrySetPart(var P: TestPage "CTX Clock Host"; Txt: Text)
    begin
        if IsDT then
            P.Sub.DT.SetValue(Txt)
        else
            P.Sub.T.SetValue(Txt);
    end;

    local procedure Err(): Text
    var
        S: Text;
    begin
        S := 'E ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        ClearLastError();
        exit(S);
    end;

    local procedure Cell(Txt: Text): Text
    var
        Rec: Record "CTX Clock";
        Log: Codeunit "CTX Clock Log";
        Card: TestPage "CTX Clock Card";
        Vars: TestPage "CTX Clock Vars";
        Host: TestPage "CTX Clock Host";
        Ctl: Text;
        Res: Text;
    begin
        Rec.DeleteAll();
        Rec."Code" := 'X';
        Rec.T := 010101T;
        Rec.DT := CreateDateTime(DMY2Date(1, 1, 2024), 010101T);
        Rec.Insert();
        Log.Reset();
        case Route of
            'card':
                begin
                    Card.OpenEdit();
                    Card.GoToRecord(Rec);
                    if not TrySetRec(Card, Txt) then
                        Res := Err()
                    else
                        if IsDT then
                            Ctl := Card.DT.Value()
                        else
                            Ctl := Card.T.Value();
                    Card.Close();
                end;
            'variable':
                begin
                    Vars.OpenEdit();
                    if not TrySetVar(Vars, Txt) then
                        Res := Err()
                    else
                        if IsDT then
                            Ctl := Vars.GDT.Value()
                        else
                            Ctl := Vars.GT.Value();
                    Vars.Close();
                end;
            'part':
                begin
                    Host.OpenEdit();
                    if not TrySetPart(Host, Txt) then
                        Res := Err()
                    else
                        if IsDT then
                            Ctl := Host.Sub.DT.Value()
                        else
                            Ctl := Host.Sub.T.Value();
                    Host.Close();
                end;
        end;
        Rec.Get('X');
        if IsDT then
            Res += ' S=' + Log.ShowDT(Rec.DT)
        else
            Res += ' S=' + Log.Show(Rec.T);
        exit(Res + ' V=' + Log.Get() + ' C=' + Ctl);
    end;

    // An accepted text: Seen is what the validate trigger saw, Stored what a table field holds afterwards, Ctl the text of the control.
    local procedure Accepted(Txt: Text; Seen: Text; Stored: Text; Ctl: Text)
    begin
        if Route = 'variable' then
            if IsDT then
                Stored := '2024-01-01  1:01:01'
            else
                Stored := ' 1:01:01';
        Observer.Observe(Txt, Cell(Txt));
        Observer.Expect(Txt, StrSubstNo(' S=%1 V=[%2] C=%3', Stored, Seen, Ctl));
    end;

    // A refused text: Reason is the last sentence of the message. Nothing is written and no validate trigger runs.
    local procedure Refused(Txt: Text; Reason: Text)
    var
        Control: Text;
        Suffix: Text;
        Stored: Text;
    begin
        case true of
            (Route = 'variable') and IsDT:
                Control := 'GDT';
            Route = 'variable':
                Control := 'GT';
            IsDT:
                Control := 'DT';
            else
                Control := 'T';
        end;
        if Route = 'card' then
            Suffix := ' (Select Refresh to discard errors)';
        if IsDT then
            Stored := '2024-01-01  1:01:01'
        else
            Stored := ' 1:01:01';
        Observer.Observe(Txt, Cell(Txt));
        Observer.Expect(Txt, StrSubstNo(
            'E TestValidation: Validation error for Field: %1,  Message = ''Your entry of ''%2'' is not an acceptable value for ''%1''. %3%4'' S=%5 V= C=',
            Control, Txt, Reason, Suffix, Stored));
    end;

    local procedure NotATime(Txt: Text)
    begin
        Refused(Txt, StrSubstNo('The value "%1" can''t be evaluated into type Time.', Txt));
    end;

    local procedure NotADateTime(Txt: Text)
    begin
        Refused(Txt, StrSubstNo('The value "%1" can''t be evaluated into type DateTime.', Txt));
    end;

    local procedure TimeAccepted(NewRoute: Text)
    var
        Language: Integer;
    begin
        Language := GlobalLanguage();
        GlobalLanguage(1033);
        Route := NewRoute;
        IsDT := false;
        Accepted('12.34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('9.05 PM', '21:05:00', '21:05:00', '9:05:00 PM');
        Accepted('12:34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12:34:56', '12:34:56', '12:34:56', '12:34:56 PM');
        Accepted('12:34:56.789', '12:34:56.789', '12:34:56.79', '12:34:56 PM');
        Accepted('1234', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('123456', '12:34:56', '12:34:56', '12:34:56 PM');
        Accepted('9', ' 9:00:00', ' 9:00:00', '9:00:00 AM');
        Accepted('9 PM', '21:00:00', '21:00:00', '9:00:00 PM');
        Accepted('9PM', '21:00:00', '21:00:00', '9:00:00 PM');
        Accepted('9p', '21:00:00', '21:00:00', '9:00:00 PM');
        Accepted('12.34.56', '12:34:56', '12:34:56', '12:34:56 PM');
        Accepted('12,34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12;34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12-34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12 34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('0 AM', ' 0:00:00', ' 0:00:00', '12:00:00 AM');
        Accepted('12 AM', ' 0:00:00', ' 0:00:00', '12:00:00 AM');
        Accepted('00:00', ' 0:00:00', ' 0:00:00', '12:00:00 AM');
        Accepted('23:59:59.999', '23:59:59.999', ' 0:00:00', '11:59:59 PM');
        Accepted(' 12:34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12:34 ', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted(' ', '0T', '0T', '');
        GlobalLanguage(Language);
    end;

    local procedure TimeRefused(NewRoute: Text)
    var
        Language: Integer;
    begin
        Language := GlobalLanguage();
        GlobalLanguage(1033);
        Route := NewRoute;
        IsDT := false;
        NotATime('930');
        NotATime('9:05 a.m.');
        NotATime('13 PM');
        NotATime('24:00');
        NotATime('12:34.');
        NotATime('.12');
        NotATime('abc');
        GlobalLanguage(Language);
    end;

    local procedure DateTimeTexts(NewRoute: Text)
    var
        Language: Integer;
    begin
        Language := GlobalLanguage();
        GlobalLanguage(1033);
        Route := NewRoute;
        IsDT := true;
        Accepted('03/05/25 12.34', '2025-03-05 12:34:00', '2025-03-05 12:34:00', '3/5/2025 12:34 PM');
        Accepted('03/05/25 9.05 PM', '2025-03-05 21:05:00', '2025-03-05 21:05:00', '3/5/2025 9:05 PM');
        Accepted('03/05/25 12:34', '2025-03-05 12:34:00', '2025-03-05 12:34:00', '3/5/2025 12:34 PM');
        Accepted('03/05/25 12:34:56.789', '2025-03-05 12:34:56.789', '2025-03-05 12:34:56.79', '3/5/2025 12:34 PM');
        Accepted('03/05/25 1234', '2025-03-05 12:34:00', '2025-03-05 12:34:00', '3/5/2025 12:34 PM');
        Accepted('03/05/25 9', '2025-03-05  9:00:00', '2025-03-05  9:00:00', '3/5/2025 9:00 AM');
        Accepted('03/05/25 9 PM', '2025-03-05 21:00:00', '2025-03-05 21:00:00', '3/5/2025 9:00 PM');
        Accepted('03/05/25 12,34', '2025-03-05 12:34:00', '2025-03-05 12:34:00', '3/5/2025 12:34 PM');
        Accepted('03/05/25 12-34', '2025-03-05 12:34:00', '2025-03-05 12:34:00', '3/5/2025 12:34 PM');
        Accepted('03/05/25', '2025-03-05  0:00:00', '2025-03-05  0:00:00', '3/5/2025 12:00 AM');
        Accepted(' ', '0DT', '0DT', '');
        Refused('03/05/25 13 PM', 'The date is not valid.');
        Refused('12:34', 'The date is not valid.');
        Refused('9.05 PM', 'The date is not valid.');
        NotADateTime('12.34');
        NotADateTime('1234');
        GlobalLanguage(Language);
    end;

    [Test]
    procedure CardTimeControl_SetValue_ClockForms_Accepted()
    begin
        TimeAccepted('card');
        Observer.Verify();
    end;

    [Test]
    procedure CardTimeControl_SetValue_ClockForms_Refused()
    begin
        TimeRefused('card');
        Observer.Verify();
    end;

    [Test]
    procedure CardDateTimeControl_SetValue_ClockForms()
    begin
        DateTimeTexts('card');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTimeControl_SetValue_ClockForms_Accepted()
    begin
        TimeAccepted('variable');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTimeControl_SetValue_ClockForms_Refused()
    begin
        TimeRefused('variable');
        Observer.Verify();
    end;

    [Test]
    procedure VariableDateTimeControl_SetValue_ClockForms()
    begin
        DateTimeTexts('variable');
        Observer.Verify();
    end;

    [Test]
    procedure PartTimeControl_SetValue_ClockForms_Accepted()
    begin
        TimeAccepted('part');
        Observer.Verify();
    end;

    [Test]
    procedure PartTimeControl_SetValue_ClockForms_Refused()
    begin
        TimeRefused('part');
        Observer.Verify();
    end;

    [Test]
    procedure PartDateTimeControl_SetValue_ClockForms()
    begin
        DateTimeTexts('part');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryWrite(var FRef: FieldRef; UseValidate: Boolean; V: Variant)
    begin
        if UseValidate then
            FRef.Validate(V)
        else
            FRef.Value := V;
    end;

    local procedure Write(Txt: Text; FieldNo: Integer; UseValidate: Boolean; V: Variant; SourceType: Text; TargetType: Text)
    var
        RecRef: RecordRef;
        FRef: FieldRef;
        Name: Text;
        Outcome: Text;
    begin
        Name := StrSubstNo('%1 %2 into %3, Validate %4', SourceType, Txt, TargetType, UseValidate);
        RecRef.Open(Database::"CTX Clock");
        FRef := RecRef.Field(FieldNo);
        if TryWrite(FRef, UseValidate, V) then
            Outcome := 'ok ' + Format(FRef.Value, 0, 9)
        else
            Outcome := Err();
        Observer.Observe(Name, Outcome);
#if BC28PLUS
        Observer.Expect(Name, StrSubstNo('E Evaluate:Conversion: The value "%1" can''t be evaluated into type %2.', Txt, TargetType));
#else
        Observer.Expect(Name, StrSubstNo('E Conversion: Unable to convert from Microsoft.Dynamics.Nav.Runtime.Nav%1 to System.DateTime.', SourceType));
#endif
    end;

    [Test]
    procedure FieldRef_ValueAndValidate_ClockText_Refused()
    var
        C: Code[20];
        Txt: Text;
        Language: Integer;
    begin
        Language := GlobalLanguage();
        GlobalLanguage(1033);
        Txt := '12.34';
        Write('12.34', 2, false, Txt, 'Text', 'Time');
        Write('12.34', 2, true, Txt, 'Text', 'Time');
        C := '9.05 PM';
        Write('9.05 PM', 2, false, C, 'Code', 'Time');
        Write('9.05 PM', 2, true, C, 'Code', 'Time');
        Txt := '03/05/25 12.34';
        Write('03/05/25 12.34', 3, false, Txt, 'Text', 'DateTime');
        Write('03/05/25 12.34', 3, true, Txt, 'Text', 'DateTime');
        GlobalLanguage(Language);
        Observer.Verify();
    end;
}
