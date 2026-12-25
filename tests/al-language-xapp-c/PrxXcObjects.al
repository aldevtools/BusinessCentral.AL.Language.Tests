// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PrxXaObjects.al
// Reportextensions of "PRX Order Tests": each OnPreRendering appends its app letter and object id to the payload.

reportextension 54140 "PRX Dlo 54140" extends "PRX Dlo"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('C54140', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 79960 "PRX Dhi 79960" extends "PRX Dhi"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('C79960', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}
