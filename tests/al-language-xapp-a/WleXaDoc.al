// local object: the base enum of the two-app enum filter cells (testpage/filters/WorksheetLandingEnum.al); the test checks what an extension value
// of another app does to TestPage.Filter.SetFilter.
enum 79781 "WLE Doc"
{
    Extensible = true;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; "Blanket Order") { Caption = 'Blanket Order'; }
    value(3; Mock) { Caption = 'Mock Document'; }
}
