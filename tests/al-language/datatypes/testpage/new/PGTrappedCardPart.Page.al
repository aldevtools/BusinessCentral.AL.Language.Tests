// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: the definition isolates a filter, relation, key assignment or page callback in the trapped Card edit cases.
page 50868 "PG Trapped Card Part"
{
    PageType = ListPart;
    SourceTable = "PG Trapped Card Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field(DetailText; Rec.DetailText) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Trace: Codeunit "PG Trapped Card Trace";
    begin
        Trace.PartCurrent();
    end;
}
