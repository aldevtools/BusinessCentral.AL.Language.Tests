// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

using System.Reflection;

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
codeunit 91111 "REC CapOpen Bound"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        Log: Codeunit "REC CapOpen Log";
    begin
        if CaptionArea = 'CCL' then
            Log.Add('m[' + CaptionExpr + ']');
    end;
}
