// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); objects of PColErrorObjects.al.
// Probe: observed values (al-runner issue 12675); every literal asserted below is what a BC 28.5 container produced.
// Facts, Report.SaveAs with ReportFormat::Xml, column of a parent data item whose source is an expression:
// - The value, or the error, is that of the moment the element is written. A source that would fail earlier and no longer
//   fails then gives its value; one that only fails then raises.
// - Every error measured here has the code ReportSourceExpression and the text "The SourceExpr for report control
//   '<column>' is not valid. The following error occurred: <error of the expression>", with a child record, without one,
//   and in a data item without child data items. On BC 27 an operator error of the source itself (div, mod, /, overflow)
//   is expected to leave unwrapped, with the code AL:DivideByZero or AL:Overflow, as ColumnSourceErrorsMore.al and
//   ColumnSourceErrorsRaise.al measured for other shapes. Not measured for these shapes on BC 27.
// - The columns are evaluated in declared order: a function column changes what the later columns of the row read.
// - XmlNodeList.Get and Evaluate used as a value give false, and a field of a record that was not found is blank.
// Not measured: RDL, Word, PDF, Excel and HTML output, report extensions. Nested data items are in PColNestTests.al.
// BC versions: 27-29

codeunit 94179 "PColE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "PColE State";

    [Test]
    procedure K01IntegerDivByZeroSetByChild()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 1, 3, 'cDiv');
    end;

    [Test]
    procedure K02ModByZero()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 2, 3, 'cMod');
    end;

    [Test]
    procedure K03DecimalDivideByZero()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 3, 3, 'cDec');
    end;

    [Test]
    procedure K04DurationByDurationZero()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 4, 3, 'cDurD');
    end;

    [Test]
    procedure K05DurationByIntegerZero()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 5, 3, 'cDurI');
    end;

    [Test]
    procedure K06ArrayIndex()
    begin
        CheckError(Report::"PColE Kinds", 6, 3, 'cArr', 'Index out of bounds.');
    end;

    [Test]
    procedure K07JsonArrayPastItsEnd()
    begin
        CheckError(Report::"PColE Kinds", 7, 3, 'cJson', 'Index out of bounds.');
    end;

    [Test]
    procedure K08MediaSetItemZero()
    begin
        CheckError(Report::"PColE Kinds", 8, 3, 'cMedia', 'The parameter index must have a value greater than zero.');
    end;

    [Test]
    procedure K09XmlNodeListGetPastItsEndIsFalse()
    begin
        CheckValue(Report::"PColE Kinds", 9, 3, 'cXml', 'False');
    end;

    [Test]
    procedure K10ListGetPastItsEnd()
    begin
        CheckError(Report::"PColE Kinds", 10, 3, 'cList', 'An invalid argument was passed to a ''List'' data type method.');
    end;

    [Test]
    procedure K11EvaluateThatFailsIsFalse()
    begin
        CheckValue(Report::"PColE Kinds", 11, 3, 'cEval', 'False');
    end;

    [Test]
    procedure K12CalcDateWithInvalidFormula()
    begin
        CheckError(Report::"PColE Kinds", 12, 3, 'cCalcDate',
            'The date formula ''ZZZ'' should include a time unit.\\Time units can be: D,WD,W,M,Q, or Y.\C, meaning current time unit based on date, can be specified as a prefix to the time unit.');
    end;

    [Test]
    procedure K13JsonValueConversion()
    begin
        CheckError(Report::"PColE Kinds", 13, 3, 'cJsonVal',
            'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.');
    end;

    [Test]
    procedure K14IntegerOverflow()
    begin
#if BC28PLUS
        CheckError(Report::"PColE Kinds", 14, 3, 'cOver', 'Arithmetic operation resulted in an overflow.');
#else
        CheckUnwrapped(Report::"PColE Kinds", 14, 3, 'Arithmetic operation resulted in an overflow.', 'AL:Overflow');
