// Fixture of tests/al-language/reports/request-page/RPTSaveValuesExtMatrix.al: a report with SaveValues = true that a report extension of the main test app
// adds request page fields to.
report 79960 "XA SVX Dep"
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
