// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PrxXaObjects.al
// Reportextensions of "PRX Order Tests": each OnPreRendering appends its app letter and object id to the payload.

reportextension 54161 "PRX Mix 54161" extends "PRX Mix"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('D54161', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 56308 "PRX Mix 56308" extends "PRX Mix"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('D56308', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 54163 "PRX Dlo 54163" extends "PRX Dlo"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('D54163', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 54164 "PRX Dhi 54164" extends "PRX Dhi"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('D54164', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 54165 "PRX Ind1 54165" extends "PRX Ind1"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('D54165', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

reportextension 54166 "PRX Ind2 54166" extends "PRX Ind2"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('D54166', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}
