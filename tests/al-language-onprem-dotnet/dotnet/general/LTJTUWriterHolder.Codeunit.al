// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-call-dotnet-from-al
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunits 99070 (holder, not a test),
//   99071 and 99072 (tests)
// Probe (al-runner issue 8219): an instance call, WritePropertyName, on a Newtonsoft.Json.JsonTextWriter DotNet variable that was
//   never assigned (holds no object), and how the error text names the calling codeunit and procedure.
//   Cells:
//   Constructed    StringBuilder, StringWriter over it, JsonTextWriter over that; WriteStartObject, WritePropertyName('a'),
//                  WriteValue(1), WriteEndObject, Flush (control): the builder holds {"a":1}.
//   IsNull         IsNull on the unassigned variable: Yes.
//   AssertError    asserterror Writer.WritePropertyName('a') directly in a test procedure, in two test codeunits with two
//                  procedure names: 'A DotNet variable has not been instantiated. Attempting to call
//                  Newtonsoft.Json.JsonTextWriter.WritePropertyName in CodeUnit <codeunit name>: <procedure name>', where the
//                  codeunit name and the procedure name are those of the procedure that holds the call.
//   Plain          the same call without asserterror. Directly in a test procedure the error ends the test with that text; a
//                  corpus test must stay green, so this cell makes the plain call in a procedure of a holder codeunit, reached
//                  through Codeunit.Run (false, then the text names the holder codeunit and its procedure).
//   Measured on BC 28.4 W1 with an invented app (constructed, IsNull, asserterror and plain directly in a test procedure). The
//   holder cell and the error code follow the shape the corpus already pins for this error (LT Y44 Zip Holder: Add,
//   DotNetVariableNotCreated in DotNetTypeOfDotNet.al); this pull request's CI checks every cell on 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29 by CI
dotnet
{
    assembly("Newtonsoft.Json")
    {
        type("Newtonsoft.Json.JsonTextWriter"; LtJtuJsonWriter) { }
    }

    assembly("mscorlib")
    {
        type("System.IO.StringWriter"; LtJtuStringWriter) { }
        type("System.Text.StringBuilder"; LtJtuStringBuilder) { }
    }
}

codeunit 99070 "LT JTU Writer Holder"
{
    trigger OnRun()
    begin
        WriteName();
    end;

    // The plain call (no asserterror, no TryFunction) on a writer that was never assigned.
    procedure WriteName()
    var
        Writer: DotNet LtJtuJsonWriter;
    begin
        Writer.WritePropertyName('a');
    end;
}

codeunit 99071 "LT JTU Unassigned Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WritePropertyName_Constructed_WritesObject()
    var
        Observer: Codeunit "Probe Observer";
        Builder: DotNet LtJtuStringBuilder;
        TextOut: DotNet LtJtuStringWriter;
        Writer: DotNet LtJtuJsonWriter;
    begin
        Builder := Builder.StringBuilder();
        TextOut := TextOut.StringWriter(Builder);
        Writer := Writer.JsonTextWriter(TextOut);
        Writer.WriteStartObject();
        Writer.WritePropertyName('a');
        Writer.WriteValue(1);
        Writer.WriteEndObject();
        Writer.Flush();
        Observer.Observe('json', Builder.ToString());
        Observer.Expect('json', '{"a":1}');
        Observer.Verify();
    end;

    [Test]
    procedure IsNull_Unassigned_Yes()
    var
        Observer: Codeunit "Probe Observer";
        Writer: DotNet LtJtuJsonWriter;
    begin
        Observer.Observe('isnull', Format(IsNull(Writer)));
        Observer.Expect('isnull', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WritePropertyName_Unassigned_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Writer: DotNet LtJtuJsonWriter;
    begin
        ClearLastError();
        asserterror Writer.WritePropertyName('a');
        Observer.ObserveError('asserterror');
        Observer.Expect('asserterror|text', 'A DotNet variable has not been instantiated. Attempting to call Newtonsoft.Json.JsonTextWriter.WritePropertyName in CodeUnit LT JTU Unassigned Writer: WritePropertyName_Unassigned_AssertError');
        Observer.Expect('asserterror|code', 'DotNetVariableNotCreated');
        Observer.Verify();
    end;
}

codeunit 99072 "LT JTU Unassigned Second"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WritePropertyName_SecondCaller_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Writer: DotNet LtJtuJsonWriter;
    begin
        ClearLastError();
        asserterror Writer.WritePropertyName('a');
        Observer.ObserveError('asserterror');
        Observer.Expect('asserterror|text', 'A DotNet variable has not been instantiated. Attempting to call Newtonsoft.Json.JsonTextWriter.WritePropertyName in CodeUnit LT JTU Unassigned Second: WritePropertyName_SecondCaller_AssertError');
        Observer.Expect('asserterror|code', 'DotNetVariableNotCreated');
        Observer.Verify();
    end;

    [Test]
    procedure WritePropertyName_PlainInHolder_Error()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        Observer.Observe('run', Format(Codeunit.Run(Codeunit::"LT JTU Writer Holder")));
        Observer.ObserveError('plain');
        Observer.Expect('run', 'No');
        Observer.Expect('plain|text', 'A DotNet variable has not been instantiated. Attempting to call Newtonsoft.Json.JsonTextWriter.WritePropertyName in CodeUnit LT JTU Writer Holder: WriteName');
        Observer.Expect('plain|code', 'DotNetVariableNotCreated');
        Observer.Verify();
    end;
}
