// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QCP Log (99633), LT QCP With Query Close (99635), LT QCP Without Query Close (99636)
//
// A [RequestPageHandler] that raises while the request page has an OnQueryClosePage trigger (runner issue 8194, repro by SShadowS).
// Cells: handler mode (SetValue(0D) so the field's OnValidate raises / valid SetValue then Error in the handler /
// asserterror around the failing SetValue inside the handler, then OK / valid SetValue and OK / Cancel) against a request page whose
// OnQueryClosePage answers false, answers true, or that has none. Each test records the error that reaches the asserterror around
// Report.Run (text and code) and the order of the page and report triggers.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted below is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

codeunit 99633 "LT QCP Log"
{
    SingleInstance = true;

    var
        Events: Text;
        HandlerMode: Text;
        CloseAnswer: Boolean;

    procedure Reset(NewMode: Text; NewAnswer: Boolean)
    begin
        Events := '';
        HandlerMode := NewMode;
        CloseAnswer := NewAnswer;
    end;

    procedure Add(EventText: Text)
    begin
        if Events <> '' then
            Events += ' > ';
        Events += EventText;
    end;

    procedure GetEvents(): Text
    begin
        exit(Events);
    end;

    procedure Mode(): Text
    begin
        exit(HandlerMode);
    end;

    procedure Answer(): Boolean
    begin
        exit(CloseAnswer);
    end;
}
