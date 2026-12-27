// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/optimize-sql-bulk-inserts
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Temp Blob (System Application); own tables 55706 and 55707, XMLport 55706, page 55706, codeunit 55706
// local object: the cells need tables that nothing else reads or writes, because any access may send waiting rows
// Probe (AL Runner issue 10598): which rows BC sends in one insert batch, and what a failed Insert after it gives. The shapes that corpus pull request 2327
//   (FailedInsertOtherBuffers.al, not merged yet) does not have.
// Each cell inserts S/10000, commits, and runs its steps. Then the key of the buffer is moved to the target, which exists, its guarded Insert fails, its Body is
//   set and Modify(true) runs without a Find. When the target was sent in one insert batch with a later row and was not modified since, the Modify raises
//   DB:RecordChanged; otherwise it writes (FailedInsertTargetNotLast.al). A batch ends with its fifth row. The target is T/10000 where the cell names none.
//   N1  an import inserts T/10000 to T/60000 and nothing else does; the target is T/10000               raised
//   N2  as N1, the target is T/50000, the fifth row                                                     written
//   N3  as N1, the target is T/60000, the last row                                                      written
//   N4  AL inserts A/10000, A/20000 and A/30000, an import A/40000, AL T/10000 (the fifth) and T/20000  written
//   N5  as N4 without A/30000: T/10000 is the fourth row                                                raised
//   O1  the buffer inserted A/10000 itself, IsEmpty, then T/10000 and T/20000, all in one transaction   raised
//   O2  as O1, without T/20000                                                                          written
//   P1  T/10000, a page inserts A/20000, then T/20000                                                   written
//   E1  a table whose OnModify deletes the target                                                       raised, DB:RecordNotFound
// The buffer reads S/10000 by FindSet after the rows, but in O1 and O2.
// Readings: insert, modify|text and modify|code ('none' when it returned), stored (the Body of the target), read inside the asserterror when the Modify returned and
//   after its rollback when it raised.
// MEASURED in run 49833265359, the same on 27.5, 28.5 and 29.0: every cell as listed, with the text, the code and the stored row. So an imported row counts as one
//   of the five that end a batch (N2, N4), and a row that a page inserts is none of it, but ends it (P1).
// BC versions: 27, 28, 29 by CI

table 55706 "REC FailBt Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }
}

table 55707 "REC FailBt Delete Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Body; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, "Line No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Target: Record "REC FailBt Delete Row";
    begin
        Target.Get(Grp, "Line No.");
        Target.Delete();
    end;
}

xmlport 55706 "REC FailBt Import"
{
    // local object: it inserts into the table of this probe.
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "REC FailBt Row")
            {
                fieldelement(Grp; Row.Grp) { }
                fieldelement(LineNo; Row."Line No.") { }
            }
        }
    }
}

page 55706 "REC FailBt Card"
{
    // local object: it inserts into the table of this probe.
    PageType = Card;
    SourceTable = "REC FailBt Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field(Grp; Rec.Grp) { ApplicationArea = All; }
            field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        }
    }
}

