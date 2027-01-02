// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); report 80040 "RXD Decl Word", table 80041 "RXD Row" and codeunit 80042 "RXD Decl Helper" of RxdDeclFixtures.al;
//   table 77380 "SAE Blob" of SaveAsTriggerErrors.al; own objects 88054..88057 (SXT Mode, SXT Statement, SXT Boolean,
//   SXT SaveAs Other Table Tests)
// Probe (al-runner issue 6924): Report.SaveAs(Id, '', Format, OutStream, RecordRef) of a report whose one data item is over table
//   A ("RXD Decl Word": WordLayout and RDLCLayout, DefaultLayout = Word, one data item over "RXD Row"), handed a record of table B
//   ("SAE Blob"), with the result not used (the statement form, inside Codeunit.Run so a raise is caught) and with the result used
//   (the Boolean form `if not Report.SaveAs(...)`, also inside Codeunit.Run, so a raise shows apart from false). The fifth argument
//   is a RecordRef, a Variant holding the Record and a Variant holding the RecordRef (a partner suite hands on a Variant holding a
//   RecordRef). Format Pdf (the Word layout renders) and Xml (no layout). Controls: the same calls with a RecordRef and a Variant of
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
//   SaveAs and a by-value Variant parameter that received the Record, for table B and table A; and the Boolean form's 'false'
//   reading says whether the stream got bytes. Measured on BC 27.5, 28.5 and 29.0 (identical): both new ways raise the same
//   TypeConversion as the var Variant parameter, in both forms and formats, for table B and for table A. Neither is the partner
//   suite's shape: its Variant holds a RecordRef (RecRef.GetTable(Rec) after Rec.Get), the shape of ArgForm 3, not a Record.
// Follow-up 3 (al-runner issue 11405): the same rule around the cells above, in the tests from SaveAs_Forms_Word_Static on; reports and the
//   callee in SaveAsRecordArgumentFixtures.al. The static form and a report variable; all five formats; a parameters string; reports
//   with OnInitReport and OnPreReport, with an RDLC or Excel layout only, with no layout, processing-only, and with a
//   reportextension that adds a column, a data item and an OnPreReport; a Variant holding 14 other kinds of value; a report
//   variable used before or after such a call; a row the caller wrote before the call; GlobalLanguage 1031.
//   A line starts with the reading ('raised <code>', 'false <code>'), then the triggers that ran. 'all: ' stands for the same
//   reading in Pdf, Xml, Word, Html and Excel.
// No row is written before a call of the first cells: the Boolean result of Codeunit.Run is not allowed in a write transaction, so both tables stay as
//   they are and the record arguments are unfiltered.
// BC versions: 27, 28, 29 by CI
// Follow-up 2 (al-runner issue 6924, the partner attachment path): the partner suite fills a RecordRef with RecRef.GetTable(Rec)
//   after Rec.Get, so it holds one row of the data item's own table, and hands it on in a Variant. Three cells, one fact each,
//   with one committed row in table A ("RXD Decl Helper".Rows(1) of RxdDeclFixtures.al, then Commit so Codeunit.Run may answer;
//   the row is deleted and committed again at the end of the cell): ArgForm 6 a Variant holding that RecordRef, passed to
//   Report.SaveAs with Report::"RXD Decl Word"; ArgForm 7 the same with the report id in an Integer variable; ArgForm 8 the same
//   Variant passed through four by-value Variant parameters before the call. Each cell also reads the row count of table A.
//   Measured on BC 27.5, 28.5 and 29.0 (identical): rows=1 and the report saves in all three cells, in both forms and formats
//   (statement 'returned, nonempty=Yes', Boolean 'true, nonempty=Yes, last=').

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
        Trace: Text;

    procedure Note(Step: Text)
    begin
        Trace += Step + ';';
    end;

    procedure TakeTrace() Result: Text
    begin
        Result := Trace;
        Trace := '';
    end;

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
    // by-value Variant parameter that received the Record as its argument (not the partner suite's shape: see the header).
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

