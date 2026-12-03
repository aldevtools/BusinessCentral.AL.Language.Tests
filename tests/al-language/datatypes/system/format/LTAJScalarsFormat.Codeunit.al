// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: Evaluate into a Decimal for texts with letters or a slash (result, variable, error text and code); Evaluate of a date text into a Time; JsonValue.AsDecimal / AsInteger on JSON strings; Format with <Filler Character,0> on Date, Time and DateTime; Random with a Decimal argument (range only).
// Writer QR (2026-10-21), QR_* tests: Evaluate into a Time of the AM/PM forms with a narrow no-break space (Char 8239) and the round trip of
//   Format(Time) through Evaluate, with no format number and with 9. BC: with no number every h:mm[:ss] AM/PM form is read whatever the
//   separator (narrow no-break space, plain space, none, lower case pm, a trailing ~), 13:00:00 PM is rejected; with 9 every AM/PM form is
//   rejected (variable kept). Format(Time) has a plain space before AM/PM (no 8239) and reads back.
// BC versions: 27.5+

codeunit 56317 "LT AJ Scalars Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure ObserveFiller(Kind: Text; FromIndex: Integer; ToIndex: Integer)
    var
        Dt: DateTime;
        D: Date;
        Tm: Time;
        Fmts: List of [Text];
        F: Text;
        Index: Integer;
    begin
        Dt := CreateDateTime(DMY2Date(5, 3, 2024), 090702.123T);
        D := DMY2Date(5, 3, 2024);
        Tm := 090702.123T;
        Fmts.Add('<Filler Character,0>');
        Fmts.Add('<Filler Character,0><Day,4>');
        Fmts.Add('<Day,4><Filler Character,0>');
        Fmts.Add('<Filler Character,0><Day,2><Month,4><Year4>');
        Fmts.Add('<Filler Character,0><Hours24,5><Minutes,5>');
        Fmts.Add('<Filler Character,#><Day,4>');
        Fmts.Add('<Filler Character,*><Hours12,4>');
        Fmts.Add('<Filler Character,0><Standard Format,0>');
        Fmts.Add('<Day,4><Filler Character,0><Month,4>');
        for Index := FromIndex to ToIndex do begin
            F := Fmts.Get(Index);
            case Kind of
                'DateTime':
                    Observer.Observe(F, TryFormat(Dt, F));
                'Date':
                    Observer.Observe(F, TryFormat(D, F));
                'Time':
                    Observer.Observe(F, TryFormat(Tm, F));
            end;
        end;
    end;

    [Test]
    procedure Format_FillerCharacter_OnDateTime()
    begin
        ObserveFiller('DateTime', 1, 9);
        Observer.Expect('<Filler Character,0>', '');
        Observer.Expect('<Filler Character,0><Day,4>', '0005');
        Observer.Expect('<Day,4><Filler Character,0>', '0005');
        Observer.Expect('<Filler Character,0><Day,2><Month,4><Year4>', '0500032024');
        Observer.Expect('<Filler Character,0><Hours24,5><Minutes,5>', '0000900007');
        Observer.Expect('<Filler Character,#><Day,4>', '0005');
        Observer.Expect('<Filler Character,*><Hours12,4>', '0009');
        Observer.Expect('<Filler Character,0><Standard Format,0>', '03/05/24 09:07 AM');
        Observer.Expect('<Day,4><Filler Character,0><Month,4>', '00050003');
        Observer.Verify();
    end;

    [Test]
    procedure Format_FillerCharacter_OnDate_1()
    begin
        ObserveFiller('Date', 1, 5);
        Observer.Expect('<Filler Character,0>', '');
        Observer.Expect('<Filler Character,0><Day,4>', '0005');
        Observer.Expect('<Day,4><Filler Character,0>', '0005');
        Observer.Expect('<Filler Character,0><Day,2><Month,4><Year4>', '0500032024');
        Observer.Expect('<Filler Character,0><Hours24,5><Minutes,5>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,0><Hours24,5><Minutes,5>|InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Format_FillerCharacter_OnDate_2()
    begin
        ObserveFiller('Date', 6, 9);
        Observer.Expect('<Filler Character,#><Day,4>', '0005');
        Observer.Expect('<Filler Character,*><Hours12,4>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,*><Hours12,4>|InvalidFormatString');
        Observer.Expect('<Filler Character,0><Standard Format,0>', '03/05/24');
        Observer.Expect('<Day,4><Filler Character,0><Month,4>', '00050003');
        Observer.Verify();
    end;

    [Test]
    procedure Format_FillerCharacter_OnTime_1()
    begin
        ObserveFiller('Time', 1, 3);
        Observer.Expect('<Filler Character,0>', '');
        Observer.Expect('<Filler Character,0><Day,4>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,0><Day,4>|InvalidFormatString');
        Observer.Expect('<Day,4><Filler Character,0>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Day,4><Filler Character,0>|InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Format_FillerCharacter_OnTime_3()
    begin
        ObserveFiller('Time', 4, 5);
        Observer.Expect('<Filler Character,0><Day,2><Month,4><Year4>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,0><Day,2><Month,4><Year4>|InvalidFormatString');
        Observer.Expect('<Filler Character,0><Hours24,5><Minutes,5>', '    900007');
        Observer.Verify();
    end;

    [Test]
    procedure Format_FillerCharacter_OnTime_2()
    begin
        ObserveFiller('Time', 6, 9);
        Observer.Expect('<Filler Character,#><Day,4>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Filler Character,#><Day,4>|InvalidFormatString');
        Observer.Expect('<Filler Character,*><Hours12,4>', '   9');
        Observer.Expect('<Filler Character,0><Standard Format,0>', ' 9:07:02 AM');
        Observer.Expect('<Day,4><Filler Character,0><Month,4>', 'err:An invalid field or attribute has been specified for the ''Format'' property.\\<Day,4><Filler Character,0><Month,4>|InvalidFormatString');
        Observer.Verify();
    end;

    local procedure TryFormat(V: Variant; F: Text): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if not TryFormatInner(V, F, Result) then
            exit('err:' + GetLastErrorText() + '|' + GetLastErrorCode());
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFormatInner(V: Variant; F: Text; var Result: Text)
    begin
        Result := Format(V, 0, F);
    end;
}
