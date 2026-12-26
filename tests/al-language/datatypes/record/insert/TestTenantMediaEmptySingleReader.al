// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: the reader lifetime is the variable under test.
codeunit 68545 "REC Empty Single Reader"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnSingleRead', '', false, false)]
    local procedure SingleRead(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(Source.Picture.MediaId());
        Row.CalcFields(Content);
        if Row.Content.HasValue() or (Row.Content.Length() <> 0) then
            Error('Expected empty content.');
        Seen := true;
    end;
}
