report 69622 "PRM Only If Detail"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    begin
        CurrReport.PrintOnlyIfDetail(true);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add(Format(CurrReport.PrintOnlyIfDetail(), 0, 9));
    end;

    var
        Log: Codeunit "PRV Log";
}
