// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: exercise Insert(false) from a manually bound event subscriber.
codeunit 69987 "REC Empty Media Writer"
{
    EventSubscriberInstance = Manual;

    trigger OnRun()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.ID := EmptyId;
        Row.Description := 'Guarded writer';
        Row.Insert(false);
        Clear(Row);
        Row.Get(EmptyId);
        Row.TestField(Description, 'Guarded writer');
        Error('Rollback after reading the null media key.');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnReadPicture', '', false, false)]
    local procedure StorePicture(var Source: Record "REC Empty Media Source")
    var
        Row: Record "Tenant Media";
    begin
        Row.Init();
        Row.ID := Source.Picture.MediaId();
        if not IsNullGuid(Row.ID) then
            Error('Expected the ID of an empty picture to be null.');
        Row.Description := 'Empty picture';
        Row.Insert(false);
        if not IsNullGuid(Row.ID) then
            Error('Insert changed the empty picture ID.');
    end;
}
