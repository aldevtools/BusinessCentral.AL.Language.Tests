// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own codeunits 97701 to 97703
// Log and OnResolveCaptionClass / OnAfterCaptionClassResolve subscribers of the caption source tests
// The resolver answers only its own caption areas (LTCSS, LTCSE, LTCSV, LTCSQ), so other tests are not reached.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

// singleinstance-shared-on-purpose: every test that reads this log empties it first, so no entry carries over.
codeunit 97701 "LT CapSrc Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += '[' + Entry + ']';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;
}

codeunit 97702 "LT CapSrc Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        if not (CaptionArea in ['LTCSS', 'LTCSE', 'LTCSV', 'LTCSQ']) then
            exit;
        Log.Add(CaptionArea + ',' + CaptionExpr + '@' + Format(Language, 0, 9));
        case CaptionArea of
            'LTCSS':
                Caption := 'answer ' + CaptionExpr + ' ' + Format(Language, 0, 9);
            'LTCSE':
                Caption := '';
            'LTCSV':
                begin
                    SelectLatestVersion();
                    Caption := 'answer ' + CaptionExpr + ' ' + Format(Language, 0, 9);
                end;
        end;
        Resolved := CaptionArea <> 'LTCSQ';
    end;
}

codeunit 97703 "LT CapSrc After Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnAfterCaptionClassResolve', '', false, false)]
    local procedure OnAfter(Language: Integer; CaptionExpression: Text; var Caption: Text[1024])
    begin
        if CaptionExpression.Contains('AFT') then
            Caption := '';
    end;
}
