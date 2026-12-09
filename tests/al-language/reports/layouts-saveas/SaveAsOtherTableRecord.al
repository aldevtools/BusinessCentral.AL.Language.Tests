// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); report 80040 "RXD Decl Word", table 80041 "RXD Row" and codeunit 80042 "RXD Decl Helper" of RxdDeclFixtures.al;
//   table 77380 "SAE Blob" of SaveAsTriggerErrors.al; own objects 88054..88057 (SXT Mode, SXT Statement, SXT Boolean,
//   SXT SaveAs Other Table Tests)
// Probe (al-runner issue 6924): Report.SaveAs(Id, '', Format, OutStream, RecordRef) of a report whose one data item is over table
//   A ("RXD Decl Word": WordLayout and RDLCLayout, DefaultLayout = Word, one data item over "RXD Row"), handed a record of table B
//   ("SAE Blob"), with the result not used (the statement form, inside Codeunit.Run so a raise is caught) and with the result used
//   (the Boolean form `if not Report.SaveAs(...)`, also inside Codeunit.Run, so a raise shows apart from false). The fifth argument
//   is a RecordRef, a Variant holding the Record and a Variant holding the RecordRef (a partner suite hands its record on as a
//   Variant). Format Pdf (the Word layout renders) and Xml (no layout). Controls: the same calls with a RecordRef and a Variant of
//   table A. Each call reads 'raised <code>/<text>', 'returned, nonempty=<Yes|No>', 'false, nonempty=<Yes|No>, last=<code>/<text>' or
//   'true, nonempty=<Yes|No>, last=<text>', as in SaveAsTriggerErrorsReportExt.al.
//   Known neighbours: P136Report.al, RptFilters.al and CiReportRunLeads.al measure the same error text from Report.Run,
//   SetTableView and Execute; SaveAsTriggerErrorsReportExt.al measures that the Boolean form of Report.SaveAs answers false on an
//   error a report trigger raises. Neither measures Report.SaveAs with a record of another table.
// Measured on BC 27.5, 28.5 and 29.0 (identical): with a RecordRef or a Variant holding a RecordRef of table B the statement form
//   raises ReportNoDataItem 'The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified
//   in the function SetTableView.' in both formats and the Boolean form answers false with that code and text. A Variant holding
//   the Record (table A or B), filled through a var Variant parameter of a helper, raises TypeConversion 'The expression
//   Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef
//   value.' in both forms and formats, also from the Boolean form (a raise, not false). The RecordRef control over the empty table A: Pdf raises
//   ReportResultEmpty (statement) or answers false with it (Boolean); Xml saves a non-empty file in both forms.
// Follow-up (review of corpus PR 2023): two more ways to fill the Variant with the Record, V := Rec in the procedure that calls
//   SaveAs and a by-value Variant parameter that received the Record (the partner suite hands its record on that way, through
//   several by-value Variant parameters), for table B and table A; and the Boolean form's 'false' reading says whether the stream
//   got bytes. Measured on BC 27.5 and 28.5 (identical; the 29.0 leg of that CI run gave no results): both new ways raise the
//   same TypeConversion as the var Variant parameter, in both forms and formats, for table B and for table A.
// No row is written before a call: the Boolean result of Codeunit.Run is not allowed in a write transaction, so both tables stay as
//   they are and the record arguments are unfiltered.
// BC versions: 27, 28, 29 by CI
// Follow-up 2 (al-runner issue 6924, the partner attachment path): the partner suite fills a RecordRef with RecRef.GetTable(Rec)
//   after Rec.Get, so it holds one row of the data item's own table, and hands it on in a Variant. Three cells, one fact each,
//   with one committed row in table A ("RXD Decl Helper".Rows(1) of RxdDeclFixtures.al, then Commit so Codeunit.Run may answer;
//   the row is deleted and committed again at the end of the cell): ArgForm 6 a Variant holding that RecordRef, passed to
//   Report.SaveAs with Report::"RXD Decl Word"; ArgForm 7 the same with the report id in an Integer variable; ArgForm 8 the same
//   Variant passed through four by-value Variant parameters before the call. Each cell also reads the row count of table A.
//   Measured on BC 27.5 and 28.5 (identical): rows=1 and the report saves in all three cells, in both forms and formats (statement
//   'returned, nonempty=Yes', Boolean 'true, nonempty=Yes, last='). The 29.0 leg of that CI run gave no reading (publish timeout).

