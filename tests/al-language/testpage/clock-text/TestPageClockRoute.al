// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); the objects of TestPageClockRouteObjects.al
// Area: the routes a clock or date text can take into a Time, DateTime or Date field (al-runner 12364, 12608). Session language 1033.
// Facts:
//   - SetValue and Value := read the same texts the same way on a card field, a list repeater, a ListPart repeater, a page variable and a
//     report request page control. Only the refusal of a card field ends with "(Select Refresh to discard errors)".
//   - A Time control accepts 12/19/21 as 12:19:21 and 2021-12-19 as 20:21:12.19. It refuses 12.34. and 25:00.
//   - A DateTime control accepts one, two or three blanks between the date and the clock text, and every clock form a Time control accepts.
//   - 1/1/0001 0 is a blank DateTime. 1/1/0002 0 is accepted by the control and validated; a table field cannot store it: closing the page raises.
//   - Lookup() on a request page control whose OnLookup returns a text is refused for every text, without a reason; from 20 characters on the
//     message shows the first and last 8 characters.
//   - Record.Validate with a Variant, FieldRef.Validate and FieldRef.Value := never read a Text or Code into a Date, Time or DateTime field:
//     they raise the conversion error of the BC version, the field keeps its value and OnValidate does not run.
//   - Record.Validate with a Text or Code argument for such a field does not compile (AL0193).
// Each TestPage observation is one cell: the refusal (empty when accepted), S = the stored value of the table field (table places only),
// V = what the validate trigger saw and C = the text of the control.
// Further facts: any number of blanks works between date and clock text (also a blank followed by a tab); a tab alone does not.
//   A page that cannot store its DateTime raises on the first Close and closes on the second; GoToRecord, Next and OK() leave nothing
//   to raise. A request page with a SourceTable and a page variable in a list repeater refuse a looked-up text like any request page.
// Not asserted: Lookup() on a Time or DateTime control of a card, a list or part record field, or a page variable outside a repeater: BC
//   raises a .NET InvalidCastException (String to DateTime) that AL cannot trap, asserterror included, so no test can assert it.
// Not measured: other session languages, time zones for the 1753 boundary.
// Probe: measured on BC 27.5 and 28.5; the values were observed on BC, never guessed.
// BC versions: 27.5+

