// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QR2 Log (96881), reports 96882 to 96885, test codeunit 96887
//
// Review round 2 of the request page handler error probe (runner issue 8194, runner PR 10885): the values the report reads from
// the request page (logged in OnPreReport and in OnAfterGetRecord) after a vetoed OK or Cancel, with OnQueryClosePage answering false.
// Fields of the type Date, Text, Decimal, Code, Boolean and Option, a Date field set in OnOpenPage, a data item with a request filter
// field, and an Integer and a DateTime field. Handler modes: OK, Cancel, a SetValue before and after the OK, none.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

codeunit 96881 "LT QR2 Log"
{
    SingleInstance = true;

    var
        Events: Text;
        HandlerMode: Text;

    procedure Reset(NewMode: Text)
    begin
        Events := '';
        HandlerMode := NewMode;
        ClearLastError();
    end;

    procedure Add(EventText: Text)
    begin
        if Events <> '' then
            Events += ' > ';
        Events += EventText;
    end;

    procedure Mode(): Text
    begin
        exit(HandlerMode);
    end;

    procedure Expect(Name: Text; ExpectedEvents: Text; ExpectedCode: Text; ExpectedText: Text)
    var
        LastText: Text;
    begin
        LastText := CopyStr(GetLastErrorText(), 1, 150);
        if (Events <> ExpectedEvents) or (GetLastErrorCode() <> ExpectedCode) or (LastText <> ExpectedText) then
            Error('%1: expected events [%2] code [%3] text [%4] but got events [%5] code [%6] text [%7]',
                Name, ExpectedEvents, ExpectedCode, ExpectedText, Events, GetLastErrorCode(), LastText);
    end;
}
