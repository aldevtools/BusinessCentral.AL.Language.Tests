// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: TestPermissions applies to the whole test codeunit.
codeunit 68575 "REC Restricted Key Tests"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    [Test]
    procedure Record_Insert_Restrictive_KeepsKey()
    // CLAIM: Setting the codeunit TestPermissions property to Restrictive leaves the null-key result unchanged.
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Initialize();
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
        Clear(Row);
        Row.Get(EmptyId);
        Row.TestField(Description, 'Writer');
        Row.Delete();
    end;

    local procedure Initialize()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        // Never bulk-delete the shared platform table.
        if Row.Get(EmptyId) then
            Error('Expected the synthetic key to be unused.');
    end;
}
