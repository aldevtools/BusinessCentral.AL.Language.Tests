// Scope: in-scope
// Fixture of tests/al-language/reports/request-page/RptSaveValuesExtensionTriggers.al: a report with SaveValues = true that a report extension of the
//   main test app extends with fields and triggers.
// local object: SaveValues and the request page triggers of the report and its extension are under test.
// BC versions: 27.5, 28.5, 29.0

report 54074 "RPT SVT Dep Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                }
            }
        }
    }

    var
        BaseTextVal: Text[30];
}