#endif
    end;

    [Test]
    procedure K15FieldOfARecordNotFoundIsBlank()
    begin
        CheckValue(Report::"PColE Kinds", 15, 3, 'cRow', '');
    end;

    [Test]
    procedure K16FieldRefUnknownField()
    begin
        CheckError(Report::"PColE Kinds", 16, 3, 'cFref',
            'The supplied field number ''999'' cannot be found in the ''PColE Row'' table.');
    end;

    [Test]
    procedure K17CopyStrPositionZero()
    begin
        CheckError(Report::"PColE Kinds", 17, 3, 'cCopy',
            'The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2048.');
    end;

    [Test]
    procedure K18SelectStrIndexPastItsEnd()
    begin
        CheckError(Report::"PColE Kinds", 18, 3, 'cSel', 'The SELECTSTR comma-string a,b does not contain a value for index 9.');
    end;

    [Test]
    procedure A01ErrorFromTheParentTriggerWithAChildRecord()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 1, 1, 'cDiv');
    end;

    [Test]
    procedure A02ErrorWithoutAChildRecord()
    begin
        CheckDivisionByZero(Report::"PColE Kinds", 1, 2, 'cDiv');
    end;

    [Test]
    procedure A03ErrorInADataItemWithoutChildren()
    begin
        CheckDivisionByZero(Report::"PColE Flat", 1, 1, 'cDiv');
    end;

    [Test]
    procedure R01ChildRecordRepairsTheOperands()
    begin
        CheckValue(Report::"PColE Repair", 1, 1, 'cArr', 'one');
        CheckValue(Report::"PColE Repair", 1, 1, 'cDiv', '5');
    end;

    [Test]
    procedure R02ChildOnPreDataItemRepairsTheOperands()
    begin
        CheckValue(Report::"PColE Repair", 2, 1, 'cArr', 'one');
        CheckValue(Report::"PColE Repair", 2, 1, 'cDiv', '5');
    end;

    [Test]
    procedure R03ChildOnPreDataItemRepairsAndFindsNothing()
    begin
        CheckValue(Report::"PColE Repair", 3, 1, 'cArr', 'one');
        CheckValue(Report::"PColE Repair", 3, 1, 'cDiv', '5');
    end;

    [Test]
    procedure R06ChildAddsTheJsonElement()
    begin
        CheckValue(Report::"PColE Repair", 6, 1, 'cJson', 'j1');
    end;

    [Test]
    procedure R07FirstDeclaredColumnReportsItsError()
    begin
        CheckError(Report::"PColE Repair", 7, 1, 'cArr', 'Index out of bounds.');
    end;

    [Test]
    procedure S04EarlierFunctionColumnRepairsTheOperands()
    begin
        CheckValue(Report::"PColE Order", 4, 1, 'cDiv', '5');
        CheckValue(Report::"PColE Order", 4, 1, 'cArr', 'one');
    end;

    [Test]
    procedure S05EarlierFunctionColumnMakesTheDivisorZero()
    begin
        CheckDivisionByZero(Report::"PColE Order", 5, 1, 'cDiv');
    end;

    [Test]
    procedure S08EarlierFunctionColumnMakesTheIndexInvalid()
    begin
        CheckError(Report::"PColE Order", 8, 1, 'cArr', 'Index out of bounds.');
    end;

    local procedure CheckError(ReportId: Integer; Kind: Integer; Place: Integer; Column: Text; Reason: Text)
    begin
        State.Start(Kind, Place);
        Commit();
        ClearLastError();
        asserterror SaveReport(ReportId);
        Assert.AreEqual(
            'The SourceExpr for report control ''' + Column + ''' is not valid. The following error occurred: ' + Reason,
            GetLastErrorText(), 'error');
        Assert.AreEqual('ReportSourceExpression', GetLastErrorCode(), 'error code');
    end;

    // BC 27 leaves an operator error of the source unwrapped (ColumnSourceErrorsMore.al, Inline_DivZero_Try).
    local procedure CheckDivisionByZero(ReportId: Integer; Kind: Integer; Place: Integer; Column: Text)
    begin
#if BC28PLUS
        CheckError(ReportId, Kind, Place, Column, 'Attempted to divide by zero.');
#else
        CheckUnwrapped(ReportId, Kind, Place, 'Attempted to divide by zero.', 'AL:DivideByZero');
#endif
    end;

#if not BC28PLUS
    local procedure CheckUnwrapped(ReportId: Integer; Kind: Integer; Place: Integer; Reason: Text; Code: Text)
    begin
        State.Start(Kind, Place);
        Commit();
        ClearLastError();
        asserterror SaveReport(ReportId);
        Assert.AreEqual(Reason, GetLastErrorText(), 'error');
        Assert.AreEqual(Code, GetLastErrorCode(), 'error code');
    end;

#endif
    local procedure CheckValue(ReportId: Integer; Kind: Integer; Place: Integer; Column: Text; Expected: Text)
    begin
        State.Start(Kind, Place);
        Commit();
        Assert.AreEqual(Expected, ColumnValue(SaveReport(ReportId), Column), Column);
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
