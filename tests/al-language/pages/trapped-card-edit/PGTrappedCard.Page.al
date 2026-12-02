// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: the definition isolates a filter, relation, key assignment or page callback in the trapped Card edit cases.
page 50867 "PG Trapped Card"
{
    PageType = Card;
    SourceTable = "PG Trapped Card Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Choice; Rec.Choice) { ApplicationArea = All; }
                field(Target; Rec.Target) { ApplicationArea = All; }
            }
            part(Entries; "PG Trapped Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Id" = field(Id);
            }
            part(OtherEntries; "PG Trapped Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Id" = field(Id);
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Trace: Codeunit "PG Trapped Card Trace";
    begin
        Trace.HostNew();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        // Keep the host current-record callback in the trapped Card lifecycle under test.
        CurrentId := Rec.Id;
    end;

    var
        CurrentId: Integer;
}