// local object: "SXT Mode" carries the cell's format, argument form and table from the test into the two Codeunit.Run callees.
codeunit 88054 "SXT Mode"
{
    SingleInstance = true;

    var
        Fmt: ReportFormat;
        ArgForm: Integer;
        OtherTable: Boolean;
        Len: Integer;
        BoolResult: Text;

    procedure Set(NewFmt: ReportFormat; NewArgForm: Integer; NewOtherTable: Boolean)
    begin
        Fmt := NewFmt;
        ArgForm := NewArgForm;
        OtherTable := NewOtherTable;
        Len := -1;
        BoolResult := '';
    end;

    procedure SetLen(N: Integer)
    begin
        Len := N;
    end;

    procedure GetLen(): Integer
    begin
        exit(Len);
    end;

    procedure SetBoolResult(Value: Text)
    begin
        BoolResult := Value;
    end;

    procedure GetBoolResult(): Text
    begin
        exit(BoolResult);
    end;

    // ArgForm 1: the RecordRef itself; 2: a Variant holding the Record, filled through a var Variant parameter of a helper; 3: a
    // Variant holding the RecordRef; 4: a Variant holding the Record, filled by V := Rec in the procedure that calls SaveAs; 5: a
    // by-value Variant parameter that received the Record as its argument (the partner suite's shape).
    local procedure Arg(var V: Variant)
    var
        Row: Record "RXD Row";
        Blob: Record "SAE Blob";
        RecRef: RecordRef;
    begin
        if OtherTable then begin
            if ArgForm = 2 then
                V := Blob
            else begin
                RecRef.Open(Database::"SAE Blob");
                V := RecRef;
            end;
        end else
            if ArgForm = 2 then
                V := Row
            else begin
                RecRef.Open(Database::"RXD Row");
                V := RecRef;
            end;
    end;

    local procedure ArgRef(var RecRef: RecordRef)
    begin
        if OtherTable then
            RecRef.Open(Database::"SAE Blob")
        else
            RecRef.Open(Database::"RXD Row");
    end;

    // The Boolean form: the result used.
    procedure Save(var OutS: OutStream): Boolean
    var
        Row: Record "RXD Row";
        Blob: Record "SAE Blob";
        RecRef: RecordRef;
        V: Variant;
    begin
        case ArgForm of
            1:
                begin
                    ArgRef(RecRef);
                    exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, RecRef));
                end;
            4:
                begin
                    if OtherTable then
                        V := Blob
                    else
                        V := Row;
                    exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V));
                end;
            5:
                if OtherTable then
                    exit(SaveByValue(OutS, Blob))
                else
                    exit(SaveByValue(OutS, Row));
            6, 7, 8:
                exit(SaveRowRef(OutS));
        end;
        Arg(V);
        exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V));
    end;

    local procedure SaveByValue(var OutS: OutStream; V: Variant): Boolean
    begin
        exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V));
    end;

    // The statement form: the same calls, the result not used.
    procedure SaveStatement(var OutS: OutStream)
    var
        Row: Record "RXD Row";
        Blob: Record "SAE Blob";
        RecRef: RecordRef;
        V: Variant;
    begin
        case ArgForm of
            1:
                begin
                    ArgRef(RecRef);
                    Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, RecRef);
                    exit;
                end;
            4:
                begin
                    if OtherTable then
                        V := Blob
                    else
                        V := Row;
                    Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V);
                    exit;
                end;
            5:
                begin
                    if OtherTable then
                        SaveStatementByValue(OutS, Blob)
                    else
                        SaveStatementByValue(OutS, Row);
                    exit;
                end;
            6, 7, 8:
                begin
                    SaveStatementRowRef(OutS);
                    exit;
                end;
        end;
        Arg(V);
        Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V);
    end;

    local procedure SaveStatementByValue(var OutS: OutStream; V: Variant)
    begin
        Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V);
    end;

    // ArgForms 6 to 8 (follow-up 2): a Variant holding a RecordRef of table A filled by GetTable after Get of its one row.
    local procedure RowRef(var V: Variant)
    var
        Row: Record "RXD Row";
        RecRef: RecordRef;
    begin
        Row.Get(1);
        RecRef.GetTable(Row);
        V := RecRef;
    end;

    local procedure SaveRowRef(var OutS: OutStream): Boolean
    var
        V: Variant;
        ReportId: Integer;
    begin
        RowRef(V);
        case ArgForm of
            7:
                begin
                    ReportId := Report::"RXD Decl Word";
                    exit(Report.SaveAs(ReportId, '', Fmt, OutS, V));
                end;
            8:
                exit(PassBool1(OutS, V));
        end;
        exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V));
    end;

    local procedure SaveStatementRowRef(var OutS: OutStream)
    var
        V: Variant;
        ReportId: Integer;
    begin
        RowRef(V);
        case ArgForm of
            7:
                begin
                    ReportId := Report::"RXD Decl Word";
                    Report.SaveAs(ReportId, '', Fmt, OutS, V);
                    exit;
                end;
            8:
                begin
                    PassStmt1(OutS, V);
                    exit;
                end;
        end;
        Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V);
    end;

    // ArgForm 8: four by-value Variant parameters between the Variant and the call.
    local procedure PassBool1(var OutS: OutStream; SourceRecord: Variant): Boolean
    begin
        exit(PassBool2(OutS, SourceRecord));
    end;

    local procedure PassBool2(var OutS: OutStream; SourceRecord: Variant): Boolean
    begin
        exit(PassBool3(OutS, SourceRecord));
    end;

    local procedure PassBool3(var OutS: OutStream; SourceRecord: Variant): Boolean
    begin
        exit(PassBool4(OutS, SourceRecord));
    end;

    local procedure PassBool4(var OutS: OutStream; SourceRecord: Variant): Boolean
    begin
        exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, SourceRecord));
    end;

    local procedure PassStmt1(var OutS: OutStream; SourceRecord: Variant)
    begin
        PassStmt2(OutS, SourceRecord);
    end;

    local procedure PassStmt2(var OutS: OutStream; SourceRecord: Variant)
    begin
        PassStmt3(OutS, SourceRecord);
    end;

    local procedure PassStmt3(var OutS: OutStream; SourceRecord: Variant)
    begin
        PassStmt4(OutS, SourceRecord);
    end;

    local procedure PassStmt4(var OutS: OutStream; SourceRecord: Variant)
    begin
        Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, SourceRecord);
    end;
}

