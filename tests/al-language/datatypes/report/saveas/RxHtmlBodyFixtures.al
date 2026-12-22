// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: none; shared by test codeunit 80017 (this app) and test codeunit 99005 (tests/al-language-onprem-dotnet)
// Facts: the table, the three reports and the helper of the Html email body probes (al-runner issue 6924).
//   RX Word Default: a Word layout the AL compiler generates (RxWordDefault.docx is not committed; no colors).
//   RX Word Alpha: a hand-built Word layout (RxWordAlpha.docx) whose text uses colors with transparency (w14:textFill with
//   w14:alpha), a run color, a paragraph shading and a table cell shading.
//   RX Rdlc: an RDLC layout the AL compiler generates (RxRdlc.rdl is not committed).
// local object: the reports' own layouts (generated, hand-built with transparent colors, RDLC) and their dataset table are what the tests check.
// BC versions: 27 - 29



report 80015 "RX Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RxRdlc;

    dataset
    {
        dataitem(Row; "RX Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    rendering
    {
        layout(RxRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/html-email-body/RxRdlc.rdl';
        }
    }
}
