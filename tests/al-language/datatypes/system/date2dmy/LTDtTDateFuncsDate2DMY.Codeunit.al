// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/date/date-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: ClosingDate, NormalDate, Date2DMY, Date2DWY, DMY2Date, DWY2Date and Date property-like functions
// BC versions: 29 (27 and 28 by CI)

codeunit 57042 "LT DtT DateFuncs Date2DMY"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Date2DMY_Invalid()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        asserterror I := Date2DMY(20240229D, 0);
        Observer.ObserveError('what 0');
        asserterror I := Date2DMY(20240229D, 4);
        Observer.ObserveError('what 4');
        asserterror I := Date2DMY(20240229D, -1);
        Observer.ObserveError('what -1');
        asserterror I := Date2DMY(20240229D, 100);
        Observer.ObserveError('what 100');
        asserterror I := Date2DMY(0D, 0);
        Observer.ObserveError('0D what 0');
        asserterror I := Date2DMY(0D, 4);
        Observer.ObserveError('0D what 4');
        Observer.Expect('what 0|text', 'The value of DATE2DMY parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('what 0|code', 'OutsidePermittedRange');
        Observer.Expect('what 4|text', 'The value of DATE2DMY parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('what 4|code', 'OutsidePermittedRange');
        Observer.Expect('what -1|text', 'The value of DATE2DMY parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('what -1|code', 'OutsidePermittedRange');
        Observer.Expect('what 100|text', 'The value of DATE2DMY parameter 2 is outside of the permitted range. The current value is: 100. The permitted range is: from 1 to 3.');
        Observer.Expect('what 100|code', 'OutsidePermittedRange');
        Observer.Expect('0D what 0|text', 'The date is not valid.');
        Observer.Expect('0D what 0|code', 'DateInvalid');
        Observer.Expect('0D what 4|text', 'The date is not valid.');
        Observer.Expect('0D what 4|code', 'DateInvalid');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryDmyOfUndefinedDate(Part: Integer; var Result: Integer)
    begin
        Result := Date2DMY(0D, Part);
    end;

    // AL Runner issue 7468: Date2DMY of an undefined date (0D) raises "The date is not valid." for the day, month and year parts alike.
    [Test]
    procedure Date2DMY_UndefinedDate_DayMonthYear_RaiseDateInvalid()
    var
        Observer: Codeunit "Probe Observer";
        Result: Integer;
        Part: Integer;
        Ok: Boolean;
    begin
        for Part := 1 to 3 do begin
            asserterror Result := Date2DMY(0D, Part);
            Observer.ObserveError('direct part ' + Format(Part));
            Result := -5;
            Ok := TryDmyOfUndefinedDate(Part, Result);
            Observer.Observe('try part ' + Format(Part), Format(Ok) + '|' + Format(Result));
            Observer.ObserveError('try error part ' + Format(Part));
        end;
        for Part := 1 to 3 do begin
            Observer.Expect('direct part ' + Format(Part) + '|text', 'The date is not valid.');
            Observer.Expect('direct part ' + Format(Part) + '|code', 'DateInvalid');
            Observer.Expect('try part ' + Format(Part), 'No|-5');
            Observer.Expect('try error part ' + Format(Part) + '|text', 'The date is not valid.');
            Observer.Expect('try error part ' + Format(Part) + '|code', 'DateInvalid');
        end;
        Observer.Verify();
    end;
}
