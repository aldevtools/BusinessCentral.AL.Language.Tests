// Base pages, page extensions with events and own subscribers of the second round of EVR event row cells (al-runner issue 8557):
// page types RoleCenter, ConfirmationDialog, HeadlinePart, Document and ListPart, subscribers with the two Skip flags, and a
// subscriber that names its publisher with the word of another kind.
// Tests: tests/al-language/events/general/ExtensionEventRowCells.al.

page 54080 "XB EVR2 RC"
{
    PageType = RoleCenter;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(RoleCenter)
        {
        }
    }
}

page 54081 "XB EVR2 CD"
{
    PageType = ConfirmationDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
        }
    }
}

page 54085 "XB EVR2 HP"
{
    PageType = HeadlinePart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Headline1; HeadlineText) { ApplicationArea = All; }
        }
    }

    var
        HeadlineText: Text;
}

page 54086 "XB EVR2 Doc"
{
    PageType = Document;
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

page 54087 "XB EVR2 Part"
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

pageextension 54080 "XB EVR2 RC Ext" extends "XB EVR2 RC"
{
    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocalSender(Log);
        OnPublic(Log);
    end;
}

pageextension 54081 "XB EVR2 CD Ext" extends "XB EVR2 CD"
{
    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocalSender(Log);
        OnPublic(Log);
    end;
}

pageextension 54082 "XB EVR2 HP Ext" extends "XB EVR2 HP"
{
    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocalSender(Log);
        OnPublic(Log);
    end;
}

pageextension 54083 "XB EVR2 Doc Ext" extends "XB EVR2 Doc"
{
    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocalSender(Log);
        OnPublic(Log);
    end;
}

pageextension 54084 "XB EVR2 Part Ext" extends "XB EVR2 Part"
{
    [IntegrationEvent(true, false)]
    local procedure OnLocalSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    procedure RaiseAll(var Log: Text)
    begin
        OnLocalSender(Log);
        OnPublic(Log);
    end;
}

codeunit 54121 "XB EVR2 Plain Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 RC", 'OnLocalSender', '', false, false)]
    local procedure RC_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.RC_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 RC", 'OnPublic', '', false, false)]
    local procedure RC_OnPublic(var Log: Text)
    begin
        Log += 'plain.RC_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 CD", 'OnLocalSender', '', false, false)]
    local procedure CD_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.CD_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 CD", 'OnPublic', '', false, false)]
    local procedure CD_OnPublic(var Log: Text)
    begin
        Log += 'plain.CD_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 HP", 'OnLocalSender', '', false, false)]
    local procedure HP_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.HP_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 HP", 'OnPublic', '', false, false)]
    local procedure HP_OnPublic(var Log: Text)
    begin
        Log += 'plain.HP_OnPublic|';
    end;
}

codeunit 54122 "XB EVR2 Single Subs"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 RC", 'OnLocalSender', '', false, false)]
    local procedure RC_OnLocalSender(var Log: Text)
    begin
        Log += 'single.RC_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 RC", 'OnPublic', '', false, false)]
    local procedure RC_OnPublic(var Log: Text)
    begin
        Log += 'single.RC_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 CD", 'OnLocalSender', '', false, false)]
    local procedure CD_OnLocalSender(var Log: Text)
    begin
        Log += 'single.CD_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 CD", 'OnPublic', '', false, false)]
    local procedure CD_OnPublic(var Log: Text)
    begin
        Log += 'single.CD_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 HP", 'OnLocalSender', '', false, false)]
    local procedure HP_OnLocalSender(var Log: Text)
    begin
        Log += 'single.HP_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 HP", 'OnPublic', '', false, false)]
    local procedure HP_OnPublic(var Log: Text)
    begin
        Log += 'single.HP_OnPublic|';
    end;
}

codeunit 54123 "XB EVR2 Manual Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 RC", 'OnLocalSender', '', false, false)]
    local procedure RC_OnLocalSender(var Log: Text)
    begin
        Log += 'manual.RC_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 RC", 'OnPublic', '', false, false)]
    local procedure RC_OnPublic(var Log: Text)
    begin
        Log += 'manual.RC_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 CD", 'OnLocalSender', '', false, false)]
    local procedure CD_OnLocalSender(var Log: Text)
    begin
        Log += 'manual.CD_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 CD", 'OnPublic', '', false, false)]
    local procedure CD_OnPublic(var Log: Text)
    begin
        Log += 'manual.CD_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 HP", 'OnLocalSender', '', false, false)]
    local procedure HP_OnLocalSender(var Log: Text)
    begin
        Log += 'manual.HP_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 HP", 'OnPublic', '', false, false)]
    local procedure HP_OnPublic(var Log: Text)
    begin
        Log += 'manual.HP_OnPublic|';
    end;
}

