// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own pages 76532 and 76534, page extensions 76533 and 76535, subscriber codeunit 76536,
//   test codeunit 76537; table 76523 "TFQ Row" (format-evaluate/tablefilter-neutral/TableFilterBlankAndQuoted.al) as the source.
// Probe: al-runner issue 9625 (assumption extension-event-subscriber-active), reading first taken by SShadowS on BC 28.4. The
//   Event Subscription row of a subscriber to an [IntegrationEvent(false, false)] that a page extension declares, when the base
//   page is a List of the same app (SShadowS's cell), and the neighbors: the same event with the subscriber's SkipOnMissingLicense
//   and SkipOnMissingPermission true, and a ListPart of the same app. The Card of the same app is pinned in
//   ExtensionEventSubscriptionRows.al (EER_PageExtIntegration_SameApp). Every column but the package id, and the row count of the
//   subscriber codeunit.
// Facts: see the Expect lines; written against BC 27.5, 28.5 and 29.0 as a standalone app first, then this case.
// BC versions: 27 - 29

page 76532 "EEL List"
{
    PageType = List;
    SourceTable = "TFQ Row";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

pageextension 76533 "EEL List Ext" extends "EEL List"
{
    [IntegrationEvent(false, false)]
    local procedure OnListExtIntegration(Id: Integer)
    begin
    end;
}

page 76534 "EEL ListPart"
{
    PageType = ListPart;
    SourceTable = "TFQ Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

pageextension 76535 "EEL ListPart Ext" extends "EEL ListPart"
{
    [IntegrationEvent(false, false)]
    local procedure OnListPartExtIntegration(Id: Integer)
    begin
    end;
}

codeunit 76536 "EEL Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"EEL List", 'OnListExtIntegration', '', false, false)]
    local procedure OnListExtSub(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEL List", 'OnListExtIntegration', '', true, true)]
    local procedure OnListExtSkipFlagsSub(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEL ListPart", 'OnListPartExtIntegration', '', false, false)]
    local procedure OnListPartExtSub(Id: Integer)
    begin
    end;
}

codeunit 76537 "EEL List Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every column but the package id, or `none` when no row has the key.
    local procedure Dump(Fn: Text): Text
    var
        E: Record "Event Subscription";
    begin
        if not E.Get(Codeunit::"EEL Subs", Fn) then
            exit('none');
        exit(StrSubstNo('Event Type=%1;Publisher Object Type=%2;Publisher Object ID=%3;Published Function=%4;Active=%5;Error Information=%6;Subscriber Instance=%7;Active Manual Instances=%8;Originating App Name=%9',
            E."Event Type", E."Publisher Object Type", E."Publisher Object ID", E."Published Function", E.Active, E."Error Information",
            E."Subscriber Instance", E."Active Manual Instances", E."Originating App Name"));
    end;

    [Test]
    procedure EEL_PageExtIntegration_ListSameApp()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "Event Subscription";
    begin
        Observer.Observe('list_row', Dump('OnListExtSub'));
        Observer.Observe('list_skip_flags_row', Dump('OnListExtSkipFlagsSub'));
        Observer.Observe('listpart_row', Dump('OnListPartExtSub'));
        E.SetRange("Subscriber Codeunit ID", Codeunit::"EEL Subs");
        Observer.Observe('rows_of_subscriber_codeunit', Format(E.Count()));
        E.SetRange("Subscriber Function", 'OnListExtSub');
        Observer.Observe('rows_of_list_subscriber', Format(E.Count()));
        Observer.Expect('list_row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=76532;Published Function=OnListExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('list_skip_flags_row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=76532;Published Function=OnListExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('listpart_row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=76534;Published Function=OnListPartExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('rows_of_subscriber_codeunit', '3');
        Observer.Expect('rows_of_list_subscriber', '1');
        Observer.Verify();
    end;
}
