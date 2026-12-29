// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope. Direct assignment to a Blob field of a record (Rec.Body := V) from a Variant that holds a Text, a Code or an
//   Integer; a control that assigns a Variant holding the Blob of another record. FieldRefTextIntoBlob.al pins the same values
//   through FieldRef.Value only. The record is temporary; nothing is written to the database.
// Fixtures used: Probe Observer (codeunit 69160); own objects table 82995 "BVT Row", codeunit 82995 "Record Blob From Variant"
// local object: the type of the table's Blob field is what is under test.
// Probe: from al-runner issue 8213, part 2 (Text into a Blob). A mutation that turns around the check "is this text" sends a
//   Variant holding Text to the Blob branch of an assignment.
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - A Variant holding a Text (also empty), a Code or an Integer assigned to a Blob field raises 'The expression
//     Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavBLOB value.'
//     with code TypeConversion, and the empty field still has no value. Unlike the FieldRef.Value route of FieldRefTextIntoBlob.al,
//     the text does not differ between BC 27 and BC 28 and later.
//   - Control: a Variant holding another record's Blob is assigned; the field then has a value.
// BC versions: 27, 28, 29 by CI
table 82995 "BVT Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Body; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 82995 "Record Blob From Variant"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryAssign(var Row: Record "BVT Row" temporary; V: Variant)
    begin
        Row.Body := V;
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Name: Text; V: Variant)
    var
        Row: Record "BVT Row" temporary;
    begin
        ClearLastError();
        if TryAssign(Row, V) then
            Observer.Observe(Name, 'ok hasvalue=' + Format(Row.Body.HasValue()))
        else begin
            Observer.ObserveError(Name);
            Observer.Observe(Name + '|hasvalue after', Format(Row.Body.HasValue()));
        end;
    end;

    [Test]
    procedure BlobField_FromVariant_TextCodeInteger()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        C: Code[20];
        T: Text;
    begin
        T := '<?xml version="1.0"?><a/>';
        V := T;
        Run(Observer, 'text', V);
        T := '';
        V := T;
        Run(Observer, 'text_empty', V);
        C := 'ABC';
        V := C;
        Run(Observer, 'code', V);
        V := 5;
        Run(Observer, 'integer', V);
        Observer.Expect('text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavBLOB value.');
        Observer.Expect('text|code', 'TypeConversion');
        Observer.Expect('text|hasvalue after', 'No');
        Observer.Expect('text_empty|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavBLOB value.');
        Observer.Expect('text_empty|code', 'TypeConversion');
        Observer.Expect('text_empty|hasvalue after', 'No');
        Observer.Expect('code|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavBLOB value.');
        Observer.Expect('code|code', 'TypeConversion');
        Observer.Expect('code|hasvalue after', 'No');
        Observer.Expect('integer|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavBLOB value.');
        Observer.Expect('integer|code', 'TypeConversion');
        Observer.Expect('integer|hasvalue after', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BlobField_FromVariant_Blob_Control()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "BVT Row" temporary;
        V: Variant;
        O: OutStream;
    begin
        Source.Body.CreateOutStream(O);
        O.WriteText('x');
        V := Source.Body;
        Run(Observer, 'blob', V);
        Observer.Expect('blob', 'ok hasvalue=Yes');
        Observer.Verify();
    end;
}
