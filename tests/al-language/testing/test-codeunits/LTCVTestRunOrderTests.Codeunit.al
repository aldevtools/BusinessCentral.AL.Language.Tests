// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-codeunits-and-test-methods
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own codeunit 85368
// Facts: corpus issue 670 (odd AL behavior leads, part E): the order in which the test runner runs the [Test] procedures of one codeunit.
//   The procedures below are declared in an order that is neither alphabetic nor the reverse; each appends its name to the shared trace
//   (an in-memory list that lives for the session), and the last declared test reads the log.
// Leads: microsoft/AL issues 4417, 2711.
// Probe: values observed on a local BC 29.0 tier; 27.5 and 28.5 checked by the corpus CI.
// BC versions: 27, 28, 29
codeunit 85368 "LT CV Test Run Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";

    local procedure Log(Name: Text)
    begin
        Trace.Add(Name);
    end;

    [Test]
    procedure M_RunOrder_Start()
    begin
        Trace.Reset();
        Log('M');
    end;

    [Test]
    procedure Z_RunOrder_Second()
    begin
        Log('Z');
    end;

    [Test]
    procedure A_RunOrder_Third()
    begin
        Log('A');
    end;

    [Test]
    procedure Q_RunOrder_Fourth()
    begin
        Log('Q');
    end;

    [Test]
    procedure C_RunOrder_Fifth()
    begin
        Log('C');
    end;

    [Test]
    procedure N_RunOrder_Check()
    var
        Seen: Text;
    begin
        Seen := Trace.Take();
        if Seen <> 'M;Z;A;Q;C;' then
            Error('Run order: %1', Seen);
    end;
}
