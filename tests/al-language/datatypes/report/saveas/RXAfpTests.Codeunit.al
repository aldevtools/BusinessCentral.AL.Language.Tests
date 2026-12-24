// The log of a report save: `rec<n>` is the data item's OnAfterGetRecord, `src<x>` the source procedure of column x, `fmt<x>` the
// procedure its AutoFormatExpression calls. Business Central calls that procedure once per Decimal value, right after the source,
// when the column itself states AutoFormatType 1, 2, 4, 5, 10 or 11.
codeunit 80410 "RX AFP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        Log: Codeunit "RX AFP Log";

    [Test]
    procedure Kinds_Xml_WhichColumnsCallTheProcedure()
    begin
        // CLAIM: no call for no type, type 0, a type only the table field declares, an Integer value and a Text value.
        Save(Report::"RX AFP Kinds", ReportFormat::Xml, 1);
        Assert.AreEqual('rec1;fmtType1;fmtType2;fmtType4;fmtType5;fmtType10;fmtType11;fmtZero;fmtTableProc;fmtBare;fmtUnitProc;fmtInside;', Log.Get(), 'calls');
    end;

    [Test]
    procedure Order_Xml_CallFollowsTheSource()
    begin
        Save(Report::"RX AFP Order", ReportFormat::Xml, 2);
        Assert.AreEqual('rec1;srcA;fmtA;srcB;fmtB;srcK;fmtK;srcK;fmtK;rec2;srcA;fmtA;srcB;fmtB;', Log.Get(), 'order');
        Assert.AreEqual(6, Calls(), 'rows the procedure inserted');
    end;

    [Test]
    procedure Order_Html_CallFollowsTheSource()
    begin
        Save(Report::"RX AFP Order", ReportFormat::Html, 2);
        Assert.AreEqual('rec1;srcA;fmtA;srcB;fmtB;srcK;fmtK;srcK;fmtK;rec2;srcA;fmtA;srcB;fmtB;', Log.Get(), 'order');
        Assert.AreEqual(6, Calls(), 'rows the procedure inserted');
    end;

    [Test]
    procedure Order_Word_CallFollowsTheSource()
    begin
        Save(Report::"RX AFP Order", ReportFormat::Word, 2);
        Assert.AreEqual('rec1;srcA;fmtA;srcB;fmtB;srcK;fmtK;srcK;fmtK;rec2;srcA;fmtA;srcB;fmtB;', Log.Get(), 'order');
        Assert.AreEqual(6, Calls(), 'rows the procedure inserted');
    end;

    [Test]
    procedure Error_ReturnValueUsed_SaveFailsAsSourceExpr()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Seed(2);
        Log.Reset(true);
        TempBlob.CreateOutStream(OutS);
        Ok := Report.SaveAs(Report::"RX AFP Order", '', ReportFormat::Xml, OutS);
        Assert.IsFalse(Ok, 'SaveAs');
        Assert.AreEqual('The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR A', GetLastErrorText(), 'error');
        Assert.AreEqual('rec1;srcA;fmtA;', Log.Get(), 'order');
        Assert.AreEqual(1, Calls(), 'the row the procedure inserted stays');
    end;

    [Test]
    procedure Error_Statement_RollsBack()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed(2);
        Log.Reset(true);
        TempBlob.CreateOutStream(OutS);
        asserterror Report.SaveAs(Report::"RX AFP Order", '', ReportFormat::Xml, OutS);
        Assert.ExpectedError('The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR A');
        Assert.AreEqual(0, Calls(), 'rows after the rollback');
    end;

    local procedure Save(ReportId: Integer; Kind: ReportFormat; Rows: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed(Rows);
        Log.Reset(false);
        TempBlob.CreateOutStream(OutS);
        Assert.IsTrue(Report.SaveAs(ReportId, '', Kind, OutS), GetLastErrorText());
    end;

    local procedure Calls(): Integer
    var
        Call: Record "RX AFP Call";
    begin
        exit(Call.Count());
    end;

    local procedure Seed(Rows: Integer)
    var
        Row: Record "RX AFP Row";
        Kid: Record "RX AFP Kid";
        Call: Record "RX AFP Call";
        i: Integer;
    begin
        Row.DeleteAll();
        Kid.DeleteAll();
        Call.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Amt := 1234.5 + i;
            Row.FieldAmt := 2;
            Row.Txt := 'txt';
            Row.Insert();
        end;
        Kid.Ref := 1;
        Kid.Id := 1;
        Kid.Insert();
        Kid.Id := 2;
        Kid.Insert();
        Commit();
    end;
}
