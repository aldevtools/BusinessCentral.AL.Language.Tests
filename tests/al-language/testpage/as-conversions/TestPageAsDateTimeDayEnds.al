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
        Read('TimeMidnight');
        Read('TimeEarly');
        Read('TimeLate');
        P.Close();
        Observer.Finish();
    end;

    local procedure Read(Which: Text)
    var
        Answer: Text;
    begin
        if TryRead(Which, Answer) then
            Observer.Observe(Which, 'ok ' + Answer)
        else
            Observer.ObserveError(Which);
    end;

    [TryFunction]
    local procedure TryRead(Which: Text; var Answer: Text)
    begin
        case Which of
            'TimeMidnight':
                Answer := P.TimeMidnight.Value() + ' ' + Format(P.TimeMidnight.AsDateTime(), 0, 9);
            'TimeEarly':
                Answer := P.TimeEarly.Value() + ' ' + Format(P.TimeEarly.AsDateTime(), 0, 9);
            'TimeLate':
                Answer := P.TimeLate.Value() + ' ' + Format(P.TimeLate.AsDateTime(), 0, 9);
        end;
    end;
}
