// Split from P93Date.al (corpus restructure): the tests of this file that belong to language/attributes/normal.

codeunit 50075 "LT P93 Date Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryParts(D: Date; var R: Text)
    begin
        R := Format(D.Day()) + '|' + Format(D.Month()) + '|' + Format(D.Year());
    end;

    local procedure Parts(D: Date): Text
    var
        R: Text;
    begin
        if TryParts(D, R) then
            exit(R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure DayMonthYear_Normal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mid', Parts(20240315D));
        Observer.Observe('first', Parts(20240101D));
        Observer.Observe('dec31', Parts(20231231D));
        Observer.Observe('feb29', Parts(20240229D));
        Observer.Observe('feb28', Parts(20230228D));
        asserterror Observer.Observe('min', Parts(00010101D));
        Observer.ObserveError('af60');
        Observer.Observe('max', Parts(99991231D));
        Observer.Observe('y1753', Parts(17530101D));
        Observer.Observe('y1900', Parts(19000301D));
        Observer.Observe('apr30', Parts(20240430D));
        Observer.Expect('mid', '15|3|2024');
        Observer.Expect('first', '1|1|2024');
        Observer.Expect('dec31', '31|12|2023');
        Observer.Expect('feb29', '29|2|2024');
        Observer.Expect('feb28', '28|2|2023');
        Observer.Expect('af60|text', 'The date is not valid.');
        Observer.Expect('af60|code', 'DateInvalid');
        Observer.Expect('max', '31|12|9999');
        Observer.Expect('y1753', '1|1|1753');
        Observer.Expect('y1900', '1|3|1900');
        Observer.Expect('apr30', '30|4|2024');
        Observer.Verify();
    end;
}
