// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); objects of PColNestObjects.al.
// Probe: observed values (al-runner issue 12675); every literal asserted below is what a BC 28.5 container produced.
// Facts, Report.SaveAs with ReportFormat::Xml, column of a data item C that is nested under another one:
// - The value, or the error, is that of the moment C's element is written. C's source that is valid after C's
//   OnAfterGetRecord and made invalid by the grandchild (its OnAfterGetRecord, or its OnPreDataItem with no record)
//   raises; one that C's trigger makes invalid and the grandchild repairs gives its value.
// - The same for a column two levels above the trigger that spoils it.
// - The error has the code ReportSourceExpression and the text "The SourceExpr for report control '<column>' is not valid.
//   The following error occurred: <error>".
// - On BC 27 an operator error of the source itself (div, mod) is expected to leave unwrapped, with the code
//   AL:DivideByZero, as ColumnSourceErrorsMore.al measured for a column of a top-level data item. Not measured for these
//   shapes on BC 27.
// Not measured: RDL, Word, PDF, Excel and HTML output, report extensions.
// BC versions: 27-29

codeunit 94196 "PColN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "PColN State";

    [Test]
    procedure DivSpoiledByGrandchildRecord()
    begin
        CheckDivisionByZero(Report::"PColN Deep", 1, 1, 'cDiv');
    end;

    [Test]
    procedure DivSpoiledByGrandchildWithoutRecords()
    begin
        CheckDivisionByZero(Report::"PColN Deep", 1, 2, 'cDiv');
    end;

    [Test]
    procedure DivRepairedByGrandchild()
    begin
        CheckValue(1, 3, 'cDiv', '5');
    end;

    [Test]
    procedure DivSpoiledByChildWithGrandchild()
    begin
        CheckDivisionByZero(Report::"PColN Deep", 1, 4, 'cDiv');
    end;

    [Test]
    procedure DivInNestedItemWithoutChildren()
    begin
        CheckDivisionByZero(Report::"PColN Leaf", 1, 4, 'cDiv');
    end;

    [Test]
    procedure ModSpoiledByGrandchildRecord()
    begin
        CheckDivisionByZero(Report::"PColN Deep", 2, 1, 'cMod');
    end;

    [Test]
    procedure ModSpoiledByGrandchildWithoutRecords()
    begin
        CheckDivisionByZero(Report::"PColN Deep", 2, 2, 'cMod');
    end;

    [Test]
    procedure ModRepairedByGrandchild()
    begin
        CheckValue(2, 3, 'cMod', '1');
    end;

    [Test]
    procedure ModSpoiledByChildWithGrandchild()
    begin
        CheckDivisionByZero(Report::"PColN Deep", 2, 4, 'cMod');
    end;

    [Test]
    procedure ModInNestedItemWithoutChildren()
    begin
        CheckDivisionByZero(Report::"PColN Leaf", 2, 4, 'cMod');
    end;

    [Test]
    procedure ArrayIndexSpoiledByGrandchildRecord()
    begin
        CheckError(Report::"PColN Deep", 3, 1, 'cArr', 'Index out of bounds.');
    end;

    [Test]
    procedure ArrayIndexSpoiledByGrandchildWithoutRecords()
    begin
        CheckError(Report::"PColN Deep", 3, 2, 'cArr', 'Index out of bounds.');
    end;

    [Test]
    procedure ArrayIndexRepairedByGrandchild()
    begin
        CheckValue(3, 3, 'cArr', 'one');
    end;

    [Test]
    procedure ArrayIndexSpoiledByChildWithGrandchild()
    begin
        CheckError(Report::"PColN Deep", 3, 4, 'cArr', 'Index out of bounds.');
    end;

    [Test]
    procedure ArrayIndexInNestedItemWithoutChildren()
    begin
        CheckError(Report::"PColN Leaf", 3, 4, 'cArr', 'Index out of bounds.');
    end;

    [Test]
    procedure ListGetSpoiledByGrandchildRecord()
    begin
        CheckError(Report::"PColN Deep", 4, 1, 'cList', ListText());
    end;

    [Test]
    procedure ListGetSpoiledByGrandchildWithoutRecords()
    begin
        CheckError(Report::"PColN Deep", 4, 2, 'cList', ListText());
    end;

    [Test]
    procedure ListGetRepairedByGrandchild()
    begin
        CheckValue(4, 3, 'cList', 'l1');
    end;

    [Test]
    procedure ListGetSpoiledByChildWithGrandchild()
    begin
        CheckError(Report::"PColN Deep", 4, 4, 'cList', ListText());
    end;

    [Test]
    procedure ListGetInNestedItemWithoutChildren()
    begin
        CheckError(Report::"PColN Leaf", 4, 4, 'cList', ListText());
    end;

    [Test]
    procedure FunctionSpoiledByGrandchildRecord()
    begin
        CheckError(Report::"PColN Deep", 5, 1, 'cFn', 'boom 7');
    end;

    [Test]
    procedure FunctionSpoiledByGrandchildWithoutRecords()
    begin
        CheckError(Report::"PColN Deep", 5, 2, 'cFn', 'boom 7');
    end;

    [Test]
    procedure FunctionRepairedByGrandchild()
    begin
        CheckValue(5, 3, 'cFn', '1');
    end;

    [Test]
    procedure FunctionSpoiledByChildWithGrandchild()
    begin
        CheckError(Report::"PColN Deep", 5, 4, 'cFn', 'boom 7');
    end;

    [Test]
    procedure FunctionInNestedItemWithoutChildren()
    begin
        CheckError(Report::"PColN Leaf", 5, 4, 'cFn', 'boom 7');
    end;

    [Test]
    procedure OnePlusFnSpoiledByGrandchildRecord()
    begin
        CheckError(Report::"PColN Deep", 6, 1, 'cPlus', 'boom 7');
    end;

    [Test]
    procedure OnePlusFnSpoiledByGrandchildWithoutRecords()
    begin
        CheckError(Report::"PColN Deep", 6, 2, 'cPlus', 'boom 7');
    end;

    [Test]
    procedure OnePlusFnRepairedByGrandchild()
    begin
        CheckValue(6, 3, 'cPlus', '3');
    end;

    [Test]
    procedure OnePlusFnSpoiledByChildWithGrandchild()
    begin
        CheckError(Report::"PColN Deep", 6, 4, 'cPlus', 'boom 7');
    end;

    [Test]
    procedure OnePlusFnInNestedItemWithoutChildren()
    begin
        CheckError(Report::"PColN Leaf", 6, 4, 'cPlus', 'boom 7');
    end;

    [Test]
    procedure RecordMethodSpoiledByGrandchildRecord()
    begin
        CheckError(Report::"PColN Deep", 7, 1, 'cMeth', 'boom 7');
    end;

    [Test]
    procedure RecordMethodSpoiledByGrandchildWithoutRecords()
    begin
        CheckError(Report::"PColN Deep", 7, 2, 'cMeth', 'boom 7');
    end;

    [Test]
    procedure RecordMethodRepairedByGrandchild()
    begin
        CheckValue(7, 3, 'cMeth', '2');
    end;

    [Test]
    procedure RecordMethodSpoiledByChildWithGrandchild()
    begin
        CheckError(Report::"PColN Deep", 7, 4, 'cMeth', 'boom 7');
    end;

    [Test]
    procedure RecordMethodInNestedItemWithoutChildren()
    begin
        CheckError(Report::"PColN Leaf", 7, 4, 'cMeth', 'boom 7');
    end;

    [Test]
    procedure ColumnTwoLevelsUpSpoiledByGrandchild()
    begin
        CheckDivisionByZero(Report::"PColN Two Up", 1, 1, 'cDiv');
    end;

    local procedure ListText(): Text
    begin
        exit('An invalid argument was passed to a ''List'' data type method.');
    end;

    local procedure Prepare(Kind: Integer; Place: Integer)
    var
        Row: Record "PColN Row";
    begin
        Row.DeleteAll();
        Row.PK := 'A';
        Row.Insert();
        State.Start(Kind, Place);
        Commit();
        ClearLastError();
    end;

    local procedure Wrapped(Column: Text; Reason: Text): Text
    begin
        exit('The SourceExpr for report control ''' + Column + ''' is not valid. The following error occurred: ' + Reason);
    end;

    local procedure CheckError(ReportId: Integer; Kind: Integer; Place: Integer; Column: Text; Reason: Text)
    begin
        Prepare(Kind, Place);
        asserterror SaveReport(ReportId);
        Assert.AreEqual(Wrapped(Column, Reason), GetLastErrorText(), 'error');
        Assert.AreEqual('ReportSourceExpression', GetLastErrorCode(), 'error code');
    end;

    local procedure CheckDivisionByZero(ReportId: Integer; Kind: Integer; Place: Integer; Column: Text)
    begin
#if BC28PLUS
        CheckError(ReportId, Kind, Place, Column, 'Attempted to divide by zero.');
#else
        Prepare(Kind, Place);
        asserterror SaveReport(ReportId);
        Assert.AreEqual('Attempted to divide by zero.', GetLastErrorText(), Column);
        Assert.AreEqual('AL:DivideByZero', GetLastErrorCode(), 'error code');
#endif
    end;

    local procedure CheckValue(Kind: Integer; Place: Integer; Column: Text; Expected: Text)
    begin
        Prepare(Kind, Place);
        Assert.AreEqual(Expected, ColumnValue(SaveReport(Report::"PColN Deep"), Column), Column);
    end;

    local procedure SaveReport(ReportId: Integer) Data: Text
    var
        Output: Record "PColE Row" temporary;
        OutS: OutStream;
        InS: InStream;
        Line: Text;
    begin
        Output.B.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        Output.B.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Data += Line;
        end;
    end;

    local procedure ColumnValue(Data: Text; Column: Text): Text
    var
        Tag: Text;
        Rest: Text;
        Position: Integer;
    begin
        Tag := '<Column name="' + Column + '"';
        Position := StrPos(Data, Tag);
        if Position = 0 then
            exit('<absent>');
        Rest := CopyStr(Data, Position + StrLen(Tag));
        if (CopyStr(Rest, 1, 2) = ' /') or (CopyStr(Rest, 1, 1) = '/') then
            exit('');
        Rest := CopyStr(Rest, 1, StrPos(Rest, '</Column>') - 1);
        exit(CopyStr(Rest, StrPos(Rest, '>') + 1));
    end;
}
