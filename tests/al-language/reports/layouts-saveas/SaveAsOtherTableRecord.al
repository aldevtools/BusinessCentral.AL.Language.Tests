// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); report 80040 "RXD Decl Word" and table 80041 "RXD Row" of RxdDeclFixtures.al;
//   table 77380 "SAE Blob" of SaveAsTriggerErrors.al; own objects 88054..88057 (SXT Mode, SXT Statement, SXT Boolean,
//   SXT SaveAs Other Table Tests)
// Probe (al-runner issue 6924): Report.SaveAs(Id, '', Format, OutStream, RecordRef) of a report whose one data item is over table
//   A ("RXD Decl Word": WordLayout and RDLCLayout, DefaultLayout = Word, one data item over "RXD Row"), handed a record of table B
//   ("SAE Blob"), with the result not used (the statement form, inside Codeunit.Run so a raise is caught) and with the result used
//   (the Boolean form `if not Report.SaveAs(...)`, also inside Codeunit.Run, so a raise shows apart from false). The fifth argument
//   is a RecordRef, a Variant holding the Record and a Variant holding the RecordRef (a partner suite hands its record on as a
//   Variant). Format Pdf (the Word layout renders) and Xml (no layout). Controls: the same calls with a RecordRef and a Variant of
//   table A. Each call reads 'raised <code>/<text>', 'returned, nonempty=<Yes|No>', 'false, last=<code>/<text>' or
//   'true, nonempty=<Yes|No>, last=<text>', as in SaveAsTriggerErrorsReportExt.al.
//   Known neighbours: P136Report.al, RptFilters.al and CiReportRunLeads.al measure the same error text from Report.Run,
//   SetTableView and Execute; SaveAsTriggerErrorsReportExt.al measures that the Boolean form of Report.SaveAs answers false on an
//   error a report trigger raises. Neither measures Report.SaveAs with a record of another table.
// Measured on BC 27.5, 28.5 and 29.0 (identical): with a RecordRef or a Variant holding a RecordRef of table B the statement form
//   raises ReportNoDataItem 'The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified
//   in the function SetTableView.' in both formats and the Boolean form answers false with that code and text. A Variant holding
//   the Record (table A or B) raises TypeConversion 'NavIndirectValue cannot be type-converted to a NavRecordRef value' in both
//   forms and formats, also from the Boolean form (a raise, not false). The RecordRef control over the empty table A: Pdf raises
//   ReportResultEmpty (statement) or answers false with it (Boolean); Xml saves a non-empty file in both forms.
// No row is written before a call: the Boolean result of Codeunit.Run is not allowed in a write transaction, so both tables stay as
//   they are and the record arguments are unfiltered.
// BC versions: 27, 28, 29 by CI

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

    // ArgForm 1: the RecordRef itself; 2: a Variant holding the Record; 3: a Variant holding the RecordRef.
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
        RecRef: RecordRef;
        V: Variant;
    begin
        if ArgForm = 1 then begin
            ArgRef(RecRef);
            exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, RecRef));
        end;
        Arg(V);
        exit(Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V));
    end;

    // The statement form: the same calls, the result not used.
    procedure SaveStatement(var OutS: OutStream)
    var
        RecRef: RecordRef;
        V: Variant;
    begin
        if ArgForm = 1 then begin
            ArgRef(RecRef);
            Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, RecRef);
            exit;
        end;
        Arg(V);
        Report.SaveAs(Report::"RXD Decl Word", '', Fmt, OutS, V);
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
            Mode.SetBoolResult('false, last=' + GetLastErrorCode() + '/' + GetLastErrorText())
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
        FalseOtherTxt: Label 'false, last=ReportNoDataItem/The RXD Decl Word report does not have a DataItem that uses the table (Table 77380 SAE Blob) specified in the function SetTableView.', Locked = true;
        TypeConvTxt: Label 'raised TypeConversion/The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.', Locked = true;
        RaisedEmptyTxt: Label 'raised ReportResultEmpty/The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;
        FalseEmptyTxt: Label 'false, last=ReportResultEmpty/The report couldn’t be generated, because it was empty. Adjust your filters and try again.', Locked = true;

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
}
