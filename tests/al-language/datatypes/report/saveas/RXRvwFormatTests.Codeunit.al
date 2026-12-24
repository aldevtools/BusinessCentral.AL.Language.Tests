// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: reports 80382 - 80392 of RxRvwFormatFixtures.al; tables, enums and codeunit RX Rvw Lib (96895) of RxRvwFixtures.al; Probe Observer
// Probe (al-runner issue 6924): the e-mail body of a Word layout report whose columns state a number format or whose items are temporary or not
//   linked, which the reports of RXRvwBodyTests.Codeunit.al do not state. One property per report:
//   - AutoFormatType 1 and 2 on a Decimal column, alone and with AutoFormatExpression (a variable, a field of the parent item, a field of the own
//     item, a procedure; all blank); DecimalPlaces;
//   - an item with UseTemporary, linked or not, with and without a row; an item with a view and no DataItemLink;
//   - one report with these together (SalesOrder).
//   Three tests per report, over 2 rows in each table:
//   - Used: Ok := Report.SaveAs(.., Html, ..), then Email Message.Create and GetBody;
//   - SelectionsForm: SetTempLayoutSelectedName(''), then Report.SaveAs(.., Html, .., RecordRef) as a statement, the RecordRef filtered to row 1;
//   - Rows: Ok := Report.SaveAs(.., Xml, ..) and the number of dataset rows per data item, so the body tests are known to run the items,
//     and the rows of RX Rvw Kid in the database after the save, so an item with UseTemporary is known to be temporary.
//   The body holds the static colors of the layout in their order: replaced means rgba(1,2,3,1) came back as rgb(1, 2, 3) and
//   rgba(7, 8, 9, 1.0) as rgb(7, 8, 9); rgba(4,5,6,0.5) stays.
// Results: every report renders the layout text with both opaque rgba colors replaced, in both forms, and the dataset rows are as asserted
//   (measured on a local BC 28.5 container). WordMergeDataItem writes the text once per row of the merge item (RX Rvw Shape Tests, corpus pull
//   request 2653). The check of the database rows after the save was added later and is predicted.
// Not measured: an AutoFormatExpression that is not blank; other AutoFormatType values; an item without a view, a link and UseTemporary; a table with
//   TableType = Temporary; DefaultRenderingLayout with these properties; a report extension; Pdf and Word output.
// BC versions: 27 - 29