// Each test up to SaveAs_Forms_Word_Static runs four calls: Pdf and Xml, each as a statement and in the Boolean form.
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

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Mode: Codeunit "SXT Mode";
        Row: Record "RXD Row";
        Blob: Record "SAE Blob";
    begin
        FixtureCleanup.Initialize();
        Row.DeleteAll();
        Blob.DeleteAll();
        // The Boolean result of Codeunit.Run is not allowed in a write transaction.
        Commit();
        Mode.TakeTrace();
        ClearLastError();
    end;

    // One reading: the raise or the answer, then the triggers that ran.
    local procedure Reading(ReportId: Integer; Fmt: ReportFormat; Parameters: Text; ArgForm: Integer; ByVariable: Boolean; ResultUsed: Boolean) Result: Text
    var
        AnySave: Codeunit "SXT Any Save";
        Mode: Codeunit "SXT Mode";
    begin
        Mode.TakeTrace();
        AnySave.Prepare(ReportId, Fmt, Parameters, ArgForm, ByVariable, ResultUsed);
        if AnySave.Run() then
            Result := AnySave.GetResult()
        else
            Result := 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText();
        Result += ' [' + Mode.TakeTrace() + ']';
    end;

    // The five formats: 'all: ' and the one reading, or one reading per format.
    local procedure Formats(ReportId: Integer; Parameters: Text; ArgForm: Integer; ByVariable: Boolean; ResultUsed: Boolean) Result: Text
    var
        Fmt: ReportFormat;
        First: Text;
        Current: Text;
        Differs: Boolean;
        I: Integer;
    begin
        for I := 1 to 5 do begin
            case I of
                1:
                    Fmt := ReportFormat::Pdf;
                2:
                    Fmt := ReportFormat::Xml;
                3:
                    Fmt := ReportFormat::Word;
                4:
                    Fmt := ReportFormat::Html;
                5:
                    Fmt := ReportFormat::Excel;
            end;
            Current := Reading(ReportId, Fmt, Parameters, ArgForm, ByVariable, ResultUsed);
            if I = 1 then
                First := Current;
            Differs := Differs or (Current <> First);
            Result += Format(Fmt) + ': ' + Current + ' ';
        end;
        if not Differs then
            Result := 'all: ' + First;
    end;

    local procedure FormCells(var Observer: Codeunit "Probe Observer"; ReportId: Integer; Parameters: Text; ByVariable: Boolean)
    begin
        Observer.Observe('refOther stmt', Formats(ReportId, Parameters, 1, ByVariable, false));
        Observer.Observe('refOther bool', Formats(ReportId, Parameters, 1, ByVariable, true));
        Observer.Observe('variantOther stmt', Formats(ReportId, Parameters, 2, ByVariable, false));
        Observer.Observe('variantOther bool', Formats(ReportId, Parameters, 2, ByVariable, true));
        Observer.Observe('variantOwn stmt', Formats(ReportId, Parameters, 3, ByVariable, false));
        Observer.Observe('variantOwn bool', Formats(ReportId, Parameters, 3, ByVariable, true));
    end;

    [Test]
    procedure SaveAs_Forms_Word_Static()
    // CLAIM: a report with a Word layout, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Word Rpt", '', false);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Word_Parameters_Static()
    // CLAIM: a report with a Word layout and a parameters text, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Word Rpt", '<?xml version="1.0" standalone="yes"?><ReportParameters name="SXT Word Rpt" id="88100"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', false);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Word_ReportVariable()
    // CLAIM: a report with a Word layout, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Word Rpt", '', true);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Word_Parameters_ReportVariable()
    // CLAIM: a report with a Word layout and a parameters text, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Word Rpt", '<?xml version="1.0" standalone="yes"?><ReportParameters name="SXT Word Rpt" id="88100"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', true);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Rdlc_Static()
    // CLAIM: a report with an RDLC layout only, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Rdlc Rpt", '', false);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Rdlc Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Rdlc Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Rdlc_ReportVariable()
    // CLAIM: a report with an RDLC layout only, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Rdlc Rpt", '', true);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Rdlc Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Rdlc Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Excel_Static()
    // CLAIM: a report with an Excel layout only, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Excel Rpt", '', false);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Excel Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Excel Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Excel_ReportVariable()
    // CLAIM: a report with an Excel layout only, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Excel Rpt", '', true);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Excel Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Excel Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_NoLayout_Static()
    // CLAIM: a report without a layout, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT No Layout Rpt", '', false);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT No Layout Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT No Layout Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_NoLayout_ReportVariable()
    // CLAIM: a report without a layout, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT No Layout Rpt", '', true);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT No Layout Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT No Layout Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Processing_Static()
    // CLAIM: a processing-only report, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Processing Rpt", '', false);
        Observer.Expect('refOther stmt', 'all: raised ReportProcessingOnly/Report 88104 is a processing-only report. Output cannot be rendered and saved to a file. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportProcessingOnly/Report 88104 is a processing-only report. Output cannot be rendered and saved to a file. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Processing_ReportVariable()
    // CLAIM: a processing-only report, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Processing Rpt", '', true);
        Observer.Expect('refOther stmt', 'all: raised ReportProcessingOnly/Report 88104 is a processing-only report. Output cannot be rendered and saved to a file. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportProcessingOnly/Report 88104 is a processing-only report. Output cannot be rendered and saved to a file. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Extended_Static()
    // CLAIM: a report with a reportextension, Report.SaveAs, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Extended Rpt", '', false);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Extended Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Extended Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Forms_Extended_ReportVariable()
    // CLAIM: a report with a reportextension, SaveAs of a report variable, every format: another table raises ReportNoDataItem (false with the result used), a Variant that holds a record raises TypeConversion.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormCells(Observer, Report::"SXT Extended Rpt", '', true);
        Observer.Expect('refOther stmt', 'all: raised ReportNoDataItem/The SXT Extended Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('refOther bool', 'all: false ReportNoDataItem/The SXT Extended Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;]');
        Observer.Expect('variantOther stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOther bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Expect('variantOwn bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. [init;]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySaveAnything(V: Variant)
    var
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        Report.SaveAs(Report::"RXD Decl Word", '', ReportFormat::Xml, OutS, V);
    end;

    local procedure SaveAnything(V: Variant): Text
    begin
        if TrySaveAnything(V) then
            exit('returned');
        exit('raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;

    [Test]
    procedure SaveAs_VariantOfOtherKinds_Raises()
    // CLAIM: a Variant that holds a simple value raises TypeConversion, for 14 types.
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        CodeValue: Code[10];
        CharValue: Char;
        ByteValue: Byte;
        DurationValue: Duration;
        OptionValue: Option A,B;
    begin
        Initialize();
        CodeValue := 'A';
        CharValue := 'A';
        ByteValue := 5;
        DurationValue := 5;
        OptionValue := OptionValue::B;
        V := true;
        Observer.Observe('Boolean', SaveAnything(V));
        V := 7;
        Observer.Observe('Integer', SaveAnything(V));
        V := 5L;
        Observer.Observe('BigInteger', SaveAnything(V));
        V := 1.5;
        Observer.Observe('Decimal', SaveAnything(V));
        V := 20260101D;
        Observer.Observe('Date', SaveAnything(V));
        V := 010000T;
        Observer.Observe('Time', SaveAnything(V));
        V := CreateDateTime(20260101D, 0T);
        Observer.Observe('DateTime', SaveAnything(V));
        V := DurationValue;
        Observer.Observe('Duration', SaveAnything(V));
        V := CreateGuid();
        Observer.Observe('Guid', SaveAnything(V));
        V := 'abc';
        Observer.Observe('Text', SaveAnything(V));
        V := CodeValue;
        Observer.Observe('Code', SaveAnything(V));
        V := CharValue;
        Observer.Observe('Char', SaveAnything(V));
        V := ByteValue;
        Observer.Observe('Byte', SaveAnything(V));
        V := OptionValue;
        Observer.Observe('Option', SaveAnything(V));
        Observer.Expect('Boolean', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Integer', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('BigInteger', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Decimal', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Date', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Time', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('DateTime', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Duration', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Guid', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Text', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Code', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Char', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Byte', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Expect('Option', 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        Observer.Verify();
    end;

    // The Boolean form on a report variable, over a table the report reads or not.
    local procedure SaveUsed(var WordRpt: Report "SXT Word Rpt"; TableNo: Integer): Text
    var
        TempB: Record "SAE Blob" temporary;
        RecRef: RecordRef;
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempB.Data.CreateOutStream(OutS);
        RecRef.Open(TableNo);
        ClearLastError();
        Ok := WordRpt.SaveAs('', ReportFormat::Xml, OutS, RecRef);
        exit(Format(Ok, 0, 9) + ' ' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrySaveVariant(var WordRpt: Report "SXT Word Rpt"; V: Variant)
    var
        TempB: Record "SAE Blob" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        WordRpt.SaveAs('', ReportFormat::Xml, OutS, V);
    end;

    [Test]
    procedure SaveAs_MissingReport_VariantOfRecord()
    // CLAIM: a Variant that holds a record raises TypeConversion also when no report has the number.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('static stmt', Formats(88109, '', 2, false, false));
        Observer.Observe('static bool', Formats(88109, '', 2, false, true));
        Observer.Expect('static stmt', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Expect('static bool', 'all: raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value. []');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_UnreadableParameters()
    // CLAIM: the other table raises ReportNoDataItem before a wrong parameters text matters.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('no xml stmt', Formats(Report::"SXT Word Rpt", 'not xml', 1, false, false));
        Observer.Observe('no xml bool', Formats(Report::"SXT Word Rpt", 'not xml', 1, false, true));
        Observer.Observe('other item stmt', Formats(Report::"SXT Word Rpt", '<?xml version="1.0" standalone="yes"?><ReportParameters name="SXT Word Rpt" id="88100"><DataItems><DataItem name="Nothing">VERSION(1) SORTING(Field9)</DataItem></DataItems></ReportParameters>', 1, false, false));
        Observer.Observe('other item bool', Formats(Report::"SXT Word Rpt", '<?xml version="1.0" standalone="yes"?><ReportParameters name="SXT Word Rpt" id="88100"><DataItems><DataItem name="Nothing">VERSION(1) SORTING(Field9)</DataItem></DataItems></ReportParameters>', 1, false, true));
        Observer.Expect('no xml stmt', 'all: raised ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('no xml bool', 'all: false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('other item stmt', 'all: raised ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Expect('other item bool', 'all: false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView. [init;pageinit;]');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_ReportVariable_OtherTable_ThenOwnTable()
    // CLAIM: after a refused other table the same report variable counts as run: the next SaveAs answers false with ObjectHasAlreadyBeenRun.
    var
        Observer: Codeunit "Probe Observer";
        WordRpt: Report "SXT Word Rpt";
        Mode: Codeunit "SXT Mode";
    begin
        Initialize();
        Observer.Observe('first', SaveUsed(WordRpt, Database::"SAE Blob"));
        Observer.Observe('second', SaveUsed(WordRpt, Database::"RXD Row"));
        Observer.Observe('triggers', Mode.TakeTrace());
        Observer.Expect('first', 'false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.');
        Observer.Expect('second', 'false ObjectHasAlreadyBeenRun/The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('triggers', 'init;pageinit;');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_ReportVariable_OwnTable_ThenOtherTable()
    // CLAIM: after a saved report the next SaveAs with another table answers false with ObjectHasAlreadyBeenRun, not with ReportNoDataItem.
    var
        Observer: Codeunit "Probe Observer";
        WordRpt: Report "SXT Word Rpt";
        Mode: Codeunit "SXT Mode";
    begin
        Initialize();
        Observer.Observe('first', SaveUsed(WordRpt, Database::"RXD Row"));
        Observer.Observe('second', SaveUsed(WordRpt, Database::"SAE Blob"));
        Observer.Observe('triggers', Mode.TakeTrace());
        Observer.Expect('first', 'true /');
        Observer.Expect('second', 'false ObjectHasAlreadyBeenRun/The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('triggers', 'init;pageinit;pre;');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_ReportVariable_VariantOfRecord_ThenOwnTable()
    // CLAIM: a Variant that holds a record raises before the report runs: the same report variable then saves its own table.
    var
        Observer: Codeunit "Probe Observer";
        WordRpt: Report "SXT Word Rpt";
        Mode: Codeunit "SXT Mode";
        Row: Record "RXD Row";
        V: Variant;
    begin
        Initialize();
        V := Row;
        if TrySaveVariant(WordRpt, V) then
            Observer.Observe('variant', 'returned')
        else
            Observer.Observe('variant', 'raised ' + GetLastErrorCode());
        Observer.Observe('second', SaveUsed(WordRpt, Database::"RXD Row"));
        Observer.Observe('triggers', Mode.TakeTrace());
        Observer.Expect('variant', 'raised TypeConversion');
        Observer.Expect('second', 'true /');
        Observer.Expect('triggers', 'init;pageinit;pre;');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_ReportVariable_OwnTable_ThenVariantOfRecord()
    // CLAIM: a Variant that holds a record raises TypeConversion also on a report variable that has run.
    var
        Observer: Codeunit "Probe Observer";
        WordRpt: Report "SXT Word Rpt";
        Mode: Codeunit "SXT Mode";
        Row: Record "RXD Row";
        V: Variant;
    begin
        Initialize();
        V := Row;
        Observer.Observe('first', SaveUsed(WordRpt, Database::"RXD Row"));
        if TrySaveVariant(WordRpt, V) then
            Observer.Observe('variant', 'returned')
        else
            Observer.Observe('variant', 'raised ' + GetLastErrorCode());
        Observer.Expect('first', 'true /');
        Observer.Expect('variant', 'raised TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_ReportVariable_SetTableView_ThenOtherTable()
    // CLAIM: a view set with SetTableView does not help: another table in SaveAs still gives ReportNoDataItem.
    var
        Observer: Codeunit "Probe Observer";
        WordRpt: Report "SXT Word Rpt";
        Mode: Codeunit "SXT Mode";
        Row: Record "RXD Row";
    begin
        Initialize();
        Row.SetRange(Id, 2);
        WordRpt.SetTableView(Row);
        Observer.Observe('save', SaveUsed(WordRpt, Database::"SAE Blob"));
        Observer.Expect('save', 'false ReportNoDataItem/The SXT Word Rpt report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.');
        Observer.Verify();
    end;

    local procedure SaveStaticUsed(Fmt: ReportFormat): Text
    var
        TempB: Record "SAE Blob" temporary;
        RecRef: RecordRef;
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempB.Data.CreateOutStream(OutS);
        RecRef.Open(Database::"SAE Blob");
        ClearLastError();
        Ok := Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, RecRef);
        exit(Format(Ok, 0, 9) + ' ' + GetLastErrorCode() + '/' + GetLastErrorText());
    end;

    [Test]
    procedure SaveAs_OtherTable_AfterAWrite_KeepsTheRow()
    // CLAIM: the false answer for another table keeps a row that the caller wrote before without a Commit.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "RXD Row";
    begin
        Initialize();
        Row.Id := 4711;
        Row.Insert();
        Observer.Observe('pdf', SaveStaticUsed(ReportFormat::Pdf));
        Observer.Observe('pdf row', Format(Row.Get(4711), 0, 9));
        Observer.Observe('xml', SaveStaticUsed(ReportFormat::Xml));
        Observer.Observe('xml row', Format(Row.Get(4711), 0, 9));
        Row.Delete();
        Observer.Expect('pdf', 'false ReportNoDataItem/The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.');
        Observer.Expect('pdf row', 'true');
        Observer.Expect('xml', 'false ReportNoDataItem/The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.');
        Observer.Expect('xml row', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_OtherTable_FilteredAndTemporaryRecordRef()
    // CLAIM: a filtered and a temporary RecordRef of another table give ReportNoDataItem too.
    var
        Observer: Codeunit "Probe Observer";
        Blob: Record "SAE Blob";
        TempBlob: Record "SAE Blob" temporary;
        TempB: Record "SAE Blob" temporary;
        RecRef: RecordRef;
        OutS: OutStream;
    begin
        Initialize();
        TempB.Data.CreateOutStream(OutS);
        Blob.SetRange(Code, 'A');
        Blob.SetAscending(Code, false);
        RecRef.GetTable(Blob);
        Observer.Observe('filtered', Format(Report.SaveAs(Report::"RXD Decl Word", '', ReportFormat::Xml, OutS, RecRef), 0, 9) + ' ' + GetLastErrorCode());
        ClearLastError();
        TempBlob.Code := 'A';
        TempBlob.Insert();
        RecRef.GetTable(TempBlob);
        Observer.Observe('temporary', Format(Report.SaveAs(Report::"RXD Decl Word", '', ReportFormat::Pdf, OutS, RecRef), 0, 9) + ' ' + GetLastErrorCode());
        Observer.Expect('filtered', 'false ReportNoDataItem');
        Observer.Expect('temporary', 'false ReportNoDataItem');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_GlobalLanguage1031()
    // CLAIM: both error texts follow the global language German.
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
        AnswerText: Text;
        VariantText: Text;
        Row: Record "RXD Row";
    begin
        Initialize();
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        AnswerText := SaveStaticUsed(ReportFormat::Xml);
        VariantText := SaveAnything(Row);
        GlobalLanguage(OldLanguage);
        Observer.Observe('other table', AnswerText);
        Observer.Observe('variant', VariantText);
        Observer.Expect('other table', 'false ReportNoDataItem/Der Bericht RXD Decl Word hat kein DataItem, das die in der SetTableView-Funktion definierte Tabelle (Tabelle 77380 SAE Blob) nutzt.');
        Observer.Expect('variant', 'raised TypeConversion/Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavRecordRef-Wert typkonvertiert werden.');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Extended_OwnTable_Static()
    // CLAIM: Report.SaveAs with a RecordRef of the data item's table saves a report with a reportextension and a Word layout in every format but Excel,
    //   and OnPreReport of the extension runs after the one of the report.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "RXD Row";
    begin
        Initialize();
        Row.Id := 1;
        Row.Insert();
        Commit(); // Codeunit.Run with its result used is not allowed in a write transaction
        Observer.Observe('stmt', Formats(Report::"SXT Extended Rpt", '', 4, false, false));
        Observer.Observe('bool', Formats(Report::"SXT Extended Rpt", '', 4, false, true));
        Observer.Expect('stmt', 'Pdf: returned (bytes) [init;pre;extpre;] Xml: returned (bytes) [init;pre;extpre;] Word: returned (bytes) [init;pre;extpre;] Html: returned (bytes) [init;pre;extpre;] Excel: raised ReportUnsupportedFormat/The Excel output format is not supported by the current report layout format. [init;] ');
        Observer.Expect('bool', 'Pdf: true / (bytes) [init;pre;extpre;] Xml: true / (bytes) [init;pre;extpre;] Word: true / (bytes) [init;pre;extpre;] Html: true / (bytes) [init;pre;extpre;] Excel: false ReportUnsupportedFormat/The Excel output format is not supported by the current report layout format. [init;] ');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Extended_OwnTable_ReportVariable()
    // CLAIM: SaveAs of a report variable with a RecordRef of the data item's table saves a report with a reportextension and a Word layout in every format but Excel,
    //   and OnPreReport of the extension runs after the one of the report.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "RXD Row";
    begin
        Initialize();
        Row.Id := 1;
        Row.Insert();
        Commit(); // Codeunit.Run with its result used is not allowed in a write transaction
        Observer.Observe('stmt', Formats(Report::"SXT Extended Rpt", '', 4, true, false));
        Observer.Observe('bool', Formats(Report::"SXT Extended Rpt", '', 4, true, true));
        Observer.Expect('stmt', 'Pdf: returned (bytes) [init;pre;extpre;] Xml: returned (bytes) [init;pre;extpre;] Word: returned (bytes) [init;pre;extpre;] Html: returned (bytes) [init;pre;extpre;] Excel: raised ReportUnsupportedFormat/The Excel output format is not supported by the current report layout format. [init;] ');
        Observer.Expect('bool', 'Pdf: true / (bytes) [init;pre;extpre;] Xml: true / (bytes) [init;pre;extpre;] Word: true / (bytes) [init;pre;extpre;] Html: true / (bytes) [init;pre;extpre;] Excel: false ReportUnsupportedFormat/The Excel output format is not supported by the current report layout format. [init;] ');
        Observer.Verify();
    end;
}
