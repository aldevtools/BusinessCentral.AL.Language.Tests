// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Subscribers of the EVR event row cells (al-runner issue 8557) whose base page, page extension and subscriber are all in this app.
// Tests: tests/al-language/events/general/ExtensionEventRowCells.al.

codeunit 61381 "XB EVR Own Base Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnLocal', '', false, false)]
    local procedure OwnList_OnLocal(var Log: Text)
    begin
        Log += 'OwnList_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnLocalSender', '', false, false)]
    local procedure OwnList_OnLocalSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'OwnList_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnInternal', '', false, false)]
    local procedure OwnList_OnInternal(var Log: Text)
    begin
        Log += 'OwnList_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnInternalSender', '', false, false)]
    local procedure OwnList_OnInternalSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'OwnList_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnPublic', '', false, false)]
    local procedure OwnList_OnPublic(var Log: Text)
    begin
        Log += 'OwnList_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnPublicSender', '', false, false)]
    local procedure OwnList_OnPublicSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'OwnList_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnProtected', '', false, false)]
    local procedure OwnList_OnProtected(var Log: Text)
    begin
        Log += 'OwnList_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnProtectedSender', '', false, false)]
    local procedure OwnList_OnProtectedSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'OwnList_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnLocal', '', false, false)]
    local procedure OwnPart_OnLocal(var Log: Text)
    begin
        Log += 'OwnPart_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnLocalSender', '', false, false)]
    local procedure OwnPart_OnLocalSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'OwnPart_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnInternal', '', false, false)]
    local procedure OwnPart_OnInternal(var Log: Text)
    begin
        Log += 'OwnPart_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnInternalSender', '', false, false)]
    local procedure OwnPart_OnInternalSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'OwnPart_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnPublic', '', false, false)]
    local procedure OwnPart_OnPublic(var Log: Text)
    begin
        Log += 'OwnPart_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnPublicSender', '', false, false)]
    local procedure OwnPart_OnPublicSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'OwnPart_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnProtected', '', false, false)]
    local procedure OwnPart_OnProtected(var Log: Text)
    begin
        Log += 'OwnPart_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnProtectedSender', '', false, false)]
    local procedure OwnPart_OnProtectedSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'OwnPart_OnProtectedSender|';
    end;
}
