// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: isolate OnOpenPage as the writer.
page 68574 "REC Write Page"
{
    PageType = Card;
    SourceTable = "REC Key Publisher";
    layout { area(Content) { field(Entry; Rec.Entry) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;
}
