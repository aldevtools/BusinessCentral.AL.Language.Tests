// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of MdsObjects.al and MdsReports.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - the limit counts the rows of the dataset over all data items: a parent record and its child records give one row per child,
//     a parent without child rows gives one row; skipped records and data items without rows count nothing; limit 0 is no limit;
//   - the first row over the limit cancels the report: the error text and code, no OnPostDataItem, no OnPostReport; rows written
//     before stay when SaveAs answers false;
//   - BC 27 only: after SaveAs with a used result (false) or a failed Run, the next report run of the session fails once with the
//     same error; BC 28 and 29 do not.
// BC versions: 27 - 29

codeunit 61904 "LT MDS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT MDS Log";

    local procedure Seed(Rows: Integer; Children: Integer)
    var
        Row: Record "LT MDS Row";
        Child: Record "LT MDS Child";
        Side: Record "LT MDS Side";
        i: Integer;
        j: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        Side.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Insert();
            for j := 1 to Children do begin
                Child.ParentId := i;
                Child.LineNo := j;
                Child.Insert();
            end;
        end;
        ClearLastError();
    end;

    local procedure AddSide(Id: Integer)
    var
        Side: Record "LT MDS Side";
    begin
        Side.Id := Id;
        Side.Insert();
    end;

    local procedure HasSide(Id: Integer): Boolean
    var
        Side: Record "LT MDS Side";
    begin
        exit(Side.Get(Id));
    end;

    local procedure Outcome(Ok: Boolean; var TempBlob: Codeunit "Temp Blob") Result: Text
    var
        InS: InStream;
        Line: Text;
        Items: Integer;
    begin
        if TempBlob.HasValue() then begin
            TempBlob.CreateInStream(InS);
            while not InS.EOS() do begin
                InS.ReadText(Line);
                while StrPos(Line, '<DataItem ') > 0 do begin
                    Items += 1;
                    Line := CopyStr(Line, StrPos(Line, '<DataItem ') + 10);
                end;
            end;
        end;
        Result := 'ok=' + Format(Ok) + ' items=' + Format(Items) + ' bytes=' + Format(TempBlob.Length() > 0);
        if not Ok then
            Result += ' error=' + GetLastErrorText() + ' code=' + GetLastErrorCode();
        Result += ' log=' + Log.Take();
    end;

    local procedure SaveUsed(ReportId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Ok := Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        exit(Outcome(Ok, TempBlob));
    end;

    local procedure VarSaveUsed(): Text
    var
        Rep: Report "LT MDS Flat";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Ok := Rep.SaveAs('', ReportFormat::Xml, OutS);
        exit(Outcome(Ok, TempBlob));
    end;

    local procedure NextReport() Result: Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        if Report.SaveAs(Report::"LT MDS None", '', ReportFormat::Xml, OutS) then
            Result := 'ok'
        else
            Result := GetLastErrorText();
        ClearLastError();
        Log.Take();
    end;

    local procedure SaveDropped(ReportId: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        Error('no error');
    end;

    local procedure RunAndFailProcRun()
    begin
        Report.Run(Report::"LT MDS Proc", false);
        Error('no error');
    end;

    local procedure RunAndFailProcRunModal()
    begin
        Report.RunModal(Report::"LT MDS Proc", false);
        Error('no error');
    end;

    local procedure RunAndFailProcVarRun()
    var
        Rep: Report "LT MDS Proc";
    begin
        Rep.Run();
        Error('no error');
    end;

    local procedure RunAndFailProcExecute()
    var
        Rep: Report "LT MDS Proc";
    begin
        Rep.Execute('');
        Error('no error');
    end;

    local procedure RunAndFailProcNoColRun()
    begin
        Report.Run(Report::"LT MDS ProcNoCol", false);
        Error('no error');
    end;

    [Test]
    procedure MDS_Flat_Rows0_Limit2()
    begin
        Seed(0, 0);
        Log.Reset(0, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=0 bytes=Yes log=init pre preR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Flat_Rows1_Limit2()
    begin
        Seed(1, 0);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=1 bytes=Yes log=init pre preR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Flat_Rows2_Limit2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Flat_Rows3_Limit2()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Zero_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Zero"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preR agrR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_None_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS None"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preR agrR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Sibling_1RowsEach()
    begin
        Seed(1, 0);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Sib"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preA agrA postA preB agrB postB post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Sibling_2RowsEach()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Sib"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preA agrA agrA postA preB agrB ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Sibling_3RowsEach()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Sib"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preA agrA agrA agrA ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Nest_1Parent_2Children()
    begin
        Seed(1, 2);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Nest"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preP agrP preC agrC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Nest_1Parent_3Children()
    begin
        Seed(1, 3);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Nest"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preP agrP preC agrC agrC agrC ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Nest_2Parents_1ChildEach()
    begin
        Seed(2, 1);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Nest"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=4 bytes=Yes log=init pre preP agrP preC agrC postC agrP preC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Nest_2Parents_NoChildren()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Nest"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preP agrP preC postC agrP preC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Nest_3Parents_NoChildren()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Nest"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preP agrP preC postC agrP preC postC agrP preC ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NestNoParentColumn_2Parents_1ChildEach()
    begin
        Seed(2, 1);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NestNoPCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=4 bytes=Yes log=init pre preP agrP preC agrC postC agrP preC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NestNoParentColumn_1Parent_2Children()
    begin
        Seed(1, 2);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NestNoPCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preP agrP preC agrC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NestNoParentColumn_1Parent_3Children()
    begin
        Seed(1, 3);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NestNoPCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preP agrP preC agrC agrC agrC ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NestNoChildColumn_1Parent_3Children()
    begin
        Seed(1, 3);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NestNoCCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=1 bytes=Yes log=init pre preP agrP preC agrC agrC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NestNoChildColumn_3Parents_NoChildren()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NestNoCCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preP agrP preC postC agrP preC postC agrP preC postC ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_TwoChildItems_1Parent_1ChildEach()
    begin
        Seed(1, 1);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS TwoKids"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preP agrP preC agrC postC preD agrD postD postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_TwoChildItems_1Parent_2ChildrenEach()
    begin
        Seed(1, 2);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS TwoKids"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preP agrP preC agrC agrC postC preD agrD ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_PrintOnlyIfDetail_3Parents_NoChildren()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS OnlyDetail"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=0 bytes=Yes log=init pre preP agrP preC postC agrP preC postC agrP preC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_PrintOnlyIfDetail_1Parent_2Children()
    begin
        Seed(1, 2);
        Log.Reset(1, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS OnlyDetail"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preP agrP preC agrC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_ParentSkip_3Parents_NoChildren_SkipFirst()
    begin
        Seed(3, 0);
        Log.Reset(3, 1, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS ParentSkip"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preP agrP agrP preC postC agrP preC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_ParentSkip_2Parents_2Children_SkipFirst()
    begin
        Seed(2, 2);
        Log.Reset(2, 1, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS ParentSkip"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=3 bytes=Yes log=init pre preP agrP agrP preC agrC agrC postC postP post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NoColumn_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NoCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=0 bytes=Yes log=init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_NoColumn_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS NoCol"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=0 bytes=Yes log=init pre preR agrR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Integer_2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Int"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preI agrI agrI postI post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Integer_3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Int"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preI agrI agrI agrI ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Temporary_2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Temp"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preT agrT agrT postT post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Temporary_3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Temp"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preT agrT agrT agrT ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Skip_3Rows_SkipFirst()
    begin
        Seed(3, 0);
        Log.Reset(3, 1, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Skip_3Rows_SkipLast()
    begin
        Seed(3, 0);
        Log.Reset(3, 3, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Skip_4Rows_SkipFirst()
    begin
        Seed(4, 0);
        Log.Reset(4, 1, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Dropped_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        asserterror SaveDropped(Report::"LT MDS Flat");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Dropped_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        asserterror SaveDropped(Report::"LT MDS Flat");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
        Observer.Expect('error|code', 'AL:OperationCanceled');
        Observer.Expect('log', 'init pre preR agrR agrR agrR ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_Run_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        asserterror RunAndFailProcRun();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_Run_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        asserterror RunAndFailProcRun();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
        Observer.Expect('error|code', 'AL:OperationCanceled');
        Observer.Expect('log', 'init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_RunModal_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        asserterror RunAndFailProcRunModal();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_RunModal_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        asserterror RunAndFailProcRunModal();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
        Observer.Expect('error|code', 'AL:OperationCanceled');
        Observer.Expect('log', 'init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_VarRun_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        asserterror RunAndFailProcVarRun();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_VarRun_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        asserterror RunAndFailProcVarRun();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
        Observer.Expect('error|code', 'AL:OperationCanceled');
        Observer.Expect('log', 'init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_Execute_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        asserterror RunAndFailProcExecute();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Proc_Execute_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        asserterror RunAndFailProcExecute();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
        Observer.Expect('error|code', 'AL:OperationCanceled');
        Observer.Expect('log', 'init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_ProcNoCol_Run_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        asserterror RunAndFailProcNoColRun();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_ProcNoCol_Run_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        asserterror RunAndFailProcNoColRun();
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Take());
        Observer.Observe('next report', NextReport());
        Observer.Expect('error|text', 'no error');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('log', 'init pre preR agrR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Var_SaveAs_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Observer.Observe('out', VarSaveUsed());
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR postR post ');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_Var_SaveAs_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', VarSaveUsed());
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_CommittedRow_Used_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        AddSide(1);
        Commit();
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('row before', Format(HasSide(1)));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR postR post ');
        Observer.Expect('row before', 'Yes');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_CommittedRow_Used_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        AddSide(1);
        Commit();
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('row before', Format(HasSide(1)));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR ');
        Observer.Expect('row before', 'Yes');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_UncommittedRow_Used_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, false);
        Commit();
        AddSide(1);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('row before', Format(HasSide(1)));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR postR post ');
        Observer.Expect('row before', 'Yes');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_UncommittedRow_Used_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Commit();
        AddSide(1);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('row before', Format(HasSide(1)));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR ');
        Observer.Expect('row before', 'Yes');
#if BC28PLUS
        Observer.Expect('next report', 'ok');
#else
        Observer.Expect('next report', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure MDS_ReportWrite_Used_Rows2()
    begin
        Seed(2, 0);
        Log.Reset(2, 0, true);
        Commit();
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('row of OnPreReport', Format(HasSide(2)));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=Yes items=2 bytes=Yes log=init pre preR agrR agrR postR post ');
        Observer.Expect('row of OnPreReport', 'Yes');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_ReportWrite_Used_Rows3()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, true);
        Commit();
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('row of OnPreReport', Format(HasSide(2)));
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR ');
        Observer.Expect('row of OnPreReport', 'Yes');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure MDS_AfterLimitError_ThreeReports()
    begin
        Seed(3, 0);
        Log.Reset(3, 0, false);
        Observer.Observe('out', SaveUsed(Report::"LT MDS Flat"));
        Observer.Observe('first', NextReport());
        Observer.Observe('second', NextReport());
        Observer.Observe('next report', NextReport());
        Observer.Expect('out', 'ok=No items=0 bytes=No error=The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again. code=AL:OperationCanceled log=init pre preR agrR agrR agrR ');
#if BC28PLUS
        Observer.Expect('first', 'ok');
#else
        Observer.Expect('first', 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.');
#endif
        Observer.Expect('second', 'ok');
        Observer.Expect('next report', 'ok');
        Observer.Verify();
    end;
}
