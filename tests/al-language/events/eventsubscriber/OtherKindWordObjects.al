// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures of the probe TestSubscriberOtherKindWord.al: one id (86420) shared by a codeunit, a report, a page and a table, and a report "EVT KWD Twin"
//   (86424) next to a codeunit "EVT KWD Twin" (86425) and a codeunit "EVT KWD Other" that has the id of the report (86424).
// BC versions: 27, 28, 29
// local object: the kinds of the objects, their names and their shared ids are what the tests check.

codeunit 86420 "EVT KWD Pub"
{
    procedure Raise() Log: Text
    begin
        OnKwd(Log);
    end;

    procedure RaiseBusiness() Log: Text
    begin
        OnKwdBusiness(Log);
    end;

    procedure RaiseManual() Log: Text
    begin
        OnKwdManual(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnKwd(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure OnKwdBusiness(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnKwdManual(var Log: Text)
    begin
    end;
}

report 86420 "EVT KWD Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    procedure Raise() Log: Text
    begin
        OnKwdRep(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnKwdRep(var Log: Text)
    begin
    end;
}

table 86420 "EVT KWD Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Log; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 86420 "EVT KWD Card"
{
    PageType = Card;
    SourceTable = "EVT KWD Rec";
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

report 86424 "EVT KWD Twin"
{
    ProcessingOnly = true;
    UseRequestPage = false;
}

codeunit 86424 "EVT KWD Other"
{
    procedure Raise() Log: Text
    begin
        OnKwdTwin(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnKwdTwin(var Log: Text)
    begin
    end;
}

codeunit 86425 "EVT KWD Twin"
{
    procedure Raise() Log: Text
    begin
        OnKwdTwin(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnKwdTwin(var Log: Text)
    begin
    end;
}

codeunit 86421 "EVT KWD Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Report::"EVT KWD Rep", 'OnKwd', '', false, false)]
    local procedure CodeunitTypeReportWord(var Log: Text)
    begin
        Log += 'CodeunitTypeReportWord;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Page::"EVT KWD Card", 'OnKwd', '', false, false)]
    local procedure CodeunitTypePageWord(var Log: Text)
    begin
        Log += 'CodeunitTypePageWord;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Database::"EVT KWD Rec", 'OnKwd', '', false, false)]
    local procedure CodeunitTypeDatabaseWord(var Log: Text)
    begin
        Log += 'CodeunitTypeDatabaseWord;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT KWD Pub", 'OnKwd', '', false, false)]
    local procedure CodeunitTypeOwnWord(var Log: Text)
    begin
        Log += 'CodeunitTypeOwnWord;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Report::"EVT KWD Rep", 'OnKwdBusiness', '', false, false)]
    local procedure CodeunitTypeReportWordBusiness(var Log: Text)
    begin
        Log += 'CodeunitTypeReportWordBusiness;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Report::"EVT KWD Twin", 'OnKwdTwin', '', false, false)]
    local procedure CodeunitTypeTwinReportWord(var Log: Text)
    begin
        Log += 'CodeunitTypeTwinReportWord;';
    end;

    [EventSubscriber(ObjectType::Report, Codeunit::"EVT KWD Pub", 'OnKwdRep', '', false, false)]
    local procedure ReportTypeCodeunitWord(var Log: Text)
    begin
        Log += 'ReportTypeCodeunitWord;';
    end;

    [EventSubscriber(ObjectType::Report, Page::"EVT KWD Card", 'OnKwdRep', '', false, false)]
    local procedure ReportTypePageWord(var Log: Text)
    begin
        Log += 'ReportTypePageWord;';
    end;

    [EventSubscriber(ObjectType::Table, Codeunit::"EVT KWD Pub", 'OnBeforeInsertEvent', '', false, false)]
    local procedure TableTypeCodeunitWordInsert(var Rec: Record "EVT KWD Rec")
    begin
        Rec.Log := CopyStr(Rec.Log + 'TableTypeCodeunitWordInsert;', 1, MaxStrLen(Rec.Log));
    end;

    [EventSubscriber(ObjectType::Table, Report::"EVT KWD Rep", 'OnAfterValidateEvent', 'Txt', false, false)]
    local procedure TableTypeReportWordValidate(var Rec: Record "EVT KWD Rec")
    begin
        Rec.Log := CopyStr(Rec.Log + 'TableTypeReportWordValidate;', 1, MaxStrLen(Rec.Log));
    end;

    [EventSubscriber(ObjectType::Page, Codeunit::"EVT KWD Pub", 'OnOpenPageEvent', '', false, false)]
    local procedure PageTypeCodeunitWordOpen(var Rec: Record "EVT KWD Rec")
    begin
        Rec.Init();
        Rec.Id := 77;
        Rec.Insert();
    end;

    [EventSubscriber(ObjectType::Codeunit, Report::"Create Invt Put-away/Pick/Mvmt", 'OnBeforeConfirmPost', '', false, false)]
    local procedure BaseCodeunitTypeReportWord(var WhseActivLine: Record "Warehouse Activity Line"; var IsHandled: Boolean)
    begin
        if WhseActivLine."No." <> 'KWD' then
            exit;
        WhseActivLine."Source No." := 'CALLED';
        IsHandled := true;
    end;
}

codeunit 86422 "EVT KWD Manual Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Report::"EVT KWD Rep", 'OnKwdManual', '', false, false)]
    local procedure ManualReportWord(var Log: Text)
    begin
        Log += 'ManualReportWord;';
    end;
}
