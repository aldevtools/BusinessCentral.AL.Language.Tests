// Fixture for al-runner PR 9774 (review findings): a ReportPreview page declared in this DEPENDENCY app.
// The test that opens it lives in tests/al-language/datatypes/testpage/openedit/ReportPreviewOpen.al (codeunit 78989).
table 78998 "LT RPO Dep Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 78999 "LT RPO Dep Preview"
{
    PageType = ReportPreview;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RPO Dep Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}