codeunit 55706 "REC FailBt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Inserter: Record "REC FailBt Row";
        NoErrorTxt: Label 'REC_FAILED_NO_ERROR', Locked = true;
        ShortTxt: Label 'Sorry, we just updated this page. Reopen it, and try again.', Locked = true;

    [Test]
    procedure FailedInsert_N1_ImportOfSixRows_First()
    // CLAIM: N1, an import inserts T/10000 to T/60000 and nothing else does; the target is T/10000: the Modify(true) after the failed Insert raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'N1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', ShortTxt);
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_N2_ImportOfSixRows_Fifth()
    // CLAIM: N2, as N1, the target is T/50000, the fifth row: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'N2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_N3_ImportOfSixRows_Last()
    // CLAIM: N3, as N1, the target is T/60000, the last row: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'N3');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_N4_ImportedRowIsFourth_TargetFifth()
    // CLAIM: N4, AL inserts A/10000, A/20000 and A/30000, an import A/40000, AL T/10000 (the fifth) and T/20000: the Modify(true) after the failed
    //   Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'N4');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_N5_ImportedRowIsThird_TargetFourth()
    // CLAIM: N5, as N4 without A/30000: T/10000 is the fourth row: the Modify(true) after the failed Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'N5');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', ShortTxt);
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_O1_OwnInsertInEarlierBatch()
    // CLAIM: O1, the buffer inserted A/10000 itself, IsEmpty, then T/10000 and T/20000, all in one transaction: the Modify(true) after the failed
    //   Insert raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'O1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', ShortTxt);
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_O2_OwnInsertInEarlierBatch_TargetLast()
    // CLAIM: O2, as O1, without T/20000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'O2');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_P1_PageRowBetween()
    // CLAIM: P1, T/10000, a page inserts A/20000, then T/20000: the Modify(true) after the failed Insert writes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'P1');
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'none');
        Observer.Expect('modify|code', 'none');
        Observer.Expect('stored', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure FailedInsert_E1_TriggerDeletesTarget()
    // CLAIM: E1, a table whose OnModify deletes the target: the Modify(true) after the failed Insert raises DB:RecordNotFound.
    var
        Buffer: Record "REC FailBt Delete Row";
        Source: Record "REC FailBt Delete Row";
        Observer: Codeunit "Probe Observer";
        Failed: Text;
        Stored: Text;
    begin
        Source.DeleteAll();
        Commit();
        AddDeleteRow('S', 10000);
        Commit();
        AddDeleteRow('T', 10000);
        AddDeleteRow('T', 20000);
        Source.SetRange(Grp, 'S');
        Source.FindSet();
        Buffer := Source;
        Buffer.Grp := 'T';
        Failed := 'done';
        if not Buffer.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Buffer.Body := 'changed';
        asserterror begin
            Buffer.Modify(true);
            Stored := StoredDeleteRow();
            Error(NoErrorTxt);
        end;
        if ObserveModify(Observer) then
            Stored := StoredDeleteRow();
        Observer.Observe('stored', Stored);
        Source.Reset();
        Source.DeleteAll();
        Commit();
        Observer.Expect('insert', 'failed');
        Observer.Expect('modify|text', 'The REC FailBt Delete Row does not exist. Identification fields and values: Grp=''T'',Line No.=''10000''');
        Observer.Expect('modify|code', 'DB:RecordNotFound');
        Observer.Expect('stored', 'no row');
        Observer.Verify();
    end;

    local procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Cell: Text)
    var
        Buffer: Record "REC FailBt Row";
        TargetLine: Integer;
        Failed: Text;
        Stored: Text;
    begin
        EmptyTable();
        AddRow('S', 10000);
        Commit();
        TargetLine := 10000;
        case Cell of
            'N1', 'N2', 'N3':
                begin
                    Import('T', 10000, 60000);
                    if Cell = 'N2' then
                        TargetLine := 50000;
                    if Cell = 'N3' then
                        TargetLine := 60000;
                end;
            'N4', 'N5':
                begin
                    AddRow('A', 10000);
                    AddRow('A', 20000);
                    if Cell = 'N4' then
                        AddRow('A', 30000);
                    Import('A', 40000, 40000);
                    AddRow('T', 10000);
                    AddRow('T', 20000);
                end;
            'O1', 'O2':
                begin
                    Buffer.Grp := 'A';
                    Buffer."Line No." := 10000;
                    Buffer.Body := 'own';
                    Buffer.Insert();
                    if Inserter.IsEmpty() then
                        Error('no rows');
                    AddRow('T', 10000);
                    if Cell = 'O1' then
                        AddRow('T', 20000);
                end;
            'P1':
                begin
                    AddRow('T', 10000);
                    InsertByPage();
                    AddRow('T', 20000);
                end;
        end;
        if not (Cell in ['O1', 'O2']) then
            ReadSource(Buffer);
        Buffer.Grp := 'T';
        Buffer."Line No." := TargetLine;
        Failed := 'done';
        if not Buffer.Insert(true) then
            Failed := 'failed';
        Observer.Observe('insert', Failed);
        Buffer.Body := 'changed';
        asserterror begin
            Buffer.Modify(true);
            Stored := StoredRow(TargetLine);
            Error(NoErrorTxt);
        end;
        if ObserveModify(Observer) then
            Stored := StoredRow(TargetLine);
        Observer.Observe('stored', Stored);
        EmptyTable();
    end;

    // The code and the text of the Modify; whether it raised.
    local procedure ObserveModify(var Observer: Codeunit "Probe Observer") Raised: Boolean
    begin
        Raised := GetLastErrorText() <> NoErrorTxt;
        if Raised then
            Observer.ObserveError('modify')
        else begin
            Observer.Observe('modify|text', 'none');
            Observer.Observe('modify|code', 'none');
        end;
        ClearLastError();
    end;

    local procedure AddRow(Grp: Code[10]; LineNo: Integer)
    begin
        Inserter.Grp := Grp;
        Inserter."Line No." := LineNo;
        Inserter.Body := 'start';
        Inserter.Insert();
    end;

    local procedure AddDeleteRow(Grp: Code[10]; LineNo: Integer)
    var
        Row: Record "REC FailBt Delete Row";
    begin
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Body := 'start';
        Row.Insert();
    end;

    // One import inserts the rows Grp/FromLine to Grp/ToLine.
    local procedure Import(Grp: Text; FromLine: Integer; ToLine: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        LineNo: Integer;
    begin
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText('<Root>');
        for LineNo := FromLine div 10000 to ToLine div 10000 do
            OutStr.WriteText('<Row><Grp>' + Grp + '</Grp><LineNo>' + Format(LineNo * 10000, 0, 9) + '</LineNo></Row>');
        OutStr.WriteText('</Root>');
        TempBlob.CreateInStream(InStr);
        Xmlport.Import(Xmlport::"REC FailBt Import", InStr);
    end;

    local procedure InsertByPage()
    var
        Card: TestPage "REC FailBt Card";
    begin
        Card.OpenNew();
        Card.Grp.SetValue('A');
        Card."Line No.".SetValue(20000);
        Card.Close();
    end;

    local procedure ReadSource(var Buffer: Record "REC FailBt Row")
    var
        Source: Record "REC FailBt Row";
    begin
        Source.SetRange(Grp, 'S');
        Source.FindSet();
        Buffer := Source;
    end;

    local procedure StoredRow(LineNo: Integer): Text
    var
        Stored: Record "REC FailBt Row";
    begin
        if not Stored.Get('T', LineNo) then
            exit('no row');
        exit(Stored.Body);
    end;

    local procedure StoredDeleteRow(): Text
    var
        Stored: Record "REC FailBt Delete Row";
    begin
        if not Stored.Get('T', 10000) then
            exit('no row');
        exit(Stored.Body);
    end;

    // Empties the table and ends the transaction.
    local procedure EmptyTable()
    var
        Row: Record "REC FailBt Row";
    begin
        Row.DeleteAll();
        Commit();
    end;
}