codeunit 80393 "RX Rvw Format Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    [Test]
    procedure ColType_Used_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and no expression: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColType", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColType_SelectionsForm_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and no expression: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColType", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColType_Rows_Head2Line2Note2()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and no expression: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F ColType", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure ColTypeVar_Used_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a blank Code variable: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColTypeVar", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColTypeVar_SelectionsForm_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a blank Code variable: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColTypeVar", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColTypeVar_Rows_Head2Line2Note2()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a blank Code variable: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F ColTypeVar", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure ColTypeParent_Used_BodyReplaced()
    // CLAIM: Decimal columns of the linked item and of the Integer item state AutoFormatType = 1 and AutoFormatExpression with a blank field of the top item: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColTypeParent", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColTypeParent_SelectionsForm_BodyReplaced()
    // CLAIM: Decimal columns of the linked item and of the Integer item state AutoFormatType = 1 and AutoFormatExpression with a blank field of the top item: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColTypeParent", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColTypeParent_Rows_Head2Line2Note2()
    // CLAIM: Decimal columns of the linked item and of the Integer item state AutoFormatType = 1 and AutoFormatExpression with a blank field of the top item: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F ColTypeParent", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure ColTypeFunction_Used_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a procedure that returns blank: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColTypeFunction", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColTypeFunction_SelectionsForm_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a procedure that returns blank: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColTypeFunction", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColTypeFunction_Rows_Head2Line2Note2()
    // CLAIM: a Decimal column of the linked item states AutoFormatType = 1 and AutoFormatExpression with a procedure that returns blank: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F ColTypeFunction", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure ColUnitAmount_Used_BodyReplaced()
    // CLAIM: a Decimal column of the top item states AutoFormatType = 2 and AutoFormatExpression with a blank field of its own item: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColUnitAmount", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColUnitAmount_SelectionsForm_BodyReplaced()
    // CLAIM: a Decimal column of the top item states AutoFormatType = 2 and AutoFormatExpression with a blank field of its own item: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColUnitAmount", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColUnitAmount_Rows_Head2Line2Note2()
    // CLAIM: a Decimal column of the top item states AutoFormatType = 2 and AutoFormatExpression with a blank field of its own item: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F ColUnitAmount", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure ColDecimalPlaces_Used_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states DecimalPlaces = 0 : 5: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColDecimalPlaces", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColDecimalPlaces_SelectionsForm_BodyReplaced()
    // CLAIM: a Decimal column of the linked item states DecimalPlaces = 0 : 5: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F ColDecimalPlaces", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure ColDecimalPlaces_Rows_Head2Line2Note2()
    // CLAIM: a Decimal column of the linked item states DecimalPlaces = 0 : 5: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F ColDecimalPlaces", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure LineTemp_Used_BodyReplaced()
    // CLAIM: the linked item states UseTemporary and OnAfterGetRecord of the top item inserts one row: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F LineTemp", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure LineTemp_SelectionsForm_BodyReplaced()
    // CLAIM: the linked item states UseTemporary and OnAfterGetRecord of the top item inserts one row: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F LineTemp", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure LineTemp_Rows_Head2Line2Note2()
    // CLAIM: the linked item states UseTemporary and OnAfterGetRecord of the top item inserts one row: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F LineTemp", 'Head,Line,Note', 'Head 2|Line 2|Note 2');
    end;

    [Test]
    procedure LineTempNoRow_Used_BodyReplaced()
    // CLAIM: the linked item states UseTemporary and nothing inserts a row: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F LineTempNoRow", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure LineTempNoRow_SelectionsForm_BodyReplaced()
    // CLAIM: the linked item states UseTemporary and nothing inserts a row: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F LineTempNoRow", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure LineTempNoRow_Rows_Head2Line0Note2()
    // CLAIM: the linked item states UseTemporary and nothing inserts a row: saved as Xml, the dataset holds these rows per data item: Head 2, Line 0, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F LineTempNoRow", 'Head,Line,Note', 'Head 2|Line 0|Note 2');
    end;

    [Test]
    procedure FreeView_Used_BodyReplaced()
    // CLAIM: an item on a table of the app states a view and no DataItemLink: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F FreeView", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeView_SelectionsForm_BodyReplaced()
    // CLAIM: an item on a table of the app states a view and no DataItemLink: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F FreeView", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeView_Rows_Head2Free4Note2()
    // CLAIM: an item on a table of the app states a view and no DataItemLink: saved as Xml, the dataset holds these rows per data item: Head 2, Free 4, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F FreeView", 'Head,Free,Note', 'Head 2|Free 4|Note 2');
    end;

    [Test]
    procedure FreeTemp_Used_BodyReplaced()
    // CLAIM: an item on a table of the app states a view, UseTemporary and no DataItemLink, and its OnPreDataItem inserts one row: saved as Html with the answer used, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F FreeTemp", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeTemp_SelectionsForm_BodyReplaced()
    // CLAIM: an item on a table of the app states a view, UseTemporary and no DataItemLink, and its OnPreDataItem inserts one row: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F FreeTemp", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure FreeTemp_Rows_Head2Free2Note2()
    // CLAIM: an item on a table of the app states a view, UseTemporary and no DataItemLink, and its OnPreDataItem inserts one row: saved as Xml, the dataset holds these rows per data item: Head 2, Free 2, Note 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F FreeTemp", 'Head,Free,Note', 'Head 2|Free 2|Note 2');
    end;

    [Test]
    procedure SalesOrder_Used_BodyReplacedTwice()
    // CLAIM: seven items with the properties of a sales order together: saved as Html with the answer used, the e-mail body holds the layout text once per row of the merge item, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F SalesOrder", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)|rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure SalesOrder_SelectionsForm_BodyReplaced()
    // CLAIM: seven items with the properties of a sales order together: saved as Html as a statement with a filtered RecordRef after an empty temporary layout selection, the e-mail body holds the layout text once, with both opaque rgba colors replaced.
    begin
        Initialize();
        CheckBody(Report::"RX Rvw F SalesOrder", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure SalesOrder_Rows_Head2Line2Work2Vat0Free2Letter2Totals2()
    // CLAIM: seven items with the properties of a sales order together: saved as Xml, the dataset holds these rows per data item: Head 2, Line 2, Work 2, Vat 0, Free 2, Letter 2, Totals 2; the 2 rows of RX Rvw Kid in the database stay as they were.
    begin
        Initialize();
        CheckRows(Report::"RX Rvw F SalesOrder", 'Head,Line,Work,Vat,Free,Letter,Totals', 'Head 2|Line 2|Work 2|Vat 0|Free 2|Letter 2|Totals 2');
    end;

    local procedure Initialize()
    var
        Row: Record "RX Rvw Row";
        Kid: Record "RX Rvw Kid";
    begin
        Row.DeleteAll();
        Kid.DeleteAll();
    end;

    // Two rows in each table, no stored selection, the save in the form, then the colors of the e-mail body in their order.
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
    // Then the rows of RX Rvw Kid in the database: a report that empties and fills an item with UseTemporary must leave them alone.
    local procedure CheckRows(ReportId: Integer; ItemNames: Text; Rows: Text)
    var
        Kid: Record "RX Rvw Kid";
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Dataset: Text;
        Counts: Text;
        ItemName: Text;
        Kids: Text;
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
        if Kid.FindSet() then
            repeat
                if Kids <> '' then
                    Kids += '|';
                Kids += Format(Kid.Id) + ' ' + Kid.Txt;
            until Kid.Next() = 0;
        Observer.Observe('answer', Format(Ok, 0, 9));
        Observer.Observe('rows', Counts);
        Observer.Observe('database rows', Kids);
        Observer.Expect('answer', 'true');
        Observer.Expect('rows', Rows);
        Observer.Expect('database rows', '1 RXRVWKID1|2 RXRVWKID2');
        Observer.Verify();
    end;
}
