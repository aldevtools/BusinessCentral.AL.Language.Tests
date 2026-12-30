// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: used by test codeunit 52348 "Test Report Ready Triggers"
// Facts: the report "LT ReadyTrig Mode" raises an error or calls CurrReport.Quit in the trigger the log names; the other reports
//   differ in their layout, in having no data item, in MaximumDatasetSize and in having a report extension.
// local object: the log, subscriber, table and reports belong to this topic only.

table 52348 "LT ReadyTrig Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 52349 "LT ReadyTrig Log"
{
    SingleInstance = true;

    var
        CallCount: Integer;
        Stage: Integer;
        Kind: Integer;
        DocType: Text;
        Steps: Text;

    procedure Reset(NewStage: Integer; NewKind: Integer)
    begin
        CallCount := 0;
        Stage := NewStage;
        Kind := NewKind;
        DocType := '';
        Steps := '';
    end;

    procedure Add(NewDocType: Text)
    begin
        CallCount += 1;
        DocType := NewDocType;
        Step('Ready');
    end;

    // The triggers and the event, in the order they ran.
    procedure Step(Name: Text)
    begin
        Steps += Name + ',';
    end;

    procedure GetSteps(): Text
    begin
        exit(Steps);
    end;

    procedure Calls(): Integer
    begin
        exit(CallCount);
    end;

    procedure GetDocType(): Text
    begin
        exit(DocType);
    end;

    procedure KindAt(Here: Integer): Integer
    begin
        if Stage <> Here then
            exit(0);
        exit(Kind);
    end;
}

codeunit 52350 "LT ReadyTrig Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    var
        Log: Codeunit "LT ReadyTrig Log";
        Token: JsonToken;
        DocType: Text;
    begin
        if ObjectPayload.Get('documenttype', Token) then
            DocType := Token.AsValue().AsText();
        Log.Add(DocType);
    end;
}

report 52351 "LT ReadyTrig Mode"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = TrigMode;

    dataset
    {
        dataitem(Row; "LT ReadyTrig Row")
        {
            column(TextC; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Step('PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Step('AfterGetRecord');
                case Log.KindAt(2) of
                    1:
                        Error('AGRERR');
                    2:
                        CurrReport.Quit();
                end;
            end;

            trigger OnPostDataItem()
            begin
                Log.Step('PostDataItem');
            end;
        }
    }

    rendering
    {
        layout(TrigMode)
        {
            Type = RDLC;
            LayoutFile = './reports/document-ready/LtReadyTrigMode.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Step('PreReport');
        case Log.KindAt(1) of
            1:
                Error('PREERR');
            2:
                CurrReport.Quit();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Step('PostReport');
        case Log.KindAt(3) of
            1:
                Error('POSTERR');
            2:
                CurrReport.Quit();
        end;
    end;

    var
        Log: Codeunit "LT ReadyTrig Log";
}

report 52352 "LT ReadyTrig Word Rows"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = TrigWordRows;

    dataset
    {
        dataitem(Row; "LT ReadyTrig Row")
        {
            column(TextC; Id) { }
            column(Number; Id) { }
        }
    }

    rendering
    {
        layout(TrigWordRows)
        {
            Type = Word;
            LayoutFile = './reports/document-ready/LtReadyTrigWordRows.docx';
        }
    }
}

report 52353 "LT ReadyTrig No Item"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = TrigNoItem;

    rendering
    {
        layout(TrigNoItem)
        {
            Type = RDLC;
            LayoutFile = './reports/document-ready/LtReadyTrigNoItem.rdlc';
        }
    }
}

report 52354 "LT ReadyTrig Max"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;
    DefaultRenderingLayout = TrigMax;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(TextC; Number) { }
        }
    }

    rendering
    {
        layout(TrigMax)
        {
            Type = RDLC;
            LayoutFile = './reports/document-ready/LtReadyTrigMax.rdlc';
        }
    }
}

report 52355 "LT ReadyTrig Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/document-ready/LtReadyTrigRdlc.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; 'v') { }
        }
    }
}

report 52356 "LT ReadyTrig Both"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/document-ready/LtReadyTrigBoth.rdlc';
    WordLayout = './reports/document-ready/LtReadyTrigBoth.docx';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; 'v') { }
        }
    }
}

report 52357 "LT ReadyTrig Extended"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/document-ready/LtReadyTrigExtended.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; 'v') { }

            trigger OnPreDataItem()
            begin
                Log.Step('PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Step('AfterGetRecord');
            end;

            trigger OnPostDataItem()
            begin
                Log.Step('PostDataItem');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Step('PreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Step('PostReport');
        if Log.KindAt(3) = 1 then
            Error('POSTERR');
    end;

    var
        Log: Codeunit "LT ReadyTrig Log";
}

reportextension 52348 "LT ReadyTrig Extension" extends "LT ReadyTrig Extended"
{
    dataset
    {
        add(Row)
        {
            column(Extra; 'x') { }
        }
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                ExtensionLog.Step('ExtBeforePreDataItem');
            end;

            trigger OnAfterPreDataItem()
            begin
                ExtensionLog.Step('ExtAfterPreDataItem');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                ExtensionLog.Step('ExtBeforeAfterGetRecord');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                ExtensionLog.Step('ExtAfterAfterGetRecord');
            end;

            trigger OnBeforePostDataItem()
            begin
                ExtensionLog.Step('ExtBeforePostDataItem');
            end;

            trigger OnAfterPostDataItem()
            begin
                ExtensionLog.Step('ExtAfterPostDataItem');
            end;
        }
        addlast(Row)
        {
            dataitem(Added; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AddedC; 'y') { }

                trigger OnPreDataItem()
                begin
                    ExtensionLog.Step('AddedPreDataItem');
                end;

                trigger OnAfterGetRecord()
                begin
                    ExtensionLog.Step('AddedAfterGetRecord');
                end;

                trigger OnPostDataItem()
                begin
                    ExtensionLog.Step('AddedPostDataItem');
                end;
            }
        }
    }

    trigger OnPreReport()
    begin
        ExtensionLog.Step('ExtPreReport');
    end;

    trigger OnPostReport()
    begin
        ExtensionLog.Step('ExtPostReport');
        if ExtensionLog.KindAt(4) = 1 then
            Error('EXTPOSTERR');
    end;

    var
        ExtensionLog: Codeunit "LT ReadyTrig Log";
}
