// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PrxXaObjects.al
// Reportextensions of "PRX Order Tests": each OnPreRendering appends its app letter and object id to the payload.

reportextension 54121 "PRX Mix 54121" extends "PRX Mix"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('B54121', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 93981 "PRX Mix 93981" extends "PRX Mix"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('B93981', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 54122 "PRX Ind1 54122" extends "PRX Ind1"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('B54122', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 93982 "PRX Ind2 93982" extends "PRX Ind2"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('B93982', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}
