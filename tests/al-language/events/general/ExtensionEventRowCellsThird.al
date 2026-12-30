// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: cross-app fixtures A (base table and pages) and B (the extension app, which names cross-app fixture C as friend)
// The third-app subscriber of the EVR event row cells (al-runner issue 8557): this app is neither the extension app (cross-app
// fixture B) nor its friend. Tests: ExtensionEventRowCells.al.
// BC versions: 27, 28, 29

codeunit 60319 "EVT EVR Third Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnLocal', '', false, false)]
    local procedure Card_OnLocal(var Log: Text)
    begin
        Log += 'third.Card_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnLocalSender', '', false, false)]
    local procedure Card_OnLocalSender(var Sender: Page "XA EVR Card"; var Log: Text)
    begin
        Log += 'third.Card_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnInternal', '', false, false)]
    local procedure Card_OnInternal(var Log: Text)
    begin
        Log += 'third.Card_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnInternalSender', '', false, false)]
    local procedure Card_OnInternalSender(var Sender: Page "XA EVR Card"; var Log: Text)
    begin
        Log += 'third.Card_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnPublic', '', false, false)]
    local procedure Card_OnPublic(var Log: Text)
    begin
        Log += 'third.Card_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnPublicSender', '', false, false)]
    local procedure Card_OnPublicSender(var Sender: Page "XA EVR Card"; var Log: Text)
    begin
        Log += 'third.Card_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnProtected', '', false, false)]
    local procedure Card_OnProtected(var Log: Text)
    begin
        Log += 'third.Card_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Card", 'OnProtectedSender', '', false, false)]
    local procedure Card_OnProtectedSender(var Sender: Page "XA EVR Card"; var Log: Text)
    begin
        Log += 'third.Card_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnLocal', '', false, false)]
    local procedure List_OnLocal(var Log: Text)
    begin
        Log += 'third.List_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnLocalSender', '', false, false)]
    local procedure List_OnLocalSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'third.List_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnInternal', '', false, false)]
    local procedure List_OnInternal(var Log: Text)
    begin
        Log += 'third.List_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnInternalSender', '', false, false)]
    local procedure List_OnInternalSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'third.List_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnPublic', '', false, false)]
    local procedure List_OnPublic(var Log: Text)
    begin
        Log += 'third.List_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnPublicSender', '', false, false)]
    local procedure List_OnPublicSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'third.List_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnProtected', '', false, false)]
    local procedure List_OnProtected(var Log: Text)
    begin
        Log += 'third.List_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR List", 'OnProtectedSender', '', false, false)]
    local procedure List_OnProtectedSender(var Sender: Page "XB EVR List"; var Log: Text)
    begin
        Log += 'third.List_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnLocal', '', false, false)]
    local procedure Part_OnLocal(var Log: Text)
    begin
        Log += 'third.Part_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnLocalSender', '', false, false)]
    local procedure Part_OnLocalSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'third.Part_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnInternal', '', false, false)]
    local procedure Part_OnInternal(var Log: Text)
    begin
        Log += 'third.Part_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnInternalSender', '', false, false)]
    local procedure Part_OnInternalSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'third.Part_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnPublic', '', false, false)]
    local procedure Part_OnPublic(var Log: Text)
    begin
        Log += 'third.Part_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnPublicSender', '', false, false)]
    local procedure Part_OnPublicSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'third.Part_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnProtected', '', false, false)]
    local procedure Part_OnProtected(var Log: Text)
    begin
        Log += 'third.Part_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Part", 'OnProtectedSender', '', false, false)]
    local procedure Part_OnProtectedSender(var Sender: Page "XB EVR Part"; var Log: Text)
    begin
        Log += 'third.Part_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EVR Rec", 'OnProtected', '', false, false)]
    local procedure Rec_OnProtected(var Log: Text)
    begin
        Log += 'third.Rec_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EVR Rec", 'OnProtectedSender', '', false, false)]
    local procedure Rec_OnProtectedSender(var Sender: Record "XA EVR Rec"; var Log: Text)
    begin
        Log += 'third.Rec_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrLocal', '', false, false)]
    local procedure Jnl_OnXbEvrLocal(var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrLocal|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrLocalSender', '', false, false)]
    local procedure Jnl_OnXbEvrLocalSender(var Sender: Record "Item Journal Line"; var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrLocalSender|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrInternal', '', false, false)]
    local procedure Jnl_OnXbEvrInternal(var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrInternal|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrInternalSender', '', false, false)]
    local procedure Jnl_OnXbEvrInternalSender(var Sender: Record "Item Journal Line"; var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrInternalSender|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrPublic', '', false, false)]
    local procedure Jnl_OnXbEvrPublic(var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrPublic|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrPublicSender', '', false, false)]
    local procedure Jnl_OnXbEvrPublicSender(var Sender: Record "Item Journal Line"; var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrPublicSender|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrProtected', '', false, false)]
    local procedure Jnl_OnXbEvrProtected(var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrProtected|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnXbEvrProtectedSender', '', false, false)]
    local procedure Jnl_OnXbEvrProtectedSender(var Sender: Record "Item Journal Line"; var Log: Text)
    begin
        Log += 'third.Jnl_OnXbEvrProtectedSender|';
    end;
}
