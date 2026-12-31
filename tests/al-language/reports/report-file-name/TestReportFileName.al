// What a report run passes to the file name events: "Reporting Triggers".GetFilename and its forward
// ReportManagement.OnGetFilename (Caption, Filename, FileExtension, ReportRecordRef), for Run, a report
// variable and Execute. Measured on BC 28.5, BC on Linux.
// The two tests on characters in a caption or name depend on the invalid file name characters of the server
// operating system; they are measured on Linux only.
// Not measured: BC 27 and 29; Windows; Success; RunModal with a record; a temporary record passed to Run;
// a translated caption; SaveAs.
codeunit 59471 "Test Report File Name"
{
    Subtype = Test;

    var
        Sub: Codeunit "LT RptFn Sub";
        Assert: Codeunit Assert;

    [Test]
    procedure NoCaption_NameAndPdf_NoRecord()
    begin
        Start();
        Report.Run(Report::"LT RptFn Plain", false, false);
        Check(Values('LT RptFn Plain', 'LT RptFn Plain.pdf', '0'));
    end;

    [Test]
    procedure Caption_CaptionAndPdf_NoRecord()
    begin
        Start();
        Report.Run(Report::"LT RptFn Captioned", false, false);
        Check(Values('Own Caption', 'Own Caption.pdf', '0'));
    end;

    [Test]
    procedure WordLayout_StillPdf()
    begin
        Start();
        Report.Run(Report::"LT RptFn Word", false, false);
        Check(Values('Own Word Caption', 'Own Word Caption.pdf', '0'));
    end;

    [Test]
    procedure CaptionWithInvalidChars_DownloadBlocked()
    begin
        Start();
        asserterror Report.Run(Report::"LT RptFn Caption Chars", false, false);
        Assert.ExpectedError('The file that you are trying to access cannot be downloaded. The destination file has an extension that may be blocked. Contact your system administrator.');
    end;

    [Test]
    procedure NameWithSlashAndTrailingDot_FileNameChanged()
    begin
        Start();
        Report.Run(Report::"LT FN Name/Chars: x.", false, false);
        Check(Values('LT FN Name/Chars: x.', 'LT FN Name_Chars: x.pdf', '0'));
    end;

    [Test]
    procedure SecondDataItem_Run_NoRecord()
    begin
        Start();
        Report.Run(Report::"LT RptFn Two Items", false, false);
        Check(Values('Two', 'Two.pdf', '0'));
    end;

    [Test]
    procedure DataItemTableView_Run_NoRecord()
    begin
        Start();
        Report.Run(Report::"LT RptFn View Item", false, false);
        Check(Values('View', 'View.pdf', '0'));
    end;

    [Test]
    procedure TemporaryDataItem_NoRecord()
    begin
        Start();
        Report.Run(Report::"LT RptFn Temp Item", false, false);
        Check(Values('LT RptFn Temp Item', 'LT RptFn Temp Item.pdf', '0'));
    end;

    [Test]
    procedure LongCaption_Whole()
    var
        LongCaption: Text;
    begin
        LongCaption := 'Long caption 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 0123456789 end';
        Start();
        Report.Run(Report::"LT RptFn Long Caption", false, false);
        Check(Values(LongCaption, LongCaption + '.pdf', '0'));
    end;

    [Test]
    procedure EmptyCaption_EmptyFileName()
    begin
        Start();
        Report.Run(Report::"LT RptFn Empty Caption", false, false);
        Check(Values('', '', '0'));
    end;

    [Test]
    procedure RunWithRecord_Filtered_RecordRefIsThatRecord()
    var
        Row: Record "LT RptFn Row";
    begin
        Start();
        Row.Get(2);
        Row.SetFilter(Txt, 'x2|x3');
        Report.Run(Report::"LT RptFn Captioned", false, false, Row);
        Check(Values('Own Caption', 'Own Caption.pdf',
            Table() + '|Txt: x2|x3|n2|Field1=0(2)|tfalse|vVERSION(1) SORTING(Field1) WHERE(Field2=1(x2|x3))|f1=2'));
    end;

    [Test]
    procedure RunWithRecord_NoFilter_RecordRefKeepsThePosition()
    var
        Row: Record "LT RptFn Row";
    begin
        Start();
        Row.Get(2);
        Report.Run(Report::"LT RptFn Captioned", false, false, Row);
        Check(Values('Own Caption', 'Own Caption.pdf',
            Table() + '||n3|Field1=0(2)|tfalse|vVERSION(1) SORTING(Field1)|f1=2'));
    end;

    [Test]
    procedure ReportVariable_SetTableView_NoRecord()
    var
        Row: Record "LT RptFn Row";
        Rep: Report "LT RptFn Captioned";
    begin
        Start();
        Row.SetRange(No, 2, 3);
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.Run();
        Check(Values('Own Caption', 'Own Caption.pdf', '0'));
    end;

    [Test]
    procedure ReportVariable_NoView_NoRecord()
    var
        Rep: Report "LT RptFn Captioned";
    begin
        Start();
        Rep.UseRequestPage(false);
        Rep.Run();
        Check(Values('Own Caption', 'Own Caption.pdf', '0'));
    end;

    [Test]
    procedure Execute_NoRecordRef_NoRecord()
    begin
        Start();
        Report.Execute(Report::"LT RptFn Captioned", '');
        Check(Values('Own Caption', 'Own Caption.pdf', '0'));
    end;

    [Test]
    procedure Execute_RecordRef_RecordRefIsThatRecord()
    var
        Row: Record "LT RptFn Row";
        RecRef: RecordRef;
    begin
        Start();
        Row.SetRange(No, 2);
        RecRef.GetTable(Row);
        Report.Execute(Report::"LT RptFn Captioned", '', RecRef);
        Check(Values('Own Caption', 'Own Caption.pdf',
            Table() + '|No: 2|n1|Field1=0(0)|tfalse|vVERSION(1) SORTING(Field1) WHERE(Field1=1(2))|f1=0'));
    end;

    [Test]
    procedure RunWithRecordOfSecondDataItem_RecordRefIsThatRecord()
    var
        Row: Record "LT RptFn Row";
    begin
        Start();
        Row.SetRange(No, 2);
        Report.Run(Report::"LT RptFn Two Items", false, false, Row);
        Check(Values('Two', 'Two.pdf',
            Table() + '|No: 2|n1|Field1=0(0)|tfalse|vVERSION(1) SORTING(Field1) WHERE(Field1=1(2))|f1=0'));
    end;

    local procedure Start()
    var
        Row: Record "LT RptFn Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.No := I;
            Row.Txt := 'x' + Format(I);
            Row.Insert();
        end;
        if UnbindSubscription(Sub) then;
        Sub.Reset();
        BindSubscription(Sub);
    end;

    local procedure Table(): Text
    begin
        exit(Format(Database::"LT RptFn Row"));
    end;

    // The forward runs before the subscriber of the platform event; both get the same values.
    local procedure Values(Caption: Text; FileName: Text; RecordText: Text): Text
    begin
        exit('fcap=' + Caption + ';ffile=' + FileName + ';fref=' + RecordText + ';' +
            'cap=' + Caption + ';file=' + FileName + ';ext=.pdf;ref=' + RecordText + ';');
    end;

    local procedure Check(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Sub.Take();
        UnbindSubscription(Sub);
        Assert.AreEqual(Expected, Actual, 'file name events');
    end;
}
