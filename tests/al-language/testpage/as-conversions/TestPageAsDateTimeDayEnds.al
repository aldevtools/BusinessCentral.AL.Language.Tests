// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-asdatetime-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the page under test binds Time variables whose values it opens with.
// Probe: what TestPage field AsDateTime() answers for a Time at the ends of a day, in the CI session's time zone, UTC
//   (al-runner 11458). Follows TestPageAsConversionVars.al.
// Not measured: a session time zone other than UTC (a background session cannot open a TestPage).
// BC versions: 27-29

page 69656 "LT ADS Times"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'LT ADS Times';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TimeMidnight; TimeMidnight) { ApplicationArea = All; }
                field(TimeEarly; TimeEarly) { ApplicationArea = All; }
                field(TimeLate; TimeLate) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TimeMidnight := 000000T;
        TimeEarly := 000000.001T;
        TimeLate := 235959.999T;
    end;

    var
        TimeMidnight: Time;
        TimeEarly: Time;
        TimeLate: Time;
}

codeunit 69656 "LT ADS Time Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT ADS Times";

    [Test]
    procedure TestField_AsDateTime_TimeAtDayEnds_ResultPerValue()
    begin
        P.OpenView();
        Observer.Observe('TimeMidnight|value', P.TimeMidnight.Value());
        Observer.Observe('TimeEarly|value', P.TimeEarly.Value());
        Observer.Observe('TimeLate|value', P.TimeLate.Value());
        Read('TimeMidnight');
        Read('TimeEarly');
        Read('TimeLate');
        P.Close();
        Observer.Finish();
    end;

    local procedure Read(Which: Text)
    var
        Value: DateTime;
    begin
        if TryRead(Which, Value) then
            Observer.Observe(Which, 'ok ' + Describe(Value))
        else
            Observer.ObserveError(Which);
    end;

    // The DateTime as text, whether it is 0DT, and its local date and time.
    local procedure Describe(Value: DateTime): Text
    var
        Parts: Text;
    begin
        if not TryParts(Value, Parts) then
            Parts := ' parts ' + GetLastErrorCode();
        exit(Formatted(Value) + ' zero=' + Format(Value = 0DT) + Parts);
    end;

    local procedure Formatted(Value: DateTime): Text
    var
        Result: Text;
    begin
        if TryFormat(Value, Result) then
            exit(Result);
        exit('format?' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryFormat(Value: DateTime; var Result: Text)
    begin
        Result := Format(Value, 0, 9);
    end;

    [TryFunction]
    local procedure TryParts(Value: DateTime; var Parts: Text)
    begin
        Parts := ' date=' + Format(DT2Date(Value), 0, 9) + ' time=' + Format(DT2Time(Value), 0, 9);
    end;

    [TryFunction]
    local procedure TryRead(Which: Text; var Value: DateTime)
    begin
        case Which of
            'TimeMidnight':
                Value := P.TimeMidnight.AsDateTime();
            'TimeEarly':
                Value := P.TimeEarly.AsDateTime();
            'TimeLate':
                Value := P.TimeLate.AsDateTime();
        end;
    end;
}