codeunit 94278 "CTX Clock Route Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Place: Text;
        Route: Text;
        IsDT: Boolean;
        CurTxt: Text;
        Res: Text;
        Ctl: Text;

    local procedure Err(): Text
    var
        S: Text;
    begin
        S := 'E ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        ClearLastError();
        exit(S);
    end;

    [TryFunction]
    local procedure TryCard(var P: TestPage "CTX Clock Route Card")
    begin
        if Route = 'set' then begin
            if IsDT then P.DT.SetValue(CurTxt) else P.T.SetValue(CurTxt);
        end else
            if IsDT then P.DT.Value := CurTxt else P.T.Value := CurTxt;
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "CTX Clock Route List")
    begin
        if Route = 'set' then begin
            if IsDT then P.DT.SetValue(CurTxt) else P.T.SetValue(CurTxt);
        end else
            if IsDT then P.DT.Value := CurTxt else P.T.Value := CurTxt;
    end;

    [TryFunction]
    local procedure TryPart(var P: TestPage "CTX Clock Route Host")
    begin
        if Route = 'set' then begin
            if IsDT then P.Sub.DT.SetValue(CurTxt) else P.Sub.T.SetValue(CurTxt);
        end else
            if IsDT then P.Sub.DT.Value := CurTxt else P.Sub.T.Value := CurTxt;
    end;

    [TryFunction]
    local procedure TryVars(var P: TestPage "CTX Clock Route Vars")
    begin
        if Route = 'set' then begin
            if IsDT then P.GDT.SetValue(CurTxt) else P.GT.SetValue(CurTxt);
        end else
            if IsDT then P.GDT.Value := CurTxt else P.GT.Value := CurTxt;
    end;

    [TryFunction]
    local procedure TryRequest(var P: TestRequestPage "CTX Clock Route Request")
    begin
        case Route of
            'set':
                if IsDT then P.GDT.SetValue(CurTxt) else P.GT.SetValue(CurTxt);
            'assign':
                if IsDT then P.GDT.Value := CurTxt else P.GT.Value := CurTxt;
            'lookup':
                if IsDT then P.GDT.Lookup() else P.GT.Lookup();
        end;
    end;

    [RequestPageHandler]
    procedure RequestHandler(var P: TestRequestPage "CTX Clock Route Request")
    begin
        if not TryRequest(P) then
            Res := Err()
        else
            if IsDT then
                Ctl := P.GDT.Value()
            else
                Ctl := P.GT.Value();
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "CTX Clock Route Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "CTX Clock Route List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseHost(var P: TestPage "CTX Clock Route Host")
    begin
        P.Close();
    end;

    local procedure TablePlace(): Boolean
    begin
        exit(Place in ['card', 'list', 'part']);
    end;

    local procedure Cell(Txt: Text): Text
    var
        Rec: Record "CTX Clock Route";
        Log: Codeunit "CTX Clock Route Log";
        Card: TestPage "CTX Clock Route Card";
        List: TestPage "CTX Clock Route List";
        Host: TestPage "CTX Clock Route Host";
        Vars: TestPage "CTX Clock Route Vars";
        Params: Text;
    begin
        if TablePlace() then begin
            Rec.DeleteAll();
            Rec."Code" := 'X';
            Rec.T := 010101T;
            Rec.DT := CreateDateTime(DMY2Date(1, 1, 2024), 010101T);
            Rec.Insert();
        end;
        Log.Reset(Txt);
        CurTxt := Txt;
        Res := '';
        Ctl := '';
        case Place of
            'card':
                begin
                    Card.OpenEdit();
                    Card.GoToRecord(Rec);
                    if not TryCard(Card) then
                        Res := Err()
                    else
                        if IsDT then Ctl := Card.DT.Value() else Ctl := Card.T.Value();
                    if not TryCloseCard(Card) then
                        Res += ' CLOSE:' + Err();
                end;
            'list':
                begin
                    List.OpenEdit();
                    List.GoToRecord(Rec);
                    if not TryList(List) then
                        Res := Err()
                    else
                        if IsDT then Ctl := List.DT.Value() else Ctl := List.T.Value();
                    if not TryCloseList(List) then
                        Res += ' CLOSE:' + Err();
                end;
            'part':
                begin
                    Host.OpenEdit();
                    Host.Sub.GoToRecord(Rec);
                    if not TryPart(Host) then
                        Res := Err()
                    else
                        if IsDT then Ctl := Host.Sub.DT.Value() else Ctl := Host.Sub.T.Value();
                    if not TryCloseHost(Host) then
                        Res += ' CLOSE:' + Err();
                end;
            'variable':
                begin
                    Vars.OpenEdit();
                    if not TryVars(Vars) then
                        Res := Err()
                    else
                        if IsDT then Ctl := Vars.GDT.Value() else Ctl := Vars.GT.Value();
                    Vars.Close();
                end;
            'request':
                Params := Report.RunRequestPage(Report::"CTX Clock Route Request");
        end;
        if TablePlace() then begin
            Rec.Get('X');
            if IsDT then
                Res += ' S=' + Log.ShowDT(Rec.DT)
            else
                Res += ' S=' + Log.Show(Rec.T);
        end;
        exit(Res + ' V=' + Log.Get() + ' C=' + Ctl);
    end;

    local procedure FieldName(): Text
    begin
        case true of
            (Place in ['variable', 'request']) and IsDT:
                exit('GDT');
            Place in ['variable', 'request']:
                exit('GT');
            IsDT:
                exit('DT');
        end;
        exit('T');
    end;

    local procedure Unchanged(): Text
    begin
        if not TablePlace() then
            exit('');
        if IsDT then
            exit(' S=2024-01-01  1:01:01');
        exit(' S= 1:01:01');
    end;

    // The same expectation for SetValue and for Value :=.
    local procedure Both(Txt: Text; Expected: Text)
    var
        Name: Text;
    begin
        Route := 'set';
        Name := Place + ' set ' + Txt;
        Observer.Observe(Name, Cell(Txt));
        Observer.Expect(Name, Expected);
        Route := 'assign';
        Name := Place + ' assign ' + Txt;
        Observer.Observe(Name, Cell(Txt));
        Observer.Expect(Name, Expected);
    end;

    // An accepted text: Seen is what the validate trigger saw, Stored what a table field holds afterwards, CtlText the text of the control.
    local procedure Accepted(Txt: Text; Seen: Text; Stored: Text; CtlText: Text)
    var
        S: Text;
    begin
        if TablePlace() then
            S := ' S=' + Stored;
        Both(Txt, S + ' V=[' + Seen + '] C=' + CtlText);
    end;

    local procedure Refused(Txt: Text; Reason: Text)
    var
        Suffix: Text;
    begin
        if Place = 'card' then
            Suffix := ' (Select Refresh to discard errors)';
        Both(Txt, StrSubstNo(
            'E TestValidation: Validation error for Field: %1,  Message = ''Your entry of ''%2'' is not an acceptable value for ''%1''. %3%4''',
            FieldName(), Txt, Reason, Suffix) + Unchanged() + ' V= C=');
    end;

    local procedure NotA(Txt: Text; TypeName: Text)
    begin
        Refused(Txt, StrSubstNo('The value "%1" can''t be evaluated into type %2.', Txt, TypeName));
    end;

    local procedure TimeCells(NewPlace: Text)
    var
        Lang: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Place := NewPlace;
        IsDT := false;
        Accepted('12:34', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12.34', '12:34:00', '12:34:00', '12:34:00 PM');
        NotA('12.34.', 'Time');
        Accepted('9', ' 9:00:00', ' 9:00:00', '9:00:00 AM');
        Accepted('1234', '12:34:00', '12:34:00', '12:34:00 PM');
        Accepted('12:34:56.789', '12:34:56.789', '12:34:56.79', '12:34:56 PM');
        Accepted('5:06 P', '17:06:00', '17:06:00', '5:06:00 PM');
        Accepted('12/19/21', '12:19:21', '12:19:21', '12:19:21 PM');
        Accepted('2021-12-19', '20:21:12.19', '20:21:12.19', '8:21:12 PM');
        NotA('25:00', 'Time');
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    // A DateTime control given a clock or date text with no date before it.
    local procedure BareCells(NewPlace: Text)
    var
        Lang: Integer;
        Nine: Date;
        NineISO: Text;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Place := NewPlace;
        IsDT := true;
        Refused('12:34', 'The date is not valid.');
        NotA('12.34', 'DateTime');
        NotA('12.34.', 'DateTime');
        // 9 is a day of the work date's month.
        Nine := DMY2Date(9, Date2DMY(WorkDate(), 2), Date2DMY(WorkDate(), 3));
        NineISO := Format(Nine, 0, '<Year4>-<Month,2>-<Day,2>') + '  0:00:00';
        Accepted('9', NineISO, NineISO,
            StrSubstNo('%1/%2/%3 12:00 AM', Date2DMY(Nine, 2), Date2DMY(Nine, 1), Format(Date2DMY(Nine, 3), 0, 9)));
        NotA('1234', 'DateTime');
        Refused('12:34:56.789', 'The date is not valid.');
        NotA('5:06 P', 'DateTime');
        Accepted('12/19/21', '2021-12-19  0:00:00', '2021-12-19  0:00:00', '12/19/2021 12:00 AM');
        Accepted('2021-12-19', '2021-12-19  0:00:00', '2021-12-19  0:00:00', '12/19/2021 12:00 AM');
        NotA('25:00', 'DateTime');
        Accepted('1/1/0001 0', '0DT', '0DT', '');
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    local procedure AfterDate(Clock: Text; SeenTime: Text; StoredTime: Text; CtlTime: Text)
    var
        Blanks: Text;
    begin
        foreach Blanks in Separators() do
            Accepted('03/05/25' + Blanks + Clock, '2025-03-05 ' + SeenTime,'2025-03-05 ' + StoredTime, '3/5/2025 ' + CtlTime);
    end;

    local procedure AfterDateRefused(Clock: Text)
    var
        Blanks: Text;
    begin
        foreach Blanks in Separators() do
            NotA('03/05/25' + Blanks + Clock, 'DateTime');
    end;

    local procedure Separators() L: List of [Text]
    begin
        L.Add(' ');
        L.Add('  ');
        L.Add('   ');
    end;

    local procedure DateAndClockCells(NewPlace: Text)
    var
        Lang: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Place := NewPlace;
        IsDT := true;
        AfterDate('12:34', '12:34:00', '12:34:00', '12:34 PM');
        AfterDate('12.34', '12:34:00', '12:34:00', '12:34 PM');
        AfterDateRefused('12.34.');
        AfterDate('9', ' 9:00:00', ' 9:00:00', '9:00 AM');
        AfterDate('1234', '12:34:00', '12:34:00', '12:34 PM');
        AfterDate('12:34:56.789', '12:34:56.789', '12:34:56.79', '12:34 PM');
        AfterDate('5:06 P', '17:06:00', '17:06:00', '5:06 PM');
        AfterDate('12/19/21', '12:19:21', '12:19:21', '12:19 PM');
        AfterDate('2021-12-19', '20:21:12.19', '20:21:12.19', '8:21 PM');
        AfterDateRefused('25:00');
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    // The second year: a table field cannot store it, a variable holds it.
    local procedure YearTwo(NewPlace: Text)
    var
        Lang: Integer;
        Expected: Text;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Place := NewPlace;
        IsDT := true;
        if TablePlace() then
            Expected := ' CLOSE:E TestWrapped: Cannot write the value 01/01/0002 12:00 AM to the field DT in the table CTX Clock Route' +
                ' because the value is either too long or the content is invalid. S=2024-01-01  1:01:01';
        Both('1/1/0002 0', Expected + ' V=[0002-01-01  0:00:00] C=1/1/0002 12:00 AM');
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    local procedure LookupCell(Txt: Text)
    var
        Shown: Text;
        Name: Text;
    begin
        Route := 'lookup';
        Shown := Txt;
        if StrLen(Txt) >= 20 then
            Shown := CopyStr(Txt, 1, 8) + '...' + CopyStr(Txt, StrLen(Txt) - 7);
        Name := 'request lookup ' + FieldName() + ' ' + Txt;
        Observer.Observe(Name, Cell(Txt));
        Observer.Expect(Name, StrSubstNo(
            'E TestValidation: Validation error for Field: %1,  Message = ''Your entry of ''%2'' is not an acceptable value for ''%1''.'' V= C=',
            FieldName(), Shown));
    end;

    local procedure ClockTexts() L: List of [Text]
    begin
        L.Add('12:34');
        L.Add('12.34');
        L.Add('12.34.');
        L.Add('9');
        L.Add('1234');
        L.Add('12:34:56.789');
        L.Add('5:06 P');
        L.Add('12/19/21');
        L.Add('2021-12-19');
        L.Add('25:00');
    end;

    [Test]
    procedure CardField_TimeTexts()
    begin
        TimeCells('card');
    end;

    [Test]
    procedure ListRepeater_TimeTexts()
    begin
        TimeCells('list');
    end;

    [Test]
    procedure ListPartRepeater_TimeTexts()
    begin
        TimeCells('part');
    end;

    [Test]
    procedure PageVariable_TimeTexts()
    begin
        TimeCells('variable');
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure RequestPage_TimeTexts()
    begin
        TimeCells('request');
    end;

    [Test]
    procedure CardField_DateTimeTextsWithoutDate()
    begin
        BareCells('card');
    end;

    [Test]
    procedure ListRepeater_DateTimeTextsWithoutDate()
    begin
        BareCells('list');
    end;

    [Test]
    procedure ListPartRepeater_DateTimeTextsWithoutDate()
    begin
        BareCells('part');
    end;

    [Test]
    procedure PageVariable_DateTimeTextsWithoutDate()
    begin
        BareCells('variable');
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure RequestPage_DateTimeTextsWithoutDate()
    begin
        BareCells('request');
    end;

    [Test]
    procedure CardField_DateAndClockTexts()
    begin
        DateAndClockCells('card');
    end;

    [Test]
    procedure ListRepeater_DateAndClockTexts()
    begin
        DateAndClockCells('list');
    end;

    [Test]
    procedure ListPartRepeater_DateAndClockTexts()
    begin
        DateAndClockCells('part');
    end;

    [Test]
    procedure PageVariable_DateAndClockTexts()
    begin
        DateAndClockCells('variable');
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure RequestPage_DateAndClockTexts()
    begin
        DateAndClockCells('request');
    end;

    [Test]
    procedure CardField_YearTwo()
    begin
        YearTwo('card');
    end;

    [Test]
    procedure ListRepeater_YearTwo()
    begin
        YearTwo('list');
    end;

    [Test]
    procedure ListPartRepeater_YearTwo()
    begin
        YearTwo('part');
    end;

    [Test]
    procedure PageVariable_YearTwo()
    begin
        YearTwo('variable');
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure RequestPage_YearTwo()
    begin
        YearTwo('request');
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure RequestPage_LookupTextRefused()
    var
        Lang: Integer;
        Txt: Text;
        Blanks: Text;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Place := 'request';
        IsDT := false;
        foreach Txt in ClockTexts() do
            LookupCell(Txt);
        IsDT := true;
        foreach Txt in ClockTexts() do
            LookupCell(Txt);
        foreach Blanks in Separators() do
            foreach Txt in ClockTexts() do
                LookupCell('03/05/25' + Blanks + Txt);
        LookupCell('1/1/0001 0');
        LookupCell('1/1/0002 0');
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    // Record.Validate (only with a Variant), FieldRef.Validate and FieldRef.Value :=.
    [TryFunction]
    local procedure TryRecord(var Rec: Record "CTX Clock Route"; Target: Text; V: Variant)
    begin
        case Target of
            'Date':
                Rec.Validate(D, V);
            'Time':
                Rec.Validate(T, V);
            'DateTime':
                Rec.Validate(DT, V);
        end;
    end;

    [TryFunction]
    local procedure TryFieldRef(var FRef: FieldRef; Method: Text; Kind: Text; Txt: Text)
    var
        C: Code[50];
        V: Variant;
    begin
        C := CopyStr(Txt, 1, 50);
        if Kind = 'variant text' then
            V := Txt;
        if Kind = 'variant code' then
            V := C;
        if Method = 'FieldRef.Validate' then
            case Kind of
                'text':
                    FRef.Validate(Txt);
                'code':
                    FRef.Validate(C);
                else
                    FRef.Validate(V);
            end
        else
            case Kind of
                'text':
                    FRef.Value := Txt;
                'code':
                    FRef.Value := C;
                else
                    FRef.Value := V;
            end;
    end;

    local procedure RecordCell(Method: Text; Kind: Text; Target: Text; Txt: Text)
    var
        Rec: Record "CTX Clock Route";
        Log: Codeunit "CTX Clock Route Log";
        RecRef: RecordRef;
        FRef: FieldRef;
        V: Variant;
        C: Code[50];
        Outcome: Text;
        Name: Text;
        Expected: Text;
        CodeKind: Boolean;
        Same: Boolean;
    begin
        Rec.D := DMY2Date(1, 1, 2024);
        Rec.T := 010101T;
        Rec.DT := CreateDateTime(DMY2Date(1, 1, 2024), 010101T);
        Log.Reset('');
        C := CopyStr(Txt, 1, 50);
        CodeKind := Kind in ['code', 'variant code'];
        if Method = 'Record.Validate' then begin
            if CodeKind then
                V := C
            else
                V := Txt;
            if not TryRecord(Rec, Target, V) then
                Outcome := Err();
        end else begin
            RecRef.GetTable(Rec);
            case Target of
                'Date':
                    FRef := RecRef.Field(4);
                'Time':
                    FRef := RecRef.Field(2);
                'DateTime':
                    FRef := RecRef.Field(3);
            end;
            if not TryFieldRef(FRef, Method, Kind, Txt) then
                Outcome := Err();
            RecRef.SetTable(Rec);
        end;
        Same := (Rec.D = DMY2Date(1, 1, 2024)) and (Rec.T = 010101T) and (Rec.DT = CreateDateTime(DMY2Date(1, 1, 2024), 010101T));
#if BC28PLUS
        if CodeKind then
            Txt := C;
        if Target = 'Date' then
            Expected := 'E Evaluate:Conversion: The format of the Date ''' + Txt + ''' does not match your device''s date settings.\\' +
                'Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). ' +
                'Alternatively, you can always use the format ''yyyy-mm-dd''.'
        else
            Expected := StrSubstNo('E Evaluate:Conversion: The value "%1" can''t be evaluated into type %2.', Txt, Target);
#else
        if CodeKind then
            Expected := 'E Conversion: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime.'
        else
            Expected := 'E Conversion: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.';
#endif
        Name := StrSubstNo('%1 %2 into %3: %4', Method, Kind, Target, Txt);
        Observer.Observe(Name, StrSubstNo('%1 unchanged=%2 V=%3', Outcome, Same, Log.Get()));
        Observer.Expect(Name, StrSubstNo('%1 unchanged=%2 V=', Expected, true));
    end;

    local procedure RecordCells(Method: Text; Target: Text)
    var
        Texts: List of [Text];
        Kinds: List of [Text];
        Kind: Text;
        Txt: Text;
        Lang: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Texts.Add('12.34');
        Texts.Add('12:34');
        Texts.Add('2025-03-05');
        Texts.Add('2025-03-05T12:34:56Z');
        Texts.Add('03/05/25');
        Texts.Add('abc');
        if Method <> 'Record.Validate' then begin
            Kinds.Add('text');
            Kinds.Add('code');
        end;
        Kinds.Add('variant text');
        Kinds.Add('variant code');
        foreach Kind in Kinds do
            foreach Txt in Texts do
                RecordCell(Method, Kind, Target, Txt);
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    [Test]
    procedure RecordValidate_VariantText_IntoDate_Refused()
    begin
        RecordCells('Record.Validate', 'Date');
    end;

    [Test]
    procedure RecordValidate_VariantText_IntoTime_Refused()
    begin
        RecordCells('Record.Validate', 'Time');
    end;

    [Test]
    procedure RecordValidate_VariantText_IntoDateTime_Refused()
    begin
        RecordCells('Record.Validate', 'DateTime');
    end;

    [Test]
    procedure FieldRefValidate_Text_IntoDate_Refused()
    begin
        RecordCells('FieldRef.Validate', 'Date');
    end;

    [Test]
    procedure FieldRefValidate_Text_IntoTime_Refused()
    begin
        RecordCells('FieldRef.Validate', 'Time');
    end;

    [Test]
    procedure FieldRefValidate_Text_IntoDateTime_Refused()
    begin
        RecordCells('FieldRef.Validate', 'DateTime');
    end;

    [Test]
    procedure FieldRefValue_Text_IntoDate_Refused()
    begin
        RecordCells('FieldRef.Value', 'Date');
    end;

    [Test]
    procedure FieldRefValue_Text_IntoTime_Refused()
    begin
        RecordCells('FieldRef.Value', 'Time');
    end;

    [Test]
    procedure FieldRefValue_Text_IntoDateTime_Refused()
    begin
        RecordCells('FieldRef.Value', 'DateTime');
    end;

    local procedure StartVariable(DT: Boolean) Lang: Integer
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Place := 'variable';
        IsDT := DT;
    end;

    local procedure Finish(Lang: Integer)
    begin
        Observer.Verify();
        GlobalLanguage(Lang);
    end;

    local procedure Tab() T: Text[1]
    begin
        T := ' ';
        T[1] := 9;
    end;

    // From 20 characters on, the message shows the first and last 8 characters of the entry.
    local procedure RefusedEntry(Txt: Text; Reason: Text)
    var
        Shown: Text;
    begin
        Shown := Txt;
        if StrLen(Txt) >= 20 then
            Shown := CopyStr(Txt, 1, 8) + '...' + CopyStr(Txt, StrLen(Txt) - 7);
        Both(Txt, StrSubstNo(
            'E TestValidation: Validation error for Field: %1,  Message = ''Your entry of ''%2'' is not an acceptable value for ''%1''. %3'' V= C=',
            FieldName(), Shown.Replace(Tab(), '\t'), Reason.Replace(Tab(), '\t')));
    end;

    local procedure NotEvaluated(Txt: Text; TypeName: Text)
    begin
        RefusedEntry(Txt, StrSubstNo('The value "%1" can''t be evaluated into type %2.', Txt, TypeName));
    end;

    [Test]
    procedure PageVariable_DateAndClock_AnyBlankCountAndDateForm()
    var
        Lang: Integer;
        DateTxt: Text;
        Sep: Text;
    begin
        Lang := StartVariable(true);
        foreach DateTxt in '03/05/25;3/5/25;03/05/2025;2025-03-05'.Split(';') do
            foreach Sep in ' ;    ;          '.Split(';') do begin
                Accepted(DateTxt + Sep + '12.34', '2025-03-05 12:34:00', '', '3/5/2025 12:34 PM');
                Accepted(DateTxt + Sep + '5:06 P', '2025-03-05 17:06:00', '', '3/5/2025 5:06 PM');
                NotEvaluated(DateTxt + Sep + '12.34.', 'DateTime');
                NotEvaluated(DateTxt + Sep + '25:00', 'DateTime');
            end;
        foreach DateTxt in '03/05/25;2025-03-05'.Split(';') do
            Accepted(DateTxt + ' ' + Tab() + '1234', '2025-03-05 12:34:00', '', '3/5/2025 12:34 PM');
        Finish(Lang);
    end;

    [Test]
    procedure PageVariable_DateAndClock_TabAlone()
    var
        Lang: Integer;
        Clock: Text;
    begin
        Lang := StartVariable(true);
        // A tab alone: the slash forms keep the date and drop the clock text.
        foreach Clock in '12.34;12.34.;25:00'.Split(';') do
            Accepted('03/05/25' + Tab() + Clock, '2025-03-05  0:00:00', '', '3/5/2025 12:00 AM');
        NotEvaluated('03/05/25' + Tab() + '5:06 P', 'DateTime');
        RefusedEntry('2025-03-05' + Tab() + '12:34', 'The date is not valid.');
        NotEvaluated('2025-03-05' + Tab() + '1234', 'DateTime');
        Finish(Lang);
    end;

    [Test]
    procedure PageVariable_DateAndClock_NoBlankAndNoSuchDate()
    var
        Lang: Integer;
    begin
        Lang := StartVariable(true);
        Accepted('03/05/2512.34', '2512-03-05  0:00:00', '', '3/5/2512 12:00 AM');
        NotEvaluated('03/05/251234', 'DateTime');
        NotEvaluated('03/05/202512:34', 'DateTime');
        NotEvaluated('2025-03-0512.34', 'DateTime');
        NotEvaluated('02/30/25 12.34', 'DateTime');
        NotEvaluated('2025-02-30 12:34', 'DateTime');
        NotEvaluated('03/05/25 abc', 'DateTime');
        Finish(Lang);
    end;

    local procedure TimeBound(Txt: Text; Seen: Text; CtlTime: Text)
    begin
        if IsDT then
            // A DateTime control shows the time without seconds.
            Accepted('03/05/25 ' + Txt, '2025-03-05 ' + Seen, '', '3/5/2025 ' + DelStr(CtlTime, StrLen(CtlTime) - 5, 3))
        else
            Accepted(Txt, Seen, '', CtlTime);
    end;

    local procedure TimeBounds(DT: Boolean)
    var
        Lang: Integer;
        Txt: Text;
        Prefix: Text;
        TypeName: Text;
    begin
        Lang := StartVariable(DT);
        TypeName := 'Time';
        if DT then begin
            Prefix := '03/05/25 ';
            TypeName := 'DateTime';
        end;
        TimeBound('0:00', ' 0:00:00', '12:00:00 AM');
        TimeBound('9:05', ' 9:05:00', '9:05:00 AM');
        TimeBound('12:59', '12:59:00', '12:59:00 PM');
        TimeBound('23:59', '23:59:00', '11:59:00 PM');
        TimeBound('2359', '23:59:00', '11:59:00 PM');
        TimeBound('235959', '23:59:59', '11:59:59 PM');
        TimeBound('23:59:59.999', '23:59:59.999', '11:59:59 PM');
        foreach Txt in '24:00;24:01;99:99;12:60;13:75;12:34:60;2400;2360'.Split(';') do
            NotEvaluated(Prefix + Txt, TypeName);
        if DT then
            RefusedEntry('03/05/25 23:59:59.9999', 'The date is not valid.')
        else
            NotEvaluated('23:59:59.9999', 'Time');
        Finish(Lang);
    end;

    [Test]
    procedure PageVariable_TimeBounds()
    begin
        TimeBounds(false);
    end;

    [Test]
    procedure PageVariable_TimeBoundsAfterDate()
    begin
        TimeBounds(true);
    end;

    [Test]
    procedure PageVariable_TimeBoundsWithoutDate()
    var
        Lang: Integer;
        Txt: Text;
    begin
        Lang := StartVariable(true);
        foreach Txt in '12:59;23:59;12:34:59'.Split(';') do
            RefusedEntry(Txt, 'The date is not valid.');
        foreach Txt in '24:00;12:60;13:75;2359;2400'.Split(';') do
            NotEvaluated(Txt, 'DateTime');
        Accepted('0:00', Format(Today(), 0, '<Year4>-<Month,2>-<Day,2>') + '  0:00:00', '',
            Format(Today(), 0, '<Month>/<Day>/<Year4>').TrimStart() + ' 12:00 AM');
        Finish(Lang);
    end;

    local procedure Unstorable(var Rec: Record "CTX Clock Route")
    var
        Log: Codeunit "CTX Clock Route Log";
    begin
        Log.Reset('');
        Rec.DeleteAll();
        Rec."Code" := 'Y';
        Rec.DT := CreateDateTime(DMY2Date(1, 1, 2024), 010101T);
        Rec.Insert();
        Rec."Code" := 'X';
        Rec.Insert();
        Commit();
    end;

    local procedure CheckClose(Name: Text; FirstError: Text)
    var
        Rec: Record "CTX Clock Route";
        Log: Codeunit "CTX Clock Route Log";
    begin
        Rec.Get('X');
        Observer.Observe(Name, FirstError + ' S=' + Log.ShowDT(Rec.DT));
        Observer.Expect(Name,
            'E TestWrapped: Cannot write the value 01/01/0002 12:00 AM to the field DT in the table CTX Clock Route' +
            ' because the value is either too long or the content is invalid. S=2024-01-01  1:01:01');
    end;

    [TryFunction]
    local procedure TryCloseDocument(var P: TestPage "CTX Clock Route Document")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseWorksheet(var P: TestPage "CTX Clock Route Worksheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var P: TestPage "CTX Clock Route ListPlus")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseDialog(var P: TestPage "CTX Clock Route Dialog")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseCardPartHost(var P: TestPage "CTX Clock Route CardPart Host")
    begin
        P.Close();
    end;

    [Test]
    procedure OtherPageKinds_YearTwo_FirstCloseRaisesSecondCloses()
    var
        Rec: Record "CTX Clock Route";
        Document: TestPage "CTX Clock Route Document";
        Worksheet: TestPage "CTX Clock Route Worksheet";
        ListPlus: TestPage "CTX Clock Route ListPlus";
        Dialog: TestPage "CTX Clock Route Dialog";
        CardPartHost: TestPage "CTX Clock Route CardPart Host";
        Card: TestPage "CTX Clock Route Card";
        Lang: Integer;
        First: Text;
    begin
        Lang := StartVariable(true);

        Unstorable(Rec);
        Document.OpenEdit();
        Document.GoToRecord(Rec);
        Document.DT.SetValue('1/1/0002 0');
        if not TryCloseDocument(Document) then First := Err() else First := 'closed';
        Document.Close();
        CheckClose('document', First);

        Unstorable(Rec);
        Worksheet.OpenEdit();
        Worksheet.GoToRecord(Rec);
        Worksheet.DT.SetValue('1/1/0002 0');
        if not TryCloseWorksheet(Worksheet) then First := Err() else First := 'closed';
        Worksheet.Close();
        CheckClose('worksheet', First);

        Unstorable(Rec);
        ListPlus.OpenEdit();
        ListPlus.GoToRecord(Rec);
        ListPlus.DT.SetValue('1/1/0002 0');
        if not TryCloseListPlus(ListPlus) then First := Err() else First := 'closed';
        ListPlus.Close();
        CheckClose('listplus', First);

        Unstorable(Rec);
        Dialog.OpenEdit();
        Dialog.GoToRecord(Rec);
        Dialog.DT.SetValue('1/1/0002 0');
        if not TryCloseDialog(Dialog) then First := Err() else First := 'closed';
        Dialog.Close();
        CheckClose('standarddialog', First);

        Unstorable(Rec);
        CardPartHost.OpenEdit();
        CardPartHost.Sub.GoToRecord(Rec);
        CardPartHost.Sub.DT.SetValue('1/1/0002 0');
        if not TryCloseCardPartHost(CardPartHost) then First := Err() else First := 'closed';
        CardPartHost.Close();
        CheckClose('cardpart', First);

        Unstorable(Rec);
        Card.OpenNew();
        Card.GoToRecord(Rec);
        Card.DT.SetValue('1/1/0002 0');
        if not TryCloseCard(Card) then First := Err() else First := 'closed';
        Card.Close();
        CheckClose('card opened new', First);

        Finish(Lang);
    end;

    [TryFunction]
    local procedure TryGoTo(var P: TestPage "CTX Clock Route Card"; var Rec: Record "CTX Clock Route")
    begin
        P.GoToRecord(Rec);
    end;

    // A move away from the row takes the failed save: the next Close does not raise it and the row keeps its value.
    [Test]
    procedure Card_YearTwo_LeftByAMoveOrOk()
    var
        Rec: Record "CTX Clock Route";
        Other: Record "CTX Clock Route";
        Log: Codeunit "CTX Clock Route Log";
        Card: TestPage "CTX Clock Route Card";
        Lang: Integer;
        Seen: Text;
    begin
        Lang := StartVariable(true);

        Unstorable(Rec);
        Other.Get('Y');
        Card.OpenEdit();
        Card.GoToRecord(Rec);
        Card.DT.SetValue('1/1/0002 0');
        if TryGoTo(Card, Other) then Seen := 'moved' else Seen := Err();
        Seen += ' at ' + Card."Code".Value();
        Card.Close();
        Rec.Get('X');
        Observer.Observe('goto', Seen + ' S=' + Log.ShowDT(Rec.DT));
        Observer.Expect('goto', 'E TestRowNotFound: The row does not exist on the TestPage. at X S=2024-01-01  1:01:01');

        Unstorable(Rec);
        Card.OpenEdit();
        Card.GoToRecord(Rec);
        Card.DT.SetValue('1/1/0002 0');
        Seen := 'next=' + Format(Card.Next(), 0, 9);
        Seen += ' at ' + Card."Code".Value();
        Card.Close();
        Rec.Get('X');
        Observer.Observe('next', Seen + ' S=' + Log.ShowDT(Rec.DT));
        Observer.Expect('next', 'next=false at X S=2024-01-01  1:01:01');

        Unstorable(Rec);
        Card.OpenEdit();
        Card.GoToRecord(Rec);
        Card.DT.SetValue('1/1/0002 0');
        Card.OK().Invoke();
        Card.Close();
        Rec.Get('X');
        Observer.Observe('ok', 'S=' + Log.ShowDT(Rec.DT));
        Observer.Expect('ok', 'S=2024-01-01  1:01:01');

        Finish(Lang);
    end;

    [TryFunction]
    local procedure TryBoundLookup(var P: TestRequestPage "CTX Clock Route Rec Request"; Which: Text)
    begin
        case Which of
            'GT':
                P.GT.Lookup();
            'T':
                P.T.Lookup();
            'DT':
                P.DT.Lookup();
        end;
    end;

    [RequestPageHandler]
    procedure RecRequestHandler(var P: TestRequestPage "CTX Clock Route Rec Request")
    begin
        if not TryBoundLookup(P, Route) then
            Res := Err()
        else
            Res := 'accepted';
        P.Cancel().Invoke();
    end;

    local procedure LookupRefusal(Name: Text; BoundName: Text; Txt: Text; Actual: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, StrSubstNo(
            'E TestValidation: Validation error for Field: %1,  Message = ''Your entry of ''%2'' is not an acceptable value for ''%1''.''',
            BoundName, Txt));
    end;

    [Test]
    [HandlerFunctions('RecRequestHandler')]
    procedure RequestPageWithSourceTable_LookupTextRefused()
    var
        Rec: Record "CTX Clock Route";
        Log: Codeunit "CTX Clock Route Log";
        Lang: Integer;
        Which: Text;
        Txt: Text;
        Params: Text;
        Pass: Integer;
    begin
        Lang := StartVariable(false);
        for Pass := 1 to 2 do
            foreach Which in 'GT;T;DT'.Split(';') do
                foreach Txt in '12:34;'.Split(';') do begin
                    Rec.DeleteAll();
                    if Pass = 1 then begin
                        Rec."Code" := 'X';
                        Rec.Insert();
                    end;
                    Commit();
                    Log.Reset(Txt);
                    Route := Which;
                    Params := Report.RunRequestPage(Report::"CTX Clock Route Rec Request");
                    LookupRefusal(Format(Pass) + Which + ' ' + Txt, Which, Txt, Res);
                end;
        Finish(Lang);
    end;

    [TryFunction]
    local procedure TryVarListLookup(var P: TestPage "CTX Clock Route Vars List")
    begin
        P.GT.Lookup();
    end;

    // Unlike a page variable on a card, one in a list repeater raises the entry refusal, which AL can trap.
    [Test]
    procedure ListRepeaterVariable_LookupTextRefused()
    var
        Log: Codeunit "CTX Clock Route Log";
        P: TestPage "CTX Clock Route Vars List";
        Lang: Integer;
        Actual: Text;
    begin
        Lang := StartVariable(false);
        Log.Reset('12:34');
        P.OpenEdit();
        if TryVarListLookup(P) then Actual := 'accepted' else Actual := Err();
        LookupRefusal('list variable', 'GT', '12:34', Actual);
        Finish(Lang);
    end;
}
