// Reports and the hand-bound subscriber for "Test Report File Name" (TestReportFileName.al).
// The subscriber writes the arguments of the file name events of one report run into its own trail.
// The layout files are the ones of ../report-events.

table 59470 "LT RptFn Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
        field(2; Txt; Text[20]) { }
    }
    keys { key(PK; No) { } }
}

codeunit 59470 "LT RptFn Sub"
{
    EventSubscriberInstance = Manual;

    var
        Trail: Text;

    procedure Reset()
    begin
        Trail := '';
    end;

    procedure Take(): Text
    begin
        exit(Trail);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilename(ReportID: Integer; Caption: Text[250]; ObjectPayload: JsonObject; FileExtension: Text[30]; ReportRecordRef: RecordRef; var Filename: Text; var Success: Boolean)
    begin
        Trail += 'cap=' + Caption + ';file=' + Filename + ';ext=' + FileExtension + ';ref=' + Describe(ReportRecordRef) + ';';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnGetFilename(ReportID: Integer; Caption: Text[250]; ObjectPayload: JsonObject; FileExtension: Text[30]; ReportRecordRef: RecordRef; var Filename: Text; var Success: Boolean)
    begin
        Trail += 'fcap=' + Caption + ';ffile=' + Filename + ';fref=' + Describe(ReportRecordRef) + ';';
    end;

    // '0' for a RecordRef that is not open; else table, filters, count, position, temporary, view, field 1.
    local procedure Describe(RecRef: RecordRef): Text
    var
        Result: Text;
    begin
        if RecRef.Number() = 0 then
            exit('0');
        Result := Format(RecRef.Number()) + '|' + RecRef.GetFilters() + '|n' + Format(RecRef.Count()) + '|' +
            RecRef.GetPosition(false) + '|t' + Format(RecRef.IsTemporary(), 0, 9);
        exit(Result + '|v' + RecRef.GetView(false) + '|f1=' + Format(RecRef.Field(1).Value(), 0, 9));
    end;
}

report 59470 "LT RptFn Plain"
{
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnPlain.rdlc';
        }
    }
}

report 59471 "LT RptFn Captioned"
{
    Caption = 'Own Caption';
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnCaptioned.rdlc';
        }
    }
}

report 59472 "LT RptFn Word"
{
    Caption = 'Own Word Caption';
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = Word;
            LayoutFile = './reports/report-events/LtRptFnWord.docx';
        }
    }
}

report 59473 "LT RptFn Caption Chars"
{
    Caption = 'A/B: c*? <d> "e" | f\g. ';
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnChars.rdlc';
        }
    }
}

report 59474 "LT FN Name/Chars: x."
{
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnName.rdlc';
        }
    }
}

report 59475 "LT RptFn Two Items"
{
    Caption = 'Two';
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(H; Integer)
        {
            DataItemTableView = where(Number = const(1));

            dataitem(T; "LT RptFn Row") { column(N; No) { } }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnTwo.rdlc';
        }
    }
}

report 59476 "LT RptFn View Item"
{
    Caption = 'View';
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(T; "LT RptFn Row")
        {
            DataItemTableView = sorting(No) order(descending) where(No = filter(1 .. 2));
            RequestFilterFields = Txt;

            column(N; No) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnView.rdlc';
        }
    }
}

report 59477 "LT RptFn Temp Item"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(T; "LT RptFn Row")
        {
            UseTemporary = true;

            column(N; No) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnTemp.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        T.No := 7;
        T.Insert();
    end;
}

report 59478 "LT RptFn Long Caption"
{
    Caption = 'Long caption 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 end';
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnLong.rdlc';
        }
    }
}

report 59479 "LT RptFn Empty Caption"
{
    Caption = '';
    DefaultRenderingLayout = Layout1;

    dataset { dataitem(T; "LT RptFn Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptFnEmpty.rdlc';
        }
    }
}
