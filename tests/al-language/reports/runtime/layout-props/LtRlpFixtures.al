// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: helpers of the report layout property tests (LtRlpRenderTests.al): a log of the report triggers that ran, a table with a blob that
//   Report.SaveAs writes into, and one codeunit that runs a report on a route (Run, RunModal, Execute, SaveAs Xml, Pdf, Word, Excel or Html) and
//   returns the outcome as text. The table sits above the first codeunit and the log is used by one test codeunit only
//   (check-singleinstance-fixture-owners.py).
// local object: helpers, not tests.
// BC versions: 27-29

table 56600 "LT RLP Blob"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 56600 "LT RLP Log"
{
    SingleInstance = true;

    var
        Items: Text;

    procedure Add(Item: Text)
    begin
        if Items <> '' then
            Items += ',';
        Items += Item;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Items;
        Items := '';
        exit(Result);
    end;
}

codeunit 56601 "LT RLP Routes"
{
    var
        Log: Codeunit "LT RLP Log";

    [TryFunction]
    local procedure TryRoute(ReportId: Integer; Route: Integer; var Size: Integer)
    var
        Blob: Record "LT RLP Blob" temporary;
        OutS: OutStream;
    begin
        Size := -1;
        case Route of
            1:
                Report.Run(ReportId);
            2:
                Report.RunModal(ReportId);
            3:
                Report.Execute(ReportId, '');
            else begin
                Blob.Data.CreateOutStream(OutS);
                case Route of
                    4:
                        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
                    5:
                        Report.SaveAs(ReportId, '', ReportFormat::Pdf, OutS);
                    6:
                        Report.SaveAs(ReportId, '', ReportFormat::Word, OutS);
                    7:
                        Report.SaveAs(ReportId, '', ReportFormat::Excel, OutS);
                    8:
                        Report.SaveAs(ReportId, '', ReportFormat::Html, OutS);
                end;
                Blob.Insert();
                Blob.CalcFields(Data);
                Size := Blob.Data.Length();
            end;
        end;
    end;

    procedure RouteName(Route: Integer): Text
    begin
        case Route of
            1:
                exit('Run');
            2:
                exit('RunModal');
            3:
                exit('Execute');
            4:
                exit('SaveAs Xml');
            5:
                exit('SaveAs Pdf');
            6:
                exit('SaveAs Word');
            7:
                exit('SaveAs Excel');
            8:
                exit('SaveAs Html');
        end;
    end;

    // One route: the outcome (ok, or the error text with the report id replaced by <id>, and the error code), for SaveAs whether anything was
    // written, and the triggers that ran, in order.
    procedure One(ReportId: Integer; Route: Integer): Text
    var
        Size: Integer;
        Ran: Text;
        Outcome: Text;
    begin
        Log.Take();
        ClearLastError();
        if TryRoute(ReportId, Route, Size) then
            Outcome := 'ok'
        else
            Outcome := 'error:' + GetLastErrorText().Replace(Format(ReportId, 0, 9), '<id>') + '|' + GetLastErrorCode();
        ClearLastError();
        Ran := Log.Take();
        if Size >= 0 then
            Outcome += ' size>0=' + Format(Size > 0);
        exit(Outcome + ' log=' + Ran);
    end;
}
