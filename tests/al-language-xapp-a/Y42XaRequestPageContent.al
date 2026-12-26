// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible)
// Base reports of the request page cells in Y42ReportExtRequestPage.al: a reportextension in the main app adds a field
// with addfirst(Content). The two differ only in the request page layout: no area at all, and an empty area(Content).

// local object: the shape of the request page layout (no area) is what the test checks, and a dependency app must own it (AL0270).
report 61104 "LT Y42 Xa Empty Layout Rp"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
        }
    }
}

// local object: the control of the report above, the same request page with an empty area(Content).
report 61105 "LT Y42 Xa Empty Area Rp"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
            }
        }
    }
}
