// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: reports 97001 - 97005 of RxRvwStatedFixtures.al; tables, enums and codeunit RX Rvw Lib (96895) of RxRvwFixtures.al
// Probe (al-runner issue 6924): the e-mail body after a save of a report with an inserting OnInitReport or OnPreReport, with
//   PrintOnlyIfDetail or CalcFields on the top item, or with a request page that has OnOpenPage. The tests also assert the rows each
//   report's dataset holds and the row the trigger inserted.
// BC versions: 27 - 29

codeunit 97001 "RX Rvw Stated Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    [Test]
    procedure InitInsert_UsedPlain()
    begin
        CheckBody(Report::"RX Rvw St InitInsert", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, true);
    end;

    [Test]
    procedure InitInsert_SelectionsForm()
    begin
        CheckBody(Report::"RX Rvw St InitInsert", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, true);
    end;

    [Test]
    procedure InitInsert_Rows()
    begin
        CheckRows(Report::"RX Rvw St InitInsert", 'Head 3|Line 2|Note 3');
    end;

    [Test]
    procedure PreInsert_UsedPlain()
    begin
        CheckBody(Report::"RX Rvw St PreInsert", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, true);
    end;

    [Test]
    procedure PreInsert_SelectionsForm()
    begin
        CheckBody(Report::"RX Rvw St PreInsert", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, true);
    end;

    [Test]
    procedure PreInsert_Rows()
    begin
        CheckRows(Report::"RX Rvw St PreInsert", 'Head 3|Line 2|Note 3');
    end;

    [Test]
    procedure PrintIfDetail_UsedPlain()
    begin
        CheckBody(Report::"RX Rvw St PrintIfDetail", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, false);
    end;

    [Test]
    procedure PrintIfDetail_SelectionsForm()
    begin
        CheckBody(Report::"RX Rvw St PrintIfDetail", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, false);
    end;

    [Test]
    procedure PrintIfDetail_Rows()
    begin
        CheckRows(Report::"RX Rvw St PrintIfDetail", 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure CalcFields_UsedPlain()
    begin
        CheckBody(Report::"RX Rvw St CalcFields", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, false);
    end;

    [Test]
    procedure CalcFields_SelectionsForm()
    begin
        CheckBody(Report::"RX Rvw St CalcFields", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, false);
    end;

    [Test]
    procedure CalcFields_Rows()
    begin
        CheckRows(Report::"RX Rvw St CalcFields", 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure PageOpen_UsedPlain()
    begin
        CheckBody(Report::"RX Rvw St PageOpen", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None, false);
    end;

    [Test]
    procedure PageOpen_SelectionsForm()
    begin
        CheckBody(Report::"RX Rvw St PageOpen", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection, false);
    end;

    [Test]
    procedure PageOpen_Rows()
    begin
        CheckRows(Report::"RX Rvw St PageOpen", 'Head 2|Line 2|Note 2');
    end;

    local procedure CheckBody(ReportId: Integer; Form: Enum "RX Rvw Form"; Temp: Enum "RX Rvw Temp"; Wrote: Boolean)
    var
        Row: Record "RX Rvw Row";
        TempBlob: Codeunit "Temp Blob";
        Got: Text;
        Want: Text;
    begin
        Want := 'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)';
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.SetTemp(ReportId, Temp.AsInteger());
        Lib.Save(ReportId, Form.AsInteger(), "RX Rvw Rec"::HeadFiltered.AsInteger(), TempBlob);
        Got := Lib.Body(TempBlob);
        Lib.Cleanup(ReportId);
        if (Lib.Colors(Got) <> Want) or not Got.TrimEnd().EndsWith('</html>') or (Row.Get(1000) <> Wrote) then
            Error('RX Rvw body: colors %1, want %2, ends with </html> %3, row 1000 %4, want %5', Lib.Colors(Got), Want, Got.TrimEnd().EndsWith('</html>'), Row.Get(1000), Wrote);
    end;

    // Two rows in each table, no stored selection, the dataset as Xml, then the number of DataItem elements per data item name.
    local procedure CheckRows(ReportId: Integer; Want: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Dataset: Text;
        Counts: Text;
        ItemName: Text;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        if not Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS) then
            Error('RX Rvw rows: SaveAs returned false');
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Dataset);
        foreach ItemName in 'Head,Line,Note'.Split(',') do begin
            if Counts <> '' then
                Counts += '|';
            Counts += ItemName + ' ' + Format(Dataset.Split(' name="' + ItemName + '"').Count() - 1);
        end;
        if Counts <> Want then
            Error('RX Rvw rows: %1, want %2', Counts, Want);
    end;
}
