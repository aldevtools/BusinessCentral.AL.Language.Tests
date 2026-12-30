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

    procedure Reset(NewStage: Integer; NewKind: Integer)
    begin
        CallCount := 0;
        Stage := NewStage;
        Kind := NewKind;
        DocType := '';
    end;

    procedure Add(NewDocType: Text)
    begin
        CallCount += 1;
        DocType := NewDocType;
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

            trigger OnAfterGetRecord()
            begin
                case Log.KindAt(2) of
                    1:
                        Error('AGRERR');
                    2:
                        CurrReport.Quit();
                end;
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
        case Log.KindAt(1) of
            1:
                Error('PREERR');
            2:
                CurrReport.Quit();
        end;
    end;

    trigger OnPostReport()
    begin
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
        }
    }
}

reportextension 52348 "LT ReadyTrig Extension" extends "LT ReadyTrig Extended"
{
    dataset
    {
        add(Row)
        {
            column(Extra; 'x') { }
        }
    }
}