// TF, FT, TT: SkipOnMissingLicense, SkipOnMissingPermission.
codeunit 54124 "XB EVR2 Skip Plain Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnLocalSender', '', true, false)]
    local procedure Doc_TF_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.Doc_TF_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnPublic', '', true, false)]
    local procedure Doc_TF_OnPublic(var Log: Text)
    begin
        Log += 'plain.Doc_TF_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnLocalSender', '', false, true)]
    local procedure Doc_FT_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.Doc_FT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnPublic', '', false, true)]
    local procedure Doc_FT_OnPublic(var Log: Text)
    begin
        Log += 'plain.Doc_FT_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnLocalSender', '', true, true)]
    local procedure Doc_TT_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.Doc_TT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnPublic', '', true, true)]
    local procedure Doc_TT_OnPublic(var Log: Text)
    begin
        Log += 'plain.Doc_TT_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnLocalSender', '', true, false)]
    local procedure Part_TF_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.Part_TF_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnPublic', '', true, false)]
    local procedure Part_TF_OnPublic(var Log: Text)
    begin
        Log += 'plain.Part_TF_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnLocalSender', '', false, true)]
    local procedure Part_FT_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.Part_FT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnPublic', '', false, true)]
    local procedure Part_FT_OnPublic(var Log: Text)
    begin
        Log += 'plain.Part_FT_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnLocalSender', '', true, true)]
    local procedure Part_TT_OnLocalSender(var Log: Text)
    begin
        Log += 'plain.Part_TT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnPublic', '', true, true)]
    local procedure Part_TT_OnPublic(var Log: Text)
    begin
        Log += 'plain.Part_TT_OnPublic|';
    end;
}

codeunit 54125 "XB EVR2 Skip Single Subs"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnLocalSender', '', true, false)]
    local procedure Doc_TF_OnLocalSender(var Log: Text)
    begin
        Log += 'single.Doc_TF_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnPublic', '', true, false)]
    local procedure Doc_TF_OnPublic(var Log: Text)
    begin
        Log += 'single.Doc_TF_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnLocalSender', '', false, true)]
    local procedure Doc_FT_OnLocalSender(var Log: Text)
    begin
        Log += 'single.Doc_FT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnPublic', '', false, true)]
    local procedure Doc_FT_OnPublic(var Log: Text)
    begin
        Log += 'single.Doc_FT_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnLocalSender', '', true, true)]
    local procedure Doc_TT_OnLocalSender(var Log: Text)
    begin
        Log += 'single.Doc_TT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Doc", 'OnPublic', '', true, true)]
    local procedure Doc_TT_OnPublic(var Log: Text)
    begin
        Log += 'single.Doc_TT_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnLocalSender', '', true, false)]
    local procedure Part_TF_OnLocalSender(var Log: Text)
    begin
        Log += 'single.Part_TF_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnPublic', '', true, false)]
    local procedure Part_TF_OnPublic(var Log: Text)
    begin
        Log += 'single.Part_TF_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnLocalSender', '', false, true)]
    local procedure Part_FT_OnLocalSender(var Log: Text)
    begin
        Log += 'single.Part_FT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnPublic', '', false, true)]
    local procedure Part_FT_OnPublic(var Log: Text)
    begin
        Log += 'single.Part_FT_OnPublic|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnLocalSender', '', true, true)]
    local procedure Part_TT_OnLocalSender(var Log: Text)
    begin
        Log += 'single.Part_TT_OnLocalSender|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR2 Part", 'OnPublic', '', true, true)]
    local procedure Part_TT_OnPublic(var Log: Text)
    begin
        Log += 'single.Part_TT_OnPublic|';
    end;
}

// The name of Base Application report 3, "G/L Register". No codeunit of this app has id 3; Base Application's codeunit 3
// ("G/L Account-Indent") has, and also publishes OnAfterIndent.
codeunit 54126 "G/L Register"
{
    [IntegrationEvent(false, false)]
    procedure OnAfterIndent()
    begin
    end;

    procedure RaiseAll()
    begin
        OnAfterIndent();
    end;
}

codeunit 54127 "XB EVR2 Dep Log"
{
    SingleInstance = true;

    var
        Calls: Integer;

    procedure Add()
    begin
        Calls += 1;
    end;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;
}

codeunit 54128 "XB EVR2 Dep Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Report::Microsoft.Finance.GeneralLedger.Reports."G/L Register", 'OnAfterIndent', '', false, false)]
    local procedure OnAfterIndent()
    var
        DepLog: Codeunit "XB EVR2 Dep Log";
    begin
        DepLog.Add();
    end;
}
