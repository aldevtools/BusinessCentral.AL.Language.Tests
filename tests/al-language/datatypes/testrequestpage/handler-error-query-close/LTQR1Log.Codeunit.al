// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QR1 Log (96820), LT QR1 Row (96821), reports 96823 to 96829, report extension 96830, test codeunit 96822
//
// Review round 1 of the request page handler error probe (runner issue 8194, runner PR 10885): neighbors of the pinned shape.
// Handler errors and vetoed OK or Cancel against an OnQueryClosePage that answers false, with one fact changed per report:
// a Text field, a value set in OnOpenPage, a state write in OnQueryClosePage, two fields, a dataset, a report extension.
// Handler modes: OK, Cancel, a caught then an uncaught validation error, a direct Error, a text that is not a date, Value assign,
// an error in a procedure, language 1033 and 1031, and writes to a table in the handler with and without Commit.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

codeunit 96820 "LT QR1 Log"
{
    SingleInstance = true;

    var
        Events: Text;
        HandlerMode: Text;
        QcpState: Text;

    procedure Reset(NewMode: Text)
    begin
        Events := '';
        HandlerMode := NewMode;
        QcpState := '';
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

    procedure SetState(S: Text)
    begin
        QcpState := S;
    end;

    procedure State(): Text
    begin
        exit(QcpState);
    end;

    procedure Expect(Name: Text; Rows: Text; ExpectedEvents: Text; ExpectedCode: Text; ExpectedText: Text; ExpectedRows: Text)
    var
        LastText: Text;
    begin
        LastText := CopyStr(GetLastErrorText(), 1, 150);
        if (Events <> ExpectedEvents) or (GetLastErrorCode() <> ExpectedCode) or (LastText <> ExpectedText) or (Rows <> ExpectedRows) then
            Error('%1: expected events [%2] code [%3] text [%4] rows [%5] but got events [%6] code [%7] text [%8] rows [%9]',
                Name, ExpectedEvents, ExpectedCode, ExpectedText, ExpectedRows, Events, GetLastErrorCode(), LastText, Rows);
    end;
}

table 96821 "LT QR1 Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

