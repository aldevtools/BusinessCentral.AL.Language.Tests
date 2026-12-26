// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: reports 97250 - 97256 of RxRvwFilledFixtures.al; tables, enums and codeunit RX Rvw Lib (96895) of RxRvwFixtures.al; Probe Observer
// Probe (al-runner issue 6924): the e-mail body after a save of a report whose columns state a filled AutoFormatExpression, or whose items are
//   temporary or not linked. Temporary items also assert that the database table keeps its rows. The body holds the static colors of the
//   layout in their order: replaced means rgba(1,2,3,1) came back as rgb(1, 2, 3) and rgba(7, 8, 9, 1.0) as rgb(7, 8, 9).
// BC versions: 27 - 29

codeunit 97251 "RX Rvw Filled Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    [Test]
    procedure Constant_Used_BodyReplaced()
    // CLAIM: columns with AutoFormatExpression filled by a text constant, with AutoFormatType 0, 1, 2, 10, 11 and without one: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF Constant", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Constant_SelectionsForm_BodyReplaced()
    // CLAIM: columns with AutoFormatExpression filled by a text constant, with AutoFormatType 0, 1, 2, 10, 11 and without one: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF Constant", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Constant_Rows()
    // CLAIM: columns with AutoFormatExpression filled by a text constant, with AutoFormatType 0, 1, 2, 10, 11 and without one: saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF Constant", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure Field_Used_BodyReplaced()
    // CLAIM: columns with AutoFormatExpression filled by a field of the own or the parent item (AutoFormatType 1 and 2): saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF Field", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Field_SelectionsForm_BodyReplaced()
    // CLAIM: columns with AutoFormatExpression filled by a field of the own or the parent item (AutoFormatType 1 and 2): saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF Field", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Field_Rows()
    // CLAIM: columns with AutoFormatExpression filled by a field of the own or the parent item (AutoFormatType 1 and 2): saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF Field", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure Function_Used_BodyReplaced()
    // CLAIM: columns with AutoFormatExpression filled by a procedure of the report (AutoFormatType 1 and 2): saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF Function", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Function_SelectionsForm_BodyReplaced()
    // CLAIM: columns with AutoFormatExpression filled by a procedure of the report (AutoFormatType 1 and 2): saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF Function", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Function_Rows()
    // CLAIM: columns with AutoFormatExpression filled by a procedure of the report (AutoFormatType 1 and 2): saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF Function", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure LinkTempView_Used_BodyReplaced()
    // CLAIM: a linked item with UseTemporary and a view; the top item inserts one temporary row per row: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF LinkTempView", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure LinkTempView_SelectionsForm_BodyReplaced()
    // CLAIM: a linked item with UseTemporary and a view; the top item inserts one temporary row per row: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF LinkTempView", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure LinkTempView_Rows()
    // CLAIM: a linked item with UseTemporary and a view; the top item inserts one temporary row per row: saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF LinkTempView", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure LinkTempView_TableKept()
    // CLAIM: a linked item with UseTemporary and a view; the top item inserts one temporary row per row: after a save in both forms, table RX Rvw Kid still holds its two seeded rows.
    begin
        CheckTable(Report::"RX Rvw FF LinkTempView", "RX Rvw Form"::UsedPlain);
        CheckTable(Report::"RX Rvw FF LinkTempView", "RX Rvw Form"::StatementRecord);
    end;

    [Test]
    procedure FreeTempView_Used_BodyReplaced()
    // CLAIM: an item with UseTemporary and a view and no DataItemLink; OnPreDataItem inserts one temporary row: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF FreeTempView", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeTempView_SelectionsForm_BodyReplaced()
    // CLAIM: an item with UseTemporary and a view and no DataItemLink; OnPreDataItem inserts one temporary row: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF FreeTempView", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeTempView_Rows()
    // CLAIM: an item with UseTemporary and a view and no DataItemLink; OnPreDataItem inserts one temporary row: saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF FreeTempView", 'Head,Free,Note', 'Head 2|Free 2|Note 2');
    end;

    [Test]
    procedure FreeTempView_TableKept()
    // CLAIM: an item with UseTemporary and a view and no DataItemLink; OnPreDataItem inserts one temporary row: after a save in both forms, table RX Rvw Kid still holds its two seeded rows.
    begin
        CheckTable(Report::"RX Rvw FF FreeTempView", "RX Rvw Form"::UsedPlain);
        CheckTable(Report::"RX Rvw FF FreeTempView", "RX Rvw Form"::StatementRecord);
    end;

    [Test]
    procedure FreeTempNoView_Used_BodyReplaced()
    // CLAIM: an item with UseTemporary, no view and no DataItemLink; nothing inserts a row: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF FreeTempNoView", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeTempNoView_SelectionsForm_BodyReplaced()
    // CLAIM: an item with UseTemporary, no view and no DataItemLink; nothing inserts a row: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF FreeTempNoView", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeTempNoView_Rows()
    // CLAIM: an item with UseTemporary, no view and no DataItemLink; nothing inserts a row: saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF FreeTempNoView", 'Head,Free,Note', 'Head 2|Free 0|Note 2');
    end;

    [Test]
    procedure FreeTempNoView_TableKept()
    // CLAIM: an item with UseTemporary, no view and no DataItemLink; nothing inserts a row: after a save in both forms, table RX Rvw Kid still holds its two seeded rows.
    begin
        CheckTable(Report::"RX Rvw FF FreeTempNoView", "RX Rvw Form"::UsedPlain);
        CheckTable(Report::"RX Rvw FF FreeTempNoView", "RX Rvw Form"::StatementRecord);
    end;

    [Test]
    procedure FreeBare_Used_BodyReplaced()
    // CLAIM: an item on a table with no property; it reads both rows for each row of the top item: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF FreeBare", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeBare_SelectionsForm_BodyReplaced()
    // CLAIM: an item on a table with no property; it reads both rows for each row of the top item: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        CheckBody(Report::"RX Rvw FF FreeBare", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeBare_Rows()
    // CLAIM: an item on a table with no property; it reads both rows for each row of the top item: saved as Xml, the dataset holds the asserted rows per data item.
    begin
        CheckRows(Report::"RX Rvw FF FreeBare", 'Head,Free,Note', 'Head 2|Free 4|Note 2');
    end;

    local procedure CheckTable(ReportId: Integer; Form: Enum "RX Rvw Form")
    var
        Observer: Codeunit "Probe Observer";
        Kid: Record "RX Rvw Kid";
        TempBlob: Codeunit "Temp Blob";
        Ids: Text;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.Save(ReportId, Form.AsInteger(), "RX Rvw Rec"::HeadFiltered.AsInteger(), TempBlob);
        Lib.Cleanup(ReportId);
        if Kid.FindSet() then
            repeat
                Ids += Format(Kid.Id) + '/' + Format(Kid.Ref) + ';';
            until Kid.Next() = 0;
        Observer.Observe('table', Ids);
        Observer.Expect('table', '1/1;2/2;');
        Observer.Verify();
    end;

    local procedure CheckBody(ReportId: Integer; Form: Enum "RX Rvw Form"; Temp: Enum "RX Rvw Temp"; Colors: Text)
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Got: Text;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.SetTemp(ReportId, Temp.AsInteger());
        Lib.Save(ReportId, Form.AsInteger(), "RX Rvw Rec"::HeadFiltered.AsInteger(), TempBlob);
        Got := Lib.Body(TempBlob);
        Lib.Cleanup(ReportId);
        Observer.Observe('colors', Lib.Colors(Got));
        Observer.Observe('ends with </html>', Format(Got.TrimEnd().EndsWith('</html>'), 0, 9));
        Observer.Expect('colors', Colors);
        Observer.Expect('ends with </html>', 'true');
        Observer.Verify();
    end;

    // Two rows in each table, no stored selection, the dataset as Xml, then the number of DataItem elements per data item name. The top item
    // has the attributes language and formatRegion before its name, so the count looks for the name attribute (no column has an item's name).
    local procedure CheckRows(ReportId: Integer; ItemNames: Text; Rows: Text)
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Dataset: Text;
        Counts: Text;
        ItemName: Text;
        Ok: Boolean;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Ok := Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Dataset);
        foreach ItemName in ItemNames.Split(',') do begin
            if Counts <> '' then
                Counts += '|';
            Counts += ItemName + ' ' + Format(Dataset.Split(' name="' + ItemName + '"').Count() - 1);
        end;
        Observer.Observe('answer', Format(Ok, 0, 9));
        Observer.Observe('rows', Counts);
        Observer.Expect('answer', 'true');
        Observer.Expect('rows', Rows);
        Observer.Verify();
    end;
}
