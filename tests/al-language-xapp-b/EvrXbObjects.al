// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Publishers of the EVR event row cells (al-runner issue 8557). This app is the extension app: it declares the events, holds one subscriber
// itself, and names the main app as friend (app.json). Cross-app fixture C is a third app. Base pages: three here, three in fixture A.
// Each page extension declares the same eight events: local, internal, public and protected, each with IncludeSender false and true.
// Tests: tests/al-language/events/general/ExtensionEventRowCells.al.

page 54082 "XB EVR Card"
{
    PageType = Card;
    SourceTable = "XA EVR Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}

page 54083 "XB EVR List"
{
    PageType = List;
    SourceTable = "XA EVR Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

page 54084 "XB EVR Part"
{
    PageType = ListPart;
    SourceTable = "XA EVR Rec";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 54085 "XB EVR Card Ext" extends "XB EVR Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocal(Log);
        OnLocalSender(Log);
        OnInternal(Log);
        OnInternalSender(Log);
        OnPublic(Log);
        OnPublicSender(Log);
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

pageextension 54086 "XB EVR List Ext" extends "XB EVR List"
{
    [IntegrationEvent(false, false)]
    local procedure OnLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocal(Log);
        OnLocalSender(Log);
        OnInternal(Log);
        OnInternalSender(Log);
        OnPublic(Log);
        OnPublicSender(Log);
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

pageextension 54087 "XB EVR Part Ext" extends "XB EVR Part"
{
    [IntegrationEvent(false, false)]
    local procedure OnLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocal(Log);
        OnLocalSender(Log);
        OnInternal(Log);
        OnInternalSender(Log);
        OnPublic(Log);
        OnPublicSender(Log);
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

pageextension 54088 "XB EVR XA Card Ext" extends "XA EVR Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocal(Log);
        OnLocalSender(Log);
        OnInternal(Log);
        OnInternalSender(Log);
        OnPublic(Log);
        OnPublicSender(Log);
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

pageextension 54089 "XB EVR XA List Ext" extends "XA EVR List"
{
    [IntegrationEvent(false, false)]
    local procedure OnLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocal(Log);
        OnLocalSender(Log);
        OnInternal(Log);
        OnInternalSender(Log);
        OnPublic(Log);
        OnPublicSender(Log);
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

pageextension 61143 "XB EVR XA Part Ext" extends "XA EVR Part"
{
    [IntegrationEvent(false, false)]
    local procedure OnLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocal(Log);
        OnLocalSender(Log);
        OnInternal(Log);
        OnInternalSender(Log);
        OnPublic(Log);
        OnPublicSender(Log);
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

tableextension 61144 "XB EVR Rec Ext" extends "XA EVR Rec"
{
    [IntegrationEvent(false, false)]
    protected procedure OnProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnProtectedSender(var Log: Text)
    begin
    end;

    procedure EvrRaise(var Log: Text)
    begin
        OnProtected(Log);
        OnProtectedSender(Log);
    end;
}

tableextension 61189 "XB EVR Item Jnl. Line Ext" extends "Item Journal Line"
{
    [IntegrationEvent(false, false)]
    local procedure OnXbEvrLocal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnXbEvrLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnXbEvrInternal(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnXbEvrInternalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnXbEvrPublic(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnXbEvrPublicSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    protected procedure OnXbEvrProtected(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    protected procedure OnXbEvrProtectedSender(var Log: Text)
    begin
    end;

    procedure XbEvrRaise(var Log: Text)
    begin
        OnXbEvrLocal(Log);
        OnXbEvrLocalSender(Log);
        OnXbEvrInternal(Log);
        OnXbEvrInternalSender(Log);
        OnXbEvrPublic(Log);
        OnXbEvrPublicSender(Log);
        OnXbEvrProtected(Log);
        OnXbEvrProtectedSender(Log);
    end;
}

codeunit 61380 "XB EVR Own Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnLocal', '', false, false)]
    local procedure Card_OnLocal(var Log: Text)
    begin
        Log += 'Card_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnLocalSender', '', false, false)]
    local procedure Card_OnLocalSender(var Sender: Page "XB EVR Card"; var Log: Text)
    begin
        Log += 'Card_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnInternal', '', false, false)]
    local procedure Card_OnInternal(var Log: Text)
    begin
        Log += 'Card_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnInternalSender', '', false, false)]
    local procedure Card_OnInternalSender(var Sender: Page "XB EVR Card"; var Log: Text)
    begin
        Log += 'Card_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnPublic', '', false, false)]
    local procedure Card_OnPublic(var Log: Text)
    begin
        Log += 'Card_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnPublicSender', '', false, false)]
    local procedure Card_OnPublicSender(var Sender: Page "XB EVR Card"; var Log: Text)
    begin
        Log += 'Card_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnProtected', '', false, false)]
    local procedure Card_OnProtected(var Log: Text)
    begin
        Log += 'Card_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR Card", 'OnProtectedSender', '', false, false)]
    local procedure Card_OnProtectedSender(var Sender: Page "XB EVR Card"; var Log: Text)
    begin
        Log += 'Card_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnLocal', '', false, false)]
    local procedure List_OnLocal(var Log: Text)
    begin
        Log += 'List_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnLocalSender', '', false, false)]
    local procedure List_OnLocalSender(var Sender: Page "XA EVR List"; var Log: Text)
    begin
        Log += 'List_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnInternal', '', false, false)]
    local procedure List_OnInternal(var Log: Text)
    begin
        Log += 'List_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnInternalSender', '', false, false)]
    local procedure List_OnInternalSender(var Sender: Page "XA EVR List"; var Log: Text)
    begin
        Log += 'List_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnPublic', '', false, false)]
    local procedure List_OnPublic(var Log: Text)
    begin
        Log += 'List_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnPublicSender', '', false, false)]
    local procedure List_OnPublicSender(var Sender: Page "XA EVR List"; var Log: Text)
    begin
        Log += 'List_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnProtected', '', false, false)]
    local procedure List_OnProtected(var Log: Text)
    begin
        Log += 'List_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR List", 'OnProtectedSender', '', false, false)]
    local procedure List_OnProtectedSender(var Sender: Page "XA EVR List"; var Log: Text)
    begin
        Log += 'List_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnLocal', '', false, false)]
    local procedure Part_OnLocal(var Log: Text)
    begin
        Log += 'Part_OnLocal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnLocalSender', '', false, false)]
    local procedure Part_OnLocalSender(var Sender: Page "XA EVR Part"; var Log: Text)
    begin
        Log += 'Part_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnInternal', '', false, false)]
    local procedure Part_OnInternal(var Log: Text)
    begin
        Log += 'Part_OnInternal|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnInternalSender', '', false, false)]
    local procedure Part_OnInternalSender(var Sender: Page "XA EVR Part"; var Log: Text)
    begin
        Log += 'Part_OnInternalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnPublic', '', false, false)]
    local procedure Part_OnPublic(var Log: Text)
    begin
        Log += 'Part_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnPublicSender', '', false, false)]
    local procedure Part_OnPublicSender(var Sender: Page "XA EVR Part"; var Log: Text)
    begin
        Log += 'Part_OnPublicSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnProtected', '', false, false)]
    local procedure Part_OnProtected(var Log: Text)
    begin
        Log += 'Part_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EVR Part", 'OnProtectedSender', '', false, false)]
    local procedure Part_OnProtectedSender(var Sender: Page "XA EVR Part"; var Log: Text)
    begin
        Log += 'Part_OnProtectedSender|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EVR Rec", 'OnProtected', '', false, false)]
    local procedure Rec_OnProtected(var Log: Text)
    begin
        Log += 'Rec_OnProtected|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EVR Rec", 'OnProtectedSender', '', false, false)]
    local procedure Rec_OnProtectedSender(var Sender: Record "XA EVR Rec"; var Log: Text)
    begin
        Log += 'Rec_OnProtectedSender|';
    end;
}
