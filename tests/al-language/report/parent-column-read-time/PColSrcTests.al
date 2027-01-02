// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); objects of PColSrcObjects.al.
// Probe: observed values (al-runner issue 12675); every literal asserted below is what a BC 28.5 container produced.
// Facts, Report.SaveAs with ReportFormat::Xml, parent data item column whose source is "1 + Fn()" or "P.Method()" (a
// procedure of the table of the data item), with the procedure raising only when the element is written:
// - Error, TestField, FieldError, Get of a missing row and Modify of a stale row raise with the code ReportSourceExpression
//   and the text "The SourceExpr for report control '<column>' is not valid. The following error occurred: <error>".
// - Insert of a row that exists: SaveAs raises nothing and writes the values; the insert raises DB:RecordExists, not
//   wrapped, at the next database read.
// - The answers are the same when the parent trigger makes the source fail (with a child record, without one, and without
//   a child data item) and when the child's OnAfterGetRecord does.
// Not measured: RDL, Word, PDF, Excel and HTML output, report extensions.
// BC versions: 27-29

codeunit 94194 "PColS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "PColS State";

    [Test]
    procedure ErrorInOnePlusFnSetByParent()
    begin
        CheckError(Report::"PColS Src", 1, 1, 1, 'cPlus', ErrorText());
    end;

    [Test]
    procedure ErrorInOnePlusFnNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 1, 1, 2, 'cPlus', ErrorText());
    end;

    [Test]
    procedure ErrorInOnePlusFnNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 1, 1, 1, 'cPlus', ErrorText());
    end;

    [Test]
    procedure ErrorInOnePlusFnSetByChild()
    begin
        CheckError(Report::"PColS Src", 1, 1, 3, 'cPlus', ErrorText());
    end;

    [Test]
    procedure TestFieldInOnePlusFnSetByParent()
    begin
        CheckError(Report::"PColS Src", 2, 1, 1, 'cPlus', TestFieldText());
    end;

    [Test]
    procedure TestFieldInOnePlusFnNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 2, 1, 2, 'cPlus', TestFieldText());
    end;

    [Test]
    procedure TestFieldInOnePlusFnNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 2, 1, 1, 'cPlus', TestFieldText());
    end;

    [Test]
    procedure TestFieldInOnePlusFnSetByChild()
    begin
        CheckError(Report::"PColS Src", 2, 1, 3, 'cPlus', TestFieldText());
    end;

    [Test]
    procedure FieldErrorInOnePlusFnSetByParent()
    begin
        CheckError(Report::"PColS Src", 3, 1, 1, 'cPlus', FieldErrorText());
    end;

    [Test]
    procedure FieldErrorInOnePlusFnNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 3, 1, 2, 'cPlus', FieldErrorText());
    end;

    [Test]
    procedure FieldErrorInOnePlusFnNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 3, 1, 1, 'cPlus', FieldErrorText());
    end;

    [Test]
    procedure FieldErrorInOnePlusFnSetByChild()
    begin
        CheckError(Report::"PColS Src", 3, 1, 3, 'cPlus', FieldErrorText());
    end;

    [Test]
    procedure MissingRowInOnePlusFnSetByParent()
    begin
        CheckError(Report::"PColS Src", 4, 1, 1, 'cPlus', MissingRowText());
    end;

    [Test]
    procedure MissingRowInOnePlusFnNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 4, 1, 2, 'cPlus', MissingRowText());
    end;

    [Test]
    procedure MissingRowInOnePlusFnNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 4, 1, 1, 'cPlus', MissingRowText());
    end;

    [Test]
    procedure MissingRowInOnePlusFnSetByChild()
    begin
        CheckError(Report::"PColS Src", 4, 1, 3, 'cPlus', MissingRowText());
    end;

    [Test]
    procedure StaleModifyInOnePlusFnSetByParent()
    begin
        CheckError(Report::"PColS Src", 5, 1, 1, 'cPlus', StaleModifyText());
    end;

    [Test]
    procedure StaleModifyInOnePlusFnNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 5, 1, 2, 'cPlus', StaleModifyText());
    end;

    [Test]
    procedure StaleModifyInOnePlusFnNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 5, 1, 1, 'cPlus', StaleModifyText());
    end;

    [Test]
    procedure StaleModifyInOnePlusFnSetByChild()
    begin
        CheckError(Report::"PColS Src", 5, 1, 3, 'cPlus', StaleModifyText());
    end;

    [Test]
    procedure DuplicateInsertInOnePlusFnSetByParent()
    begin
        CheckDuplicateInsert(Report::"PColS Src", 1, 1);
    end;

    [Test]
    procedure DuplicateInsertInOnePlusFnNoChildRecord()
    begin
        CheckDuplicateInsert(Report::"PColS Src", 1, 2);
    end;

    [Test]
    procedure DuplicateInsertInOnePlusFnNoChildDataItem()
    begin
        CheckDuplicateInsert(Report::"PColS Src Flat", 1, 1);
    end;

    [Test]
    procedure DuplicateInsertInOnePlusFnSetByChild()
    begin
        CheckDuplicateInsert(Report::"PColS Src", 1, 3);
    end;

    [Test]
    procedure ErrorInRecordMethodSetByParent()
    begin
        CheckError(Report::"PColS Src", 1, 2, 1, 'cMeth', ErrorText());
    end;

    [Test]
    procedure ErrorInRecordMethodNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 1, 2, 2, 'cMeth', ErrorText());
    end;

    [Test]
    procedure ErrorInRecordMethodNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 1, 2, 1, 'cMeth', ErrorText());
    end;

    [Test]
    procedure ErrorInRecordMethodSetByChild()
    begin
        CheckError(Report::"PColS Src", 1, 2, 3, 'cMeth', ErrorText());
    end;

    [Test]
    procedure TestFieldInRecordMethodSetByParent()
    begin
        CheckError(Report::"PColS Src", 2, 2, 1, 'cMeth', TestFieldText());
    end;

    [Test]
    procedure TestFieldInRecordMethodNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 2, 2, 2, 'cMeth', TestFieldText());
    end;

    [Test]
    procedure TestFieldInRecordMethodNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 2, 2, 1, 'cMeth', TestFieldText());
    end;

    [Test]
    procedure TestFieldInRecordMethodSetByChild()
    begin
        CheckError(Report::"PColS Src", 2, 2, 3, 'cMeth', TestFieldText());
    end;

    [Test]
    procedure FieldErrorInRecordMethodSetByParent()
    begin
        CheckError(Report::"PColS Src", 3, 2, 1, 'cMeth', FieldErrorText());
    end;

    [Test]
    procedure FieldErrorInRecordMethodNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 3, 2, 2, 'cMeth', FieldErrorText());
    end;

    [Test]
    procedure FieldErrorInRecordMethodNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 3, 2, 1, 'cMeth', FieldErrorText());
    end;

    [Test]
    procedure FieldErrorInRecordMethodSetByChild()
    begin
        CheckError(Report::"PColS Src", 3, 2, 3, 'cMeth', FieldErrorText());
    end;

    [Test]
    procedure MissingRowInRecordMethodSetByParent()
    begin
        CheckError(Report::"PColS Src", 4, 2, 1, 'cMeth', MissingRowText());
    end;

    [Test]
    procedure MissingRowInRecordMethodNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 4, 2, 2, 'cMeth', MissingRowText());
    end;

    [Test]
    procedure MissingRowInRecordMethodNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 4, 2, 1, 'cMeth', MissingRowText());
    end;

    [Test]
    procedure MissingRowInRecordMethodSetByChild()
    begin
        CheckError(Report::"PColS Src", 4, 2, 3, 'cMeth', MissingRowText());
    end;

    [Test]
    procedure StaleModifyInRecordMethodSetByParent()
    begin
        CheckError(Report::"PColS Src", 5, 2, 1, 'cMeth', StaleModifyText());
    end;

    [Test]
    procedure StaleModifyInRecordMethodNoChildRecord()
    begin
        CheckError(Report::"PColS Src", 5, 2, 2, 'cMeth', StaleModifyText());
    end;

    [Test]
    procedure StaleModifyInRecordMethodNoChildDataItem()
    begin
        CheckError(Report::"PColS Src Flat", 5, 2, 1, 'cMeth', StaleModifyText());
    end;

    [Test]
    procedure StaleModifyInRecordMethodSetByChild()
    begin
        CheckError(Report::"PColS Src", 5, 2, 3, 'cMeth', StaleModifyText());
    end;

    [Test]
    procedure DuplicateInsertInRecordMethodSetByParent()
    begin
        CheckDuplicateInsert(Report::"PColS Src", 2, 1);
    end;

    [Test]
    procedure DuplicateInsertInRecordMethodNoChildRecord()
    begin
        CheckDuplicateInsert(Report::"PColS Src", 2, 2);
    end;

    [Test]
    procedure DuplicateInsertInRecordMethodNoChildDataItem()
    begin
        CheckDuplicateInsert(Report::"PColS Src Flat", 2, 1);
    end;

    [Test]
    procedure DuplicateInsertInRecordMethodSetByChild()
    begin
        CheckDuplicateInsert(Report::"PColS Src", 2, 3);
    end;

    local procedure ErrorText(): Text
    begin
        exit('boom 7');
    end;

    local procedure TestFieldText(): Text
    begin
        exit('N must be equal to ''99''  in PColS Row: PK=A. Current value is ''1''.');
    end;

    local procedure FieldErrorText(): Text
    begin
        exit('N must not be 1 in PColS Row PK=''A''.');
    end;

    local procedure MissingRowText(): Text
    begin
        exit('The PColS Row does not exist. Identification fields and values: PK=''NONE''');
    end;

    local procedure StaleModifyText(): Text
    begin
        exit('The changes to the PColS Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    local procedure Prepare(Kind: Integer; Form: Integer; Place: Integer)
    var
        Row: Record "PColS Row";
    begin
        Row.DeleteAll();
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
        State.Start(Kind, Form, Place);
        Commit();
        ClearLastError();
    end;

    local procedure CheckError(ReportId: Integer; Kind: Integer; Form: Integer; Place: Integer; Column: Text; Reason: Text)
    begin
        Prepare(Kind, Form, Place);
        asserterror SaveReport(ReportId);
        Assert.AreEqual(
            'The SourceExpr for report control ''' + Column + ''' is not valid. The following error occurred: ' + Reason,
            GetLastErrorText(), 'error');
        Assert.AreEqual('ReportSourceExpression', GetLastErrorCode(), 'error code');
    end;

    local procedure CheckDuplicateInsert(ReportId: Integer; Form: Integer; Place: Integer)
    var
        Row: Record "PColS Row";
        Data: Text;
        Count: Integer;
    begin
        Prepare(6, Form, Place);
        Data := SaveReport(ReportId);
        asserterror Count := Row.Count();
        Assert.AreEqual('The record in table PColS Row already exists. Identification fields and values: PK=''A''',
            GetLastErrorText(), 'error at the next read');
        Assert.AreEqual('DB:RecordExists', GetLastErrorCode(), 'error code');
        Assert.AreEqual('2', ColumnValue(Data, 'cPlus'), 'cPlus');
        Assert.AreEqual('2', ColumnValue(Data, 'cMeth'), 'cMeth');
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
