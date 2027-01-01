// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: read the stored row from a separate, automatically bound subscriber.
codeunit 69988 "REC Empty Media Reader"
{
    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnCheckPicture', '', false, false)]
    local procedure ReadStoredPicture(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(Source.Picture.MediaId());
        Row.TestField(Description, 'Empty picture');
        Row.TestField(Width, 0);
        Row.TestField(Height, 0);
        Row.CalcFields(Content);
        if Row.Content.HasValue() then
            Error('Unexpected stored content.');
        if Row.Content.Length() <> 0 then
            Error('Expected zero bytes.');
        Seen := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnAutoWrite', '', false, false)]
    local procedure AutoWrite(var Source: Record "REC Empty Media Source")
    var
        Row: Record "Tenant Media";
    begin
        Row.Init();
        Row.ID := Source.Picture.MediaId();
        Row.Description := 'Empty picture';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnCheckAbsent', '', false, false)]
    local procedure CheckAbsent(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        if Row.Get(Source.Picture.MediaId()) then
            Error('Deleted media was still visible.');
        Seen := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Empty Media Source", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "REC Empty Media Source"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
    begin
        Row.Get(Rec.Picture.MediaId());
        Row.CalcFields(Content);
        if Row.Content.HasValue() or (Row.Content.Length() <> 0) then
            Error('Expected empty content.');
        Rec.Checked := true;
    end;
}
