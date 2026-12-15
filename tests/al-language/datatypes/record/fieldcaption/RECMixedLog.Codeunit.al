// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

using System.Reflection;

// local object: only this subscriber records the order of the mixed field classes for this test.
codeunit 69986 "REC Mixed Log"
{
    SingleInstance = true;

    var
        Calls: Text;

    procedure Take(): Text
    var
        Snapshot: Text;
    begin
        Snapshot := Calls;
        Clear(Calls);
        exit(Snapshot);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'MixLine' then
            exit;
        Calls += '[' + CaptionExpr + ']';
        Caption := CaptionExpr;
        Resolved := true;
    end;
}
