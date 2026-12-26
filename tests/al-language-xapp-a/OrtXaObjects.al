// Cross-app base report of the request page probe of a reportextension that changes the run (al-runner issue 6924).
// Report 54109 is the same base as report 97206 "LT ORT RpExt Base" of the main app (tests/al-language/datatypes/report/data-type/W3RpExtRequestPage.al),
// with an Integer data item (rows 1 and 2) instead of W3 Row, which lives in the main app. Its extension is reportextension 97209
// "LT ORX RpExt Ext" in the main app, so the report and its extension are in two apps (the partner shape: an extension of a Base
// Application report). Both write to the SingleInstance log 54109. Tests: the cross-app cell at the end of codeunit 97205
// "LT OR RpExt Own Record" in the same file.

// local object: the log the base report here and its extension in the main app both write to, so one log keeps the trigger order.
codeunit 54109 "XA ORT RpExt Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

// local object: the report is under test (the base of a reportextension in another app).
report 54109 "XA ORT RpExt Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(OrxRow; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                XLog.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                XLog.Add('base Row ' + Format(OrxRow.Number));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(OrxOpts)
                {
                    field(OrxBaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            XLog.Add('base open base=' + Format(BaseVal));
            BaseVal := 1;
        end;

        trigger OnClosePage()
        begin
            XLog.Add('base close base=' + Format(BaseVal));
        end;
    }

    trigger OnPreReport()
    begin
        XLog.Add('base PreReport base=' + Format(BaseVal));
    end;

    trigger OnPostReport()
    begin
        XLog.Add('base PostReport');
    end;

    protected var
        BaseVal: Integer;

    var
        XLog: Codeunit "XA ORT RpExt Log";
}
