// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope. Direct assignment to a Blob field of a record (Rec.Body := V) from a Variant that holds a Text, a Code or an
//   Integer; a control that assigns a Variant holding the Blob of another record. FieldRefTextIntoBlob.al pins the same values
//   through FieldRef.Value only. The record is temporary; nothing is written to the database.
// Fixtures used: Probe Observer (codeunit 69160); own objects table 82995 "BVT Row", codeunit 82995 "Record Blob From Variant"
// Probe: from al-runner issue 8213, part 2 (Text into a Blob). A mutation that turns around the check "is this text" sends a
//   Variant holding Text to the Blob branch of an assignment.
// Facts (this file run as it stands on BC 28.4 (Linux host, W1); this pull request's CI checks 27.5, 28.5 and 29.0):
//   - A Variant holding a Text (also empty), a Code or an Integer assigned to a Blob field raises an error with code
//     TypeConversion (on 28.4 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a
//     Microsoft.Dynamics.Nav.Runtime.NavBLOB value.'; only the code is asserted, since FieldRefTextIntoBlob.al found the FieldRef
//     route's text differs between BC 27 and 28+, and this route's text was read on 28.4 only). Through FieldRef.Value the code is
//     Argument.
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
        // Only the code of an error is compared. FieldRefTextIntoBlob.al records that through FieldRef.Value the text differs between
        // BC 27 and BC 28 and later; this direct assignment was read on 28.4 only, so its text is not asserted.
        if TryAssign(Row, V) then
            Observer.Observe(Name, 'ok hasvalue=' + Format(Row.Body.HasValue()))
        else
            Observer.Observe(Name, 'error ' + GetLastErrorCode());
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
        Observer.Expect('text', 'error TypeConversion');
        Observer.Expect('text_empty', 'error TypeConversion');
        Observer.Expect('code', 'error TypeConversion');
        Observer.Expect('integer', 'error TypeConversion');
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