// local object: the statement form, run inside Codeunit.Run so a raise is caught.
codeunit 88055 "SXT Statement"
{
    trigger OnRun()
    var
        Mode: Codeunit "SXT Mode";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        Mode.SaveStatement(OutS);
        Mode.SetLen(TempB.Data.Length);
    end;
}

// local object: the Boolean form, run inside Codeunit.Run so a raise shows apart from an answer of false.
codeunit 88056 "SXT Boolean"
{
    trigger OnRun()
    var
        Mode: Codeunit "SXT Mode";
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        if not Mode.Save(OutS) then
            Mode.SetBoolResult('false, nonempty=' + Format(TempB.Data.Length > 0) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText())
        else
            Mode.SetBoolResult('true, nonempty=' + Format(TempB.Data.Length > 0) + ', last=' + GetLastErrorText());
    end;
}

// Each test runs four calls: Pdf and Xml, each as a statement and in the Boolean form.
codeunit 88057 "SXT SaveAs Other Table Tests"
{
    Subtype = Test;

    var
        RaisedOtherTxt: Label 'raised ReportNoDataItem/The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.', Locked = true;
        FalseOtherTxt: Label 'false, nonempty=No, last=ReportNoDataItem/The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.', Locked = true;
        TypeConvTxt: Label 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.', Locked = true;
        RaisedEmptyTxt: Label 'raised ReportResultEmpty/The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;
        FalseEmptyTxt: Label 'false, nonempty=No, last=ReportResultEmpty/The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; ArgForm: Integer; OtherTable: Boolean)
    begin
        Calls(Observer, ReportFormat::Pdf, 'Pdf', ArgForm, OtherTable);
        Calls(Observer, ReportFormat::Xml, 'Xml', ArgForm, OtherTable);
    end;

    local procedure Calls(var Observer: Codeunit "Probe Observer"; Fmt: ReportFormat; Name: Text; ArgForm: Integer; OtherTable: Boolean)
    var
        Mode: Codeunit "SXT Mode";
    begin
        Mode.Set(Fmt, ArgForm, OtherTable);
        ClearLastError();
        if Codeunit.Run(Codeunit::"SXT Statement") then
            Observer.Observe(Name + ' stmt', 'returned, nonempty=' + Format(Mode.GetLen() > 0))
        else
            Observer.Observe(Name + ' stmt', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());

        Mode.Set(Fmt, ArgForm, OtherTable);
        ClearLastError();
        if Codeunit.Run(Codeunit::"SXT Boolean") then
            Observer.Observe(Name + ' bool', Mode.GetBoolResult())
        else
            Observer.Observe(Name + ' bool', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;

    local procedure ExpectOther(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('Pdf stmt', RaisedOtherTxt);
        Observer.Expect('Pdf bool', FalseOtherTxt);
        Observer.Expect('Xml stmt', RaisedOtherTxt);
        Observer.Expect('Xml bool', FalseOtherTxt);
    end;

    local procedure ExpectTypeConversion(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('Pdf stmt', TypeConvTxt);
        Observer.Expect('Pdf bool', TypeConvTxt);
        Observer.Expect('Xml stmt', TypeConvTxt);
        Observer.Expect('Xml bool', TypeConvTxt);
    end;

    local procedure ExpectEmptyTableControl(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('Pdf stmt', RaisedEmptyTxt);
        Observer.Expect('Pdf bool', FalseEmptyTxt);
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
    end;

    [Test]
    procedure SaveAs_OtherTable_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 1, true);
        ExpectOther(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_VariantOfRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 2, true);
        ExpectTypeConversion(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_VariantOfRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 3, true);
        ExpectOther(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_DataItemTable_RecordRef_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 1, false);
        ExpectEmptyTableControl(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_DataItemTable_VariantOfRecord_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 2, false);
        ExpectTypeConversion(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_VariantOfRecord_AssignedInCaller()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 4, true);
        ExpectTypeConversion(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_VariantOfRecord_ByValueParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 5, true);
        ExpectTypeConversion(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_DataItemTable_VariantOfRecord_AssignedInCaller_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 4, false);
        ExpectTypeConversion(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_DataItemTable_VariantOfRecord_ByValueParameter_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 5, false);
        ExpectTypeConversion(Observer);
        Observer.Verify();
    end;

    // Follow-up 2: one committed row in table A for the cell, removed again at the end.
    local procedure RowCell(var Observer: Codeunit "Probe Observer"; ArgForm: Integer)
    var
        Helper: Codeunit "RXD Decl Helper";
        Row: Record "RXD Row";
    begin
        Helper.Rows(1);
        Commit();
        Observer.Observe('rows', Format(Row.Count()));
        Cell(Observer, ArgForm, false);
        Helper.Rows(0);
        Commit();
    end;

    local procedure ExpectSaved(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('rows', '1');
        Observer.Expect('Pdf stmt', 'returned, nonempty=Yes');
        Observer.Expect('Pdf bool', 'true, nonempty=Yes, last=');
        Observer.Expect('Xml stmt', 'returned, nonempty=Yes');
        Observer.Expect('Xml bool', 'true, nonempty=Yes, last=');
    end;

    [Test]
    procedure SaveAs_DataItemTable_VariantOfRecordRef_WithRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RowCell(Observer, 6);
        ExpectSaved(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_DataItemTable_VariantOfRecordRef_WithRow_IntegerReportId()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RowCell(Observer, 7);
        ExpectSaved(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_DataItemTable_VariantOfRecordRef_WithRow_ByValueVariantChain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RowCell(Observer, 8);
        ExpectSaved(Observer);
        Observer.Verify();
    end;
}
